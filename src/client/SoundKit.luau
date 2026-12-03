--!strict
-- The one way the game plays a sound (docs/SOUND.md): the mix's groups under SoundService, one-shots from the thing
-- that makes them (a part, an attachment or a point of the world, rolling off with distance) or flat for this player,
-- a fresh take at a jittered pitch and volume each time, a cooldown a cue, a cap on voices; the music's fight state,
-- its stingers and its ducks. Client only. A sound that does not load is skipped quietly. The places' music, beds and
-- loops are client/SoundScape's.
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Config)
local SoundRules = require(ReplicatedStorage.Shared.SoundRules)

local S = Config.Sound
local Mix = S.Mix
local FX: { [string]: { number } } = S.Fx :: any
local CALLS: { [string]: { number } } = S.Calls :: any
local STINGERS: { [string]: { number } } = S.Stingers :: any
local LOOPS: { [string]: { number } } = S.Loops :: any

local SoundKit = {}

-- ===== The groups =====

local groups: { [string]: SoundGroup } = {}
local function groupOf(name: string): SoundGroup
	local made = groups[name]
	if made then
		return made
	end
	local found = SoundService:FindFirstChild(name)
	local group: SoundGroup = if found and found:IsA("SoundGroup") then found else Instance.new("SoundGroup")
	group.Name = name
	group.Volume = (Mix.Groups :: any)[name] or 1
	if name == "Master" then
		group.Parent = SoundService
		local c = Mix.Compressor
		local compressor = Instance.new("CompressorSoundEffect")
		compressor.Threshold, compressor.Ratio = c.Threshold, c.Ratio
		compressor.Attack, compressor.Release, compressor.GainMakeup = c.Attack, c.Release, c.GainMakeup
		compressor.Parent = group
	else
		group.Parent = groupOf("Master")
	end
	groups[name] = group
	return group
end
SoundKit.group = groupOf
for name in Mix.Groups :: any do
	groupOf(name)
end

-- ===== One-shots =====

local voices = 0
local lastTake: { [string]: number } = {}
local lastAt: { [string]: number } = {}
local stamps: { [string]: number } = {}
local pool: { Attachment } = {}

local function camera(): Vector3?
	local cam = workspace.CurrentCamera
	-- (the listener is the camera: distances are from it)
	return if cam then cam.CFrame.Position else nil
end

-- True (and stamped) when `tag` has not been used for `seconds`: a cooldown for one thing (a slime's work, a monster's
-- voice), on top of the cue's own.
function SoundKit.ready(tag: string, seconds: number): boolean
	local now = os.clock()
	if now - (stamps[tag] or -math.huge) < seconds then
		return false
	end
	stamps[tag] = now
	return true
end

