--!strict
-- The fishing pond's 50 levels: the pier keeps its size and only grows in parts and in the quality of its
-- materials. Five parts, never taken away again:
--   1 the deck (planks and the posts under it)   2 rails along both sides   3 lamps at both ends
--   4 a bait box   5 bollards with rope at the far end (and light strips in the modern eras)
-- Since the Dock landmark (2026-11-17, docs/areas/village-v2/dock-ladder.md) the pier follows the village's
-- five eras of ten levels (`dockParts`): an era's first level changes the deck, its second the rails, the box
-- and the bollards, its third the lamps. The boathouse, the lighthouse, the fence and the boat are
-- Boathouse.luau, put on this stage by AreaUpgrade. (`PondStages.parts`, the old ten tiers of five levels, is
-- still what the other areas' stages read.) The slimes fish from four places (invisible markers WorkSpot1..4, each with a rod in a
-- stand): the dock's far end, the dock's middle, the side pier (from 21) and the blue rock on the bank
-- (owner, 2026-10-29), and drop the catch into the fish bin outside the pond.
-- Used by AreaUpgrade.server.luau (the game) and tools/map/build_pond_showcase.luau (the showcase).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local RockSeat = require(script.Parent.RockSeat)
local WorkProps = require(script.Parent.WorkProps)

local PondStages = {}

PondStages.MaxLevel = 50
-- the kit placer (PantryStages.place), handed over by PantryStages when it loads
PondStages.kitPlace = nil :: ((Instance, CFrame, string, number, number, number, number, number?) -> Model?)?

-- the dock, in the pond's frame: along +Z from the shore, the same size as the level-1 dock
local WIDTH = 6
-- (the village scale, 2026-10-30: the pond and all round it spread by PK = 1.3; the dock runs from the new bank)
local Z0, Z1 = -19.5, 5.2
local PK = 1.3
local DECK_Y = 1.1

export type Tier = {
	name: string,
	planks: { Color3 },
	deck: Enum.Material,
	frame: Color3, -- posts, rail posts, lamp posts, bollards
	frameMat: Enum.Material,
	accent: Color3, -- rail tops, lamp caps, the box's lid and bands
	accentMat: Enum.Material,
	box: Color3,
	boxMat: Enum.Material,
	light: Color3,
	trim: Color3?, -- light strips along the deck's edges
}

local TIERS: { Tier } = {
	{
		name = "Rustic wood",
		planks = { Color3.fromRGB(205, 146, 82), Color3.fromRGB(170, 112, 58) },
		deck = Enum.Material.Wood,
		frame = Color3.fromRGB(120, 78, 44),
		frameMat = Enum.Material.Wood,
		accent = Color3.fromRGB(150, 98, 52),
		accentMat = Enum.Material.Wood,
		box = Color3.fromRGB(176, 120, 70),
		boxMat = Enum.Material.WoodPlanks,
		light = Color3.fromRGB(255, 200, 120),
	},
	{
		name = "Painted wood",
		planks = { Color3.fromRGB(245, 240, 228), Color3.fromRGB(226, 220, 206) },
		deck = Enum.Material.WoodPlanks,
		frame = Color3.fromRGB(70, 110, 160),
		frameMat = Enum.Material.WoodPlanks,
		accent = Color3.fromRGB(245, 240, 228),
		accentMat = Enum.Material.WoodPlanks,
		box = Color3.fromRGB(110, 160, 210),
		boxMat = Enum.Material.WoodPlanks,
		light = Color3.fromRGB(255, 210, 140),
	},
	{
		name = "Stone and timber",
		planks = { Color3.fromRGB(150, 100, 60), Color3.fromRGB(128, 84, 50) },
		deck = Enum.Material.Wood,
		frame = Color3.fromRGB(160, 156, 148),
		frameMat = Enum.Material.Slate,
		accent = Color3.fromRGB(120, 80, 48),
		accentMat = Enum.Material.Wood,
		box = Color3.fromRGB(140, 96, 58),
		boxMat = Enum.Material.Wood,
		light = Color3.fromRGB(255, 200, 120),
	},
	{
		name = "Brick village",
		planks = { Color3.fromRGB(176, 120, 76), Color3.fromRGB(156, 102, 64) },
		deck = Enum.Material.WoodPlanks,
		frame = Color3.fromRGB(176, 86, 64),
		frameMat = Enum.Material.Brick,
		accent = Color3.fromRGB(70, 66, 64),
		accentMat = Enum.Material.Metal,
		box = Color3.fromRGB(150, 100, 64),
		boxMat = Enum.Material.WoodPlanks,
		light = Color3.fromRGB(255, 196, 110),
	},
	{
		name = "Workshop",
		planks = { Color3.fromRGB(160, 112, 70), Color3.fromRGB(138, 96, 60) },
		deck = Enum.Material.Wood,
		frame = Color3.fromRGB(86, 88, 94),
		frameMat = Enum.Material.Metal,
		accent = Color3.fromRGB(180, 130, 60),
		accentMat = Enum.Material.Metal,
		box = Color3.fromRGB(96, 98, 104),
		boxMat = Enum.Material.DiamondPlate,
		light = Color3.fromRGB(255, 210, 150),
	},
	{
		name = "Glass house",
		planks = { Color3.fromRGB(240, 228, 206), Color3.fromRGB(226, 212, 188) },
		deck = Enum.Material.WoodPlanks,
		frame = Color3.fromRGB(244, 244, 244),
		frameMat = Enum.Material.SmoothPlastic,
		accent = Color3.fromRGB(190, 230, 250),
		accentMat = Enum.Material.Glass,
		box = Color3.fromRGB(236, 236, 236),
		boxMat = Enum.Material.SmoothPlastic,
		light = Color3.fromRGB(255, 240, 210),
	},
	{
		name = "Modern farm",
		planks = { Color3.fromRGB(150, 156, 164), Color3.fromRGB(132, 138, 146) },
		deck = Enum.Material.DiamondPlate,
		frame = Color3.fromRGB(70, 74, 80),
		frameMat = Enum.Material.Metal,
		accent = Color3.fromRGB(210, 214, 220),
		accentMat = Enum.Material.Metal,
		box = Color3.fromRGB(60, 120, 200),
		boxMat = Enum.Material.SmoothPlastic,
		light = Color3.fromRGB(255, 230, 170),
		trim = Color3.fromRGB(255, 220, 140),
	},
	{
		name = "Tech",
		planks = { Color3.fromRGB(70, 76, 90), Color3.fromRGB(58, 62, 74) },
		deck = Enum.Material.DiamondPlate,
		frame = Color3.fromRGB(40, 44, 54),
		frameMat = Enum.Material.Metal,
		accent = Color3.fromRGB(80, 200, 255),
		accentMat = Enum.Material.Neon,
		box = Color3.fromRGB(46, 50, 60),
		boxMat = Enum.Material.Metal,
		light = Color3.fromRGB(120, 210, 255),
		trim = Color3.fromRGB(80, 200, 255),
	},
	{
		name = "Slime tech",
		planks = { Color3.fromRGB(40, 92, 98), Color3.fromRGB(32, 74, 80) },
		deck = Enum.Material.DiamondPlate,
		frame = Color3.fromRGB(26, 54, 60),
		frameMat = Enum.Material.Metal,
		accent = Color3.fromRGB(120, 255, 150),
		accentMat = Enum.Material.Neon,
		box = Color3.fromRGB(60, 130, 120),
		boxMat = Enum.Material.Glass,
		light = Color3.fromRGB(140, 255, 170),
		trim = Color3.fromRGB(120, 255, 150),
	},
	{
		name = "Grand",
		planks = { Color3.fromRGB(248, 245, 240), Color3.fromRGB(230, 226, 218) },
		deck = Enum.Material.Marble,
		frame = Color3.fromRGB(240, 238, 232),
		frameMat = Enum.Material.Marble,
		accent = Color3.fromRGB(232, 190, 80),
		accentMat = Enum.Material.Foil,
		box = Color3.fromRGB(250, 248, 244),
		boxMat = Enum.Material.Marble,
		light = Color3.fromRGB(255, 220, 140),
		trim = Color3.fromRGB(255, 210, 90),
	},
}
PondStages.Tiers = TIERS

