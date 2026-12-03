--!strict
-- The bandstand's concert, as this client sees it (the owner, 2026-12-03: "hoành tráng ... có đèn, ánh sáng, hiệu ứng phù
-- hợp ... như một buổi concert"; Config.Concert, the clock shared/Concert). While a show runs (ReplicatedStorage
-- ConcertStart / ConcertEnd, from the server) and the camera is near a village's bandstand: stage lights over the drum's
-- rim, each a spot light and a beam, some on the performer and some swept over the crowd, their colours going round on the
-- beat, a glow on the performer; the effects on the show's peaks (glitter on the big landings, hearts over the crowd,
-- bubbles on the wave, the finale's bursts); the concert music and the crowd's cheers. It also keeps SlimeMotion on the
-- show's clock, so every performer and crowd slime moves on the beat. Only this client's copy; nothing here decides a rule.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Concert = require(ReplicatedStorage.Shared.Concert)
local Config = require(ReplicatedStorage.Shared.Config)
local PackTextures = require(ReplicatedStorage.Shared.VfxLib.PackTextures)
local SlimeMotion = require(ReplicatedStorage.Shared.SlimeMotion)
local SoundKit = require(script.Parent.SoundKit)
local VfxLib = require(ReplicatedStorage.Shared.VfxLib)

local C = Config.Concert
local L = C.Lights
local TEXTURE = "rbxassetid://" .. (PackTextures :: any)[L.Texture].id

type Stage = {
	floor: BasePart,
	centre: Vector3, -- the drum's top, middle
	out: Vector3, -- the way the stage faces (down its ramp, to the crowd)
	crowd: Vector3, -- the crowd's middle on the ground
	radius: number,
}
type Rig = {
	pivot: Part,
	sources: { Attachment },
	targets: { Attachment },
	spots: { SpotLight },
	beams: { { Beam } },
	glow: PointLight,
}

local rigs: { [BasePart]: Rig } = {}
local lastBeat = -1
local lastAct = ""

