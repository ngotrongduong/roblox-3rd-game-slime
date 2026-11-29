--!strict
-- The Slime Dungeon's screens (the owner, 2026-11-04). The world is the menu: the portal beside the player's own gate takes
-- the prompt (the other players' portals are switched off for this client) and opens a bottom sheet to choose the teams and
-- the level; inside the arena the screen keeps a small plate at the top (wave, level, monsters left), the run's drops under
-- it, Home and Leave buttons at the right edge and a short banner at each wave; when the run ends a card at the top says Victory or
-- Defeated with the drops and the buttons for the next try. The middle of the screen stays empty. Everything is read from
-- what the server publishes (the player's Dungeon* attributes, the village folder) and asked through Remotes.Village; the
-- server decides, so a button it would refuse is greyed or answered with a short line.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local DungeonRules = require(ReplicatedStorage.Shared.Dungeon)
local ZombieRules = require(ReplicatedStorage.Shared.Zombies)
local TierPlate = require(ReplicatedStorage.Shared.TierPlate)
local ZoneFights = require(ReplicatedStorage.Shared.ZoneFights)
local UiHud = require(script.Parent.UiHud)
local UiKit = require(script.Parent.UiKit)
local UiSlimes = require(script.Parent.UiSlimes)
local UiTeams = require(script.Parent.UiTeams)
local ZombieTeams = require(script.Parent.ZombieTeams)

local D = Config.Dungeon
local W = Config.World
local P = D.View
local U = Config.Ui
local Z = Config.Zombies
local V = Z.View
local FULL = UDim2.fromScale(1, 1)
local player = Players.LocalPlayer

type Context = UiTeams.Context
type Row = {
	root: Frame,
	portraits: Frame,
	key: string,
	body: Frame,
	mark: GuiObject,
	away: GuiObject?,
	awayState: string,
}

local UiDungeon = {}
local ctx: Context? = nil
local layer: Frame? = nil
local plateWave: TextLabel? = nil
local plateLevel: TextLabel? = nil
local plateLeft: TextLabel? = nil
local dropsHost: Frame? = nil
local leaveButton: TextButton? = nil
local endCard: Frame? = nil
local endTitle: TextLabel? = nil
local endDrops: Frame? = nil
local endButtons: Frame? = nil
local bannerGroup: CanvasGroup? = nil
local bannerLabel: TextLabel? = nil
local bannerScale: UIScale? = nil
local bannerToken = 0
-- the boss bar at the top of the screen: one set of objects, shown for the Mini or Local Boss in play
local bossRoot: Frame? = nil
local bossName: TextLabel? = nil
local bossFill: Frame? = nil
local bossTicks: { Frame } = {}
local bossNode: Instance? = nil
local bossLink: RBXScriptConnection? = nil
local dropsText = ""
local endKey = ""
local shownPhase = ""
local busy = false
local leaveSureUntil = 0
local refreshPending = false
local bound: { [ProximityPrompt]: boolean } = setmetatable({}, { __mode = "k" }) :: any
-- the dungeon last picked at the gate: the sheet opens on it again
local pickedMap: string = D.MapOrder[1]

local function context(): Context
	assert(ctx, "UiDungeon.start first")
	return ctx
end

local function merged(base: UiKit.Props, extra: UiKit.Props?): UiKit.Props
	if extra then
		for key, value in extra do
			base[key] = value
		end
	end
	return base
end

-- ===== What the server published =====

local function phase(): string
	local value = player:GetAttribute("DungeonPhase")
	return if type(value) == "string" then value else ""
end

local function numberAttribute(name: string, default: number): number
	local value = player:GetAttribute(name)
	return if type(value) == "number" and value == value then value else default
end

-- The run's drops so far: item -> amount.
local function ledger(): { [string]: number }
	local text = player:GetAttribute("DungeonLedger")
	if type(text) ~= "string" or text == "" then
		return {}
	end
	local ok, decoded = pcall(function()
		return HttpService:JSONDecode(text)
	end)
	if not ok or type(decoded) ~= "table" then
		return {}
	end
	local found: { [string]: number } = {}
	for item, amount in decoded do
		if type(item) == "string" and type(amount) == "number" and amount > 0 then
			found[item] = amount
		end
	end
	return found
end

-- ===== Pictures of the drops =====

-- A drop as a picture: coins and food with the owner's pictures, a material with its own `icon` once it exists. A material
-- without one yet gets a plain rounded tile with its short name (a stand-in, never the final look).
function UiDungeon.dropIcon(parent: Instance?, item: string, size: number, props: UiKit.Props?): GuiObject
	if item == "coins" or item == "food" then
		return UiKit.icon(parent, item, size, props)
	end
	local entry: any = (D.Materials :: any)[item]
	local icon: any = if entry then entry.icon else nil
	local image: string? = nil
	if type(icon) == "number" and icon > 0 then
		image = "rbxassetid://" .. tostring(icon)
	elseif type(icon) == "string" and icon ~= "" then
		image = icon
	end
	if image then
		return UiKit.make(
			"ImageLabel",
			merged({
				Name = item,
				BackgroundTransparency = 1,
				Image = image,
				ScaleType = Enum.ScaleType.Fit,
				Size = UDim2.fromOffset(size, size),
			}, props),
			parent
		)
	end
	local tile = UiKit.make(
		"Frame",
		merged({
			Name = item,
			BackgroundColor3 = UiKit.colour("CardDeep"),
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(size, size),
		}, props),
		parent
	)
	UiKit.make("UICorner", { CornerRadius = UDim.new(0.25, 0) }, tile)
	UiKit.make("UIStroke", { Color = UiKit.colour("BrownSoft"), Thickness = 1 }, tile)
	UiKit.make("UIPadding", {
		PaddingLeft = UDim.new(0, 1),
		PaddingRight = UDim.new(0, 1),
	}, tile)
	local name = UiKit.label(tile, if entry and entry.short then entry.short else item, U.TextTiny, "Brown", {
		Size = FULL,
		TextScaled = true,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextTruncate = Enum.TextTruncate.None,
	})
	UiKit.make("UITextSizeConstraint", { MaxTextSize = U.TextTiny, MinTextSize = 5 }, name)
	return tile
end

-- A drop and its number on a small wooden plate (a run's winnings, a range on the gate sheet).
local function dropChip(parent: Instance, item: string, text: string, order: number): Frame
	local height = P.DropChip
	local box, body = UiKit.skin(parent, "Wood", "Card", {
		Name = item,
		Size = UDim2.fromOffset(P.DropIcon + 22 + #text * 8, height),
		LayoutOrder = order,
	})
	UiKit.make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, body)
	UiDungeon.dropIcon(body, item, P.DropIcon, { LayoutOrder = 1 })
	UiKit.label(body, text, U.TextSmall, "Brown", {
		Name = "Value",
		LayoutOrder = 2,
		Size = UDim2.new(1, -P.DropIcon - 4, 1, 0),
	})
	return box
end

-- Fills a wrapping row with the run's drops in their order (nothing when there are none).
local function fillDrops(host: Frame, drops: { [string]: number })
	UiKit.clear(host)
	for index, item in D.DropOrder do
		local amount = drops[item]
		if amount then
			dropChip(host, item, tostring(amount), index)
		end
	end
end

-- What a run can drop, as a range for each item: a dungeon's from DungeonRules.dropTable (its map at `level`), a zone's
-- (`mapId` nil) from the drop lines of its monsters.
local function dropRanges(map: any, mapId: string?, level: number): { [string]: string }
	local found: { [string]: { number } } = {}
	if mapId then
		found = DungeonRules.dropTable(mapId, level)
	else
		for _, def in map.monsters do
			for _, line in def.drops do
				local seen = found[line.item]
				if seen then
					seen[1], seen[2] = math.min(seen[1], line.min), math.max(seen[2], line.max)
				else
					found[line.item] = { line.min, line.max }
				end
			end
		end
	end
	local out: { [string]: string } = {}
	for item, range in found do
		out[item] = if range[1] == range[2] then tostring(range[1]) else range[1] .. "-" .. range[2]
	end
	return out
end

-- ===== The gate sheet =====

local function teamsOpen(): number
	local own = context().own()
	local level = if own then own:GetAttribute("VillageLevel") else nil
	return ZombieRules.teamsOpen(if type(level) == "number" then level else 1, ZombieTeams.extra())
end

local function slimeById(id: string): Configuration?
	local own = context().own()
	local folder = if own then own:FindFirstChild("Slimes") else nil
	local found = if folder then folder:FindFirstChild(id) else nil
	return if found and found:IsA("Configuration") then found else nil
end

local function teamRow(scroll: Instance, index: number, onTap: () -> ()): Row
	local root, body = UiKit.card(scroll, { Size = UDim2.new(1, -8, 0, P.TeamRowHeight), LayoutOrder = 10 + index })
	UiKit.label(body, tostring(index), U.TextNormal, "Brown", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(16, U.Touch),
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	local portraits = UiKit.make("Frame", {
		Name = "Portraits",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 18, 0.5, 0),
		Size = UDim2.fromOffset(P.TeamPortrait * Z.TeamSize + 2 * (Z.TeamSize - 1), P.TeamPortrait),
	}, body)
	UiKit.make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 2),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, portraits)
	-- the sword shows on the teams that will go
	local mark = UiKit.icon(body, "attack", U.IconNormal, {
		Name = "Going",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(1, 0.5),
		Visible = false,
	})
	UiKit.feel(
		UiKit.make("TextButton", {
			Name = "Tap",
			BackgroundTransparency = 1,
			Text = "",
			Size = FULL,
			ZIndex = 20,
		}, root),
		root
	).Activated
		:Connect(onTap)
	return { root = root, portraits = portraits, key = "", body = body, mark = mark, away = nil, awayState = "" }
end

-- `zone`: the sheet of a zone of the big world (docs/WORLD.md §7): its own name, level and drops, and no level to choose.
local function openGate(point: Vector3, zone: string?)
	local c = context()
	if phase() ~= "" then
		return
	end
	-- (the depth is shared by the four dungeons: every level up to the checkpoint above the best is open; the sheet starts
	-- on the one after the best)
	local best = numberAttribute("DungeonBest", 0)
	local top = DungeonRules.maxOpen(best)
	local level = math.clamp(best + 1, D.FirstLevel, top)
	local selected: { [number]: boolean } = {}
	local picked = false
	local busyEnter = false
	local rows: { [number]: Row } = {}
	local tick: () -> () = function() end
	local modal = c.open("dungeon", P.GateSheetHeight, function()
		tick()
	end, point, (if zone then W.PromptRangeStuds else D.Portal.PromptRangeStuds) * 1.3)

	-- the title and the list of what drops follow the dungeon picked in the tabs above the list
	UiKit.icon(modal.header, "dungeon", U.Touch - 12, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
	})
	local title = UiKit.label(modal.header, "", U.TextHeader, "Brown", {
		Position = UDim2.fromOffset(U.Touch + U.Gap - 6, 0),
		Size = UDim2.new(1, -U.Touch - U.Gap + 6, 0, U.Touch),
	})
	local shownMap = ""

	local scroll = UiKit.make("ScrollingFrame", {
		Name = "Scroll",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, -U.Touch - U.Gap),
		ScrollBarThickness = 5,
		ScrollBarImageColor3 = UiKit.colour("BrownSoft"),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ScrollingDirection = Enum.ScrollingDirection.Y,
	}, modal.content)
	UiKit.make("UIListLayout", { Padding = UDim.new(0, U.Gap), SortOrder = Enum.SortOrder.LayoutOrder }, scroll)
	UiKit.make("UIPadding", { PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 4) }, scroll)

	-- the four dungeons, one tab each (a zone of the big world names its own)
	if not zone then
		local tabs: { { id: string, text: string?, icon: string? } } = {}
		for _, id in D.MapOrder do
			table.insert(tabs, { id = id, text = (D.Maps :: any)[id].short })
		end
		UiKit.segmented(scroll, tabs, pickedMap, function(id: string)
			pickedMap = id
			tick()
		end, { LayoutOrder = -1 })
	end

	-- what the dungeon gives, as a plain list in two columns: picture, name, how many (the owner, 2026-11-04: a list,
	-- not a framed plate each)
	local drops = UiKit.make("Frame", {
		Name = "Drops",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -8, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 0,
	}, scroll)
	UiKit.make("UIGridLayout", {
		CellSize = UDim2.new(0.5, -U.Gap / 2, 0, P.DropRow),
		CellPadding = UDim2.fromOffset(U.Gap, 2),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, drops)
	local function showMap(mapId: string)
		shownMap = mapId .. ":" .. level
		local map: any = (D.Maps :: any)[mapId]
		if zone then
			local _, place = ZoneFights.zone(zone)
			map = { name = place.name, monsters = ZoneFights.dropDefs(zone) }
		end
		local own = if zone then 0 else numberAttribute("DungeonMapBest_" .. mapId, 0)
		title.Text = if own > 0 then map.name .. "   Best " .. own else map.name
		UiKit.clear(drops)
		local ranges = dropRanges(map, if zone then nil else mapId, level)
		for order, item in D.DropOrder do
			if ranges[item] then
				local entry: any = (D.Materials :: any)[item]
				local line =
					UiKit.make("Frame", { Name = item, BackgroundTransparency = 1, LayoutOrder = order }, drops)
				UiDungeon.dropIcon(line, item, P.DropIcon, {
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.fromScale(0, 0.5),
				})
				UiKit.label(line, if entry then entry.name else item, U.TextSmall, "Brown", {
					Position = UDim2.fromOffset(P.DropIcon + 6, 0),
					Size = UDim2.new(1, -P.DropIcon - 6 - P.DropRangeWidth, 1, 0),
				})
				UiKit.label(line, ranges[item], U.TextSmall, "BrownSoft", {
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.fromScale(1, 0),
					Size = UDim2.new(0, P.DropRangeWidth, 1, 0),
					TextXAlignment = Enum.TextXAlignment.Right,
				})
			end
		end
	end

	local function usable(index: number): boolean
		local team = ZombieTeams.get(index)
		return team ~= nil and #team.members > 0 and team.state == "home"
	end

	for index = 1, Z.Teams do
		rows[index] = teamRow(scroll, index, function()
			if usable(index) then
				if selected[index] then
					selected[index] = nil
				else
					-- (a run takes at most RunTeams: with one, a tap moves the pick to this team)
					local count = 0
					for _ in selected do
						count += 1
					end
					if count >= D.RunTeams then
						table.clear(selected)
					end
					selected[index] = true
				end
				tick()
			else
				local team = ZombieTeams.get(index)
				UiKit.toast(c.reason(if team and #team.members > 0 then "TEAM_OUT" else "NO_MEMBERS"))
			end
		end)
	end

	-- the bottom bar: the level stepper (arrows and "Lv n") and Enter
	local bar = UiKit.make("Frame", {
		Name = "Bar",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, U.Touch),
	}, modal.content)
	local levelLabel: TextLabel
	local lower: TextButton
	local higher: TextButton
	local function setLevel(next: number)
		level = math.clamp(next, D.FirstLevel, top)
		tick()
	end
	lower = UiKit.button(bar, {
		Name = "Lower",
		Icon = "back",
		Style = "secondary",
		Size = UDim2.fromOffset(P.StepperButton, U.Touch),
		OnClick = function()
			setLevel(level - 1)
		end,
	})
	levelLabel = UiKit.label(bar, "", U.TextHeader, "Brown", {
		Position = UDim2.fromOffset(P.StepperButton, 0),
		Size = UDim2.fromOffset(P.StepperLabel, U.Touch),
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	higher = UiKit.button(bar, {
		Name = "Higher",
		Icon = "back",
		Style = "secondary",
		Size = UDim2.fromOffset(P.StepperButton, U.Touch),
		Position = UDim2.fromOffset(P.StepperButton + P.StepperLabel, 0),
		OnClick = function()
			setLevel(level + 1)
		end,
	})
	-- (the one arrow picture points left; the right button turns it round. The turn goes on the button's Visual canvas
	-- group: an image inside a CanvasGroup is drawn unturned, whatever its own Rotation)
	local turned = higher:FindFirstChild("Visual")
	if turned and turned:IsA("GuiObject") then
		turned.Rotation = 180
	end
	lower.Visible = zone == nil
	higher.Visible = zone == nil
	local enter: TextButton
	enter = UiKit.button(bar, {
		Name = "Enter",
		Text = "Enter",
		Style = "primary",
		Size = UDim2.fromOffset(P.EnterWidth, U.Touch),
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Enabled = false,
		OnClick = function()
			if busyEnter then
				return
			end
			local teams: { number } = {}
			for index in selected do
				table.insert(teams, index)
			end
			table.sort(teams)
			if #teams == 0 then
				return
			end
			busyEnter = true
			UiKit.setEnabled(enter, false)
			task.spawn(function()
				local ok, why = c.ask(
					if zone
						then { action = "DungeonEnter", zone = zone, teams = teams }
						else { action = "DungeonEnter", level = level, map = pickedMap, teams = teams }
				)
				busyEnter = false
				if ok then
					if UiKit.modalId() == "dungeon" then
						UiKit.closeModal()
					end
					-- the intro that pointed here is done with
					local own = c.own()
					if own and own:GetAttribute("GuideId") == "dungeon" then
						c.ask({ action = "GuideSkip" })
					end
				else
					UiKit.toast(c.reason(why))
				end
			end)
		end,
	})

	tick = function()
		if phase() ~= "" then
			UiKit.closeModal()
			return
		end
		local open = teamsOpen()
		for index, row in rows do
			local team = ZombieTeams.get(index)
			row.root.Visible = index <= open and team ~= nil
			if team and row.root.Visible then
				local key = table.concat(team.members, ",")
				if key ~= row.key then
					row.key = key
					for _, child in row.portraits:GetChildren() do
						if child:IsA("GuiObject") then
							UiSlimes.park(child)
						end
					end
					UiKit.clear(row.portraits)
					local order = 0
					for _, id in team.members do
						local slime = slimeById(id)
						if slime then
							order += 1
							local _, show = UiSlimes.portrait(
								row.portraits,
								slime,
								P.TeamPortrait,
								{ LayoutOrder = order },
								"card",
								true
							)
							show()
						end
					end
				end
				local ready = usable(index)
				if not ready then
					selected[index] = nil
				end
				-- the team's state shows when it is out (a team that is empty shows nothing)
				local away = team.state ~= "home" and #team.members > 0
				local state = if away then (V.StateIcons :: any)[team.state] or V.StateIcons.going else ""
				if state ~= row.awayState then
					row.awayState = state
					if row.away then
						row.away:Destroy()
						row.away = nil
					end
					if state ~= "" then
						row.away = UiKit.icon(row.body, state, U.IconNormal, {
							Name = "Away",
							AnchorPoint = Vector2.new(1, 0.5),
							Position = UDim2.fromScale(1, 0.5),
						})
					end
				end
				row.mark.Visible = selected[index] == true
				UiKit.setFill(row.root, if selected[index] then "GoldLight" elseif ready then "Card" else "CardDeep")
			end
		end
		-- the first team that can go is chosen at the start
		if not picked then
			for index = 1, open do
				if usable(index) then
					selected[index] = true
					picked = true
					break
				end
			end
			if picked then
				tick()
				return
			end
		end
		top = DungeonRules.maxOpen(numberAttribute("DungeonBest", 0))
		level = math.clamp(level, D.FirstLevel, top)
		local mapId = if zone then (W.Zones :: any)[zone].map else pickedMap
		if mapId .. ":" .. level ~= shownMap then
			showMap(mapId)
		end
		levelLabel.Text = "Lv " .. (if zone then ZoneFights.level(zone) else level)
		UiKit.setEnabled(lower, level > D.FirstLevel)
		UiKit.setEnabled(higher, level < top)
		UiKit.setEnabled(enter, next(selected) ~= nil and not busyEnter)
	end
	tick()
end

-- ===== The portals =====

-- Why this player may not go in yet (Dungeon.entryBlock, read from what the village folder shows): "FEW_SLIMES",
-- "VILLAGE_LEVEL" or nil. The server checks the same.
local function entryBlock(): string?
	local own = context().own()
	local folder = if own then own:FindFirstChild("Slimes") else nil
	local level = if own then own:GetAttribute("VillageLevel") else nil
	if not folder or #folder:GetChildren() < D.EnterMinSlimes then
		return "FEW_SLIMES"
	elseif type(level) ~= "number" or level < D.EnterMinVillageLevel then
		return "VILLAGE_LEVEL"
	end
	return nil
end

-- The one portal in the Market (everyone's; each player goes to their own arena): its prompt opens the gate sheet, or says
-- in one line what is missing while a lock hangs over the ring. Called every GateWatchSeconds: the portal streams in with
-- the map.
local function watchPortals()
	local folder = workspace:FindFirstChild("DungeonPortals")
	if not folder then
		return
	end
	local free = phase() == ""
	local locked = entryBlock() ~= nil
	for _, portal in folder:GetChildren() do
		local trigger = portal:FindFirstChild("PortalTrigger")
		local prompt = if trigger then trigger:FindFirstChild("DungeonPrompt") else nil
		if trigger and trigger:IsA("BasePart") and prompt and prompt:IsA("ProximityPrompt") then
			if not bound[prompt] then
				bound[prompt] = true
				prompt.Triggered:Connect(function()
					local why = entryBlock()
					if why then
						UiKit.toast(context().reason(why))
					else
						openGate(trigger.Position)
					end
				end)
			end
			prompt.Enabled = free
			prompt.ActionText = if locked then "Locked" else "Enter"
			-- the lock: a picture over the ring, drawn for this player only (a client-made billboard)
			local lock = trigger:FindFirstChild("DungeonLock")
			if locked and not lock then
				local board = Instance.new("BillboardGui")
				board.Name = "DungeonLock"
				board.Size = UDim2.fromOffset(D.Portal.LockPixels, D.Portal.LockPixels)
				board.AlwaysOnTop = false
				board.LightInfluence = 0
				board.MaxDistance = D.Portal.LockShowStuds
				UiKit.icon(board, "lock", D.Portal.LockPixels, { Size = FULL })
				board.Parent = trigger
			elseif lock and not locked then
				lock:Destroy()
			end
		end
	end
end

-- ===== The zones of the big world =====

-- The zones this player has won and when (server time), read from the attributes the server publishes.
local function zonesWon(): { [string]: number }
	local won = {}
	for id in W.Zones :: { [string]: any } do
		local at = player:GetAttribute(W.Attribute .. id)
		if type(at) == "number" and at > 0 then
			won[id] = at
		end
	end
	return won
end

-- A zone's anchor (server/ZoneGuards), once it has streamed in.
local function zoneAnchor(zone: string): Instance?
	local folder = workspace:FindFirstChild(W.Folder)
	return if folder then folder:FindFirstChild(zone) else nil
end

-- When the zone's guard was last beaten on this server, by anyone (its anchor's FellAt: the guard is the whole server's).
local function fellAt(anchor: Instance?): number?
	local at = if anchor then anchor:GetAttribute("FellAt") else nil
	return if type(at) == "number" then at else nil
end

-- Every zone's prompt opens its sheet, or says in one line why not (resting, locked); the seal of a gate of the Heart lets
-- this player through once its boss is won (the server's real check is the Heart's own), and wears a lock until then.
-- Called every GateWatchSeconds: anchors and seals stream in with the map.
local function watchZones()
	local free = phase() == ""
	local won = zonesWon()
	local now = math.floor(workspace:GetServerTimeNow())
	local folder = workspace:FindFirstChild(W.Folder)
	for _, anchor in if folder then folder:GetChildren() else {} do
		local zone = anchor:GetAttribute("Zone")
		local prompt = anchor:FindFirstChild("ZonePrompt")
		if anchor:IsA("BasePart") and type(zone) == "string" and prompt and prompt:IsA("ProximityPrompt") then
			if not bound[prompt] then
				bound[prompt] = true
				prompt.Triggered:Connect(function()
					local why =
						ZoneFights.block(zonesWon(), zone, math.floor(workspace:GetServerTimeNow()), fellAt(anchor))
					if why then
						UiKit.toast(context().reason(why))
					else
						openGate(anchor.Position, zone)
					end
				end)
			end
			prompt.Enabled = free
			local why = ZoneFights.block(won, zone, now, fellAt(anchor))
			if why == "ZONE_RESTING" then
				local left = ZoneFights.backIn(won, zone, now, fellAt(anchor))
				prompt.ActionText = string.format("Resting %d:%02d", left // 60, left % 60)
			else
				prompt.ActionText = if why then "Locked" else "Fight"
			end
		end
	end
	local gates = workspace:FindFirstChild(W.GateFolder)
	for _, seal in if gates then gates:GetChildren() else {} do
		local zone = seal:GetAttribute("Zone")
		if seal:IsA("BasePart") and type(zone) == "string" then
			local open = won[zone] ~= nil
			seal.CanCollide = not open
			local lock = seal:FindFirstChild("ZoneLock")
			if not open and not lock then
				local board = Instance.new("BillboardGui")
				board.Name = "ZoneLock"
				board.Size = UDim2.fromOffset(W.Seal.LockPixels, W.Seal.LockPixels)
				board.StudsOffsetWorldSpace = Vector3.new(0, W.Seal.LockHeight - W.Seal.Lift - W.Seal.Height / 2, 0)
				board.AlwaysOnTop = false
				board.LightInfluence = 0
				board.MaxDistance = W.Seal.LockShowStuds
				UiKit.icon(board, "lock", W.Seal.LockPixels, { Size = FULL })
				board.Parent = seal
			elseif lock and open then
				lock:Destroy()
			end
		end
	end
end

-- ===== The arena screen =====

local function setLabel(button: GuiButton, text: string)
	local label = button:FindFirstChild("Label", true)
	if label and label:IsA("TextLabel") then
		label.Text = text
	end
end

-- One request of a run (Leave, Next, Replay); a refusal is a short line.
local function request(action: string)
	if busy then
		return
	end
	busy = true
	task.spawn(function()
		local c = context()
		local ok, why = c.ask({ action = action })
		busy = false
		if not ok then
			UiKit.toast(c.reason(why))
		end
	end)
end

local function endButton(
	parent: Instance,
	name: string,
	text: string,
	icon: string?,
	style: string,
	order: number,
	onClick: () -> ()
)
	return UiKit.button(parent, {
		Name = name,
		Text = text,
		Icon = icon,
		Style = style,
		Size = UDim2.fromScale(0, 1),
		LayoutOrder = order,
		OnClick = onClick,
	})
end

-- The end card: the title, the drops of the run and the buttons of the next try. Drawn again only when the end changes.
local function drawEnd(current: string)
	local card, title, dropsFrame, buttons = endCard, endTitle, endDrops, endButtons
	if not (card and title and dropsFrame and buttons) then
		return
	end
	local victory = current == "VICTORY"
	local key = current
		.. ":"
		.. tostring(numberAttribute("DungeonLevel", 0))
		.. ":"
		.. tostring(numberAttribute("DungeonBest", 0))
	if key ~= endKey then
		endKey = key
		-- (a zone of the big world has no next level, and rests once won: only a lost fight is tried again, and not one
		-- lost because another player beat the guard first: it is down for everyone now)
		local zone = player:GetAttribute("DungeonZone")
		local inZone = type(zone) == "string" and zone ~= ""
		local anchor = if inZone then zoneAnchor(zone) else nil
		local fell = if victory then nil else fellAt(anchor)
		local taken = fell ~= nil and ZoneFights.restLeft(zone, fell, math.floor(workspace:GetServerTimeNow())) > 0
		title.Text = if victory then "Victory!" elseif taken then "Too late!" else "Defeated"
		title.TextColor3 = UiKit.colour(if victory then "Green" else "Red")
		if taken and anchor then
			UiKit.toast(tostring(anchor:GetAttribute("TakenBy") or "Someone") .. " beat the guard first!")
		end
		UiKit.clear(buttons)
		local canReplay = not (inZone and (victory or taken))
		-- (Next Level is there while a level above is open; Next Checkpoint when the checkpoint is further than that)
		local level = numberAttribute("DungeonLevel", D.FirstLevel)
		local best = numberAttribute("DungeonBest", 0)
		local hasNext = victory and not inZone and level < DungeonRules.maxOpen(best)
		local hasJump = hasNext and DungeonRules.nextCheckpoint(level, best) > level + 1
		local count = (if hasNext then 1 else 0) + (if hasJump then 1 else 0) + (if canReplay then 1 else 0) + 1
		local order = 0
		local function add(name: string, text: string, icon: string?, style: string, action: string)
			order += 1
			local button = endButton(buttons, name, text, icon, style, order, function()
				request(action)
			end)
			button.Size = UDim2.new(1 / count, -U.Gap * (count - 1) / count, 1, 0)
		end
		if hasNext then
			add("Next", "Next Level", nil, "primary", "DungeonNext")
		end
		if hasJump then
			add("Jump", "Checkpoint", nil, "secondary", "DungeonJump")
		end
		if canReplay then
			add("Replay", "Replay", "again", if victory then "secondary" else "primary", "DungeonReplay")
		end
		add("Leave", "Leave", "back", "secondary", "DungeonLeave")
		dropsText = ""
	end
	local text = player:GetAttribute("DungeonLedger")
	local now = if type(text) == "string" then text else ""
	if now ~= dropsText then
		dropsText = now
		fillDrops(dropsFrame, ledger())
	end
end

local function refreshHud()
	refreshPending = false
	local host, wave, lvl, left = layer, plateWave, plateLevel, plateLeft
	local drops, leave = dropsHost, leaveButton
	if not (host and wave and lvl and left and drops and leave) then
		return
	end
	local current = phase()
	local running = current ~= ""
	local ended = current == "VICTORY" or current == "DEFEAT"
	if running ~= (shownPhase ~= "") then
		UiHud.setArena(running)
		if running and UiKit.modalId() == "dungeon" then
			UiKit.closeModal()
		end
	end
	shownPhase = current
	host.Visible = running and not ended
	if endCard then
		endCard.Visible = ended
	end
	if not running then
		endKey = ""
		dropsText = ""
		return
	end
	if ended then
		drawEnd(current)
		return
	end
	local total = numberAttribute("DungeonWaves", D.Waves)
	wave.Text = "Wave " .. math.max(1, numberAttribute("DungeonWave", 1)) .. "/" .. total
	lvl.Text = "Lv " .. numberAttribute("DungeonLevel", D.FirstLevel)
	left.Text = tostring(numberAttribute("DungeonLeft", 0))
	local text = player:GetAttribute("DungeonLedger")
	local now = if type(text) == "string" then text else ""
	if now ~= dropsText then
		dropsText = now
		fillDrops(drops, ledger())
	end
end

local function scheduleHud()
	if refreshPending then
		return
	end
	refreshPending = true
	task.defer(refreshHud)
end

local function buildHud()
	local root = UiKit.root()
	local host =
		UiKit.make("Frame", { Name = "DungeonHud", BackgroundTransparency = 1, Size = FULL, Visible = false }, root)
	layer = host

	-- the plate at the top: wave, level, monsters left
	local _, plateBody = UiKit.card(host, {
		Name = "Plate",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, U.Edge),
		Size = UDim2.fromOffset(P.PlateWidth, P.PlateHeight),
	})
	UiKit.make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, U.Gap),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, plateBody)
	local height = P.PlateHeight - 12
	plateWave = UiKit.label(plateBody, "", U.TextNormal, "Brown", {
		LayoutOrder = 1,
		Size = UDim2.fromOffset(P.PlateWave, height),
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	plateLevel = UiKit.label(plateBody, "", U.TextNormal, "Brown", {
		LayoutOrder = 2,
		Size = UDim2.fromOffset(P.PlateLevel, height),
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	UiKit.icon(plateBody, "skull", P.DropIcon, { LayoutOrder = 3 })
	plateLeft = UiKit.label(plateBody, "", U.TextNormal, "Brown", {
		LayoutOrder = 4,
		Size = UDim2.fromOffset(P.PlateLeft, height),
	})

	-- the run's drops along the bottom edge (on a phone the band under the plate is where the monsters stand); a second
	-- row grows upward
	local strip = UiKit.make("Frame", {
		Name = "Drops",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -U.Edge),
		Size = UDim2.fromOffset(P.DropsWidth, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, host)
	UiKit.make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Wraps = true,
		Padding = UDim.new(0, U.Gap),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, strip)
	dropsHost = strip

	-- Leave at the right edge: a second press within a moment confirms (the wave in play gives nothing)
	local leave: TextButton
	leave = UiKit.button(host, {
		Name = "Leave",
		Text = "Leave",
		Icon = "back",
		Style = "secondary",
		Size = UDim2.fromOffset(P.LeaveWidth, U.Touch),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -U.Edge, 0.5, 0),
		OnClick = function()
			if os.clock() > leaveSureUntil then
				leaveSureUntil = os.clock() + V.ConfirmSeconds
				UiKit.setStyle(leave, "danger")
				setLabel(leave, "Sure?")
				task.delay(V.ConfirmSeconds, function()
					if os.clock() >= leaveSureUntil then
						UiKit.setStyle(leave, "secondary")
						setLabel(leave, "Leave")
					end
				end)
				return
			end
			leaveSureUntil = 0
			UiKit.setStyle(leave, "secondary")
			setLabel(leave, "Leave")
			request("DungeonLeave")
		end,
	})
	leaveButton = leave
	-- Home over it (the owner, 2026-11-30): the player goes back to the village and the squad fights on without them
	-- (the team shows In Dungeon until the run ends; nothing is lost, so no second press)
	UiKit.button(host, {
		Name = "Home",
		Text = "Home",
		Icon = "home",
		Style = "secondary",
		Size = UDim2.fromOffset(P.LeaveWidth, U.Touch),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -U.Edge, 0.5, -U.Touch - U.Gap),
		OnClick = function()
			request("DungeonHome")
		end,
	})

	-- the end card, at the top so the squad and the arena stay in view
	local card, body = UiKit.card(root, {
		Name = "DungeonEnd",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, U.Edge),
		Size = UDim2.new(1, -2 * U.Edge, 0, P.EndHeight),
		Visible = false,
	})
	UiKit.make("UISizeConstraint", { MaxSize = Vector2.new(P.EndWidth, P.EndHeight) }, card)
	UiKit.make("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		Padding = UDim.new(0, U.Gap),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, body)
	endTitle = UiKit.label(body, "", U.TextHeader + 4, "Brown", {
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, P.EndTitle),
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	local wrap = UiKit.make("Frame", {
		Name = "Drops",
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, body)
	UiKit.make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Wraps = true,
		Padding = UDim.new(0, U.Gap),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, wrap)
	endDrops = wrap
	local row = UiKit.make("Frame", {
		Name = "Buttons",
		BackgroundTransparency = 1,
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, U.Touch),
	}, body)
	UiKit.make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, U.Gap),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, row)
	endButtons = row
	endCard = card

	-- the wave banner: a short word that pops in and fades, no camera effects
	local group = UiKit.make("CanvasGroup", {
		Name = "WaveBanner",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, P.BannerTop),
		Size = UDim2.fromOffset(320, P.BannerSize + 16),
		GroupTransparency = 1,
		ZIndex = 15,
	}, root)
	bannerScale = UiKit.make("UIScale", { Scale = 1 }, group)
	bannerLabel = UiKit.make("TextLabel", {
		BackgroundTransparency = 1,
		Size = FULL,
		Font = Enum.Font.FredokaOne,
		Text = "",
		TextSize = P.BannerSize,
		RichText = true,
		TextColor3 = Color3.fromHex(P.BannerColours.normal),
		TextStrokeTransparency = 0,
		TextStrokeColor3 = Color3.fromRGB(40, 28, 20),
	}, group)
	bannerGroup = group

	-- the boss bar: the boss's name over a wide bar with its section marks, under the wave plate
	local boss = UiKit.make("Frame", {
		Name = "BossBar",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, U.Edge + P.PlateHeight + U.Gap),
		Size = UDim2.new(P.BossBarShare, 0, 0, P.BossNameHeight + P.BossBarHeight),
		Visible = false,
	}, host)
	UiKit.make("UISizeConstraint", {
		MinSize = Vector2.new(P.BossBarMin, 0),
		MaxSize = Vector2.new(P.BossBarMax, P.BossNameHeight + P.BossBarHeight),
	}, boss)
	bossName = UiKit.label(boss, "", U.TextNormal, "Cream", {
		Size = UDim2.new(1, 0, 0, P.BossNameHeight),
		TextXAlignment = Enum.TextXAlignment.Center,
		Font = Enum.Font.FredokaOne,
		TextStrokeTransparency = 0,
		TextStrokeColor3 = Color3.fromRGB(40, 28, 20),
	})
	local track = UiKit.make("Frame", {
		Position = UDim2.fromOffset(0, P.BossNameHeight),
		Size = UDim2.new(1, 0, 0, P.BossBarHeight),
		BackgroundColor3 = UiKit.colour("Track"),
		BorderSizePixel = 0,
	}, boss)
	UiKit.make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, track)
	bossFill = UiKit.make("Frame", {
		Size = FULL,
		BackgroundColor3 = Color3.fromHex(P.BossBarColour),
		BorderSizePixel = 0,
	}, track)
	UiKit.make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, bossFill)
	-- (three marks at most: a World Boss has four sections; each tier shows the marks it needs)
	for _ = 1, 3 do
		table.insert(
			bossTicks,
			UiKit.make("Frame", {
				AnchorPoint = Vector2.new(0.5, 0),
				Size = UDim2.new(0, P.BossTick, 1, 0),
				BackgroundColor3 = UiKit.colour("Backdrop"),
				BorderSizePixel = 0,
				Visible = false,
				ZIndex = 2,
			}, track)
		)
	end
	bossRoot = boss
