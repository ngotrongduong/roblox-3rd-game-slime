--!strict
-- A new kind's debut (Config.HatchDebut; the owner, 2026-12-01): the first time a farm hatches a colour, a Dual, a Material
-- or a Secret, the egg's flash opens this on the whole screen. Later hatches of that kind only get the reveal over the egg
-- (HatchReveal). The original's overlay (docs/reference/04-vfx-animation.md §7), made bigger:
--
--   flash     the screen dims, the kind's own picture bursts twice, a wheel of rays grows with one turn and keeps turning
--   shadow    the slime pops in black (0.3 -> 1.15 -> 1)
--   colour    its colour comes back, a shower of stars in the kind's colours flies out and falls (a Material's glitter
--             rains from the top of the screen instead), stars start going round it, it bobs and slowly grows
--   words     "NEW SLIME DISCOVERED!", its name, its kind; later "Tap to continue"
--
-- Every picture is the owner's battle art (Config.HatchFx.Textures), tinted; no camera effect, no white flash. Only GUI:
-- one loop moves everything, one ScreenGui holds it and goes on every way out. Two finds at once play one after the other.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local SoundKit = require(script.Parent.SoundKit)
local UiKit = require(script.Parent.UiKit)
local UiSlimes = require(script.Parent.UiSlimes)

local D = Config.HatchDebut
local T = Config.HatchFx.Textures
local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new(0, 0, 0)

export type Spec = {
	-- "plain", "dual", "material" or "secret"
	kind: string,
	-- the slime's English name
	name: string,
	-- SlimeLook's attributes (Colour, DualId, Material, SecretId)
	look: { [string]: any },
	-- the body colour; a dual's second colour; a material's own colour
	colour: Color3,
	colour2: Color3?,
	tint: Color3?,
}

type Piece = {
	label: ImageLabel,
	dir: Vector2,
	fly: number,
	life: number,
	delay: number,
	spin: number,
	px: number,
	x: number,
}

local SlimeDebut = {}
local queue: { Spec } = {}
local busy = false

local function lerp(a: number, b: number, t: number): number
	return a + (b - a) * t
end

local function easeOut(x: number): number
	x = math.clamp(x, 0, 1)
	return 1 - (1 - x) ^ 3
end

-- 0.3 -> peak -> 1: the pop of the slime and of the words
local function pop(k: number, peak: number): number
	if k >= 1 then
		return 1
	elseif k < 0.6 then
		return lerp(0.3, peak, easeOut(k / 0.6))
	end
	return lerp(peak, 1, (k - 0.6) / 0.4)
end

-- 1 = gone; `vis` (0..1) fades the whole screen in and out over every element's own transparency
local function faded(transparency: number, vis: number): number
	return 1 - (1 - math.clamp(transparency, 0, 1)) * vis
end

local function picture(
	parent: Instance,
	texture: string,
	size: number,
	colour: Color3,
	z: number,
	position: UDim2?
): ImageLabel
	return UiKit.make("ImageLabel", {
		BackgroundTransparency = 1,
		Image = texture,
		ImageColor3 = colour,
		ImageTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = position or UDim2.fromScale(0.5, D.PortraitY),
		Size = UDim2.fromScale(size, size),
		ZIndex = z,
	}, parent)
end

-- The shower's colours, and the kind's own colour (the wheel, the burst and the words over the name).
local function palette(spec: Spec, K: any): ({ Color3 }, Color3)
	local cream = Color3.fromHex(D.Cream)
	if spec.kind == "dual" then
		local gold = Color3.fromHex(K.Gold)
		local second = spec.colour2 or spec.colour
		return { spec.colour:Lerp(WHITE, 0.35), second:Lerp(WHITE, 0.25), gold, cream }, gold
	elseif spec.kind == "secret" then
		local colours = {}
		for _, hex in Config.HatchFx.Rainbow do
			table.insert(colours, Color3.fromHex(hex))
		end
		return colours, Color3.fromHex(K.Violet)
	elseif spec.kind == "material" then
		local tint = spec.tint or spec.colour
		-- (lifted well towards white: a dark material - leather, coal - made a muddy wheel)
		return { WHITE, tint:Lerp(WHITE, 0.35), tint }, tint:Lerp(WHITE, 0.45)
	end
	return { spec.colour:Lerp(WHITE, 0.5), spec.colour, cream }, spec.colour:Lerp(WHITE, 0.25)
