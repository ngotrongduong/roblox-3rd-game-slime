--!strict
-- The sound of the places (docs/SOUND.md sections 4, 5): where the player is (a village, the Market, the Heart, a
-- region, a Dungeon map, the Arena) picks the music (shuffled tracks with a rest between, a fight's track looping over
-- them: client/SoundKit.setFight), the ambience bed by day or night (its takes crossfaded so a seam is never heard),
-- calls now and then from a random side, the place's echo, and the loops of the things that make sound near the camera
-- (water, fire, mills, flags, the forge, portals, crowds), the nearest few, each in its own emitter moved to its source
-- (streaming is on: a source that streamed out is simply dropped).
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local ArenaStage = require(script.Parent.ArenaStage)
local Config = require(ReplicatedStorage.Shared.Config)
local DayClock = require(ReplicatedStorage.Shared.DayClock)
local MapView = require(ReplicatedStorage.Shared.MapView)
local SoundKit = require(script.Parent.SoundKit)
local SoundRules = require(ReplicatedStorage.Shared.SoundRules)
local WorldPlan = require(ReplicatedStorage.Shared.WorldPlan)

local S = Config.Sound
local Mix = S.Mix
local MUSIC: { [string]: { number } } = S.Music :: any
local BEDS: { [string]: { number } } = S.Beds :: any
local LOOPS: { [string]: { number } } = S.Loops :: any
local RANGE: { [string]: number } = Mix.Loops.Range :: any
local player = Players.LocalPlayer

local function made(id: number, group: string, volume: number, looped: boolean): Sound
	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://" .. id
	sound.Volume = volume
	sound.Looped = looped
	sound.SoundGroup = SoundKit.group(group)
	return sound
end

local function fadeOut(sound: Sound?, seconds: number)
	if sound then
		TweenService:Create(sound, TweenInfo.new(seconds), { Volume = 0 }):Play()
		task.delay(seconds, function()
			sound:Destroy()
		end)
	end
end

local function fadeIn(sound: Sound, volume: number, seconds: number)
	sound.Volume = 0
	sound:Play()
	TweenService:Create(sound, TweenInfo.new(seconds), { Volume = volume }):Play()
end

-- ===== Music =====

local musicKey: string? = nil
local track: Sound? = nil
local ended = false
local looping = false
local restUntil = 0
local order: { number } = {}
local nextIndex = 1

local function shuffle(count: number)
	order = {}
	for i = 1, count do
		table.insert(order, math.random(1, i), i)
	end
	nextIndex = 1
end

