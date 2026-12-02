--!strict
-- The Inn's wanderers (server/Inn publishes workspace.Villages.<id>.Guests): each guest at the bar is drawn as a slime
-- standing on its seat, for everyone near. On the player's own plot each carries an Invite prompt; it opens one bottom
-- sheet with the slime card, its price in Recruit Tokens and a Recruit button. The server decides (tokens, room, reach);
-- the button is only greyed with a short line when the client can already tell.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local SlimeActor = require(script.Parent.SlimeActor)
local SlimeLook = require(script.Parent.SlimeLook)
local UiKit = require(script.Parent.UiKit)
local UiSlimes = require(script.Parent.UiSlimes)
local UiSmithy = require(script.Parent.UiSmithy)

local U = Config.Ui
local K = U.Inn
local I = Config.Inn
local player = Players.LocalPlayer

type Context = {
	open: (id: string, height: number, tick: () -> (), point: Vector3?, range: number) -> UiKit.Modal,
	anchor: (position: Vector3, name: string) -> Part,
	own: () -> Folder?,
	ask: ({ [string]: any }) -> (boolean, string?, number?),
}
type Drawn = { model: Model, actor: SlimeActor.Slime?, anchor: Part, at: Vector3 }

local UiInn = {}
local ctx: Context
local drawn: { [Configuration]: Drawn } = {}
local actorsFolder: Folder

local rarityNames = { none = "Wanderer", dual = "Dual", material = "Material", secret = "Secret" }

-- Where a guest sits (its seat's top in the world) and which way it looks: the server works it out (server/Inn).
local function seatOf(entry: Configuration): (Vector3?, Vector3?)
	local at, facing = entry:GetAttribute("At"), entry:GetAttribute("Facing")
	if typeof(at) == "Vector3" and typeof(facing) == "Vector3" then
		return at, facing
	end
	return nil, nil
end

local function undraw(entry: Configuration)
	local item = drawn[entry]
	if not item then
		return
	end
	drawn[entry] = nil
	if item.actor then
		SlimeActor.destroy(item.actor)
	end
	item.model:Destroy()
	item.anchor:Destroy()
end

-- The card the sheet shows: a holder carrying the attributes UiSlimes.card reads (never parented: not one of our slimes).
local function holderOf(entry: Configuration): Configuration
	local holder = Instance.new("Configuration")
	holder.Name = "inn" .. tostring(entry:GetAttribute("Hour")) .. "_" .. entry.Name
	for _, name in { "Level", "Attack", "Defence", "Speed", "Hp", "Colour", "Material", "DualId", "SecretId" } do
		holder:SetAttribute(name, entry:GetAttribute(name))
	end
	holder:SetAttribute("Name", rarityNames[entry:GetAttribute("Kind")] or "Wanderer")
	holder:SetAttribute("Baby", false)
	for _, need in { "Fullness", "Energy", "Fun" } do
		holder:SetAttribute(need, Config.Needs.Max)
	end
	return holder
end

local function openCard(entry: Configuration, point: Vector3)
	local holder = holderOf(entry)
	local price = UiSlimes.number(entry, "Price")
	local token = (Config.Dungeon.Materials :: any)[I.Token]
	local tokens: TextLabel, why: TextLabel, button: TextButton
	local function tick()
		if entry.Parent == nil then
			UiKit.closeModal()
			return
		end
		local own = ctx.own()
		local held = UiSmithy.counts(own, "Materials")[I.Token] or 0
		local full = own ~= nil and UiSlimes.number(own, "Population") >= UiSlimes.number(own, "Limit")
		tokens.Text = tostring(held)
		local reason = if full then I.Reasons.SLIME_CAP_REACHED elseif held < price then I.Reasons.NO_TOKENS else ""
		why.Text = reason
		UiKit.setEnabled(button, reason == "")
	end
	local modal = ctx.open("inn", K.SheetHeight, tick, point, I.InviteStuds * 1.3)

	-- header: the tokens the player holds
	local head = UiKit.make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, modal.header)
	UiKit.make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, head)
	UiKit.make("ImageLabel", {
		Name = "Token",
		BackgroundTransparency = 1,
		Image = "rbxassetid://" .. tostring(token.icon),
		Size = UDim2.fromOffset(U.Touch - 12, U.Touch - 12),
		LayoutOrder = 1,
	}, head)
	tokens = UiKit.label(head, "", U.TextNormal, "Brown", {
		LayoutOrder = 2,
		Size = UDim2.fromOffset(0, U.Touch),
		AutomaticSize = Enum.AutomaticSize.X,
	})

	local card = UiSlimes.card(modal.content, { slime = holder }, nil)
	card.root.Size = UDim2.new(1, 0, 0, U.CardHeight)
	card.show()

	local bar = UiKit.make("Frame", {
		Name = "Bar",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, U.Touch),
	}, modal.content)
	local cost = UiKit.make("Frame", {
		Name = "Price",
		BackgroundTransparency = 1,
		Size = UDim2.new(0, K.PriceWidth, 1, 0),
	}, bar)
	UiKit.make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, cost)
	UiKit.make("ImageLabel", {
		Name = "Token",
		BackgroundTransparency = 1,
		Image = "rbxassetid://" .. tostring(token.icon),
		Size = UDim2.fromOffset(U.IconNormal, U.IconNormal),
		LayoutOrder = 1,
	}, cost)
	UiKit.label(cost, tostring(price), U.TextHeader, "Brown", {
		LayoutOrder = 2,
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
	})
	why = UiKit.label(bar, "", U.TextTiny, "Red", {
		Position = UDim2.fromOffset(K.PriceWidth, 0),
		Size = UDim2.new(1, -K.PriceWidth - K.ButtonWidth - U.Gap, 1, 0),
		TextWrapped = true,
	})
	button = UiKit.button(bar, {
		Name = "Recruit",
		Text = "Recruit",
		Style = "good",
		Size = UDim2.fromOffset(K.ButtonWidth, U.Touch),
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		OnClick = function()
			UiKit.setEnabled(button, false)
			task.spawn(function()
				local ok, reason = ctx.ask({
					action = "Recruit",
					hour = entry:GetAttribute("Hour"),
					slot = entry:GetAttribute("Slot"),
				})
				if ok then
					UiKit.toast("Recruited!", "slimes")
					UiKit.closeModal()
				else
					UiKit.toast((I.Reasons :: any)[reason] or "Please try again.")
				end
			end)
		end,
	})
	tick()
