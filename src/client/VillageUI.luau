--!strict
-- The village screen: the Manage sheet of each area (opened with F at its entrance), the slime picker, the resource strip
-- and the slime book button. Built with UiKit from the owner's art. Server answers, not client guesses, decide what
-- changes: a seat the server would refuse is greyed in the picker, never hidden logic.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")

local Config = require(ReplicatedStorage.Shared.Config)
local FarmState = require(ReplicatedStorage.Shared.FarmState)
local UiArena = require(script.Parent.UiArena)
local UiBag = require(script.Parent.UiBag)
local UiBook = require(script.Parent.UiBook)
local UiEvents = require(script.Parent.UiEvents)
local UiFeedback = require(script.Parent.UiFeedback)
local UiFood = require(script.Parent.UiFood)
local UiGuide = require(script.Parent.UiGuide)
local UiHud = require(script.Parent.UiHud)
local SoundKit = require(script.Parent.SoundKit)
local UiKit = require(script.Parent.UiKit)
local UiMarket = require(script.Parent.UiMarket)
local UiRecipes = require(script.Parent.UiRecipes)
local UiRewards = require(script.Parent.UiRewards)
local UiShop = require(script.Parent.UiShop)
local UiSlimeList = require(script.Parent.UiSlimeList)
local UiSlimes = require(script.Parent.UiSlimes)
local UiSpots = require(script.Parent.UiSpots)
local UiSquad = require(script.Parent.UiSquad)
local VfxLib = require(ReplicatedStorage.Shared.VfxLib)
local ZombieTeams = require(script.Parent.ZombieTeams)

local C = Config.VillageClient
local U = Config.Ui
local player = Players.LocalPlayer
local VillageUI = {}

type Pick = {
	area: string,
	kind: string, -- "work", "train" or "pair"
	slot: number,
	current: string?, -- the slime now in that seat
	stat: string?, -- the chosen training stat
	exclude: string?, -- a slime already chosen in the first step of a pair
	partner: string?,
	choose: (Configuration) -> (),
}

local own: Folder? = nil
local prompts: { ProximityPrompt } = {}
local promptAreas: { [string]: boolean } = {}
local activePoint: Vector3? = nil
local activeArea: string? = nil
local sheetHeader: Frame? = nil
local sheetContent: Frame? = nil
local pick: Pick? = nil
local pickView: UiSlimeList.List? = nil
-- What a kitchen position's sheet redraws when the village changes (its recipe bar and recipe list).
local pickLive: (() -> ())? = nil
local live: (() -> ())? = nil
local renderedKey = ""
local busy = false
local refreshPending = false
local rootConnections: { RBXScriptConnection } = {}
local slimeConnections: { [Instance]: RBXScriptConnection } = {}

-- Attributes whose change redraws a slime on screen (movement legs and the like are ignored).
local watched: { [string]: boolean } = {
	Name = true,
	Fullness = true,
	Energy = true,
	Fun = true,
	Level = true,
	Attack = true,
	Defence = true,
	Speed = true,
	Hp = true,
	HpShare = true,
	Baby = true,
	Ghost = true,
	OutOnSquad = true,
	Sleeping = true,
	Trait = true,
	WorkArea = true,
	WorkSlot = true,
	Reserve = true,
	PairIndex = true,
	AutoDish = true,
	Gear = true,
}
local statAttributes: { [string]: string } = { attack = "Attack", defence = "Defence", speed = "Speed", hp = "Hp" }
local areaTitles: { [string]: string } = {
	fishing = "Fishing",
	garden = "Garden",
	kitchen = "Kitchen",
	pantry = "Pantry",
	training = "Training",
	breeding = "Breeding",
}

local reasons: { [string]: string } = {
	NOT_READY = "Village is loading.",
	RATE_LIMIT = "Too many requests.",
	BAD_REQUEST = "Try again.",
	INVALID_ARGUMENT = "Not available.",
	MISSING_SLIME = "Slime not found.",
	NOT_ASSIGNED = "Not assigned.",
	OUT = "Out fighting.",
	INVALID_STAT_OR_SLOT = "Choose a valid stat.",
	INVALID_RECIPE_OR_SLOT = "Not available.",
	SERVER_ERROR = "Please try again.",
	NOT_DONE = "Not done yet.",
}

local function failure(reason: any): string
	if type(reason) ~= "string" then
		return "Action unavailable."
	end
	if reasons[reason] then
		return reasons[reason]
	end
	local words = string.lower((string.gsub(reason, "_", " ")))
	return string.upper(string.sub(words, 1, 1)) .. string.sub(words, 2)
end

local function parse(value: any): { [string]: any }
	if type(value) ~= "string" then
		return {}
	end
	local ok, decoded = pcall(function()
		return HttpService:JSONDecode(value)
	end)
	return if ok and type(decoded) == "table" then decoded else {}
end

-- Requests go out one after another, never blocking the screen: the UI shows the player's choice first (optimistic),
-- and a refused one shows a short toast and puts things back (onFail).
local queue: { { data: { [string]: any }, onSuccess: (() -> ())?, onFail: (() -> ())? } } = {}