local function playNext(list: { number })
	if nextIndex > #order then
		shuffle(#list)
	end
	local id = list[order[nextIndex]]
	nextIndex += 1
	fadeOut(track, Mix.MusicFade)
	local sound = made(id, "Music", 0, looping)
	sound.Name = "Music"
	sound.Parent = SoundService
	ended = false
	local started = os.clock()
	sound.Ended:Once(function()
		ended = true
	end)
	-- (a track that never loads counts as ended, so the next one is tried)
	task.delay(15, function()
		if track == sound and not sound.IsLoaded and os.clock() - started >= 15 then
			ended = true
		end
	end)
	track = sound
	restUntil = 0
	fadeIn(sound, Mix.MusicVolume, Mix.MusicFade)
end

local function music(key: string, loop: boolean)
	local list = MUSIC[key]
	if not list then
		return
	end
	if key ~= musicKey then
		musicKey, looping = key, loop
		shuffle(#list)
		playNext(list)
		return
	end
	if ended and not looping then
		if restUntil == 0 then
			local rest = Mix.Rest
			restUntil = os.clock() + rest[1] + math.random() * (rest[2] - rest[1])
		elseif os.clock() >= restUntil then
			playNext(list)
		end
	end
end

-- ===== The bed =====

local bedKey: string? = nil
local bed: Sound? = nil
local bedTake = 1

local function playBed(key: string, take: number)
	local list = BEDS[key]
	if not list then
		return
	end
	bedKey, bedTake = key, take
	fadeOut(bed, Mix.BedFade)
	local sound = made(list[(take - 1) % #list + 1], "Ambience", 0, false)
	sound.Name = "Bed"
	sound.Parent = SoundService
	bed = sound
	fadeIn(sound, Mix.BedVolume, Mix.BedFade)
end

local function ambience(key: string)
	if key ~= bedKey then
		playBed(key, 1)
		return
	end
	local sound = bed
	if sound and (not sound.IsPlaying or sound.TimePosition >= sound.TimeLength - Mix.BedFade) and sound.IsLoaded then
		-- (the next take comes in before this one ends)
		playBed(key, bedTake + 1)
	end
end

-- ===== Calls =====

local nextCall = os.clock() + Mix.Calls[1]
local function calls(place: string, night: boolean, focus: Vector3)
	if os.clock() < nextCall then
		return
	end
	local c = Mix.Calls
	nextCall = os.clock() + c[1] + math.random() * (c[2] - c[1])
	local list = SoundRules.calls(place, night)
	if #list == 0 then
		return
	end
	local d = Mix.CallDistance
	local angle = math.random() * 2 * math.pi
	local far = d[1] + math.random() * (d[2] - d[1])
	SoundKit.play(
		list[math.random(1, #list)],
		focus + Vector3.new(math.cos(angle) * far, 4, math.sin(angle) * far),
		Mix.CallVolume
	)
end

-- ===== Loops near the camera =====

-- Every thing that makes a sound, by its kind; it is where its part is (a model's pivot).
local sources: { [Instance]: string } = {}

local function where(inst: Instance): Vector3?
	if inst:IsA("BasePart") then
		return inst.Position
	elseif inst:IsA("Attachment") then
		return inst.WorldPosition
	elseif inst:IsA("Model") then
		return inst:GetPivot().Position
	end
	return nil
end

local function add(inst: Instance, kind: string)
	if inst:IsA("BasePart") or inst:IsA("Attachment") or inst:IsA("Model") then
		sources[inst] = kind
	end
end

local function take(inst: Instance)
	local name = inst.Name
	if name == "FireAnchor" then
		add(inst, "torch")
	elseif name == "FallFoot" and inst.Parent and inst.Parent.Name == "Crownfall" then
		add(inst, "waterfall")
	elseif name == "WaterJet" and inst.Parent then
		add(inst.Parent, "fountain")
	elseif name == "Fountain" and inst:IsA("Model") then
		add(inst, "fountain")
	elseif name == "Blacksmith" and inst:IsA("Model") then
		add(inst, "forge")
	elseif inst.Parent and inst.Parent.Name == "DungeonPortals" and inst.Parent.Parent == workspace then
		add(inst, "portal")
	elseif inst.Parent and inst.Parent.Name == "ZoneCrowdActors" then
		add(inst, "crowd")
	end
end

local function tagged(tag: string, kind: string, of: (Instance) -> Instance?)
	local function on(inst: Instance)
		local source = of(inst)
		if source then
			add(source, kind)
		end
	end
	for _, inst in CollectionService:GetTagged(tag) do
		on(inst)
	end
	CollectionService:GetInstanceAddedSignal(tag):Connect(on)
end

local function itself(inst: Instance): Instance?
	return inst
end
tagged("Flicker", "fire", function(inst)
	return inst.Parent
end)
tagged("Turn", "mill", itself)
tagged("WavingFlag", "flag", itself)
-- (a pond's fish swim round its `Centre`: one source a pond, an attachment on the ground there)
local ponds: { [Vector3]: boolean } = {}
tagged("PondFish", "pond", function(inst)
	local centre = inst:GetAttribute("Centre")
	if typeof(centre) ~= "Vector3" then
		return nil
	end
	local key = Vector3.new(math.round(centre.X), math.round(centre.Y), math.round(centre.Z))
	if ponds[key] then
		return nil
	end
	ponds[key] = true
	local at = Instance.new("Attachment")
	at.Name = "PondSound"
	at.WorldPosition = centre
	at.Parent = workspace.Terrain
	return at
end)
for _, inst in workspace:GetDescendants() do
	take(inst)
end
workspace.DescendantAdded:Connect(take)

-- One emitter for the river (at its nearest point to the camera) and one for the sea (on the shore line).
local river = Instance.new("Attachment")
river.Name = "RiverSound"
river.Parent = workspace.Terrain
local sea = Instance.new("Attachment")
sea.Name = "SeaSound"
sea.Parent = workspace.Terrain
sources[river] = "river"
sources[sea] = "sea"

local function nearestOnRiver(x: number, z: number): (number, number)
	local points = WorldPlan.River.points
	local bx, bz, best = points[1][1], points[1][2], math.huge
	for i = 1, #points - 1 do
		local ax, az = points[i][1], points[i][2]
		local dx, dz = points[i + 1][1] - ax, points[i + 1][2] - az
		local t = math.clamp(((x - ax) * dx + (z - az) * dz) / (dx * dx + dz * dz), 0, 1)
		local px, pz = ax + dx * t, az + dz * t
		local d = (x - px) ^ 2 + (z - pz) ^ 2
		if d < best then
			bx, bz, best = px, pz, d
		end
	end
	return bx, bz
end

type Playing = { sound: Sound, holder: Attachment }
local playing: { [Instance]: Playing } = {}

local function loops(eye: Vector3, focus: Vector3)
	local o = WorldPlan.Origin
	local px, pz = MapView.plan(focus.X, focus.Z)
	local rx, rz = nearestOnRiver(px, pz)
	river.WorldPosition = Vector3.new(rx + o.x, focus.Y, rz + o.z)
	sea.WorldPosition = Vector3.new(focus.X, focus.Y, WorldPlan.SeaZ + o.z)
	-- the nearest few within their range
	local near: { { inst: Instance, d: number } } = {}
	for inst, kind in sources do
		if not inst.Parent then
			sources[inst] = nil
		else
			local at = where(inst)
			local d = if at then (at - eye).Magnitude else math.huge
			if d <= (RANGE[kind] or 0) then
				table.insert(near, { inst = inst, d = d })
			end
		end
	end
	table.sort(near, function(a, b)
		return a.d < b.d
	end)
	-- the nearest of each cluster only: a fountain's jets, a campfire's lights or a row of torches is one source, not
	-- one a part (six jets of one fountain took every slot, 2026-11-25)
	local keep: { [Instance]: boolean } = {}
	local kept: { { kind: string, at: Vector3 } } = {}
	local count = 0
	for _, each in near do
		if count >= Mix.Loops.Max then
			break
		end
		local kind = sources[each.inst]
		local at = where(each.inst) :: Vector3
		local close = false
		for _, other in kept do
			if other.kind == kind and (other.at - at).Magnitude < Mix.Loops.Merge then
				close = true
				break
			end
		end
		if not close then
			keep[each.inst] = true
			table.insert(kept, { kind = kind, at = at })
			count += 1
		end
	end
	for inst, each in playing do
		if not keep[inst] then
			playing[inst] = nil
			fadeOut(each.sound, 1)
			task.delay(1, function()
				each.holder:Destroy()
			end)
		end
	end
	for inst in keep do
		local kind = sources[inst]
		local list = LOOPS[kind]
		local each = playing[inst]
		if not each and list then
			local holder = Instance.new("Attachment")
			holder.Name = "LoopSound"
			holder.Parent = workspace.Terrain
			local range = RANGE[kind]
			local sound = made(list[math.random(1, #list)], "Ambience", 0, true)
			sound.RollOffMode = Enum.RollOffMode.InverseTapered
			sound.RollOffMinDistance = range * 0.15
			sound.RollOffMaxDistance = range
			sound.Parent = holder
			sound.Loaded:Once(function()
				-- (each starts somewhere in its recording: two fountains never sound in step)
				sound.TimePosition = math.random() * sound.TimeLength
			end)
			fadeIn(sound, Mix.Loops.Volume, 1)
			each = { sound = sound, holder = holder }
			playing[inst] = each
		end
		local at = where(inst)
		if each and at then
			each.holder.WorldPosition = at
		end
	end
end

-- ===== The look round =====

while true do
	task.wait(Mix.Tick)
	local cam = workspace.CurrentCamera
	if cam then
		local ok, err = pcall(function()
			local focus = cam.Focus.Position
			local night = DayClock.night(Lighting.ClockTime) >= Config.World.Lights.LampsOnAt
			local map = player:GetAttribute("DungeonMap")
			local phase = player:GetAttribute("DungeonPhase")
			local dungeon = if type(map) == "string"
					and map ~= ""
					and type(phase) == "string"
					and phase ~= ""
				then map
				else nil
			local place
			if ArenaStage.active() then
				place = "arena"
			elseif dungeon then
				place = SoundRules.dungeonPlace(dungeon)
			else
				local x, z = MapView.plan(focus.X, focus.Z)
				place = SoundRules.place(x, z)
			end
			local fight = SoundKit.fight()
			if fight then
				music(if fight == "dungeon" and dungeon then "dungeon_" .. dungeon else fight, true)
			else
				music(SoundRules.music(place, night, dungeon), false)
			end
			ambience(if place == "arena" then "arena" else SoundRules.bed(place, night, dungeon))
			SoundService.AmbientReverb = (Enum.ReverbType :: any)[SoundRules.reverb(place)]
			if place ~= "arena" then
				calls(place, night, focus)
			end
			loops(cam.CFrame.Position, focus)
		end)
		if not ok then
			warn(Config.LogPrefix, "sound scape:", err)
		end
	end
end
