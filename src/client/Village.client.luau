--!strict
-- Client-side village inhabitants. The server owns every action and leg clock; this script only draws them.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Concert = require(ReplicatedStorage.Shared.Concert)
local Config = require(ReplicatedStorage.Shared.Config)
local Layout = require(ReplicatedStorage.Shared.Layout)
local HatchReveal = require(script.Parent.HatchReveal)
local ProgressClock = require(script.Parent.ProgressClock)
local SecretFx = require(ReplicatedStorage.Shared.SecretFx)
local SlimeActor = require(script.Parent.SlimeActor)
local UiPotions = require(script.Parent.UiPotions)
local SlimeLook = require(script.Parent.SlimeLook)
local SlimeHelm = require(script.Parent.SlimeHelm)
local SlimeWeapon = require(script.Parent.SlimeWeapon)
local SoundKit = require(script.Parent.SoundKit)
local VfxLib = require(ReplicatedStorage.Shared.VfxLib)
local VillagePath = require(ReplicatedStorage.Shared.VillagePath)
local WorkMoves = require(script.Parent.WorkMoves)

local C = Config.VillageClient
type Entry = {
	config: Configuration,
	model: Model?,
	actor: SlimeActor.Slime?,
	connections: { RBXScriptConnection },
	signature: string,
	lastUpdate: number,
	carryName: string,
	carry: Model?,
	lastAction: string,
	lastEmotion: string,
	lastPhase: string,
	-- the stand's rod hidden by this slime, and the fishing place whose rod it last held
	rod: Model?,
	rodSlot: number,
	-- the tool held in front of the body, the bobber on its line, where the line lands
	tool: Model?,
	toolName: string,
	bobber: Model?,
	castKey: string,
	castPoint: Vector3?,
	-- the item flying between the slime and a bin during a hand event
	flight: Model?,
	flightKey: string,
	-- the start of the last assignment pop drawn
	popAt: number,
	-- the progress clock over the head while a work cycle or a courtship runs
	clock: ProgressClock.Clock?,
	-- a cook's tossed ingredient, a trainee's beat and target (WorkMoves)
	moves: WorkMoves.State,
}
type Village = {
	root: Folder,
	slimes: { [Instance]: Entry },
	eggs: { [Instance]: Model },
	eggClocks: { [Instance]: ProgressClock.Clock },
	connections: { RBXScriptConnection },
}
local villages: { [Folder]: Village } = {}
local logged: { [string]: boolean } = {}
local renderFolder = Instance.new("Folder")
renderFolder.Name = "VillageClientActors"
renderFolder.Parent = workspace

local function missing(name: string)
	if not logged[name] then
		logged[name] = true
		warn(Config.LogPrefix, "missing ClientKit/" .. name .. "; drawing neutral stand-in")
	end
end

local function number(inst: Instance, name: string, default: number): number
	local value = inst:GetAttribute(name)
	return if type(value) == "number" and value == value then value else default
end

local function stringAttr(inst: Instance, name: string, default: string): string
	local value = inst:GetAttribute(name)
	return if type(value) == "string" then value else default
end

local function at(inst: Instance, prefix: string): Vector3
	return Vector3.new(number(inst, prefix .. "X", 0), number(inst, prefix .. "Y", 0), number(inst, prefix .. "Z", 0))
end

local function asset(name: string): Model
	local kit = ReplicatedStorage:FindFirstChild("ClientKit")
	local items = if kit then kit:FindFirstChild("Items") else nil
	local original = if name == "Egg"
		then (if kit then kit:FindFirstChild("Egg") else nil)
		else (if items then items:FindFirstChild(name) else nil)
	local model = Instance.new("Model")
	model.Name = name
	if original and original:IsA("Model") then
		for _, child in original:GetChildren() do
			child:Clone().Parent = model
		end
		-- Keep the kit's pivot (a tool's is the foot of its handle), not the new model's bounding-box centre.
		-- (carried food keeps the centre: it rests on the head by its bounding box)
		if name == "FishingRod" or name == "Hoe" or name == "WateringCan" then
			model.WorldPivot = original:GetPivot()
		end
	elseif original and original:IsA("BasePart") then
		original:Clone().Parent = model
	else
		missing(if name == "Egg" then "Egg" else "Items/" .. name)
		local part = Instance.new("Part")
		part.Name = "MissingArt"
		part.Shape = Enum.PartType.Ball
		part.Size = Vector3.new(C.StandInSize, C.StandInSize, C.StandInSize)
		part.Color = Color3.fromHex(C.StandInColour)
		part.Material = Enum.Material.SmoothPlastic
		part.Parent = model
	end
	for _, desc in model:GetDescendants() do
		if desc:IsA("BasePart") then
			desc.Anchored = true
			desc.CanCollide = false
			desc.CanTouch = false
			desc.CanQuery = false
			desc.CastShadow = false
		end
	end
	return model
end

-- Takes the slime's body (and what it holds or carries) off the screen; the entry stays and can draw it again.
local function dropBody(entry: Entry)
	if entry.actor then
		SlimeActor.destroy(entry.actor)
		entry.actor = nil
	end
	if entry.rod then
		for _, piece in entry.rod:GetDescendants() do
			if piece:IsA("BasePart") then
				piece.LocalTransparencyModifier = 0
			end
		end
		entry.rod = nil
	end
	if entry.model then
		entry.model:Destroy()
		entry.model = nil
	end
	if entry.carry then
		entry.carry:Destroy()
		entry.carry = nil
		entry.carryName = ""
	end
	for _, extra in { entry.tool, entry.bobber, entry.flight } do
		if extra then
			extra:Destroy()
		end
	end
	entry.tool, entry.bobber, entry.flight = nil, nil, nil
	entry.toolName, entry.flightKey, entry.castKey = "", "", ""
	WorkMoves.drop(entry.moves)
	ProgressClock.drop(entry.clock)
	entry.clock = nil
	entry.signature = ""
end

local function clearEntry(entry: Entry)
	for _, conn in entry.connections do
		conn:Disconnect()
	end
	dropBody(entry)
end