local function pump()
	if busy then
		return
	end
	busy = true
	task.spawn(function()
		while #queue > 0 do
			local job = table.remove(queue, 1) :: any
			local remotes = ReplicatedStorage:FindFirstChild("Remotes")
			local remote = if remotes then remotes:FindFirstChild("Village") else nil
			local ok, answer = false, nil :: any
			if remote and remote:IsA("RemoteFunction") then
				ok, answer = pcall(function()
					return remote:InvokeServer(job.data)
				end)
			end
			if ok and type(answer) == "table" and answer.ok then
				if job.onSuccess then
					-- (a few askers want what the server answered, e.g. the wheel's slice: they take it as an argument)
					job.onSuccess(answer.value)
				end
			else
				UiKit.toast(if ok and type(answer) == "table" then failure(answer.reason) else "Please try again.")
				if job.onFail then
					job.onFail()
				end
			end
		end
		busy = false
	end)
end

local function request(data: { [string]: any }, onSuccess: (() -> ())?, onFail: (() -> ())?)
	table.insert(queue, { data = data, onSuccess = onSuccess, onFail = onFail })
	pump()
end

-- The same, for an asker that wants the server's answer (`value`) in its success callback.
local function ask(data: { [string]: any }, onSuccess: (value: any) -> (), onFail: (() -> ())?)
	table.insert(queue, { data = data, onSuccess = onSuccess :: any, onFail = onFail })
	pump()
end

local function findSlime(id: string?): Configuration?
	local folder = if own then own:FindFirstChild("Slimes") else nil
	local found = if folder and id and id ~= "" then folder:FindFirstChild(id) else nil
	return if found and found:IsA("Configuration") then found else nil
end

local renderArea: (string) -> ()

-- Breeding places the player has just filled: shown at once, dropped when the server agrees, refuses, or time is up.
local pendingPairs: { [number]: { a: string, b: string, at: number } } = {}

local function pendingIds(): { [string]: boolean }
	local out: { [string]: boolean } = {}
	for _, item in pendingPairs do
		if os.clock() - item.at <= U.PendingSeconds then
			out[item.a] = true
			out[item.b] = true
		end
	end
	return out
end

-- The pair to show for a place: the pending one while it is still on its way.
local function effectivePair(index: number, real: { [string]: any }): { [string]: any }
	local item = pendingPairs[index]
	if item then
		if (real.a or "") == item.a and (real.b or "") == item.b or os.clock() - item.at > U.PendingSeconds then
			pendingPairs[index] = nil
		else
			return { a = item.a, b = item.b }
		end
	end
	return real
end

-- ===== Picker =====

-- Why a grown, living slime cannot take the seat (the server refuses the same: Stations / Breeding), or nil when it can.
-- The owner, 2026-11-06: the usable slimes first, the busy ones greyed at the end of the list.
local function busyWhy(slime: Configuration, teams: { ZombieTeams.Team }): string?
	if ZombieTeams.teamOf(slime.Name, teams) then
		return "In a team."
	elseif UiSlimes.job(slime) then
		return "At work."
	elseif UiSlimes.pair(slime) > 0 then
		return "In a breeding pair."
	elseif slime:GetAttribute("OutOnSquad") == true then
		return reasons.OUT
	end
	return nil
end

-- Higher is better. Work: the fastest. Training: the weakest in the chosen stat. Pairing: the highest level of the free
-- ones (the owner, 2026-11-30); a seated pair waits until both are fed and rested before it courts.
local function score(slime: Configuration, spec: Pick): number?
	if spec.kind == "work" then
		return UiSlimes.number(slime, "Speed")
	elseif spec.kind == "train" then
		local attribute = if spec.stat then statAttributes[spec.stat] else nil
		return if attribute then -UiSlimes.number(slime, attribute) else nil
	end
	return UiSlimes.number(slime, "Level")
end

-- The slimes for the open seat: the usable ones, the best for the job marked (the list sorts them as the player chose), then
-- the busy ones greyed with what they are doing (the list puts blocked entries last).
local function pickEntries(): { UiSlimeList.Entry }
	local spec = pick
	if not spec then
		return {}
	end
	local free: { UiSlimeList.Entry } = {}
	local best: UiSlimeList.Entry? = nil
	local bestScore = -math.huge
	local claimed = UiSpots.claimed()
	for id in pendingIds() do
		claimed[id] = true
	end
	local teams = ZombieTeams.all()
	for _, slime in UiSlimes.slimes(own) do
		if
			not UiSlimes.isBaby(slime)
			and not UiSlimes.isGhost(slime)
			and slime.Name ~= spec.exclude
			and not claimed[slime.Name]
		then
			local entry: UiSlimeList.Entry = { slime = slime }
			table.insert(free, entry)
			local why = busyWhy(slime, teams)
			if why then
				local team = ZombieTeams.teamOf(slime.Name, teams)
				entry.blocked, entry.why = true, why
				entry.mark = if team
					then { text = tostring(team), colour = "GoldLight" }
					else UiSlimeList.stateMark(slime)
			else
				local value = score(slime, spec)
				if value and value > bestScore then
					best, bestScore = entry, value
				end
			end
		end
	end
	if best then
		best.suggested = true
	end
	return free
end

local function drawBackHeader(spec: Pick)
	local bar = sheetHeader
	if not bar then
		return
	end
	UiKit.clear(bar)
	UiKit.button(bar, {
		Name = "Back",
		Icon = "back",
		Style = "secondary",
		Size = UDim2.fromOffset(U.Touch, U.Touch),
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		OnClick = function()
			renderArea(spec.area)
		end,
	})
	UiKit.icon(bar, spec.area, U.Touch - 12, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, U.Touch + U.Gap, 0.5, 0),
	})
	-- Second step of a pair: the first slime chosen sits at the right of the header.
	local first = findSlime(spec.exclude)
	if first then
		local box, show = UiSlimes.portrait(bar, first, U.Touch - 4, {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.fromScale(1, 0.5),
		})
		box.Name = "First"
		show()
	end
