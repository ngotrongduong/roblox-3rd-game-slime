--!strict
-- The two events that bring players back (docs/EVENTS.md): Rainbow Hour (a chip in the top strip with the time left, a toast
-- when it starts and a rainbow in the sky) and the Welcome Back gift (a sheet, and a gift chip to open it again). Pure
-- drawing: the server publishes ReplicatedStorage.RainbowUntil and the village's WelcomeBack and decides the claim.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Layout = require(ReplicatedStorage.Shared.Layout)
local UiHud = require(script.Parent.UiHud)
local UiKit = require(script.Parent.UiKit)
local UiRewards = require(script.Parent.UiRewards)

local U = Config.Ui
local R = U.Rainbow
local W = U.Welcome

local UiEvents = {}

-- ===== the rainbow in the sky =====

local arch: Part? = nil
local archPlot = 0
local archAlpha: NumberValue? = nil

-- One Beam between two feet far behind the plot, both attachments' axes pointing up so the curve rises from each foot (the
-- second one's curve is signed the other way). The top of a cubic is 3/4 of its control height, hence / 0.75.
local function build(plot: number)
	if arch then
		arch:Destroy()
	end
	local frame = Layout.plotFrame(plot) * CFrame.new(0, 0, R.Distance)
	local part = UiKit.make("Part", {
		Name = "GooRainbow",
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		Transparency = 1,
		Size = Vector3.one,
		CFrame = frame,
	}, workspace) :: Part
	local up = CFrame.fromMatrix(Vector3.zero, Vector3.yAxis, Vector3.xAxis)
	local feet = {}
	for index, side in { -1, 1 } do
		feet[index] = UiKit.make("Attachment", {
			Name = "Foot" .. index,
			-- local to the part (a WorldCFrame set before the parent is read as local: the feet landed 5000 studs away)
			CFrame = CFrame.new(side * R.Span / 2, 0, 0) * up,
		}, part)
	end
	local beam = UiKit.make("Beam", {
		Name = "Arch",
		Attachment0 = feet[1],
		Attachment1 = feet[2],
		CurveSize0 = R.Height / 0.75,
		CurveSize1 = -R.Height / 0.75,
		Segments = R.Segments,
		Width0 = R.Width,
		Width1 = R.Width,
		Texture = "rbxassetid://" .. R.Texture,
		TextureMode = Enum.TextureMode.Stretch,
		TextureLength = 1,
		LightEmission = R.Emission,
		LightInfluence = 0,
		FaceCamera = true,
		Enabled = false,
	}, part) :: Beam
	-- alpha 0 = gone, 1 = shown; the ends of the band always melt into the air
	local alpha = Instance.new("NumberValue")
	alpha.Changed:Connect(function(value: number)
		local body = 1 - (1 - R.Transparency) * value
		beam.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.15, body),
			NumberSequenceKeypoint.new(0.85, body),
			NumberSequenceKeypoint.new(1, 1),
		})
		beam.Enabled = value > 0
	end)
	arch, archPlot, archAlpha = part, plot, alpha
end

-- False when the plot is not known yet (asked again a second later).
local function fadeRainbow(own: Folder?, on: boolean): boolean
	local plot = if own then own:GetAttribute("Plot") else nil
	if on then
		if type(plot) ~= "number" or plot < 1 then
			return false
		end
		if plot ~= archPlot then
			build(plot)
		end
	end
	if archAlpha then
		UiKit.tween(archAlpha, R.FadeSeconds, { Value = if on then 1 else 0 })
	end
	return true
end

-- ===== the Welcome Back sheet =====

local function gift(own: Folder?): { [string]: any }?
	local raw = if own then own:GetAttribute("WelcomeBack") else nil
	if type(raw) ~= "string" or raw == "" then
		return nil
	end
	local ok, data = pcall(function()
		return HttpService:JSONDecode(raw)
	end)
	return if ok and type(data) == "table" and type(data.grant) == "table" then data else nil
end