-- Whether the camera is within `margin` x MaxDrawDistance of the slime (where its body is, else where its leg starts).
local function withinReach(entry: Entry, margin: number): boolean
	local camera = workspace.CurrentCamera
	if not camera then
		return true
	end
	local origin = if entry.actor then entry.actor.root.Position else at(entry.config, "From")
	return (camera.CFrame.Position - origin).Magnitude < C.MaxDrawDistance * margin
end

-- Its weapon across its back (the Alchemy Kit at its left): the hand of what it wears (SlimeWeapon; a ghost wears none).
local function wearWeapon(entry: Entry)
	local model = entry.model
	if not model then
		return
	end
	local hand: string?, head: string? = nil, nil
	if entry.config:GetAttribute("Ghost") ~= true then
		local ok, worn = pcall(function(): any
			return HttpService:JSONDecode(stringAttr(entry.config, "Gear", ""))
		end)
		hand = if ok and type(worn) == "table" and type(worn.hand) == "string" then worn.hand else nil
		head = if ok and type(worn) == "table" and type(worn.head) == "string" then worn.head else nil
	end
	SlimeWeapon.wear(model, hand)
	-- and its helm on its head (SlimeHelm)
	SlimeHelm.wear(model, head)
end

local function refreshLook(entry: Entry)
	local config = entry.config
	-- Out on a zombie squad: the fight draws the slime (ZombieFight), the village draws nothing until it is back.
	if config:GetAttribute("OutOnSquad") == true then
		if entry.model then
			dropBody(entry)
		end
		return
	end
	-- Every player's village is drawn, but a body is made only for a slime near the camera (the timer below makes it when
	-- the camera comes near, and drops it when the camera goes away).
	if not entry.model and not withinReach(entry, 1) then
		return
	end
	-- A newborn waits for the flash of its hatch reveal (the timer below asks again).
	if not entry.model and HatchReveal.holds(config.Name) then
		return
	end
	if type(config:GetAttribute("Look")) ~= "string" or type(config:GetAttribute("Colour")) ~= "string" then
		return
	end
	local scale = number(config, "Scale", 1)
	local previousScale = if entry.model then tonumber(string.match(entry.signature, "([%d%.]+)$")) else nil
	local attrs = {
		Colour = config:GetAttribute("Colour"),
		DualId = config:GetAttribute("DualId"),
		Material = config:GetAttribute("Material"),
		SecretId = config:GetAttribute("SecretId"),
		Ghost = config:GetAttribute("Ghost"),
		Scale = scale,
	}
	local signature = table.concat({
		stringAttr(config, "Look", ""),
		stringAttr(config, "Colour", ""),
		stringAttr(config, "Material", ""),
		stringAttr(config, "DualId", ""),
		stringAttr(config, "SecretId", ""),
		tostring(config:GetAttribute("Ghost") == true),
	}, "|") .. "|" .. tostring(scale)
	if entry.signature == signature then
		return
	end
	-- Do not rebuild a full face rig on every tiny baby-growth replication.
	if previousScale and math.abs(scale - previousScale) < C.ScaleRebuildThreshold then
		local prefix = string.match(entry.signature, "^(.*)|[%d%.]+$")
		local nextPrefix = string.match(signature, "^(.*)|[%d%.]+$")
		if prefix == nextPrefix then
			return
		end
	end
	local pos = if entry.actor then entry.actor.root else CFrame.new(at(config, "From"))
	if entry.actor then
		SlimeActor.destroy(entry.actor)
	end
	if entry.model then
		entry.model:Destroy()
	end
	local model = SlimeLook.build(attrs)
	model.Name = config.Name
	model:PivotTo(pos)
	model.Parent = renderFolder
	entry.model = model
	entry.actor = SlimeActor.new(model, stringAttr(config, "Emotion", "normal"))
	wearWeapon(entry)
	-- a Secret slime wears its own signature effect, welded to its body (SlimeActor moves the anchored body)
	local variant = SecretFx.variant(stringAttr(config, "SecretId", ""))
	local body = model:FindFirstChild("SlimeBody")
	if variant and body and attrs.Ghost ~= true then
		VfxLib.attach(body, SecretFx.Effect, { variant = variant, weld = true })
	end
	if entry.actor and entry.carry then
		SlimeActor.attach(entry.actor, entry.carry, CFrame.new())
	elseif not entry.actor then
		-- The emergency stand-in still occupies physical space for the local character.
		for _, descendant in model:GetDescendants() do
			if descendant:IsA("BasePart") then
				descendant.CanCollide = true
			end
		end
	end
	entry.signature = signature
	entry.lastEmotion = ""
	entry.lastAction = ""
	entry.lastPhase = ""
	-- the new body holds its tool again on the next update
	if entry.tool then
		entry.tool:Destroy()
		entry.tool = nil
	end
	entry.toolName = ""
	WorkMoves.stopCook(entry.moves)
end

-- The sound a work step starts with (docs/SOUND.md section 6).
local WORK_SOUNDS: { [string]: string } = {
	cast = "fish.cast",
	reel = "fish.reel",
	hoe = "dig",
	plant = "plant",
	water = "water",
	harvest = "harvest",
}

local function actionMotion(action: string, working: string): string?
	if action == "sleep" or action == "ghost" then
		return "sleep"
	elseif action == "eat" then
		return "eat"
	elseif action == "court" or action == "makeup" then
		return "love"
	elseif action == "chat" or action == "greet" then
		return "bounce"
	elseif action == "tag" or action == "splash" or action == "playBaby" then
		return "excited"
	elseif action == "work" then
		if working == "fishing" then
			return "idle"
		elseif working == "garden" then
			return "bounce"
		elseif working == "training" then
			return "excited"
		end
		return "swagger"
	elseif action == "carryBox" or action == "carryKitchen" or action == "carryDish" or action == "carryEgg" then
		return "proud"
	elseif action == "perform" or action == "cheer" then
		-- (the concert: moves on the show's beat, SlimeMotion)
		return action
	end
	return nil
end

-- Face the actual partner selected by the server, not whichever slime is nearest.
local function partnerPosition(village: Village, current: Entry): Vector3?
	local partnerId = stringAttr(current.config, "Partner", "")
	if partnerId == "" then
		return nil
	end
	for _, other in village.slimes do
		if other.config.Name == partnerId and other.actor then
			return other.actor.root.Position
		end
	end
	return nil
end

-- The pond's stage (PondStages names it "PondStage"; the other areas use "AreaStage").
-- (of the village's own plot: every player's village is drawn here, each by the plot its folder says)
local function pondStage(village: Village): Instance?
	local plotNumber = number(village.root, "Plot", 0)
	local map = workspace:FindFirstChild("Map")
	local plot = if map and plotNumber >= 1 then map:FindFirstChild("Plot" .. plotNumber) else nil
	local pond = if plot then plot:FindFirstChild("FishingPondL1") else nil
	return if pond then pond:FindFirstChild("PondStage") or pond:FindFirstChild("AreaStage") else nil
end

local function pondMarker(village: Village, slot: number): BasePart?
	local stage = pondStage(village)
	local marker = if stage then stage:FindFirstChild("WorkSpot" .. math.floor(slot)) else nil
	return if marker and marker:IsA("BasePart") then marker else nil
end

-- The village's training ground (its dummy, punching bag and archery target are a trainee's targets).
local function trainingGround(village: Village): Instance?
	local plotNumber = number(village.root, "Plot", 0)
	local map = workspace:FindFirstChild("Map")
	local plot = if map and plotNumber >= 1 then map:FindFirstChild("Plot" .. plotNumber) else nil
	return if plot then plot:FindFirstChild("TrainingL1") else nil