end

local function openPicker(spec: Pick)
	local host = sheetContent
	if not host then
		return
	end
	pick = spec
	live = nil
	renderedKey = ""
	UiSlimes.releaseAll()
	UiKit.clear(host)
	drawBackHeader(spec)
	local list = UiSlimeList.new(host, { entries = pickEntries, onTap = spec.choose })
	pickView = list
	list.refresh()
end

local anchor: (inst: Instance) -> Instance?
local positionOf: (inst: Instance) -> Vector3?
local findSpot: (area: string, slot: number) -> Instance?

-- The list for one work position: opens at once from cached portraits, one tap assigns, and the marker shows the pick
-- before the server answers. A refusal toasts and puts the marker back.
local function openWorkPick(area: string, slot: number)
	local training = area == "training"
	local work: { [string]: any } = if own then parse(own:GetAttribute("Work")) else {}
	local saved: { [string]: any } = ((work[area] or {}) :: any)[slot] or {}
	local current = UiSpots.workerAt(area, slot)
	local spec: Pick = {
		area = area,
		kind = if training then "train" else "work",
		slot = slot,
		current = current,
		stat = if type(saved.stat) == "string" and saved.stat ~= "" then saved.stat else nil,
		choose = function(_) end,
	}
	local function revert()
		UiSpots.clearOverride(area, slot)
	end
	spec.choose = function(slime)
		local previous = UiSpots.workerAt(area, slot)
		UiKit.closeModal()
		UiSpots.override(area, slot, slime.Name)
		if previous ~= "" then
			request({ action = "Unassign", slimeId = previous }, nil, revert)
		end
		request({ action = "Assign", area = area, slot = slot, slimeId = slime.Name, asReserve = false }, nil, revert)
	end
	local modal = UiKit.openModal("pick", {
		Width = U.SheetWidth,
		Height = U.SheetHeight,
		Bottom = true,
		Dim = 0.8,
		OnClose = function()
			UiSlimes.releaseAll()
			activePoint, pick, pickView, pickLive = nil, nil, nil, nil
		end,
	})
	local marker = findSpot(area, slot)
	activePoint = if marker then positionOf(marker) else nil
	pick = spec
	UiKit.icon(
		modal.header,
		area,
		U.Touch - 4,
		{ AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5) }
	)
	UiKit.label(modal.header, areaTitles[area] .. " " .. tostring(slot), U.TextHeader, "Brown", {
		Position = UDim2.fromOffset(U.Touch + U.Gap, 0),
		Size = UDim2.new(1, -U.Touch - U.Gap - (if current ~= "" then U.Touch * 2 + U.Gap else 0), 0, U.Touch),
	})
	if current ~= "" then
		UiKit.button(modal.header, {
			Name = "Remove",
			Text = "Remove",
			Style = "secondary",
			Size = UDim2.fromOffset(U.Touch * 2, U.Touch),
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.fromScale(1, 0.5),
			OnClick = function()
				UiKit.closeModal()
				UiSpots.override(area, slot, "")
				request({ action = "Unassign", slimeId = current }, nil, revert)
			end,
		})
	end
	local listHost = modal.content
	if training then
		local stats = UiKit.make("Frame", {
			Name = "Stats",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, U.Touch),
		}, modal.content)
		UiKit.make("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, U.Gap),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, stats)
		local buttons: { [string]: TextButton } = {}
		for index, stat in { "attack", "defence", "speed", "hp" } do
			buttons[stat] = UiKit.button(stats, {
				Name = stat,
				Icon = stat,
				Style = if spec.stat == stat then "primary" else "secondary",
				Size = UDim2.fromOffset(U.Touch + 10, U.Touch),
				LayoutOrder = index,
				OnClick = function()
					spec.stat = stat
					for key, other in buttons do
						UiKit.setStyle(other, if key == stat then "primary" else "secondary")
					end
					request({ action = "SetTrainingStat", slot = slot, stat = stat }, nil, nil)
					if pickView then
						pickView.refresh()
					end
				end,
			})
		end
		listHost = UiKit.make("Frame", {
			Name = "List",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(0, U.Touch + U.Gap),
			Size = UDim2.new(1, 0, 1, -U.Touch - U.Gap),
		}, modal.content)
	elseif area == "kitchen" then
		-- The cook's recipe: a bar with the chosen dish and its ingredients over the slime list; a tap on it swaps the
		-- sheet for the list of dishes (locked ones veiled), and a pick comes back here.
		local override: string? = nil
		local function recipeNow(): string
			local kitchenWork: { [string]: any } = if own then parse(own:GetAttribute("Work")) else {}
			local entry = ((kitchenWork.kitchen or {}) :: any)[slot]
			local published = Config.Food.DefaultRecipe
			if type(entry) == "table" and type(entry.recipe) == "string" and entry.recipe ~= "" then
				published = entry.recipe
			end
			if override == published then
				override = nil
			end
			return override or published
		end
		local main = UiKit.make("Frame", {
			Name = "Main",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		}, modal.content)
		local recipes = UiKit.make("Frame", {
			Name = "RecipePick",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Visible = false,
		}, modal.content)
		local recipeHost = UiKit.make("Frame", {
			Name = "RecipeHost",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(0, U.Touch + U.Gap),
			Size = UDim2.new(1, 0, 1, -U.Touch - U.Gap),
		}, recipes)
		local recipeList: UiRecipes.List? = nil
		local barRefresh: () -> () = function() end
		local options: UiRecipes.Options = {
			own = function()
				return own
			end,
			level = function()
				local levels: { [string]: any } = if own then parse(own:GetAttribute("Areas")) else {}
				return if type(levels.kitchen) == "number" then levels.kitchen else Config.Village.StartLevel
			end,
			current = recipeNow,
			choose = function(_) end,
		}
		local function showMain()
			if recipeList then
				recipeList.destroy()
				recipeList = nil
			end
			recipes.Visible = false
			main.Visible = true
			barRefresh()
		end
		options.choose = function(id)
			override = id
			showMain()
			request({ action = "SetCookRecipe", slot = slot, recipe = id }, nil, function()
				override = nil
				barRefresh()
			end)
		end
		local bar = UiRecipes.bar(main, options, function()
			main.Visible = false
			recipes.Visible = true
			recipeList = UiRecipes.list(recipeHost, options)
		end)
		barRefresh = bar.refresh
		UiKit.button(recipes, {
			Name = "Back",
			Icon = "back",
			Style = "secondary",
			Size = UDim2.fromOffset(U.Touch, U.Touch),
			OnClick = showMain,
		})
		pickLive = function()
			bar.refresh()
			if recipeList then
				recipeList.refresh()
			end
		end
		listHost = UiKit.make("Frame", {
			Name = "List",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(0, U.RecipeBarHeight + U.Gap),
			Size = UDim2.new(1, 0, 1, -U.RecipeBarHeight - U.Gap),
		}, main)
	end
	local list = UiSlimeList.new(listHost, { entries = pickEntries, onTap = spec.choose })
	pickView = list
	list.refresh()
end

-- ===== Sheet pieces =====

local function seat(parent: Instance, id: string?, size: number, position: UDim2, onClick: () -> ()): TextButton
	local button = UiKit.make("TextButton", {
		Name = "Seat",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(size, size),
		Position = position,
	}, parent)
	local slime = findSlime(id)
	if slime then
		local _, show = UiSlimes.portrait(button, slime, size)
		show()
	else
		local _, body = UiKit.skin(button, "Wood", "CardDeep", { Size = UDim2.fromOffset(size, size) })
		UiKit.icon(body, "plus", math.floor(size / 2), {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
		})
	end
	UiKit.feel(button)
	button.Activated:Connect(onClick)
	return button
end

local function rowCard(parent: Instance, height: number, order: number): Frame
	local _, body = UiKit.card(parent, { Size = UDim2.new(1, -8, 0, height), LayoutOrder = order })
	return body
end

local function stockChips(parent: Instance, stock: { [string]: number }, order: { string }, start: number)
	local wrap = UiKit.make("Frame", {
		Name = "Stock",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -8, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = start,
	}, parent)
	UiKit.make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Wraps = true,
		Padding = UDim.new(0, U.Gap),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, wrap)
	for index, item in order do
		local amount = stock[item] or 0
		if amount > 0 then
			UiKit.chip(wrap, item, tostring(amount), index)
		end
	end
	return wrap
