--!strict
-- The village's civic buildings: the town hall, the inn, the bandstand and the forge (the owner's sheets
-- docs/areas/village-v2/*-ref-sheet.jpg, approved 2026-11-24; Blender bodies tools/blender/village_*.py; their spots
-- Config.VillagePlan). VillageFarm builds them into the village's layer. The owner, 2026-11-24:
--   * each stands just outside the ring road, its front turned to the central circle, in a gap between two landmarks'
--     yards, so none hides a landmark;
--   * they wear the six landmarks' own era looks (Granary.look: one colour and one material a part an era), matte: no
--     shiny plastic; a chimney is masonry of its own, dark stone or red brick;
--   * players and slimes cannot walk through them: an invisible solid stands in each (the slimes' path planner keeps
--     out of solids too);
--   * a few things round each, as a real house has them: two flower pots at the door, a bench, a lamp, a tree.
-- Real sizes (1 m = 2.86 studs): a flower pot 0.9 m, a bench 0.6-1 m, a lamp post 3-3.5 m, a shade tree half its house's height, 6 m at least.
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local BreedingStages = require(script.Parent.BreedingStages)
local Granary = require(script.Parent.Granary)
local PantryStages = require(script.Parent.PantryStages)
local VillageGreenery = require(script.Parent.VillageGreenery)

local ServerStorage = game:GetService("ServerStorage")

local VillageCivic = {}

local P = Config.VillagePlan
local Mat = Enum.Material
local C = Color3.fromRGB
local M = 2.86
local NAMES = { "TownHall", "Inn", "Bandstand", "Forge" }
-- each one's footprint (studs): across its front, front to back (measured on the models, eaves and steps in)
local SIZE: { [string]: { number } } =
	{ TownHall = { 45, 39 }, Inn = { 36, 34 }, Bandstand = { 23, 25 }, Forge = { 39, 30 } }

-- the way in (its middle across the front, the pots' distance either side of it and how far out they stand; studs).
-- The Inn's door is at -6.5 (6.6 had put its pots round the bay window, one cut into its stone base): its pots stand
-- clear of its porch's angled sides and the bay, measured by rays on every era's model
local DOOR: { [string]: { number } } =
	{ TownHall = { 0, 8.5, -1.6 }, Inn = { -6.5, 8.5, -3.5 }, Bandstand = { 0, 4.6, -1.6 }, Forge = { 0, 9, -1.6 } }

-- the era props round them (VillageStages' own, at its heights)
local POTS = { "PropPotClay", "PropPotBarrel", "PropPotStone", "PropPotCrown", "PropPotUrn" }
local BENCHES = { "LogBench", "ParkBench", "IronBench", "PfParkBench", "MarbleBench" }
local BENCH_HEIGHT = { 1.8, 2.7, 2.7, 2.7, 2.8 }
local BENCH_FOOT = { 4.4, 4.4, 4.4, 5.2, 4.4 }
local LAMPS = { "PropLampWood", "PropLampPainted", "PropLampStone", "PropLampTech", "PropLampRoyal" }
local LAMP_HEIGHT = { 8.6, 9, 9.2, 9.6, 10 }
local BEDS = { "PropPlanterWood", "PropPlanterRiveted", "PropPlanterStone", "PropPlanterCrown", "PropPlanterRoyal" }

-- The colours: a slot's colour and material an era, from the landmarks' looks. Shiny plastic becomes plaster.
local function matte(m: Enum.Material?, fallback: Enum.Material): Enum.Material
	if m == nil or m == Mat.SmoothPlastic or m == Mat.Plastic then
		return fallback
	end
	return m
end
local PALETTE: { [string]: { [number]: { any } } } = {}
local function set(slot: string, era: number, colour: Color3, material: Enum.Material)
	PALETTE[slot] = PALETTE[slot] or {}
	PALETTE[slot][era] = { colour, material }
end
-- (a chimney: dark fieldstone, red brick, dark stone, red brick, dark granite)
local CHIMNEY: { { any } } = {
	{ C(92, 88, 86), Mat.Cobblestone },
	{ C(158, 70, 52), Mat.Brick },
	{ C(84, 80, 80), Mat.Cobblestone },
	{ C(168, 80, 58), Mat.Brick },
	{ C(70, 70, 76), Mat.Granite },
}
for e = 1, 5 do
	local L = Granary.look(e)
	local mats = L.mats :: { [string]: Enum.Material }
	set("Straw", e, L.roof, Mat.Sand)
	set("Tiles", e, L.roof, Mat.Plaster) -- (the tiles are modelled: a tile texture over them drew them twice)
	set("Wood", e, L.beam, matte(mats.beam, Mat.Wood))
	set("Trim", e, L.frame, if e >= 4 then Mat.Metal else Mat.Wood)
	-- (the glasshouse era's walls are glass: a civic building's rendered parts are pale plaster, its walls brick)
	set(
		"Paint",
		e,
		if e == 4 then C(232, 226, 214) else L.wall,
		if e == 4 then Mat.Plaster else matte(mats.wall, Mat.Plaster)
	)
	set(
		"Stone",
		e,
		if e == 3 then L.lower else L.stone,
		if e == 3 then Mat.Limestone else matte(mats.stone, Mat.Cobblestone)
	)
	set("Clay", e, L.lower, Mat.Brick)
	set("Chimney", e, CHIMNEY[e][1], CHIMNEY[e][2])
	set("Egg2", e, L.roof, Mat.Fabric) -- (the banners: cloth in the era's roof colour)
	set("Bloom", e, C(250, 110, 150), Mat.Fabric)
	set("Bloom2", e, C(255, 212, 84), Mat.Fabric)
	set("Leaf", e, C(84, 150, 62), Mat.LeafyGrass)
	set("Leaf2", e, C(60, 120, 52), Mat.LeafyGrass)
	set("Soil", e, C(92, 66, 46), Mat.Ground)
end

-- The bar terrace wears the Inn's colours, but its awnings, parasol and table cloths matte plaster: Fabric on such wide
-- faces read as dark sacking in Play (2026-12-03), the red and cream stripes as red and charcoal.
local BAR_PALETTE: { [string]: { [number]: { any } } } = table.clone(PALETTE)
BAR_PALETTE.Canvas, BAR_PALETTE.Teal = {}, {}
for e = 1, 5 do
	BAR_PALETTE.Canvas[e] = { C(245, 236, 215), Mat.Plaster }
	BAR_PALETTE.Teal[e] = { C(70, 150, 140), Mat.Plaster }
end

-- the bar's string lights: warm white and amber, a tavern's
local BAR_BULBS = { C(255, 226, 160), C(255, 180, 90) }

type Site = { name: string, foot: Vector3, yaw: number, step: number }

-- where each one stands that is up at this level: its name, front-centre foot, the way it turns (degrees) and its step
local function sites(has: (number) -> boolean): { Site }
	local out: { Site } = {}
	for _, name in NAMES do
		local c = (P :: any)[name] :: { number }
		if has(c[4]) then
			table.insert(out, { name = name, foot = Vector3.new(c[1], 0, c[2]), yaw = c[3], step = c[4] })
		end
	end
	return out
end

-- The Inn's bar terrace's frame in `frame`: the middle of its counter's front edge on the ground, turned as the Inn, the
-- guests' side at -Z (Config.Inn.Bar; the guests' seats Config.Inn.Seats are in it).
function VillageCivic.bar(frame: CFrame): CFrame
	local c, b = P.Inn, Config.Inn.Bar
	return frame * CFrame.new(c[1], 0, c[2]) * CFrame.Angles(0, math.rad(c[3]), 0) * CFrame.new(b[1], 0, -b[2])
end

-- The land they hold (squares to the plot, { x0, x1, z0, z1 }): nothing else of the village is set there.
function VillageCivic.zones(has: (number) -> boolean, z: { { number } })
	for _, s in sites(has) do
		local a = math.rad(s.yaw)
		local back = Vector3.new(math.sin(a), 0, math.cos(a))
		local size = SIZE[s.name]
		local mid = s.foot + back * size[2] / 2
		local half = math.max(size[1], size[2]) / 2 + 6 -- (its pots, bench, lamp and tree round it)
		table.insert(z, { mid.X - half, mid.X + half, mid.Z - half, mid.Z + half })
	end
	if has(P.Inn[4]) then
		-- (at its real size the terrace reaches 11.1 either side and from 8 before the counter to 7.5 behind it, turned
		-- 24 degrees; it is built Config.Inn.Scale times that)
		local k = Config.Inn.Scale
		local mid = (VillageCivic.bar(CFrame.identity) * CFrame.new(0, 0, -0.3 * k)).Position
		table.insert(z, { mid.X - 14 * k, mid.X + 14 * k, mid.Z - 14 * k, mid.Z + 14 * k })
	end
end

-- an invisible solid in `m` at `cf` (players and the slimes' path planner keep out of it)
local function solid(m: Instance, name: string, size: Vector3, cf: CFrame, shape: Enum.PartType?)
	local p = Instance.new("Part")
	p.Name = name
	if shape then
		p.Shape = shape
	end
	p.Size = size
	p.CFrame = cf
	p.Anchored = true
	p.Transparency = 1
	p.CanCollide = true
	p.CanTouch = false
	p.CastShadow = false
	p.Parent = m
end

-- A festoon of lights from `a` to `b` (world points, the cord's ends) into `m`: a cord sagging `sag` at its middle, a
-- bulb every 1.6 studs in `colours` in turn after the `n`th, and (`lit`, a few only for cheap phones) one light at its
-- middle. Returns the last bulb's n, so the next festoon carries the colours on. (The village fair's and the Inn's.)
function VillageCivic.festoon(
	m: Instance,
	a: Vector3,
	b: Vector3,
	sag: number,
	colours: { Color3 },
	n: number,
	lit: boolean
): number
	local function point(t: number): Vector3
		return a:Lerp(b, t) - Vector3.new(0, sag * 4 * t * (1 - t), 0)
	end
	local segs = 8
	local first: BasePart? = nil
	for k = 1, segs do
		local p0, p1 = point((k - 1) / segs), point(k / segs)
		local cord = PantryStages.part(
			m,
			"FestoonCord",
			Vector3.new(0.06, 0.06, (p1 - p0).Magnitude),
			CFrame.lookAt((p0 + p1) / 2, p1),
			C(60, 55, 50),
			Mat.SmoothPlastic
		)
		cord.CanCollide = false
		cord.CastShadow = false
		first = first or cord
	end
	local count = math.floor((b - a).Magnitude / 1.6)
	for k = 1, count - 1 do
		n += 1
		local bulb = PantryStages.part(
			m,
			"FestoonBulb",
			Vector3.new(0.32, 0.32, 0.32),
			CFrame.new(point(k / count) - Vector3.new(0, 0.3, 0)),
			colours[n % #colours + 1],
			Mat.Neon
		) :: Part
		bulb.Shape = Enum.PartType.Ball
		bulb.CanCollide = false
		bulb.CastShadow = false
		bulb:AddTag("Twinkle") -- (client/FairTwinkle)
	end
	if lit and first then
		local mid = Instance.new("Attachment")
		mid.Parent = first
		mid.WorldPosition = point(0.5)
		local light = Instance.new("PointLight")
		light.Color = C(255, 210, 150)
		light.Range = 14
		light.Brightness = 0.7
		light.Parent = mid
	end
	return n
end

-- the model's extents in its own frame `spot` (x across, y up, z front to back)
-- An ivy vine climbing a wall from the ground: `face` stands at the wall's face at its foot, its
-- front away from the wall. A wandering stem with two side branches, the kit's ivy leaf along them
-- by turns either side, smaller as it climbs (the owner, 2026-10-28: the vine made of green slabs
-- was not pretty). The leaf is one generated mesh shared by every copy. (The village walls' and the Inn's.)
function VillageCivic.ivy(parent: Instance, face: CFrame, height: number, seed: number)
	local kit = ServerStorage:FindFirstChild("PropKit")
	if not kit then
		local bundle = ServerStorage:FindFirstChild("Kit")
		kit = bundle and bundle:FindFirstChild("PropKit")
	end
	local src = kit and kit:FindFirstChild("IvyLeaf")
	local leaf = src and src:FindFirstChildWhichIsA("BasePart", true)
	if not leaf then
		return
	end
	local stemColour = Color3.fromRGB(92, 104, 58)
	local rng = Random.new(seed)
	local function stem(a: Vector3, b: Vector3, thick: number)
		local p = PantryStages.part(
			parent,
			"IvyStem",
			Vector3.new(thick, thick, (b - a).Magnitude + thick),
			face * CFrame.lookAt((a + b) / 2, b),
			stemColour,
			Enum.Material.SmoothPlastic
		)
		p.CanCollide = false
		p.CastShadow = false
	end
	local function leafAt(at: Vector3, size: number, turn: number)
		local l = leaf:Clone() :: BasePart
		l.Name = "IvyLeaf"
		l.Size = leaf.Size * (size / math.max(leaf.Size.X, leaf.Size.Y))
		l.CFrame = face * CFrame.new(at) * CFrame.Angles(rng:NextNumber(-0.25, 0.25), 0, turn)
		l.Anchored = true
		l.CanCollide = false
		l.CanTouch = false
		l.CanQuery = false
		l.CastShadow = false
		l.Parent = parent
	end
	-- the stems: points up the wall (x across, y up, z out from the face)
	local function climb(from: Vector3, dir: Vector3, len: number, thick: number, leafSize: number)
		local steps = math.max(2, math.floor(len / 1.15))
		local p = from
		for j = 1, steps do
			local t = j / steps
			local q = from + dir * len * t + Vector3.new(math.sin(t * 5 + seed) * 0.35, 0, 0)
			q = Vector3.new(q.X, q.Y, -0.12)
			stem(p, q, thick * (1 - t * 0.5))
			-- (a pair of leaves at every step, one either side, the upper one smaller)
			for _, side in { -1, 1 } do
				local up = if (j + side) % 4 == 0 then 0.35 else 0
				leafAt(
					q + Vector3.new(side * rng:NextNumber(0.5, 0.8), 0.1 + up, -0.1),
					leafSize * (1.05 - t * 0.4) * rng:NextNumber(0.85, 1.15) * (1 - up),
					side * rng:NextNumber(0.3, 0.9)
				)
			end
			p = q
		end
	end
	climb(Vector3.new(0, 0, -0.12), Vector3.new(0.08, 1, 0).Unit, height, 0.3, 2.1)
	climb(Vector3.new(0.1, height * 0.25, -0.12), Vector3.new(-0.8, 1, 0).Unit, height * 0.5, 0.22, 1.8)
	climb(Vector3.new(0, height * 0.45, -0.12), Vector3.new(0.85, 1, 0).Unit, height * 0.45, 0.2, 1.7)
	-- a few leaves at its root
	for k = -1, 1 do
		leafAt(Vector3.new(k * 0.8, 0.6, -0.2), 2, k * 0.9)
	end
end

-- An iron eye a cord hangs from: a short dark bolt out of a member's face (`spot` on the face, looking out of it) and a
-- ring on its end. Returns the ring's middle, where the cord ends.
local function eye(m: Instance, spot: CFrame): Vector3
	local bolt = PantryStages.part(
		m,
		"FestoonEye",
		Vector3.new(0.14, 0.14, 0.6),
		spot * CFrame.new(0, 0, -0.15),
		C(48, 46, 44),
		Mat.Metal
	)
	local ring = PantryStages.part(
		m,
		"FestoonEye",
		Vector3.new(0.3, 0.3, 0.3),
		spot * CFrame.new(0, 0, -0.45),
		C(48, 46, 44),
		Mat.Metal
	) :: Part
	ring.Shape = Enum.PartType.Ball
	for _, p in { bolt, ring } do
		p.CanCollide = false
		p.CastShadow = false
	end
	return ring.Position
end

local function extents(model: Model, spot: CFrame): (Vector3, Vector3)
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") then
			local h = p.Size / 2
			for _, x in { -1, 1 } do
				for _, y in { -1, 1 } do
					for _, zz in { -1, 1 } do
						local q = spot:PointToObjectSpace((p.CFrame * CFrame.new(h * Vector3.new(x, y, zz))).Position)
						lo, hi = lo:Min(q), hi:Max(q)
					end
				end
			end
		end
	end
	return lo, hi
end

-- The buildings, their solids and the things round them into `m` (frame: the plot's at the ground's top); `eraOf` gives
-- the era look of a building of a step (it takes the new era's at its own step: one building a level).
function VillageCivic.build(m: Instance, frame: CFrame, eraOf: (number) -> number, has: (number) -> boolean)
	for _, s in sites(has) do
		local era = eraOf(s.step)
		local model = BreedingStages.wear(m, frame, era, `{s.name}{era}`, s.foot.X, 0, s.foot.Z, s.yaw, nil, PALETTE)
		if not model then
			continue
		end
		local spot = frame * CFrame.new(s.foot) * CFrame.Angles(0, math.rad(s.yaw), 0)
		local lo, hi = extents(model, spot)
		local w, d = SIZE[s.name][1], SIZE[s.name][2]
		if s.name == "Bandstand" then
			-- its octagon floor (0.8 m up, 6.5 m across) as a drum and its steps as a ramp, so one walks up onto it
			local top = 0.8 * M
			local across = 6.5 * M
			local stairs = math.max(hi.Z - across, 1) -- (the steps lie between the foot and the octagon)
			solid(
				m,
				"BandstandFloor",
				Vector3.new(top, across, across),
				spot * CFrame.new(0, top / 2, stairs + across / 2) * CFrame.Angles(0, 0, math.pi / 2),
				Enum.PartType.Cylinder
			)
			local len = math.sqrt(stairs * stairs + top * top)
			solid(
				m,
				"BandstandSteps",
				Vector3.new(2.2 * M, 0.4, len),
				spot * CFrame.new(0, top / 2 - 0.2, stairs / 2) * CFrame.Angles(-math.atan2(top, stairs), 0, 0) -- (up towards the octagon)
			)
		else
			-- the house's body from its front wall to its back, up to its eaves (the porch and steps before it stay
			-- walkable)
			local z0 = math.max(lo.Z, 0) + 0.3
			local hgt = (hi.Y - lo.Y) * 0.6
			solid(
				m,
				`{s.name}Solid`,
				Vector3.new(hi.X - lo.X - 1.4, hgt, hi.Z - z0 - 0.8),
				spot * CFrame.new((lo.X + hi.X) / 2, hgt / 2, (z0 + hi.Z - 0.8) / 2)
			)
		end

		-- the things round it: two flower pots either side of the way in, a bench and a lamp at its front corners
		-- facing the ring road, a shade tree behind a back corner
		local function at(x: number, z: number): CFrame
			return spot * CFrame.new(x, 0, z)
		end
		local door = DOOR[s.name]
		for _, sx in { -1, 1 } do
			PantryStages.place(m, at(door[1] + sx * door[2], door[3]), POTS[era], 0, 0, 2.6, 2.4)
		end
		PantryStages.place(m, at(-(w / 2 + 4), 3), BENCHES[era], 0, 0, BENCH_HEIGHT[era], BENCH_FOOT[era])
		-- (the lamp at the front corner, inside the house's width: past it the town hall's stood on the avenue)
		-- (its arm, the model's -X side, turned to hang the lantern toward the plaza: the owner, 2026-11-25)
		PantryStages.place(
			m,
			-- (the stone era's lamp hangs its lantern on its other side: it turns a half more)
			at(w / 2 - 3, -2.5) * CFrame.Angles(0, -math.pi / 2 + (if era == 3 then math.pi else 0), 0),
			LAMPS[era],
			0,
			0,
			LAMP_HEIGHT[era],
			5
		)
		-- (a grown shade tree half the house's height, 6 m at least: beside the 17 m town hall a 5 m one read as a bush)
		local tree = math.max(6 * M, (hi.Y - lo.Y) / 2)
		VillageGreenery.tree(m, frame, frame:PointToObjectSpace(at(w / 2 + 5, d - 6).Position), tree)

		if s.name == "Inn" then
			-- the bar terrace before its door, where the wanderers sit (server/Inn), and its counter's solid
			local bar = VillageCivic.bar(frame)
			local I = Config.Inn
			m:SetAttribute("InnEra", era) -- (server/Inn seats the guests on the bar that stands)
			BreedingStages.wear(m, bar, era, `InnBar{era}`, 0, 0, 0, 0, I.Scale, BAR_PALETTE)
			solid(
				m,
				"InnBarCounter",
				Vector3.new(I.Counter[era], I.CounterTop, I.CounterDeep) * I.Scale,
				bar * CFrame.new(0, I.CounterTop * I.Scale / 2, I.CounterDeep * I.Scale / 2)
			)
			-- what a tavern keeps round it: the bar's supplies past the counter's far end at the bar's own scale (they
			-- stand beside its 1.5x barrels; real oak barrels 0.9 m, a crate stack 1 m), and at real size the era's lamp
			-- post (3-3.5 m) over its tables' corner, firewood for the hearth along the Inn's left wall (1.1 m high, 2 m
			-- long), crates and a barrel by its right wall
			local e = I.BarEnd[era] * I.Scale
			local k = I.Scale
			for _, z in { 1.2, -2.9 } do
				local at2 = bar * CFrame.new(e + 3.6, 0, z)
				local barrel = PantryStages.place(m, at2, "Barrel_Oak", 0, 0, 2.6 * k, 2.6 * k)
					or PantryStages.place(m, at2, "WoodBarrel", 0, 0, 2.6 * k, 2.6 * k)
				if barrel then
					barrel.Name = "InnSupply" -- (tools/map/prop_scale rates it at the bar's scale)
				end
			end
			local crate = bar * CFrame.new(e + 3.9, 0, 5.8)
			local crates = PantryStages.place(m, crate, "CrateStack_Wood", 0, 0, 2.9 * k, 2.6 * k)
				or PantryStages.place(m, crate, "CrateStack", 0, 0, 2.6 * k, 2.4 * k)
			if crates then
				crates.Name = "InnSupply"
			end
			-- (its lantern, the model's -X side, toward the tables; the stone era's hangs on its other side)
			PantryStages.place(
				m,
				bar * CFrame.new(e + 3.6, 0, -9) * CFrame.Angles(0, if era == 3 then math.pi else 0, 0),
				LAMPS[era],
				0,
				0,
				LAMP_HEIGHT[era],
				5
			)
			PantryStages.place(m, at(-(w / 2 + 1.4), 14), "FirewoodPile", 0, 0, 3.2, 5.6, nil, true)
			local _ = PantryStages.place(m, at(w / 2 + 1.8, 10), "CrateStack_Wood", 0, 0, 2.9, 2.6)
				or PantryStages.place(m, at(w / 2 + 1.8, 10), "CrateStack", 0, 0, 2.6, 2.4)
			local _ = PantryStages.place(m, at(w / 2 + 1.6, 12.6), "Barrel_Oak", 0, 0, 2.6, 2.6)
				or PantryStages.place(m, at(w / 2 + 1.6, 12.6), "WoodBarrel", 0, 0, 2.6, 2.6)
			-- greenery (the owner, 2026-12-03: "thêm vài chậu cây, bồn hoa, hoa cỏ dây leo"), all real size: ivy 4.2 m
			-- up each of the Inn's side walls near its front, a raised flower bed (1 m high, 1.5 m long) along each side
			-- wall past the firewood and the crates; at the bar two beds against its back with ivy 1.9 m up the back
			-- wall over them (no wall in the first era: no ivy), and two flower pots (0.9 m) at its other end
			for _, sx in { -1, 1 } do
				VillageCivic.ivy(m, at(sx * I.InnWall, 6) * CFrame.Angles(0, -sx * math.pi / 2, 0), 12, 7 + sx)
				PantryStages.place(
					m,
					at(sx * (I.InnWall + 1.5), if sx < 0 then 21 else 18),
					BEDS[era],
					0,
					0,
					2.86,
					3,
					nil,
					true
				)
				local back = bar * CFrame.new(sx * math.abs(I.FestoonBar[era][1][1]) * 0.45, 0, I.BarBack[era])
				PantryStages.place(
					m,
					back * CFrame.new(0, 0, 1.45) * CFrame.Angles(0, math.pi, 0),
					BEDS[era],
					0,
					0,
					2.86,
					4.3
				)
				if era > 1 then
					VillageCivic.ivy(m, back * CFrame.Angles(0, math.pi, 0), 5.5, 11 + sx)
				end
			end
			for _, z in { 1.2, 5.8 } do
				PantryStages.place(m, bar * CFrame.new(-(e + 2.4), 0, z), POTS[era], 0, 0, 2.6, 2.4)
			end
			-- string lights from the bar's two back corner posts to the Inn's floor beam either side of its door (nothing
			-- over the way in), high over the ring road; each end hangs on an iron eye screwed into its member
			for j, x in I.Festoon do
				local post = I.FestoonBar[era][j]
				local from = eye(m, bar * CFrame.new(post[1], post[2], post[3]) * CFrame.Angles(0, math.pi, 0))
				local to = eye(m, at(x, I.FestoonFront) * CFrame.new(0, I.FestoonHeight, 0))
				VillageCivic.festoon(m, from, to, I.FestoonSag, BAR_BULBS, j, true)
			end
		end
	end
end

return VillageCivic