local function colour(k: number): Color3
	local c = L.Colours[(k - 1) % #L.Colours + 1]
	return Color3.fromRGB(c[1], c[2], c[3])
end

-- Every village's bandstand that stands now, measured from its solids as the server's places are (server/Spots).
local function stages(): { [BasePart]: Stage }
	local out: { [BasePart]: Stage } = {}
	local world = workspace:FindFirstChild("Villages")
	local map = workspace:FindFirstChild("Map")
	if not world or not map then
		return out
	end
	for _, root in world:GetChildren() do
		local plotNumber = root:GetAttribute("Plot")
		local plot = if type(plotNumber) == "number" then map:FindFirstChild("Plot" .. plotNumber) else nil
		local village = if plot then plot:FindFirstChild("Village") else nil
		local floor = if village then village:FindFirstChild("BandstandFloor", true) else nil
		local ramp = if village then village:FindFirstChild("BandstandSteps", true) else nil
		if floor and ramp and floor:IsA("BasePart") and ramp:IsA("BasePart") then
			local top = floor.Position.Y + floor.Size.X / 2
			local centre = Vector3.new(floor.Position.X, top, floor.Position.Z)
			local away = Vector3.new(ramp.Position.X - centre.X, 0, ramp.Position.Z - centre.Z).Unit
			local ground = floor.Position.Y - floor.Size.X / 2
			local foot = Vector3.new(ramp.Position.X, ground, ramp.Position.Z) + away * (ramp.Size.Z / 2 + C.FootOut)
			out[floor] = {
				floor = floor,
				centre = centre,
				out = away,
				crowd = foot + away * 7,
				radius = floor.Size.Y / 2,
			}
		end
	end
	return out
end

local function beam(pivot: Part, from: Attachment, tip: Attachment, look: any): Beam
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
	b.Width0 = look.Width[1]
	b.Width1 = look.Width[2]
	b.Transparency = NumberSequence.new(look.Fade[1], look.Fade[2])
	b.Segments = 1
	b.Parent = pivot
	return b
end

-- The show's lights go up at a stage: Spots lamps round the drum's rim, Lift high, and a glow over the middle.
local function build(stage: Stage): Rig
	local pivot = Instance.new("Part")
	pivot.Name = "ConcertRig"
	pivot.Size = Vector3.one
	pivot.CFrame = CFrame.new(stage.centre)
	pivot.Transparency = 1
	pivot.Anchored = true
	pivot.CanCollide = false
	pivot.CanQuery = false
	pivot.CanTouch = false
	pivot.CastShadow = false
	pivot.Parent = workspace
	local rig: Rig = { pivot = pivot, sources = {}, targets = {}, spots = {}, beams = {}, glow = nil :: any }
	for _ = 1, L.Spots do
		local source = Instance.new("Attachment")
		source.Parent = pivot
		local target = Instance.new("Attachment")
		target.Parent = pivot
		local spot = Instance.new("SpotLight")
		spot.Face = Enum.NormalId.Front
		spot.Brightness = L.Spot.Brightness
		spot.Range = L.Spot.Range
		spot.Angle = L.Spot.Angle
		spot.Shadows = false
		spot.Parent = source
		table.insert(rig.sources, source)
		table.insert(rig.targets, target)
		table.insert(rig.spots, spot)
		table.insert(rig.beams, { beam(pivot, source, target, L.Haze), beam(pivot, source, target, L.Core) })
	end
	local middle = Instance.new("Attachment")
	middle.Position = Vector3.new(0, 3, 0)
	middle.Parent = pivot
	local glow = Instance.new("PointLight")
	glow.Brightness = L.Glow.Brightness
	glow.Range = L.Glow.Range
	glow.Shadows = false
	glow.Parent = middle
	rig.glow = glow
	return rig
end

local function drop(floor: BasePart)
	local rig = rigs[floor]
	if rig then
		rig.pivot:Destroy()
		rigs[floor] = nil
	end
end

-- Where the slimes of this stage's village are: the performer's place and the crowd's (their legs' ends; still at the show).
local function slimesOf(floor: BasePart): (Vector3?, { Vector3 })
	local performer: Vector3? = nil
	local crowd: { Vector3 } = {}
	local world = workspace:FindFirstChild("Villages")
	if not world then
		return nil, crowd
	end
	for _, root in world:GetChildren() do
		local slimes = root:FindFirstChild("Slimes")
		if slimes and floor:IsDescendantOf(workspace) then
			for _, config in slimes:GetChildren() do
				local action = config:GetAttribute("Action")
				if action == "perform" or action == "cheer" then
					local x, y, z = config:GetAttribute("ToX"), config:GetAttribute("ToY"), config:GetAttribute("ToZ")
					if type(x) == "number" and type(y) == "number" and type(z) == "number" then
						local at = Vector3.new(x, y, z)
						if (at - floor.Position).Magnitude <= 60 then
							if action == "perform" then
								performer = at
							else
								table.insert(crowd, at)
							end
						end
					end
				end
			end
		end
	end
	return performer, crowd
end

local function play(id: string, at: Vector3)
	pcall(VfxLib.play, id, at, { scale = C.Fx.Scale })
end