end

-- The rod resting in the stand nearest a fishing place.
local function stageRod(village: Village, slot: number): Model?
	local stage = pondStage(village)
	local marker = pondMarker(village, slot)
	if not stage or not marker then
		return nil
	end
	local nearest: Model? = nil
	local distance = math.huge
	for _, stand in stage:GetChildren() do
		if stand:IsA("Model") and stand.Name == "RodStand" then
			local d = (stand:GetPivot().Position - marker.Position).Magnitude
			if d < distance then
				distance, nearest = d, stand
			end
		end
	end
	local rod = if nearest then nearest:FindFirstChild("FishingRod") else nil
	return if rod and rod:IsA("Model") then rod else nil
end

local function setHidden(model: Instance, hidden: boolean)
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.LocalTransparencyModifier = if hidden then 1 else 0
		end
	end
end

local function addWaterDrops(carried: Model)
	local spout = carried:FindFirstChildWhichIsA("BasePart", true)
	if not spout then
		return
	end
	local drop = Instance.new("Attachment")
	drop.Name = "WaterDrops"
	-- at the spout's mouth (the can's long axis is its X; CanSpoutSign says which end), raining downward
	drop.Position = Vector3.new(C.CanSpoutSign * spout.Size.X / 2, spout.Size.Y * 0.25, 0)
	drop.Parent = spout
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = "Watering"
	-- Built-in Roblox particle texture: no invented art or image upload needed.
	emitter.Texture = Config.Work.WorkWaterDropTexture
	local rgb = Config.Work.WorkWaterDropColour
	emitter.Color = ColorSequence.new(Color3.fromRGB(rgb[1], rgb[2], rgb[3]))
	emitter.Size = NumberSequence.new(Config.Work.WorkWaterDropSize)
	emitter.Lifetime = NumberRange.new(Config.Work.WorkWaterDropLifetime)
	emitter.Speed = NumberRange.new(Config.Work.WorkWaterDropSpeed)
	emitter.Acceleration = Vector3.new(0, -Config.Work.WorkWaterDropGravity, 0)
	emitter.Rate = Config.Work.WorkDropsPerWater
	emitter.EmissionDirection = Enum.NormalId.Bottom
	emitter.Parent = drop
end

-- One spec the progress clocks read at once, reused so no update allocates.
local clockSpec: ProgressClock.Spec = {
	kind = "",
	start = 0,
	finish = 0,
	position = Vector3.zero,
	size = 1,
}

local function smoothstep(x: number): number
	local t = math.clamp(x, 0, 1)
	return t * t * (3 - 2 * t)
end

local function phaseFraction(config: Configuration, clock: number): number
	local start, finish = number(config, "WorkStart", 0), number(config, "WorkEnd", 0)
	return math.clamp((clock - start) / math.max(finish - start, 0.01), 0, 1)
end

-- Where a held tool's foot sits in the feet frame (front = -Z), from the work phase at this instant: the rod
-- swings back and out for the cast, points over the water while waiting and jerks up while reeling in;
-- the hoe chops.
local function toolPose(config: Configuration, tool: string, clock: number): CFrame
	local phase = stringAttr(config, "WorkPhase", "")
	local moving = clock >= number(config, "LegStart", 0) and clock < number(config, "LegEnd", 0)
	if tool == "WateringCan" then
		-- Over the head, the spout turned to the front and tipped down toward the crop, pouring in small waves.
		local pour = C.CanPourDegrees + C.CanPourWobble * math.sin(clock * C.CanPourHz * math.pi * 2)
		return CFrame.new(0, C.CanUp, -C.CanForward)
			* CFrame.Angles(-math.rad(pour), 0, 0)
			* CFrame.Angles(0, math.rad(C.CanSpoutSign * 90), 0)
	end
	if tool == "Hoe" then
		local swing = C.HoeSwingDegrees * math.max(0, math.sin(clock * C.HoeSwingHz * math.pi * 2))
		return CFrame.new(C.RodGripUp * 0.6, C.RodGripUp * 0.6, -C.RodGripForward)
			* CFrame.Angles(-math.rad(20 + swing), 0, 0)
	end
	local tilt = C.RodWalkTilt
	local atPlace = not moving
		and stringAttr(config, "Working", "") == "fishing"
		and stringAttr(config, "Carry", "") == ""
	if atPlace and phase == "cast" then
		local t = phaseFraction(config, clock)
		if t < C.CastBackShare then
			tilt = C.RodFishTilt + (C.RodBackTilt - C.RodFishTilt) * smoothstep(t / C.CastBackShare)
		else
			local u = smoothstep((t - C.CastBackShare) / (1 - C.CastBackShare) * 3)
			tilt = C.RodBackTilt + (C.RodFishTilt - C.RodBackTilt) * u
		end
	elseif atPlace and phase == "wait" then
		tilt = C.RodFishTilt + 2 * math.sin(clock * 1.7)
	elseif atPlace and phase == "reel" then
		local t = phaseFraction(config, clock)
		tilt = C.RodFishTilt + (C.RodReelTilt - C.RodFishTilt) * t + 4 * math.sin(clock * 15)
	end
	return CFrame.new(0, C.RodGripUp, -C.RodGripForward) * CFrame.Angles(-math.rad(tilt), 0, 0)
