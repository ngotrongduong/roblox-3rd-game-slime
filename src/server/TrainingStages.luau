--!strict
-- The training ground's 50 levels (the owner, 2026-10-28: "the same as the other areas"). Five eras
-- of ten levels; in each era:
--   level 1 of the era   the place takes the era's architecture (TrainingHall, village v2: the fence, the gate,
--                        the hall across the back, the tower) and the yard its floor, the era's dummy, archery
--                        butt and punching bag, the hall's weapon racks and stands; level 21 a second training
--                        spot, 31 a third
--   levels 2-5           four training stations, one a level, each slot taking the era's version:
--                        1 strength   2 agility   3 recovery   4 gear
--   levels 3, 5, 7, 9    the yard fills: shade trees, the gear shed, a bench and a lamp, flower beds
--   levels 6-10          one feature of the landmark a level (TrainingHall; the ladder is
--                        docs/areas/village-v2/training-ladder.md)
-- Every piece is the era's Blender model at its real size (tools/blender/training_interior.py; the owner,
-- 2026-11-24: "the same as the Garden and the Breeding House", the dummy, butt and bag rebuilt too). Tiers and helpers
-- are the pantry's; the training spots keep their markers (TrainSpotN with an Attachment WorkSpotN) for the training
-- rules. Positions are in the ground's own frame (x across, z from the front in).
local BreedingStages = require(script.Parent.BreedingStages)
local PantryStages = require(script.Parent.PantryStages)
local PondStages = require(script.Parent.PondStages)
local TrainingHall = require(script.Parent.TrainingHall)
local WavingFlag = require(script.Parent.WavingFlag)

local TrainingStages = {}

TrainingStages.MaxLevel = 50

local TIERS = PantryStages.Tiers
-- the yard's material tier an era (the village's eras: rustic, painted, brick, slime tech, marble)
local ERA_TIER = { 1, 2, 3, 5, 6 }
local part, wedge, place = PantryStages.part, PantryStages.wedge, PantryStages.place