end

local function draw(entry: Configuration, at: Vector3, facing: Vector3, own: boolean)
	local model = SlimeLook.build({
		Colour = entry:GetAttribute("Colour"),
		Material = entry:GetAttribute("Material"),
		DualId = entry:GetAttribute("DualId"),
		SecretId = entry:GetAttribute("SecretId"),
		Scale = 1,
	})
	model.Name = "Guest" .. entry.Name
	model:PivotTo(CFrame.lookAt(at, at + facing))
	model.Parent = actorsFolder
	local actor = SlimeActor.new(model, "normal")
	if actor then
		actor.body.CanCollide = false
		SlimeActor.setTravel(actor, at, at, 0, 0, false, "stroll")
		SlimeActor.setSeated(actor, true) -- (its feet on the seat's top, not on the ground under the stool)
	end
	local anchor = ctx.anchor(at + Vector3.new(0, K.PromptLift, 0), "InnGuest")
	if own then
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "Invite"
		prompt.ActionText = "Invite"
		prompt.ObjectText = ""
		prompt.KeyboardKeyCode = Enum.KeyCode.F
		prompt.HoldDuration = 0
		prompt.MaxActivationDistance = I.InviteStuds
		prompt.RequiresLineOfSight = false
		prompt.Parent = anchor
		prompt.Triggered:Connect(function()
			if entry.Parent then
				openCard(entry, at)
			end
		end)
	end
	drawn[entry] = { model = model, actor = actor, anchor = anchor, at = at }
end

local function look()
	local camera = workspace.CurrentCamera
	local world = workspace:FindFirstChild("Villages")
	if not camera or not world then
		return
	end
	local from = camera.CFrame.Position
	local seen: { [Configuration]: boolean } = {}
	for _, root in world:GetChildren() do
		local folder = root:FindFirstChild("Guests")
		if folder then
			for _, entry in folder:GetChildren() do
				local at, facing
				if entry:IsA("Configuration") then
					at, facing = seatOf(entry)
				end
				if at and facing then
					local item = drawn[entry :: Configuration]
					local flat = Vector3.new(from.X - at.X, 0, from.Z - at.Z).Magnitude
					if flat <= K.DrawStuds * (if item then 1.1 else 1) then
						seen[entry :: Configuration] = true
						if not item then
							draw(entry :: Configuration, at, facing, root.Name == tostring(player.UserId))
						end
					end
				end
			end
		end
	end
	for entry in drawn do
		if not seen[entry] then
			undraw(entry)
		end
	end
end

function UiInn.start(context: Context)
	ctx = context
	actorsFolder = Instance.new("Folder")
	actorsFolder.Name = "InnGuestActors"
	actorsFolder.Parent = workspace
	task.spawn(function()
		local warned = false
		while true do
			local ok, err = (pcall :: any)(look)
			if not ok and not warned then
				warned = true
				warn(Config.LogPrefix, "inn guests error:", err)
			end
			task.wait(K.CheckSeconds)
		end
	end)
end

return UiInn