end

local function levelOf(area: string): number
	local levels = if own then parse(own:GetAttribute("Areas")) else {}
	local value = levels[area]
	return if type(value) == "number" then value else Config.Village.StartLevel
end

-- How many pairs the program holds at the breeding house's level.
local function breedingPlaces(): number
	return FarmState.breedingCount(levelOf("breeding"))
end

local function structureKey(area: string): string
	local parts: { string } = { area }
	local levels = if own then parse(own:GetAttribute("Areas")) else {}
	table.insert(parts, tostring(levels[area]))
	if area == "breeding" then
		local pairs: { any } = if own then parse(own:GetAttribute("Pairs")) :: any else {}
		for index = 1, math.max(breedingPlaces(), #pairs) do
			local pair = effectivePair(index, pairs[index] or {})
			table.insert(parts, string.format("%d:%s:%s", index, pair.a or "", pair.b or ""))
		end
	end
	return table.concat(parts, "|")
end

local function drawTitle(area: string)
	local bar = sheetHeader
	if not bar then
		return
	end
	UiKit.clear(bar)
	UiKit.icon(bar, area, U.Touch - 4, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5) })
	UiKit.label(bar, areaTitles[area] or area, U.TextHeader, "Brown", {
		Position = UDim2.fromOffset(U.Touch + U.Gap, 0),
		Size = UDim2.new(1, -U.Touch - U.Gap, 0, U.Touch),
	})