end

local function words(
	parent: Instance,
	text: string,
	colour: Color3,
	y: number,
	height: number,
	stroke: number
): TextLabel
	local label: TextLabel = UiKit.make("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0, y),
		Size = UDim2.fromScale(1, height),
		Font = Enum.Font.FredokaOne,
		TextScaled = true,
		TextColor3 = colour,
		TextTransparency = 1,
		Text = text,
	}, parent)
	UiKit.make("UIStroke", { Color = Color3.fromHex(D.Stroke), Thickness = stroke, Transparency = 1 }, label)
	return label
end

local function show(spec: Spec)
	local K = (D.Kinds :: any)[spec.kind] or D.Kinds.plain
	local camera = workspace.CurrentCamera
	local screen = if camera then camera.ViewportSize else Vector2.new(1280, 720)
	local short = math.min(screen.X, screen.Y)
	local colours, main = palette(spec, K)
	local untinted = spec.kind == "dual" or spec.kind == "secret"

	local gui: ScreenGui = UiKit.make("ScreenGui", {
		Name = "SlimeDebut",
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		DisplayOrder = D.DisplayOrder,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, Players.LocalPlayer:WaitForChild("PlayerGui"))
	local dim: Frame = UiKit.make("Frame", {
		BackgroundColor3 = Color3.fromHex(D.Dim),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
	}, gui)
	-- a square of the screen's short side in the middle: every size below is a share of it
	local stage: Frame = UiKit.make("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(short, short),
		ZIndex = 2,
	}, gui)

	local wheel = picture(stage, (T :: any)[K.Wheel], D.Wheel, if untinted then WHITE else main, 1)
	if spec.kind == "secret" then
		-- the Secret's wheel wears the rainbow
		local keys = {}
		for index, colour in colours do
			table.insert(keys, ColorSequenceKeypoint.new((index - 1) / (#colours - 1), colour))
		end
		UiKit.make("UIGradient", { Color = ColorSequence.new(keys), Rotation = 45 }, wheel)
	end
	local wheel2 = if K.Wheel2 then picture(stage, (T :: any)[K.Wheel2], D.Wheel * 0.8, WHITE, 2) else nil
	local burst = picture(stage, (T :: any)[K.Burst], D.Burst, if untinted then WHITE else main, 6)
	local burstBack = picture(stage, (T :: any)[K.Burst], D.Burst * 0.8, WHITE, 6)

	-- the slime, a shadow until its colour comes back (the face pictures are the view's own labels)
	local holder: Frame = UiKit.make("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, D.PortraitY),
		Size = UDim2.fromScale(D.Portrait, D.Portrait),
		ZIndex = 4,
	}, stage)
	local grow: UIScale = UiKit.make("UIScale", { Scale = 0 }, holder)
	local view = UiSlimes.lookView(spec.look, true)
	view.ZIndex = 4
	view.ImageColor3 = BLACK
	view.ImageTransparency = 1
	view.Parent = holder
	local face: { ImageLabel } = {}
	for _, child in view:GetChildren() do
		if child:IsA("ImageLabel") then
			child.ZIndex = 5
			child.ImageColor3 = BLACK
			child.ImageTransparency = 1
			table.insert(face, child)
		end
	end

	local orbit: { ImageLabel } = {}
	for i = 1, K.Orbit do
		local texture = if spec.kind == "secret" and i % 2 == 0 then T.arcaneStar else T.star
		local star = picture(stage, texture, D.OrbitSize, colours[(i - 1) % #colours + 1], 5)
		table.insert(orbit, star)
	end

	-- the shower: thrown out of the slime (radial), or a Material's glitter raining over the whole screen
	local rain = K.Rain == true
	local pieces: { Piece } = {}
	for i = 1, K.Pieces do
		local texture = if spec.kind == "secret" and i % 3 == 0 then T.arcaneStar else T.star
		local px = short * lerp(D.PieceMin, D.PieceMax, math.random())
		local label: ImageLabel = UiKit.make("ImageLabel", {
			BackgroundTransparency = 1,
			Image = texture,
			ImageColor3 = colours[math.random(1, #colours)],
			ImageTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(px, px),
			Rotation = math.random(0, 359),
			ZIndex = 7,
		}, if rain then gui else stage)
		local angle = math.random() * math.pi * 2
		table.insert(pieces, {
			label = label,
			-- (a little more upward than downward, as the original's confetti)
			dir = Vector2.new(math.cos(angle), math.sin(angle) * 0.8 - 0.15),
			fly = lerp(D.FlyMin, D.FlyMax, math.random()),
			life = lerp(D.LifeMin, D.LifeMax, math.random()),
			delay = if rain then math.random() * (K.Hold - D.ColourAt - D.LifeMax) else math.random() * 0.2,
			spin = math.random(-720, 720),
			px = px,
			x = math.random(),
		})
	end

	local stroke = math.max(1, short * 0.005)
	local block: Frame = UiKit.make("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, D.WordsY),
		Size = UDim2.fromScale(1.25, 0.26),
		ZIndex = 8,
	}, stage)
	local wordScale: UIScale = UiKit.make("UIScale", { Scale = 0 }, block)
	local lines = {
		words(block, D.Title, main:Lerp(WHITE, 0.15), 0, 0.3, stroke),
		words(block, spec.name, Color3.fromHex(D.Cream), 0.3, 0.46, stroke * 1.4),
		words(block, string.upper(K.Tag), main, 0.78, 0.22, stroke),
	}
	local hint: TextLabel = UiKit.make("TextLabel", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 0.975),
		Size = UDim2.fromScale(0.6, 0.038),
		Font = Enum.Font.FredokaOne,
		TextScaled = true,
		TextColor3 = Color3.fromHex(D.Cream),
		TextTransparency = 1,
		Text = D.Hint,
		ZIndex = 9,
	}, gui)

	local closing: number? = nil
	local start = os.clock()
	local tap: TextButton = UiKit.make("TextButton", {
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 10,
	}, gui)
	tap.Activated:Connect(function()
		if not closing and os.clock() - start >= D.MinSeconds then
			closing = os.clock() - start
		end
	end)

	SoundKit.stinger(K.Stinger)
	local sparkled = false
	while gui.Parent do
		RunService.RenderStepped:Wait()
		local t = os.clock() - start
		if not closing and t >= K.Hold then
			closing = t
		end
		local shut = closing
		local vis = if shut then 1 - math.clamp((t - shut) / D.FadeOut, 0, 1) else math.clamp(t / D.FadeIn, 0, 1)
		if shut and vis <= 0 then
			break
		end
		dim.BackgroundTransparency = faded(D.DimTransparency, vis)

		-- the burst at the flash, twice
		for index, card in { burst, burstBack } do
			local k = (t - (index - 1) * D.BurstBackDelay) / D.BurstSeconds
			card.Size = UDim2.fromScale(D.Burst * lerp(0.25, 1, easeOut(k)), D.Burst * lerp(0.25, 1, easeOut(k)))
			card.ImageTransparency = if k < 0 or k >= 1 then 1 else faded(k * k, vis)
			card.Rotation = (index * 2 - 3) * 60 * k
		end

		-- the wheel grows with one turn, then turns on
		local g = easeOut(t / D.WheelGrow)
		local wheelSize = D.Wheel * g * (1 + 0.03 * math.sin(t * 2))
		wheel.Size = UDim2.fromScale(wheelSize, wheelSize)
		wheel.Rotation = 360 * g + 360 * math.max(0, t - D.WheelGrow) / D.WheelSpin
		wheel.ImageTransparency = faded(lerp(1, D.WheelTransparency, g), vis)
		if wheel2 then
			wheel2.Size = UDim2.fromScale(D.Wheel * 0.8 * g, D.Wheel * 0.8 * g)
			wheel2.Rotation = -360 * g - 360 * math.max(0, t - D.WheelGrow) / K.Wheel2Spin
			wheel2.ImageTransparency = faded(lerp(1, D.WheelTransparency + 0.15, g), vis)
		end

		-- the slime: pops in black, its colour comes back, then it bobs and slowly grows
		local c = math.clamp((t - D.ColourAt) / D.ColourSeconds, 0, 1)
		local after = math.max(0, t - D.ColourAt - D.ColourSeconds)
		grow.Scale = pop(t / D.Pop, 1.15) * (1 + D.Zoom * math.min(1, after / math.max(0.1, K.Hold - D.ColourAt)))
		local bob = D.Bob * math.abs(math.sin(math.pi * after / D.BobSeconds))
		holder.Position = UDim2.fromScale(0.5, D.PortraitY - bob)
		local tone = BLACK:Lerp(WHITE, c)
		view.ImageColor3 = tone
		view.ImageTransparency = faded(0, vis)
		for _, label in face do
			label.ImageColor3 = tone
			label.ImageTransparency = faded(0, vis)
		end
		if c > 0 and not sparkled then
			sparkled = true
			SoundKit.play("hatch.sparkle")
		end

		-- the stars going round it, twinkling
		for index, star in orbit do
			local angle = 2 * math.pi * (index / #orbit + t / D.OrbitSeconds)
			local r = D.OrbitRadius * (if index % 2 == 0 then 1.25 else 1) * grow.Scale
			star.Position = UDim2.fromScale(0.5 + r * math.cos(angle), D.PortraitY + r * math.sin(angle) * 0.75)
			local twinkle = D.OrbitSize * (0.7 + 0.3 * math.sin(t * 5 + index))
			star.Size = UDim2.fromScale(twinkle, twinkle)
			star.Rotation = t * 90
			star.ImageTransparency = faded(1 - c, vis)
		end

		-- the shower
		for _, piece in pieces do
			local k = (t - D.ColourAt - piece.delay) / piece.life
			local label = piece.label
			if k <= 0 or k >= 1 then
				label.ImageTransparency = 1
				continue
			end
			if rain then
				label.Position = UDim2.fromScale(piece.x + 0.02 * math.sin(k * 9 + piece.spin), lerp(-0.05, 1.05, k))
			else
				local out = easeOut(k)
				label.Position = UDim2.fromScale(
					0.5 + piece.dir.X * piece.fly * out,
					D.PortraitY + piece.dir.Y * piece.fly * out + D.Fall * k * k
				)
			end
			local size = piece.px * math.min(1, k * 8)
			label.Size = UDim2.fromOffset(size, size)
			label.Rotation = piece.x * 360 + piece.spin * k
			label.ImageTransparency = faded(if k < 0.75 then 0 else (k - 0.75) / 0.25, vis)
		end

		-- the words, then the hint
		local w = (t - D.WordsAt) / D.WordsPop
		wordScale.Scale = if w <= 0 then 0 else pop(w, 1.18)
		local wordAlpha = faded(if w <= 0 then 1 else math.max(0, 1 - w * 2), vis)
		for _, line in lines do
			line.TextTransparency = wordAlpha
			local outline = line:FindFirstChildOfClass("UIStroke")
			if outline then
				outline.Transparency = wordAlpha
			end
		end
		hint.TextTransparency = if t < D.HintAt then 1 else faded(0.25 + 0.25 * math.sin((t - D.HintAt) * 3), vis)
	end
	gui:Destroy()
end

-- Shows a find on the whole screen; one already showing goes first.
function SlimeDebut.play(spec: Spec)
	table.insert(queue, spec)
	if busy then
		return
	end
	busy = true
	task.spawn(function()
		while #queue > 0 do
			local next = table.remove(queue, 1) :: Spec
			local ok, err = pcall(function(): any
				show(next)
				return nil
			end)
			if not ok then
				warn(Config.LogPrefix, "debut failed:", err)
				local screens = Players.LocalPlayer:FindFirstChild("PlayerGui")
				local left = if screens then screens:FindFirstChild("SlimeDebut") else nil
				if left then
					left:Destroy()
				end
			end
		end
		busy = false
	end)
end

return SlimeDebut
