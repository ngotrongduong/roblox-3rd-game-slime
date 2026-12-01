--!strict
-- The owner's admin panel (the owner, 2026-12-01), client side. Shown only to a player the server marked (attribute IsAdmin):
-- a round button in the HUD's edge column opens one sheet with the gift form (a player, amounts, a pass, Send) and the two events
-- (Rainbow Hour, Fast Hatch: minutes to start, Stop, time left). It decides nothing: every tap asks Remotes.Admin, which answers
-- only the owner, and the answer is shown as a toast. Every word is English.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local UiKit = require(script.Parent.UiKit)

local U = Config.Ui
local A = Config.Admin
local P = A.Panel

local ID = "admin"

local WORDS: { [string]: string } = {
	NOT_READY = "The server is not ready",
	RATE = "Too fast, try again",
	BAD_REQUEST = "Bad request",
	NO_SUCH_PLAYER = "No such player",
	BAD_GIFT = "Not a valid gift",
	TOO_MUCH = "Too much for one gift",
	BAD_MATERIAL = "No such material",
	BAD_PASS = "No such pass",
	EMPTY = "Nothing to send",
	FULL = "Their gift list is full",
	STORE_FAILED = "Could not save, try again",
}

local UiAdmin = {}

-- Asks the server; the answer table, or nil (toasted) when there is none.
local function ask(data: { [string]: any }): { [string]: any }?
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = if remotes then remotes:FindFirstChild(A.Remote) else nil
	if not remote or not remote:IsA("RemoteFunction") then
		UiKit.toast("The admin remote is missing")
		return nil
	end
	local ok, answer = pcall(function(): any
		return remote:InvokeServer(data)
	end)
	if not ok or type(answer) ~= "table" then
		UiKit.toast("No answer from the server")
		return nil
	end
	if answer.ok ~= true then
		UiKit.toast(WORDS[tostring(answer.reason)] or "Refused")
	end
	return answer
end

local function product(key: string): any
	for _, item in Config.Robux.Products do
		if item.key == key then
			return item
		end
	end
	return nil
end

local function clock(seconds: number): string
	seconds = math.max(0, math.floor(seconds))
	if seconds >= 3600 then
		return string.format("%d:%02d:%02d", seconds // 3600, seconds // 60 % 60, seconds % 60)
	end
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

-- A row that holds what is put in it side by side and wraps.
local function wrapRow(parent: Instance, name: string, order: number): Frame
	local row = UiKit.make("Frame", {
		Name = name,
		BackgroundTransparency = 1,
		LayoutOrder = order,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, parent)
	UiKit.make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Wraps = true,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, U.Gap),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, row)
	return row
end

local function box(parent: Instance, name: string, hint: string, size: UDim2, order: number): TextBox
	return UiKit.make("TextBox", {
		Name = name,
		PlaceholderText = hint,
		Text = "",
		ClearTextOnFocus = false,
		Font = (Enum.Font :: any)[U.Font],
		TextSize = U.TextNormal,
		TextColor3 = UiKit.colour("Brown"),
		PlaceholderColor3 = UiKit.colour("BrownSoft"),
		BackgroundColor3 = UiKit.colour("Card"),
		BorderSizePixel = 0,
		LayoutOrder = order,
		Size = size,
	}, parent) :: TextBox
end

