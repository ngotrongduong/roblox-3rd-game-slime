--!strict
-- The feedback card (server/Feedback, docs/ANALYTICS.md): five stars, a topic and a short line, sent to the owner. It opens
-- from its round edge button beside the trophy, and once by itself when the server says the player is due (the player
-- attribute FeedbackAsk). Drawing and asking only: the server checks, filters and keeps the message.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage.Shared.Config)
local UiKit = require(script.Parent.UiKit)

local U = Config.Ui
local F = Config.Feedback
local STAR = 44

local UiFeedback = {}

local function device(): string
	if
		UserInputService.GamepadEnabled
		and not UserInputService.KeyboardEnabled
		and not UserInputService.TouchEnabled
	then
		return "Console"
	end
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		local camera = workspace.CurrentCamera
		local size = if camera then camera.ViewportSize else Vector2.new(0, 0)
		return if math.min(size.X, size.Y) < 600 then "Phone" else "Tablet"
	end
	return "PC"
end

local function remote(): RemoteFunction?
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local found = if remotes then remotes:FindFirstChild("Feedback") else nil
	return if found and found:IsA("RemoteFunction") then found else nil
end

local function ask(data: any): any
	local r = remote()
	if not r then
		return { ok = false, reason = "NOT_READY" }
	end
	local ok, answer = pcall(function(): any
		return r:InvokeServer(data)
	end)
	return if ok and type(answer) == "table" then answer else { ok = false, reason = "SERVER_ERROR" }
end

function UiFeedback.isOpen(): boolean
	return UiKit.modalId() == "feedback"
end

function UiFeedback.open()
	if UiFeedback.isOpen() then
		UiKit.closeModal()
		return
	end
	local rating = 0
	local topic: string? = nil
	local modal = UiKit.openModal("feedback", { Width = U.SheetWidth, Height = U.SheetHeight })
	UiKit.label(modal.header, "Your feedback", U.TextNormal, "Brown", { Size = UDim2.fromScale(1, 1) })
	local content = modal.content
	UiKit.make("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, U.Gap * 2),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, content)
	UiKit.label(content, "How do you like Goo Lineage V2?", U.TextNormal, "Brown", {
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 24),
		TextXAlignment = Enum.TextXAlignment.Center,
	})

	-- the stars
	local starRow = UiKit.make("Frame", {
		Name = "Stars",
		LayoutOrder = 2,
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(5 * STAR + 4 * U.Gap, STAR),
	}, content)
	UiKit.make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, U.Gap),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, starRow)
	local stars: { ImageButton } = {}
	local send: TextButton? = nil
	local function draw()
		for index, button in stars do
			local id = (U.Icons :: any)[if index <= rating then "star" else "star_empty"]
			button.Image = "rbxassetid://" .. tostring(id)
		end
		if send then
			UiKit.setEnabled(send, rating > 0)
		end
	end
	for index = 1, 5 do
		local button = UiKit.make("ImageButton", {
			Name = "Star" .. index,
			LayoutOrder = index,
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromOffset(STAR, STAR),
		}, starRow) :: ImageButton
		UiKit.feel(button)
		button.Activated:Connect(function()
			rating = index
			draw()
		end)
		table.insert(stars, button)
	end

	-- the topics, three a row
	local topics = UiKit.make("Frame", {
		Name = "Topics",
		LayoutOrder = 3,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 2 * U.Touch + U.Gap),
	}, content)
	UiKit.make("UIGridLayout", {
		CellSize = UDim2.new(1 / 3, -U.Gap, 0, U.Touch),
		CellPadding = UDim2.fromOffset(U.Gap, U.Gap),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, topics)
	local topicButtons: { [string]: TextButton } = {}
	for index, name in F.Topics do
		topicButtons[name] = UiKit.button(topics, {
			Name = name,
			Text = name,
			Style = "secondary",
			LayoutOrder = index,
			OnClick = function()
				topic = if topic == name then nil else name
				for other, button in topicButtons do
					UiKit.setStyle(button, if other == topic then "primary" else "secondary")
				end
			end,
		})
	end

	-- the line
	local _, boxBody = UiKit.skin(content, "Wood", "Card", {
		Name = "Line",
		LayoutOrder = 4,
		Size = UDim2.new(1, 0, 0, 76),
	})
	local box = UiKit.make("TextBox", {
		Name = "Text",
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		MultiLine = true,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Font = (Enum.Font :: any)[U.Font],
		TextSize = U.TextSmall,
		TextColor3 = UiKit.colour("Brown"),
		PlaceholderColor3 = UiKit.colour("BrownSoft"),
		PlaceholderText = "What should we change? (optional)",
		Text = "",
		Size = UDim2.new(1, -2 * U.Gap, 1, -2 * U.Gap),
		Position = UDim2.fromOffset(U.Gap, U.Gap),
		ZIndex = 3,
	}, boxBody) :: TextBox
	box:GetPropertyChangedSignal("Text"):Connect(function()
		local length = utf8.len(box.Text)
		if length and length > F.MaxChars then
			box.Text = string.sub(box.Text, 1, (utf8.offset(box.Text, F.MaxChars + 1) or 1) - 1)
		end
	end)

	local sending = false
	send = UiKit.button(content, {
		Name = "Send",
		Text = "Send",
		Style = "good",
		LayoutOrder = 5,
		Size = UDim2.fromOffset(U.Touch * 3, U.Touch),
		OnClick = function()
			if sending or rating == 0 then
				return
			end
			sending = true
			local answer = ask({ action = "Send", rating = rating, topic = topic, text = box.Text, device = device() })
			sending = false
			if answer.ok then
				UiKit.closeModal()
				UiKit.toast("Thank you!", "feedback")
			elseif answer.reason == "COOLDOWN" then
				UiKit.toast("Thanks! You can send another in a few minutes.", "feedback")
			else
				UiKit.toast("Could not send it, please try again.")
			end
		end,
	})
	draw()
end

-- Opens the card once by itself when the server says this player is due, as soon as no other sheet is open.
function UiFeedback.start()
	local player = Players.LocalPlayer
	task.spawn(function()
		while true do
			task.wait(5)
			if player:GetAttribute("FeedbackAsk") == true and UiKit.modalId() == nil then
				ask({ action = "Asked" })
				UiFeedback.open()
			end
		end
	end)
end

return UiFeedback