-- the fence line: x -13.4 .. 13.4, z -12.4 .. 12.4, the entrance x -4 .. 4 at the front
-- (the village scale, 2026-10-30: 5.4 studs wider each side than the old x +-13.4, the stations along the side
-- fences moved out with it and the spots spread; every model keeps its size)
-- (and the owner's "spread the inside too", the same day: 4 studs deeper each way than the old z +-12.4, the
-- spots, stations, dummy and arena spread front to back by DEEP = 1.3)
-- (the fence itself is TrainingHall's, and stands 12 studs further back: the hall is behind the yard)
-- (the owner, 2026-11-17: "the yard out to both sides of the hall, for more open ground": the fence stands round the
-- grown hall, OUT studs further out on each side than the map's floor; the floor and its kerbs follow it, and so
-- does what stands along the side fences, which leaves the middle open)
local XF, ZF = 18.8, 16.4
local FX0, FX1 = TrainingHall.fence()
local OUT = (FX1 - FX0) / 2 - XF
-- how far what stands along the side fences moved out (1.6 short of the fences' own move: at 5.4 + OUT the second
-- station's pad stood 0.6 through the side fence, 2026-11-23)
local WIDER = 3.8 + OUT
local DEEP = 1.3
local FLOOR = 0.4 -- the ground's floor stands this far above the lawn; props stand on its top

-- training spots: where, and from which level (the first is the area's own); the levels are Config.Work.SlotLevels', so
-- every trainee has its own mat (2026-11-26: the second slot opened at 11 with no mat and stood in the yard's middle)
local SPOTS = { { 0, 1.3, 1 }, { -9.1, -1, 11 }, { 7.7, -3.9, 21 }, { -2.8, -4.2, 31 } }
-- a mat 1.8 m across, its light ring 2.0 m (the scale-checker, 2026-11-26: at 1.26 m a slime covered its mat)
local MAT, RING = 5.2, 5.8

-- the stations' pieces, `{name}{era}`: real sizes in tools/blender/training_interior.py
local STATION = { "StrengthRig", "AgilityRig", "RestStation", "GearStand" }
-- where each slot stands and which way it faces (degrees; 0 to the front, 90 to -x, -90 to +x):
-- strength and agility against the side fences, recovery and gear further back before the hall, all
-- facing in (the agility lane runs along its fence)
local SLOT_AT = {
	{ -11.2 - WIDER, -4 * DEEP, -90 },
	{ 11.2 + WIDER, -3.5 * DEEP, 0 },
	{ -11.3 - WIDER, 10 * DEEP, -90 },
	{ 11.3 + WIDER, 10 * DEEP, 90 },
}
-- the yard's own pieces: the dummy before the gate, the archery butt facing the third spot, the bag over the second
local DUMMY_AT = { 0, 6 * DEEP, 0 }
local BUTT_AT = { 13, 6.5, 30 }
local BAG_AT = { -9.1, 5.5 * DEEP, 0 }
-- inside the hall an era: the weapon racks' x either way and their z, the stand's x and z (found by probing the
-- built hall's Blender body for the free floor before its walls, posts and steps, 2026-11-24)
-- (the racks' z: on the free stretches of the side walls, clear of their posts and windows; the stone era's windows
-- leave room for one)
local HALL_IN: { { any } } = {
	{ 17.5, { 26, 33 }, -9, 37.8 },
	{ 20.7, { 28, 36 }, -10.5, 40.4 },
	{ 22.4, { 32.5 }, -10.8, 42 },
	{ 25.4, { 30, 38 }, -13, 45 }, -- (the stand's rails clear of the back wall's window)
	{ 20.7, { 30, 38 }, -10.9, 40.2 },
}
-- what comes, a small step a level, through each era (the level's place in it, 1 to 10): 3 two shade trees in the
-- front corners, 5 the gear shed beside the hall, 7 a bench and a lamp by it, 9 flower beds along the front fence
local TREES = { { -32, -6, 30 }, { 32, -6, 200 } }
local SHED = { 42, 30, 0 }
-- (grown with the hall, about a quarter of its height and its door over 2.2 m: the scale check 2026-11-24)
local SHED_K = { 1.25, 1.4, 1.4, 1.4, 1.3 }
-- the wall racks 2.6 m tall, two a side wall where it is free: at 2.1 m, one a wall, the tall hall looked bare (the
-- scale check)
local RACK_K = 1.25
local BENCHES = { "LogBench", "ParkBench", "IronBench", "ModernBench", "MarbleBench" } -- (a green park bench by the plank barn read out of its era)
local LAMPS = { "LanternPost", "LanternPost", "PropLampStone", "PropLampTech", "PropLampRoyal" }
local BEDS = { "PropPlanterWood", "PropPlanterRiveted", "PropPlanterStone", "PropPlanterCrown", "PropPlanterRoyal" }
-- The hall's own colours where the shared pieces' paint is the Breeding House's pink (the owner, 2026-11-24: "sửa luôn
-- màu hồng ở nhà Training"): the painted era is the hall's cream plaster, royal-blue beams, plain timber, blue cloth and
-- red tiles; the capital's cushions its royal blue.
local function own(r: number, g: number, b: number, mat: Enum.Material): { any }
	return { Color3.fromRGB(r, g, b), mat }
end
local OWN = {
	Paint = { [2] = own(248, 226, 208, Enum.Material.Plaster) },
	Trim = { [2] = own(66, 88, 206, Enum.Material.Wood) },
	Wood = { [2] = own(150, 104, 62, Enum.Material.Wood) },
	Cushion = { [2] = own(52, 96, 204, Enum.Material.Fabric), [5] = own(40, 70, 160, Enum.Material.Fabric) },
	Shingle = { [2] = own(198, 70, 58, Enum.Material.ClayRoofTiles) },
}
-- how much further out the banner and the area's sign stand before the front fence (its planters reach 2.5 out)
local FLAG_OUT = 4

-- What a level holds: the era, how many training spots, each prop slot's era (0: none).
function TrainingStages.state(level: number): (number, number, { number })
	local era = math.clamp(math.ceil(level / 10), 1, 5)
	local s = level - (era - 1) * 10
	local spots = 0
	for _, p in SPOTS do
		spots += if level >= p[3] then 1 else 0
	end
	local props = {}
	for j = 1, 4 do
		props[j] = if s >= j + 1 then era else era - 1
	end
	return era, spots, props
end

function TrainingStages.tierName(level: number): string
	local era = TrainingStages.state(level)
	return TIERS[ERA_TIER[era]].name
end

-- A part of the area itself takes a tier's colour; at tier 1 it keeps the look it was built with.
local function skin(p: BasePart, tier: number, colour: Color3, material: Enum.Material)
	if p:GetAttribute("BuiltColor") == nil then
		p:SetAttribute("BuiltColor", p.Color)
	end
	p.Color = if tier <= 1 then p:GetAttribute("BuiltColor") :: Color3 else colour
	PondStages.studLook(p, material)
end

-- A model turned on the spot about its own middle.
local function turn(model: Model, degrees: number)
	local box = model:GetBoundingBox()
	local centre = CFrame.new(box.Position)
	model:PivotTo(centre * CFrame.Angles(0, math.rad(degrees), 0) * centre:ToObjectSpace(model:GetPivot()))
end

-- The ground's layer for a level. `area` is the training ground: its kit fence goes (the layer
-- stands in for it), its floor and border take the era's tier, its weapon rack stands against the
-- left fence facing in.
function TrainingStages.build(area: Instance, frame: CFrame, level: number): Model
	local era, spots, props = TrainingStages.state(level)
	local pt = ERA_TIER[era]
	local tier = TIERS[pt]
	local m = Instance.new("Model")
	m.Name = "AreaStage"
	m:SetAttribute("Level", level)
	local at = function(x: number, y: number, z: number): CFrame
		return frame * CFrame.new(x, y, z)
	end
	local function wear(key: string, x: number, y: number, z: number, yaw: number, k: number?): Model?
		return BreedingStages.wear(m, frame, era, key, x, y, z, yaw, k, OWN)
	end
	local lv = (level - 1) % 10 + 1

	-- the floor is carried to the landmark's back fence, behind the yard: the hall stands there
	local _, _, _, back = TrainingHall.fence()
	local dz = back - ZF
	local oldFlag: Model? = nil
	for _, d in area:GetChildren() do
		-- (the kit fence, dummy, archery target and weapon rack go: the layer wears the era's own)
		local kitGone = (d.Name == "Fence" and d:IsA("Folder"))
			or (d:IsA("Model") and (d.Name == "TrainingDummy" or d.Name == "ArcheryTarget" or d.Name == "WeaponRack"))
		if kitGone then
			d.Parent = nil
		elseif d.Name == "TrainSpot1" and d:IsA("BasePart") then
			-- (the map's own mat, as wide as the others)
			d.Size = Vector3.new(d.Size.X, MAT, MAT)
		elseif d.Name == "Floor" and d:IsA("BasePart") then
			skin(d, pt, tier.yard, tier.yardMat)
		elseif d.Name == "FloorEdge" and d:IsA("BasePart") then
			skin(d, pt, tier.edge, tier.yardMat)
			-- (the kerbs follow the fence: the back one moves out with the grown floor, the side ones move out and
			-- stretch to it, the front and back ones grow as wide)
			local q = frame:ToObjectSpace(d.CFrame)
			if d:GetAttribute("HomeZ") == nil then
				d:SetAttribute("HomeZ", q.Z)
				d:SetAttribute("HomeLen", d.Size.Z)
				d:SetAttribute("HomeX", q.X)
				d:SetAttribute("HomeWide", d.Size.X)
			end
			local hz, hl = d:GetAttribute("HomeZ") :: number, d:GetAttribute("HomeLen") :: number
			local hx, hw = d:GetAttribute("HomeX") :: number, d:GetAttribute("HomeWide") :: number
			local tx, tz = hx, hz
			if math.abs(hz) < 1 then
				d.Size = Vector3.new(d.Size.X, d.Size.Y, hl + dz)
				tx, tz = hx + math.sign(hx) * OUT, dz / 2
			else
				d.Size = Vector3.new(hw + OUT * 2, d.Size.Y, d.Size.Z)
				tz = if hz > ZF then hz + dz else hz
			end
			d.CFrame = d.CFrame + frame:VectorToWorldSpace(Vector3.new(tx - q.X, 0, tz - q.Z))
		elseif (d.Name == "BannerFlag" and d:IsA("Model")) or (d.Name == "FlagBase" and d:IsA("BasePart")) then
			-- the banner stands outside the front fence beside the gate, not in the entrance where it hid
			-- the dummy (ChatGPT's 1st training review)
			-- (2026-11-23: out on the lawn before the fence's planters; `FrontOut` marks a foot already that far)
			if d:GetAttribute("Moved") == nil then
				d:SetAttribute("Moved", true)
				d:SetAttribute("FrontOut", true)
				d:PivotTo(d:GetPivot() + frame:VectorToWorldSpace(Vector3.new(-5, 0, -5.4 - FLAG_OUT)))
			elseif not d:GetAttribute("FrontOut") then
				d:SetAttribute("FrontOut", true)
				d:PivotTo(d:GetPivot() + frame:VectorToWorldSpace(Vector3.new(0, 0, -FLAG_OUT)))
			end
			if d:IsA("Model") then
				oldFlag = d
			end
		elseif
			(d.Name == "WavingFlag" or d.Name == "SignTraining")
			and d:IsA("Model")
			and not d:GetAttribute("FrontOut")
		then
			d:SetAttribute("FrontOut", true)
			d:PivotTo(d:GetPivot() + frame:VectorToWorldSpace(Vector3.new(0, 0, -FLAG_OUT)))
		end
	end
	-- the kit's stiff banner gives way to the waving flag, on the same wooden foot (the owner, 2026-11-03)
	local base = area:FindFirstChild("FlagBase")
	if oldFlag and base and base:IsA("BasePart") then
		oldFlag:Destroy()
		local foot = base.CFrame * CFrame.new(0, base.Size.Y / 2, 0)
		task.spawn(function()
			local flag = WavingFlag.stand(area, foot, WavingFlag.TrainingHeight)
			if flag then
				flag:SetAttribute("FrontOut", true)
			end
		end)
	end

	-- where the landmark stands, any tree or bush goes
	local sx0, sx1, sz0, sz1 = TrainingHall.footprint(level)
	for _, d in (area.Parent or area):GetDescendants() do
		if d:IsA("Model") and d.Parent and d.Parent.Name == "Nature" then
			local p = frame:PointToObjectSpace(d:GetPivot().Position)
			if p.X > sx0 and p.X < sx1 and p.Z > sz0 and p.Z < sz1 then
				d.Parent = nil
			end
		end
	end
	-- the floor behind the map's own, as wide as the fence, and a wing of floor on each side of the map's
	local floor = area:FindFirstChild("Floor")
	local function ground(name: string, wide: number, deep: number, x: number, z: number)
		local p = part(
			m,
			name,
			Vector3.new(wide, 0.4, deep),
			at(x, 0.2, z),
			if floor and floor:IsA("BasePart") then floor.Color else tier.yard
		)
		if floor and floor:IsA("BasePart") then
			p.Material, p.MaterialVariant, p.TopSurface = floor.Material, floor.MaterialVariant, floor.TopSurface
		end
	end
	ground("FloorExt", (XF + OUT) * 2 - 1, dz, 0, ZF - 0.4 + dz / 2)
	for _, s in { -1, 1 } do
		ground("FloorWing", OUT, ZF * 2 - 0.8, s * (XF - 0.5 + OUT / 2), 0)
	end

	-- the fence, the gate, the hall across the back, the tower, the shield
	TrainingHall.build(m, frame, level)

	-- inside the hall, seen through its open front: the spectators' stand on the left before the back wall, a weapon
	-- rack against each side wall facing in (on the hall's floor this era)
	local hf = m:FindFirstChild("HallFloor", true)
	if hf and hf:IsA("BasePart") then
		local c = frame:ToObjectSpace(hf.CFrame)
		local y = c.Y + hf.Size.Y / 2
		local h = HALL_IN[era]
		wear(`Bleacher{era}`, h[3], y, h[4], 0)
		for _, s in { -1, 1 } do
			for _, z in h[2] do
				wear(`HallRack{era}`, s * (h[1] - 0.2), y, z, s * 90, RACK_K)
			end
		end
	end

	-- the dummy, the archery butt and the punching bag, the era's own
	wear(`TrainDummy{era}`, DUMMY_AT[1], FLOOR, DUMMY_AT[2], DUMMY_AT[3])
	wear(`ArcheryButt{era}`, BUTT_AT[1], FLOOR, BUTT_AT[2], BUTT_AT[3])
	wear(`PunchBag{era}`, BAG_AT[1], FLOOR, BAG_AT[2], BAG_AT[3])

	-- the training spots beyond the area's own: a straw mat each, with its marker
	for i = 2, spots do
		local p = SPOTS[i]
		local mat = part(
			m,
			"TrainSpot" .. i,
			Vector3.new(0.1, MAT, MAT),
			at(p[1], 0.45, p[2]) * CFrame.Angles(0, 0, math.rad(90)),
			tier.base,
			tier.baseMat
		) :: Part
		mat.Shape = Enum.PartType.Cylinder
		mat.CanCollide = false
		-- a light ring round the pad so it reads on the dark floors too
		local ring = part(
			m,
			"SpotRing",
			Vector3.new(0.06, RING, RING),
			at(p[1], 0.43, p[2]) * CFrame.Angles(0, 0, math.rad(90)),
			tier.edge
		) :: Part
		ring.Shape = Enum.PartType.Cylinder
		ring.CanCollide = false
		local mark = Instance.new("Attachment")
		mark.Name = "WorkSpot" .. i
		mark.Parent = mat
	end

	-- the practice arena in the middle: a low outline round the training spots, worn patches
	-- before the dummy, straw fallen from it (ChatGPT's 1st training review)
	local ax0, ax1, az0, az1 = -12.6, 12.6, -5.5 * DEEP, 8 * DEEP
	local nearDummy = 6 * DEEP - 6 -- (the patches before the dummy moved with it)
	for _, e in
		{
			{ (ax0 + ax1) / 2, az0, ax1 - ax0, 0.3 },
			{ (ax0 + ax1) / 2, az1, ax1 - ax0, 0.3 },
			{ ax0, (az0 + az1) / 2, 0.3, az1 - az0 },
			{ ax1, (az0 + az1) / 2, 0.3, az1 - az0 },
		}
	do
		part(m, "ArenaLine", Vector3.new(e[3], 0.1, e[4]), at(e[1], FLOOR + 0.05, e[2]), tier.edge, tier.yardMat).CastShadow =
			false
	end
	for k, o in { { -0.8, 2.6, 2.2 }, { 1.1, 3.4, 1.6 } } do
		local worn = part(
			m,
			"Worn",
			Vector3.new(0.04, o[3], o[3] * 0.8),
			at(o[1], FLOOR + 0.03, o[2] + nearDummy) * CFrame.Angles(0, k, math.pi / 2),
			Color3.fromRGB(150, 130, 100)
		) :: Part
		worn.Shape = Enum.PartType.Cylinder
		worn.Transparency = 0.6
		worn.CastShadow = false
	end
	for k, o in { { -1.6, 4.6 }, { 1.4, 4.9 } } do
		wedge(
			m,
			"Straw",
			Vector3.new(1, 0.3, 0.7),
			at(o[1], FLOOR + 0.15, o[2] + nearDummy) * CFrame.Angles(0, k * 1.3, 0),
			Color3.fromRGB(232, 196, 120),
			Enum.Material.SmoothPlastic
		)
	end
	-- spectators' benches inside the front fence either side of the path, facing the ground, from the stands' era
	-- (the owner, 2026-11-23: the yard takes in the whole build; they stood on the lawn 6 before the fence)
	if era >= 2 then
		local bz = -ZF + 4
		for _, x in { -14, 18 } do
			-- (the village's bench of the era: a log by the marble hall looked left behind)
			local kind = ({ "LogBench", "ParkBench", "IronBench", "ModernBench", "MarbleBench" })[era]
			-- (0.9 m tall; the steel era's long low bench needs the wider foot, at 5.6 it stood 0.4 m: 2026-11-24)
			local bench = place(m, frame, kind, x, bz, 2.7, 6.8, 0.1)
			part(
				m,
				"BenchPad",
				Vector3.new(7.4, 0.1, 2.6),
				at(x, 0.05, bz),
				Color3.fromRGB(176, 170, 160),
				Enum.Material.Slate
			)
			if bench then
				turn(bench, 180)
			end
		end
	end

	-- the training stations, each on its own pad (ChatGPT's 1st training review)
	for j = 1, 4 do
		local e = props[j]
		if e > 0 then
			local slot = SLOT_AT[j]
			-- (the era 4 floodlight masts take the yard's back corners: the back stations step in beside them)
			local sx = if era == 4 and j >= 3 then slot[1] - math.sign(slot[1]) * 5 else slot[1]
			local station = wear(`{STATION[j]}{e}`, sx, FLOOR + 0.08, slot[2], slot[3])
			if station then
				local cf, size = station:GetBoundingBox()
				local p = frame:PointToObjectSpace(cf.Position)
				local s = frame:VectorToObjectSpace(cf:VectorToWorldSpace(size))
				part(
					m,
					"StationPad",
					Vector3.new(math.abs(s.X) + 1.6, 0.08, math.abs(s.Z) + 1.6),
					at(p.X, FLOOR + 0.04, p.Z),
					tier.base,
					tier.baseMat
				)
			end
		end
	end

	-- the yard fills a level at a time: shade trees, the gear shed, a bench and a lamp beside it, flower beds
	if lv >= 3 then
		for _, t in TREES do
			wear(`FruitTree{era}`, t[1], FLOOR, t[2], t[3])
		end
	end
	if lv >= 5 then
		wear(`GearShed{era}`, SHED[1], FLOOR, SHED[2], SHED[3], SHED_K[era])
	end
	if lv >= 7 then
		place(m, frame, BENCHES[era], SHED[1] - 3, SHED[2] + 12, 2.7, 4.9, FLOOR)
		place(m, frame, LAMPS[era], SHED[1] + 4.5, SHED[2] + 12, 9, 6, FLOOR) -- (a 3 m post)
	end
	-- (raised beds against the front fence, either side of the gate: the owner, 2026-11-24; the stations stand along
	-- the side fences)
	if lv >= 9 then
		local bed = BreedingStages.Bed
		local _, fx1, fz0 = TrainingHall.fence()
		for _, s in { -1, 1 } do
			place(m, frame, BEDS[era], s * (fx1 - 10), fz0 + bed.IN, bed.H, bed.LONG, FLOOR)
		end
	end
	return m
end

return TrainingStages