end

local function clearLine(entry: Entry)
	if entry.bobber then
		entry.bobber:Destroy()
		entry.bobber = nil
	end
	entry.castKey = ""
end

local waterParams = RaycastParams.new()
waterParams.FilterType = Enum.RaycastFilterType.Exclude
waterParams.FilterDescendantsInstances = { renderFolder }

-- The line and the bobber: on the rod tip during the back swing, flying out in an arc, bobbing on the water,
-- dipping at the bite, then pulled back to the tip.
local function updateLine(entry: Entry, actor: SlimeActor.Slime?, water: Vector3?, phase: string, now: number)
	local rod = entry.tool
	local tip = if rod and entry.toolName == "FishingRod" then rod:FindFirstChild("Tip") else nil
	if not actor or not water or not tip or not tip:IsA("BasePart") then
		if entry.bobber then
			clearLine(entry)
		end
		return
	end
	local key = tostring(number(entry.config, "WorkSlot", 1))
	if entry.castKey ~= key then
		entry.castKey = key
		local hit = workspace:Raycast(water + Vector3.new(0, 10, 0), Vector3.new(0, -30, 0), waterParams)
		entry.castPoint = if hit then hit.Position else water
	end
	if not entry.bobber then
		local bobber = Instance.new("Model")
		bobber.Name = "Bobber"
		local source = asset("FishingRod")
		for _, name in { "BobberBottom", "BobberTop" } do
			local piece = source:FindFirstChild(name)
			if piece and piece:IsA("BasePart") then
				piece.Parent = bobber
			end
		end
		source:Destroy()
		local main = bobber:FindFirstChild("BobberBottom")
		if main and main:IsA("BasePart") then
			bobber.PrimaryPart = main
			local a0 = Instance.new("Attachment")
			a0.Name = "LineTip"
			a0.Parent = tip
			local a1 = Instance.new("Attachment")
			a1.Name = "LineEnd"
			a1.Parent = main
			local beam = Instance.new("Beam")
			beam.Attachment0, beam.Attachment1 = a0, a1
			beam.Width0, beam.Width1 = C.LineWidth, C.LineWidth
			beam.Color = ColorSequence.new(Color3.fromHex(C.LineColour))
			beam.FaceCamera = true
			beam.Segments = 1
			beam.LightInfluence = 0
			beam.Parent = main
		end
		bobber:ScaleTo(actor.scale / C.BodyHeight * C.BobberScale)
		bobber.Parent = renderFolder
		entry.bobber = bobber
	end
	local castPoint = entry.castPoint or water
	local tipPoint = tip.Position
	local position = castPoint
	local t = phaseFraction(entry.config, now)
	if phase == "cast" then
		if t < C.CastBackShare then
			position = tipPoint - Vector3.new(0, 0.3, 0)
		else
			local u = (t - C.CastBackShare) / (1 - C.CastBackShare)
			position = tipPoint:Lerp(castPoint, u) + Vector3.new(0, Config.Village.TossArcStuds * 4 * u * (1 - u), 0)
		end
	elseif phase == "wait" then
		position = castPoint + Vector3.new(0, C.BobberBobStuds * math.sin(now * C.BobberBobHz * math.pi * 2), 0)
	elseif phase == "reel" then
		if t < C.BiteShare then
			position = castPoint - Vector3.new(0, C.BobberBiteDip * math.sin(math.pi * t / C.BiteShare), 0)
		else
			position =
				castPoint:Lerp(tipPoint - Vector3.new(0, 1, 0), smoothstep((t - C.BiteShare) / (1 - C.BiteShare)))
		end
	end
	(entry.bobber :: Model):PivotTo(CFrame.new(position))
end