local function openGift(data: { [string]: any })
	local modal = UiKit.openModal("welcome", { Width = W.Width, Height = W.Height, Dim = 0.6 })
	UiKit.make("UIListLayout", {
		Padding = UDim.new(0, U.Gap),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, modal.content)
	UiKit.label(modal.header, "Welcome back!", U.TextHeader, "Brown", { Size = UDim2.fromScale(1, 1) })
	UiKit.icon(modal.content, "welcome_gift", W.Picture, { LayoutOrder = 1 })
	local reward = UiRewards.fromObject(data.grant)
	UiRewards.pictures(modal.content, reward, U.IconNormal, { LayoutOrder = 2 }, true)
	local busy = false
	local button: TextButton
	button = UiKit.button(modal.content, {
		Name = "Claim",
		Text = "Claim",
		Style = "good",
		LayoutOrder = 3,
		Size = UDim2.fromOffset(W.ClaimWidth, U.Touch),
		OnClick = function()
			if busy then
				return
			end
			busy = true
			UiKit.setEnabled(button, false)
			UiRewards.claim({ action = "ClaimWelcomeBack" }, reward, function()
				if UiKit.modalId() == "welcome" then
					UiKit.closeModal()
				end
			end, function()
				busy = false
				UiKit.setEnabled(button, true)
			end)
		end,
	})
end

-- ===== the strip and the clock =====

-- `own`: the player's village folder (nil while it is not there yet). Call after UiHud.start and UiRewards.start.
function UiEvents.start(own: () -> Folder?)
	local bar = UiHud.bar()
	assert(bar, "UiHud.start first")
	local rainbow = UiKit.chip(bar, "rainbow_hour", "", W.ChipOrder)
	rainbow.root.Visible = false
	local present = UiKit.chip(bar, "welcome_gift", "", W.ChipOrder + 1)
	present.root.Visible = false
	-- Fast Hatch (the owner's panel starts it): the Hatch Potion's flask, as the hatching is faster
	local fast = UiKit.chip(bar, "fast_hatch", "", W.ChipOrder + 2)
	fast.root.Visible = false
	UiKit.feel(
		UiKit.make("TextButton", {
			Name = "Open",
			BackgroundTransparency = 1,
			Text = "",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.new(1, 0, 0, U.Touch),
			ZIndex = 20,
		}, present.root),
		present.root
	).Activated
		:Connect(function()
			local data = gift(own())
			if data then
				openGift(data)
			end
		end)

	-- The owner's gift: a notice on the player after every gift that was applied (a new id each), shown once.
	local player = Players.LocalPlayer
	local lastGift = ""
	local function giftNotice()
		local raw = player:GetAttribute(Config.Admin.NoticeAttribute)
		if type(raw) ~= "string" then
			return
		end
		local ok, data = pcall(function()
			return HttpService:JSONDecode(raw)
		end)
		if ok and type(data) == "table" and type(data.id) == "string" and data.id ~= lastGift then
			lastGift = data.id
			UiRewards.gift(data.text, data.parts)
		end
	end
	player:GetAttributeChangedSignal(Config.Admin.NoticeAttribute):Connect(giftNotice)
	giftNotice()

	local running: boolean? = nil
	local shown = false
	local offered = false
	task.spawn(function()
		while bar.Parent do
			local folder = own()
			local untilTime = ReplicatedStorage:GetAttribute("RainbowUntil")
			local left = if type(untilTime) == "number" then untilTime - workspace:GetServerTimeNow() else 0
			local on = left > 0
			rainbow.root.Visible = on
			if on then
				local seconds = math.floor(left)
				rainbow.set(
					string.format("x%d %d:%02d", Config.Events.RainbowHour.LuckFactor, seconds // 60, seconds % 60)
				)
			end
			if on ~= running then
				if on and running == false then
					UiKit.toast("Rainbow Hour! Luck x" .. Config.Events.RainbowHour.LuckFactor, "rainbow_hour")
				end
				running = on
			end
			if on ~= shown and fadeRainbow(folder, on) then
				shown = on
			end

			local fastUntil = ReplicatedStorage:GetAttribute("FastHatchUntil")
			local fastLeft = if type(fastUntil) == "number" then fastUntil - workspace:GetServerTimeNow() else 0
			fast.root.Visible = fastLeft > 0
			if fastLeft > 0 then
				local seconds = math.floor(fastLeft)
				fast.set(string.format("x%d %d:%02d", Config.Events.FastHatch.Factor, seconds // 60, seconds % 60))
			end

			-- (after the tutorial, as the trophy: RewardsOpen)
			local data = gift(folder)
			local ready = folder ~= nil and folder:GetAttribute("RewardsOpen") == true
			present.root.Visible = data ~= nil and ready
			if data and ready and not offered and UiKit.modalId() == nil then
				offered = true
				openGift(data)
			end
			task.wait(1)
		end
	end)
end

return UiEvents
