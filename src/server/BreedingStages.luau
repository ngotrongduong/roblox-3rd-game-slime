--!strict
-- The breeding pen's 50 levels (the owner, 2026-10-28: "the same as the pantry and the garden"). Five
-- eras of ten levels; in each era:
--   level 1 of the era   the Breeding House, its fence and gate, the pen floor, the nest platforms, the incubators
--                        and their pad take the era's material, and a nest or an incubator is added (a 3rd nest at
--                        11, a 3rd incubator at 21, a 4th nest at 31, a 4th incubator at 41)
--   levels 2-5           four care props, one a level, each slot taking its next, better version:
--                        1 feed (bucket > hay feeder > grain feeder > auto feeder > goo feeder)
--                        2 egg care (basket > crate > egg cart > egg scanner > egg pod)
--                        3 comfort (straw pile > cushions > trampoline > slime bed > cloud bed)
--                        4 warmth (oil lamp > heat lamp > warming stove > monitor > holo beacon)
--   levels 6-10          one feature of the Breeding House a level (server/BreedingHouse, the landmark of 2026-11-17:
--                        docs/areas/village-v2/breeding-ladder.md)
-- The hall, its warm room, the egg on its roof, the fence and the gate are BreedingHouse's; this module keeps the
-- pen's own: the floor, the nests, the incubators, the lane, the two working corners and the care props.
-- Tiers and helpers are the pantry's: the stud look, a tier in its colours, every prop at its real
-- height (the player is 5 studs). Nests and incubators keep their invisible markers (NestHollowN with
-- an Attachment NestN, IncBedN with IncubatorN) for the breeding rules. Positions are in the pen's
-- own frame (x across, z from the gate in).
local LibraryKit = require(script.Parent.LibraryKit)
local YardKit = require(script.Parent.YardKit)
local PantryStages = require(script.Parent.PantryStages)
local PondStages = require(script.Parent.PondStages)
local BreedingHouse = require(script.Parent.BreedingHouse)

local BreedingStages = {}

BreedingStages.MaxLevel = 50

local TIERS = PantryStages.Tiers
local part, wedge, place = PantryStages.part, PantryStages.wedge, PantryStages.place

-- the pen: x -17 .. 25, z -19 .. 19, the gate x 0 .. 8 at the front (the village scale, 2026-10-30: the pen
-- was 30 x 26 and slimes got stuck between the nests, the trough and the fence; it is now 42 x 38, about twice
-- the floor, with 6+ studs (WorkFront) round every nest and between the nests and the fence; models keep their
-- size, docs/VILLAGE_SCALE.md)
-- (the Breeding House, 2026-11-17: the yard still ends at z 19; the hall, its warm room and its right wing stand in
-- the strip behind it, to the back fence at z 30, BreedingHouse.fence)
local X0, X1, Z0, Z1 = -17, 25, -19, 19
local BX = 4 -- the lane's middle line, from the gate's middle to the hall's door
-- an era's material tier (PantryStages.Tiers) for the floor, the nest platforms and the incubators' pad, and the
-- incubators' own style (steel with screens at the slime-tech era, as the reference sheet draws them)
local ERA_TIER = { 1, 2, 3, 5, 6 }
local INC_TIER = { 1, 2, 3, 4, 6 }

-- nests and incubators: where, and from which level
-- (in two neat rows either side of the lane from the gate: the area's own two in front of the
-- shelter, the 3rd and 4th straight in front of them; the owner, 2026-10-28: "put it in order")
-- (the first two of each match tools/map/build_breeding_l1, which lays their markers)
local NESTS = { { -8, 1.5, 1 }, { 16, 1.5, 1 }, { -8, -10.5, 11 }, { 16, -10.5, 31 } }
-- the incubators stand inside the yard, in its right wing (the owner, 2026-11-17; the fence is BreedingHouse's, out
-- round the grown house): the map's two on their pad, the 3rd and 4th in a second row behind them
local INC_X = X0 - 8
local INC_X2 = INC_X - 11
local INCUBATORS = { { INC_X, -4.5, 1 }, { INC_X, 7.5, 1 }, { INC_X2, -4.5, 21 }, { INC_X2, 7.5, 41 } }
local PAD_Z = { [3] = { -11.5, 1.5 }, [4] = { 1.5, 14.5 } } -- the pad piece under each: half the map pad's depth

-- The pen in order (the owner, 2026-10-28: the props stood about with no order): a paved lane from
-- the gate to the shelter; the nests in two rows either side of it; the two back corners beside the
-- shelter are its working corners, each on its own mat. +x is the pen's left as one walks in, the
-- incubators stand in the yard's right wing.
--   feed     back-left, the feed and rest corner, beside the hay store
--   egg care back-right, the water and egg corner, on the way to the incubators
--   comfort  back-left at the front of the straw mat, facing the nests (the hay store and the
--            feeder behind it against the back fence; ChatGPT's 3rd breeding review)
--   warmth   against the right fence between the two right-hand nests, warming them (a flower box
--            stands in the same place between the left-hand nests)
local SLOT_AT = { { 23, 13.5 }, { -14, 7.5 }, { 18.5, 10 }, { -14.5, -5.5 } }
-- the hay store, before the hall's floor (2026-11-23: at 17.2 it stood on the slab's edge)
local HAY = Vector3.new(19.5, 0, 14.2)
local FLOOR = 0.4 -- the pen's floor stands this far above the lawn; what is on it stands on its top
-- the paved way from the pen to the incubators' pad (where the side gate was)
local SIDE0, SIDE1 = -1.5, 3.5