-- Once a beat at the nearest stage: the effects and cheers of the show's peaks.
local function peaks(stage: Stage, act: string, beat: number)
	local performer, crowd = slimesOf(stage.floor)
	local up = Vector3.new(0, 3, 0)
	local star = (performer or stage.centre) + up
	if act ~= lastAct then
		lastAct = act
		if act ~= "intro" and #crowd > 0 then
			SoundKit.play("cheer", stage.crowd)
		end
	end
	if act == "jump" and beat % 4 == 1 then
		-- (the landing of the big jump on the beat before)
		play(C.Fx.Land, star)
	elseif act == "wave" and beat % 8 == 0 and #crowd > 0 then
		play(C.Fx.Bubbles, stage.crowd + Vector3.new(0, 4, 0))
	elseif act == "call" and beat % 8 == 4 and #crowd > 0 then
		SoundKit.play("cheer", stage.crowd)
	elseif act == "finale" then
		if beat % 8 == 0 then
			play(C.Fx.Land, star)
		end
		if beat == 28 or beat == 31 then
			for _, id in C.Fx.Finale do
				play(id, star + up)
			end
			SoundKit.play("cheer", stage.crowd)
		end
	end
	if
		#crowd > 0
		and beat % C.Fx.HeartsEvery == 2
		and (act == "groove" or act == "call" or act == "finale" or act == "bow")
	then
		play(C.Fx.Hearts, crowd[math.random(#crowd)] + up)
	end
end

-- Every frame: the slimes' show clock, the lights' aim and colours.
RunService.RenderStepped:Connect(function()
	local start = ReplicatedStorage:GetAttribute("ConcertStart")
	local now = workspace:GetServerTimeNow()
	local on = type(start) == "number" and start > 0 and now - start < C.ShowSeconds
	SlimeMotion.showStart = if on then start :: number else 0
	SlimeMotion.now = now
	if not on then
		for floor in rigs do
			drop(floor)
		end
		return
	end
	local t = now - (start :: number)
	local act, beat, share = Concert.moment(t)
	local beatKey = math.floor(t / Concert.beatSeconds())
	local camera = workspace.CurrentCamera
	local eye = if camera then camera.CFrame.Position else Vector3.zero
	for floor in rigs do
		if not floor:IsDescendantOf(workspace) or (floor.Position - eye).Magnitude > L.ShowStuds then
			drop(floor)
		end
	end
	local nearest: Stage? = nil
	for floor, stage in stages() do
		if (floor.Position - eye).Magnitude > L.ShowStuds then
			continue
		end
		if not nearest or (floor.Position - eye).Magnitude < (nearest.floor.Position - eye).Magnitude then
			nearest = stage
		end
		local rig = rigs[floor] or build(stage)
		rigs[floor] = rig
		local performer = slimesOf(floor)
		local onStage = (performer or stage.centre) + Vector3.new(0, 1.5, 0)
		local across = Vector3.new(-stage.out.Z, 0, stage.out.X)
		local fullBeat = beat + share
		for k = 1, L.Spots do
			-- the lamps round the rim, the first half of them on the performer, the rest swept over the crowd
			local angle = (k - 0.5) / L.Spots * math.pi * 2
			local rim = stage.centre
				+ Vector3.new(math.cos(angle), 0, math.sin(angle)) * stage.radius * L.RimShare
				+ Vector3.new(0, L.Lift, 0)
			local aim
			if k % 2 == 1 then
				aim = onStage + across * (0.8 * math.sin(math.pi * fullBeat / 2 + k))
			else
				local sweep = math.sin(math.pi * 2 * (fullBeat / L.SweepBeats) + k)
				aim = stage.crowd + across * (L.Sweep * sweep)
			end
			rig.sources[k].WorldCFrame = CFrame.lookAt(rim, aim)
			rig.targets[k].WorldPosition = aim
			local tint = colour(beatKey + k)
			-- (a flash on the beat, then down: the lights pulse with the music)
			local level = 0.55 + 0.45 * (1 - share)
			rig.spots[k].Color = tint
			rig.spots[k].Brightness = L.Spot.Brightness * level
			for _, b in rig.beams[k] do
				b.Color = ColorSequence.new(tint)
			end
		end
		rig.glow.Color = colour(beatKey)
		rig.glow.Brightness = L.Glow.Brightness * (0.6 + 0.4 * (1 - share))
		rig.pivot.CFrame = CFrame.new(stage.centre)
	end
	-- the music while near a show (any fight's music wins: SoundKit's ranks)
	if nearest then
		SoundKit.setFight("concert", nearest.centre)
	elseif SoundKit.fight() == "concert" then
		SoundKit.setFight(nil)
	end
	if nearest and beatKey ~= lastBeat then
		lastBeat = beatKey
		peaks(nearest, act, beat)
	end
end)

-- (the effects' pictures loaded before the first show needs them)
task.spawn(function()
	pcall(VfxLib.preload, { C.Fx.Land, C.Fx.Hearts, C.Fx.Bubbles, C.Fx.Finale[1], C.Fx.Finale[2] })
end)

-- a show that ended: the music goes back to the place's
task.spawn(function()
	while true do
		task.wait(1)
		local start = ReplicatedStorage:GetAttribute("ConcertStart")
		if (type(start) ~= "number" or start <= 0) and SoundKit.fight() == "concert" then
			SoundKit.setFight(nil)
		end
	end
end)