local function pickId(key: string, list: { number }): number
	local index = SoundRules.take(#list, lastTake[key], math.random())
	lastTake[key] = index
	return list[index]
end

-- Plays cue `key` (Config.Sound.Fx or Calls) at `where`: a BasePart or Attachment (it rides it), a point of the world,
-- or nil (flat, for this player only). Nil when skipped: cooling down, too far, too many voices, no such cue.
function SoundKit.play(key: string, where: (BasePart | Attachment | Vector3)?, volume: number?): Sound?
	local list = FX[key] or CALLS[key] or LOOPS[key]
	if not list or #list == 0 then
		return nil
	end
	local cue = SoundRules.cue(key)
	local now = os.clock()
	if now - (lastAt[key] or -math.huge) < cue.Cooldown or voices >= Mix.MaxVoices then
		return nil
	end
	local position: Vector3? = nil
	if typeof(where) == "Vector3" then
		position = where
	elseif typeof(where) == "Instance" then
		position = if where:IsA("Attachment") then where.WorldPosition else (where :: BasePart).Position
	end
	local eye = camera()
	if position and eye and (position - eye).Magnitude > Mix.HearRange then
		return nil
	end
	lastAt[key] = now
	local sound = Instance.new("Sound")
	sound.Name = key
	sound.SoundId = "rbxassetid://" .. pickId(key, list)
	local jitter = if cue.Steady then 0 else 1
	sound.Volume = (volume or cue.Volume) * (1 + (math.random() * 2 - 1) * Mix.VolumeJitter * jitter)
	sound.PlaybackSpeed = 1 + (math.random() * 2 - 1) * Mix.PitchJitter * jitter
	sound.SoundGroup = groupOf(cue.Group)
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance = cue.MinDistance
	sound.RollOffMaxDistance = cue.MaxDistance
	local holder: Attachment? = nil
	if typeof(where) == "Vector3" then
		holder = table.remove(pool) or Instance.new("Attachment")
		local made = holder :: Attachment
		made.WorldPosition = where
		made.Parent = workspace.Terrain
		sound.Parent = made
	elseif typeof(where) == "Instance" then
		sound.Parent = where
	else
		sound.Parent = SoundService
	end
	voices += 1
	local done = false
	local function finish()
		if done then
			return
		end
		done = true
		voices -= 1
		sound:Destroy()
		if holder then
			holder.Parent = nil
			table.insert(pool, holder)
		end
	end
	sound.Ended:Once(finish)
	-- (never loaded, its holder streamed out, or a long recording: it fades and goes anyway)
	task.delay(Mix.Longest, function()
		if not done then
			TweenService:Create(sound, TweenInfo.new(1), { Volume = 0 }):Play()
			task.delay(1, finish)
		end
	end)
	sound:Play()
	return sound
end

-- ===== Music =====

local duckUntil = 0
local function musicGroup(): SoundGroup
	return groupOf("Music")
end

-- The music goes down for a breath (a crit, a boss's roar, a stinger), then back.
function SoundKit.duck(seconds: number?)
	local d = Mix.Duck
	local hold = seconds or d.Hold
	local base = (Mix.Groups :: any).Music
	local untilAt = os.clock() + d.Down + hold
	if untilAt <= duckUntil then
		return
	end
	local wasDown = os.clock() < duckUntil
	duckUntil = untilAt
	if not wasDown then
		TweenService:Create(musicGroup(), TweenInfo.new(d.Down), { Volume = base * d.Amount }):Play()
	end
	task.delay(d.Down + hold, function()
		if os.clock() >= duckUntil - 0.01 then
			TweenService:Create(musicGroup(), TweenInfo.new(d.Up), { Volume = base }):Play()
		end
	end)
end

-- A one-shot of music over the ducked track (Config.Sound.Stingers), flat for this player.
function SoundKit.stinger(key: string): Sound?
	local list = STINGERS[key]
	if not list or #list == 0 then
		return nil
	end
	local sound = Instance.new("Sound")
	sound.Name = "Stinger_" .. key
	sound.SoundId = "rbxassetid://" .. pickId("stinger." .. key, list)
	sound.Volume = Mix.StingerVolume
	sound.SoundGroup = groupOf("Master")
	sound.Parent = SoundService
	sound.Loaded:Once(function()
		SoundKit.duck(sound.TimeLength)
	end)
	sound.Ended:Once(function()
		sound:Destroy()
	end)
	task.delay(20, function()
		sound:Destroy()
	end)
	sound:Play()
	if sound.IsLoaded then
		SoundKit.duck(sound.TimeLength)
	end
	return sound
end

-- Loads a set of cues ahead (a fight's at its start), so their first blow is heard on time. Through Sound instances, not
-- id strings: PreloadAsync reads a bare id as an image ("Asset type does not match requested type"). Each id once.
local preloaded: { [number]: boolean } = {}
function SoundKit.preload(prefix: string)
	local sounds: { Instance } = {}
	for key, list in FX do
		if string.sub(key, 1, #prefix) == prefix then
			for _, id in list do
				if not preloaded[id] then
					preloaded[id] = true
					local probe = Instance.new("Sound")
					probe.SoundId = "rbxassetid://" .. id
					table.insert(sounds, probe)
				end
			end
		end
	end
	if #sounds == 0 then
		return
	end
	task.spawn(function()
		pcall(ContentProvider.PreloadAsync, ContentProvider, sounds)
		for _, probe in sounds do
			probe:Destroy()
		end
	end)
end

-- The fight the music follows (fight, boss, mega, arena, dungeon) and where it is; nil when it is over. Highest wins:
-- a boss over a plain fight while both are set.
-- (the bandstand's concert is the lowest: any fight's music wins over it)
local RANK = { concert = 0, dungeon = 1, fight = 2, arena = 3, boss = 4, mega = 5 }
local fightKind: string? = nil
local fightAt: Vector3? = nil
function SoundKit.setFight(kind: string?, centre: Vector3?)
	if kind and fightKind and (RANK :: any)[fightKind] > ((RANK :: any)[kind] or 0) then
		return
	end
	fightKind, fightAt = kind, centre
end

-- The fight's music key, or nil (SoundScape plays the place's).
function SoundKit.fight(): (string?, Vector3?)
	return fightKind, fightAt
end

return SoundKit
