--!strict
-- The Town Hall's orders: one prompt at the hall's steps on the player's own plot, there once the hall stands (the village
-- root's Orders attribute, JSON from TownOrders.view). It opens a small sheet of the day's three orders: the good's picture,
-- have/count, the reward as pictures and numbers, and a Deliver button (greyed while the goods are short; the server decides
-- and checks the distance). Reads attributes and asks through UiSquad's `ask`; nothing here decides a rule.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Layout = require(ReplicatedStorage.Shared.Layout)
local UiFood = require(script.Parent.UiFood)
local UiKit = require(script.Parent.UiKit)
local UiSmithy = require(script.Parent.UiSmithy)

local U = Config.Ui
local K = U.Orders
local T = Config.TownHall

type Context = {
	open: (id: string, height: number, tick: () -> (), point: Vector3?, range: number) -> UiKit.Modal,
	anchor: (position: Vector3, name: string) -> Part,
	own: () -> Folder?,
	ask: ({ [string]: any }) -> (boolean, string?, number?),
}

local UiOrders = {}

-- The hall's steps in the world: the same point the server checks (VillageRemotes atTownHall), on the player's own plot.
local function steps(plot: number): Vector3
	local hall = Config.VillagePlan.TownHall
	return (
		Layout.plotFrame(plot)
		* CFrame.new(0, Config.Map.GroundY or 2, 0)
		* CFrame.new(hall[1], 0, hall[2])
		* CFrame.Angles(0, math.rad(hall[3]), 0)
		* CFrame.new(T.Door[1], 0, -T.Door[2])
	).Position
end

local function remaining(seconds: number): string
	local minutes = math.max(0, math.floor(seconds / 60))
	return "New orders in " .. minutes // 60 .. "h " .. minutes % 60 .. "m"
end

-- The good's picture: a material's icon, a food's or dish's model (the owner's food sack while the model is missing).
local function goodIcon(parent: Instance, order: { [string]: any })
	local material = (Config.Dungeon.Materials :: any)[order.id]
	if order.kind == "material" and material then
		UiKit.make("ImageLabel", {
			Name = "Good",
			BackgroundTransparency = 1,
			Image = "rbxassetid://" .. tostring(material.icon),
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromOffset(K.Icon, K.Icon),
		}, parent)
	else
		UiFood.icon(parent, order.id, K.Icon, { Name = "Good" })
	end
end

-- A picture and its number, side by side, in the reward strip.
local function reward(parent: Instance, icon: any, amount: number, order: number)
	local part = UiKit.make("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = order,
	}, parent)
	UiKit.make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 2),
	}, part)
	if type(icon) == "string" then
		UiKit.icon(part, icon, K.RewardIcon, { LayoutOrder = 1 })
	else
		UiKit.make("ImageLabel", {
			BackgroundTransparency = 1,
			Image = "rbxassetid://" .. tostring(icon),
			Size = UDim2.fromOffset(K.RewardIcon, K.RewardIcon),
			LayoutOrder = 1,
		}, part)
	end
	UiKit.label(part, UiKit.money(amount), U.TextSmall, "Brown", {
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 2,
	})
end

