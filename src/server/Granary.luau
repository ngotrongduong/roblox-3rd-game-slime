--!strict
-- The pantry's landmark: the village's great granary with its clock tower (village v2; the owner, 2026-11-16:
-- the buildings taller and bigger, with more fine detail, better finished and built sensibly; then, the same
-- day: as close to the reference picture as parts can come, real textures, hollow inside like a real warehouse,
-- the fourth era a steel-framed glasshouse). One building in five architectures, one an era of ten levels
-- (reference: docs/areas/village-v2/granary-ref-era5.jpg, all five on one sheet):
--   1 hamlet       thatch and plaster on brown beams, a small clock tower, wooden silos
--   2 painted      cream plaster on teal beams, red clay tiles, an arched door, a wing on the left
--   3 town         a stone ground storey under a half-timbered one, a steep front gable, a stone corner tower
--   4 slime tech   a steel-framed glasshouse on a brick foot, a glass-domed tower, glowing goo silos
--   5 capital      white marble and gold, a pediment with a golden slime, blue domes
-- The hall stands x -hw..hw, z 0..d, its gable and its great door to the front (-z). It is HOLLOW: walls a
-- player walks between, the door's leaves stand open, the store is inside (a loft, shelves, sacks, crates).
-- The tower rises from the ridge on two tie beams across the hall (its floor stays clear); a wing joins the left wall
-- (+x) from the second era; an open lean-to shed runs along the right wall (-x) and the silos stand behind it.
-- An era's first level changes the architecture; levels 6-10 of each era add one feature each, and a feature
-- once added stays in every later era (25 in all, listed in `build`).
local Architecture = require(script.Parent.Architecture)
local LibraryKit = require(script.Parent.LibraryKit)

local Granary = {}

