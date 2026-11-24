--!strict
-- The lighthouse by night (Config.World.Lights.Lighthouse; the owner, 2026-11-25: "cho đèn hải đăng phát sáng mạnh và
-- chiếu tia sáng như đèn hải đăng thật lúc về tối"). Its lamp (the part the server marks "Lighthouse") wears a big glow
-- and throws its beams round, turning like a real one, each with a spot light sweeping the ground and the water. By day
-- all of it goes. Only this client's copy changes; the beams rest when the camera is far.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local DayClock = require(ReplicatedStorage.Shared.DayClock)
local VfxLib = require(ReplicatedStorage.Shared.VfxLib)
local PackTextures = require(ReplicatedStorage.Shared.VfxLib.PackTextures)

local W = Config.World.Lights
local L = W.Lighthouse
local TEXTURE = "rbxassetid://" .. (PackTextures :: any)[L.Texture].id
local ATTRIBUTE = "Lighthouse"

type Rig = { pivot: Part, beams: { Beam }, spots: { SpotLight } }

local lamps: { [BasePart]: boolean } = {}
local rigs: { [BasePart]: Rig } = {}
local lit = false

local function fade(from: number, to: number): NumberSequence
	return NumberSequence.new(from, to)
end

-- A beam from the lamp to `tip` (both on the turning pivot), in its look (Core or Haze).
local function beam(pivot: Part, from: Attachment, tip: Attachment, look: any, colour: Color3): Beam
	local b = Instance.new("Beam")
	b.Attachment0 = from
	b.Attachment1 = tip
	b.Texture = TEXTURE
	b.TextureMode = Enum.TextureMode.Stretch
	b.TextureLength = 1
	b.FaceCamera = true
	b.LightEmission = 1
	b.LightInfluence = 0
	b.Brightness = look.Brightness
	b.Color = ColorSequence.new(colour)
	b.Width0 = look.Width[1]
	b.Width1 = look.Width[2]
	b.Transparency = fade(look.Fade[1], look.Fade[2])
	b.Segments = 1
	b.Parent = pivot
	return b
end

-- Night came: the glow, the beams and their spots go up at the lamp.
local function build(lamp: BasePart)
	local own = lamp:FindFirstChildWhichIsA("Light")
	local base = if own then own.Color else lamp.Color
	local colour = base:Lerp(Color3.new(1, 1, 1), L.White)
	local pivot = Instance.new("Part")
	pivot.Name = "LighthouseRig"
	pivot.Size = Vector3.one * L.GlowSize
	pivot.CFrame = CFrame.new(lamp.Position)
	pivot.Transparency = 1
	pivot.Anchored = true
	pivot.CanCollide = false
	pivot.CanQuery = false
	pivot.CanTouch = false
	pivot.CastShadow = false
	pivot.Parent = lamp
	VfxLib.attach(pivot, W.Glow, { palette = { core = { base.R * 255, base.G * 255, base.B * 255 } } })
	local from = Instance.new("Attachment")
	from.Parent = pivot
	local rig: Rig = { pivot = pivot, beams = {}, spots = {} }
	local sag = math.tan(math.rad(L.Tilt)) * L.Length
	for k = 1, L.Beams do
		local turn = CFrame.Angles(0, (k - 1) * 2 * math.pi / L.Beams, 0)
		local tip = Instance.new("Attachment")
		tip.CFrame = turn * CFrame.new(0, -sag, -L.Length)
		tip.Parent = pivot
		table.insert(rig.beams, beam(pivot, from, tip, L.Haze, colour))
		table.insert(rig.beams, beam(pivot, from, tip, L.Core, colour))
		local aim = Instance.new("Attachment")
		aim.CFrame = turn * CFrame.Angles(-math.rad(L.Tilt), 0, 0)
		aim.Parent = pivot
		local spot = Instance.new("SpotLight")
		spot.Face = Enum.NormalId.Front
		spot.Color = colour
		spot.Brightness = L.Spot.Brightness
		spot.Range = L.Spot.Range
		spot.Angle = L.Spot.Angle
		spot.Shadows = false
		spot.Parent = aim
		table.insert(rig.spots, spot)
	end
	rigs[lamp] = rig
end

local function drop(lamp: BasePart)
	local rig = rigs[lamp]
	if rig then
		VfxLib.detach(rig.pivot)
		rig.pivot:Destroy()
		rigs[lamp] = nil
	end
end

local function take(inst: Instance)
	if inst:IsA("BasePart") and inst:GetAttribute(ATTRIBUTE) then
		lamps[inst] = true
		if lit then
			build(inst)
		end
	end
end

for _, inst in workspace:GetDescendants() do
	take(inst)
end
workspace.DescendantAdded:Connect(take)

-- (the beams turn every frame, only by night and near)
RunService.RenderStepped:Connect(function()
	if not lit then
		return
	end
	local camera = workspace.CurrentCamera
	local eye = if camera then camera.CFrame.Position else Vector3.zero
	local angle = (os.clock() % L.Round) / L.Round * 2 * math.pi
	for lamp, rig in rigs do
		if not lamp.Parent then
			drop(lamp)
			lamps[lamp] = nil
			continue
		end
		local near = (lamp.Position - eye).Magnitude <= L.ShowStuds
		for _, b in rig.beams do
			b.Enabled = near
		end
		if near then
			rig.pivot.CFrame = CFrame.new(lamp.Position) * CFrame.Angles(0, -angle, 0)
		end
	end
end)

-- (night follows the hour on the clock Lighting shows, as the lamps do: client/WorldLights)
while true do
	local now = DayClock.night(Lighting.ClockTime) >= W.LampsOnAt
	if now ~= lit then
		lit = now
		for lamp in lamps do
			if not lamp.Parent then
				lamps[lamp] = nil
			elseif lit then
				build(lamp)
			else
				drop(lamp)
			end
		end
	end
	task.wait(1)
end