local function openSheet(ctx: Context, point: Vector3)
	local list: Frame, clock: TextLabel
	local shown = ""
	local function tick()
		local own = ctx.own()
		local raw = if own then own:GetAttribute("Orders") else nil
		local view = UiSmithy.decode(own, "Orders")
		if raw ~= shown then
			shown = raw :: any
			UiKit.clear(list)
			for index, order in view.orders or {} do
				local box, body = UiKit.skin(list, "Wood", if order.done then "CardDeep" else "Card", {
					Name = "Order" .. index,
					Size = UDim2.new(1, 0, 0, K.RowHeight),
					LayoutOrder = index,
				})
				local left = K.Icon + U.Gap
				local holder = UiKit.make("Frame", {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(4, (K.RowHeight - K.Icon) / 2 - 4),
					Size = UDim2.fromOffset(K.Icon, K.Icon),
				}, body)
				goodIcon(holder, order)
				local count = if order.done then "x" .. order.count else order.have .. "/" .. order.count
				UiKit.label(body, count, U.TextSmall, "Brown", {
					Position = UDim2.fromOffset(left + 4, 0),
					Size = UDim2.new(0, K.CountWidth, 1, 0),
				})
				local strip = UiKit.make("Frame", {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(left + K.CountWidth + 4, 0),
					Size = UDim2.new(1, -(left + K.CountWidth + K.ButtonWidth + 2 * U.Gap), 1, 0),
				}, body)
				UiKit.make("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, U.Gap),
					SortOrder = Enum.SortOrder.LayoutOrder,
				}, strip)
				reward(strip, "coins", order.coins, 1)
				if order.tokens > 0 then
					reward(strip, (Config.Dungeon.Materials :: any)[Config.Inn.Token].icon, order.tokens, 2)
				end
				if order.done then
					UiKit.icon(body, "arenaQuest", U.IconNormal, {
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, -U.Gap, 0.5, 0),
					})
				else
					local button
					button = UiKit.button(body, {
						Name = "Deliver",
						Text = "Deliver",
						Style = "good",
						Size = UDim2.fromOffset(K.ButtonWidth, U.Touch),
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, -2, 0.5, 0),
						OnClick = function()
							UiKit.setEnabled(button, false)
							task.spawn(function()
								local ok, why, coins =
									ctx.ask({ action = "DeliverOrder", index = index, day = view.day })
								if ok then
									UiKit.toast("+" .. UiKit.money(coins or order.coins), "coins")
								else
									UiKit.toast((T.Reasons :: any)[why] or "Please try again.")
								end
								-- (refused: the attribute does not change, so put the button back by hand)
								if not ok and button.Parent then
									UiKit.setEnabled(button, order.have >= order.count)
								end
							end)
						end,
					})
					UiKit.setEnabled(button, order.have >= order.count)
				end
				box.Parent = list
			end
		end
		clock.Text = remaining((view.reset or 0) - workspace:GetServerTimeNow())
	end

	local modal = ctx.open("orders", K.SheetHeight, tick, point, T.RangeStuds * 1.1)
	UiKit.label(modal.header, "Village Orders", U.TextHeader, "Brown", {
		Size = UDim2.fromScale(1, 1),
		TextYAlignment = Enum.TextYAlignment.Center,
	})
	list = UiKit.make("Frame", {
		Name = "Orders",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, -U.TextSmall - 8),
	}, modal.content)
	UiKit.make("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		Padding = UDim.new(0, U.Gap),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, list)
	clock = UiKit.label(modal.content, "", U.TextSmall, "Brown", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, U.TextSmall + 4),
	})
	tick()
end

-- Called once by UiSquad: the prompt at the hall's steps, switched on while the hall stands.
function UiOrders.start(ctx: Context)
	task.spawn(function()
		local anchor: Part? = nil
		local prompt: ProximityPrompt? = nil
		local warned = false
		while true do
			local ok, err = pcall(function()
				local own = ctx.own()
				local plot = if own then own:GetAttribute("Plot") else nil
				if type(plot) == "number" and plot >= 1 and not anchor then
					local at = steps(plot) + Vector3.new(0, K.PromptLift, 0)
					local part = ctx.anchor(at, "TownHallPrompt")
					local made = Instance.new("ProximityPrompt")
					made.Name = "Orders"
					made.ActionText = "Orders"
					made.ObjectText = ""
					made.KeyboardKeyCode = Enum.KeyCode.F
					made.HoldDuration = 0
					made.MaxActivationDistance = T.RangeStuds
					made.RequiresLineOfSight = false
					made.Enabled = false
					made.Parent = part
					made.Triggered:Connect(function()
						openSheet(ctx, part.Position)
					end)
					anchor, prompt = part, made
				end
				if prompt then
					prompt.Enabled = UiSmithy.decode(own, "Orders").open == true
				end
			end)
			if not ok and not warned then
				warned = true
				warn(Config.LogPrefix, "orders prompt error:", err)
			end
			task.wait(K.CheckSeconds)
		end
	end)
end

return UiOrders
