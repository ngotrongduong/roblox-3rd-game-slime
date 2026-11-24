--!strict
-- A piece's fight card (the owner, 2026-11-25: the skills of each piece were nowhere to be seen): the piece's picture,
-- name and rarity, then a row a skill (shared/SkillInfo) - its rarity, name, kind, how often and how hard, and one short
-- line of what it does. A skill this piece does not have yet is drawn faint with the rarity that unlocks it. It lies
-- over everything (the slime page and the bag are modals, and only one modal opens at a time); a tap anywhere closes it.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local SkillInfo = require(ReplicatedStorage.Shared.SkillInfo)
local UiKit = require(script.Parent.UiKit)
local UiSmithy = require(script.Parent.UiSmithy)

local U = Config.Ui
local I = U.Gear.Info

local UiSkillInfo = {}

local open: GuiObject? = nil

function UiSkillInfo.close()
	if open then
		open:Destroy()
		open = nil
	end
end

local function row(list: Instance, entry: SkillInfo.Entry, order: number)
	local frame = UiKit.make("Frame", {
		Name = entry.name,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -6, 0, I.Row),
		LayoutOrder = order,
		ZIndex = 42,
	}, list)
	local group = UiKit.make("CanvasGroup", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		GroupTransparency = if entry.owned then 0 else I.Locked,
		ZIndex = 42,
	}, frame)
	UiKit.kit(group, "row", { Size = UDim2.fromScale(1, 1), ZIndex = 42 })
	-- the rarity's colour down the left edge
	UiKit.make("Frame", {
		BackgroundColor3 = Color3.fromHex(entry.colour),
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(6, 8),
		Size = UDim2.new(0, 5, 1, -16),
		ZIndex = 43,
	}, group)
	local left = 18
	local name = UiKit.label(group, entry.name, U.TextNormal, "Brown", {
		Position = UDim2.fromOffset(left, 6),
		Size = UDim2.new(0.5, -left, 0, U.TextNormal + 4),
		ZIndex = 43,
	})
	UiKit.outline(name, true)
	-- the kind, how often and how hard, at the right of the name
	local facts = { entry.tag, entry.timing }
	if entry.power ~= "" then
		table.insert(facts, entry.power)
	end
	UiKit.label(group, table.concat(facts, "  ·  "), U.TextTiny, "BrownSoft", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 9),
		Size = UDim2.new(0.5, 0, 0, U.TextTiny + 4),
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 43,
	})
	-- its rarity, or the rarity that unlocks it
	local rarity =
		UiKit.label(group, if entry.owned then entry.rarity else "Unlocks at " .. entry.rarity, U.TextTiny, "Brown", {
			Position = UDim2.fromOffset(left, U.TextNormal + 10),
			Size = UDim2.new(1, -left - 10, 0, U.TextTiny + 4),
			ZIndex = 43,
		})
	rarity.TextColor3 = Color3.fromHex(entry.colour)
	UiKit.label(group, entry.line, U.TextSmall, "Brown", {
		Position = UDim2.fromOffset(left, U.TextNormal + U.TextTiny + 14),
		Size = UDim2.new(1, -left - 10, 1, -(U.TextNormal + U.TextTiny + 16)),
		TextWrapped = true,
		TextTruncate = Enum.TextTruncate.None,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 43,
	})
end

-- Shows the fight card of a gear id (a tempered twin as its piece); a second call replaces the first.
function UiSkillInfo.show(gearId: string)
	UiSkillInfo.close()
	local info = SkillInfo.of(gearId)
	if not info then
		return
	end
	local backdrop = UiKit.make("TextButton", {
		Name = "SkillInfo",
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = UiKit.colour("Backdrop"),
		BackgroundTransparency = U.BackdropTransparency,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 40,
	}, UiKit.root())
	open = backdrop
	backdrop.Activated:Connect(UiSkillInfo.close)
	local header = I.Tile + 16
	local height = math.min(I.MaxHeight, header + #info.entries * (I.Row + U.Gap) + 2 * U.Gap + 24)
	local card, body = UiKit.card(backdrop, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -2 * U.Edge, 0, height),
		ZIndex = 41,
	})
	UiKit.make("UISizeConstraint", { MaxSize = Vector2.new(I.Width, I.MaxHeight) }, card)
	UiSmithy.pieceTile(body, gearId, I.Tile, { Position = UDim2.fromOffset(4, 4), ZIndex = 42 })
	local title = UiKit.label(body, info.name, U.TextNormal + 4, "Brown", {
		Position = UDim2.fromOffset(I.Tile + 14, 6),
		Size = UDim2.new(1, -I.Tile - 20, 0, U.TextNormal + 10),
		ZIndex = 42,
	})
	UiKit.outline(title, true)
	local rarity = UiKit.label(body, info.rarity, U.TextSmall, "Brown", {
		Position = UDim2.fromOffset(I.Tile + 14, U.TextNormal + 18),
		Size = UDim2.new(1, -I.Tile - 20, 0, U.TextSmall + 4),
		ZIndex = 42,
	})
	rarity.TextColor3 = Color3.fromHex(info.colour)
	local list = UiKit.make("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ScrollBarThickness = 4,
		Position = UDim2.fromOffset(0, header),
		Size = UDim2.new(1, 0, 1, -header),
		ZIndex = 42,
	}, body)
	UiKit.make("UIListLayout", {
		Padding = UDim.new(0, U.Gap),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, list)
	for order, entry in info.entries do
		row(list, entry, order)
	end
	UiKit.sound("click")
end

-- A small "i" button that shows `gearId`'s card (the picker's rows, the bag's strip).
function UiSkillInfo.button(parent: Instance, gearId: string, props: { [string]: any }?): TextButton
	local base: { [string]: any } = {
		Name = "Info",
		Text = "i",
		TextSize = U.TextSmall,
		Style = "secondary",
		Size = UDim2.fromOffset(I.Button, I.Button),
		OnClick = function()
			UiSkillInfo.show(gearId)
		end,
	}
	if props then
		for key, value in props do
			base[key] = value
		end
	end
	return UiKit.button(parent, base)
end

return UiSkillInfo