end

-- A short word that pops in and fades; a new one replaces the last.
local function showBanner(text: string, colour: Color3, seconds: number, height: number)
	local group, label, scale = bannerGroup, bannerLabel, bannerScale
	if not (group and label and scale) then
		return
	end
	label.Text = text
	label.TextColor3 = colour
	group.Size = UDim2.fromOffset(320, height)
	bannerToken += 1
	local mine = bannerToken
	scale.Scale = 0.6
	group.GroupTransparency = 1
	UiKit.tween(group, 0.15, { GroupTransparency = 0 })
	UiKit.tween(scale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
	task.delay(seconds, function()
		if mine == bannerToken then
			UiKit.tween(group, 0.35, { GroupTransparency = 1 })
		end
	end)
end

-- "Wave 3", "Mini-boss!" or "Boss!" for a moment.
function UiDungeon.banner(waveKind: string, wave: number)
	showBanner(
		if waveKind == "boss" then "Boss!" elseif waveKind == "miniboss" then "Mini-boss!" else "Wave " .. wave,
		Color3.fromHex((P.BannerColours :: any)[waveKind] or P.BannerColours.normal),
		P.BannerSeconds,
		P.BannerSize + 16
	)
end

-- A Mini or Local Boss comes in: its tier and its name, longer for the higher tier (replaces the wave's own banner).
function UiDungeon.entrance(tier: string, name: string)
	local style = TierPlate.style(tier)
	if not style.title then
		return
	end
	showBanner(
		style.title .. "\n" .. '<font size="' .. P.BannerNameSize .. '">' .. name .. "</font>",
		Color3.fromHex(style.accent),
		style.intro or P.BannerSeconds,
		P.BannerSize + P.BannerNameSize + 20
	)
end

-- The boss bar follows `node`'s Hp / MaxHp (a Configuration of the boss's own body) until it is hidden.
function UiDungeon.bossShow(tier: string, name: string, node: Instance)
	local root, label, fill = bossRoot, bossName, bossFill
	local style = TierPlate.style(tier)
	if not (root and label and fill) or not style.top then
		return
	end
	UiDungeon.bossHide(nil)
	bossNode = node
	label.Text = name
	label.TextColor3 = Color3.fromHex(style.accent)
	for index, tick in bossTicks do
		tick.Visible = index < style.sections
		tick.Position = UDim2.fromScale(index / math.max(style.sections, 1), 0)
	end
	local function follow()
		local maxHp = math.max(tonumber(node:GetAttribute("MaxHp")) or 1, 1)
		local share = math.clamp((tonumber(node:GetAttribute("Hp")) or maxHp) / maxHp, 0, 1)
		UiKit.tween(fill, 0.15, { Size = UDim2.fromScale(share, 1) })
	end
	fill.Size = UDim2.fromScale(1, 1)
	follow()
	bossLink = node:GetAttributeChangedSignal("Hp"):Connect(follow)
	root.Visible = true
end

-- The boss bar goes when `node` (its boss) goes; with nil, whoever is shown.
function UiDungeon.bossHide(node: Instance?)
	if node ~= nil and node ~= bossNode then
		return
	end
	if bossLink then
		bossLink:Disconnect()
		bossLink = nil
	end
	bossNode = nil
	if bossRoot then
		bossRoot.Visible = false
	end
end

function UiDungeon.start(context_: Context)
	ctx = context_
	buildHud()
	for _, name in
		{ "DungeonPhase", "DungeonWave", "DungeonWaves", "DungeonLevel", "DungeonLeft", "DungeonLedger", "DungeonBest" }
	do
		player:GetAttributeChangedSignal(name):Connect(scheduleHud)
	end
	scheduleHud()
	task.spawn(function()
		local warned = false
		while true do
			local ok, err = pcall(function(): any
				watchPortals()
				watchZones()
				return nil
			end)
			if not ok and not warned then
				warned = true
				warn(Config.LogPrefix, "dungeon portals error:", err)
			end
			task.wait(P.GateWatchSeconds)
		end
	end)
end

return UiDungeon