local C = Color3.fromRGB
local M = Enum.Material
local IRON = C(60, 60, 66)
local ROPE = C(196, 164, 110) -- (the hamlet's window's lashings)
local DARK = C(42, 34, 30)
local WHITE = C(250, 248, 240)
local PLANK = C(176, 128, 78) -- floors, crates, barrels
local SACK = C(214, 190, 140)
local HAY = C(226, 186, 90)
local BASE = 1.2 -- the hall's stone foot: its floor stands a step above the yard
local FLOOR = 0.4 -- the yard's paving over the lawn
local T = 0.6 -- how thick a wall is
local FRONT = Vector3.new(0, 0, -1)
local LEFT, RIGHT = Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0) -- (as one walks in: +x is the left)
-- the lean-to along the right wall, front to back, and where the wing on the left begins
local LEAN_Z0, LEAN_Z1, LEAN_OUT = 1.6, 10.2, 6.2
local LEAN_SLOPE = 1.6 / LEAN_OUT
local WING_Z0 = 1.6
-- the hamlet's own (era 1, remodelled on its four-side sheet 2026-11-18): the lean-to (z0, z1, how far out, its height
-- at the wall, its slope) and the two silos diagonal at the hall's back-right corner (x, z)
local LEAN_1 = { 4.4, 18.2, 7.6, 7.6, 0.42 }
local SILOS_1 = { { -7.4, 21.8 }, { -13.2, 25.8 } }
local RIVET_1 = Color3.fromRGB(222, 216, 208) -- (the hamlet silo's rivet heads, bright as the sheet's)
-- the village's own (era 2, remodelled on its four-side sheet 2026-11-18): the porch on six posts along the right wall
-- (as LEAN_1) and the two silos on their stilts, side by side behind it (x, z)
local LEAN_2 = { 4.0, 21.4, 7.0, 9.2, 0.47 }
local SILOS_2 = { { -8.6, 26.0 }, { -15.6, 26.0 } }
local SILO_2_TOP = 22.9 -- (GranarySilo2: its rim's top; its drum stands on a deck 12 up)
local ZT_2 = 7.2 -- (the village's tower stands near the front, as all four views draw it)
-- the town's own (era 3, remodelled on its four-side sheet 2026-11-19): the porch on three posts (as LEAN_1), the silos
-- in a row behind the hall (the third from level 26), the tower, the front's steep gable (its apex) and the corner tower
-- at the back left (x, z, radius, top)
local LEAN_3 = { 1.0, 22.0, 8.0, 9.6, 0.42 }
local SILOS_3 = { { -9, 26.4 }, { -15, 26.4 }, { -21, 26.4 } }
local SILO_3_TOP = 22.1 -- (GranarySilo3: its stone rim's top)
local ZT_3 = 10
local GABLE_3_TOP = 20.1
local TURRET_3 = { 13.8, 22, 3.5, 19.5 }
-- the glasshouse's own (era 4, remodelled on its four-side sheet 2026-11-19): the porch on five iron posts (as LEAN_1),
-- the three silos on iron stilts behind the hall (their deck and their drum's top), the tower
local LEAN_4 = { 1.0, 20.0, 7.0, 9.8, 0.40 }
local SILOS_4 = { { -10, 26.8 }, { -16.6, 26.8 }, { -23.2, 26.8 } }
local SILO_4_DECK, SILO_4_TOP = 8, 16
local ZT_4 = 9
-- the capital's own (era 5, remodelled on its four-side sheet 2026-11-19): the porch's arcade on five columns (as
-- LEAN_1), the three silos in their rings of columns behind the hall (their drum's top, their dome), the tower, the
-- second dome on its drum on the right slope (x, z, the drum's top, the dome's radius)
local LEAN_5 = { 1.0, 21.0, 6.6, 9.4, 0.32 }
local SILOS_5 = { { -10, 27 }, { -17, 27 }, { -24, 27 } }
local SILO_5_TOP, SILO_5_CAP = 16, 3.7
local ZT_5 = 6.5
local DOME_5 = { -5.5, 15, 20.8, 3.7 }
-- the shell's parts that an era's Blender body stands for (see THE BODY FROM BLENDER in `raise`)
local function names(list: string, less: string?): { [string]: boolean }
	local set: { [string]: boolean } = {}
	for name in string.gmatch(list, "%a+") do
		set[name] = true
	end
	for name in string.gmatch(less or "", "%a+") do
		set[name] = nil
	end
	return set
end
local SHELL_NAMES = "Plinth Wall Rail Post Brace Roof Gable BargeBoard Ridge TieBeam KingPost Strut WindowFrame "
	.. "WindowGlass WindowBar WindowSill WindowHead WindowHeadGlass Shutter Dock DockStep DoorLeaf DoorBand DoorBrace "
	.. "DoorJamb DoorLintel Tower TowerTie TowerPost TowerLeg TowerString TowerCornice TowerEave LeanRoof LeanPlate "
	.. "LeanBeam LeanPost LeanBrace LeanKnee LeanRafter"
-- (eras 2 to 5: their body also holds the wing, the door's arch, the tower's cap and each era's own structure)
local LATER_NAMES = SHELL_NAMES
	.. " Jetty Quoin PierCap FootCap Pilaster PilasterFoot PilasterHead Entablature EntablatureLine DoorArch DoorImpost "
	.. "OculusRim OculusGlass OculusBar Spire WingPlinth WingWall WingLine WingBand WingEye WingEyeGlass VaultRib VaultFan "
	.. "VaultRidge VaultSill"
local SHELL = names(SHELL_NAMES)
local SHELL_LATER = names(LATER_NAMES)
-- (the glasshouse's walls stay the game's own glass and brick: its body is the frame, the roof and the stone)
local SHELL_GLASS = names(LATER_NAMES, "Wall Gable Tower WingWall")

type WindowOpts = { shutters: Color3?, arch: boolean?, flowers: boolean?, glow: boolean?, through: number? }
type Wing = { out: number, len: number, wallH: number, rise: number }
type Look = {
	hw: number, -- half the hall's width
	d: number, -- its depth
	wallH: number, -- the walls' top
	rise: number, -- the roof over the walls
	over: number, -- the roof's overhang
	doorW: number,
	doorH: number,
	lowerH: number?, -- the ground storey ends here and another wall begins (stone under plaster, brick under glass)
	jet: number, -- how far the upper storey stands out over the lower
	glassWalls: boolean, -- the upper walls are glass in a frame (no windows in them)
	floors: { number }, -- the frame's bands, foot to top
	rows: { { number } }, -- rows of windows: the middle's height, width, height, 1 for a round head
	timber: boolean,
	wing: Wing?, -- the wing on the left: how far out, how long, its walls' top, its roof's rise
	wall: Color3,
	lower: Color3,
	stone: Color3,
	beam: Color3,
	board: Color3,
	surround: Color3,
	roof: Color3,
	roof2: Color3, -- the lean-to's roof
	door: Color3,
	band: Color3,
	frame: Color3,
	glass: Color3,
	glow: boolean,
	shutters: Color3?,
	accent: Color3,
	cloth: Color3,
	gold: Color3,
	tower: number, -- the tower's width
	towerWall: Color3,
	towerRoof: string, -- "pyramid", "glass" or "dome"
	towerCap: Color3,
	spire: number,
	siloR: number,
	siloH: number,
	siloDrum: Color3,
	siloHoop: Color3,
	siloCap: string,
	siloCapColour: Color3,
	goo: Color3?,
	mats: { [string]: Enum.Material }, -- what each colour above is made of (the field's name -> the material)
}

local LOOKS: { Look } = {
	{
		-- (remodelled on the four-side sheet, 2026-11-18: docs/areas/village-v2/granary-remodel.md; wallH is the
		-- thatch's top line over the walls, the door's height its arch's crown)
		hw = 8.5,
		d = 18,
		wallH = 9.4,
		rise = 6.8,
		over = 1.85,
		doorW = 8,
		doorH = 6.1,
		jet = 0,
		glassWalls = false,
		floors = { BASE, 9.4 },
		rows = {}, -- (the owner's windows: see THE OWNER'S WINDOWS in `raise`)
		timber = true,
		-- (the colours measured on the four-side sheet, 2026-11-18: warm plaster, orange-brown timber, warm grey stone)
		wall = C(242, 224, 190),
		lower = C(242, 224, 190),
		stone = C(170, 158, 146),
		beam = C(134, 78, 40),
		board = C(134, 78, 40),
		surround = C(134, 78, 40),
		roof = C(238, 172, 60), -- (golden-orange straw, as the sheet's; paler read green-yellow on sand)
		roof2 = C(238, 172, 60),
		door = C(178, 100, 48),
		band = IRON,
		frame = C(134, 78, 40),
		glass = C(255, 214, 120),
		glow = false,
		shutters = C(120, 150, 96),
		accent = C(214, 172, 74),
		cloth = C(52, 96, 190),
		gold = C(236, 190, 70),
		tower = 5.3,
		towerWall = C(242, 224, 190),
		towerRoof = "pyramid",
		towerCap = C(238, 172, 60),
		spire = 3.1,
		siloR = 2.65,
		siloH = 14.4,
		siloDrum = C(222, 134, 62), -- (the light staves; the dark ones wear the door's colour)
		siloHoop = C(146, 130, 122), -- (the sheet's warm grey iron: black hoops read as holes, cool grey as navy)
		siloCap = "cone",
		siloCapColour = C(214, 172, 74),
		mats = {
			wall = M.Plaster,
			stone = M.Cobblestone,
			beam = M.Wood,
			roof = M.Sand, -- (thatch: the one roof Studio has no material for; sand's ripples read as its layers)
			accent = M.Sand,
			door = M.WoodPlanks,
			gold = M.Foil,
			siloDrum = M.WoodPlanks,
			siloHoop = M.Metal,
		},
	},
	{
		-- (remodelled 2026-11-18 on its four-side sheet: the hall 20 by 21, a two-storey wing under a cross roof, the
		-- owner's Window_Green placed by hand, so no rows)
		hw = 10,
		d = 21,
		wallH = 11.2,
		rise = 10.4,
		over = 1.2,
		doorW = 9.6,
		doorH = 8.6,
		jet = 0,
		glassWalls = false,
		floors = { BASE, 6.4, 11.2 },
		rows = {},
		timber = true,
		wing = { out = 9.5, len = 19, wallH = 16.8, rise = 4.8 },
		-- (the sheet's cream plaster and sage-green timber, 2026-11-18; the caps stay teal, as it draws them)
		wall = C(242, 226, 196),
		lower = C(242, 226, 196),
		stone = C(170, 160, 150),
		beam = C(70, 140, 104),
		board = C(52, 112, 84),
		surround = C(184, 72, 56), -- (the sheet's red brick round the door: jambs, arch, keystone)
		roof = C(198, 70, 58),
		roof2 = C(198, 70, 58),
		door = C(172, 104, 48), -- (the sheet's one wood: the door, the porch, the silos' stilts, the catwalk)
		band = IRON,
		frame = C(62, 128, 94), -- (green window frames, as the sheet draws them)
		glass = C(255, 222, 140),
		glow = false,
		shutters = C(56, 146, 146),
		accent = C(52, 150, 150),
		cloth = C(52, 96, 190),
		gold = C(236, 190, 70),
		tower = 7.3,
		towerWall = C(242, 226, 196),
		towerRoof = "pyramid",
		towerCap = C(52, 150, 150),
		spire = 4.6,
		siloR = 3.45,
		siloH = 21.4,
		siloDrum = C(240, 186, 108), -- (golden staves in Wood, as the sheet's silos: in WoodPlanks they read grey-brown)
		siloHoop = C(146, 130, 122), -- (warm grey iron, as the hamlet's: a dark one reads navy in Metal)
		siloCap = "cone",
		siloCapColour = C(52, 150, 150),
		mats = {
			wall = M.Plaster,
			stone = M.Cobblestone,
			beam = M.Wood,
			board = M.Wood,
			-- (era 2's tiles are modelled one by one, TILE in landmark_bodies.py: smooth, as the Kitchen's, so every
			-- house of the era wears one roof; ClayRoofTiles drew a second, smaller tile pattern over them. The owner,
			-- 2026-11-19: "textture và cấu trúc của mái nhà cần phải đồng bộ")
			roof = M.SmoothPlastic,
			accent = M.ClayRoofTiles,
			door = M.WoodPlanks,
			gold = M.Foil,
			siloDrum = M.Wood,
			siloHoop = M.Metal,
		},
	},
	{
		-- (remodelled 2026-11-19 on its four-side sheet: the hall 22 by 23, stone to 9.6 under a timbered storey, the
		-- front hipped round a steep gable, a stone wing under a cross roof; the owner's Window_StoneArch placed by hand)
		hw = 11,
		d = 23,
		wallH = 13.8,
		rise = 6.6,
		over = 1,
		doorW = 7.4,
		doorH = 6.2,
		lowerH = 9.6,
		jet = 0,
		glassWalls = false,
		floors = { 9.6, 13.8 },
		rows = {},
		timber = true,
		wing = { out = 6.5, len = 12.4, wallH = 7.8, rise = 5.2 },
		-- (the sheet's warm grey stone and pink-cream plaster under mid-brown timber, 2026-11-18: its lit timber
		-- measures 155, 90, 45 and its shaded 113, 62, 27; the shaded tone read almost black in the game's light)
		wall = C(236, 216, 198),
		lower = C(190, 172, 160),
		stone = C(150, 134, 124),
		beam = C(140, 82, 42),
		board = C(140, 82, 42),
		surround = C(222, 208, 196),
		roof = C(198, 70, 58), -- (the one tile of the village: the same red and smooth plastic as every house's era 2)
		roof2 = C(198, 70, 58),
		door = C(104, 66, 44),
		band = IRON,
		frame = C(140, 82, 42),
		glass = C(255, 222, 140),
		glow = false,
		accent = C(190, 62, 50),
		cloth = C(52, 96, 190),
		gold = C(236, 190, 70),
		tower = 6.2,
		towerWall = C(198, 180, 166),
		towerRoof = "pyramid",
		towerCap = C(198, 70, 58),
		spire = 3.8,
		siloR = 2.85,
		siloH = 22.1,
		siloDrum = C(198, 180, 166),
		siloHoop = IRON,
		siloCap = "cone",
		siloCapColour = C(198, 70, 58),
		mats = {
			wall = M.Plaster,
			lower = M.Limestone, -- (the body's blocks are its own shapes: a brick texture over them drew joints twice)
			stone = M.Cobblestone,
			beam = M.Wood,
			surround = M.Limestone,
			roof = M.SmoothPlastic,
			door = M.WoodPlanks,
			gold = M.Foil,
			towerWall = M.Limestone,
			siloDrum = M.Limestone,
			siloHoop = M.Metal,
		},
	},
	{
		hw = 12,
		d = 22,
		wallH = 13.6,
		rise = 7.4,
		over = 1,
		doorW = 10.8,
		doorH = 8.6,
		lowerH = 10.4,
		jet = 0,
		glassWalls = true,
		floors = { 10.4, 13.6 },
		rows = {},
		timber = true,
		wing = { out = 9.5, len = 15, wallH = 8.8, rise = 4.6 },
		-- (the owner, 2026-11-16: "the fourth era is a steel-framed glasshouse": glass in a dark steel frame on a
		-- brick foot, brick piers at the door and the corners, as the reference has it. Measured on the four-side
		-- sheet, 2026-11-18: grey iron, not navy; mint-teal glass; a light stone foot; the brick storey's windows lit
		-- warm, the slate a brighter blue)
		wall = C(126, 226, 208),
		lower = C(198, 112, 74),
		stone = C(150, 146, 140),
		beam = C(66, 72, 80),
		board = C(66, 72, 80),
		surround = C(66, 72, 80),
		roof = C(66, 108, 186), -- (blue slate over the glass, as the reference has it)
		roof2 = C(66, 108, 186),
		door = C(150, 94, 54),
		band = C(224, 170, 70), -- (the rivet heads, GranaryBody4_Band: gold on the steel frame, the owner, 2026-11-23)
		frame = C(66, 72, 80),
		glass = C(255, 212, 120),
		glow = true,
		accent = C(196, 112, 66),
		cloth = C(40, 80, 160),
		gold = C(224, 170, 70),
		tower = 9,
		towerWall = C(100, 210, 192),
		towerRoof = "glass",
		towerCap = C(100, 210, 192),
		spire = 0,
		siloR = 3,
		siloH = 13.5,
		siloDrum = C(190, 240, 200),
		siloHoop = C(66, 72, 80),
		siloCap = "dome",
		siloCapColour = C(48, 84, 140),
		goo = C(96, 232, 70),
		mats = {
			wall = M.Glass,
			lower = M.Brick,
			stone = M.Slate,
			beam = M.Metal,
			roof = M.SmoothPlastic, -- (the slates are modelled: GranaryBody4's SLATE; a shingle texture drew a second, smaller slate over them)
			towerWall = M.Glass,
			door = M.WoodPlanks,
			accent = M.Foil,
			gold = M.Foil,
			siloCapColour = M.Metal,
		},
	},
	{
		hw = 12,
		d = 22,
		wallH = 12.8,
		rise = 6.5,
		over = 1,
		doorW = 10,
		doorH = 8.6,
		jet = 0,
		glassWalls = false,
		floors = {},
		rows = {}, -- (the owner's windows, placed where the sheet has them: see THE WINDOWS)
		timber = false,
		wing = { out = 9, len = 16, wallH = 9.4, rise = 3.2 },
		wall = C(250, 249, 245),
		lower = C(250, 249, 245),
		stone = C(214, 208, 196),
		beam = C(228, 222, 210),
		board = C(236, 192, 76),
		surround = C(236, 192, 76),
		roof = C(44, 84, 170),
		roof2 = C(44, 84, 170),
		door = C(52, 90, 166),
		band = C(236, 192, 76),
		frame = C(236, 192, 76),
		glass = C(255, 214, 120), -- (lit warm, as the sheet's windows: cold blue panes read as holes in the marble)
		glow = true,
		accent = C(40, 80, 164),
		cloth = C(40, 70, 160),
		gold = C(236, 192, 76),
		tower = 9,
		towerWall = C(250, 249, 245),
		towerRoof = "dome",
		towerCap = C(44, 84, 170), -- (the owner, 2026-11-17: a dome wears its era's roof, colour and tiles)
		spire = 0,
		siloR = 3,
		siloH = 14.5,
		siloDrum = C(246, 204, 96), -- (brushed metal, which darkens it: as bright foil the drums outshone the hall)
		siloHoop = C(250, 249, 245),
		siloCap = "dome",
		siloCapColour = C(44, 84, 170),
		mats = {
			wall = M.Marble,
			stone = M.Marble,
			beam = M.Marble,
			gold = M.Foil,
			roof = M.ClayRoofTiles,
			door = M.WoodPlanks,
			accent = M.Metal,
			siloDrum = M.Metal,
		},
	},
}

-- A level's era (1-5) and how many of the 25 features it has.
function Granary.features(level: number): (number, number)
	local era = math.clamp(math.ceil(level / 10), 1, 5)
	local s = level - (era - 1) * 10
	return era, (era - 1) * 5 + math.max(0, s - 5)
end

-- What Architecture.grow takes as the house (all of it: hall, wing and silos) and the point it grows round.
local SPLIT_Z, PIVOT_X, PIVOT_Z = -100, 0, 0

function Granary.halfWidth(level: number): number
	return LOOKS[(Granary.features(level))].hw
end

-- The ground beside and behind the yard (which ends at x +-16.8 and z 10) that the hall's back, the wing, the
-- silos and the hay store on the left may stand on (x0, x1, z0, z1): scenery there goes.
function Granary.footprint(level: number): (number, number, number, number)
	local era = Granary.features(level)
	local L = LOOKS[era]
	local x0, z1 = -(L.hw + 4 * L.siloR + 4), math.max(L.d, 12.4 + L.siloR * 4.5) + 2
	if era == 1 then
		-- (the lean-to's eave; the back silo)
		x0, z1 = -(L.hw + LEAN_1[3] + 1.4), SILOS_1[2][2] + L.siloR + 1.4
	elseif era == 2 then
		-- (the outer silo's cap)
		x0, z1 = SILOS_2[2][1] - L.siloR - 1.6, SILOS_2[2][2] + L.siloR + 1.6
	elseif era == 3 then
		x0, z1 = SILOS_3[3][1] - L.siloR - 1.6, SILOS_3[3][2] + L.siloR + 1.6
	elseif era == 4 then
		x0, z1 = SILOS_4[3][1] - L.siloR - 1.6, SILOS_4[3][2] + L.siloR + 1.6
	elseif era == 5 then
		x0, z1 = SILOS_5[3][1] - SILO_5_CAP - 1.6, SILOS_5[3][2] + SILO_5_CAP + 1.6
	end
	return Architecture.grownBox("Granary", SPLIT_Z, PIVOT_X, PIVOT_Z, x0, L.hw + 17, 0, z1, era)
end

-- where a wall's bays fall (as Architecture.timber sets its posts), so windows sit between posts
local function bayCentres(len: number): { number }
	local n = math.max(1, math.round(len / 3.2))
	local step = (len - 0.4) / n
	local out = {}
	for i = 1, n do
		out[i] = -len / 2 + 0.2 + (i - 0.5) * step
	end
	return out
end

local function raise(m: Instance, frame: CFrame, level: number)
	local era, f = Granary.features(level)
	local L = LOOKS[era]
	local skins: { [string]: Enum.Material } = {
		[IRON:ToHex()] = M.Metal,
		[PLANK:ToHex()] = M.WoodPlanks,
		[SACK:ToHex()] = M.Fabric,
		[HAY:ToHex()] = M.Sand,
	}
	for field, material in L.mats do
		skins[((L :: any)[field] :: Color3):ToHex()] = material
	end
	local b = Architecture.new(m, frame, skins, if L.glassWalls then 0.2 else nil)
	local hw, d, wallH, dw = L.hw, L.d, L.wallH, L.doorW
	local lowerTop = L.lowerH or wallH
	local jet = L.jet
	local half = hw + jet -- half the roof's span
	local pitch = L.rise / half
	local ridge = wallH + L.rise
	local doorTop = BASE + L.doorH
	local arched = era >= 2
	-- the great door is nearly half the front, as the reference has it; its arch is a low half-ellipse in three
	-- straight cuts a side (it must lie whole inside one storey of the wall)
	local R = if arched then dw * 0.36 else 0 -- the arch's rise
	local spring = doorTop - R
	local function archAt(k: number, grow: number): (number, number) -- its point `k` (0 the jamb, 3 the crown)
		local t = math.rad(k * 30)
		return (dw / 2 + grow) * math.cos(t), spring + (R + grow) * math.sin(t)
	end
	local W = L.wing
	local wz1 = WING_Z0 + (if W then W.len else 0)
	local wingRidge = if W then W.wallH + W.rise else 0
	local function roofY(u: number): number -- the roof's height `u` from the ridge line
		return ridge - pitch * math.abs(u)
	end
	local tips: { Vector3 } = {} -- the tops of turrets and silos (beacons, flags)
	local glowMat = if L.glow then M.Neon else nil
	local leanZ0, leanZ1, leanOut, leanSlope = LEAN_Z0, LEAN_Z1, LEAN_OUT, LEAN_SLOPE
	if era == 1 then
		leanZ0, leanZ1, leanOut, leanSlope = LEAN_1[1], LEAN_1[2], LEAN_1[3], LEAN_1[5]
	elseif era == 2 then
		leanZ0, leanZ1, leanOut, leanSlope = LEAN_2[1], LEAN_2[2], LEAN_2[3], LEAN_2[5]
	elseif era == 3 then
		leanZ0, leanZ1, leanOut, leanSlope = LEAN_3[1], LEAN_3[2], LEAN_3[3], LEAN_3[5]
	elseif era == 4 then
		leanZ0, leanZ1, leanOut, leanSlope = LEAN_4[1], LEAN_4[2], LEAN_4[3], LEAN_4[5]
	elseif era == 5 then
		leanZ0, leanZ1, leanOut, leanSlope = LEAN_5[1], LEAN_5[2], LEAN_5[3], LEAN_5[5]
	end

	-- a wall or a floor from corner to corner
	local function slab(
		name: string,
		x0: number,
		x1: number,
		y0: number,
		y1: number,
		z0: number,
		z1: number,
		colour: Color3
	)
		if x1 - x0 > 0.05 and y1 - y0 > 0.05 and z1 - z0 > 0.05 then
			b.box(name, x1 - x0, y1 - y0, z1 - z0, b.at((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), colour)
		end
	end
	-- the hall's storeys: foot, top, colour, how far out it stands
	local storeys: { { any } } = { { BASE, lowerTop, L.lower, 0 } }
	if L.lowerH then
		local upper: { any } = { lowerTop, wallH, L.wall, jet }
		table.insert(storeys, upper)
	end

	-- A statue of a slime: the game's own body (ClientKit.SlimeBody, in the living slimes' glossy skin, tinted gold)
	-- with the owner's own face pictures standing on its skin, as SlimeFace does for the living ones. `cf` at its
	-- foot, looking along -Z; `r` is half its width. Returns its height (the tip is thin: a crown sits at 0.8 of it).
	local function slime(cf: CFrame, r: number, colour: Color3?, material: Enum.Material?): number
		return b.slime(cf, r, colour or L.gold, material)
	end
	local function crown(cf: CFrame, r: number)
		b.cyl("Crown", r, r * 0.5, cf * CFrame.new(0, r * 0.25, 0), L.gold, nil, false)
		for k = 0, 5 do
			b.trim(
				"CrownPoint",
				r * 0.3,
				r * 0.7,
				r * 0.2,
				cf * CFrame.Angles(0, k * math.pi / 3, 0) * CFrame.new(0, r * 0.75, -r * 0.88),
				L.gold
			)
		end
	end
	-- THE BLENDER PIECES (docs/areas/village-v2/hard-pieces.md): the shapes parts cannot reach, as meshes of the library
	-- kit, each scaled from its drawing of one stud. `piece` is nil while a mesh is not there (not uploaded yet, or it
	-- did not load): the caller then builds its stand-in from parts.
	local function piece(
		name: string,
		cf: CFrame,
		sx: number,
		sy: number,
		sz: number,
		colour: Color3,
		material: Enum.Material?
	): BasePart?
		local src = LibraryKit.find(name)
		return if src then b.mesh(src, cf, Vector3.new(sx, sy, sz), colour, material) else nil
	end
	-- OUR WINDOWS take the place of his five (the owner, 2026-11-19: "thay cho toàn bộ những khung cửa sổ cũ tôi đưa cho
	-- bạn bằng khung bạn dựng đi"; tools/blender/window_framed.py), at his window's place and scale: ours, its surround
	-- and its rope or gold, painted the era's colours
	local function ours(name: string): (string?, Color3?, Color3?)
		if name == "Window_Log" then
			return "Window_Lashed", L.beam, ROPE
		elseif name == "Window_Green" then
			return "Window_Painted", L.frame, L.gold
		elseif name == "Window_StoneArch" then
			return "Window_Arch", L.stone, L.gold
		elseif name == "Window_Iron" then
			return "Window_Riveted", L.beam, L.gold
		elseif name == "Window_Marble" then
			return "Window_Palace", L.stone, L.gold
		end
		return nil, nil, nil
	end
	-- THE OWNER'S MESHY PIECES wear their own picture: unpainted, stretched from their size in Config.LibraryKit (his
	-- windows: ours instead, his while ours is not there)
	local function painted(name: string, cf: CFrame, sx: number, sy: number?, sz: number?): BasePart?
		local y, z = sy or sx, sz or sx
		local own, surround, trim = ours(name)
		if own and surround and trim then
			local window = piece(own, cf, sx, y, z, L.board)
			if window then
				piece(own .. "_Frame", cf, sx, y, z, surround)
				piece(own .. "_Trim", cf, sx, y, z, trim, if trim == ROPE then M.SmoothPlastic else nil)
				return window
			end
		end
		return piece(name, cf, sx, y, z, Color3.new(1, 1, 1), M.SmoothPlastic)
	end
	-- the crowned golden slime, `r` half its width, its foot at `cf`: the owner's statue on its plinth, and until it
	-- comes the game's own slime (under a crown of parts `crownR` round)
	local function statue(cf: CFrame, r: number, crownR: number?)
		if not painted("SlimeStatue_Gold", cf, r) then
			local tall = slime(cf, r)
			if crownR then
				crown(cf * CFrame.new(0, tall * 0.8, 0), crownR)
			end
		end
	end
	-- a tiled cone roof `r` round at the eave and `rise` high, the middle of its foot at `cf`: its height, finial and all
	local function coneRoof(cf: CFrame, r: number, rise: number, colour: Color3): number?
		if not piece("ConeRoof_Tiles", cf, r, rise / 1.3, r, colour) then
			return nil
		end
		local s = r * 1.3
		piece("ConeRoof_Finial", cf * CFrame.new(0, rise - 0.04 * s, 0), s, s, s, L.gold)
		return rise + 0.2 * s
	end
	-- a dome of panes in a ribbed frame, `r` round: its height
	local function ribDome(cf: CFrame, r: number, panes: Color3): number?
		if not piece("GlassDome_Frame", cf, r, r, r, L.beam) then
			return nil
		end
		piece("GlassDome_Glass", cf, r, r, r, panes)
		piece("GlassDome_Finial", cf * CFrame.new(0, 0.99 * r, 0), r, r, r, L.gold)
		return 1.36 * r
	end
	-- the capital's dome, `r` round: a shell under golden ribs, a lantern (its cap 1.53-1.68 up) and a finial: its height
	local function royalDome(cf: CFrame, r: number, shell: Color3): number?
		if not piece("RoyalDome_Gold", cf, r, r, r, L.gold) then
			return nil
		end
		piece("RoyalDome_Shell", cf, r, r, r, shell)
		return 1.95 * r
	end
	-- a band round the outside of the hall's walls
	local function girdle(name: string, y: number, h: number, off: number, proud: number, colour: Color3)
		local X, z0, z1 = hw + off, -off, d + off
		b.trim(name, X * 2 + proud * 2, h, proud, b.at(0, y, z0 - proud / 2), colour)
		b.trim(name, X * 2 + proud * 2, h, proud, b.at(0, y, z1 + proud / 2), colour)
		b.trim(name, proud, h, z1 - z0, b.at(X + proud / 2, y, (z0 + z1) / 2), colour)
		b.trim(name, proud, h, z1 - z0, b.at(-X - proud / 2, y, (z0 + z1) / 2), colour)
	end

	-- THE BODY FROM BLENDER (the owner, 2026-11-17: "dựng lại tất cả các công trình bằng blender", "cánh cửa chính mở
	-- nhé, và có thể đi vào bên trong nhà"): tools/blender/landmark_bodies.py models an era's whole shell on this
	-- module's own numbers, hollow, its door open, one mesh a material. Where an era's model has come, the shell below
	-- is still built but as a ghost (Architecture's `b.ghost`): its solid parts are the collision inside the model,
	-- its trim is left out. Everything a level switches on stays as it is.
	local body = "GranaryBody" .. era
	local bodied = LibraryKit.find(body .. "_Stone") ~= nil
	local ghosts = if era == 1 then SHELL elseif L.glassWalls then SHELL_GLASS else SHELL_LATER
	local function shell(on: boolean)
		b.ghost(if on and bodied then ghosts else nil)
	end
	if bodied then
		-- (the hamlet's body names its meshes by material; from the village on a mesh is one of the Look's colour
		-- fields, and two fields of one colour share the first one's mesh. A mesh the era has not is skipped.)
		local slots: { { any } } = {
			{ "Stone", L.stone },
			{ "Plaster", L.wall },
			{ "Timber", L.beam },
			{ "Thatch", L.roof },
			{ "Planks", L.door },
			{ "Iron", IRON },
			{ "Pane", L.glass, glowMat },
			{ "Wall", L.wall },
			{ "Lower", L.lower },
			{ "Beam", L.beam },
			{ "Board", L.board },
			{ "Surround", L.surround },
			{ "Frame", L.frame },
			{ "Roof", L.roof },
			{ "Door", L.door },
			{ "Band", L.band, if era == 4 then M.Metal else nil },
			{ "Glass", L.glass, glowMat },
			{ "TowerWall", L.towerWall },
			{ "TowerCap", L.towerCap },
			{ "Gold", L.gold },
		}
		for _, slot in slots do
			piece(body .. "_" .. slot[1], b.at(0, 0, 0), 1, 1, 1, slot[2], slot[3])
		end
	end
	if bodied and era == 1 then
		-- (the model's low rails along the lean-to's open side: nothing walks through them)
		local railZ0, railZ1 = leanZ0 + 0.3, leanZ1 - 0.3
		b.box(
			"LeanRailStop",
			0.3,
			2.2,
			railZ1 - railZ0,
			b.at(-(hw + leanOut - 0.3), FLOOR + 1.1, (railZ0 + railZ1) / 2),
			L.board
		).Transparency =
			1
	end
	shell(true)

	-- THE HALL'S SHELL -----------------------------------------------------------------------------------
	b.box("Plinth", hw * 2 + 0.6, BASE, d + 0.6, b.at(0, BASE / 2, d / 2), L.stone)
	local floorColour = if era <= 3 then PLANK elseif era == 4 then L.stone else L.beam
	b.trim("HallFloor", hw * 2 - T * 2, 0.1, d - T * 2, b.at(0, BASE + 0.05, d / 2), floorColour)
	local holeTop = if W then W.wallH - 0.8 else 0 -- the way through the left wall into the wing
	for _, st in storeys do
		local y0, y1, colour, off = st[1] :: number, st[2] :: number, st[3] :: Color3, st[4] :: number
		local X, z0, z1 = hw + off, -off, d + off
		slab("Wall", -X, X, y0, y1, z1 - T, z1, colour) -- the back
		slab("Wall", -X, -X + T, y0, y1, z0 + T, z1 - T, colour) -- the right
		-- the left, open to the wing
		if W and y0 < holeTop then
			local yb = math.min(y1, holeTop)
			slab("Wall", X - T, X, y0, yb, z0 + T, WING_Z0 + T, colour)
			slab("Wall", X - T, X, y0, yb, wz1 - T, z1 - T, colour)
			slab("Wall", X - T, X, yb, y1, z0 + T, z1 - T, colour)
		else
			slab("Wall", X - T, X, y0, y1, z0 + T, z1 - T, colour)
		end
		-- the front, round the door and its arch
		local lo = math.min(y1, doorTop)
		for _, s in { -1, 1 } do
			slab("Wall", if s > 0 then dw / 2 else -X, if s > 0 then X else -dw / 2, y0, lo, z0, z0 + T, colour)
		end
		slab("Wall", -X, X, math.max(y0, doorTop), y1, z0, z0 + T, colour)
		if arched and y0 <= spring and y1 >= doorTop then
			for k = 0, 2 do
				local px, py = archAt(k, 0)
				local qx, qy = archAt(k + 1, 0)
				for _, s in { -1, 1 } do
					slab("Wall", if s > 0 then qx else -px, if s > 0 then px else -qx, qy, doorTop, z0, z0 + T, colour)
					-- (a wedge turned over: its square corner up and out, its slope one cut of the arch)
					b.wedge(
						"Wall",
						T,
						qy - py,
						px - qx,
						frame
							* CFrame.fromMatrix(
								Vector3.new(s * (px + qx) / 2, (py + qy) / 2, z0 + T / 2),
								Vector3.new(0, 0, s),
								Vector3.new(0, -1, 0),
								Vector3.new(s, 0, 0)
							),
						colour
					)
				end
			end
		end
	end
	if L.lowerH and jet > 0 then
		girdle("Jetty", lowerTop, 0.45, jet, 0.15, L.beam)
		-- quoins up the stone storey's front corners
		for _, s in { -1, 1 } do
			for i = 0, 4 do
				local wide = if i % 2 == 0 then 1.3 else 0.9
				b.trim(
					"Quoin",
					wide,
					0.9,
					wide,
					b.at(s * (hw - wide / 2 + 0.12), BASE + 0.7 + i * 1.5, wide / 2 - 0.12),
					L.surround
				)
			end
		end
	end
	if L.glassWalls then
		-- brick piers at the front corners, a stone cap on each and along the brick foot (the body's iron posts
		-- stand there instead)
		local piers: { number } = if bodied then {} else { -1, 1 }
		for _, s in piers do
			b.box("Pier", 1.4, spring - BASE, 1.4, b.at(s * (hw - 0.5), (BASE + spring) / 2, 0.5), L.lower)
			b.trim("PierCap", 1.7, 0.35, 1.7, b.at(s * (hw - 0.5), spring + 0.17, 0.5), L.stone)
		end
		girdle("FootCap", lowerTop, 0.3, 0, 0.2, L.stone)
	end

	-- the frame: bands of timber (steel on the glasshouse) on the sides, and on the front either side of the door
	local inner = dw / 2 + 0.9
	if L.timber then
		for i = 1, #L.floors - 1 do
			local y0, y1 = L.floors[i], L.floors[i + 1]
			local off = if y0 >= lowerTop then jet else 0
			local y, h = (y0 + y1) / 2, y1 - y0
			-- (under the eaves the side walls' top rail stops short: at the walls' full height it stood out of the
			-- roof's slope as a dark line)
			local cut = if i == #L.floors - 1 then 0.45 else 0
			local sy, sh = y - cut / 2, h - cut
			if W and y0 < holeTop then
				-- (no posts across the way into the wing)
				local len = d + off - wz1
				b.timber(b.face(hw + off, sy, wz1 + len / 2, LEFT), len, sh, L.beam)
			else
				b.timber(b.face(hw + off, sy, d / 2, LEFT), d + off * 2, sh, L.beam)
			end
			b.timber(b.face(-hw - off, sy, d / 2, RIGHT), d + off * 2, sh, L.beam)
			b.timber(b.face(0, y, d + off, Vector3.new(0, 0, 1)), (hw + off) * 2, h, L.beam)
			if y0 >= doorTop then
				b.timber(b.face(0, y, -off, FRONT), (hw + off) * 2, h, L.beam)
			else
				local len = hw + off - inner
				for _, s in { -1, 1 } do
					local face = b.face(s * (inner + len / 2), y, -off, FRONT)
					for _, ry in { -h / 2 + 0.2, h / 2 - 0.2 } do
						b.trim("Rail", len, 0.4, 0.3, face * CFrame.new(0, ry, -0.1), L.beam)
					end
					for _, px in { -len / 2 + 0.2, len / 2 - 0.2 } do
						b.trim("Post", 0.4, h, 0.3, face * CFrame.new(px, 0, -0.1), L.beam)
					end
				end
			end
		end
	else
		-- marble: pilasters with golden heads between the bays, a band under the roof
		local function pilaster(face: CFrame)
			local h = wallH - BASE
			b.trim("Pilaster", 0.9, h, 0.35, face * CFrame.new(0, h / 2, -0.12), L.beam)
			b.trim("PilasterFoot", 1.2, 0.5, 0.5, face * CFrame.new(0, 0.25, -0.15), L.beam)
			b.trim("PilasterHead", 1.3, 0.5, 0.55, face * CFrame.new(0, h - 0.25, -0.18), L.gold)
		end
		local n = math.round(d / 3.2)
		for i = 0, n do
			local z = 0.45 + i * (d - 0.9) / n
			if not (W and z > WING_Z0 and z < wz1) then
				pilaster(b.face(hw, BASE, z, LEFT))
			end
			pilaster(b.face(-hw, BASE, z, RIGHT))
		end
		for _, x in { -hw + 0.45, -inner, inner, hw - 0.45 } do
			pilaster(b.face(x, BASE, 0, FRONT))
		end
		girdle("Entablature", wallH - 0.35, 0.7, 0, 0.25, L.beam)
		girdle("EntablatureLine", wallH - 0.75, 0.2, 0, 0.35, L.gold)
	end

	-- the roof, its ridge front to back
	local roofAt = b.at(0, wallH, d / 2) * CFrame.Angles(0, math.pi / 2, 0)
	b.gable(
		roofAt,
		d + jet * 2,
		half * 2,
		L.rise,
		L.over,
		L.roof,
		L.wall,
		L.board,
		nil,
		if era == 1 then 1.1 else nil, -- thatch is thick
		-- (the town's body hips its front round a steep gable: the front ghost wedge would show through the hip)
		if bodied and era == 3 then -1 else nil
	)
	local tw, zT =
		L.tower,
		if era == 2 then ZT_2 elseif era == 3 then ZT_3 elseif era == 4 then ZT_4 elseif era == 5 then ZT_5 else d * 0.55
	if f >= 18 and not (era == 5 and bodied) then -- (the capital's body has its golden ridge and a balustrade along it)
		-- a golden crest along the ridge
		for z = 0.4, d - 0.4, 1.7 do
			if math.abs(z - zT) > tw / 2 + 0.3 then
				b.trim("RidgeCrest", 0.2, 0.8, 0.6, b.at(0, ridge + 0.7, z), L.gold)
			end
		end
	end

	-- THE GABLE FRONT ------------------------------------------------------------------------------------
	local function gf(x: number, y: number): CFrame
		return b.face(x, y, -jet, FRONT)
	end
	b.trim("TieBeam", half * 2 - 0.8, 0.5, 0.35, gf(0, wallH) * CFrame.new(0, 0, -0.12), L.board)
	if L.timber then
		b.trim("KingPost", 0.4, L.rise - 0.9, 0.3, gf(0, wallH + (L.rise - 0.9) / 2) * CFrame.new(0, 0, -0.1), L.beam)
		for _, s in { -1, 1 } do
			b.beam(
				"Strut",
				0.3,
				0.36,
				Vector3.new(s * half * 0.62, wallH + 0.2, -jet - 0.1),
				Vector3.new(0, wallH + L.rise * 0.55, -jet - 0.1),
				L.beam
			)
		end
	end
	local gableY = wallH + L.rise * 0.36
	if era == 2 and W then
		-- (the village's lanterns hang in the hall's side bays: its ivy climbs the wing's outer corner, under the pent)
		painted("Ivy_Corner", b.face(hw + W.out - 2.9, 6.9, WING_Z0, FRONT), 1, 1, 0.4)
	elseif era == 3 and W then
		-- (the town's climbs the stone wing's outer wall by its front corner: the front is all stone and timber)
		painted("Ivy_Corner", b.face(hw + W.out, W.wallH - 2.4, WING_Z0 + 1.9, LEFT), 0.65, 0.65, 0.26)
	elseif era == 1 then
		-- ivy up the front's left corner and along under the eave (the owner's Meshy piece, modelled thick: flattened)
		painted("Ivy_Corner", b.face(half - 2.9, wallH - 3.1, -jet, FRONT), 1, 1, 0.4)
	end
	if era == 5 then
		-- the golden slime of the pediment, on a blue round with a golden rim: the owner's crest behind his statue
		-- (on the body, a little smaller and lower: whole inside its pediment's raking cornices)
		if painted("Crest_Gold", gf(0, wallH + (if bodied then 2.5 else 2.9)), if bodied then 2.6 else 3) then
			statue(b.at(0, wallH + 0.7, -jet - 0.1), 1.6, 0.6)
		else
			b.disc("CrestRim", 3, 0.2, gf(0, wallH + 2.9) * CFrame.new(0, 0, -0.1), L.gold)
			b.disc("CrestField", 2.75, 0.26, gf(0, wallH + 2.9) * CFrame.new(0, 0, -0.1), L.roof)
			statue(b.at(0, wallH + 0.7, -jet - 0.1), 2.2, 0.8)
		end
	elseif era == 4 then
		-- the glowing slime in the glass gable
		slime(b.at(0, wallH + 0.6, -jet + 0.15), 2, L.goo, M.Neon)
	elseif era == 2 then
		-- the owner's window in the gable, between the body's studs
		painted("Window_Green", gf(0, 14.4), 1.3)
	elseif era == 3 and bodied then
		-- (the town's: the front gable's, between its studs, under the collar: a square one in the era's timber, the
		-- owner's choice, 2026-11-19, for a square timber bay; tools/blender/window_framed.py)
		piece("Window_Square", gf(0, 12.75), 1.1, 1.1, 1.1, L.beam)
	elseif era > 1 then
		-- (the hamlet's gable has the body's louvred vent between its queen posts, as its sheet draws it)
		-- an arched window in the gable, as the sheets draw it (2026-11-18; it was a round one; the body's own is the same)
		b.window(
			gf(0, gableY - 0.3),
			2.6 + 0.2 * era,
			1.4,
			L.frame,
			L.glass,
			{ arch = true, glow = L.glow } :: WindowOpts
		)
	end
	local peakY, peakZ = ridge, -jet - L.over
	if bodied and era == 3 then
		peakY, peakZ = GABLE_3_TOP, -0.6 -- (the town's steep front gable, its verge 0.6 out)
	end
	if f >= 8 then
		-- a finial on the gable's peak
		b.rod("GableSpike", 0.1, Vector3.new(0, peakY, peakZ), Vector3.new(0, peakY + 1.8, peakZ), L.gold)
		b.ball("GableFinial", 0.3, b.at(0, peakY + 1.9, peakZ), L.gold)
	end
	if f >= 10 and (era == 2 or era == 3) then
		-- the loft hoist: a jib out of the gable's peak, a sack on its rope
		-- (high under the ridge, the sack hoisted short: it hung across the arched gable window)
		local y, z1 = peakY - (if bodied and era == 3 then 1.6 else 1), peakZ - 1.2
		b.beam("Jib", 0.4, 0.4, Vector3.new(0, y, -jet + 0.6), Vector3.new(0, y, z1), L.beam)
		b.disc("JibPulley", 0.4, 0.25, b.face(0.2, y - 0.45, z1 + 0.4, LEFT), IRON)
		local ropeEnd = y - 0.7
		b.rod("JibRope", 0.06, Vector3.new(0, y - 0.5, z1 + 0.4), Vector3.new(0, ropeEnd, z1 + 0.4), SACK)
		b.ball("JibSack", 0.75, b.at(0, ropeEnd - 0.6, z1 + 0.4), SACK)
		b.cyl("JibSackNeck", 0.25, 0.4, b.at(0, ropeEnd + 0.1, z1 + 0.4), C(190, 160, 110), nil, false)
	end
	if f >= 16 and era == 4 then
		-- the gear over the door
		-- (on the body, above its iron door ring)
		local face, r = b.face(0, doorTop + (if bodied then 2 else 1.3), 0, FRONT), 1.1
		local s = r * 2.5 / 1.994 -- (its teeth as far out as the stand-in's)
		-- (a dark plate behind it: brass teeth on pale glass could not be read)
		b.disc("GearBack", r * 1.35, 0.1, face * CFrame.new(0, 0, -0.05), L.beam)
		if piece("Gear_Wheel", face * CFrame.new(0, 0, -0.35), s, s, 0.8, L.gold) then
			-- (the goo glows between its spokes)
			b.disc("GearEye", r * 0.95, 0.16, face * CFrame.new(0, 0, -0.08), L.glass, M.Neon)
		else
			b.disc("Gear", r, 0.3, face * CFrame.new(0, 0, -0.3), L.gold)
			for k = 0, 7 do
				b.trim(
					"GearTooth",
					r * 0.34,
					r * 0.4,
					0.3,
					face * CFrame.Angles(0, 0, k * math.pi / 4) * CFrame.new(0, r * 1.05, -0.3),
					L.gold
				)
			end
			b.disc("GearEye", r * 0.45, 0.4, face * CFrame.new(0, 0, -0.32), L.glass, M.Neon)
		end
	end

	-- THE GREAT DOOR, its leaves open -----------------------------------------------------------------------
	local function df(x: number, y: number): CFrame
		return b.face(x, y, 0, FRONT)
	end
	local dockHW = dw / 2 + 1.5
	local leafW, leafH = dw / 2 - 0.06, spring - BASE
	-- the capital's leaves open into the hall (its portico stands before the door); the others out onto the dock,
	-- which is as deep as a leaf is wide
	local inward = era == 5
	local dockD = if inward then 3.6 else leafW + 0.6
	b.box("Dock", dockHW * 2, BASE, dockD, b.at(0, BASE / 2, -dockD / 2), L.stone)
	b.box(
		"DockStep",
		dockHW * 2 - 1,
		FLOOR + (BASE - FLOOR) / 2,
		1.2,
		b.at(0, (FLOOR + (BASE - FLOOR) / 2) / 2, -dockD - 0.6),
		L.stone
	)
	for _, s in { -1, 1 } do
		-- (each leaf swung past square, so the whole doorway shows the store inside)
		local swing = math.rad(100)
		local dir = Vector3.new(-s * math.cos(swing), 0, (if inward then 1 else -1) * math.sin(swing))
		local mid = Vector3.new(s * dw / 2, BASE + leafH / 2, if inward then T + 0.2 else -0.2) + dir * (leafW / 2)
		local leaf = frame * CFrame.fromMatrix(mid, dir, Vector3.yAxis)
		b.trim("DoorLeaf", leafW, leafH, 0.3, leaf, L.door)
		for _, t in { 0.22, 0.78 } do
			b.trim(
				"DoorBand",
				leafW - 0.3,
				0.22,
				0.42,
				leaf * CFrame.new(0, leafH * (t - 0.5), 0),
				L.band,
				if era == 4 then M.Neon else nil
			)
		end
		b.beam(
			"DoorBrace",
			0.4,
			0.22,
			(mid - dir * (leafW / 2 - 0.3)) - Vector3.new(0, leafH * 0.28 - 0.1, 0),
			(mid + dir * (leafW / 2 - 0.3)) + Vector3.new(0, leafH * 0.28 - 0.1, 0),
			L.band
		)
		-- the jambs: brick piers on the glasshouse, stone buttresses on the town's hall
		local jw = if L.glassWalls then 1.3 elseif era == 3 or era == 2 then 1.1 else 0.55
		local jh = spring - BASE
		b.trim(
			"DoorJamb",
			jw,
			jh,
			T + 0.5,
			df(s * (dw / 2 + jw / 2), BASE + jh / 2) * CFrame.new(0, 0, T / 2 - 0.15),
			if L.glassWalls then L.lower else L.surround
		)
		if arched then
			-- the arch's ring: a stone along each cut
			local zc = T / 2 - 0.15
			for k = 0, 2 do
				local px, py = archAt(k, 0.25)
				local qx, qy = archAt(k + 1, 0.25)
				b.beam("DoorArch", T + 0.5, 0.6, Vector3.new(s * px, py, zc), Vector3.new(s * qx, qy, zc), L.surround)
			end
			b.trim("DoorImpost", jw + 0.4, 0.35, T + 0.7, b.at(s * (dw / 2 + jw / 2), spring, zc), L.surround)
		end
	end
	-- (the gear sits over the arch in the keystone's place: the gold block hid its lower half)
	local geared = f >= 16 and era == 4
	-- (the village's and the town's bodies have their own, in their rings of brick and stone; the capital's a golden one)
	if arched and not geared and not (bodied and era ~= 4) then
		local key = if era == 3 then L.stone elseif era == 2 then L.surround else L.gold -- (era 2: a brick, not a gold block)
		b.trim("Keystone", 1, 1.3, T + 0.7, b.at(0, doorTop + 0.3, T / 2 - 0.15), key)
	elseif not arched then
		b.trim("DoorLintel", dw + 1.7, 0.6, T + 0.5, b.at(0, doorTop + 0.3, T / 2 - 0.15), L.surround)
	end
	-- (the threshold: the marker the slimes carry to)
	b.trim("Door", dw - 0.2, 0.12, T + 0.2, b.at(0, BASE + 0.06, T / 2), L.surround)

	-- lanterns either side of the door (one of them a real light), banners over them
	local sideX = dw / 2 + (if L.glassWalls then 2.1 else 1.5)
	for _, s in { -1, 1 } do
		-- (the hamlet's: the owner's iron wall lantern high in each side bay, a planter under it from level 9, as its
		-- sheet has them)
		-- (the village's: the same, in the middle of each side bay between its red X panels)
		-- (the town's: between the door's ring of stone and the banner)
		-- (the town's: over the middle of each window, as the window under the bay's post; at 6.7 it hung on the
		-- window's shoulder)
		local lx = if era == 2 then 7.95 elseif era == 3 then 7.6 else 6.3
		local ly = if era == 2 then 8.4 elseif era == 3 then 6.8 else 6
		local hung = era <= 3 and painted("WallLantern_Iron", df(s * lx, ly), 1)
		if hung then
			local pane =
				b.trim("LanternPane", 0.3, 0.45, 0.3, df(s * lx, ly - 0.3) * CFrame.new(0, 0, -1.5), L.glass, M.Neon)
			if s < 0 then
				local light = Instance.new("PointLight")
				light.Color, light.Range, light.Brightness = L.glass, 14, 0.45
				light.Parent = pane
			end
			if f >= 4 then
				painted(
					"FlowerBox_Pink",
					b.at(s * (if era == 2 then 7.8 elseif era == 3 then 7.6 else 7), FLOOR, -1.5),
					0.8
				)
			end
		elseif era == 5 and bodied then
			-- (the capital's: between each pair of its giant columns, under the banner)
			b.lantern(df(s * 9.15, 3.2), L.glass, IRON, s < 0)
		else
			b.lantern(df(s * sideX, BASE + 2.4), L.glass, IRON, s < 0)
		end
		if f >= 6 and era == 2 and W then
			-- (the sheet's two: one on the hall's right corner post, one in the wing's middle bay under its pent roof)
			local at, h = df(-9.6, 11 - 1.3) * CFrame.new(0, 0, -0.3), 2.6
			if s > 0 then
				at, h = b.face(hw + W.out / 2, 9.4 - 1.8, WING_Z0, FRONT), 3.6
			end
			if not painted("Banner_SlimeBlue", at, h / 5) then
				b.banner(at * CFrame.new(0, h / 2, 0), 1.1, h, L.cloth, L.gold)
			end
		elseif f >= 6 and era == 5 and bodied then
			-- (the capital's sheet hangs them between each pair of giant columns)
			local at, h = df(s * 9.15, 7.4) * CFrame.new(0, 0, -0.1), 3
			if not painted("Banner_SlimeBlue", at, h / 5) then
				b.banner(at * CFrame.new(0, h / 2, 0), 1.1, h, L.cloth, L.gold)
			end
		elseif f >= 6 and not (era == 3 and bodied) then
			-- (none on the town's body: its sheet hung them long from under the front's pent, over the ground floor's
			-- windows, and the owner took them out, 2026-11-20: "2 lá cờ che khuất cửa sổ thì bỏ đi")
			local top = math.min(wallH - 0.5, doorTop + 1.4)
			local z = if top > lowerTop then -jet else 0
			-- (short enough to end above the lantern under it)
			local h = math.min(2.6, top - BASE - 4)
			if not painted("Banner_SlimeBlue", b.face(s * (sideX + 0.1), top - h / 2, z, FRONT), h / 5) then
				b.banner(b.face(s * (sideX + 0.1), top, z, FRONT), 1.1, h, L.cloth, L.gold)
			end
		end
	end

	-- THE WINDOWS ----------------------------------------------------------------------------------------
	-- the lean-to roof's height at the wall. Under the thatch's deep eave it would cut through the roof, so there
	-- it carries the thatch on at a flatter pitch from the eave's edge (a catslide)
	local leanHi = math.min(wallH - 0.6, 8.2)
	if era == 1 then
		leanHi = LEAN_1[4]
		-- THE OWNER'S WINDOWS (his Meshy set, 2026-11-18: "dùng chúng thay thế cho toàn bộ hệ thống cửa sổ cho các tòa
		-- nhà"), where the sheet has them: one in each bay of the left wall, one at the right wall's front before the
		-- lean-to, one each side of the back door; the front has none (its rows are empty)
		for _, z in { 3, 9, 15 } do
			painted("Window_Log", b.face(hw, 4.75, z, LEFT), 1)
		end
		painted("Window_Log", b.face(-hw, 4.75, 2.4, RIGHT), 1)
		for _, x in { -4.9, 4.9 } do
			painted("Window_Log", b.face(x, 4.75, d, Vector3.new(0, 0, 1)), 1)
		end
	elseif era == 2 and W then
		leanHi = LEAN_2[4]
		-- the village's (his Window_Green): either side of the back door, three in the back gable, one in each upper
		-- storey of the wing's front and back, two a storey on its outer wall, one in its cross gable (the front gable's
		-- is with the gable). Each fits its bay between the body's posts and rails (item 22: nothing over a timber); the
		-- back gable's small ones under its rafters (the owner, 2026-11-19: the rafters lie under the roof to its end)
		local back = Vector3.new(0, 0, 1)
		local wx, wc = hw + W.out, (WING_Z0 + wz1) / 2
		for _, s in { -1, 1 } do
			painted("Window_Green", b.face(s * 5.6, 4.9, d, back), 0.94)
			painted("Window_Green", b.face(s * 4.3, 12.75, d, back), 0.62)
			painted("Window_Green", b.face(wx, 5.8, wc + s * 2.6, LEFT), 1)
			painted("Window_Green", b.face(wx, 13, wc + s * 2.6, LEFT), 0.9)
		end
		painted("Window_Green", b.face(0, 13.6, d, back), 1.1)
		painted("Window_Green", b.face(hw + W.out / 2, 15, WING_Z0, FRONT), 0.74)
		painted("Window_Green", b.face(hw + W.out / 2, 15, wz1, back), 0.74)
		-- (the cross gable's a round one in the era's timber, the owner's, 2026-11-19: "cho cái cửa sổ hình tròn để nó
		-- đỡ nhàm", the wall under it all square ones; tools/blender/window_framed.py)
		piece("Window_Round", b.face(wx, 18.38, wc, LEFT), 0.55, 0.55, 0.55, L.beam)
	elseif era == 3 and W then
		leanHi = LEAN_3[4]
		-- the town's (his stone arch): one each side of the door in the stone storey (the timbered one's two small ones
		-- went, 2026-11-19: their bays are timber); one each side of the back's door and a round one in the timber over
		-- it, between the two studs under the king post (the owner, 2026-11-19: "bỏ 2 cái cửa sổ nhỏ bên trên và thay
		-- cái ở giữa bằng cửa sổ tròn"); one a storey on the left wall behind the wing; two under the right's wall gable
		-- and one in it; one in each of the wing's walls and its gable (the front gable's is with the gable). The two
		-- gables' are round ones in the era's timber under the body's rafters (the owner's round one in era 2's cross
		-- gable, 2026-11-19: "để nó đỡ nhàm", the walls under them all arches)
		-- Each in the middle of its own stretch of wall (the owner, 2026-11-20: "các cửa sổ bị lệch, phải căn chỉnh
		-- lại"): the front's between the door's ring of stone (5.5) and the quoins (9.75), under the timbered storey's
		-- post at 7.6; the right's in the middle of their bays under the wall gable (posts at z 4, 10, 16; sill 10.4 to
		-- tie 13.25). The back's stay at 5.8, nearer the door than its stretch's middle: further out the first silo's
		-- frame stands before the left one
		local back = Vector3.new(0, 0, 1)
		local wx, wc = hw + W.out, (WING_Z0 + wz1) / 2
		for _, s in { -1, 1 } do
			painted("Window_StoneArch", b.face(s * 7.6, 3.9, 0, FRONT), 0.85)
			painted("Window_StoneArch", b.face(s * 5.8, 4.2, d, back), 0.9)
			painted("Window_StoneArch", b.face(-hw, 11.8, ZT_3 + s * 3, RIGHT), 0.72)
		end
		-- (the bay between the studs is 4.2 square: 10.4 to 14.6 high, so a 3.15 ring sits in its middle)
		piece("Window_Round", b.face(0, 12.5, d, back), 1.05, 1.05, 1.05, L.beam)
		painted("Window_StoneArch", b.face(hw, 4.6, 16.3, LEFT), 0.85)
		painted("Window_StoneArch", b.face(hw, 11.35, 16.3, LEFT), 0.7)
		piece("Window_Round", b.face(-hw, 15.55, ZT_3, RIGHT), 0.65, 0.65, 0.65, L.beam)
		painted("Window_StoneArch", b.face(hw + W.out / 2, 4.6, WING_Z0, FRONT), 0.8)
		painted("Window_StoneArch", b.face(hw + W.out / 2, 4.6, wz1, back), 0.8)
		painted("Window_StoneArch", b.face(wx, 4.4, wc, LEFT), 0.85)
		piece("Window_Round", b.face(wx, 9.75, wc, LEFT), 0.6, 0.6, 0.6, L.beam)
	elseif era == 4 and bodied then
		leanHi = LEAN_4[4]
		-- the glasshouse's (his Window_Iron), in its brick storey: two each side of the back door between the iron
		-- posts, one in the left wall behind the conservatory (above the brick, the walls are the game's glass)
		local back = Vector3.new(0, 0, 1)
		for _, x in { -9.4, -4.95, 4.95, 9.4 } do
			painted("Window_Iron", b.face(x, 5.6, d, back), 1)
		end
		painted("Window_Iron", b.face(hw, 5.4, 19.8, LEFT), 1)
	elseif era == 5 and bodied and W then
		leanHi = LEAN_5[4]
		-- the capital's (his Window_Marble), in the bays between the body's pilasters: six along the right wall under
		-- the arcade, one in the left behind the wing, four across the back and three in its pediment, one in the
		-- middle of the wing's front and back, three along its outer wall, one in the back of the tower (the front has
		-- none: its columns, banners and lanterns)
		local back = Vector3.new(0, 0, 1)
		for i = 1, 6 do
			painted("Window_Marble", b.face(-hw, 5.6, 0.45 + (i - 0.5) * (d - 0.9) / 6, RIGHT), 0.85)
		end
		painted("Window_Marble", b.face(hw, 5.6, 0.45 + 5.5 * (d - 0.9) / 6, LEFT), 0.85)
		for _, x in { -9.4, -5.1, 5.1, 9.4 } do
			painted("Window_Marble", b.face(x, 5.6, d, back), 0.9)
		end
		painted("Window_Marble", b.face(0, 14.9, d, back), 0.9)
		for _, s in { -1, 1 } do
			painted("Window_Marble", b.face(s * 4.4, 13.75, d, back), 0.7)
		end
		painted("Window_Marble", b.face(hw + W.out / 2, 4.8, WING_Z0, FRONT), 0.9)
		painted("Window_Marble", b.face(hw + W.out / 2, 4.8, wz1, back), 0.9)
		for i = 1, 3 do
			painted(
				"Window_Marble",
				b.face(hw + W.out, 4.8, WING_Z0 + 0.45 + (i - 0.5) * (W.len - 0.9) / 4, LEFT),
				0.85
			)
		end
		painted("Window_Marble", b.face(0, ridge + 0.6 + tw * 0.27, zT + tw / 2, back), 0.9)
	end
	for ri, row in L.rows do
		local low = ri == 1 -- (flower boxes and awnings on the ground floor's windows only)
		local y, w, h, round = row[1], row[2], row[3], row[4] == 1
		local up = L.lowerH ~= nil and y > lowerTop
		local off = if up then jet else 0
		local function opts(flowers: boolean): WindowOpts
			return {
				shutters = if round then nil else L.shutters,
				arch = round,
				flowers = flowers,
				glow = L.glow,
				through = T,
			}
		end
		-- the front: one each side of the door, or along the whole storey where it runs over the door
		if y - h / 2 > doorTop + 0.3 then
			local centres = bayCentres((hw + off) * 2)
			for i = 2, #centres - 1 do
				if math.abs(centres[i]) > 2.3 then
					b.window(b.face(centres[i], y, -off, FRONT), w, h, L.frame, L.glass, opts(false))
				end
			end
		else
			local wx = inner + (hw + off - inner) / 2 + 0.25
			for _, s in { -1, 1 } do
				b.window(b.face(s * wx, y, -off, FRONT), w, h, L.frame, L.glass, opts(f >= 4 and low))
				if f >= 9 and low then
					local head = y + h / 2 + (if round then w / 2 + 0.5 else 0.55)
					b.awning(b.face(s * wx, head, -off, FRONT), w + 1.8, 1.5, L.cloth, WHITE)
				end
			end
		end
		-- the sides and the back: between the posts; none behind the lean-to or the wing, none in glass walls
		if not L.glassWalls then
			local centres = bayCentres(d + off * 2)
			local first, last = 2, #centres - 1
			if not L.timber then
				first, last = 1, #centres
			end
			for i = first, last do
				local z = d / 2 + centres[i]
				if not (W and z > WING_Z0 - 1 and z < wz1 + 1 and y - h / 2 < wingRidge + 0.3) then
					b.window(b.face(hw + off, y, z, LEFT), w, h, L.frame, L.glass, opts(false))
				end
				if y - h / 2 > leanHi + 0.4 or z > leanZ1 + 1.4 then
					b.window(b.face(-hw - off, y, z, RIGHT), w, h, L.frame, L.glass, opts(false))
				end
			end
		end
	end

	-- THE CLOCK TOWER, on queen posts over two tie beams that span the hall under the roof ------------------------
	local r = tw * (if era == 1 then 0.3 elseif era == 3 or era == 5 then 0.27 else 0.34)
	-- (stout and low, as the reference has it: the dial sits just over the ridge and the cap right on the dial's
	-- storey; the belfry and the extra storeys of the first build made it a thin spire. The hamlet's four-side sheet:
	-- the cap's foot just over the dial. The town's: X-braced a storey over the ridge, the dial over that)
	local clockY = ridge + (if era == 3 then 1.9 else 0.6) + r
	local shaftTop = clockY + r + (if era == 1 then 0.2 elseif era == 3 then 0.5 else 1)
	local towerFoot = roofY(tw / 2) - 0.8
	b.box("Tower", tw, shaftTop - towerFoot, tw, b.at(0, (towerFoot + shaftTop) / 2, zT), L.towerWall)
	-- (posts down to the floor stood in the doorway's view, so the tower's weight goes to the side walls)
	local tieY = wallH - 0.9
	for _, sz in { -1, 1 } do
		local z = zT + sz * (tw / 2 - 0.3)
		b.beam("TowerTie", 0.6, 0.6, Vector3.new(-(hw - T), tieY, z), Vector3.new(hw - T, tieY, z), L.board)
		for _, sx in { -1, 1 } do
			local x = sx * (tw / 2 - 0.1)
			local pz = zT + sz * (tw / 2 - 0.1)
			b.trim("TowerPost", 0.5, shaftTop - towerFoot, 0.5, b.at(x, (towerFoot + shaftTop) / 2, pz), L.board)
			b.trim(
				"TowerLeg",
				0.6,
				towerFoot - tieY,
				0.6,
				b.at(sx * (tw / 2 - 0.3), (tieY + towerFoot) / 2, z),
				L.board
			)
		end
	end
	local stringY = clockY - r - 0.65
	b.trim("TowerString", tw + 0.5, 0.35, tw + 0.5, b.at(0, stringY, zT), L.board)
	local dial = if era == 4 then C(210, 250, 245) else WHITE
	b.clock(b.face(0, clockY, zT - tw / 2, FRONT), r, L.gold, dial, DARK)
	if f >= 5 then
		-- dials to the sides too
		b.clock(b.face(tw / 2, clockY, zT, LEFT), r, L.gold, dial, DARK)
		b.clock(b.face(-tw / 2, clockY, zT, RIGHT), r, L.gold, dial, DARK)
	end
	if f >= 15 then
		-- a gallery round the tower under the dial
		local gw = tw + 2.2
		local e = gw / 2 - 0.15
		b.trim("Gallery", gw, 0.3, gw, b.at(0, stringY, zT), L.board)
		for _, sx in { -1, 1 } do
			for _, sz in { -1, 1 } do
				b.trim("GalleryPost", 0.25, 1.1, 0.25, b.at(sx * e, stringY + 0.7, zT + sz * e), L.gold)
			end
			b.trim("GalleryRail", 0.15, 0.15, gw - 0.3, b.at(sx * e, stringY + 1.2, zT), L.gold)
			b.trim("GalleryRail", gw - 0.3, 0.15, 0.15, b.at(0, stringY + 1.2, zT + sx * e), L.gold)
		end
	end
	b.box("TowerCornice", tw + 1, 0.5, tw + 1, b.at(0, shaftTop + 0.25, zT), L.board)
	local top = shaftTop + 0.5
	if f >= 20 then
		-- a pinnacle on each corner of the tower's cornice, beside the dome
		for _, sx in { -1, 1 } do
			for _, sz in { -1, 1 } do
				local at = b.at(sx * (tw / 2 + 0.1), top, zT + sz * (tw / 2 + 0.1))
				b.cyl("Pinnacle", 0.3, 1.2, at * CFrame.new(0, 0.6, 0), L.gold, nil, false)
				b.ball("PinnacleTip", 0.42, at * CFrame.new(0, 1.4, 0), L.gold)
			end
		end
	end
	local tip: number
	local seat: number? -- where the slime of the last level sits, if not on the very tip
	if L.towerRoof == "pyramid" then
		b.trim("TowerEave", tw + 1.7, 0.3, tw + 1.7, b.at(0, top + 0.15, zT), L.board)
		local w = (tw + 1.5) * 1.1 -- (the straw cap hangs a little over the eave board)
		local up = L.spire + 0.5 -- (and ends in a knot)
		if era == 1 and painted("ThatchCap_Tower", b.at(0, top + 0.3, zT), w / 2, up / 1.772, w / 1.962) then
			tip = top + 0.3 + up
		else
			b.pyramid(b.at(0, top + 0.3, zT), tw + 1.5, tw + 1.5, L.spire, L.towerCap)
			tip = top + 0.3 + L.spire
		end
	elseif L.towerRoof == "glass" then
		local rd = tw / 2
		b.cyl("DomeRing", rd + 0.4, 0.5, b.at(0, top + 0.25, zT), L.gold, nil, false)
		b.ball("DomeGoo", rd * 0.45, b.at(0, top + 0.9, zT), L.goo or L.glass, M.Neon)
		local high = ribDome(b.at(0, top + 0.5, zT), rd, L.towerCap)
		if high then
			tip = top + 0.5 + high
		else
			b.ball("Dome", rd, b.at(0, top + 0.5, zT), L.towerCap)
			for k = 0, 3 do
				-- the dome's steel ribs
				b.cyl(
					"DomeRib",
					rd + 0.06,
					0.2,
					b.at(0, top + 0.5, zT) * CFrame.Angles(0, k * math.pi / 4, 0) * CFrame.Angles(math.pi / 2, 0, 0),
					L.beam,
					nil,
					false
				)
			end
			b.cyl("DomeCap", 0.9, 0.8, b.at(0, top + 0.5 + rd + 0.1, zT), L.gold, nil, false)
			tip = top + 0.5 + rd + 0.5
		end
	else
		local rd = tw / 2 + 0.2
		b.cyl("DomeDrum", rd, 1.6, b.at(0, top + 0.8, zT), L.towerWall, nil, false)
		b.cyl("DomeRing", rd + 0.3, 0.4, b.at(0, top + 1.6, zT), L.gold, nil, false)
		local high = royalDome(b.at(0, top + 1.8, zT), rd, L.towerCap)
		if high then
			tip = top + 1.8 + high
			seat = top + 1.8 + 1.58 * rd -- (in the lantern's cap: the finial stands hidden in the slime)
		else
			b.ball("Dome", rd, b.at(0, top + 1.7, zT), L.towerCap)
			for k = 0, 3 do
				-- golden ribs over the blue
				b.cyl(
					"DomeRib",
					rd + 0.08,
					0.25,
					b.at(0, top + 1.7, zT) * CFrame.Angles(0, k * math.pi / 4, 0) * CFrame.Angles(math.pi / 2, 0, 0),
					L.gold,
					nil,
					false
				)
			end
			b.cyl("DomeLantern", 0.9, 1.6, b.at(0, top + 1.7 + rd + 0.5, zT), L.towerWall, nil, false)
			b.ball("LanternCap", 1, b.at(0, top + 1.7 + rd + 1.3, zT), L.gold)
			tip = top + 1.7 + rd + 2.3
		end
	end
	if f >= 25 then
		-- the crowned golden slime on the very top
		statue(b.at(0, seat or tip - 0.2, zT), 1.4, 0.7)
	elseif f >= 4 then
		b.flag(Vector3.new(0, tip - 0.2, zT), 3.4, L.cloth, L.gold)
	else
		b.rod("TowerSpike", 0.1, Vector3.new(0, tip - 0.2, zT), Vector3.new(0, tip + 1.6, zT), L.gold)
		b.ball("TowerFinial", 0.35, b.at(0, tip + 0.2, zT), L.gold)
	end

	if era == 5 and bodied then
		-- the second dome, on the body's drum on the right slope (as the sheet's front and right views have it)
		royalDome(b.at(DOME_5[1], DOME_5[3], DOME_5[2]), DOME_5[4], L.towerCap)
	end

	shell(false) -- (dormers, the store and the wing are built of the shell's helpers, and are no part of the model)

	-- DORMERS --------------------------------------------------------------------------------------------
	-- a dormer on the slope `s` at `z`, its front `uF` from the ridge line: a box out of the roof under a
	-- small gable of its own
	local function dormer(
		s: number,
		z: number,
		uF: number,
		w: number,
		h: number,
		rise: number,
		winW: number,
		winH: number
	)
		local y0 = roofY(uF)
		local run = h / pitch + 0.2
		b.box("Dormer", run, h, w, b.at(s * (uF - run / 2), y0 + h / 2, z), L.wall)
		b.gable(b.at(s * (uF - run / 2), y0 + h, z), run, w, rise, 0.3, L.roof, L.wall, L.board)
		local at = b.face(s * uF, y0 + h * 0.52, z, Vector3.new(s, 0, 0))
		local own = if era == 2
			then painted("Window_Green", at, 0.62)
			elseif era == 3 and bodied then painted("Window_StoneArch", at, 0.42)
			elseif era == 4 and bodied then painted("Window_Iron", at, winH / 3 * 1.1)
			elseif era == 5 and bodied then painted("Window_Marble", at, winH / 3 * 1.1)
			else nil
		if not own then
			b.window(at, winW, winH, L.frame, L.glass, { glow = L.glow } :: WindowOpts)
		end
	end
	if era == 2 then
		-- (the sheet's two alike, mid-way up the right slope under the catwalk; the left slope is under the wing's
		-- cross roof)
		if f >= 3 then
			dormer(-1, 16.3, half * 0.75, 4.4, 2.6, 1.8, 1.5, 1.6)
		end
		if f >= 7 then
			dormer(-1, 8.5, half * 0.75, 4.4, 2.6, 1.8, 1.5, 1.6)
		end
	elseif f >= 3 then
		for _, s in { -1, 1 } do
			-- (the town's right one behind its wall gable; the capital's by the tower's front, as its sheet has them, clear
			-- of the wall gable)
			local z = if era == 3 and s < 0 then 19.5 elseif era == 5 and bodied then 2.2 else d * 0.22
			dormer(s, z, half * 0.7, 2.2, 1.9, 0.9, 1.1, 1.1)
		end
	end
	if f >= 7 and era ~= 2 and not (bodied and era == 3) then -- (the town's body has its own wall gable)
		-- a big wall gable on the right, over the lean-to beside the tower
		dormer(-1, zT, half, 4.4, 2.6, 1.8, 1.5, 1.6)
	end

	-- THE STORE INSIDE -----------------------------------------------------------------------------------
	local crateColour = if era <= 3 then PLANK elseif era == 4 then C(70, 130, 200) else WHITE
	local crateBand = if era == 5 then L.gold else L.board
	local function crate(x: number, y: number, z: number, s: number, yaw: number)
		local cf = b.at(x, y + s / 2, z) * CFrame.Angles(0, math.rad(yaw), 0)
		b.box("Crate", s, s, s, cf, crateColour)
		for _, t in { -0.3, 0.3 } do
			b.trim("CrateBand", s + 0.1, 0.18, s + 0.1, cf * CFrame.new(0, s * t, 0), crateBand)
		end
	end
	-- a pile of sacks lying across x: `n` on the floor, one fewer in every row above
	local function sacks(x: number, y: number, z: number, n: number)
		local row, yy = n, y + 0.55
		while row >= 1 do
			for i = 1, row do
				local zz = z + (i - (row + 1) / 2) * 1.15
				b.rod("Sack", 0.55, Vector3.new(x - 0.85, yy, zz), Vector3.new(x + 0.85, yy, zz), SACK)
			end
			row -= 1
			yy += 0.95
		end
	end
	local function barrel(x: number, y: number, z: number)
		b.cyl("Barrel", 0.85, 2.1, b.at(x, y + 1.05, z), PLANK)
		for _, t in { 0.5, 1.6 } do
			b.cyl("BarrelHoop", 0.9, 0.16, b.at(x, y + t, z), IRON, nil, false)
		end
	end
	do
		local inX = hw - T -- the inside of the side walls
		-- two trusses over the hall, a lamp hanging from the first
		for _, z in { d * 0.2, d - 1.6 } do
			b.trim("Truss", inX * 2, 0.45, 0.45, b.at(0, wallH - 0.25, z), L.board)
			b.trim("TrussPost", 0.4, L.rise - 0.6, 0.4, b.at(0, wallH + (L.rise - 0.6) / 2, z), L.board)
			for _, s in { -1, 1 } do
				b.beam(
					"TrussStrut",
					0.3,
					0.3,
					Vector3.new(s * inX * 0.6, wallH, z),
					Vector3.new(0, wallH + L.rise * 0.6, z),
					L.board
				)
			end
		end
		local lampY = math.max(doorTop + 0.2, wallH - 2.6)
		b.rod("LampChain", 0.06, Vector3.new(0, wallH - 0.4, d * 0.2), Vector3.new(0, lampY + 0.5, d * 0.2), IRON)
		b.trim("LampCap", 1, 0.2, 1, b.at(0, lampY + 0.5, d * 0.2), IRON)
		local lamp = b.trim("HallLamp", 0.7, 0.9, 0.7, b.at(0, lampY, d * 0.2), L.glass, M.Neon)
		local light = Instance.new("PointLight")
		light.Color = L.glass
		light.Range = 26
		light.Brightness = 0.9
		light.Parent = lamp

		-- the loft across the back (from the painted hall on), a ladder up to it on the right
		local lz0 = d - 4.6
		local loftY = BASE + math.min(5.2, (wallH - BASE) * 0.55)
		if era >= 2 then
			b.box("Loft", inX * 2, 0.35, d - T - lz0, b.at(0, loftY - 0.175, (lz0 + d - T) / 2), PLANK)
			b.trim("LoftBeam", inX * 2, 0.5, 0.4, b.at(0, loftY - 0.6, lz0 + 0.2), L.board)
			for _, x in { -inX * 0.5, 0, inX * 0.5 } do
				b.box(
					"LoftPost",
					0.45,
					loftY - 0.85 - BASE,
					0.45,
					b.at(x, (BASE + loftY - 0.85) / 2, lz0 + 0.2),
					L.board
				)
			end
			local railLen = inX * 2 - 2.6
			b.trim("LoftRail", railLen, 0.2, 0.2, b.at(1.3, loftY + 1.2, lz0 + 0.15), L.board)
			for i = 0, 4 do
				b.trim(
					"LoftBaluster",
					0.2,
					1.2,
					0.2,
					b.at(1.3 - railLen / 2 + i * railLen / 4, loftY + 0.6, lz0 + 0.15),
					L.board
				)
			end
			local lx = -inX + 1.3
			for _, s in { -1, 1 } do
				b.beam(
					"Ladder",
					0.16,
					0.16,
					Vector3.new(lx + s * 0.5, BASE, lz0 - 1.8),
					Vector3.new(lx + s * 0.5, loftY + 0.9, lz0 - 0.05),
					L.board
				)
			end
			for i = 1, 6 do
				local t = i / 7
				b.trim(
					"LadderRung",
					1,
					0.12,
					0.12,
					b.at(lx, BASE + (loftY + 0.9 - BASE) * t, lz0 - 1.8 + 1.75 * t),
					L.board
				)
			end
			-- the loft's store
			sacks(-inX * 0.35, loftY, d - T - 1.3, 3)
			crate(inX * 0.3, loftY, d - T - 1.2, 1.5, 8)
			crate(inX * 0.3 + 1.7, loftY, d - T - 1.1, 1.3, -6)
			crate(inX * 0.3 + 0.2, loftY + 1.5, d - T - 1.2, 1.1, 20)
			barrel(inX - 1.3, loftY, d - T - 1.2)
		end
		-- the ground floor's store, against the back wall (under the loft)
		local gy, gz = BASE, d - T - 1.3
		crate(inX - 1.3, gy, gz, 2, 0)
		crate(inX - 3.5, gy, gz + 0.1, 1.8, 6)
		crate(inX - 1.4, gy + 2, gz, 1.5, -10)
		sacks(0.6, gy, gz - 0.4, if era == 1 then 3 else 4)
		barrel(-inX + 3.6, gy, gz)
		barrel(-inX + 5.5, gy, gz + 0.1)
		barrel(-inX + 4.5, gy, gz - 1.7)
		-- hay by the door on the right (goo vats in the glasshouse, golden urns in the capital)
		local hx, hz = -inX + 1.5, 1.5
		if era <= 3 then
			b.box("Hay", 2.4, 1.3, 1.4, b.at(hx, BASE + 0.65, hz), HAY)
			b.box("Hay", 2.4, 1.3, 1.4, b.at(hx + 0.3, BASE + 1.95, hz), HAY)
			b.box("Hay", 1.4, 1.3, 2.4, b.at(hx + 2.3, BASE + 0.65, hz + 0.4), HAY)
		else
			for i = 0, 1 do
				local x = hx + 0.2 + i * 2.6
				-- (the owner's Meshy goo tank in the glasshouse, when it is there)
				if era == 4 and painted("GooTank_Glass", b.at(x, BASE, hz + 0.3), 0.83) then
					continue
				end
				b.cyl("VatFoot", 1.2, 0.5, b.at(x, BASE + 0.25, hz + 0.3), L.board)
				if era == 4 then
					local vat = b.cyl("VatGlass", 1.05, 3, b.at(x, BASE + 2, hz + 0.3), L.siloDrum, M.Glass)
					vat.Transparency = 0.6
					b.cyl("VatGoo", 0.85, 2.2, b.at(x, BASE + 1.6, hz + 0.3), L.goo or L.glass, M.Neon, false)
				else
					b.cyl("Urn", 0.95, 2.2, b.at(x, BASE + 1.6, hz + 0.3), L.gold)
					b.ball("UrnLid", 0.8, b.at(x, BASE + 2.8, hz + 0.3), L.gold)
				end
				b.cyl("VatLid", 1.15, 0.3, b.at(x, BASE + 3.6, hz + 0.3), L.board, nil, false)
			end
		end
		-- shelves along the right wall
		local sz0, sz1 = d * 0.3, d - 7.4
		if sz1 - sz0 > 2 then
			local sx = -inX + 0.6
			for _, z in { sz0, sz1 } do
				b.trim("ShelfPost", 1.1, 5, 0.25, b.at(sx, BASE + 2.5, z), L.board)
			end
			for i, y in { 0.9, 2.6, 4.3 } do
				b.trim("Shelf", 1.1, 0.16, sz1 - sz0, b.at(sx, BASE + y, (sz0 + sz1) / 2), PLANK)
				local n = math.max(2, math.floor((sz1 - sz0) / 1.5))
				for k = 1, n do
					local z = sz0 + (k - 0.5) * (sz1 - sz0) / n
					if (k + i) % 3 == 0 then
						b.cyl("Jar", 0.36, 0.9, b.at(sx, BASE + y + 0.53, z), L.accent, nil, false)
					elseif (k + i) % 3 == 1 then
						b.trim("Box", 0.9, 0.8, 1, b.at(sx, BASE + y + 0.48, z), crateColour)
					else
						b.rod(
							"Sack",
							0.4,
							Vector3.new(sx, BASE + y + 0.48, z - 0.5),
							Vector3.new(sx, BASE + y + 0.48, z + 0.5),
							SACK
						)
					end
				end
			end
		end
	end

	-- THE WING on the left: a hollow side store under a roof of its own, open to the hall ----------------------
	if W then
		shell(true)
		local x0, x1, zc = hw, hw + W.out, (WING_Z0 + wz1) / 2
		slab("WingPlinth", x0, x1 + 0.3, 0, BASE, WING_Z0 - 0.3, wz1 + 0.3, L.stone)
		-- a paved walk along its outer wall (thin, on the lawn: the slime-tech conveyor stands on it)
		b.trim("WingWalk", 4.4, 0.12, W.len, b.at(x1 + 0.3 + 2.2, 0.06, zc), L.stone)
		b.trim("WingFloor", W.out - T, 0.1, W.len - T * 2, b.at(x0 + (W.out - T) / 2, BASE + 0.05, zc), floorColour)
		-- (the glasshouse's body makes its wing a conservatory: glass all the way down to its balustrade)
		local wingStoreys: { { any } } = if era == 4 and bodied then { { BASE, W.wallH, L.wall, 0 } } else storeys
		for _, st in wingStoreys do
			local y0, y1, colour = st[1] :: number, math.min(st[2] :: number, W.wallH), st[3] :: Color3
			slab("WingWall", x0, x1, y0, y1, WING_Z0, WING_Z0 + T, colour)
			slab("WingWall", x0, x1, y0, y1, wz1 - T, wz1, colour)
			slab("WingWall", x1 - T, x1, y0, y1, WING_Z0 + T, wz1 - T, colour)
		end
		local over = 0.8
		if L.glassWalls then
			-- a glass barrel vault on steel ribs, its round end to the front as the reference's glasshouse wing has
			-- it: the ends glazed in steps, a fan of glazing bars on the front one
			local n, a = 6, W.out / 2
			local xm = hw + a
			local function arc(k: number, z: number): Vector3
				local t = math.pi * k / n
				return Vector3.new(xm + (a + 0.3) * math.cos(t), W.wallH + W.rise * math.sin(t), z)
			end
			for k = 0, n - 1 do
				b.beam("Vault", W.len + 0.6, 0.3, arc(k, zc), arc(k + 1, zc), L.wall)
				for _, z in { WING_Z0 - 0.25, zc, wz1 + 0.25 } do
					b.beam("VaultRib", 0.35, 0.45, arc(k, z), arc(k + 1, z), L.beam)
				end
				if k > 0 then
					local hub = Vector3.new(xm, W.wallH + 0.1, WING_Z0 - 0.1)
					b.beam("VaultFan", 0.2, 0.2, hub, arc(k, WING_Z0 - 0.1), L.beam)
				end
			end
			b.trim("VaultRidge", 0.4, 0.3, W.len + 0.8, b.at(xm, W.wallH + W.rise + 0.1, zc), L.beam)
			b.trim("VaultSill", W.out + 0.6, 0.35, 0.5, b.at(xm, W.wallH, WING_Z0 - 0.1), L.beam)
			for _, st in { { 0.94, 0, 0.42 }, { 0.74, 0.42, 0.74 }, { 0.44, 0.74, 0.95 } } do
				local y0, y1 = W.wallH + W.rise * st[2], W.wallH + W.rise * st[3]
				slab("VaultEnd", xm - a * st[1], xm + a * st[1], y0, y1, WING_Z0, WING_Z0 + T, L.wall)
				slab("VaultEnd", xm - a * st[1], xm + a * st[1], y0, y1, wz1 - T, wz1, L.wall)
			end
		-- (the village's and the town's bodies have the cross roof: this one's ghost poked out; the capital's its pavilion)
		elseif not (bodied and (era == 2 or era == 3 or era == 5)) then
			b.gable(
				b.at(hw + (W.out + over) / 2, W.wallH, zc),
				W.out - over,
				W.len,
				W.rise,
				over,
				L.roof,
				L.wall,
				L.board,
				nil,
				nil,
				1
			)
		end
		-- its frame, where the hall has one
		local wy0 = if L.glassWalls then lowerTop else BASE
		if L.timber and era ~= 3 and not (era == 4 and bodied) then
			local y, h = (wy0 + W.wallH) / 2, W.wallH - wy0
			b.timber(b.face(x0 + W.out / 2, y, WING_Z0, FRONT), W.out, h, L.beam)
			b.timber(b.face(x1, y, zc, LEFT), W.len, h, L.beam)
		elseif era == 5 then
			girdle("WingLine", W.wallH - 0.3, 0.3, 0, 0.1, L.gold)
			b.trim("WingBand", W.out + 0.3, 0.5, W.len + 0.3, b.at(x0 + W.out / 2, W.wallH - 0.25, zc), L.gold)
		end
		if L.glassWalls then
			for _, z in { WING_Z0, wz1 } do
				b.trim(
					"FootCap",
					W.out + 0.2,
					0.3,
					T + 0.4,
					b.at(x0 + W.out / 2, lowerTop, z + (if z == wz1 then -T / 2 else T / 2)),
					L.stone
				)
			end
		elseif era ~= 2 and era ~= 3 and L.rows[1] then -- (the village's, the town's and the capital's are the owner's)
			-- a window to the front with its flower box, two on the outer wall, a round one in the gable
			local wy = BASE + (W.wallH - BASE) * 0.55
			local row = L.rows[1]
			local o: WindowOpts = {
				shutters = if row[4] == 1 then nil else L.shutters,
				arch = row[4] == 1,
				flowers = f >= 4,
				glow = L.glow,
				through = T,
			}
			b.window(b.face(x0 + W.out / 2, wy, WING_Z0, FRONT), row[2], row[3], L.frame, L.glass, o)
			o.flowers = false
			for _, t in { 0.28, 0.72 } do
				b.window(b.face(x1, wy, WING_Z0 + W.len * t, LEFT), row[2], row[3], L.frame, L.glass, o)
			end
		end
		if not L.glassWalls and era ~= 2 and era ~= 3 then
			local eye = b.face(x1, W.wallH + W.rise * 0.36, zc, LEFT)
			b.disc("WingEye", 0.8, 0.3, eye * CFrame.new(0, 0, -0.1), L.frame)
			b.disc("WingEyeGlass", 0.55, 0.36, eye * CFrame.new(0, 0, -0.11), L.glass, glowMat)
		end
		if f >= 14 then
			-- banners on the wing's front
			-- (the capital's either side of the owner's window, under the body's entablature)
			local capital = era == 5 and bodied
			local spots: { number } = if capital then { 0.21, 0.79 } else { 0.14, 0.86 }
			for _, t in spots do
				local at = b.face(x0 + W.out * t, if capital then 7.1 else W.wallH - 0.5, WING_Z0, FRONT)
				if not painted("Banner_SlimeBlue", at * CFrame.new(0, -1.2, 0), 0.48) then
					b.banner(at, 1, 2.4, L.cloth, L.gold)
				end
			end
		end
		shell(false)
		-- its store: sacks and crates along the outer wall
		sacks(x1 - T - 1.1, BASE, zc + 1.4, 3)
		crate(x1 - T - 1.2, BASE, WING_Z0 + T + 1.3, 1.8, 4)
		crate(x1 - T - 1.1, BASE + 1.8, WING_Z0 + T + 1.3, 1.3, -12)
		barrel(x0 + 1.4, BASE, wz1 - T - 1.2)
	end

	-- THE LEAN-TO SHED along the right wall --------------------------------------------------------------
	shell(true)
	do
		local slope = leanSlope
		local run = leanOut + 0.6
		local zc, len = (leanZ0 + leanZ1) / 2, leanZ1 - leanZ0
		local thick = if era == 1 then 0.7 else 0.35
		-- (the slab's long side runs down the slope, so its tiles do)
		b.trim(
			"LeanRoof",
			len + 1,
			thick,
			run * math.sqrt(1 + slope ^ 2),
			b.at(-(hw + run / 2), leanHi - slope * run / 2, zc)
				* CFrame.Angles(0, math.pi / 2, 0)
				* CFrame.Angles(-math.atan(slope), 0, 0), -- high at the wall, low at the posts
			L.roof2
		).CastShadow =
			true
		b.trim("LeanPlate", 0.3, 0.4, len + 0.6, b.at(-hw - 0.15, leanHi - 0.3, zc), L.board)
		local px = -(hw + leanOut - 0.3)
		-- (the hamlet's beam hangs under its thick straw, as its body has it)
		local beamY = leanHi
			- slope * (leanOut - 0.3)
			- (if era == 1 then 0.8 * math.sqrt(1 + slope ^ 2) + 0.3 elseif era == 2 or era == 3 then 0.62 else 0.4)
		b.trim("LeanBeam", 0.4, 0.4, len + 0.6, b.at(px, beamY, zc), L.board)
		-- (the village's porch stands on six, as its sheet has it)
		-- (the glasshouse's on five)
		local postZ = { leanZ0 + 0.3, zc, leanZ1 - 0.3 }
		if era == 2 or (era >= 4 and bodied) then
			local n = if era == 2 then 5 else 4
			postZ = {}
			for i = 0, n do
				postZ[i + 1] = leanZ0 + 0.3 + i * (len - 0.6) / n
			end
		end
		for pi, z in postZ do
			if era == 5 then
				b.cyl("LeanPost", 0.35, beamY - 0.2 - FLOOR, b.at(px, (FLOOR + beamY - 0.2) / 2, z), L.beam)
			else
				b.box("LeanPost", 0.5, beamY - 0.2 - FLOOR, 0.5, b.at(px, (FLOOR + beamY - 0.2) / 2, z), L.board)
				b.beam(
					"LeanBrace",
					0.3,
					0.3,
					Vector3.new(px, beamY - 1.5, z),
					Vector3.new(px + 1.3, beamY + 0.1, z),
					L.board
				)
				-- knee braces along the beam, towards the next post: the ones above hide under the roof, and from
				-- the yard the shed stood on three bare sticks
				local knees: { number } = if pi == 1 then { 1.3 } elseif pi == #postZ then { -1.3 } else { -1.3, 1.3 }
				for _, dz in knees do
					b.beam(
						"LeanKnee",
						0.3,
						0.3,
						Vector3.new(px, beamY - 1.5, z),
						Vector3.new(px, beamY - 0.1, z + dz),
						L.board
					)
				end
			end
			b.beam("LeanRafter", 0.3, 0.3, Vector3.new(px, beamY + 0.2, z), Vector3.new(-hw, leanHi - 0.5, z), L.board)
		end
		if f >= 8 then
			-- lamps: the owner's iron wall lanterns on the end posts' outer faces, a lit pane in each; until they
			-- come, two lamps hanging under the beam
			local out = if era == 5 then (if bodied then 0.42 else 0.35) else 0.25 -- (out of the post's round)
			for i, z in { leanZ0 + 0.3, leanZ1 - 0.3 } do
				local on = b.face(px - out, beamY - 1.5, z, RIGHT)
				if painted("WallLantern_Iron", on, 1) then
					b.trim("LeanLamp", 0.3, 0.45, 0.3, on * CFrame.new(0, -0.3, -1.5), L.glass, M.Neon)
				else
					local hz = zc + (i * 2 - 3) * len / 4
					b.rod(
						"LeanLampChain",
						0.05,
						Vector3.new(px, beamY - 0.2, hz),
						Vector3.new(px, beamY - 0.8, hz),
						IRON
					)
					b.trim("LeanLamp", 0.5, 0.7, 0.5, b.at(px, beamY - 1.15, hz), L.glass, M.Neon)
				end
			end
		end
		if era <= 3 then
			-- a grain sack on a pulley beam at the shed's front post (the owner's Meshy piece; nothing until it comes)
			-- (under the hamlet's low beam a smaller one, clear of the floor)
			local k = if era == 1 then 0.75 else 1
			painted("HangingSack_Beam", b.face(px, beamY - 0.3 - 1.7 * k, leanZ0 + 0.05, FRONT), k)
		end
	end
	shell(false)

	-- THE SILOS behind the lean-to -----------------------------------------------------------------------
	do
		local sr, sh = L.siloR, L.siloH
		local x1, z1 = -(hw + 0.9 + sr), 12.4 + sr
		local spots = {} :: { { number } } -- x, z, height
		if era == 1 then
			-- (the hamlet's two, as tall as each other, its sheet's)
			for i, at in SILOS_1 do
				if f >= i then
					table.insert(spots, { at[1], at[2], sh })
				end
			end
		elseif era == 2 then
			-- (the village's two on their stilts, side by side, as three of its four views have them)
			for _, at in SILOS_2 do
				table.insert(spots, { at[1], at[2], sh })
			end
		elseif era == 3 then
			-- (the town's in a row behind the hall, as its back and right views have them: the third from level 26)
			for i, at in SILOS_3 do
				if i < 3 or f >= 11 then
					table.insert(spots, { at[1], at[2], sh })
				end
			end
		elseif era == 4 and bodied then
			-- (the glasshouse's three on iron stilts in a row behind the hall, as its back and right views have them)
			for _, at in SILOS_4 do
				table.insert(spots, { at[1], at[2], sh })
			end
		elseif era == 5 and bodied then
			-- (the capital's three in their rings of columns, in a row behind the hall, as its back and right views have them)
			for _, at in SILOS_5 do
				table.insert(spots, { at[1], at[2], sh })
			end
		else
			if f >= 1 then
				table.insert(spots, { x1, z1, sh })
			end
			if f >= 2 then
				table.insert(spots, { x1 - (2 * sr + 1), z1, sh * 0.86 })
			end
			if f >= 11 then
				table.insert(spots, { x1 - (sr + 0.5), z1 + sr * 1.95, sh * 1.12 })
			end
		end
		for i, s in spots do
			local x, z, h = s[1], s[2], s[3]
			-- the hamlet's silo whole from Blender (GranarySilo1: its stone ring, staves light and dark, riveted hoops
			-- and straps), drawn at the era's height; else a pad and the drum of parts
			-- (the village's, GranarySilo2, on a timber stilt frame: drawn at its own size)
			-- (the town's, GranarySilo3: a stone drum in a timber frame, a gilded band, an iron hoop and pipe)
			-- (the glasshouse's, GranarySilo4: an iron stilt frame and deck, the drum's rings, straps and rivets; its
			-- glass and goo are the game's)
			local kind = if era == 1
				then "GranarySilo1_"
				elseif era == 2 then "GranarySilo2_"
				elseif era == 3 then "GranarySilo3_"
				elseif era == 4 and bodied then "GranarySilo4_"
				elseif era == 5 and bodied then "GranarySilo5_"
				else nil
			local sy = if era == 1 then h / sh else 1
			local first = if era == 4 then "Iron" else "Planks"
			local drum = kind
				and piece(kind .. first, b.at(x, 0, z), 1, sy, 1, if era == 4 then L.siloHoop else L.siloDrum)
			local drumTop = 0.4 + 0.8 + h
			if kind and drum then
				local slots: { { any } } = {
					{ "Stone", L.stone },
					{ "Timber", if era == 3 then L.beam else L.door },
					{ "Iron", L.siloHoop },
					{ "Rivet", RIVET_1, M.Metal },
					{ "Gold", L.gold },
				}
				for _, slot in slots do
					if slot[1] ~= first then
						piece(kind .. slot[1], b.at(x, 0, z), 1, sy, 1, slot[2], slot[3])
					end
				end
				-- (a mesh does not collide: what stops a player)
				if era == 4 then
					drumTop = SILO_4_TOP
					local dh = SILO_4_TOP - SILO_4_DECK
					local glass =
						b.cyl("SiloGlass", sr, dh, b.at(x, SILO_4_DECK + dh / 2, z), L.siloDrum, Enum.Material.Glass)
					glass.Transparency = 0.65
					local goo = L.goo or L.glass
					b.cyl("SiloGoo", sr - 0.35, dh * 0.72 - 0.3, b.at(x, SILO_4_DECK + dh * 0.36, z), goo, nil, false)
					b.cyl("SiloGooTop", sr - 0.35, 0.3, b.at(x, SILO_4_DECK + dh * 0.72, z), goo, M.Neon, false)
					for _, sx in { -1, 1 } do
						for _, sz in { -1, 1 } do
							local at = b.at(x + sx * 3.1, SILO_4_DECK / 2, z + sz * 3.1)
							b.box("SiloStop", 0.7, SILO_4_DECK, 0.7, at, L.beam).Transparency = 1
						end
					end
				elseif era == 5 then
					drumTop = SILO_5_TOP
					b.cyl("SiloStop", sr + 0.75, drumTop, b.at(x, drumTop / 2, z), L.siloDrum).Transparency = 1
				elseif era == 1 then
					drumTop = h + 0.28
					b.cyl("SiloStop", sr, h, b.at(x, h / 2, z), L.siloDrum).Transparency = 1
				elseif era == 3 then
					drumTop = SILO_3_TOP
					b.cyl("SiloStop", sr, drumTop, b.at(x, drumTop / 2, z), L.siloDrum).Transparency = 1
					for _, sx in { -1, 1 } do
						for _, sz in { -1, 1 } do
							b.box("SiloStop", 0.7, 8.7, 0.7, b.at(x + sx * 3, 4.35, z + sz * 3), L.beam).Transparency =
								1
						end
					end
				else
					drumTop = SILO_2_TOP
					b.cyl("SiloStop", sr, 10.6, b.at(x, 12 + 5.3, z), L.siloDrum).Transparency = 1
					for _, sx in { -1, 1 } do
						for _, sz in { -1, 1 } do
							b.box("SiloStop", 0.7, 12, 0.7, b.at(x + sx * 3.1, 6, z + sz * 3.1), L.door).Transparency =
								1
						end
					end
				end
			else
				b.cyl("SiloPad", sr + 1.1, 0.4, b.at(x, 0.2, z), L.stone)
			end
			local high: number? -- the cap as a mesh, in the era's manner
			if L.siloCap == "cone" then
				-- (the village's caps squat, as its sheet draws them)
				local capR, up = sr + 0.6, sr * 1.3 + 0.3
				if era == 2 then
					capR, up = sr + 0.25, 3.3
				elseif era == 3 and drum then
					capR, up = sr + 0.35, 3.2 -- (over the stone rim, squat as the town's sheet draws them)
				end
				if era == 1 and painted("ThatchCap_Silo", b.at(x, drumTop, z), capR, up / 1.389, capR) then
					high = up
				else
					high = coneRoof(b.at(x, drumTop, z), capR, up, L.siloCapColour)
				end
			elseif era == 4 then
				high = ribDome(b.at(x, drumTop, z), sr + 0.15, L.siloCapColour)
			else
				-- (on the capital's body, as wide as its ring of columns)
				high = royalDome(b.at(x, drumTop, z), if drum then SILO_5_CAP else sr + 0.15, L.siloCapColour)
			end
			local capKind = if high then "none" else L.siloCap
			if not drum then
				b.silo(x, 0.4, z, sr, h, L.siloDrum, L.siloHoop, capKind, L.siloCapColour, L.goo)
			end
			local capTop = drumTop + (high or (if L.siloCap == "cone" then 0.3 + sr * 1.3 + 0.5 else sr + 0.7))
			if f >= 22 and L.siloCap == "dome" then
				if high then
					-- (round the dome's lantern, its finial through the middle)
					crown(b.at(x, drumTop + 1.48 * (if drum then SILO_5_CAP else sr + 0.15), z), 0.8)
				else
					crown(b.at(x, capTop - 0.5, z), 0.8)
					capTop += 0.5
				end
			end
			table.insert(tips, Vector3.new(x, capTop, z))
			if era == 4 and i > 1 and not bodied then
				-- copper pipes link the goo silos
				local y = 0.4 + 0.8 + spots[1][3] * 0.3
				b.rod("SiloPipe", 0.3, Vector3.new(spots[1][1], y, spots[1][2]), Vector3.new(x, y, z), L.accent)
			end
		end
		-- (the glasshouse's body has its own: GranaryPipes4, a riser from each silo's dome into one main pipe that
		-- turns to the hall and drops into its roof behind the gable)
		local piped = era == 4
			and bodied
			and piece("GranaryPipes4_Copper", b.at(0, 0, 0), 1, 1, 1, L.accent)
			and piece("GranaryPipes4_Gold", b.at(0, 0, 0), 1, 1, 1, L.gold)
		if era == 4 and #spots >= 1 and not piped then
			-- and one feeds the hall, with a valve wheel
			local y = 0.4 + 0.8 + sh * 0.6
			b.rod("SiloPipe", 0.3, Vector3.new(x1, y, z1), Vector3.new(-hw, y, z1), L.accent)
			b.disc("SiloValve", 0.6, 0.15, b.face(-hw - 0.45, y, z1 - 0.4, FRONT), L.gold)
			-- and two climb from the first silo's shoulder over the eave and up the roof to the tower's foot
			local lift = 0.45 -- (how far a pipe rides over the slates)
			local ue = half + L.over * 0.5
			-- (side by side to the tower's back half: the second one used to cut through the big dormer)
			for i, zTo in { zT + tw / 4 + 1.1, zT + tw / 4 } do
				local z0 = z1 - (i - 1) * 1.1
				local from = Vector3.new(x1 + sr * 0.6, 0.4 + 0.8 + sh - 0.3, z0)
				local eave = Vector3.new(-ue, roofY(ue) + lift, z0)
				local to = Vector3.new(-tw / 2, roofY(tw / 2) + lift, zTo)
				-- out of the silo level, then straight up or down to the eave through a fitter's elbow (its mouths 0.7
				-- from its corner in the mesh, drawn for a pipe 0.25 round)
				local climb, port = eave.Y - from.Y, 0.7 * 1.2
				local turn = if climb > 0 then CFrame.Angles(0, math.pi, 0) else CFrame.Angles(0, 0, math.pi)
				if
					math.abs(climb) > port + 0.2
					and eave.X - from.X > port + 0.2
					and piece("Pipe_Elbow", b.at(eave.X, from.Y, z0) * turn, 1.2, 1.2, 1.2, L.accent)
				then
					b.rod("RoofPipe", 0.3, from, Vector3.new(eave.X - port, from.Y, z0), L.accent)
					b.rod("RoofPipe", 0.3, Vector3.new(eave.X, from.Y + math.sign(climb) * port, z0), eave, L.accent)
				else
					b.rod("RoofPipe", 0.3, from, eave, L.accent)
				end
				b.rod("RoofPipe", 0.3, eave, to, L.accent)
				b.ball("PipeElbow", 0.42, b.at(eave.X, eave.Y, eave.Z), L.gold)
				b.ball("PipeElbow", 0.42, b.at(to.X, to.Y, to.Z), L.gold)
			end
		end
	end

	-- TURRETS: a round one from the ground at the wing's outer corner, one on the hall's right front corner ------
	local function turret(
		tx: number,
		tz: number,
		tr: number,
		y0: number,
		tTop: number,
		grounded: boolean,
		looks: Vector3? -- (where its window looks: the front if not given)
	)
		if grounded then
			b.cyl("TurretFoot", tr + 0.3, BASE, b.at(tx, BASE / 2, tz), L.stone)
			b.cyl("Turret", tr, tTop - BASE, b.at(tx, (BASE + tTop) / 2, tz), L.towerWall)
		else
			for i = 1, 3 do
				b.cyl(
					"TurretCorbel",
					tr * (0.35 + 0.2 * i),
					0.5,
					b.at(tx, y0 + (i - 0.5) * 0.5, tz),
					L.surround,
					nil,
					false
				)
			end
			b.cyl("Turret", tr, tTop - y0 - 1.5, b.at(tx, (y0 + 1.5 + tTop) / 2, tz), L.towerWall, nil, false)
		end
		b.cyl("TurretBand", tr + 0.2, 0.4, b.at(tx, tTop - 0.2, tz), L.board, nil, false)
		local n = looks or FRONT
		local at = b.face(tx + n.X * (tr - 0.05), tTop - 2.2, tz + n.Z * (tr - 0.05), n)
		local own = if era == 4 and bodied
			then painted("Window_Iron", at, 0.45)
			elseif era == 5 and bodied then painted("Window_Marble", at, 0.45)
			else nil
		if not own then
			b.window(at, 0.7, 1.3, L.frame, L.glass, { glow = L.glow } :: WindowOpts)
		end
		local tTip: number
		local high: number? -- the roof as a mesh, in the era's manner
		if era == 3 then
			high = coneRoof(b.at(tx, tTop, tz), tr + 0.5, 3.6, L.roof)
		elseif era == 4 then
			high = ribDome(b.at(tx, tTop, tz), tr + 0.1, L.gold)
		else
			high = royalDome(b.at(tx, tTop, tz), tr + 0.1, L.towerCap)
		end
		if high then
			tTip = tTop + high
		elseif era == 3 then
			b.cone(b.at(tx, tTop, tz), tr + 0.5, 3.6, 5, L.roof, L.gold)
			tTip = tTop + 4.1
		else
			b.ball("TurretDome", tr, b.at(tx, tTop, tz), if era == 4 then L.gold else L.towerCap)
			b.ball("Finial", 0.3, b.at(tx, tTop + tr + 0.2, tz), L.gold)
			tTip = tTop + tr + 0.4
		end
		table.insert(tips, Vector3.new(tx, tTip, tz))
	end
	local turret3 = f >= 12 and era == 3 and LibraryKit.find("GranaryTurret3_Stone") ~= nil
	local towerTip = 0 -- (its tip's place among the tips)
	if turret3 then
		-- the town's corner tower at the hall's back left, as three of its views have it (GranaryTurret3: a stone drum
		-- under corbels and a crenellated parapet), the owner's windows at two storeys, the game's tiled cone
		local tx, tz, tr, tTop = TURRET_3[1], TURRET_3[2], TURRET_3[3], TURRET_3[4]
		piece("GranaryTurret3_Stone", b.at(tx, 0, tz), 1, 1, 1, L.towerWall)
		piece("GranaryTurret3_Plaster", b.at(tx, 0, tz), 1, 1, 1, L.surround)
		piece("GranaryTurret3_Timber", b.at(tx, 0, tz), 1, 1, 1, L.stone) -- (its drum's joints)
		b.cyl("TurretStop", tr, tTop, b.at(tx, tTop / 2, tz), L.towerWall).Transparency = 1
		local back = Vector3.new(0, 0, 1)
		local wins = {
			{ n = LEFT, y = 4.6 },
			{ n = LEFT, y = 13 },
			{ n = back, y = 5.5 },
			{ n = back, y = 13 },
			{ n = FRONT, y = 13 },
		}
		for _, w in wins do
			painted(
				"Window_StoneArch",
				b.face(tx + w.n.X * tr, w.y, tz + w.n.Z * tr, w.n),
				if w.y > 10 then 0.5 else 0.45
			)
		end
		local high = coneRoof(b.at(tx, tTop, tz), tr + 0.9, 4.6, L.roof)
		table.insert(tips, Vector3.new(tx, tTop + (high or 4.6), tz))
		towerTip = #tips
	elseif f >= 12 and W then
		-- (at the back in the glass era: at the front it hid the vault's fan end; on the capital's body, the wing's
		-- window and banners)
		turret(hw + W.out, if era == 4 or (era == 5 and bodied) then wz1 else WING_Z0, 1.9, 0, wingRidge + 1.6, true)
	end
	if f >= 13 then
		-- (on the capital's body at the back right corner, looking out to the right: the front's is the pediment's,
		-- over a giant column)
		local back = era == 5 and bodied
		turret(
			-half,
			if back then d else -jet,
			1.6,
			(if jet > 0 then lowerTop else wallH * 0.55) - 1.5,
			wallH + 2.6,
			false,
			if back then RIGHT else nil
		)
	end

	-- THE BOILER behind the wing, with its stack ------------------------------------------------------------
	if f >= 17 then
		-- (the glasshouse body's: behind the hall's back left corner, clear of the owner's window in the left wall)
		local sx, sz, st = hw + 1.7, if era >= 4 and bodied then d + 2.2 else wz1 + 2, wallH + 3.5
		b.box("BoilerFoot", 3.4, 0.5, 3.4, b.at(sx, 0.25, sz), L.stone)
		b.cyl("Boiler", 1.4, 3, b.at(sx, 2, sz), L.accent)
		for _, t in { 0.9, 3.1 } do
			b.cyl("BoilerHoop", 1.5, 0.3, b.at(sx, t, sz), L.gold, nil, false)
		end
		b.cyl(
			"BoilerEye",
			0.5,
			0.2,
			b.face(sx, 2, sz - 1.4, FRONT) * CFrame.Angles(math.pi / 2, 0, 0),
			L.goo or L.glass,
			M.Neon,
			false
		)
		b.cyl("Stack", 0.8, st - 3.5, b.at(sx, (3.5 + st) / 2, sz), L.accent)
		for _, t in { 0.3, 0.65, 1 } do
			b.cyl("StackRing", 0.95, 0.35, b.at(sx, 3.5 + (st - 3.5) * t - 0.2, sz), L.gold, nil, false)
		end
		b.cyl("StackGlow", 0.6, 0.2, b.at(sx, st + 0.05, sz), L.goo or L.glass, M.Neon, false)
	end

	-- THE PORTICO of the capital -------------------------------------------------------------------------
	if f >= 21 then
		local colTop = doorTop + 1.2
		for _, x in { -(dockHW - 0.6), -(dockHW - 1.85), dockHW - 1.85, dockHW - 0.6 } do
			local foot, head = 0.4, 0.4
			local s = 1.1 -- (the meshes are drawn for a shaft one stud through)
			if piece("Column_Base", b.at(x, BASE, -3), s, s, s, L.gold) then
				foot, head = 0.45 * s, 0.7 * s
				piece("Column_Capital", b.at(x, colTop - head, -3), s, s, s, L.gold)
			else
				b.cyl("ColumnFoot", 0.75, 0.4, b.at(x, BASE + 0.2, -3), L.beam, nil, false)
				b.cyl("ColumnHead", 0.75, 0.4, b.at(x, colTop - 0.2, -3), L.gold, nil, false)
			end
			b.cyl("Column", 0.55, colTop - BASE - foot - head, b.at(x, (BASE + foot + colTop - head) / 2, -3), L.wall)
		end
		-- (a flat top with a rail: a roof of its own hid the pediment's slime behind it)
		b.box("PorticoBeam", dockHW * 2 + 0.6, 0.9, 3.9, b.at(0, colTop + 0.45, -1.75), L.wall)
		b.trim("PorticoLine", dockHW * 2 + 0.8, 0.2, 4.1, b.at(0, colTop + 0.2, -1.75), L.gold)
		local railW, railY = dockHW * 2 + 0.4, colTop + 0.9
		if LibraryKit.find("Balustrade_Run") then
			-- a marble balustrade between posts, an urn on each
			local bays = math.max(1, math.round(railW / 4))
			local step = (railW - 0.6) / bays
			for i = 0, bays do
				local x = -railW / 2 + 0.3 + i * step
				piece("Balustrade_Post", b.at(x, railY, -3.5), 1, 1, 1, L.wall)
				piece("Balustrade_Urn", b.at(x, railY + 1.3, -3.5), 1.3, 1.3, 1.3, L.gold)
				if i < bays then
					piece("Balustrade_Run", b.at(x + step / 2, railY, -3.5), (step - 0.5) / 4, 1, 1, L.wall)
				end
			end
		else
			b.trim("PorticoRail", railW, 0.15, 0.15, b.at(0, colTop + 1.7, -3.5), L.gold)
			for x = -dockHW, dockHW, dockHW / 3 do
				b.trim("PorticoBaluster", 0.2, 0.75, 0.2, b.at(x, colTop + 1.27, -3.5), L.gold)
			end
		end
		if f >= 23 then
			-- golden slimes on pedestals either side of the steps
			for _, s in { -1, 1 } do
				local x = s * (dockHW + 1.3)
				b.box("Pedestal", 1.5, 1.6, 1.5, b.at(x, FLOOR + 0.8, -3.6), L.wall)
				b.trim("PedestalCap", 1.8, 0.25, 1.8, b.at(x, FLOOR + 1.7, -3.6), L.gold)
				statue(b.at(x, FLOOR + 1.8, -3.6), 0.85)
			end
		end
	end

	-- beacons and flags on the turrets and the silos
	for i, p in tips do
		-- (the town's sheet flies them on its corner tower and its first silo)
		if f >= 24 or (era == 3 and bodied and (i == 1 or i == towerTip)) then
			b.flag(p - Vector3.new(0, 0.3, 0), 2.6, L.cloth, L.gold)
		end
		if f >= 19 then
			b.ball("Beacon", 0.4, b.at(p.X, p.Y + 0.1, p.Z), L.goo or L.glass, M.Neon)
		end
	end
	b.finish() -- (the owner's windows opened through the walls behind them)
end

-- The Granary at its drawn size, then grown (Config.Village.HouseScale).
function Granary.build(m: Instance, frame: CFrame, level: number)
	local had = m:GetChildren()
	raise(m, frame, level)
	Architecture.grow(m, had, frame, "Granary", (Granary.features(level)), SPLIT_Z, PIVOT_X, PIVOT_Z)
end

return Granary
