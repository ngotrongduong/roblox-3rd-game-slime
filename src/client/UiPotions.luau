--!strict
-- The egg potions (the owner, 2026-12-01). An egg of the player's own in an incubator carries a prompt (`attach`, called by
-- Village.client for the egg it draws); its sheet shows the time left and a row for each potion: picture, name, how many are
-- held and Use. A small badge over the egg shows each potion already used on it. Pure drawing: the server decides what a
-- potion does and answers only ok or a reason (shared/Potions).
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local UiKit = require(script.Parent.UiKit)

local U = Config.Ui
local P = U.Potions
local PC = Config.Potions

local UiPotions = {}

local reasons: { [string]: string } = {
	BAD_POTION = "Not available.",
	NO_EGG = "This egg is gone.",
	NOT_INCUBATING = "Put the egg in an incubator first.",
	HATCHED = "This egg has hatched.",
	NO_POTION = "You have no potion left.",
	ALREADY_USED = "This egg already drank that potion.",
	ALREADY_SECRET = "This egg already holds a Secret!",
	NO_SECRET = "These parents cannot make a Secret.",
	NO_PARENTS = "This egg is too old for potions.",
}

local function ask(data: { [string]: any }): (boolean, string?)
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = if remotes then remotes:FindFirstChild("Village") else nil
	if not remote or not remote:IsA("RemoteFunction") then
		return false, nil
	end
	local ok, answer = pcall(function()
		return remote:InvokeServer(data)
	end)
	if ok and type(answer) == "table" then
		return answer.ok == true, answer.reason
	end
	return false, nil
end

local function held(egg: Instance, kind: string): number
	local village = if egg.Parent then egg.Parent.Parent else nil
	local raw = if village then village:GetAttribute("Potions") else nil
	if type(raw) ~= "string" then
		return 0
	end
	local ok, decoded = pcall(function()
		return HttpService:JSONDecode(raw)
	end)
	local count = if ok and type(decoded) == "table" then decoded[kind] else nil
	return if type(count) == "number" then count else 0
end

local function used(egg: Instance, kind: string): boolean
	return egg:GetAttribute((P.Used :: any)[kind]) == true
end

local function clock(seconds: number): string
	local whole = math.max(0, math.ceil(seconds))
	return string.format("%d:%02d", whole // 60, whole % 60)
end

-- ===== the sheet =====

local function open(egg: Configuration)
	local modal = UiKit.openModal("potions", { Width = U.SheetWidth, Height = P.Height, Bottom = true, Dim = 0.8 })
	UiKit.make("UIListLayout", {
		Padding = UDim.new(0, U.Gap),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, modal.content)
	local time = UiKit.label(modal.header, "", U.TextHeader, "Brown", { Size = UDim2.fromScale(1, 1) })
	local busy = false
	local rows: { [string]: { count: TextLabel, button: TextButton } } = {}

	local function refresh()
		time.Text = clock(egg:GetAttribute("HatchAt") - workspace:GetServerTimeNow())
		for _, kind in PC.Order do
			local row = rows[kind]
			local done = used(egg, kind)
			local have = held(egg, kind)
			row.count.Text = "x" .. have
			local label = row.button:FindFirstChild("Label", true)
			if label and label:IsA("TextLabel") then
				label.Text = if done then "Used" else "Use"
			end
			UiKit.setEnabled(row.button, not done and have > 0 and not busy)
		end
	end

	for index, kind in PC.Order do
		local row = UiKit.make("Frame", {
			Name = kind,
			BackgroundTransparency = 1,
			LayoutOrder = index,
			Size = UDim2.new(1, 0, 0, P.Row),
		}, modal.content)
		UiKit.rowBack(row)
		UiKit.icon(row, "potion_" .. kind, P.Icon, {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, U.Gap, 0.5, 0),
		})
		local textLeft = P.Icon + 2 * U.Gap
		UiKit.label(row, (PC.Names :: any)[kind], U.TextNormal, "Brown", {
			Position = UDim2.fromOffset(textLeft, U.Gap),
			Size = UDim2.new(1, -(textLeft + P.UseWidth + 2 * U.Gap), 0, U.TextNormal + 4),
		})
		local count = UiKit.label(row, "", U.TextNormal, "BrownSoft", {
			Position = UDim2.new(0, textLeft, 1, -(U.TextNormal + 4 + U.Gap)),
			Size = UDim2.new(1, -(textLeft + P.UseWidth + 2 * U.Gap), 0, U.TextNormal + 4),
		})
		local button = UiKit.button(row, {
			Name = "Use",
			Text = "Use",
			Style = "good",
			Size = UDim2.fromOffset(P.UseWidth, U.Touch),
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -U.Gap, 0.5, 0),
			OnClick = function()
				if busy then
					return
				end
				busy = true
				refresh()
				task.spawn(function()
					local ok, reason = ask({ action = "UsePotion", eggId = egg.Name, potion = kind })
					busy = false
					if ok then
						UiKit.toast((PC.Names :: any)[kind] .. " used!", "potion_" .. kind)
					else
						UiKit.toast(if reason and reasons[reason] then reasons[reason] else "Please try again.")
					end
					refresh()
				end)
			end,
		})
		rows[kind] = { count = count, button = button }
	end
	refresh()

	task.spawn(function()
		while modal.content:IsDescendantOf(game) and UiKit.modalId() == "potions" do
			-- the egg hatched, was taken out of the incubator or is gone: the sheet has nothing left to say
			if egg.Parent == nil or egg:GetAttribute("Place") ~= "incubator" or egg:GetAttribute("Held") == true then
				UiKit.closeModal()
				return
			end
			refresh()
			task.wait(0.5)
		end
	end)
