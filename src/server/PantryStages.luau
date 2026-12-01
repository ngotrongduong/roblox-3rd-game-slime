--!strict
-- The pantry's 50 levels (the owner, 2026-10-27: the store house itself must grow, and what is added
-- must belong to a store: things to keep goods in, things to move them, more floors). Five eras of
-- ten levels; in each era:
--   level 1 of the era   the building takes its next architecture (module `Granary`, village v2,
--                        2026-11-16: the great granary with its clock tower)
--   levels 2-5           four store props, one a level, each slot taking its next, better version:
--                        1 transport (wheelbarrow > hand cart > pallet jack > forklift > hover cart)
--                        2 containers (barrel rack > crate wall > grain silo > shipping container >
--                        goo tank)   3 lifting (ladder > pulley hoist > crane > conveyor > robot arm)
--                        4 stock (sack pallet > shelf > metal rack > plastic crates > vault)
--   levels 6-10          the granary gains one feature a level (silos, dormers, tower dials, turrets...);
--                        the yard's floor and the store hut still move up a material tier
-- Tiers: rustic wood, painted timber, brick, steel and glass, slime tech, marble and gold.
-- The granary is built from parts (`Granary`, `Architecture`); props are kit models
-- (ServerStorage PropKit / Kit.PropKit). Positions are in the pantry's own frame, y up from the ground.
local CollectionService = game:GetService("CollectionService")
local ServerStorage = game:GetService("ServerStorage")
local Granary = require(script.Parent.Granary)
local LibraryKit = require(script.Parent.LibraryKit)
local PondStages = require(script.Parent.PondStages)
local YardKit = require(script.Parent.YardKit)

local PantryStages = {}

PantryStages.MaxLevel = 50

type Tier = {
	name: string,
	walls: Color3,
	wallMat: Enum.Material,
	base: Color3,
	baseMat: Enum.Material,
	roof: Color3,
	roofMat: Enum.Material,
	frame: Color3,
	frameMat: Enum.Material,
	trim: Color3,
	trimMat: Enum.Material,
	glass: Color3,
	yard: Color3,
	yardMat: Enum.Material,
	edge: Color3,
}

local TIERS: { Tier } = {
	{
		name = "Rustic wood",
		walls = Color3.fromRGB(205, 146, 82),
		wallMat = Enum.Material.WoodPlanks,
		base = Color3.fromRGB(160, 156, 148),
		baseMat = Enum.Material.Slate,
		roof = Color3.fromRGB(196, 96, 64),
		roofMat = Enum.Material.WoodPlanks,
		frame = Color3.fromRGB(120, 78, 44),
		frameMat = Enum.Material.Wood,
		trim = Color3.fromRGB(245, 236, 214),
		trimMat = Enum.Material.Wood,
		glass = Color3.fromRGB(255, 226, 150),
		yard = Color3.fromRGB(178, 172, 160),
		yardMat = Enum.Material.Plastic,
		edge = Color3.fromRGB(140, 134, 124),
	},
	{
		name = "Painted timber",
		walls = Color3.fromRGB(240, 234, 220),
		wallMat = Enum.Material.WoodPlanks,
		base = Color3.fromRGB(150, 148, 144),
		baseMat = Enum.Material.Cobblestone,
		roof = Color3.fromRGB(80, 110, 150),
		roofMat = Enum.Material.Slate,
		frame = Color3.fromRGB(70, 100, 140),
		frameMat = Enum.Material.WoodPlanks,
		trim = Color3.fromRGB(255, 255, 255),
		trimMat = Enum.Material.SmoothPlastic,
		glass = Color3.fromRGB(255, 232, 170),
		yard = Color3.fromRGB(196, 170, 130),
		yardMat = Enum.Material.WoodPlanks,
		edge = Color3.fromRGB(70, 100, 140),
	},
	{
		name = "Brick",
		walls = Color3.fromRGB(176, 88, 66),
		wallMat = Enum.Material.Brick,
		base = Color3.fromRGB(110, 106, 100),
		baseMat = Enum.Material.Slate,
		roof = Color3.fromRGB(70, 74, 82),
		roofMat = Enum.Material.Slate,
		frame = Color3.fromRGB(230, 220, 200),
		frameMat = Enum.Material.Concrete,
		trim = Color3.fromRGB(236, 228, 210),
		trimMat = Enum.Material.SmoothPlastic,
		glass = Color3.fromRGB(255, 220, 150),
		yard = Color3.fromRGB(160, 96, 74),
		yardMat = Enum.Material.Brick,
		edge = Color3.fromRGB(110, 106, 100),
	},
	{
		name = "Steel and glass",
		walls = Color3.fromRGB(200, 206, 212),
		wallMat = Enum.Material.Metal,
		base = Color3.fromRGB(150, 152, 156),
		baseMat = Enum.Material.Concrete,
		roof = Color3.fromRGB(70, 76, 86),
		roofMat = Enum.Material.DiamondPlate,
		frame = Color3.fromRGB(60, 64, 72),
		frameMat = Enum.Material.Metal,
		trim = Color3.fromRGB(120, 200, 240),
		trimMat = Enum.Material.Glass,
		glass = Color3.fromRGB(170, 225, 255),
		yard = Color3.fromRGB(176, 178, 182),
		yardMat = Enum.Material.Concrete,
		edge = Color3.fromRGB(255, 200, 60),
	},
	{
		name = "Slime tech",
		walls = Color3.fromRGB(70, 150, 150),
		wallMat = Enum.Material.SmoothPlastic,
		base = Color3.fromRGB(30, 60, 66),
		baseMat = Enum.Material.Metal,
		roof = Color3.fromRGB(34, 74, 80),
		roofMat = Enum.Material.Metal,
		frame = Color3.fromRGB(26, 50, 56),
		frameMat = Enum.Material.Metal,
		trim = Color3.fromRGB(120, 255, 150),
		trimMat = Enum.Material.Neon,
		glass = Color3.fromRGB(150, 255, 190),
		yard = Color3.fromRGB(40, 90, 96),
		yardMat = Enum.Material.DiamondPlate,
		edge = Color3.fromRGB(120, 255, 150),
	},
	{
		name = "Marble and gold",
		walls = Color3.fromRGB(246, 243, 236),
		wallMat = Enum.Material.Marble,
		base = Color3.fromRGB(200, 196, 188),
		baseMat = Enum.Material.Marble,
		roof = Color3.fromRGB(46, 70, 130),
		roofMat = Enum.Material.Slate,
		frame = Color3.fromRGB(232, 190, 80),
		frameMat = Enum.Material.Foil,
		trim = Color3.fromRGB(232, 190, 80),
		trimMat = Enum.Material.Foil,
		glass = Color3.fromRGB(255, 230, 160),
		yard = Color3.fromRGB(240, 236, 228),
		yardMat = Enum.Material.Marble,
		edge = Color3.fromRGB(232, 190, 80),
	},
}
PantryStages.Tiers = TIERS