end

-- One breeding place: two seats and the heart between. A tap opens the list of free adults; the pick shows at once and
-- the server's answer only confirms it (a refusal toasts and puts the old pair back).
local function breedingRow(scroll: ScrollingFrame, area: string, index: number, pair: { [string]: any }): TextLabel
	local body = rowCard(scroll, U.RowHeight, index)
	local size = U.SeatSize
	local hasA = type(pair.a) == "string" and pair.a ~= ""
	local hasB = type(pair.b) == "string" and pair.b ~= ""
	local function set(a: string, b: string)
		pendingPairs[index] = { a = a, b = b, at = os.clock() }
		renderArea(area)
		request(
			{ action = "SetPair", index = index, a = a ~= "" and a or nil, b = b ~= "" and b or nil },
			nil,
			function()
				pendingPairs[index] = nil
				if activeArea == area then
					renderArea(area)
				end
			end
		)
	end
	local function choose(side: string)
		local has = hasA and hasB
		openPicker({
			area = area,
			kind = "pair",
			slot = index,
			current = if side == "a" then pair.a else pair.b,
			choose = function(slime)
				if has then
					set(if side == "a" then slime.Name else pair.a, if side == "a" then pair.b else slime.Name)
				else
					-- An empty place takes two slimes: the second step leaves out the first.
					openPicker({
						area = area,
						kind = "pair",
						slot = index,
						exclude = slime.Name,
						choose = function(second)
							set(slime.Name, second.Name)
						end,
					})
				end
			end,
		})
	end
	seat(body, pair.a, size, UDim2.fromOffset(0, 0), function()
		choose("a")
	end)
	UiKit.icon(body, "breeding", U.IconNormal + 8, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, size + U.Gap + 24, 0.5, -6),
	})
	local courting = UiKit.label(body, "", U.TextTiny, "BrownSoft", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0, size + U.Gap + 24, 0.5, 14),
		Size = UDim2.fromOffset(60, U.TextTiny + 4),
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	seat(body, pair.b, size, UDim2.fromOffset(size + 2 * U.Gap + 48, 0), function()
		choose("b")
	end)
	if hasA or hasB then
		UiKit.button(body, {
			Name = "Clear",
			Icon = "cross",
			Style = "secondary",
			Size = UDim2.fromOffset(U.Touch, U.Touch),
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.fromScale(1, 0.5),
			OnClick = function()
				set("", "")
			end,
		})
	end
	return courting
end