local function animate(village: Village, entry: Entry, now: number)
	local actor = entry.actor
	local model = entry.model
	if not model then
		return
	end
	local from, to = at(entry.config, "From"), at(entry.config, "To")
	local start = number(entry.config, "LegStart", 0)
	local finish = number(entry.config, "LegEnd", 0)
	local moving = finish > start and now >= start and now < finish and (to - from).Magnitude > 0
	local gait = stringAttr(entry.config, "Gait", "walk")
	local fraction = VillagePath.progress(start, finish, now, gait)
	local pos = from:Lerp(to, fraction)
	local ghost = entry.config:GetAttribute("Ghost") == true
	local bearing = to - from
	local flat = Vector3.new(bearing.X, 0, bearing.Z)
	local drawFrom, drawTo = from, to
	if
		moving
		and stringAttr(entry.config, "Action", "") == "walkBaby"
		and number(entry.config, "Scale", 1) < 1
		and flat.Magnitude > C.FacingThreshold
	then
		-- Both endpoints move back equally, preserving the guardian's exact hop clock.
		drawFrom -= flat.Unit * C.BabyFollowStuds
		drawTo -= flat.Unit * C.BabyFollowStuds
		pos -= flat.Unit * C.BabyFollowStuds
	elseif
		not moving
		and stringAttr(entry.config, "Action", "") == "work"
		and stringAttr(entry.config, "Working", "") == "garden"
	then
		local shift = Vector3.new(math.sin(now * C.WorkShiftHz) * C.WorkShiftStuds, 0, 0)
		drawFrom += shift
		drawTo += shift
		pos += shift
	end
	-- Working and its clock running: a cook at its pan, a trainee at its target.
	local working = stringAttr(entry.config, "Working", "")
	local busy = not moving
		and stringAttr(entry.config, "Action", "") == "work"
		and stringAttr(entry.config, "Carry", "") == ""
		and working ~= ""
		and stringAttr(entry.config, "ClockKind", "") == working
	local workSlot = math.floor(number(entry.config, "WorkSlot", 1))
	local trainFace: Vector3? = nil
	if actor and busy and working == "training" then
		local stat = WorkMoves.trainStat(village.root, workSlot)
		local shift, point = WorkMoves.train(entry.moves, actor, trainingGround(village), to, stat, now)
		drawFrom += shift
		drawTo += shift
		pos += shift
		trainFace = point
	elseif WorkMoves.training(entry.moves) then
		WorkMoves.stopTrain(entry.moves)
	end
	-- The concert (Config.Concert): the crowd place it stands in, and the performer sliding along the stage's front while it
	-- grooves and in the finale (across the way it faces the crowd).
	local showStart = ReplicatedStorage:GetAttribute("ConcertStart")
	local showing = type(showStart) == "number" and showStart > 0 and not moving
	local concertAction = stringAttr(entry.config, "Action", "")
	if actor then
		actor.motion.slot = math.floor(number(entry.config, "ConcertSlot", 0))
	end
	if showing and concertAction == "perform" and entry.config:GetAttribute("Face") == true then
		local act, beat, share = Concert.moment(now - (showStart :: number))
		if act == "groove" or act == "finale" then
			local toward = at(entry.config, "Face") - to
			local flatToward = Vector3.new(toward.X, 0, toward.Z)
			if flatToward.Magnitude > C.FacingThreshold then
				local across = Vector3.new(-flatToward.Unit.Z, 0, flatToward.Unit.X)
				local shift = across
					* (math.sin(math.pi * 2 * (beat + share) / Config.Concert.PhraseBeats) * Config.Concert.SlideStuds)
				drawFrom += shift
				drawTo += shift
				pos += shift
			end
		end
	end
	if actor then
		SlimeActor.setTravel(actor, drawFrom, drawTo, start, finish, ghost, gait)
		SlimeActor.setSeated(actor, entry.config:GetAttribute("Seated") == true)
	else
		if ghost then
			pos += Vector3.new(0, C.GhostFloat + C.GhostFloat * math.sin(now * C.GhostFloatHz * math.pi * 2), 0)
		end
		local cf = if flat.Magnitude > C.FacingThreshold then CFrame.lookAt(pos, pos + flat) else CFrame.new(pos)
		model:PivotTo(cf)
	end
	local emotion = stringAttr(entry.config, "Emotion", "normal")
	local phase = stringAttr(entry.config, "WorkPhase", "")
	local action = stringAttr(entry.config, "Action", "idle")
	local face = if ghost
		then "sad"
		else if not moving and action == "eat"
			then "eating"
			else if not moving and action == "sleep"
				then "sleep"
				else if showing and (action == "perform" or action == "cheer")
					then Concert.face(
						if action == "perform" then 0 else math.floor(number(entry.config, "ConcertSlot", 1)),
						now - (showStart :: number)
					)
					else emotion
	if actor then
		local phaseKey = if busy then phase .. "|" .. working else phase
		if entry.lastEmotion ~= face or entry.lastAction ~= action or entry.lastPhase ~= phaseKey then
			SlimeActor.setEmotion(actor, face)
			local motion = if action == "work"
					and (
						phase == "cast"
						or phase == "wait"
						or phase == "reel"
						or phase == "hoe"
						or phase == "plant"
						or phase == "water"
						or phase == "harvest"
					)
				then "work" .. string.upper(string.sub(phase, 1, 1)) .. string.sub(phase, 2)
				elseif busy and working == "kitchen" then "workCook"
				elseif busy and working == "training" then "workTrain"
				else actionMotion(action, working)
			if motion then
				SlimeActor.playMotion(actor, motion)
			end
			-- (one sound as an action or a work step begins, a slime's own cooldown on it: a busy farm stays calm)
			local cue = if moving
				then nil
				elseif action == "eat" then "eat"
				elseif action == "court" or action == "makeup" then "breed"
				elseif action == "work" then WORK_SOUNDS[phase]
				else nil
			if not moving and string.sub(entry.lastPhase, 1, 4) == "reel" and string.sub(phaseKey, 1, 4) ~= "reel" then
				cue = "fish.catch"
			end
			if
				cue
				and entry.lastAction ~= ""
				and SoundKit.ready(entry.config.Name .. cue, Config.Sound.Mix.WorkCooldown)
			then
				SoundKit.play(cue, actor.body)
				if cue == "fish.cast" then
					task.delay(Config.Sound.Mix.PlopDelay, function()
						if not actor.destroyed then
							SoundKit.play("fish.plop", actor.body)
						end
					end)
				end
			end
			entry.lastEmotion, entry.lastAction, entry.lastPhase = face, action, phaseKey
		end
	end
	local hand = stringAttr(entry.config, "Hand", "")
	local handStart = number(entry.config, "HandStart", 0)
	local handEnd = number(entry.config, "HandEnd", 0)
	local inHand = hand ~= "" and now >= handStart and now < handEnd
	local facePoint = if entry.config:GetAttribute("Face") == true then at(entry.config, "Face") else nil
	local fishing = action == "work"
		and not moving
		and stringAttr(entry.config, "Working", "") == "fishing"
		and stringAttr(entry.config, "Carry", "") == ""
		and (phase == "cast" or phase == "wait" or phase == "reel")
	local water: Vector3? = nil
	if fishing or (inHand and hand == "catch") then
		local marker = pondMarker(village, number(entry.config, "WorkSlot", 1))
		if marker then
			-- The dock runs toward its far end, opposite the marker's LookVector: the water is that way.
			water = marker.Position - marker.CFrame.LookVector * C.CastStuds
		end
	end
	if actor then
		-- (a catch looks at the water it comes out of; a take, toss or rod hand looks at the bin or the stand)
		local bodyFace = if inHand and facePoint and hand ~= "catch" then facePoint else (water or facePoint)
		-- Two-slime actions turn the pair to face each other (the owner, 2026-10-29: courting slimes stood
		-- side by side facing the same way).
		if
			not inHand
			and (
				action == "chat"
				or action == "greet"
				or action == "argue"
				or action == "makeup"
				or action == "tag"
				or action == "court"
				or action == "playBaby"
				or action == "feedBaby"
			)
		then
			bodyFace = partnerPosition(village, entry) or bodyFace
		end
		bodyFace = trainFace or bodyFace
		SlimeActor.face(actor, if moving then nil else bodyFace)
		if moving then
			SlimeActor.lookAt(actor, to)
		elseif inHand and facePoint then
			SlimeActor.lookAt(actor, facePoint)
		elseif action == "player" then
			local player = Players.LocalPlayer
			local character = player.Character
			SlimeActor.lookAt(actor, if character then character:FindFirstChild("Head") else nil)
		elseif
			action == "chat"
			or action == "greet"
			or action == "argue"
			or action == "makeup"
			or action == "court"
		then
			SlimeActor.lookAt(actor, partnerPosition(village, entry))
		elseif entry.bobber and entry.bobber.Parent then
			SlimeActor.lookAt(actor, entry.bobber:GetPivot().Position)
		else
			SlimeActor.lookAt(actor, bodyFace)
		end
	end

	-- What sits on the head: a carried item, unless it is still flying up from the bin or the line.
	local carryName = stringAttr(entry.config, "Carry", "")
	if inHand and (hand == "take" or hand == "catch") then
		carryName = ""
	end
	local shown = carryName
	if shown ~= entry.carryName then
		if actor then
			SlimeActor.detach(actor)
		end
		if entry.carry then
			entry.carry:Destroy()
		end
		entry.carryName = shown
		entry.carry = nil
		if shown ~= "" then
			local carried = asset(shown)
			carried:ScaleTo(if shown == "Egg" then C.EggScale else C.CarryScale)
			carried.Parent = renderFolder
			entry.carry = carried
			if actor then
				SlimeActor.attach(actor, carried, CFrame.new())
			end
		end
	end
	if entry.carry and not actor then
		entry.carry:PivotTo(CFrame.new(pos) * CFrame.new(0, C.BodyHeight * C.CarryHeight, 0))
	end

	-- The tool in front of the body: the rod from taking it off the stand until it is back on it, the hoe
	-- while hoeing.
	local rodSlot = math.floor(number(entry.config, "Rod", 0))
	if rodSlot > 0 then
		entry.rodSlot = rodSlot
	end
	local half = (handStart + handEnd) / 2
	local putting = hand == "rodPut" and now < half and now >= handStart
	local holdingRod = (rodSlot > 0 and not (hand == "rodTake" and now < half)) or putting

	local tool = if holdingRod
		then "FishingRod"
		else (if action == "work"
				and not moving
				and carryName == ""
			then (if phase == "hoe"
				then "Hoe"
				elseif phase == "water" then "WateringCan"
				elseif busy and working == "kitchen" then "FryingPan"
				else "")
			else "")
	if tool ~= entry.toolName then
		entry.toolName = tool
		if actor then
			SlimeActor.unhold(actor)
		end
		if entry.tool then
			entry.tool:Destroy()
			entry.tool = nil
		end
		clearLine(entry)
		WorkMoves.stopCook(entry.moves)
		if tool ~= "" and actor then
			local toolModel = if tool == "FryingPan" then WorkMoves.pan() else asset(tool)
			local scale = actor.scale
			if tool == "FryingPan" then
				toolModel:ScaleTo(C.Cook.PanScale * scale / C.BodyHeight)
			elseif tool == "FishingRod" then
				-- The kit rod hangs its own short line; the held rod casts a real one.
				for _, name in { "Line", "BobberTop", "BobberBottom" } do
					local piece = toolModel:FindFirstChild(name)
					if piece then
						piece:Destroy()
					end
				end
				toolModel:ScaleTo(C.RodScale * scale / C.BodyHeight)
			elseif tool == "WateringCan" then
				toolModel:ScaleTo(C.CanScale * scale / C.BodyHeight)
				addWaterDrops(toolModel)
			else
				toolModel:ScaleTo(C.HoeScale * scale / C.BodyHeight)
			end
			toolModel.Parent = renderFolder
			entry.tool = toolModel
			local config = entry.config
			local moves = entry.moves
			SlimeActor.hold(actor, toolModel, function(clock: number): CFrame
				return if tool == "FryingPan" then WorkMoves.panPose(moves, clock) else toolPose(config, tool, clock)
			end)
		end
	end
	if actor and entry.tool and entry.toolName == "FryingPan" then
		WorkMoves.cook(entry.moves, actor, entry.tool, village.root, workSlot, now, asset, renderFolder)
	end
	updateLine(entry, actor, if fishing then water else nil, phase, now)

	-- Popping into a work place on assignment: a squash and a little hop where it appears.
	if inHand and hand == "pop" and actor and entry.popAt ~= handStart then
		entry.popAt = handStart
		SlimeActor.kick(actor, "squash", C.PopSquashKick)
		SlimeActor.hop(actor, C.PopHop)
	end

	-- The item in flight between the slime and the bin (or the bobber), drawn only during the hand event.
	local flying = inHand and (hand == "take" or hand == "toss" or hand == "catch")
	local key = if flying then hand .. "|" .. tostring(handStart) else ""
	if key ~= entry.flightKey then
		entry.flightKey = key
		if entry.flight then
			entry.flight:Destroy()
			entry.flight = nil
		end
		local item = stringAttr(entry.config, "HandItem", "")
		if flying and item ~= "" then
			local flyer = asset(item)
			flyer:ScaleTo(if item == "Egg" then C.EggScale else C.CarryScale)
			flyer.Parent = renderFolder
			entry.flight = flyer
			if actor then
				-- A toss leans into the throw; a take reaches and pulls back.
				SlimeActor.kick(actor, "lean", if hand == "toss" then C.TossLeanKick else -C.TossLeanKick)
				SlimeActor.kick(actor, "squash", C.TossSquashKick)
			end
		end
	end
	local flight = entry.flight
	if flight and actor then
		local head = actor.root.Position + Vector3.new(0, actor.body.Size.Y + C.CarryTopOffset, 0)
		local bin = if facePoint
			then facePoint + Vector3.new(0, C.HandBinHeight, 0)
			else head + actor.root.LookVector * C.CastStuds * 0.3
		local source = if hand == "catch" then (entry.castPoint or bin) else bin
		local a, b = if hand == "toss" then head else source, if hand == "toss" then source else head
		local t = math.clamp((now - handStart) / math.max(handEnd - handStart, 0.01), 0, 1)
		local arc = Config.Village.TossArcStuds * 4 * t * (1 - t)
		flight:PivotTo(CFrame.new(a:Lerp(b, t) + Vector3.new(0, arc, 0)) * CFrame.Angles(0, t * math.pi * 2, 0))
	end

	-- The place's own rod disappears from its stand while a slime holds it (this client only).
	local standRod: Model? = nil
	if holdingRod and entry.rodSlot > 0 then
		standRod = stageRod(village, entry.rodSlot)
	end
	if entry.rod ~= standRod then
		if entry.rod then
			setHidden(entry.rod, false)
		end
		entry.rod = standRod
		if standRod then
			setHidden(standRod, true)
		end
	end

	-- The progress clock (work cycle, courtship), beside the head and to the camera's right.
	local kind = stringAttr(entry.config, "ClockKind", "")
	if kind ~= "" and not ghost then
		local scale = if actor then actor.scale else 1
		local head = if actor
			then actor.root.Position + Vector3.new(0, actor.body.Size.Y + C.CarryTopOffset, 0)
			else pos + Vector3.new(0, C.BodyHeight, 0)
		local camera = workspace.CurrentCamera
		local right = if camera then camera.CFrame.RightVector else Vector3.xAxis
		clockSpec.kind = kind
		clockSpec.start = number(entry.config, "ClockStart", 0)
		clockSpec.finish = number(entry.config, "ClockEnd", 0)
		clockSpec.size = C.ClockSize * scale
		clockSpec.position = head
			+ Vector3.new(right.X, 0, right.Z) * (C.ClockSideStuds * scale)
			+ Vector3.new(0, C.ClockLiftStuds * scale + clockSpec.size / 2, 0)
		entry.clock = ProgressClock.update(entry.clock, clockSpec, now)
	elseif entry.clock then
		entry.clock = ProgressClock.update(entry.clock, nil, now)
	end
end

local eggMarks: { [string]: Instance? } = {}
local function eggPosition(village: Village, egg: Configuration): Vector3
	-- (a village whose plot is not published yet draws its eggs at the first plot's nest places until it is)
	local plotNumber = math.max(1, number(village.root, "Plot", 0))
	local map = workspace:FindFirstChild("Map")
	local plot = if map then map:FindFirstChild("Plot" .. plotNumber) else nil
	local breeding: Instance? = nil
	if plot then
		for _, child in plot:GetChildren() do
			if string.match(child.Name, "^BreedingL") then
				breeding = child
				break
			end
		end
	end
	local slot = math.floor(number(egg, "Slot", 1))
	local prefix = if stringAttr(egg, "Place", "nest") == "incubator" then "Incubator" else "Nest"
	-- (the marker, not the hall's model of the same name: an era's incubators are models `Incubator{era}`; kept until an
	-- upgrade rebuilds the hall)
	local name = prefix .. tostring(slot)
	if breeding then
		local key = breeding:GetFullName() .. "|" .. name
		local mark = eggMarks[key]
		if not mark or not mark:IsDescendantOf(breeding) then
			mark = nil
			for _, d in breeding:GetDescendants() do
				if d.Name == name and (d:IsA("Attachment") or d:IsA("BasePart")) then
					mark = d
					break
				end
			end
			eggMarks[key] = mark
		end
		if mark and mark:IsA("Attachment") then
			return mark.WorldPosition
		elseif mark and mark:IsA("BasePart") then
			return mark.Position
		end
	end
	local centre = Layout.plotAreaFacing(plotNumber, 1, 0).Position + Vector3.new(0, Config.Map.GroundY, 0)
	return centre
		+ Vector3.new(slot * C.EggSlotSpacing, 0, if prefix == "Nest" then -C.EggSlotSpacing else C.EggSlotSpacing)
end

local function addSlime(village: Village, child: Instance)
	if not child:IsA("Configuration") or village.slimes[child] then
		return
	end
	local entry: Entry = {
		config = child,
		model = nil,
		actor = nil,
		connections = {},
		signature = "",
		lastUpdate = 0,
		lastAction = "",
		lastEmotion = "",
		lastPhase = "",
		carryName = "",
		carry = nil,
		rod = nil,
		rodSlot = 0,
		tool = nil,
		toolName = "",
		bobber = nil,
		castKey = "",
		castPoint = nil,
		flight = nil,
		flightKey = "",
		popAt = 0,
		clock = nil,
		moves = WorkMoves.new(child.Name),
	}
	village.slimes[child] = entry
	for _, name in { "Look", "Colour", "Material", "DualId", "SecretId", "Ghost", "Scale", "OutOnSquad" } do
		table.insert(
			entry.connections,
			child:GetAttributeChangedSignal(name):Connect(function()
				refreshLook(entry)
			end)
		)
	end
	table.insert(
		entry.connections,
		child:GetAttributeChangedSignal("Gear"):Connect(function()
			wearWeapon(entry)
		end)
	)
	refreshLook(entry)
end

local function removeSlime(village: Village, child: Instance)
	local entry = village.slimes[child]
	if entry then
		clearEntry(entry)
		village.slimes[child] = nil
	end
end

-- The owner, 2026-10-29: "the egg in the incubator only shows half". A nest or incubator marker sits at the
-- bed's surface (or inside it), and the egg was centred on it. Find the bed under the marker and stand the
-- egg's bottom on it. Markers never move, so each result is kept.
local eggRest: { [string]: Vector3 } = {}
local eggParams = RaycastParams.new()
eggParams.FilterType = Enum.RaycastFilterType.Exclude
eggParams.FilterDescendantsInstances = { renderFolder }
local function restEgg(model: Model, marker: Vector3): Vector3
	local key = string.format("%.2f,%.2f,%.2f", marker.X, marker.Y, marker.Z)
	local known = eggRest[key]
	if known then
		return known
	end
	local box, size = model:GetBoundingBox()
	-- how far the egg's bottom lies below its pivot (the egg is drawn by its pivot)
	local below = model:GetPivot().Position.Y - (box.Position.Y - size.Y / 2)
	local hit = workspace:Raycast(
		marker + Vector3.new(0, C.EggRestProbeUp, 0),
		Vector3.new(0, -C.EggRestProbeDown, 0),
		eggParams
	)
	local floor = if hit then hit.Position.Y else marker.Y
	local rest = Vector3.new(marker.X, floor + below + C.EggRestLift, marker.Z)
	eggRest[key] = rest
	return rest
end

local function addEgg(village: Village, child: Instance)
	if child:IsA("Configuration") and not village.eggs[child] then
		local model = asset("Egg")
		model.Name = child.Name
		model.Parent = renderFolder
		village.eggs[child] = model
		if village.root.Name == tostring(Players.LocalPlayer.UserId) then
			UiPotions.attach(model, child)
		end
	end
end

local function removeEgg(village: Village, child: Instance, gone: boolean?)
	ProgressClock.drop(village.eggClocks[child])
	village.eggClocks[child] = nil
	local model = village.eggs[child]
	-- The server removed an egg that was due: it hatched. Its reveal plays where the egg stood, and the baby (which may
	-- already be drawn) waits for the flash.
	local hatchAt = number(child, "HatchAt", 0)
	if
		gone
		and model
		and hatchAt > 0
		and hatchAt - workspace:GetServerTimeNow() <= Config.HatchFx.HatchSlackSeconds
	then
		local babyId = stringAttr(child, "Offspring", "")
		HatchReveal.fromEgg(
			village.root,
			child,
			model,
			model:GetPivot().Position,
			village.root.Name == tostring(Players.LocalPlayer.UserId)
		)
		if HatchReveal.holds(babyId) then
			for _, entry in village.slimes do
				if entry.model and entry.config.Name == babyId then
					dropBody(entry)
				end
			end
		end
	end
	if model then
		model:Destroy()
		village.eggs[child] = nil
	end
end

local function bindVillage(root: Instance)
	if not root:IsA("Folder") or villages[root] then
		return
	end
	local village: Village = { root = root, slimes = {}, eggs = {}, eggClocks = {}, connections = {} }
	villages[root] = village
	local function bindFolder(name: string)
		local folder = root:FindFirstChild(name)
		if not folder or not folder:IsA("Folder") then
			return
		end
		local added: (any, Instance) -> () = if name == "Slimes" then addSlime :: any else addEgg :: any
		local removed: (any, Instance, boolean?) -> () = if name == "Slimes"
			then removeSlime :: any
			else removeEgg :: any
		for _, child in folder:GetChildren() do
			added(village, child)
		end
		table.insert(
			village.connections,
			folder.ChildAdded:Connect(function(child)
				added(village, child)
			end)
		)
		table.insert(
			village.connections,
			folder.ChildRemoved:Connect(function(child)
				removed(village, child, true)
			end)
		)
	end
	bindFolder("Slimes")
	bindFolder("Eggs")
	table.insert(
		village.connections,
		root.ChildAdded:Connect(function(child)
			if child.Name == "Slimes" or child.Name == "Eggs" then
				bindFolder(child.Name)
			end
		end)
	)
end

local function unbindVillage(root: Instance)
	local village = villages[root :: Folder]
	if not village then
		return
	end
	for _, connection in village.connections do
		connection:Disconnect()
	end
	for child in village.slimes do
		removeSlime(village, child)
	end
	for child in village.eggs do
		removeEgg(village, child)
	end
	HatchReveal.stopFor(root)
	villages[root :: Folder] = nil
end

local folder = workspace:WaitForChild("Villages") :: Folder
for _, root in folder:GetChildren() do
	bindVillage(root)
end
folder.ChildAdded:Connect(bindVillage)
folder.ChildRemoved:Connect(unbindVillage)

-- One inexpensive timer for the entire village; SlimeActor owns the only render-step loop.
task.spawn(function()
	while folder.Parent do
		local now = workspace:GetServerTimeNow()
		local camera = workspace.CurrentCamera
		for _, village in villages do
			for _, entry in village.slimes do
				local origin = if entry.actor then entry.actor.root.Position else at(entry.config, "From")
				local distance = if camera then (camera.CFrame.Position - origin).Magnitude else 0
				if not entry.model and distance < C.MaxDrawDistance then
					refreshLook(entry)
				elseif entry.model and distance >= C.MaxDrawDistance * C.BodyDropMargin then
					dropBody(entry)
				end
				if distance < C.MaxDrawDistance then
					local interval = if distance <= C.NearWorkDistance then C.UpdateSeconds else C.FarUpdateSeconds
					if now - entry.lastUpdate >= interval then
						entry.lastUpdate = now
						animate(village, entry, now)
					end
				elseif entry.clock then
					ProgressClock.drop(entry.clock)
					entry.clock = nil
				end
			end
			for egg, model in village.eggs do
				if egg:GetAttribute("Held") == true then
					model.Parent = nil
					ProgressClock.drop(village.eggClocks[egg])
					village.eggClocks[egg] = nil
					continue
				elseif model.Parent ~= renderFolder then
					model.Parent = renderFolder
				end
				-- A nest egg is drawn larger (the owner, 2026-10-29: "too small, make it 3x"); an incubator egg keeps
				-- the size that fits under the dome.
				-- the owner (2026-10-30): the nest egg 30% smaller than the 3x, and the same real size everywhere:
				-- in the nest, in the incubator and on a slime's head
				local size = C.EggScale
				if math.abs(model:GetScale() - size) > 1e-3 then
					model:ScaleTo(size)
				end
				local position = restEgg(model, eggPosition(village, egg :: Configuration))
				if not camera or (camera.CFrame.Position - position).Magnitude <= C.MaxDrawDistance then
					local hatchAt = number(egg, "HatchAt", 0)
					local remaining = hatchAt - now
					local wobble = if remaining > 0 and remaining <= C.EggWobbleWindow
						then math.rad(C.EggWobbleDegrees) * math.sin(now * C.EggWobbleHz * math.pi * 2)
						else 0
					model:PivotTo(CFrame.new(position) * CFrame.Angles(0, 0, wobble))
					-- the hatch clock floats above the egg's top
					local finish = number(egg, "ClockEnd", 0)
					if finish > 0 then
						clockSpec.kind = "egg"
						clockSpec.start = number(egg, "ClockStart", 0)
						clockSpec.finish = finish
						clockSpec.size = C.EggClockSize
						clockSpec.position = position
							+ Vector3.new(0, C.EggHeight * size + C.EggClockGap + C.EggClockSize / 2, 0)
						village.eggClocks[egg] = ProgressClock.update(village.eggClocks[egg], clockSpec, now) :: any
					else
						village.eggClocks[egg] = ProgressClock.update(village.eggClocks[egg], nil, now) :: any
					end
				else
					ProgressClock.drop(village.eggClocks[egg])
					village.eggClocks[egg] = nil
				end
			end
		end
		task.wait(C.UpdateSeconds)
	end
end)