-- The store props, each placed for what it DOES (the owner, 2026-10-28: ask of every piece "does it
-- belong here, is this the right spot, what goes beside it"; inside the yard where it works there,
-- outside on the lawn only when it is too big or the yard is full; every one at its real size, the
-- player is 5 studs = 1.75 m). The yard runs x -12..12, z -10..10; the house x -6..6, z 0..9 with
-- its dock in front (z -3.4..0); its front corners (x 5..11, z -9..-4 each side) are the loading
-- area, its sides (x 6.5..11.5, z 0..9) narrow strips along the walls. From the silo's era the yard
-- grows a service yard on its right (x -26..-12) for the big things, and never shrinks again (the
-- owner, 2026-10-28: an area may grow with an upgrade, never get smaller).
--   transport  parked in the front-left loading corner, nose toward the dock
--   containers small ones against the right wall at the back; the big ones (silo 4.9 m, a short
--              container, the goo tank) in the service yard
--   lifting    a ladder against the left wall, then a jib hoist beside it, a crane truck parked in
--              front of the silo, a conveyor along the left wall, a robot arm by the dock
--   stock      goods waiting on pallets in the front-right corner, shelving and then the vault
--              against the right wall
local PROPS = {
	-- (era 3 is the stone-and-tile town: a motor forklift and a crane truck stood in its yard, so it
	-- keeps the hand cart, a size up, under a taller hoist in the era's timber; review 2026-11-23)
	{ "Wheelbarrow", "HandCart", "HandCart", "Forklift", "HoverCart" }, -- transport
	{ "BarrelRack", "CrateWall", "GrainSilo", "ShippingContainer", "GooTank" }, -- containers
	{ "Ladder", "PulleyHoist", "PulleyHoist", "Conveyor", "RobotArm" }, -- lifting
	{ "SackPallet", "StoreShelf", "MetalRack", "PlasticCrates", "Vault" }, -- stock
}
-- slot -> era -> { x, z, turn (degrees: 90 faces -x, -90 faces +x, 180 faces the house), real
-- height, the widest it may be, "pallet" (stands on a wooden pallet) or "side" (its long side
-- front to back) }. The middle of the yard (x -3.5..3.5) stays a clear lane from the gate to the
-- door (ChatGPT's 5th review). (Left and right as one walks in: +x is the left.)
-- Every spot is in the area's frame round the great granary as it is built (2026-11-23, the owner: "sắp xếp lại
-- ... không bị chèn hoặc đè lên nhau"): the hall's front corners are the loading corners (+x transport and lifting,
-- -x stock), the wing's outer side (+x) holds shelving, the side before the lean-to and the silos (-x) is the service
-- yard for the big containers, the strip behind the hall the hay store. A spot is clear of every later era's house
-- too, since a slot keeps its last era's prop into the next era's first levels. Measured with
-- tools/map/prop_overlaps.luau at every era's first and last level.
local SPOT: { { { any } } } = {
	{
		{ 19, -8, 60, 2.6, 3.2 }, -- 0.9 m wheelbarrow (handles at a grown-up's hands), at an angle
		{ 20, -6, 90, 3, 3 }, -- 1 m hand cart, under the hoist's crate
		{ 21, -6, 90, 3.8, 3.8 }, -- the hand cart a size up, under the taller hoist's crate
		{ 28, -6, 90, 6, 6.5 }, -- 2.1 m forklift, forks toward the dock
		{ 31, -9, 90, 2.6, 4 }, -- hover cart, floating (the owner: it has no weight)
	},
	{
		{ -32, 14, 90, 3.6, 4.5 }, -- 1.25 m barrel rack against the lean-to
		{ -35, 12, 90, 3.4, 3.4 }, -- 1.2 m crates in a low stack in the service yard
		{ -37.5, 20, 0, 17, 15.7 }, -- 6 m feed bin in the service yard (a third of the house), behind the shelter
		{ -38, 14, 0, 7, 6, "side" }, -- 2.5 m short container, doors to the front
		{ -40, 16, 0, 8.5, 6.5 }, -- 3 m goo tank in the service yard, piped to the house
	},
	{
		{ -30.4, 26, 90, 7, 2.5 }, -- 2.5 m ladder against the lean-to's end (the wing comes at once on the left)
		-- (the jib hoist at the yard's front-left corner, its arm over the cart so its load truly hangs over it; the
		-- owner, 2026-10-28; the reference sheets draw it at every era). Its place follows the cart's: HOIST_DIR.
		{ 0, 0, 0, 10, 0, "built" },
		-- the hoist again, taller, in the stone era's timber (it replaced a crane truck, 2026-11-23)
		{ 0, 0, 0, 12, 0, "built" },
		{ 37, 12, 0, 3, 6, "side" }, -- 1.05 m conveyor along the hall's left side
		{ 20, -9, 0, 8, 6.1 }, -- 2.8 m robot arm between the dock and the hover cart
	},
	{
		{ -16, -10, 0, 3, 3.5, "pallet" }, -- 1.05 m sacks waiting on a pallet by the dock's right
		{ 30.5, 22, -90, 5.6, 5 }, -- 2 m shelf against the wing's outer wall
		{ 35.5, 20, -90, 6.3, 5 }, -- 2.2 m metal rack against the wing's outer wall
		{ -17, -9, 0, 3.4, 3.5, "pallet" }, -- 1.2 m crates waiting on a pallet by the dock's right
		{ 37.5, 20, -90, 3.5, 3.2 }, -- 1.2 m vault against the hall's left wall, its door to the yard
	},
}
-- the strip behind the hall, between the silos and the wing's turret or boiler, an era
local BACK = { 40, 38, 46, 45, 50 }
-- the store hut of the last era, at the service yard's front, its door to the yard (+x)
local HUT = { X = -38, Z = -5 }
-- the yard's building of each era, times its drawn size: the shelters of eras 1-4 (4.4-5 m), the capital's store hut
-- (5.8 m, its roll-up door 3.3 m); each at least a quarter of the house beside it (the owner's rule 2026-11-24)
local SHELTER = { 2, 2.1, 2.2, 2.6, 1.65 }
-- the jib hoist's post from the cart its hook hangs over (the way, in the area's x and z; how far, at the drawn size
-- of `YardHoist` in tools/blender/granary_pieces.py): out to the front-left corner, clear of the wing
local HOIST_DIR, HOIST_REACH = Vector2.new(0.9, -0.44).Unit, 7.7
-- the last era's hall's -x wall, where the goo tank's pipe goes in
local TANK_WALL_X = -30.2

-- THE INSIDE (the owner, 2026-11-24: "nhà kho thì ngoài thiết kế nội thất ra thì còn phải thiết kế các vật dụng và công
-- trình bên ngoài nữa ... phù hợp với từng thời kỳ"): what the hall holds in each era, true size, from Blender
-- (tools/blender/granary_interior.py). In the area's frame, measured in the hall as `Granary` builds it (2026-11-24):
-- `floor` the hall floor's top; two grain bins along the left (+x: the wing from the painted era), two store racks
-- against the right wall (-x), the weighing scale, the goods under the loft at the back (kit model, x, z, real height,
-- the widest it may be), and from the painted era to steel the loft hoist: its jib's foot on the loft's edge (x, y, z),
-- a sack going up and down on its rope (client StoreMove). Spots are { x, z, turn } (90 faces -x, -90 faces +x). The
-- middle (x -3.5..3.5) stays a clear walk from the door to the back.
type Inside = {
	floor: number,
	bins: { { number } },
	racks: { { number } },
	scale: { number },
	goods: { { any } },
	hoist: { number }?,
}
local INSIDE: { Inside } = {
	{
		floor = 2.2,
		-- (bins, racks and scales stand off the walls by what they grew to their real size, measured part by part)
		bins = { { 8.3, 9.7, 90 }, { 8.3, 16.3, 90 } },
		racks = { { -10.4, 10.5, -90 }, { -10.4, 16.5, -90 } },
		scale = { -7.5, 5.6, 0 },
		goods = { { "SackPallet", -5, 21.6, 3, 3 }, { "Barrel_Oak", 5, 21.6, 2.6, 2 } },
	},
	{
		floor = 1.79,
		-- (the wing and the right wall stand on a sloped stone kerb: everything stands before its foot)
		bins = { { 19.8, 12.8, 90 }, { 19.8, 17.2, 90 } },
		racks = { { -10.45, 9.5, -90 }, { -10.45, 16.2, -90 } },
		scale = { -7, 7, 0 },
		goods = { { "SackPallet", -3.2, 25, 3, 3 }, { "CrateStack_Wood", 3.2, 25, 2.9, 2.6 } },
		hoist = { 9, 8.84, 23.4 },
	},
	{
		floor = 1.96,
		bins = { { 22.4, 10, 90 }, { 22.4, 15, 90 } },
		racks = { { -14.2, 10.5, -90 }, { -14.2, 16.5, -90 } },
		scale = { -9, 6, 0 },
		goods = { { "BarrelRack", -5, 30.5, 3.4, 4.5 }, { "SackPallet", 5, 30.5, 3, 3 } },
		hoist = { 10, 9.66, 28.5 },
	},
	{
		floor = 1.87,
		bins = { { 22.7, 12, 90 }, { 22.7, 17.5, 90 } },
		racks = { { -15.65, 8.5, -90 }, { -15.65, 15, -90 } },
		scale = { 8, 6, 0 },
		goods = { { "PlasticCrates", -5, 28, 3.2, 3 }, { "CrateStack_Wood", 5, 28, 2.9, 2.6 } },
		hoist = { 10, 9.25, 25.8 },
	},
	{
		floor = 2.04,
		bins = { { 29.8, 13.5, 90 }, { 29.8, 19.5, 90 } },
		-- (the capital's hall is the biggest: two more pallets fill it, scale-checker 2026-11-24; a third rack found no
		-- wall clear of the front beams and the loft ladder)
		racks = { { -16.9, 13, -90 }, { -16.9, 19, -90 } },
		scale = { 8, 16, 0 },
		goods = {
			{ "PlasticCrates", -5, 30.5, 3.2, 3 },
			{ "SackPallet", 5, 30.5, 3, 3 },
			{ "SackPallet", -11, 22, 3, 3 },
			{ "SackPallet", 12, 24, 3, 3 },
		},
	},
}
-- the capital's two totes floating before the loft in the hoist's place (x, height over the floor, z)
local HOVER_TOTES = { { -3, 4, 24.5 }, { 3.5, 5.2, 23.8 } }
-- an era's first level is the big change (the bins, the hoist, the yard's shelter); then one part every other level:
-- the goods at 3, the first rack at 5, the scale at 7, the second rack at 9. Until its level a piece is the era
-- before's, at its new place.
local GOODS_AT, RACK_AT, SCALE_AT = 3, { 5, 9 }, 7
-- the invisible blocks the players bump into (meshes do not collide)
local STOP = { Bin = Vector3.new(3.4, 3.4, 2.8), Rack = Vector3.new(4.4, 4.6, 1.3), Scale = Vector3.new(2.4, 3, 1.8) }
-- how much bigger than drawn each era's piece is worn, to its real size (the owner's rule 2026-11-24, scale-checker):
-- bins 1.6-2.1 m, racks 2.1-2.3 m (half a 4.5 m wall), scales about 1.5 m, the loft's jib 2.4 m
local GROW = {
	Bin = { 1.4, 1, 1.3, 1.3, 1.3 },
	Rack = { 1.3, 1.3, 1.3, 1.3, 1.3 },
	Scale = { 1, 1.25, 1.6, 1.25, 1.1 },
	Jib = 1.7,
}

-- each Blender piece's paint: its mesh part -> { colour, material }
type Paint = { [string]: { any } }
local RGB = Color3.fromRGB
local Mt = Enum.Material
local function C(r: number, g: number, b: number, mat: Enum.Material): { any }
	return { RGB(r, g, b), mat }
end
local GRAIN, SACK = C(230, 190, 96, Mt.Sand), C(222, 200, 150, Mt.SmoothPlastic)
local IRON, ROPE = C(60, 60, 66, Mt.Metal), C(226, 196, 140, Mt.SmoothPlastic)
local GOLD, MARBLE = C(232, 168, 44, Mt.Metal), C(246, 243, 236, Mt.Marble)
local GOO = C(120, 255, 150, Mt.Neon)
local OAK, DARK_OAK = C(150, 104, 62, Mt.Wood), C(110, 74, 44, Mt.Wood)
local PLANKS = C(196, 160, 112, Mt.WoodPlanks)
local PAINTED, WHITE = C(70, 100, 140, Mt.WoodPlanks), C(245, 242, 235, Mt.SmoothPlastic)
local TOWN_OAK, STONE = C(128, 86, 52, Mt.Wood), C(160, 156, 148, Mt.Slate)
local BRASS, STEEL = C(200, 160, 70, Mt.Metal), C(190, 196, 204, Mt.Metal)
local DARK_STEEL, COPPER = C(60, 64, 72, Mt.Metal), C(214, 124, 70, Mt.Metal)
local YELLOW, BLUE = C(240, 200, 60, Mt.SmoothPlastic), C(70, 130, 200, Mt.SmoothPlastic)
local PAINT: { [string]: Paint } = {
	GranaryBin1 = { Wood = OAK, Grain = GRAIN, Trim = DARK_OAK, Sack = SACK },
	GranaryBin2 = { Wood = PAINTED, Grain = GRAIN, Iron = IRON, Trim = WHITE },
	GranaryBin3 = { Wood = TOWN_OAK, Grain = GRAIN, Iron = IRON, Stone = STONE, Sack = SACK },
	GranaryBin4 = { Wood = STEEL, Iron = DARK_STEEL, Trim = COPPER, Sack = SACK },
	GranaryBin5 = { Grain = GRAIN, Stone = MARBLE, Trim = GOLD },
	GranaryRack1 = {
		Wood = OAK,
		Top = PLANKS,
		Goods = ROPE,
		Jars = { RGB(190, 110, 70), Mt.SmoothPlastic },
		Sack = SACK,
	},
	GranaryRack2 = {
		Wood = PAINTED,
		Top = PLANKS,
		Trim = WHITE,
		Goods = { RGB(196, 140, 80), Mt.WoodPlanks },
		Jars = { RGB(150, 180, 200), Mt.SmoothPlastic },
		Sack = SACK,
	},
	GranaryRack3 = {
		Wood = TOWN_OAK,
		Top = OAK,
		Trim = IRON,
		Goods = { RGB(214, 170, 100), Mt.WoodPlanks },
		Jars = { RGB(130, 120, 110), Mt.SmoothPlastic },
		Sack = SACK,
	},
	GranaryRack4 = {
		Wood = { RGB(70, 110, 180), Mt.Metal },
		Top = STEEL,
		Trim = { RGB(230, 120, 40), Mt.Metal },
		Goods = { RGB(196, 150, 100), Mt.SmoothPlastic },
		Sack = SACK,
	},
	GranaryRack5 = { Wood = MARBLE, Top = MARBLE, Trim = GOLD, Glow = GOO },
	GranaryScale1 = { Wood = OAK, Iron = IRON, Sack = SACK, Stone = STONE },
	GranaryScale2 = { Wood = PAINTED, Iron = IRON, Trim = WHITE, Sack = SACK },
	GranaryScale3 = { Wood = TOWN_OAK, Iron = IRON, Trim = BRASS, Sack = SACK },
	GranaryScale4 = {
		Wood = STEEL,
		Iron = DARK_STEEL,
		Trim = YELLOW,
		Sack = BLUE,
		Glow = { RGB(120, 220, 255), Mt.Neon },
		Grain = { RGB(240, 150, 60), Mt.SmoothPlastic },
	},
	GranaryScale5 = { Trim = GOLD, Stone = MARBLE, Glow = GOO },
	HoistSack = { Iron = IRON, Sack = SACK, Rope = ROPE },
	YardShelter1 = {
		Wood = OAK,
		Roof = { RGB(196, 156, 86), Mt.Sand },
		Trim = ROPE,
		Hay = { RGB(230, 196, 104), Mt.Sand },
	},
	YardShelter2 = { Wood = PLANKS, Roof = { RGB(80, 110, 150), Mt.Slate }, Trim = PAINTED, Sack = SACK, Iron = IRON },
	YardShelter3 = {
		Wood = TOWN_OAK,
		Roof = { RGB(70, 74, 82), Mt.Slate },
		Sack = SACK,
		Stone = { RGB(214, 206, 190), Mt.Slate },
		Brick = { RGB(176, 88, 66), Mt.Brick },
	},
	YardShelter4 = {
		Iron = DARK_STEEL,
		Roof = { RGB(150, 156, 164), Mt.Metal },
		Trim = YELLOW,
		Sack = BLUE,
		Stone = { RGB(150, 158, 170), Mt.Metal },
	},
}
-- the loft hoist's jib in each era's timber (steel in the glasshouse), the tote on the conveyor and the floating one
local JIB: { [number]: Paint } = {
	[2] = { Wood = DARK_OAK, Iron = IRON },
	[3] = { Wood = TOWN_OAK, Iron = IRON },
	[4] = { Wood = STEEL, Iron = DARK_STEEL },
}
local TOTE: Paint = { Box = MARBLE, Trim = GOLD, Goods = GOO }
-- Store life round the house and the yard, never taken away (kit model, x, z, real height, the
-- widest it may be, turn, from which era, lift): barrels and crates waiting beside the dock, a hay
-- store behind the house, shrubs on the yard's front corners, planters flanking the dock's steps.
-- z "back" is the era's strip behind the hall.
local SURROUND: { { any } } = {
	{ "Barrel_Oak", 11.5, -9, 2.6, 2, 0, 1 },
	{ "Barrel_Oak", 13.4, -10.4, 2.6, 2, 0, 1 },
	{ "CrateStack_Wood", -11.8, -9.6, 2.9, 2.6, 0, 1 },
	{ "HayBales_Stack", 6, "back", 3.2, 4.2, 0, 1 },
	{ "FlowerShrub", 19, -16, 2.2, 3, 0, 1 },
	{ "FlowerShrub", -19, -16, 2.2, 3, 0, 1 },
	{ "Wheelbarrow", 11.5, "back", 2.2, 3, 60, 2 },
	{ "BarrelRack", 16.5, "back", 3.4, 4.5, 0, 3 },
	{ "PlasticCrates", 21, "back", 3.2, 3, 0, 4 },
	{ "Planter", 6.5, -12, 1.6, 2.8, 0, 5 },
	{ "Planter", -6.5, -12, 1.6, 2.8, 0, 5 },
	-- the front of the service yard is not left bare (the owner, 2026-10-28): goods waiting to ship
	-- before the container from the steel era (a small store hut joins them on slime tech)
	{ "CrateStack_Wood", -24, -9, 2.9, 2.6, 0, 4 },
	{ "SackPallet", -28.5, -9, 3, 3, 0, 4 },
	{ "PlasticCrates", -36, 4, 3.2, 3, 0, 4 },
}
-- the old kit models that stand in while an owned Meshy piece's meshes have not loaded (the village props review,
-- 2026-11-18: these generated props swapped for the Meshy pieces of the same job)
local STAND_IN: { [string]: string } = {
	Barrel_Oak = "WoodBarrel",
	CrateStack_Wood = "CrateStack",
	HayBales_Stack = "HayBale",
	PropPlanterRiveted = "FlowerBedWood",
	PropPlanterStone = "FlowerBedBrick",
	PropPlanterCrown = "FlowerBedSteel2",
	PropPlanterRoyal = "FlowerBedMarble",
	PropLampStone = "IronStreetLamp",
	PropLampTech = "ModernLampPost",
	PropLampRoyal = "GoldenLampPost",
}
-- the area's own pad (its Floor, raised 0.4); everything round it stands on the yard's paving (`yardAround`)
local PAD_X, PAD_Z = 16.8, 12