-- THE BLENDER PIECES (tools/blender/breeding_interior.py; the owner, 2026-11-24: the nests, incubators and props were
-- crude, "ổ trứng có thể sắp xếp trong nhà, máy ấp trứng ở bên ngoài ... nâng cấp dần theo từng level nhỏ"), every
-- one at its real size (1 m = 2.86 studs), its foot's middle at its spot, its front to -Z:
--   BreedNest 2 m across, 0.55 m, its hollow 1.1 above its foot   Incubator 1.9 m, its egg bed 2.8 above its foot
--   FeedStation / EggCare 1.1-1.3 m   SlimeBed 0.6-0.8 m   WarmLamp 2.3 m   WaterTrough 2 m long, 0.6 m
--   EggShelf 3 m long, 2.2 m   NurseryBed 1.6 m across   BroodShelter 3.5 x 3 m, eaves 2.4 m, ridge 3.6 m
-- The nests are in the hall now, two rows either side of its middle walk (the yard keeps the incubators, the care
-- corners and the life round them): { x, z } in the area's frame
local HALL_NESTS = { { -4, 31 }, { 12, 31 }, { -4, 39 }, { 12, 39 } }
-- the hall floor's top and the egg shelf's middle line (2.5 off the back wall's inner face) an era
local HALL_Y = { 1.42, 1.34, 1.28, 1.64, 1.53 }
local SHELF_Z = { 43.6, 42.2, 41.1, 47.9, 41 } -- (era 5: before the stone steps at the back)
-- a care slot's piece (its era is the slot's own), and where the warmth stands now: in the hall beside the nests
local CARE = { "FeedStation", "EggCare", "SlimeBed", "WarmLamp" }
local WARM_AT = { -9.5, 32 }
-- what comes, a small step a level, through each era (the level's place in its era, 1 to 10; 2-5 the care props,
-- 6-10 the house's features): 3 two shade trees beside the lane, 4 a nursery bed by the hall's door, 5 the brood
-- shelter in the left wing, 7 a bench and a lamp beside it, 8 a second nursery bed, 9 flower beds round the shelter
local TREES = { { -8, -10, 30 }, { 16, -10, 200 } }
local NURSERY = { { -7.5, 25 }, { 15.5, 25 } } -- (clear of the front wall's foot and the side walls)
local NURSERY_WIDE = { { -18, 29 }, { 26, 29 } } -- (the wide era 5 hall: out at the sides, off the step inside its door)
local SHELTER = { 44, 4, 90 }
local SHELTER_K = { 1, 1, 1.28, 1.14, 1.06 }
local BENCHES = { "ParkBench", "ParkBench", "IronBench", "ModernBench", "MarbleBench" }
local LAMPS = { "LanternPost", "LanternPost", "PropLampStone", "PropLampTech", "PropLampRoyal" }
local BEDS = { "PropPlanterWood", "PropPlanterRiveted", "PropPlanterStone", "PropPlanterCrown", "PropPlanterRoyal" }
-- a raised flower bed: 1 m high (so 1.6 m long, the planters' shape), its middle this far in from the fence's line
local BED_H, BED_LONG, BED_IN = 2.8, 7, 3.2 -- (at 2.2 it ran into the posts' bases)
BreedingStages.Bed = { BEDS = BEDS, H = BED_H, LONG = BED_LONG, IN = BED_IN }
local function rgb(r: number, g: number, b: number, mat: Enum.Material): { any }
	return { Color3.fromRGB(r, g, b), mat }
end
local SM, WD, MT = Enum.Material.SmoothPlastic, Enum.Material.Wood, Enum.Material.Metal
local MARBLE = rgb(250, 242, 234, Enum.Material.Marble)
local GOLD = rgb(232, 168, 44, MT)
-- a slot's colour, one for every era or one an era
local PAINT: { [string]: { { any } } } = {
	Wood = { rgb(150, 104, 62, WD), rgb(244, 230, 206, SM), rgb(130, 88, 52, WD), rgb(70, 74, 82, MT), MARBLE },
	Straw = { rgb(214, 178, 100, Enum.Material.Sand) },
	Hay = { rgb(226, 196, 110, Enum.Material.Sand) },
	Rope = { rgb(196, 164, 110, Enum.Material.Fabric) },
	Clay = { rgb(196, 112, 74, SM) },
	Paint = {
		rgb(236, 222, 196, SM),
		rgb(252, 238, 222, SM),
		rgb(232, 222, 204, SM),
		rgb(200, 206, 214, SM),
		rgb(252, 248, 242, SM),
	},
	Trim = { rgb(196, 164, 110, SM), rgb(240, 140, 170, SM), rgb(176, 88, 66, SM), rgb(200, 158, 70, MT), GOLD },
	Cushion = {
		rgb(220, 190, 150, Enum.Material.Fabric),
		rgb(255, 182, 202, Enum.Material.Fabric),
		rgb(200, 120, 110, Enum.Material.Fabric),
		rgb(120, 200, 220, Enum.Material.Fabric),
		rgb(250, 190, 216, SM), -- (a royal pink: the blue read as navy in the hall's shade)
	},
	Cloth = { rgb(232, 222, 204, Enum.Material.Fabric) },
	Cloud = { rgb(250, 250, 255, SM) },
	Stone = {
		rgb(150, 146, 138, Enum.Material.Slate),
		rgb(214, 206, 190, Enum.Material.Limestone),
		rgb(200, 192, 176, Enum.Material.Limestone),
		rgb(120, 124, 132, Enum.Material.Slate),
		MARBLE,
	},
	Iron = { rgb(60, 60, 66, MT) },
	Steel = { rgb(132, 124, 118, MT) },
	Brass = { rgb(200, 158, 70, MT) },
	Copper = { rgb(190, 110, 60, MT) },
	Goo = { rgb(90, 230, 140, Enum.Material.Neon) },
	Glass = { rgb(190, 228, 242, Enum.Material.Glass) },
	Glow = {
		rgb(255, 196, 120, Enum.Material.Neon),
		rgb(255, 196, 120, Enum.Material.Neon),
		rgb(255, 170, 90, Enum.Material.Neon),
		rgb(120, 200, 255, Enum.Material.Neon),
		rgb(150, 190, 255, Enum.Material.Neon),
	},
	Marble = { MARBLE },
	Gold = { GOLD },
	Water = { rgb(96, 170, 220, Enum.Material.Glass) },
	Egg = { rgb(255, 236, 214, SM) },
	Egg2 = { rgb(196, 222, 250, SM) },
	Shingle = { rgb(214, 130, 150, SM) },
	Tiles = { rgb(190, 82, 62, Enum.Material.ClayRoofTiles) },
	Leaf = { rgb(86, 160, 70, SM) },
	Leaf2 = { rgb(58, 126, 56, SM) },
	Bark = { rgb(112, 80, 54, WD) },
	Soil = { rgb(92, 64, 44, SM) },
	Pot = { rgb(196, 112, 74, SM) },
	Bloom = { rgb(255, 150, 180, SM) },
	Bloom2 = { rgb(255, 214, 90, Enum.Material.Fabric) },
	-- (a chimney's own masonry, not its wall's: dark stone or red brick, the owner, 2026-11-24)
	Chimney = { rgb(150, 70, 54, Enum.Material.Brick) },
	Fruit = {
		rgb(214, 52, 46, SM),
		rgb(200, 214, 90, SM),
		rgb(120, 40, 90, SM),
		rgb(250, 150, 40, SM),
		rgb(250, 226, 70, SM),
	},
	-- (the training ground's pieces: TrainingStages wears them through BreedingStages.wear)
	Leather = { rgb(115, 69, 38, Enum.Material.Fabric) },
	Canvas = { rgb(220, 204, 164, Enum.Material.Fabric) },
	-- (the Inn's bar: its counter tops and stools, its parasol and bottles)
	Plank = { rgb(186, 128, 76, WD) },
	Teal = { rgb(70, 150, 140, Enum.Material.Fabric) },
	Red = { rgb(220, 41, 41, SM) },
	White = { rgb(247, 247, 242, SM) },
	Rubber = { rgb(38, 38, 43, SM) },
}

-- the era's Blender piece `key` (its era its name's last digit, or `era`) in `m` at x, y, z of `frame` turned `yaw`
-- degrees, `k` times its size, each material slot it has painted from PAINT (or from `own`, an area's own colours: a
-- slot's colour by era, where PAINT's are the Breeding House's pink); nil when its meshes have not loaded
function BreedingStages.wear(
	m: Instance,
	frame: CFrame,
	era: number,
	key: string,
	x: number,
	y: number,
	z: number,
	yaw: number,
	k: number?,
	own: { [string]: { [number]: { any } } }?
): Model?
	local e = tonumber(key:match("(%d)$")) or era
	local list = {}
	for slot, c in PAINT do
		if LibraryKit.find(`{key}_{slot}`) then
			local mine = own and own[slot]
			local paint = (mine and mine[e]) or c[e] or c[1]
			table.insert(list, { slot, paint[1], paint[2] })
		end
	end
	if #list == 0 then
		return nil
	end
	local model = YardKit.prop(m, key, list, frame * CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(yaw), 0), k or 1)
	if model then
		for _, p in model:GetChildren() do
			if p:IsA("BasePart") then
				p.CastShadow = p.Size.Magnitude > 6
			end
		end
	end
	return model
end

-- What a level holds: the era, how many nests and incubators, each prop slot's era (0: none).
function BreedingStages.state(level: number): (number, number, number, { number })
	local era = math.clamp(math.ceil(level / 10), 1, 5)
	local s = level - (era - 1) * 10
	local nests, incubators = 0, 0
	for _, n in NESTS do
		nests += if level >= n[3] then 1 else 0
	end
	for _, n in INCUBATORS do
		incubators += if level >= n[3] then 1 else 0
	end
	local props = {}
	for j = 1, 4 do
		props[j] = if s >= j + 1 then era else era - 1
	end
	return era, nests, incubators, props
end

function BreedingStages.tierName(level: number): string
	local era = BreedingStages.state(level)
	return TIERS[ERA_TIER[era]].name
end

-- A part of the area itself takes a tier's colour; at tier 1 it keeps the look it was built with.
local function skin(p: BasePart, tier: number, colour: Color3, material: Enum.Material)
	if p:GetAttribute("BuiltColor") == nil then
		p:SetAttribute("BuiltColor", p.Color)
	end
	if tier <= 1 then
		p.Color = p:GetAttribute("BuiltColor") :: Color3
	else
		p.Color = colour
	end
	PondStages.studLook(p, material)
end

-- An incubator standing on `base` (its foot, front to -Z), in the style of the pad's tier (the owner,
-- 2026-10-28: "design the incubator carefully and in detail"): a foot ring on four little feet, a
-- round body with ribs and bands, a front panel (a lit porthole, a dial with its needle, two buttons, a
-- vent grille), a straw bed at the height an egg is set (IncBedN, y 2.8 above the foot), a clear glass
-- dome held by four curved ribs so the egg shows, a lamp cap with a handle on top, and a cable to the
-- pad behind. Wood with brass bands, cream enamel and pink, riveted copper, brushed steel with a
-- screen and blue lights, slime tech with glowing rings, marble with gold.
local INC_STYLE = {
	-- body, ribs and bands, the accent band, fittings, the glow
	{
		Color3.fromRGB(150, 98, 56),
		Color3.fromRGB(196, 156, 72),
		Color3.fromRGB(196, 156, 72),
		Color3.fromRGB(196, 156, 72),
		Color3.fromRGB(255, 196, 120),
	},
	{
		Color3.fromRGB(255, 244, 228),
		Color3.fromRGB(250, 226, 212),
		Color3.fromRGB(240, 132, 168),
		Color3.fromRGB(214, 214, 220),
		Color3.fromRGB(255, 200, 130),
	},
	{
		Color3.fromRGB(196, 110, 70),
		Color3.fromRGB(150, 76, 46),
		Color3.fromRGB(226, 182, 90),
		Color3.fromRGB(226, 182, 90),
		Color3.fromRGB(255, 176, 100),
	},
	{
		Color3.fromRGB(204, 210, 218),
		Color3.fromRGB(120, 128, 140),
		Color3.fromRGB(90, 170, 240),
		Color3.fromRGB(150, 156, 166),
		Color3.fromRGB(150, 210, 255),
	},
	{
		Color3.fromRGB(236, 246, 242),
		Color3.fromRGB(60, 120, 120),
		Color3.fromRGB(120, 255, 180),
		Color3.fromRGB(70, 150, 150),
		Color3.fromRGB(120, 255, 180),
	},
	{
		Color3.fromRGB(246, 243, 236),
		Color3.fromRGB(232, 190, 80),
		Color3.fromRGB(232, 190, 80),
		Color3.fromRGB(232, 190, 80),
		Color3.fromRGB(255, 226, 160),
	},
}
local INC_MAT = {
	Enum.Material.Wood,
	Enum.Material.SmoothPlastic,
	Enum.Material.Metal,
	Enum.Material.Metal,
	Enum.Material.SmoothPlastic,
	Enum.Material.Marble,
}
local function incubator(m: Model, base: CFrame, tier: number)
	local i = math.clamp(tier, 1, #INC_STYLE)
	local st = INC_STYLE[i]
	local body, rib, band, metal, glowC = st[1], st[2], st[3], st[4], st[5]
	local bodyMat = INC_MAT[i]
	local metalMat = if tier == 2 or tier == 5 then Enum.Material.SmoothPlastic else Enum.Material.Metal
	local function drum(name: string, y: number, h: number, d: number, colour: Color3, material: Enum.Material?): Part
		local p = part(
			m,
			name,
			Vector3.new(h, d, d),
			base * CFrame.new(0, y, 0) * CFrame.Angles(0, 0, math.rad(90)),
			colour,
			material
		) :: Part
		p.Shape = Enum.PartType.Cylinder
		return p
	end
	local function bit(name: string, size: Vector3, cf: CFrame, colour: Color3, material: Enum.Material?): Part
		local p = part(m, name, size, cf, colour, material or Enum.Material.SmoothPlastic) :: Part
		p.CanCollide = false
		p.CastShadow = false
		return p
	end
	local face = CFrame.Angles(0, math.rad(90), 0) -- (a disc facing the front)
	-- the foot: a ring on four little feet
	for k = 0, 3 do
		local a = math.rad(45 + k * 90)
		bit(
			"IncFoot",
			Vector3.one * 0.55,
			base * CFrame.new(math.cos(a) * 1.55, 0.22, math.sin(a) * 1.55),
			metal,
			metalMat
		).Shape =
			Enum.PartType.Ball
	end
	drum("IncFootRing", 0.42, 0.36, 3.9, rib, metalMat)
	-- the body with its bands and ribs
	drum("IncBody", 1.5, 1.8, 3.6, body, bodyMat)
	drum("IncBandLow", 0.75, 0.22, 3.72, rib, metalMat)
	drum("IncBand", 2.45, 0.4, 3.9, band, if tier == 5 then Enum.Material.Neon else metalMat)
	for k = 0, 7 do
		local a = k * math.pi / 4 + math.pi / 8
		bit(
			"IncRib",
			Vector3.new(0.18, 1.5, 0.22),
			base * CFrame.new(math.sin(a) * 1.8, 1.5, math.cos(a) * 1.8) * CFrame.Angles(0, a, 0),
			rib,
			metalMat
		)
		if tier == 3 then -- (rivets on the copper body)
			bit(
				"IncRivet",
				Vector3.one * 0.14,
				base * CFrame.new(math.sin(a) * 1.86, 2.1, math.cos(a) * 1.86),
				metal,
				metalMat
			).Shape =
				Enum.PartType.Ball
		end
	end
	-- the front panel: a lit porthole, a dial (a screen on steel), two buttons, a vent grille
	local front = base * CFrame.new(0, 0, -1.8)
	bit("IncPortRing", Vector3.new(0.12, 1.2, 1.2), front * CFrame.new(-0.55, 1.55, -0.02) * face, metal, metalMat).Shape =
		Enum.PartType.Cylinder
	bit(
		"IncPorthole",
		Vector3.new(0.1, 0.9, 0.9),
		front * CFrame.new(-0.55, 1.55, -0.06) * face,
		glowC,
		Enum.Material.Neon
	).Shape =
		Enum.PartType.Cylinder
	if tier == 4 then
		bit("IncScreen", Vector3.new(0.9, 0.6, 0.08), front * CFrame.new(0.6, 1.7, -0.04), Color3.fromRGB(30, 40, 56))
		bit(
			"IncScreenBar",
			Vector3.new(0.6, 0.12, 0.04),
			front * CFrame.new(0.55, 1.7, -0.09),
			glowC,
			Enum.Material.Neon
		)
	else
		bit(
			"IncDial",
			Vector3.new(0.1, 0.8, 0.8),
			front * CFrame.new(0.6, 1.75, -0.04) * face,
			Color3.fromRGB(250, 246, 236)
		).Shape =
			Enum.PartType.Cylinder
		bit("IncDialRing", Vector3.new(0.08, 0.92, 0.92), front * CFrame.new(0.6, 1.75, -0.01) * face, metal, metalMat).Shape =
			Enum.PartType.Cylinder
		bit(
			"IncNeedle",
			Vector3.new(0.05, 0.32, 0.03),
			front * CFrame.new(0.66, 1.8, -0.1) * CFrame.Angles(0, 0, math.rad(-35)),
			Color3.fromRGB(200, 50, 50)
		)
	end
	for k, c in { Color3.fromRGB(230, 70, 70), Color3.fromRGB(90, 200, 110) } do
		bit("IncButton", Vector3.new(0.1, 0.26, 0.26), front * CFrame.new(0.4 + (k - 1) * 0.42, 1.08, -0.05) * face, c).Shape =
			Enum.PartType.Cylinder
	end
	for k = 0, 2 do
		bit("IncVent", Vector3.new(0.9, 0.08, 0.06), front * CFrame.new(-0.55, 0.95 - k * 0.15, -0.03), rib, metalMat)
	end
	-- the straw bed and a few tufts on its rim
	drum("IncStraw", 2.65, 0.3, 3, Color3.fromRGB(240, 206, 128), Enum.Material.SmoothPlastic)
	for k = 0, 5 do
		local a = k * math.pi / 3
		bit(
			"IncTuft",
			Vector3.new(0.5, 0.18, 0.2),
			base * CFrame.new(math.cos(a) * 1.45, 2.85, math.sin(a) * 1.45) * CFrame.Angles(0, a, math.rad(20)),
			Color3.fromRGB(252, 226, 150),
			Enum.Material.SmoothPlastic
		)
	end
	-- the glass dome and the four ribs that hold it
	local dome = part(
		m,
		"IncDome",
		Vector3.one * 3.4,
		base * CFrame.new(0, 2.7, 0),
		Color3.fromRGB(215, 240, 255),
		Enum.Material.Glass
	) :: Part
	dome.Shape = Enum.PartType.Ball
	dome.Transparency = 0.75
	dome.CastShadow = false
	dome.CanCollide = false
	for k = 0, 3 do
		local turn = CFrame.Angles(0, k * math.pi / 2 + math.pi / 4, 0)
		local prev: Vector3? = nil
		for j = 0, 6 do
			local a = math.rad(j * 15)
			local p = Vector3.new(0, 2.7 + math.sin(a) * 1.72, -math.cos(a) * 1.72)
			if prev then
				local c = (prev + p) / 2
				bit(
					"IncDomeRib",
					Vector3.new(0.12, 0.12, (p - prev).Magnitude + 0.05),
					base * turn * CFrame.lookAt(c, p),
					metal,
					metalMat
				)
			end
			prev = p
		end
	end
	-- the lamp cap on top with its handle, and the warm light
	local cap = drum("IncCap", 4.5, 0.4, 1.1, metal, metalMat)
	drum("IncCapRim", 4.3, 0.12, 1.3, rib, metalMat)
	local glow = drum("IncLamp", 4.22, 0.16, 0.85, glowC, Enum.Material.Neon)
	glow.CastShadow = false
	for _, s in { -1, 1 } do
		bit("IncHandlePost", Vector3.new(0.12, 0.35, 0.12), base * CFrame.new(s * 0.32, 4.85, 0), metal, metalMat)
	end
	bit("IncHandle", Vector3.new(0.76, 0.12, 0.14), base * CFrame.new(0, 5.03, 0), metal, metalMat)
	local light = Instance.new("PointLight")
	light.Color = glowC
	light.Range = 7
	light.Brightness = 0.8
	light.Parent = cap
	-- a cable from the back down to the pad
	bit(
		"IncCable",
		Vector3.new(0.16, 0.16, 1.2),
		base * CFrame.new(0, 1.0, 2.25) * CFrame.Angles(math.rad(-50), 0, 0),
		Color3.fromRGB(50, 50, 56)
	)
end

-- The pen's layer for a level. `area` is the pen model: its kit fence, gate and cottage go (the
-- layer stands in for them); its floor and incubator pad take the era's tier.
function BreedingStages.build(area: Instance, frame: CFrame, level: number): Model
	local era, nests, incubators, props = BreedingStages.state(level)
	local pt = ERA_TIER[era]
	local tier = TIERS[pt]
	local m = Instance.new("Model")
	m.Name = "AreaStage"
	m:SetAttribute("Level", level)

	for _, d in area:GetChildren() do
		if
			d.Name == "Fence"
			or d.Name == "PenGate"
			or d.Name == "Cottage"
			or d.Name == "FlowerPot"
			or (d.Name == "Incubator" and d:IsA("Model"))
			or (d.Name == "BirdNest" and d:IsA("Model"))
			or (d.Name == "WaterTrough" and d:IsA("Model"))
		then
			-- (the map's nests, incubators and trough: the era's Blender pieces stand for them)
			d.Parent = nil
		elseif d.Name == "NestHollow1" or d.Name == "NestHollow2" then
			-- the area's own two nests' markers go with their nests into the hall
			local n = HALL_NESTS[if d.Name == "NestHollow1" then 1 else 2]
			if d:IsA("BasePart") then
				d.CFrame = frame * CFrame.new(n[1], HALL_Y[era] + 1.5, n[2])
			end
		elseif d.Name == "PenFloor" and d:IsA("BasePart") then
			skin(d, pt, tier.yard, tier.yardMat)
		elseif d.Name == "IncubatorPad" and d:IsA("BasePart") then
			skin(d, pt, tier.base, tier.baseMat)
			-- (the yard's floor runs under it now: its top stands a little proud, like the lane's)
			d.Size = Vector3.new(d.Size.X, FLOOR + 0.12, d.Size.Z)
		elseif d.Name == "HayBale" and d:IsA("Model") then
			-- the hay store stands against the back fence, the bed in front of it
			local hp = frame:PointToObjectSpace(d:GetPivot().Position)
			d:PivotTo(d:GetPivot() + frame:VectorToWorldSpace(Vector3.new(HAY.X - hp.X, 0, HAY.Z - hp.Z)))
		end
	end

	-- the lot inside the fence: any tree or bush there goes, and the floor is carried to the fence: behind the pen,
	-- where the house stands, and out to both sides of it (the owner, 2026-11-17: the play yard wider on both sides)
	local fx0, fx1, _, fz1 = BreedingHouse.fence()
	local sx0, sx1, sz0, sz1 = BreedingHouse.footprint(level)
	for _, d in (area.Parent or area):GetDescendants() do
		if d:IsA("Model") and d.Parent and d.Parent.Name == "Nature" then
			local p = frame:PointToObjectSpace(d:GetPivot().Position)
			if p.X > sx0 and p.X < sx1 and p.Z > sz0 and p.Z < sz1 then
				d.Parent = nil
			end
		end
	end
	local floor = area:FindFirstChild("PenFloor")
	local function ground(name: string, x0: number, x1: number, z0: number, z1: number)
		local p = part(
			m,
			name,
			Vector3.new(x1 - x0, FLOOR, z1 - z0),
			frame * CFrame.new((x0 + x1) / 2, FLOOR / 2, (z0 + z1) / 2),
			if floor and floor:IsA("BasePart") then floor.Color else tier.yard
		)
		PondStages.studLook(p, tier.yardMat)
	end
	ground("FloorExt", fx0, fx1, Z1, fz1)
	ground("FloorWing", fx0, X0, Z0, Z1)
	ground("FloorWing", X1, fx1, Z0, Z1)

	-- the fence, the gate, the hall with its warm room and wing, the egg on its roof
	BreedingHouse.build(m, frame, level)

	-- what lies on the floor: the lane, the mats, the incubators' pads
	local tfl = tier
	local function flat(name: string, x0: number, x1z: number, z0: number, z1: number, col: Color3, mat: Enum.Material)
		part(
			m,
			name,
			Vector3.new(x1z - x0, 0.06, z1 - z0),
			frame * CFrame.new((x0 + x1z) / 2, FLOOR + 0.03, (z0 + z1) / 2),
			col,
			mat
		)
	end
	-- (the paved way from the pen to the incubators' pad)
	flat("SidePath", INC_X + 3.5, X0, SIDE0, SIDE1, tier.base, tier.baseMat)

	local function wear(key: string, x: number, y: number, z: number, yaw: number, k: number?): Model?
		return BreedingStages.wear(m, frame, era, key, x, y, z, yaw, k)
	end
	local lv = (level - 1) % 10 + 1
	local hy = HALL_Y[era]

	-- the nests in the hall, the era's own (the first two markers are the area's, moved above; the rest are made here)
	for i = 1, nests do
		local n = HALL_NESTS[i]
		wear(`BreedNest{era}`, n[1], hy, n[2], 0)
		if i > 2 then
			local hollow = part(
				m,
				"NestHollow" .. i,
				Vector3.new(2.6, 0.2, 2.6),
				frame * CFrame.new(n[1], hy + 1.5, n[2]),
				Color3.new(1, 1, 1)
			)
			hollow.Transparency = 1
			hollow.CanCollide = false
			local mark = Instance.new("Attachment")
			mark.Name = "Nest" .. i
			mark.Parent = hollow
		end
	end
	-- the hall: the egg shelf against the back wall; 4 and 8 a nursery bed each side of the door
	wear(`EggShelf{era}`, BX, hy, SHELF_Z[era], 0)
	for k, p in (if era == 5 then NURSERY_WIDE else NURSERY) :: { { number } } do
		if lv >= (if k == 1 then 4 else 8) then
			wear(`NurseryBed{era}`, p[1], hy, p[2], 0)
		end
	end

	-- incubators, the era's Blender piece (a clear dome so the egg inside shows; the part-built one while its meshes
	-- load); those beyond the first two stand on the pad made wider
	for i = 1, incubators do
		local n = INCUBATORS[i]
		local z = PAD_Z[i]
		if z then
			flat(
				"IncubatorPadExt",
				INC_X2 - 3.5,
				INC_X - 3.5,
				z[1],
				z[2],
				if pt <= 1 then Color3.fromRGB(255, 244, 228) else tier.base,
				tier.baseMat
			)
		end
		if not wear(`Incubator{era}`, n[1], FLOOR, n[2], -90) then
			incubator(m, frame * CFrame.new(n[1], 0.4, n[2]) * CFrame.Angles(0, math.rad(-90), 0), INC_TIER[era])
		end
		if i > 2 then
			local bed = part(
				m,
				"IncBed" .. i,
				Vector3.new(2.4, 0.2, 2.4),
				frame * CFrame.new(n[1], 3.2, n[2]),
				Color3.new(1, 1, 1)
			)
			bed.Transparency = 1
			bed.CanCollide = false
			local mark = Instance.new("Attachment")
			mark.Name = "Incubator" .. i
			mark.Parent = bed
		end
	end

	-- the order of the pen: the lane, the two corner mats, and the life round them
	-- the lane from the gate to the hall's door, paved and edged
	flat("Lane", 1.8, 6.2, Z0 + 0.4, Z1 + 0.2, tfl.base, tfl.baseMat)
	for _, x in { 1.65, 6.35 } do
		flat("LaneEdge", x - 0.15, x + 0.15, Z0 + 0.4, Z1 + 0.2, tfl.edge, tfl.baseMat)
	end
	-- the feed and rest corner on straw, the water and egg corner on stone (both stop short of the hall's front)
	flat("FeedMat", 14.5, X1 - 0.4, 7, Z1 - 1, Color3.fromRGB(226, 192, 120), Enum.Material.SmoothPlastic)
	flat("WaterMat", X0 + 0.4, -3.6, 6.5, Z1 - 1, tfl.base, tfl.baseMat)
	-- the hay store: the stacked bales of the village's kit on the floor, where the area's own bale stood (the village
	-- props review, 2026-11-18; the old bale with a second on it while the stack's meshes have not loaded); a water
	-- barrel by the trough
	if place(m, frame, "HayBales_Stack", HAY.X, HAY.Z, 3, 3.3, FLOOR) then
		for _, d in area:GetChildren() do
			if d.Name == "HayBale" and d:IsA("Model") then
				d.Parent = nil
			end
		end
	else
		place(m, frame, "HayBale", HAY.X, HAY.Z, 1.7, 2.4, 2.45)
	end
	local _ = place(m, frame, "Barrel_Oak", -15, 16.5, 2.4, 2.1, FLOOR)
		or place(m, frame, "WoodBarrel", -15, 16.5, 2.4, 1.8, FLOOR)
	-- a flower box between the left-hand nests, planters inside the gate (clear of the widest gate's piers)
	place(m, frame, "Planter", 22.5, -5.5, 1.5, 2.2, FLOOR)
	for _, x in { -6, 14 } do
		place(m, frame, "Planter", x, Z0 + 1.4, 1.5, 2.2, FLOOR)
	end
	-- the area's sign stands out on the lawn before the fence, clear of its posts' goo tubes and the gate
	local sign = area:FindFirstChild("SignBreeding")
	if sign and sign:IsA("Model") then
		if sign:GetAttribute("BuiltPivot") == nil then
			sign:SetAttribute("BuiltPivot", sign:GetPivot())
		end
		local built = sign:GetAttribute("BuiltPivot") :: CFrame
		sign:PivotTo(built + frame:VectorToWorldSpace(Vector3.new(0, 0, -2.6)))
	end

	-- signs of everyday life (ChatGPT's 3rd breeding review: "a nursery, not a showroom"); small,
	-- few, and kept off the lane
	local wood, woodMat = Color3.fromRGB(150, 104, 62), Enum.Material.Wood
	local metal = Color3.fromRGB(150, 156, 166)
	local function bit(name: string, size: Vector3, cf: CFrame, col: Color3, mat: Enum.Material?): BasePart
		local p = part(m, name, size, cf, col, mat or Enum.Material.SmoothPlastic)
		p.CanCollide = false
		p.CastShadow = false
		return p
	end
	local function on(x: number, y: number, z: number): CFrame
		return frame * CFrame.new(x, FLOOR + y, z)
	end
	-- the water side: the era's trough where the map's stood (the scoop, broom, bucket and loose hay drawn here before
	-- were crude, the owner 2026-11-24); a sign with an egg and an arrow by the side way, out to the incubators
	wear(`WaterTrough{era}`, -10, FLOOR, 14, 0)
	part(m, "SignPost", Vector3.new(0.25, 3, 0.25), on(X0 + 0.7, 1.5, SIDE0 - 1.2), wood, woodMat)
	local board = on(X0 + 0.7, 2.7, SIDE0 - 1.2) * CFrame.Angles(0, -math.pi / 2, 0) -- its front to the pen
	bit(
		"SignBoard",
		Vector3.new(1.8, 1.1, 0.15),
		board * CFrame.new(0, 0, -0.15),
		if era >= 4 then metal else wood,
		woodMat
	)
	local egg = bit(
		"SignEgg",
		Vector3.new(0.5, 0.7, 0.12),
		board * CFrame.new(0.35, 0, -0.25),
		Color3.fromRGB(255, 250, 240)
	) :: Part
	egg.Shape = Enum.PartType.Ball
	wedge(
		m,
		"SignArrow",
		Vector3.new(0.1, 0.5, 0.6),
		board * CFrame.new(-0.45, 0, -0.25) * CFrame.Angles(0, math.pi / 2, math.pi / 2),
		Color3.fromRGB(240, 132, 168),
		Enum.Material.SmoothPlastic
	)
	-- (the gate is BreedingHouse's: its heart-and-egg emblem and lanterns stand where the plaque and the bell hung)

	-- the care props: the era's own piece at each slot, the warm lamp inside the hall by the nests (the owner,
	-- 2026-11-24: everything redesigned for its era, grown a part a level)
	for j = 1, 4 do
		local e = props[j]
		if e > 0 then
			if j == 4 then
				wear(`{CARE[j]}{e}`, WARM_AT[1], hy, WARM_AT[2], 0)
			else
				wear(`{CARE[j]}{e}`, SLOT_AT[j][1], FLOOR, SLOT_AT[j][2], 0)
			end
		end
	end
	-- the yard fills a level at a time: shade trees, the brood shelter, a bench and a lamp by the fence, flower beds
	if lv >= 3 then
		for _, t in TREES do
			wear(`FruitTree{era}`, t[1], FLOOR, t[2], t[3])
		end
	end
	if lv >= 5 then
		-- (grown with the house: at least a quarter of its height, the scale check 2026-11-24)
		wear(`BroodShelter{era}`, SHELTER[1], FLOOR, SHELTER[2], SHELTER[3], SHELTER_K[era])
	end
	if lv >= 7 then
		place(m, frame, BENCHES[era], 36, 14, 2.7, 4.9, FLOOR)
		place(m, frame, LAMPS[era], 40.5, 14, 9, 6, FLOOR) -- (a 3 m post; its foot only caps a lantern's arms)
	end
	-- (raised beds 1 m high, against the side fences: the owner, 2026-11-24, small pots standing
	-- loose in the yard were "quá bé" and belong "sát vào bờ rào")
	if lv >= 9 then
		local left, right = BreedingHouse.fence()
		for _, x in { left + BED_IN, right - BED_IN } do
			place(m, frame, BEDS[era], x, -12, BED_H, BED_LONG, FLOOR, true)
		end
	end
	return m
end

return BreedingStages