-- The classic stud look (the owner chose it for the whole plot): every built part is Plastic with
-- studs on top, and a tier shows in its colours. Glass, light (Neon), rope (Fabric) and soil
-- (Ground) keep their own material. Shared by AreaStages and PantryStages.
local KEEP = {
	[Enum.Material.Neon] = true,
	[Enum.Material.Glass] = true,
	[Enum.Material.Fabric] = true,
	[Enum.Material.Ground] = true,
}
function PondStages.studLook(p: BasePart, material: Enum.Material?)
	if material and KEEP[material] then
		p.Material = material
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
	else
		p.Material = Enum.Material.Plastic
		p.TopSurface = Enum.SurfaceType.Studs
		p.BottomSurface = Enum.SurfaceType.Inlet
	end
end

local function part(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	colour: Color3,
	material: Enum.Material?,
	shape: Enum.PartType?
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = colour
	p.Anchored = true
	PondStages.studLook(p, material)
	if shape then
		p.Shape = shape
	end
	p.CastShadow = size.Magnitude > 4
	p.Parent = parent
	return p
end

-- an upright cylinder (Roblox cylinders run along X)
local function pole(
	parent: Instance,
	name: string,
	cf: CFrame,
	height: number,
	diameter: number,
	colour: Color3,
	material: Enum.Material?
): Part
	return part(
		parent,
		name,
		Vector3.new(height, diameter, diameter),
		cf * CFrame.Angles(0, 0, math.rad(90)),
		colour,
		material,
		Enum.PartType.Cylinder
	)
end

-- The tier name of a level (the tier its newest part reached).
function PondStages.tierName(level: number): string
	return TIERS[math.clamp(math.ceil(level / 5), 1, #TIERS)].name
end

-- Which tier each of the five parts is at on a level (0: not built yet).
function PondStages.parts(level: number): { number }
	local tier = math.clamp(math.ceil(level / 5), 1, #TIERS)
	local step = level - (tier - 1) * 5
	local out = {}
	for k = 1, 5 do
		if tier == 1 then
			out[k] = if k <= step then 1 else 0
		else
			out[k] = if k <= step then tier else tier - 1
		end
	end
	return out
end

-- THE PIER'S OWN ERAS (the Dock landmark): rustic wood, painted wood, timber on stone with iron, black steel with
-- brass and green light, marble and gold.
local STONE_PIER = table.clone(TIERS[3])
STONE_PIER.accent = Color3.fromRGB(60, 60, 66)
STONE_PIER.accentMat = Enum.Material.Metal
local STEEL_PIER: Tier = {
	name = "Slime-tech steel",
	planks = { Color3.fromRGB(96, 102, 114), Color3.fromRGB(78, 84, 96) },
	deck = Enum.Material.DiamondPlate,
	frame = Color3.fromRGB(40, 44, 50),
	frameMat = Enum.Material.Metal,
	accent = Color3.fromRGB(224, 170, 70),
	accentMat = Enum.Material.Metal,
	box = Color3.fromRGB(52, 56, 64),
	boxMat = Enum.Material.Metal,
	light = Color3.fromRGB(140, 255, 170),
	trim = Color3.fromRGB(120, 255, 150),
}
local DOCK: { Tier } = { TIERS[1], TIERS[2], STONE_PIER, STEEL_PIER, TIERS[10] }

-- Which era each of the pier's five parts is at on a level (0: not built yet).
local function dockParts(level: number): { number }
	local era = math.clamp(math.ceil(level / 10), 1, #DOCK)
	local step = level - (era - 1) * 10
	local second = if step >= 2 then era else era - 1
	return { era, second, if step >= 3 then era else era - 1, second, second }
end

-- The pond grows as well as the dock (the owner, 2026-10-28: "the fishing area is more than the dock;
-- the lawn round the pond may be used, and the pond may grow"), never smaller again: a lobe on its
-- left at 21 and one on its right at 41 (area-local x, z, radius, from which level), carved out of the
-- stud floor and filled with real water like the level-1 pond (tools/map/pond_water_l1). The circles are
-- Config.Village.Pond's (three times the old water, the owner 2026-11-17: the new water lies BEHIND the old pond, so
-- everything placed on the front bank below keeps its numbers).
local LOBES = Config.Village.Pond.Lobes
local GROW = Config.Village.Pond.Grow
local DOCK_X = -3 -- the dock's line in the area (AreaUpgrade's DOCK_X)
local WATER_Y = -2.3 -- the water's surface in the area's frame
local JETTY_Y = -1 -- the small jetty's planks, down on the sand step (the owner: touching the ground)
-- Life round the pond, growing each era and never taken away (kit model, x, z, real height, the
-- widest it may be, turn, from which level, lift): a bench on the bank; a net rack by the bank path;
-- a cooler by the jetty on the new left lobe (the Dock ladder's level 25); a glowing buoy in the right lobe.
-- (No rods or reels: the owner, 2026-10-28. The shed, the paths, the fishing spot and the back bank are built
-- from parts in `build`; the boathouse, the lighthouse and the boat are Boathouse.luau.)
local SHORE: { { any } } = {
	{ "LogBench", 8.5, -12, 1.8, 4.6, 180, 1 },
	{ "NetRack", 7.6, -18.8, 3.2, 3.4, 0, 11 }, -- (by the path, its nets to the way in)
	{ "FishCooler", 18.6, -8.6, 2, 2, 0, 25 },
	{ "CrystalBuoy", -14.5, -3.5, 3, 1.4, 0, 41, WATER_Y - 0.8 },
}

-- room kept clear of scenery for what `build` makes from parts (x, z, radius, from which level)
local CLEAR = {
	{ 21, -25, 5.5, 11 },
	{ 10.4, -19.5, 6, 11 },
	{ 20.2, -15.6, 2.5, 21 },
	{ -16.4, -15.6, 2.5, 1 },
	{ -18.2, -19, 2.5, 41 },
	{ Config.WorkPlaces.FishRock.x, Config.WorkPlaces.FishRock.z, 4, 1 }, -- the blue rock
	{ Config.WorkPlaces.FishBin[1], Config.WorkPlaces.FishBin[2], 3, 1 }, -- the fish bin
}

-- Where the water is and may come (area-local x, z, radius: the level-1 lobes; the grown ones with their level), read by
-- tools/map/check_village_trees.luau so no scenery tree or bush ever stands in it.
PondStages.Lobes = LOBES
PondStages.Grow = GROW

-- Does the scenery model standing at area-local (x, z) go at this level (grow removes it): the water or its sand steps come to it, the
-- shore life or the parts built here (CLEAR) need its room. Also read by tools/map/check_village_trees.luau (at the top level).
function PondStages.clears(x: number, z: number, level: number): boolean
	for _, g in GROW do
		if level >= g[4] and Vector2.new(x - g[1], z - g[2]).Magnitude < g[3] + 2.5 then
			return true
		end
	end
	for _, s in SHORE do
		if level >= s[7] and Vector2.new(x - s[2] * PK, z - s[3] * PK).Magnitude < s[5] / 2 + 2 then
			return true
		end
	end
	-- (and anything left standing over a lowered sand step or the water: it would float)
	local best = math.huge
	for _, l in LOBES do
		best = math.min(best, Vector2.new(x - l[1], z - l[2]).Magnitude - l[3])
	end
	for _, g in GROW do
		if level >= g[4] then
			best = math.min(best, Vector2.new(x - g[1], z - g[2]).Magnitude - g[3])
		end
	end
	if best < 2.6 then
		return true
	end
	for _, c in CLEAR do
		if level >= c[4] and Vector2.new(x - c[1], z - c[2]).Magnitude < c[3] then
			return true
		end
	end
	return false
end

-- Grows the pond to `level` (its lobes from GROW, once each) and clears the scenery standing where
-- the water and the shore life come. `pond` is the area model, `frame` its frame at the ground's top.
function PondStages.grow(pond: Instance, frame: CFrame, level: number)
	local plot: Instance = pond.Parent or pond
	local lawn: Instance = plot:FindFirstChild("StudLawn") or pond
	local nature: Instance = pond:FindFirstChild("Nature") or pond
	for i, g in GROW do
		if level >= g[4] and not pond:GetAttribute("Lobe" .. i) then
			pond:SetAttribute("Lobe" .. i, true)
			local function dist(x: number, z: number): number
				local best = math.huge
				for _, l in LOBES do
					best = math.min(best, Vector2.new(x - l[1], z - l[2]).Magnitude - l[3])
				end
				for k = 1, i do
					local l = GROW[k]
					best = math.min(best, Vector2.new(x - l[1], z - l[2]).Magnitude - l[3])
				end
				return best
			end
			-- the floor's fine tiles: gone over the water, two sand steps at its bank
			local top = frame.Position.Y
			for _, t in lawn:GetChildren() do
				if t:IsA("BasePart") and t.Name == "Tile" and t.Size.X < 3 then
					local q = frame:PointToObjectSpace(t.Position)
					if Vector2.new(q.X - g[1], q.Z - g[2]).Magnitude < g[3] + 3 then
						local d = dist(q.X, q.Z)
						if d <= 0 then
							t:Destroy()
						elseif d < 2.4 then
							t.Color = Color3.fromRGB(232, 206, 142)
							local drop = if d < 1.2 then 1.6 else 0.8
							t.Position = Vector3.new(t.Position.X, top - drop - t.Size.Y / 2, t.Position.Z)
						end
					end
				end
			end
			-- real water, as the level-1 pond's lobes
			local terrain = workspace.Terrain
			local c = (frame * CFrame.new(g[1], 0, g[2])).Position
			local flat = CFrame.new(c.X, 0, c.Z)
			local surface = top - 0.3
			terrain:FillCylinder(flat + Vector3.new(0, surface - 8, 0), 4, g[3], Enum.Material.Sand)
			terrain:FillCylinder(flat + Vector3.new(0, surface - 3, 0), 6, g[3] + 1, Enum.Material.Air)
			terrain:FillCylinder(flat + Vector3.new(0, surface - 3, 0), 6, g[3] + 1, Enum.Material.Water)
		end
	end
	-- the scenery where water or shore life now is (the lilies stay, they float)
	for _, n in nature:GetChildren() do
		if n:IsA("Model") and n.Name ~= "WaterLily" then
			local q = frame:PointToObjectSpace(n:GetPivot().Position)
			if PondStages.clears(q.X, q.Z, level) then
				n.Parent = nil
			end
		end
	end
end

-- how many slimes can fish at a level
local function spots(level: number): number
	if level >= 31 then
		return 4
	elseif level >= 21 then
		return 3
	elseif level >= 11 then
		return 2
	end
	return 1
end

-- The dock for one level, built along +Z from the pond's shore at `cell` (y = the ground's top).
-- showcase = true also lays a grass slab, painted water and a label (the floating showcase).
function PondStages.build(level: number, cell: CFrame, showcase: boolean?): Model
	local at = dockParts(level)
	local m = Instance.new("Model")
	m.Name = "PondStage"
	m:SetAttribute("Level", level)

	if showcase then
		local slab = part(
			m,
			"Ground",
			Vector3.new(44, 2, 44),
			cell * CFrame.new(0, -1, -2),
			Color3.fromRGB(104, 178, 62),
			Enum.Material.Plastic
		)
		slab.TopSurface = Enum.SurfaceType.Studs
		local water = { Color3.fromRGB(96, 196, 235), Color3.fromRGB(56, 156, 222), Color3.fromRGB(34, 118, 204) }
		for t, r in { 15, 12.5, 9.5 } do
			local d = part(
				m,
				"Water",
				Vector3.new(0.1, r * 2, r * 2),
				cell * CFrame.new(0, 0.04 + t * 0.01, 2) * CFrame.Angles(0, 0, math.rad(90)),
				water[t],
				nil,
				Enum.PartType.Cylinder
			)
			d.CastShadow = false
		end
	end

	-- 1 the deck: planks across, two beams and posts down into the water
	local t = DOCK[at[1]]
	local i = 0
	local z = Z0
	while z < Z1 do
		i += 1
		part(
			m,
			"Plank",
			Vector3.new(WIDTH, 0.5, 1.4),
			cell * CFrame.new(0, DECK_Y, z + 0.7),
			t.planks[(i % 2) + 1],
			t.deck
		)
		z += 1.52
	end
	for _, s in { -1, 1 } do
		part(
			m,
			"Beam",
			Vector3.new(0.6, 0.6, Z1 - Z0),
			cell * CFrame.new(s * 2.2, DECK_Y - 0.55, (Z0 + Z1) / 2),
			t.frame,
			t.frameMat
		)
		for _, pz in { Z0 + 0.6, (Z0 + Z1) / 2, Z1 - 0.6 } do
			pole(m, "Post", cell * CFrame.new(s * (WIDTH / 2 - 0.4), DECK_Y - 2, pz), 4, 1, t.frame, t.frameMat)
		end
	end

	-- 2 rails along both sides, open over the last five studs where the slimes fish
	if at[2] > 0 then
		local r = DOCK[at[2]]
		local zr0, zr1 = Z0 + 0.6, Z1 - 5
		for _, s in { -1, 1 } do
			local x = s * (WIDTH / 2 - 0.3)
			for k = 0, 4 do
				local pz = zr0 + (zr1 - zr0) * k / 4
				part(
					m,
					"RailPost",
					Vector3.new(0.4, 1.8, 0.4),
					cell * CFrame.new(x, DECK_Y + 1.15, pz),
					r.frame,
					r.frameMat
				)
			end
			part(
				m,
				"Rail",
				Vector3.new(0.35, 0.3, zr1 - zr0 + 0.4),
				cell * CFrame.new(x, DECK_Y + 2.1, (zr0 + zr1) / 2),
				r.accent,
				r.accentMat
			)
			part(
				m,
				"RailLow",
				Vector3.new(0.25, 0.2, zr1 - zr0),
				cell * CFrame.new(x, DECK_Y + 1.1, (zr0 + zr1) / 2),
				r.frame,
				r.frameMat
			)
			-- The rail's filling, an era its own way of building (the owner, 2026-11-17: the pier keeps its size and is
			-- built again in each era's materials, finer where it can be): the rustic one stays two bare rails; painted
			-- pickets; an iron bar under stone caps; two steel bars on brass shoes; marble balusters under gold balls.
			local era = at[2]
			local mid = cell * CFrame.new(x, DECK_Y + 1.6, (zr0 + zr1) / 2)
			if era == 2 or era == 5 then
				local n = math.floor((zr1 - zr0) / 1.1)
				for k = 1, n - 1 do
					-- (none where a post stands: the posts are at every quarter)
					if math.abs((k / n * 4 + 0.5) % 1 - 0.5) > 0.3 / (n / 4) then
						local cf = cell * CFrame.new(x, DECK_Y + 1.6, zr0 + (zr1 - zr0) * k / n)
						if era == 2 then
							part(m, "Picket", Vector3.new(0.14, 0.9, 0.34), cf, r.frame, r.frameMat)
						else
							pole(m, "Baluster", cf, 0.9, 0.32, r.frame, r.frameMat)
						end
					end
				end
			elseif era == 3 then
				local bar = part(m, "RailBar", Vector3.new(0.14, 0.14, zr1 - zr0), mid, r.accent, r.accentMat)
				bar.CastShadow = false
			elseif era == 4 then
				for _, dy in { -0.2, 0.2 } do
					local bar = part(
						m,
						"RailBar",
						Vector3.new(0.12, 0.12, zr1 - zr0),
						mid * CFrame.new(0, dy, 0),
						r.frame,
						r.frameMat
					)
					bar.CastShadow = false
				end
			end
			if era >= 3 then
				for k = 0, 4 do
					local pz = zr0 + (zr1 - zr0) * k / 4
					if era == 3 then
						part(
							m,
							"PostCap",
							Vector3.new(0.7, 0.22, 0.7),
							cell * CFrame.new(x, DECK_Y + 2.36, pz),
							r.frame,
							r.frameMat
						)
					elseif era == 4 then
						part(
							m,
							"PostShoe",
							Vector3.new(0.62, 0.22, 0.62),
							cell * CFrame.new(x, DECK_Y + 0.36, pz),
							r.accent,
							r.accentMat
						)
					else
						part(
							m,
							"PostBall",
							Vector3.new(0.62, 0.62, 0.62),
							cell * CFrame.new(x, DECK_Y + 2.56, pz),
							r.accent,
							r.accentMat,
							Enum.PartType.Ball
						)
					end
				end
			end
		end
	end

	-- 3 lamps at both ends of the dock
	if at[3] > 0 then
		local l = DOCK[at[3]]
		for _, pz in { Z0 + 0.4, Z1 - 5.2 } do
			for _, s in { -1, 1 } do
				local base = cell * CFrame.new(s * (WIDTH / 2 - 0.3), DECK_Y + 0.25, pz)
				pole(m, "LampPost", base * CFrame.new(0, 1.6, 0), 3.2, 0.35, l.frame, l.frameMat)
				local head = part(
					m,
					"Lamp",
					Vector3.new(0.7, 0.8, 0.7),
					base * CFrame.new(0, 3.55, 0),
					l.light,
					Enum.Material.Neon
				)
				head.CastShadow = false
				part(m, "LampCap", Vector3.new(0.95, 0.25, 0.95), base * CFrame.new(0, 4.05, 0), l.accent, l.accentMat)
				local light = Instance.new("PointLight")
				light.Color = l.light
				light.Range = 9
				light.Brightness = 0.8
				light.Parent = head
			end
		end
	end

	-- 4 a bait box by the shore end of the deck
	if at[4] > 0 then
		local b = DOCK[at[4]]
		-- (on the lawn beside the dock's shore end, not on the deck: between the rails it left too narrow a
		-- way for the slimes' path agent, 2026-10-30)
		local base = cell * CFrame.new(WIDTH / 2 + 1.4, 0, Z0 + 1.6)
		part(m, "BaitBox", Vector3.new(1.8, 1, 1.2), base * CFrame.new(0, 0.5, 0), b.box, b.boxMat)
		part(m, "BaitLid", Vector3.new(1.95, 0.2, 1.35), base * CFrame.new(0, 1.1, 0), b.accent, b.accentMat)
		for _, dx in { -0.6, 0.6 } do
			part(m, "BaitBand", Vector3.new(0.15, 1.02, 1.25), base * CFrame.new(dx, 0.5, 0), b.accent, b.accentMat)
		end
	end

	-- 5 bollards with rope at the far end, and light strips in the modern tiers
	if at[5] > 0 then
		local o = DOCK[at[5]]
		for _, s in { -1, 1 } do
			local base = cell * CFrame.new(s * (WIDTH / 2 - 0.5), DECK_Y + 0.25, Z1 - 0.5)
			pole(m, "Bollard", base * CFrame.new(0, 0.5, 0), 1, 0.7, o.frame, o.frameMat)
			pole(m, "BollardCap", base * CFrame.new(0, 1.05, 0), 0.2, 0.9, o.accent, o.accentMat)
			pole(
				m,
				"Rope",
				base * CFrame.new(0, 0.55, 0),
				0.3,
				0.85,
				Color3.fromRGB(226, 196, 140),
				Enum.Material.Fabric
			)
		end
		local trim = o.trim
		if trim then
			for _, s in { -1, 1 } do
				local strip = part(
					m,
					"Trim",
					-- (along the fishing end only: the whole length outshone the pond; ChatGPT's 1st review)
					Vector3.new(0.15, 0.15, 6),
					cell * CFrame.new(s * (WIDTH / 2 + 0.02), DECK_Y, Z1 - 3),
					trim,
					Enum.Material.Neon
				)
				strip.CastShadow = false
			end
		end
	end

	-- the life round the pond (SHORE), in the area's frame (the dock's cell is DOCK_X along it); the
	-- kit placer is the pantry's, handed over by PantryStages (which requires this module)
	local area = cell * CFrame.new(-DOCK_X, 0, 0)
	local place = PondStages.kitPlace

	-- The fishing places (the owner, 2026-10-29): 1 at the dock's far end close to the water, 2 in the
	-- middle of the dock, 3 on the side pier (built from 21, when the third slot opens), 4 on the blue
	-- rock on the bank. A place exists with its slot (spots(level)); a rod stands at each, in a stand beside
	-- it. The markers keep the names the village brain reads (Config.Village.SpotNames.Work).
	local W = Config.WorkPlaces
	local deckTop = DECK_Y + 0.25
	local function mark(k: number, cf: CFrame)
		local mk = part(m, "WorkSpot" .. k, Vector3.new(1.6, 0.2, 1.6), cf, Color3.new(1, 1, 1))
		mk.Transparency = 1
		mk.CanCollide = false
		mk.CanQuery = false
		mk.CanTouch = false
		mk.CastShadow = false
	end
	local open = spots(level)
	if open >= 1 then
		mark(1, cell * CFrame.new(0, deckTop + 0.15, Z1 - W.DockEndInset))
		WorkProps.rodStand(m, cell * CFrame.new(2.1, deckTop, Z1 - 2.6) * CFrame.Angles(0, math.rad(-90), 0))
	end
	if open >= 2 then
		mark(2, cell * CFrame.new(0, deckTop + 0.15, (Z0 + Z1) / 2))
		WorkProps.rodStand(m, cell * CFrame.new(-2.0, deckTop, (Z0 + Z1) / 2 + 0.2) * CFrame.Angles(0, math.rad(90), 0))
	end
	if open >= 3 then
		local pier = W.PierPlace
		mark(3, area * CFrame.new(pier.x, JETTY_Y + 0.25 + 0.15, pier.z))
		WorkProps.rodStand(m, area * CFrame.new(pier.x - 1.0, JETTY_Y + 0.25, pier.z - 1.7))
	end
	-- the blue rock stands from level 1 (scenery); the place on it opens with the fourth slot
	local R = W.FishRock
	local rock = if place then place(m, area, R.model, R.x, R.z, R.height, R.width) else nil
	if rock then
		rock.Name = "FishRock"
		for _, d in rock:GetDescendants() do
			if d:IsA("BasePart") then
				d.Color = Color3.fromRGB(R.tint[1], R.tint[2], R.tint[3])
				d.CanCollide = true
			end
		end
		-- Seated on the bank before anything is put on it (the owner, 2026-10-29: it hung over the pond's rim).
		local holder = rock.Parent
		rock.Parent = workspace
		RockSeat.seat(rock)
		rock.Parent = holder
		local box, size = rock:GetBoundingBox()
		if open >= 4 then
			-- The rock's real surface under a point (the owner, 2026-10-29: the stand hung in the air above the
			-- rock: the bounding box's top is higher than the rock's skin at most points).
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Include
			params.FilterDescendantsInstances = { rock }
			local function onRock(p: Vector3, missY: number): Vector3
				local from = Vector3.new(p.X, box.Position.Y + size.Y, p.Z)
				local hit = workspace:Raycast(from, Vector3.new(0, -size.Y * 2, 0), params)
				return if hit then hit.Position else Vector3.new(p.X, missY, p.Z)
			end
			-- (the stage is not in the world yet while it is built: rays only see the rock while it is)
			local home = rock.Parent
			rock.Parent = workspace
			local top = onRock(box.Position, box.Position.Y + size.Y / 2)
			mark(4, CFrame.new(top + Vector3.new(0, 0.2, 0)))
			local standAt = onRock(top + area.RightVector * 1.1 + area.LookVector * -0.5, top.Y)
			rock.Parent = home
			WorkProps.rodStand(m, CFrame.new(standAt) * area.Rotation)
		end
	elseif open >= 4 then
		-- no kit model yet: the place still opens, on the bank
		mark(4, area * CFrame.new(R.x, 0.5, R.z))
	end

	-- the fish bin outside the pond, beside the path: it holds ten fish (src/client/Bins.client.luau)
	local B = W.FishBin
	WorkProps.bin(
		m,
		area * CFrame.new(B[1], 0, B[2]) * CFrame.Angles(0, math.rad(B[3]), 0),
		"FishBin",
		"fishing",
		WorkProps.Colours.blue,
		WorkProps.Colours.cream,
		Color3.fromRGB(196, 228, 246) -- a bed of ice
	)
	for _, s in SHORE do
		if place and level >= s[7] then
			-- (the bench follows the era like the village's own: log, park, iron, modern, marble)
			local name = if s[1] == "LogBench"
				then ({ "LogBench", "ParkBench", "IronBench", "ModernBench", "MarbleBench" })[math.clamp(
					math.ceil(level / 10),
					1,
					5
				)]
				else s[1]
			local model = place(m, area, name, s[2] * PK, s[3] * PK, s[4], s[5], s[8])
			if model and s[6] ~= 0 then
				local box = model:GetBoundingBox()
				local centre = CFrame.new(box.Position)
				model:PivotTo(centre * CFrame.Angles(0, math.rad(s[6]), 0) * centre:ToObjectSpace(model:GetPivot()))
			end
		end
	end
	-- from 21 a small fishing jetty out into the new left lobe, in the dock's deck tier, two posts and
	-- a bollard at its end
	if level >= 21 then
		local j = DOCK[at[1]]
		local jx, jz0, jz1 = 19.5, -10.5, 0.5 -- (8 studs out: a real second fishing spot)
		local k = 0
		local jz = jz0
		while jz < jz1 do
			k += 1
			part(
				m,
				"JettyPlank",
				Vector3.new(3, 0.5, 1.4),
				area * CFrame.new(jx, JETTY_Y, jz + 0.7),
				j.planks[(k % 2) + 1],
				j.deck
			)
			jz += 1.52
		end
		for _, s in { -1, 1 } do
			for _, pz in { jz1 - 0.6, (jz0 + jz1) / 2 } do
				pole(m, "JettyPost", area * CFrame.new(jx + s * 1.2, JETTY_Y - 2, pz), 4, 0.7, j.frame, j.frameMat)
			end
		end
		pole(m, "JettyBollard", area * CFrame.new(jx + 1, JETTY_Y + 0.75, jz1 - 0.5), 1, 0.6, j.frame, j.frameMat)
	end

	-- The working banks (ChatGPT's 1st pond review): a plank path from the entrance along the front-left
	-- bank to the fishing shed and, from 21, on to the jetty; an open fishing shed at the path's end; a
	-- small fishing spot on the near-right bank from the start (a stool, a two-rod holder over the water,
	-- a bait bucket), moved to the new right lobe's bank at 41; reeds, stones and a half-sunk log on the
	-- back bank from 31. (The boat tied to the dock and the lighthouse are Boathouse.luau's.)
	local wood, woodMat = Color3.fromRGB(176, 128, 84), Enum.Material.Wood
	local dark = Color3.fromRGB(110, 76, 48)
	local rope = Color3.fromRGB(226, 196, 140)
	-- the shed and the bank path follow the Boathouse's era (they stayed a village shed with a red roof
	-- beside the era 4 steel and era 5 marble houses): posts, roof, back wall, path, trim
	-- (colours: post, roof, back, path, path's second plank, trim; then their materials)
	local rgb = Color3.fromRGB
	local M = Enum.Material
	local function shedLook(c: { Color3 }, mt: { Enum.Material })
		return { col = c, mat = mt }
	end
	local SHED_LOOK = {
		[3] = shedLook(
			{ dark, rgb(176, 70, 54), rgb(190, 184, 172), rgb(170, 164, 152), rgb(150, 144, 134), dark },
			{ woodMat, M.Slate, M.Cobblestone, M.Slate, woodMat }
		),
		[4] = shedLook(
			{
				rgb(46, 54, 74),
				rgb(52, 120, 150),
				rgb(70, 80, 104),
				rgb(78, 88, 110),
				rgb(64, 74, 96),
				rgb(110, 220, 120),
			},
			{ M.Metal, M.DiamondPlate, M.Metal, M.DiamondPlate, M.Neon }
		),
		[5] = shedLook(
			{
				rgb(238, 236, 232),
				rgb(44, 66, 150),
				rgb(232, 226, 214),
				rgb(240, 238, 232),
				rgb(214, 210, 200),
				rgb(226, 182, 64),
			},
			{ M.Marble, M.SmoothPlastic, M.Marble, M.Marble, M.Metal }
		),
	}
	local look = SHED_LOOK[math.clamp(math.ceil(level / 10), 1, 5)]
	local function at2(px: number, py: number, pz: number): CFrame
		return area * CFrame.new(px * PK, py, pz * PK) -- (written for the old pond, spread)
	end
	local function plankRun(name: string, x0: number, z0: number, x1: number, z1: number, w: number)
		local a, b = Vector3.new(x0, 0, z0) * PK, Vector3.new(x1, 0, z1) * PK
		local len = (b - a).Magnitude
		local dir = (b - a).Unit
		local n = math.max(1, math.floor(len / 1.1))
		for k = 0, n - 1 do
			local p = a + dir * (len * (k + 0.5) / n)
			part(
				m,
				name,
				Vector3.new(w, 0.12, 0.95),
				area * CFrame.new(p.X, 0.06, p.Z) * CFrame.lookAt(Vector3.zero, dir),
				if look then look.col[4 + k % 2] elseif k % 2 == 0 then wood else Color3.fromRGB(196, 146, 96),
				if look then look.mat[4] else woodMat
			).CastShadow =
				false
		end
	end
	if level >= 11 then
		plankRun("BankPath", -0.6, -15.4, 13, -15.4, 2.6)
	end
	if level >= 15 then -- (the Dock ladder's level 15: the bait stall)
		-- the open fishing shed, turned toward the entrance so its open front, counter and net face the
		-- path and the way in (ChatGPT's 2nd pond review): four posts, a roof sloping to the back, a
		-- back wall, a bait counter at the front with fish on it, a net hung inside, a rod by a post
		local shed = area * CFrame.new(16.2 * PK, 0, -19.2 * PK) * CFrame.Angles(0, math.rad(35), 0) -- its -z: the front
		local function sh(px: number, py: number, pz: number): CFrame
			return shed * CFrame.new(px, py, pz)
		end
		local hw, hd = 3.4, 2.3
		for _, cx in { -hw, hw } do
			for _, cz in { -hd, hd } do
				local h = if cz < 0 then 6.6 else 5.6 -- (high over the open front)
				part(
					m,
					"ShedPost",
					Vector3.new(0.6, h, 0.6),
					sh(cx, h / 2, cz),
					if look then look.col[1] else dark,
					if look then look.mat[1] else woodMat
				)
			end
		end
		part(
			m,
			"ShedRoof",
			Vector3.new(hw * 2 + 1.4, 0.4, hd * 2 + 1.8),
			sh(0, 6.35, 0) * CFrame.Angles(math.atan2(1, hd * 2), 0, 0),
			if look then look.col[2] else Color3.fromRGB(196, 96, 64),
			if look then look.mat[2] else woodMat
		)
		if look then -- (a trim along the roof's front edge, the era's accent)
			part(
				m,
				"ShedRoofTrim",
				Vector3.new(hw * 2 + 1.5, 0.3, 0.3),
				sh(0, 6.35, 0) * CFrame.Angles(math.atan2(1, hd * 2), 0, 0) * CFrame.new(0, 0.1, -(hd + 0.9)),
				look.col[6],
				look.mat[5]
			)
		end
		part(
			m,
			"ShedBack",
			Vector3.new(hw * 2, 5, 0.3),
			sh(0, 2.5, hd),
			if look then look.col[3] else wood,
			if look then look.mat[3] else woodMat
		)
		-- the fish counter (the owner, 2026-10-28: more detail): a plank front with a trim and a foot, a
		-- pale top, a cutting board with a fish and a knife, a basin of water, an ice box of fish at one
		-- end, a crate of fish under the counter, three fish hung from the roof beam, a little fish sign
		local light, ice = Color3.fromRGB(236, 214, 170), Color3.fromRGB(214, 238, 246)
		local fishCols = { Color3.fromRGB(110, 170, 210), Color3.fromRGB(240, 150, 90), Color3.fromRGB(160, 200, 120) }
		local cz = -hd + 0.75
		local function fish(name: string, cf: CFrame, col: Color3, len: number)
			local body = part(m, name, Vector3.new(len, len * 0.38, len * 0.42), cf, col) :: Part
			body.Shape = Enum.PartType.Ball
			local tail = Instance.new("WedgePart")
			tail.Name = name .. "Tail"
			tail.Size = Vector3.new(0.1, len * 0.4, len * 0.3)
			tail.CFrame = cf * CFrame.new(len * 0.55, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
			tail.Color = col
			tail.Anchored = true
			tail.CastShadow = false
			PondStages.studLook(tail, Enum.Material.SmoothPlastic)
			tail.Parent = m
		end
		for k = -2, 2 do -- (planks across the front, with gaps between)
			part(
				m,
				"CounterPlank",
				Vector3.new(1.18, 2.2, 0.22),
				sh(k * 1.22, 1.3, -hd + 0.12),
				if k % 2 == 0 then wood else light,
				woodMat
			)
		end
		part(m, "CounterFoot", Vector3.new(hw * 2 - 0.2, 0.3, 1.5), sh(0, 0.15, cz), dark, woodMat)
		part(m, "CounterTop", Vector3.new(hw * 2 - 0.2, 0.3, 1.5), sh(0, 2.55, cz), light, woodMat)
		part(m, "CounterTrim", Vector3.new(hw * 2 - 0.1, 0.2, 0.25), sh(0, 2.35, -hd + 0.05), dark, woodMat)
		-- the cutting board, a fish on it, a knife beside it
		part(m, "CuttingBoard", Vector3.new(1.6, 0.15, 1), sh(0.4, 2.78, cz), Color3.fromRGB(214, 176, 124), woodMat)
		fish("CounterFish", sh(0.3, 2.98, cz), fishCols[1], 1.2)
		part(
			m,
			"KnifeBlade",
			Vector3.new(0.7, 0.05, 0.16),
			sh(1.45, 2.74, cz + 0.4),
			Color3.fromRGB(200, 206, 214),
			Enum.Material.Metal
		)
		part(m, "KnifeHandle", Vector3.new(0.4, 0.12, 0.14), sh(1.95, 2.76, cz + 0.4), dark, woodMat)
		-- a basin of water at the right end
		part(
			m,
			"Basin",
			Vector3.new(1.4, 0.5, 1.1),
			sh(-2.2, 2.95, cz),
			Color3.fromRGB(150, 156, 166),
			Enum.Material.Metal
		)
		part(m, "BasinWater", Vector3.new(1.2, 0.08, 0.9), sh(-2.2, 3.18, cz), Color3.fromRGB(110, 190, 220)).CastShadow =
			false
		-- the ice box of fish at the left end
		part(m, "IceBox", Vector3.new(1.5, 0.7, 1.2), sh(2.55, 3.05, cz), Color3.fromRGB(70, 130, 200))
		part(m, "Ice", Vector3.new(1.3, 0.1, 1), sh(2.55, 3.4, cz), ice).CastShadow = false
		for k = 1, 3 do
			fish(
				"IcedFish",
				sh(2.25 + k * 0.15, 3.52, cz - 0.4 + k * 0.25) * CFrame.Angles(0, k * 0.5, 0),
				fishCols[k],
				0.7
			)
		end
		-- a crate of fish under the counter, at its open side
		part(m, "FishCrate", Vector3.new(1.4, 0.7, 1), sh(hw + 0.9, 0.35, -hd + 0.4), wood, woodMat)
		for k = 1, 3 do
			fish(
				"CrateFish",
				sh(hw + 0.6 + k * 0.2, 0.8, -hd + 0.2 + k * 0.15) * CFrame.Angles(0, k, 0),
				fishCols[k],
				0.7
			)
		end
		-- three fish hung on a line under the front of the roof
		part(m, "HangBar", Vector3.new(hw * 2 - 1, 0.15, 0.15), sh(0, 5.8, -hd + 0.4), dark, woodMat)
		for k = -1, 1 do
			part(m, "HangCord", Vector3.new(0.05, 0.6, 0.05), sh(k * 1.3, 5.45, -hd + 0.4), rope, Enum.Material.Fabric)
			fish("HungFish", sh(k * 1.3, 4.85, -hd + 0.4) * CFrame.Angles(0, 0, math.pi / 2), fishCols[k + 2], 0.9)
		end
		-- a little sign on the roof's front edge: a fish on a board
		part(
			m,
			"SignBoard",
			Vector3.new(2.4, 0.9, 0.15),
			sh(0, 6.95, -hd - 0.95) * CFrame.Angles(-0.25, 0, 0),
			light,
			woodMat
		)
		fish("SignFish", sh(0, 6.95, -hd - 1.05) * CFrame.Angles(-0.25, 0, 0), fishCols[1], 1.3)
		part(
			m,
			"ShedRod",
			Vector3.new(0.12, 5, 0.12),
			sh(hw - 0.4, 2.6, hd - 0.5) * CFrame.Angles(-0.15, 0, -0.15),
			dark,
			woodMat
		)
	end
	if level >= 21 then
		plankRun("BankPath", 13, -15.4, 15, -9.4, 2.6)
	end
	-- the near-right fishing spot: a stool and a bait bucket on a worn pad (the slimes bring their own
	-- rods); on the new right lobe's bank from 41
	local fx, fz, toward = -12.6, -12, Vector3.new(-9, 0, 2)
	if level >= 41 then
		fx, fz, toward = -14, -14.6, Vector3.new(-14, 0, -5)
	end
	local face = (toward - Vector3.new(fx, 0, fz)).Unit
	local base = at2(fx, 0, fz) * CFrame.lookAt(Vector3.zero, face)
	part(m, "SpotPad", Vector3.new(3.4, 0.08, 3.4), base * CFrame.new(0, 0.04, 0), Color3.fromRGB(214, 190, 140)).CastShadow =
		false
	part(m, "Stool", Vector3.new(1.3, 0.4, 1.3), base * CFrame.new(-0.9, 1.9, 0.5), wood, woodMat)
	for _, o in { { -1.4, 0 }, { -0.4, 0 }, { -1.4, 1 }, { -0.4, 1 } } do
		part(m, "StoolLeg", Vector3.new(0.25, 1.7, 0.25), base * CFrame.new(o[1], 0.85, o[2]), dark, woodMat)
	end
	if place and level < 41 then
		place(m, area, "FishBucket", fx * PK + face.Z * 2.4, fz * PK - face.X * 2.4, 1.8, 1.5, 0)
	end
	-- the side banks, left natural: reeds, round stones at the water's edge, a log half sunk
	if level >= 31 then
		local reedGreen, cattail = Color3.fromRGB(96, 150, 70), Color3.fromRGB(120, 76, 46)
		-- (they stood on the old pond's back bank, open water since the pond grew: now at the water's edge on the back
		-- lobes' outer sides, clear of the lobes that come at 21 and 41. Real studs: at2 spreads by PK, so they are
		-- written divided by it.)
		for c, r in { { -35, 20.3 }, { -33.1, 16.5 }, { 36.7, 21.1 } } do
			for k = 0, 4 do
				local ang = k * 1.3 + c
				local px, pz = r[1] + math.cos(ang) * 0.6, r[2] + math.sin(ang) * 0.5
				local h = 2.4 + (k % 3) * 0.4
				part(
					m,
					"Reed",
					Vector3.new(0.5, h, 0.1), -- (a broad blade, not a thin line)
					at2(px, WATER_Y + h / 2 + 0.3, pz) * CFrame.Angles(0, ang, (k - 2) * 0.1),
					reedGreen,
					Enum.Material.SmoothPlastic
				).CastShadow =
					false
				if k % 2 == 0 then
					part(
						m,
						"Cattail",
						Vector3.new(0.45, 0.9, 0.45),
						at2(px, WATER_Y + h + 0.45, pz),
						cattail,
						Enum.Material.SmoothPlastic
					).CastShadow =
						false
				end
			end
		end
		for k, st in { { -36.3, 21.5, 0.9 }, { -31.8, 13.6, 0.6 }, { 35.8, 17.5, 0.8 } } do
			local stone = part(
				m,
				"BankStone",
				Vector3.new(st[3] * 1.4, st[3], st[3] * 1.2),
				at2(st[1], WATER_Y + 0.2, st[2]) * CFrame.Angles(0, k, 0),
				Color3.fromRGB(150, 146, 140),
				Enum.Material.Slate
			) :: Part
			stone.Shape = Enum.PartType.Ball
		end
		-- (a round log, one end up on the sand step, the other dipping into the water)
		local sunk = part(
			m,
			"SunkLog",
			Vector3.new(5, 1.1, 1.1),
			at2(32, WATER_Y + 0.1, 13.7) * CFrame.Angles(0, 0.5, 0.12),
			Color3.fromRGB(130, 92, 58),
			woodMat
		) :: Part
		sunk.Shape = Enum.PartType.Cylinder
	end
	-- (the lighthouse that stood in the back corner from 41 is the Dock landmark's now: Boathouse.luau)
	if level >= 41 then
		-- the buoy floats on a dark ring so it reads against the bright water
		local float = part(
			m,
			"BuoyFloat",
			Vector3.new(0.5, 2.4, 2.4),
			at2(-14.5, WATER_Y + 0.15, -3.5) * CFrame.Angles(0, 0, math.pi / 2),
			Color3.fromRGB(40, 60, 80)
		) :: Part
		float.Shape = Enum.PartType.Cylinder
	end

	if showcase then
		local tag = part(m, "Label", Vector3.new(14, 3, 0.4), cell * CFrame.new(0, 9, -24), Color3.new(1, 1, 1))
		tag.Transparency = 1
		tag.CanCollide = false
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Front
		gui.CanvasSize = Vector2.new(560, 120)
		local text = Instance.new("TextLabel")
		text.Size = UDim2.fromScale(1, 1)
		text.BackgroundTransparency = 1
		text.TextScaled = true
		text.Font = Enum.Font.FredokaOne
		text.TextColor3 = Color3.new(1, 1, 1)
		text.TextStrokeTransparency = 0.3
		text.Text = string.format("Level %d · %s", level, PondStages.tierName(level))
		text.Parent = gui
		gui.Parent = tag
	end
	return m
end

return PondStages