local function open()
	if UiKit.modalId() == ID then
		UiKit.closeModal()
		return
	end
	local modal = UiKit.openModal(ID, { Width = P.Width, Height = P.Height })
	UiKit.label(modal.header, "Admin", U.TextHeader, "Brown", { Size = UDim2.fromScale(1, 1) })
	local list = UiKit.make("ScrollingFrame", {
		Name = "Admin",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ScrollBarThickness = 4,
		Size = UDim2.fromScale(1, 1),
	}, modal.content)
	UiKit.make("UIListLayout", {
		Padding = UDim.new(0, U.Gap),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, list)
	UiKit.make("UIPadding", { PaddingRight = UDim.new(0, 8) }, list)

	-- ===== the gift =====
	local order = 0
	local function title(words: string)
		order += 1
		UiKit.label(list, words, U.TextSmall, "Brown", { Name = "Title_" .. words, LayoutOrder = order })
	end
	title("Gift")
	order += 1
	local target = box(list, "Player", "Player name or ID", UDim2.new(1, 0, 0, U.Touch), order)
	order += 1
	local players = wrapRow(list, "Players", order)

	order += 1
	local amounts = wrapRow(list, "Amounts", order)
	local inputs: { [string]: TextBox } = {}
	for index, item in P.Fields do
		local cell = UiKit.make("Frame", {
			Name = item.field,
			BackgroundTransparency = 1,
			LayoutOrder = index,
			Size = UDim2.fromOffset(U.Touch + 100, U.Touch),
		}, amounts)
		UiKit.make("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 4),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, cell)
		UiKit.icon(cell, item.icon, U.IconNormal, { LayoutOrder = 1 })
		inputs[item.field] = box(cell, "Amount", "0", UDim2.fromOffset(100, U.Touch), 2)
	end

	order += 1
	local passRow = wrapRow(list, "Passes", order)
	local chosen: string? = nil
	local passButtons: { [string]: TextButton } = {}

	order += 1
	local send: TextButton
	local sending = false
	send = UiKit.button(list, {
		Name = "Send",
		Text = "Send",
		Style = "good",
		LayoutOrder = order,
		Size = UDim2.fromOffset(160, U.Touch),
		OnClick = function()
			if sending then
				return
			end
			local gift: { [string]: any } = {}
			for field, input in inputs do
				local amount = tonumber(input.Text)
				if amount and amount > 0 then
					gift[field] = amount
				end
			end
			gift.pass = chosen
			sending = true
			UiKit.setEnabled(send, false)
			task.spawn(function()
				local answer = ask({ action = "gift", target = target.Text, gift = gift })
				if answer and answer.ok == true then
					UiKit.toast(
						(if answer.here then "Sent to " else "Waiting for ") .. tostring(answer.name),
						"welcome_gift"
					)
					for _, input in inputs do
						input.Text = ""
					end
				end
				sending = false
				UiKit.setEnabled(send, true)
			end)
		end,
	})

	-- ===== the events =====
	order += 1
	UiKit.make("Frame", {
		Name = "Gap",
		BackgroundTransparency = 1,
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, U.Gap),
	}, list)
	title("Events")
	local lefts: { { label: TextLabel, clock: string } } = {}
	for _, item in P.Events do
		order += 1
		local head = UiKit.make("Frame", {
			Name = item.event,
			BackgroundTransparency = 1,
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, U.Touch),
		}, list)
		UiKit.make("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, head)
		UiKit.icon(head, item.icon, U.IconNormal, { LayoutOrder = 1 })
		UiKit.label(head, item.text, U.TextSmall, "Brown", { LayoutOrder = 2, Size = UDim2.fromOffset(130, U.Touch) })
		local left =
			UiKit.label(head, "", U.TextSmall, "BrownSoft", { LayoutOrder = 3, Size = UDim2.fromOffset(100, U.Touch) })
		table.insert(lefts, { label = left, clock = item.clock })
		order += 1
		local buttons = wrapRow(list, item.event .. "Buttons", order)
		for index, minutes in P.EventMinutes do
			UiKit.button(buttons, {
				Name = "Start" .. minutes,
				Text = minutes .. "m",
				Style = "secondary",
				LayoutOrder = index,
				Size = UDim2.fromOffset(U.Touch + 16, U.Touch),
				OnClick = function()
					task.spawn(ask, { action = "event", event = item.event, minutes = minutes })
				end,
			})
		end
		UiKit.button(buttons, {
			Name = "Stop",
			Text = "Stop",
			Style = "danger",
			LayoutOrder = 99,
			Size = UDim2.fromOffset(U.Touch + 16, U.Touch),
			OnClick = function()
				task.spawn(ask, { action = "stopEvent", event = item.event })
			end,
		})
	end

	-- The players here and the passes the server names (a moment after the sheet opens), and the time left of each event.
	task.spawn(function()
		local answer = ask({ action = "state" })
		if not (answer and answer.ok == true and passRow.Parent) then
			return
		end
		for index, entry in answer.players or {} do
			UiKit.button(players, {
				Name = tostring(entry.userId),
				Text = entry.name,
				Style = "secondary",
				LayoutOrder = index,
				Size = UDim2.fromOffset(math.max(U.Touch * 2, #entry.name * 10 + 28), U.Touch),
				OnClick = function()
					target.Text = entry.name
				end,
			})
		end
		for index, key in answer.passes or {} do
			local item = product(key)
			passButtons[key] = UiKit.button(passRow, {
				Name = key,
				Text = if item then item.name else key,
				Icon = if item then item.icon else nil,
				Style = "secondary",
				LayoutOrder = index,
				Size = UDim2.fromOffset(U.Touch * 3 + 40, U.Touch),
				OnClick = function()
					local before = chosen
					chosen = if before == key then nil else key
					for other, button in passButtons do
						UiKit.setStyle(button, if other == chosen then "primary" else "secondary")
					end
				end,
			})
		end
	end)
	task.spawn(function()
		while UiKit.modalId() == ID and list.Parent do
			for _, item in lefts do
				local untilTime = ReplicatedStorage:GetAttribute(item.clock)
				local left = if type(untilTime) == "number" then untilTime - workspace:GetServerTimeNow() else 0
				item.label.Text = if left > 0 then clock(left) else "Off"
			end
			task.wait(0.5)
		end
	end)
end

-- Adds the round button to the HUD's edge column; it shows only for the owner.
function UiAdmin.attach(group: Instance)
	local player = Players.LocalPlayer
	local button = UiKit.roundButton(group, P.Icon, U.TravelButton, open, { Name = "AdminMenu", LayoutOrder = -1 })
	local function show()
		button.Visible = player:GetAttribute(A.Attribute) == true
	end
	show()
	player:GetAttributeChangedSignal(A.Attribute):Connect(show)
end

return UiAdmin