local function kit(name: string): Instance?
	local direct = ServerStorage:FindFirstChild(name)
	if direct then
		return direct
	end
	local bundle = ServerStorage:FindFirstChild("Kit")
	return bundle and bundle:FindFirstChild(name)
end

local function part(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	colour: Color3,
	material: Enum.Material?
): BasePart
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = colour
	p.Anchored = true
	PondStages.studLook(p, material)
	p.CastShadow = size.Magnitude > 4
	p.Parent = parent
	return p
end

local function wedge(parent: Instance, name: string, size: Vector3, cf: CFrame, colour: Color3, material: Enum.Material)
	local w = Instance.new("WedgePart")
	w.Name = name
	w.Size = size
	w.CFrame = cf
	w.Color = colour
	w.Anchored = true
	PondStages.studLook(w, material)
	w.Parent = parent
end

-- The yard's paving carried round the whole house (the owner, 2026-11-23: the yard must take in the whole build, the
-- house and its silos; the Kitchen and the Granary have no fence): one low slab from the pad's front back past all
-- that the layer `m` stands on the ground (a footprint box missed the Kitchen's picnic bench), 2 to spare, a low kerb
-- round it, in the pad's own colours. It lies under the pad, which keeps its raised floor and kerbs, and under the
-- house's own floors, so it shows only where the lawn did. Any tree or bush on it goes.
local function yardAround(m: Model, area: Instance, frame: CFrame)
	local SPARE = 2
	local x0, x1, z1 = math.huge, -math.huge, -math.huge
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 then
			local h = d.Size / 2
			local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
			for _, c in { Vector3.new(1, 1, 1), Vector3.new(1, 1, -1), Vector3.new(1, -1, 1), Vector3.new(-1, 1, 1) } do
				for _, s in { 1, -1 } do
					local q = frame:PointToObjectSpace((d.CFrame * CFrame.new(h * c * s)).Position)
					lo, hi = lo:Min(q), hi:Max(q)
				end
			end
			if lo.Y < 1.5 then
				x0, x1, z1 = math.min(x0, lo.X - SPARE), math.max(x1, hi.X + SPARE), math.max(z1, hi.Z + SPARE)
			end
		end
	end
	local floor: BasePart?, edge: BasePart?, z0 = nil, nil, math.huge
	for _, d in area:GetChildren() do
		if (d.Name == "Floor" or d.Name == "FloorEdge") and d:IsA("BasePart") and d.Transparency < 1 then
			local p, h = frame:PointToObjectSpace(d.Position), d.Size / 2
			x0, x1 = math.min(x0, p.X - h.X), math.max(x1, p.X + h.X)
			z0, z1 = math.min(z0, p.Z - h.Z), math.max(z1, p.Z + h.Z)
			if d.Name == "Floor" then
				floor = d
			else
				edge = d
			end
		end
	end
	if not floor or not edge then
		return
	end
	local TOP, K, KH = 0.12, 0.8, 0.32 -- (the slab's top, the kerb's width and height over the lawn)
	local slab = part(
		m,
		"YardPaving",
		Vector3.new(x1 - x0, 0.2, z1 - z0),
		frame * CFrame.new((x0 + x1) / 2, TOP - 0.1, (z0 + z1) / 2),
		floor.Color,
		floor.Material
	)
	slab.CastShadow = false
	local kerbColour, kerbMat = edge.Color, edge.Material
	local function kerb(w: number, d: number, x: number, z: number)
		part(m, "YardKerb", Vector3.new(w, KH + 0.1, d), frame * CFrame.new(x, (KH - 0.1) / 2, z), kerbColour, kerbMat)
	end
	kerb(x1 - x0, K, (x0 + x1) / 2, z0 + K / 2)
	kerb(x1 - x0, K, (x0 + x1) / 2, z1 - K / 2)
	for _, x in { x0 + K / 2, x1 - K / 2 } do
		kerb(K, z1 - z0 - 2 * K, x, (z0 + z1) / 2)
	end
	for _, d in (area.Parent or area):GetDescendants() do
		if d:IsA("Model") and d.Parent and d.Parent.Name == "Nature" then
			local p = frame:PointToObjectSpace(d:GetPivot().Position)
			if p.X > x0 - 1 and p.X < x1 + 1 and p.Z > z0 - 1 and p.Z < z1 + 1 then
				d.Parent = nil
			end
		end
	end
end

local function place(
	parent: Instance,
	frame: CFrame,
	key: string,
	x: number,
	z: number,
	height: number,
	foot: number,
	lift: number?,
	sideways: boolean? -- in a narrow slot: its longer side runs front to back, `foot` caps the other
): Model?
	local src: Instance? = nil
	-- (WildKit and NatureKit are the world's own scenery models, so a prop that wants the tree the valley already grows
	-- asks for it by the scatter's own name; no name of theirs is also a library name)
	for _, name in { "PropKit", "OwnerKit", "WildKit", "NatureKit" } do
		local k = kit(name)
		if not src and k then
			src = k:FindFirstChild(key)
		end
	end
	-- (then the props from the free library, which load from Roblox the first time)
	src = src or LibraryKit.find(key)
	if not src or not src:IsA("Model") then
		return nil
	end
	local m = src:Clone() :: Model
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			if d:IsA("MeshPart") then
				d.DoubleSided = true
			end
		end
	end
	local _, s0 = m:GetBoundingBox()
	-- its real height; narrower only if it would not fit its slot
	local across = if sideways then math.min(s0.X, s0.Z) else math.max(s0.X, s0.Z)
	m:ScaleTo(m:GetScale() * math.min(height / s0.Y, foot / across))
	-- square to the area (the kit model's front, -Z, to the area's front); sideways: its long side
	-- along the area's depth
	local turn = if sideways and s0.X > s0.Z then CFrame.Angles(0, math.pi / 2, 0) else CFrame.identity
	m:PivotTo(CFrame.new(m:GetPivot().Position) * frame.Rotation * turn)
	local box, size = m:GetBoundingBox()
	local target = (frame * CFrame.new(x, (lift or 0) + size.Y / 2, z)).Position -- (lift: something that hovers)
	m:PivotTo(m:GetPivot() + (target - box.Position))
	m.Name = key
	m.Parent = parent
	return m
end

-- What a level holds: storeys, canopy, rooftop, each prop slot's era (0: none), each building part's
-- tier (walls, roof, openings, frame, yard).
function PantryStages.state(level: number): (number, boolean, boolean, { number }, { number })
	local era = math.clamp(math.ceil(level / 10), 1, 5)
	local s = level - (era - 1) * 10
	local storeys = 1 + (if level >= 11 then 1 else 0) + (if level >= 31 then 1 else 0)
	local props = {}
	for j = 1, 4 do
		props[j] = if s >= j + 1 then era else era - 1
	end
	local tiers = {}
	for k = 1, 5 do
		tiers[k] = if s >= k + 5 then era + 1 else era
	end
	return storeys, level >= 21, level >= 41, props, tiers
end

function PantryStages.tierName(level: number): string
	local _, _, _, _, tiers = PantryStages.state(level)
	return TIERS[tiers[1]].name
end

-- The pantry's layer for one level (the house, its props) in the area's `frame` (y = ground's top).
-- `area` is the pantry model: its yard floor takes the yard tier, its old kit shed is hidden.
function PantryStages.build(area: Instance, frame: CFrame, level: number): Model
	local _, _, _, props, tiers = PantryStages.state(level)
	local tw, tr, to, tf, ty = TIERS[tiers[1]], TIERS[tiers[2]], TIERS[tiers[3]], TIERS[tiers[4]], TIERS[tiers[5]]
	-- (ChatGPT's 3rd review: glowing cyan belongs to slime tech; on the steel openings the trim is
	-- plain steel)
	if tiers[3] == 4 then
		to = table.clone(to)
		to.trim = Color3.fromRGB(150, 158, 170)
		to.trimMat = Enum.Material.Metal
	end
	local m = Instance.new("Model")
	m.Name = "AreaStage"
	m:SetAttribute("Level", level)

	-- the yard: the area's own floor and edging take the yard tier
	for _, d in area:GetChildren() do
		-- the old kit shed, barrels and crates: the house and the store props stand in for them
		if (d.Name == "StorageShed" or d.Name == "WoodBarrel" or d.Name == "CrateStack") and d:IsA("Model") then
			d.Parent = nil
		elseif d.Name == "Floor" and d:IsA("BasePart") then
			d.Color = ty.yard
			PondStages.studLook(d, ty.yardMat)
		elseif d.Name == "FloorEdge" and d:IsA("BasePart") then
			d.Color = ty.edge
			PondStages.studLook(d, ty.yardMat)
			-- (only the pad's front edge shows: the house stands over its back and sides at every era, and the
			-- paving round it has its own kerb)
			local open = frame:PointToObjectSpace(d.Position).Z > -PAD_Z + 1
			d.Transparency = if open then 1 else 0
			d.CanCollide = not open
		end
	end

	local at = function(x: number, y: number, z: number): CFrame
		return frame * CFrame.new(x, y, z)
	end
	local iron = Color3.fromRGB(60, 60, 66)
	-- the great granary: the hall, its clock tower, lean-to shed and silos. It is deeper than the pad, and the yard's
	-- paving runs on round all of it (laid last)
	Granary.build(m, frame, level)
	-- a model turned on the spot about its own middle
	local function turn(model: Model?, degrees: number)
		if model and degrees ~= 0 then
			local box = model:GetBoundingBox()
			local centre = CFrame.new(box.Position)
			model:PivotTo(centre * CFrame.Angles(0, math.rad(degrees), 0) * centre:ToObjectSpace(model:GetPivot()))
		end
	end
	-- what stands on the pad stands on its top, 0.4 above the lawn; the paving round it is 0.12
	local function floorAt(x: number, z: number): number
		return if math.abs(x) <= PAD_X and math.abs(z) <= PAD_Z then 0.4 else 0.12
	end
	-- a model's middle and size along the area's own axes (GetBoundingBox answers in the model's axes,
	-- which a turned model no longer shares)
	local function extents(model: Model): (Vector3, Vector3)
		local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
		for _, d in model:GetDescendants() do
			if d:IsA("BasePart") then
				local h = d.Size / 2
				for _, c in
					{ Vector3.new(1, 1, 1), Vector3.new(1, 1, -1), Vector3.new(1, -1, 1), Vector3.new(-1, 1, 1) }
				do
					for _, sgn in { 1, -1 } do
						local q = frame:PointToObjectSpace((d.CFrame * CFrame.new(h * c * sgn)).Position)
						lo, hi = lo:Min(q), hi:Max(q)
					end
				end
			end
		end
		return (lo + hi) / 2, hi - lo
	end
	-- the store life round the yard
	local nowEra = math.clamp(math.ceil(level / 10), 1, 5)
	for _, s in SURROUND do
		if nowEra >= s[7] then
			local sx, sz = s[2], if s[3] == "back" then BACK[nowEra] else s[3]
			local lift = (s[8] or 0) + floorAt(sx, sz)
			local model = place(m, frame, s[1], sx, sz, s[4], s[5], lift)
				or (STAND_IN[s[1]] and place(m, frame, STAND_IN[s[1]], sx, sz, s[4], s[5], lift))
			turn(model, s[6])
		end
	end
	-- the last era's small store hut at the front of the service yard (the owner, 2026-10-28: the front stood bare),
	-- its door turned to the yard so the container's room stays clear: from Blender (marble ashlar, gold pilasters,
	-- a royal tiled hip roof, a roll-up door), the yard's wall lantern beside the door; parts while its meshes wait
	if nowEra >= 5 then
		local hx, hz, hw, hd, hh = 0, 0, 7, 4, 6.6 -- (a door a player walks through, 5.5 high)
		local hutX, hutZ = HUT.X, HUT.Z
		local FLOOR = floorAt(hutX, hutZ)
		local hut = frame * CFrame.new(hutX, 0, hutZ) * CFrame.Angles(0, -math.pi / 2, 0) -- its -z: +x
		local function h(x: number, y: number, z: number): CFrame
			return hut * CFrame.new(x, y, z)
		end
		local hf = hz - hd / 2 -- its front face
		local worn = YardKit.prop(m, "StoreHutRoyal", {
			{ "Marble", Color3.fromRGB(255, 236, 222), Enum.Material.Marble },
			{ "Gold", Color3.fromRGB(232, 168, 44), Enum.Material.Metal },
			{ "Roof", tr.roof, tr.roofMat },
			{ "Door", Color3.fromRGB(70, 74, 86), Enum.Material.Metal },
		}, h(hx, FLOOR, hz), SHELTER[5])
		if worn then
			-- (meshes do not collide: one unseen box stands for the walls)
			local k = SHELTER[5]
			part(worn, "HutCollide", Vector3.new(hw, hh, hd) * k, h(hx, FLOOR + hh * k / 2, hz), tw.walls).Transparency =
				1
		else
			local s = Instance.new("Model")
			s.Name = "StoreHut"
			s.Parent = m
			part(s, "HutBase", Vector3.new(hw + 0.3, 0.4, hd + 0.3), h(hx, FLOOR + 0.2, hz), tf.base, tf.baseMat)
			part(s, "HutWalls", Vector3.new(hw, hh, hd), h(hx, FLOOR + hh / 2, hz), tw.walls, tw.wallMat)
			part(
				s,
				"HutFascia",
				Vector3.new(hw + 0.9, 0.3, hd + 0.9),
				h(hx, FLOOR + hh + 0.15, hz),
				to.trim,
				to.trimMat
			)
			part(s, "HutRoof", Vector3.new(hw + 0.8, 0.4, hd + 0.8), h(hx, FLOOR + hh + 0.5, hz), tr.roof, tr.roofMat)
			part(
				s,
				"HutDoorDark",
				Vector3.new(3.2, 5.5, 0.1),
				h(hx, FLOOR + 2.75, hf - 0.03),
				Color3.fromRGB(42, 34, 30)
			)
			for k = 0, 9 do
				part(
					s,
					"HutShutter",
					Vector3.new(3, 0.14, 0.08),
					h(hx, FLOOR + 0.5 + k * 0.5, hf - 0.1),
					to.trim,
					to.trimMat
				)
			end
			for _, sx in { -1, 1 } do
				part(
					s,
					"HutJamb",
					Vector3.new(0.35, 5.8, 0.35),
					h(hx + sx * 1.78, FLOOR + 2.9, hf - 0.12),
					tf.frame,
					tf.frameMat
				)
			end
			part(s, "HutHeader", Vector3.new(3.9, 0.4, 0.4), h(hx, FLOOR + 5.8, hf - 0.14), tf.frame, tf.frameMat)
			part(s, "HutLamp", Vector3.new(0.8, 0.3, 0.3), h(hx, FLOOR + 6.25, hf - 0.2), to.glass, Enum.Material.Neon).CastShadow =
				false
		end
	end
	-- a Blender piece worn at `cf` in its paint (or `paint`), with its invisible block from a step up when it has one
	local function wear(key: string, cf: CFrame, stop: Vector3?, paint: Paint?, scale: number?): Model?
		local list = {}
		for name, c in paint or PAINT[key] do
			table.insert(list, { name, c[1], c[2] })
		end
		local piece = YardKit.prop(m, key, list, cf, scale or 1)
		if piece and stop then
			local block = Instance.new("Part")
			block.Name = "FurnitureStop"
			block.Size = stop - Vector3.new(0, 0.5, 0)
			block.CFrame = cf * CFrame.new(0, 0.5 + block.Size.Y / 2, 0)
			block.Anchored, block.CanCollide, block.Transparency, block.CastShadow = true, true, 1, false
			block.Parent = piece
		end
		return piece
	end
	-- a moving thing, drawn by each player's client (StoreMove): about its pivot, `move` in the area's axes
	local function moves(model: Model, pivot: CFrame, period: number, move: Vector3?, swing: Vector3?)
		model.WorldPivot = pivot
		model:SetAttribute("Period", period)
		if move then
			model:SetAttribute("Move", frame:VectorToWorldSpace(move))
		end
		if swing then
			model:SetAttribute("Swing", swing)
		end
		CollectionService:AddTag(model, "StoreMove")
	end

	-- the hall's inside: this era's bins and hoist at once, then a part every other level (`which`)
	local here = INSIDE[nowEra]
	local step = level - (nowEra - 1) * 10
	local function which(from: number): number
		return if step >= from then nowEra else nowEra - 1
	end
	local function standAt(p: { number }): CFrame
		return at(p[1], here.floor, p[2]) * CFrame.Angles(0, math.rad(p[3]), 0)
	end
	for _, p in here.bins do
		local k = GROW.Bin[nowEra]
		wear(`GranaryBin{nowEra}`, standAt(p), STOP.Bin * k, nil, k)
	end
	for i, p in here.racks do
		local e = which(RACK_AT[i])
		if e > 0 then
			local k = GROW.Rack[e]
			wear(`GranaryRack{e}`, standAt(p), STOP.Rack * k, nil, k)
		end
	end
	local se = which(SCALE_AT)
	if se > 0 then
		local k = GROW.Scale[se]
		wear(`GranaryScale{se}`, standAt(here.scale), STOP.Scale * k, nil, k)
	end
	local ge = which(GOODS_AT)
	if ge > 0 then
		for i, g in INSIDE[ge].goods do
			local s = here.goods[i]
			place(m, frame, g[1], s[2], s[3], g[4], g[5], here.floor)
		end
	end
	if here.hoist then
		-- the jib on the loft's edge, its arm out over the hall; the sack on its rope from the pulley's front, let down
		-- to the floor and hoisted up past the loft's edge
		local h = here.hoist :: { number }
		wear("HoistJib", at(h[1], h[2], h[3]), nil, JIB[nowEra], GROW.Jib)
		local x, z, top, low = h[1], h[3] - 2.06 * GROW.Jib, h[2] + 3.25 * GROW.Jib, here.floor + 2.25
		local sack = wear("HoistSack", at(x, low, z))
		if sack then
			local rope =
				part(sack, "Rope", Vector3.new(0.12, top - low, 0.12), at(x, (top + low) / 2, z), ROPE[1], ROPE[2])
			rope.CanCollide = false
			moves(sack, at(x, low, z), 11, Vector3.new(0, h[2] + 1 - low, 0))
		end
	elseif nowEra == 5 then
		-- the capital's totes need no rope: they float before the loft, bobbing (HoverBob)
		for _, t in HOVER_TOTES do
			local tote =
				wear("StoreTote", at(t[1], here.floor + t[2], t[3]) * CFrame.Angles(0, 0.3 * t[1], 0), nil, TOTE)
			if tote then
				CollectionService:AddTag(tote, "Hover")
			end
		end
	end
	-- the yard's shelter of the era at the service yard's front, open to the yard (+x): a thatched hay shelter, a painted
	-- cart shed, a brick weigh house, a steel loading canopy (the capital's is its store hut, above). Under the hay
	-- shelter's front plate a sack swings on its hook.
	-- They are drawn 7 wide; worn SHELTER times that, a house a player stands under (the owner, 2026-11-24, of the
	-- weigh house at 1x: "sao nó bé thế?").
	if nowEra <= 4 then
		local s = SHELTER[nowEra]
		-- (the steel canopy, the biggest, stands 1.5 further out and 1.5 forward: clear of the steel era's beams and of
		-- the crates behind it)
		local hx = HUT.X - (if nowEra == 4 then 1.5 else 0)
		local hz = HUT.Z - (if nowEra == 4 then 1.5 else 0)
		local hut = frame * CFrame.new(hx, floorAt(hx, hz), hz) * CFrame.Angles(0, -math.pi / 2, 0)
		local shelter =
			wear(`YardShelter{nowEra}`, hut, if nowEra == 3 then Vector3.new(7, 4.8, 4.4) * s else nil, nil, s)
		if shelter and nowEra == 1 then
			local hook = hut * CFrame.new(-1.5 * s, 4.0 * s, -1.95 * s)
			local sack = wear("HoistSack", hook)
			if sack then
				moves(sack, hook, 3.6, nil, Vector3.new(7, 0, 4))
			end
		end
	end

	-- the jib hoist of the painted-timber and the stone eras (the reference sheets draw it at every era): a timber post
	-- on a stone foot, an arm slewed over the hand cart in the loading corner, a sack hanging from the hook, from
	-- Blender (`YardHoist`, drawn 10 high reaching HOIST_REACH, scaled to the era's height). Its post stands that far
	-- from the era's cart, along HOIST_DIR. While its meshes wait it is built from parts, a crate on the hook
	local hoist = SPOT[3][props[3]]
	if props[3] > 0 and hoist[6] == "built" then
		local scale = hoist[4] / 10
		local cart = SPOT[1][props[3]] -- (the cart of the hoist's own era: the hook hangs over its place)
		local ox, oz = cart[1], cart[2]
		local hx0, hz0 = ox + HOIST_DIR.X * HOIST_REACH * scale, oz + HOIST_DIR.Y * HOIST_REACH * scale
		local FLOOR = floorAt(hx0, hz0)
		local base = Vector3.new(hx0, FLOOR, hz0)
		local over = Vector3.new(ox, FLOOR, oz) -- where the cart waits
		local worn = YardKit.prop(m, "YardHoist", {
			{ "Timber", tf.frame, tf.frameMat },
			{ "Iron", iron, Enum.Material.Metal },
			{ "Stone", tf.base, tf.baseMat },
			-- (Fabric reads as a dark knit on these meshes)
			{ "Rope", Color3.fromRGB(226, 196, 140), Enum.Material.SmoothPlastic },
			{ "Sack", Color3.fromRGB(222, 200, 150), Enum.Material.SmoothPlastic },
		}, frame * CFrame.lookAt(base, over), scale)
		if not worn then
			local hm = Instance.new("Model")
			hm.Name = "YardHoist"
			hm.Parent = m
			local dir = (over - base).Unit
			local reach = (over - base).Magnitude
			local jibTop = FLOOR + hoist[4]
			local wood, woodMat = tf.frame, tf.frameMat
			local function beam(name: string, a: Vector3, b: Vector3, w: number)
				part(
					hm,
					name,
					Vector3.new(w, w, (b - a).Magnitude),
					frame * CFrame.lookAt((a + b) / 2, b),
					wood,
					woodMat
				)
			end
			part(hm, "HoistFoot", Vector3.new(1.8, 0.4, 1.8), at(base.X, FLOOR + 0.2, base.Z), tf.base, tf.baseMat)
			part(
				hm,
				"HoistPost",
				Vector3.new(0.9, hoist[4], 0.9),
				at(base.X, FLOOR + hoist[4] / 2, base.Z),
				wood,
				woodMat
			)
			local armTop = Vector3.new(base.X, jibTop - 0.4, base.Z)
			beam("HoistArm", armTop - dir * 0.4, armTop + dir * (reach + 1.2), 0.7)
			beam("HoistBrace", Vector3.new(base.X, jibTop - 3, base.Z), armTop + dir * 2.4, 0.4)
			local hook = Vector3.new(over.X, jibTop - 0.9, over.Z)
			local pulley = part(
				hm,
				"HoistPulley",
				Vector3.new(0.3, 0.7, 0.7),
				at(hook.X, hook.Y, hook.Z),
				iron,
				Enum.Material.Metal
			) :: Part
			pulley.Shape = Enum.PartType.Cylinder
			-- (the crate clears the cart's load)
			local ropeEnd = FLOOR + 6.8 * scale
			local rope = Color3.fromRGB(226, 196, 140)
			part(
				hm,
				"HoistRope",
				Vector3.new(0.12, hook.Y - ropeEnd, 0.12),
				at(hook.X, (hook.Y + ropeEnd) / 2, hook.Z),
				rope,
				Enum.Material.Fabric
			)
			part(
				hm,
				"HoistHook",
				Vector3.new(0.35, 0.5, 0.35),
				at(hook.X, ropeEnd - 0.2, hook.Z),
				iron,
				Enum.Material.Metal
			)
			for _, s in { -1, 1 } do -- the sling down to the crate's corners
				part(
					hm,
					"HoistSling",
					Vector3.new(0.08, 1.1, 0.08),
					at(hook.X + s * 0.45, ropeEnd - 0.85, hook.Z) * CFrame.Angles(0, 0, s * 0.45),
					rope,
					Enum.Material.Fabric
				)
			end
			part(
				hm,
				"HoistCrate",
				Vector3.new(1.6, 1.3, 1.6),
				at(hook.X, ropeEnd - 2.05, hook.Z),
				Color3.fromRGB(196, 140, 80),
				Enum.Material.WoodPlanks
			)
		end
	end
	-- the store props
	local PALLET = 0.35
	for j = 1, 4 do
		local era = props[j]
		if era > 0 and SPOT[j][era][6] ~= "built" then
			local spot = SPOT[j][era]
			local x, z = spot[1], spot[2]
			local onPallet = spot[6] == "pallet"
			local floats = PROPS[j][era] == "HoverCart"
			local lift = floorAt(x, z) + (if onPallet then PALLET elseif floats then 1.3 else 0)
			local model = place(m, frame, PROPS[j][era], x, z, spot[4], spot[5], lift, spot[6] == "side")
			turn(model, spot[3])
			if model and floats then
				-- it bobs on each player's screen (HoverBob), over a soft glow on the paving
				CollectionService:AddTag(model, "Hover")
				local glow = part(
					m,
					"HoverGlow",
					Vector3.new(0.06, 3.6, 3.2),
					at(x, floorAt(x, z) + 0.04, z) * CFrame.Angles(0, 0, math.pi / 2),
					Color3.fromRGB(120, 255, 210),
					Enum.Material.Neon
				) :: Part
				glow.Shape = Enum.PartType.Cylinder
				glow.Transparency = 0.55
				glow.CastShadow = false
			end
			if model and onPallet then
				part(
					m,
					"Pallet",
					Vector3.new(spot[5] * 0.85, PALLET, spot[5] * 0.85),
					at(x, lift - PALLET / 2, z),
					Color3.fromRGB(176, 132, 84),
					Enum.Material.WoodPlanks
				)
			end
			local name = PROPS[j][era]
			if model and name == "GooTank" then
				-- a chunky pipe from the tank's side straight to the hall's side wall, on posts, with a valve block
				-- (ChatGPT's 6th review)
				local p, size = extents(model)
				local py = 1.3
				local pipeCol = Color3.fromRGB(70, 150, 140)
				local x0 = p.X + size.X / 2 - 0.5
				local len = TANK_WALL_X - x0
				-- (the pipe is the tank's own: it joins the tank's model)
				local pipe = part(
					model,
					"GooPipe",
					Vector3.new(len, 0.6, 0.6),
					at(x0 + len / 2, py, p.Z),
					pipeCol,
					Enum.Material.Metal
				) :: Part
				pipe.Shape = Enum.PartType.Cylinder
				for _, t in { 0.3, 0.7 } do
					part(
						model,
						"PipePost",
						Vector3.new(0.4, py, 0.4),
						at(x0 + len * t, py / 2, p.Z),
						tf.base,
						tf.baseMat
					)
				end
				part(
					model,
					"PipeValve",
					Vector3.new(0.8, 0.9, 0.9),
					at(x0 + len * 0.5, py, p.Z),
					Color3.fromRGB(60, 60, 66),
					Enum.Material.Metal
				)
			elseif model and name == "RobotArm" then
				-- it slews to and fro on its base (StoreMove)
				local p, size = extents(model)
				moves(model, at(p.X, p.Y - size.Y / 2, p.Z), 7, nil, Vector3.new(0, 35, 0))
			elseif model and name == "GrainSilo" then
				-- a discharge chute on the side toward the house, a pallet of filled sacks under it
				local p, size = extents(model)
				local sx = p.X + size.X / 2
				local ground = floorAt(sx, p.Z)
				-- (the chute and the sacks under it are the silo's own: they join its model)
				part(model, "SiloHopper", Vector3.new(1, 1, 1.2), at(sx - 0.2, ground + 3.2, p.Z), tf.base, tf.baseMat)
				part(
					model,
					"SiloChute",
					Vector3.new(1.5, 0.45, 0.8),
					at(sx + 0.6, ground + 2.6, p.Z) * CFrame.Angles(0, 0, -0.6),
					tf.base,
					tf.baseMat
				)
				place(model, frame, "SackPallet", sx + 1.8, p.Z, 2.2, 2.4, ground)
			end
		end
	end
	-- the forklift's parking bay, two painted lines along it (it stands across the yard, forks to the dock)
	if props[1] == 4 then
		local fx, fz = SPOT[1][4][1], SPOT[1][4][2]
		for _, s in { -1, 1 } do
			part(
				m,
				"BayLine",
				Vector3.new(7, 0.04, 0.25),
				at(fx, floorAt(fx, fz) + 0.02, fz + s * 2.2),
				Color3.fromRGB(240, 200, 60)
			)
		end
	end
	yardAround(m, area, frame)
	return m
end

-- the builders' helpers, shared with the garden's stages
PantryStages.part = part
PantryStages.wedge = wedge
PantryStages.place = place
PantryStages.yardAround = yardAround
PantryStages.StandIn = STAND_IN
PondStages.kitPlace = place

return PantryStages