renderArea = function(area: string)
	local host = sheetContent
	if not host then
		return
	end
	pick, pickView = nil, nil
	UiSlimes.releaseAll()
	UiKit.clear(host)
	drawTitle(area)
	local scroll = UiKit.make("ScrollingFrame", {
		Name = "Scroll",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ScrollBarThickness = 5,
		ScrollBarImageColor3 = UiKit.colour("BrownSoft"),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
	}, host)
	UiKit.make("UIListLayout", {
		Padding = UDim.new(0, U.Gap),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, scroll)
	UiKit.make("UIPadding", { PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 4) }, scroll)
	renderedKey = structureKey(area)
	local courting: { [number]: TextLabel } = {}
	local boxHost: Frame? = nil
	local order = 0
	UiKit.label(scroll, "Lv " .. tostring(levelOf(area)), U.TextNormal, "BrownSoft", { LayoutOrder = order })

	if area == "breeding" then
		local pairs: { any } = if own then parse(own:GetAttribute("Pairs")) :: any else {}
		for index = 1, math.max(breedingPlaces(), #pairs) do
			order += 1
			courting[index] = breedingRow(scroll, area, index, effectivePair(index, pairs[index] or {}))
		end
	elseif table.find(Config.Work.Areas, area) then
		-- The workers are picked at their positions in the world (UiSpots); here only what the box holds.
		order += 1
		boxHost = UiKit.make("Frame", {
			Name = "BoxHost",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -8, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 100,
		}, scroll)
	elseif area == "pantry" then
		boxHost = UiKit.make("Frame", {
			Name = "BoxHost",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -8, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 1,
		}, scroll)
	end

	-- Everything that changes every second: progress, courtship and what the box holds. No portraits are rebuilt.
	local function update()
		if own then
			local pairs: { any } = parse(own:GetAttribute("Pairs")) :: any
			for index, label in courting do
				local pair = pairs[index] or {}
				-- the server says why a set pair waits, so a stuck pair explains itself (the owner saw pairs stop breeding)
				label.Text = if type(pair.courtingUntil) == "number" and pair.courtingUntil > os.time()
					then "Courting"
					elseif type(pair.waiting) == "string" and pair.waiting ~= "" then (
						C.PairWaiting[pair.waiting] or "Waiting"
					)
					else ""
			end
			if boxHost then
				UiKit.clear(boxHost)
				local stock: { [string]: number }
				local kinds: { string }
				if area == "pantry" then
					stock = {}
					for key, value in parse(own:GetAttribute("Storehouse")) do
						stock[key] = value
					end
					for key, value in parse(own:GetAttribute("Fridge")) do
						stock[key] = value
					end
					kinds = {}
					for _, key in Config.Food.RawOrder do
						table.insert(kinds, key)
					end
					for _, key in Config.Food.DishOrder do
						table.insert(kinds, key)
					end
				else
					stock = (parse(own:GetAttribute("Box"))[area] or {}) :: any
					kinds = if area == "kitchen" then Config.Food.DishOrder else Config.Food.RawOrder
				end
				stockChips(boxHost, stock, kinds, 1)
			end
		end
	end
	update()
	live = update
end

-- ===== Opening and closing =====

local function onSheetClosed()
	UiSlimes.releaseAll()
	activePoint, activeArea = nil, nil
	pick, pickView, pickLive, live = nil, nil, nil, nil
	sheetHeader, sheetContent = nil, nil
	renderedKey = ""
end

local function openSheet(area: string, position: Vector3)
	activePoint = position
	activeArea = area
	local modal = UiKit.openModal("sheet", {
		Width = U.SheetWidth,
		Height = U.SheetHeight,
		Bottom = true,
		Dim = 0.8,
		OnClose = onSheetClosed,
	})
	-- openModal closed any open modal (its OnClose cleared this state); set it again for the new one.
	activePoint, activeArea = position, area
	sheetHeader, sheetContent = modal.header, modal.content
	renderArea(area)
end

-- Replicated changes are coalesced; scroll position and the current picker step are kept.
local function refreshAll()
	if refreshPending then
		return
	end
	refreshPending = true
	task.delay(U.RefreshSeconds, function()
		refreshPending = false
		UiSpots.refresh()
		if UiBook.isOpen() then
			UiBook.refresh()
		end
		UiBag.refresh()
		local shown = UiKit.modalId()
		UiFood.refreshDish()
		if pick and pickView and (shown == "pick" or shown == "sheet") then
			pickView.refresh()
			if pickLive then
				pickLive()
			end
			return
		end
		if shown ~= "sheet" or not activeArea then
			return
		end
		if structureKey(activeArea) ~= renderedKey then
			local host = sheetContent
			local before = if host then host:FindFirstChild("Scroll") else nil
			local offset = if before and before:IsA("ScrollingFrame") then before.CanvasPosition else Vector2.zero
			renderArea(activeArea)
			local after = if host then host:FindFirstChild("Scroll") else nil
			if after and after:IsA("ScrollingFrame") then
				task.defer(function()
					after.CanvasPosition = offset
				end)
			end
		elseif live then
			live()
		end
	end)
end

-- ===== World prompts =====

function anchor(inst: Instance): Instance?
	if inst:IsA("Attachment") or inst:IsA("BasePart") then
		return inst
	elseif inst:IsA("Model") then
		return inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart", true)
	end
	return nil
end

function positionOf(inst: Instance): Vector3?
	if inst:IsA("Attachment") then
		return inst.WorldPosition
	elseif inst:IsA("BasePart") then
		return inst.Position
	elseif inst:IsA("Model") then
		return inst:GetPivot().Position
	end
	return nil
end

local modelNames: { [string]: string } = {
	fishing = "FishingPond",
	garden = "Garden",
	kitchen = "Kitchen",
	pantry = "Pantry",
	training = "Training",
	breeding = "Breeding",
}

-- Work areas have no entrance prompt any more (their positions have their own); only the breeding program keeps one.
local manageAreas: { string } = { "breeding" }

-- The area's model on the player's plot (named "<Area>L<level>").
local function areaModel(area: string): Instance?
	local plotId = if own then own:GetAttribute("Plot") else nil
	local map = workspace:FindFirstChild("Map")
	local plot = if map and type(plotId) == "number" then map:FindFirstChild("Plot" .. tostring(plotId)) else nil
	if not plot then
		return nil
	end
	for _, child in plot:GetChildren() do
		if string.match(string.lower(child.Name), "^" .. string.lower(modelNames[area]) .. "l") then
			return child
		end
	end
	return nil
end

-- The marker of one work position (WorkSpot<slot>) inside the area's model.
function findSpot(area: string, slot: number): Instance?
	local model = areaModel(area)
	-- (the stage's marker first: the garden's map keeps an old WorkSpot1 in the middle of its beds)
	local stage = if model and area == "garden" then model:FindFirstChild("AreaStage") else nil
	local found = if stage then stage:FindFirstChild("WorkSpot" .. tostring(slot), true) else nil
	found = found or (if model then model:FindFirstChild("WorkSpot" .. tostring(slot), true) else nil)
	return if found and (found:IsA("BasePart") or found:IsA("Attachment")) then found else nil
end

local function createPrompts(root: Folder)
	local plotId = root:GetAttribute("Plot")
	if type(plotId) ~= "number" or plotId < 1 then
		return
	end
	local map = workspace:FindFirstChild("Map")
	local plot = if map then map:FindFirstChild("Plot" .. tostring(plotId)) else nil
	if not plot then
		return
	end
	for _, area in manageAreas do
		local model: Instance? = nil
		for _, child in plot:GetChildren() do
			if string.match(string.lower(child.Name), "^" .. string.lower(modelNames[area]) .. "l") then
				model = child
				break
			end
		end
		if model and not promptAreas[area] then
			local entrance = model:FindFirstChild("UpgradePoint", true)
				or model:FindFirstChild("Entrance", true)
				or model:FindFirstChild("Gate", true)
			local target = anchor(entrance or model)
			if target then
				local prompt = Instance.new("ProximityPrompt")
				prompt.Name = "VillageManage"
				prompt.ActionText = "Pairs"
				prompt.ObjectText = areaTitles[area]
				prompt.KeyboardKeyCode = Enum.KeyCode.F
				prompt.HoldDuration = C.PromptHoldSeconds
				prompt.MaxActivationDistance = C.PromptDistance
				prompt.RequiresLineOfSight = false
				prompt.Parent = target
				prompt.Triggered:Connect(function()
					local position = positionOf(target)
					if position then
						openSheet(area, position)
					end
				end)
				table.insert(prompts, prompt)
				promptAreas[area] = true
			end
		end
	end
end

-- ===== Binding to the player's village =====

local function watchSlime(inst: Instance)
	if inst:IsA("Configuration") and not slimeConnections[inst] then
		slimeConnections[inst] = inst.AttributeChanged:Connect(function(name)
			if watched[name] then
				refreshAll()
			end
		end)
		UiSlimes.prewarm(inst.Parent)
		refreshAll()
	end
end

local function watchFolder(root: Folder)
	local folder = root:FindFirstChild("Slimes")
	if not folder or not folder:IsA("Folder") then
		return
	end
	for _, inst in folder:GetChildren() do
		watchSlime(inst)
	end
	table.insert(rootConnections, folder.ChildAdded:Connect(watchSlime))
	table.insert(
		rootConnections,
		folder.ChildRemoved:Connect(function(inst)
			local connection = slimeConnections[inst]
			if connection then
				connection:Disconnect()
				slimeConnections[inst] = nil
			end
			refreshAll()
		end)
	)
end

local function bind(root: Folder?)
	for _, prompt in prompts do
		prompt:Destroy()
	end
	table.clear(prompts)
	table.clear(promptAreas)
	for _, conn in rootConnections do
		conn:Disconnect()
	end
	table.clear(rootConnections)
	for _, conn in slimeConnections do
		conn:Disconnect()
	end
	table.clear(slimeConnections)
	own = root
	UiKit.closeModal(true)
	UiSpots.clear()
	table.clear(pendingPairs)
	UiHud.refresh(root)
	if not root then
		UiHud.setVisible(false)
		return
	end
	-- The folder can arrive before its Plot attribute and Slimes folder.
	table.insert(
		rootConnections,
		root:GetAttributeChangedSignal("Plot"):Connect(function()
			if own == root then
				bind(root)
			end
		end)
	)
	if type(root:GetAttribute("Plot")) ~= "number" or (root:GetAttribute("Plot") :: number) < 1 then
		UiHud.setVisible(false)
		return
	end
	UiHud.setVisible(true)
	for _, attribute in
		{
			"Coins",
			"CoinCap",
			"StorehouseCap",
			"Storehouse",
			"Fridge",
			"Counter",
			"Population",
			"Limit",
			"VillageLevel",
			"VillageUpgrades",
		}
	do
		table.insert(
			rootConnections,
			root:GetAttributeChangedSignal(attribute):Connect(function()
				if own == root then
					UiHud.refresh(root)
					refreshAll()
				end
			end)
		)
	end
	for _, attribute in { "Rewards", "RewardsReady", "LuckUntil", "RewardsOpen", "Wheel", "WheelSpins", "IndexReady" } do
		table.insert(
			rootConnections,
			root:GetAttributeChangedSignal(attribute):Connect(function()
				if own == root then
					UiHud.rewards(root)
					UiRewards.refresh()
				end
			end)
		)
	end
	-- The Index paid for a slime found for the first time (server/Rewards): a short toast with the coin and the number.
	local village: Folder = root
	local function gift(): (number, number)
		local data = parse(village:GetAttribute("IndexGift"))
		return if type(data.n) == "number" then data.n else 0, if type(data.coins) == "number" then data.coins else 0
	end
	local seen = gift()
	-- (the player's or the village's level rising: its music; joining or a reload only sets where it stands)
	for _, attribute in { "PlayerLevel", "VillageLevel" } do
		local was = village:GetAttribute(attribute)
		table.insert(
			rootConnections,
			village:GetAttributeChangedSignal(attribute):Connect(function()
				local now = village:GetAttribute(attribute)
				if own == village and type(was) == "number" and type(now) == "number" and now > was then
					SoundKit.stinger("level_up")
				end
				was = now
			end)
		)
	end
	table.insert(
		rootConnections,
		village:GetAttributeChangedSignal("IndexGift"):Connect(function()
			local n, coins = gift()
			if own == village and n > seen then
				seen = n
				SoundKit.stinger("new_slime")
				if coins > 0 then
					-- (the owner, 2026-11-16: the find's coins are seen flying home, not only read)
					local toast = UiKit.toast("New slime! +" .. UiKit.money(coins), "coins")
					if toast then
						UiKit.coinFly(toast, coins)
					end
				end
			end
		end)
	)
	for _, attribute in { "Work", "Pairs", "Areas", "Box", "GearBag", "Materials" } do
		table.insert(
			rootConnections,
			root:GetAttributeChangedSignal(attribute):Connect(function()
				if attribute == "Work" then
					UiSpots.refresh()
				end
				refreshAll()
			end)
		)
	end
	watchFolder(root)
	UiSlimes.prewarm(root)
	UiSpots.refresh()
	table.insert(
		rootConnections,
		root.ChildAdded:Connect(function(child)
			if child.Name == "Slimes" then
				watchFolder(root)
				UiSlimes.prewarm(root)
				refreshAll()
			end
		end)
	)
	createPrompts(root)
end

function VillageUI.start()
	local gui = Instance.new("ScreenGui")
	gui.Name = "GooVillageUI"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false
	gui.DisplayOrder = 5
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = player:WaitForChild("PlayerGui")
	local root = UiKit.mount(gui)

	local book: UiBook.Context = {
		own = function()
			return own
		end,
		request = request,
	}
	UiBook.start(book)
	UiHud.start(root, function()
		UiBook.open(book)
	end, function(place: string)
		UiMarket.travel(place)
	end, function()
		UiRewards.open()
	end, function()
		UiBag.open({
			own = function()
				return own
			end,
		})
	end, function()
		UiArena.open()
	end, function()
		UiFeedback.open()
	end)
	UiFeedback.start()

	-- the daily check-in, quests and online gifts: the trophy's badge, the luck chip and the open sheet's clocks
	UiRewards.start({
		own = function()
			return own
		end,
		request = request,
		ask = ask,
		shop = function(tab: string)
			UiShop.open(tab)
		end,
	})
	UiEvents.start(function()
		return own
	end)
	task.spawn(function()
		while gui.Parent do
			UiHud.rewards(own)
			UiRewards.refresh()
			task.wait(1)
		end
	end)

	-- A treasure chest this player opened (server/Treasure): the burst where it lay, a toast and its coins flying home.
	task.spawn(function()
		local remotes = ReplicatedStorage:WaitForChild("Remotes")
		local chests = remotes:WaitForChild(Config.World.Chests.Remote)
		if not chests:IsA("RemoteEvent") then
			return
		end
		chests.OnClientEvent:Connect(function(data: any)
			if type(data) ~= "table" or type(data.coins) ~= "number" then
				return
			end
			if typeof(data.at) == "Vector3" then
				local colour = Color3.fromHex(Config.World.Chests.BurstColour)
				local core = { math.floor(colour.R * 255), math.floor(colour.G * 255), math.floor(colour.B * 255) }
				pcall(
					VfxLib.play,
					Config.World.Chests.Burst,
					data.at,
					{ palette = { light = core, glow = { { 255, 255, 255 }, core } } }
				)
			end
			SoundKit.play("chest", if typeof(data.at) == "Vector3" then data.at else nil)
			-- (a chest's Recruit Token rides on the same line: the toast is one at a time)
			local token = if type(data.tokens) == "number" and data.tokens > 0
				then " +" .. data.tokens .. " Token"
				else ""
			local toast = UiKit.toast("Treasure! +" .. UiKit.money(data.coins) .. token, "coins")
			if toast then
				UiKit.coinFly(toast, data.coins)
			end
		end)
	end)

	UiSpots.start({
		own = function()
			return own
		end,
		find = findSpot,
		open = openWorkPick,
		title = function(area)
			return areaTitles[area]
		end,
	})

	UiSquad.start(function()
		return own
	end)

	-- the tutorial and the intros, drawn over the HUD's edges (the server says what to show)
	UiGuide.start({
		own = function()
			return own
		end,
	})

	local world = workspace:WaitForChild("Villages")
	local id = tostring(player.UserId)
	local function changed(child: Instance)
		if child.Name == id and child:IsA("Folder") then
			bind(child)
		end
	end
	local existing = world:FindFirstChild(id)
	if existing and existing:IsA("Folder") then
		bind(existing)
	end
	world.ChildAdded:Connect(changed)
	world.ChildRemoved:Connect(function(child)
		if child == own then
			bind(nil)
		end
	end)
	task.spawn(function()
		while gui.Parent do
			if activePoint then
				local character = player.Character
				local part = if character then character:FindFirstChild("HumanoidRootPart") else nil
				if part and part:IsA("BasePart") and (part.Position - activePoint).Magnitude > C.SheetWalkAwayStuds then
					UiKit.closeModal()
				end
			end
			if
				own
				and type(own:GetAttribute("Plot")) == "number"
				and (own:GetAttribute("Plot") :: number) > 0
				and #prompts < #manageAreas
			then
				createPrompts(own)
			end
			-- Markers appear as the map streams in and as slots open.
			UiSpots.refresh()
			task.wait(C.FarUpdateSeconds)
		end
	end)
end

return VillageUI