end

-- ===== on the egg =====

-- The prompt on an incubator egg and the badge of the potions it has drunk. `model` is the egg's drawn model, `egg` the
-- server's Configuration; both go together, so the connections end with them.
function UiPotions.attach(model: Model, egg: Configuration)
	local part = model:FindFirstChildWhichIsA("BasePart", true)
	if not part then
		return
	end
	local prompt = UiKit.make("ProximityPrompt", {
		Name = "PotionPrompt",
		ActionText = "Potions",
		ObjectText = "",
		KeyboardKeyCode = Enum.KeyCode.F,
		HoldDuration = 0,
		MaxActivationDistance = P.PromptDistance,
		RequiresLineOfSight = false,
	}, part)
	prompt.Triggered:Connect(function()
		open(egg)
	end)

	local camera = workspace.CurrentCamera
	local scale = if camera then math.clamp(camera.ViewportSize.Y / U.ScaleBaseHeight, 1, U.ScaleMax) else 1
	local size = P.Badge.Size * scale
	local gui = UiKit.make("BillboardGui", {
		Name = "PotionBadge",
		Size = UDim2.fromOffset(size * #PC.Order, size),
		StudsOffset = Vector3.new(P.Badge.Side, P.Badge.Lift, 0),
		MaxDistance = P.Badge.Distance,
		LightInfluence = 0,
		AlwaysOnTop = false,
		Active = false,
		Enabled = false,
	}, part)
	UiKit.make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, gui)
	local icons: { [string]: GuiObject } = {}
	for index, kind in PC.Order do
		icons[kind] = UiKit.icon(gui, "potion_" .. kind, size, { LayoutOrder = index, Visible = false })
	end

	local function refresh()
		prompt.Enabled = egg:GetAttribute("Place") == "incubator"
		local any = false
		for _, kind in PC.Order do
			local on = used(egg, kind)
			icons[kind].Visible = on
			any = any or on
		end
		gui.Enabled = any
	end
	refresh()
	egg:GetAttributeChangedSignal("Place"):Connect(refresh)
	for _, attribute in P.Used :: { [string]: string } do
		egg:GetAttributeChangedSignal(attribute):Connect(refresh)
	end
end

return UiPotions
