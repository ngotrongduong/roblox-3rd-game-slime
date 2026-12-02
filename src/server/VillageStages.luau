--!strict
-- The village's 50 levels: the tall fence, the gate, the paths and the plaza (the owner, 2026-10-28:
-- the fence and the gate must grow with the village, not just get pillars; lamps and paths change
-- with the levels; many decorations a level where the kind allows, each placed and turned sensibly).
-- The village level follows the plot's areas: the average of their six levels, rounded down.
-- Five eras of ten levels; in each era:
--   level 1 of the era   a new look for the fence (era 1 the kit palisade, then painted timber, a
--                        stone wall with battlements, steel and glass, a marble balustrade), the
--                        gate (the kit gate, then a timber gatehouse, a stone gatehouse, a steel and
--                        glass portal, a marble arch) and the paths' paving pattern
--   level 2              the plaza's centrepiece (the well, then fountains, bigger every era) and
--                        the seating: four nooks round the plaza (a bench facing the centrepiece, a
--                        lamp, a flower pot), the picnic green and the community green
--   level 3              the lamp posts in the era's style, and eight more along the paths' far halves
--   level 4              the market street (one stall more every era, the older ones stay) and
--                        the notice board on the plaza
--   level 5              the gardens: one garden piece of each era so far, and planters lining
--                        the gate avenue
--                        (what levels 2-5 add stays in every later era: never smaller; before its
--                        level a piece keeps the last era's look, so one thing changes a level, the
--                        owner, 2026-11-25. The houses and the farm land have steps of their own
--                        between these: Config.VillagePlan)
--   levels 6-10          the builds move up one material tier, one a level: plaza paving, path
--                        paving, the fence's footing and walls, its pillars, the gate
-- Every model stands at its real height (the player is 5 studs). Tiers and helpers are the
-- pantry's. Positions are in the plot's frame (x across, z from the gate in, y up from the ground),
-- the plaza at the middle.
local PantryStages = require(script.Parent.PantryStages)
local PondStages = require(script.Parent.PondStages)
local VillageWalls = require(script.Parent.VillageWalls)
local VillageFountain = require(script.Parent.VillageFountain)
local VillageFarm = require(script.Parent.VillageFarm)
local VillageGreenery = require(script.Parent.VillageGreenery)
local VillagePlan = require(game:GetService("ReplicatedStorage").Shared.VillagePlan)
local ServerStorage = game:GetService("ServerStorage")
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local NoticeBoard = require(game:GetService("ReplicatedStorage").Shared.NoticeBoard)

local VillageStages = {}

VillageStages.MaxLevel = 50

local TIERS = PantryStages.Tiers
local part, place = PantryStages.part, PantryStages.place

local HALF = Config.Map.PlotSize / 2 -- the fence line
-- the plaza's radius: paving inside it is the plaza's, beyond it the paths' (as tools/map/build_village lays it)
local PLAZA = Config.Map.PlazaRadius
local CAMP = Vector3.new(-Config.Map.PlotSize / 3, 0, -Config.Map.PlotSize / 3) -- the campfire's middle; its floor keeps its look
local CAMP_R = 14 -- the campfire's earth floor (13 in tools/map/build_village) and a stud round it

-- The paths out of the plaza as build_village lays them (from Layout's area fronts, the same FRONTS): angle
-- (degrees, atan2(x, z): 0 to the back, 180 to the gate) and the length from the middle, worked out from
-- Layout so they follow the village scale. Order: pantry, fishing pond, kitchen, training ground, the gate,
-- campfire, breeding pen, garden (clockwise from the back).
local Layout = require(game:GetService("ReplicatedStorage").Shared.Layout)
local PATHS: { { number } } = {}
do
	local frame = Layout.plotFrame(1)
	local function areaFront(col: number, row: number, x: number, z: number): { number }
		local p = frame:PointToObjectSpace((Layout.plotAreaFacing(1, col, row) * CFrame.new(x, 0, z)).Position)
		return { math.deg(math.atan2(p.X, p.Z)), Vector3.new(p.X, 0, p.Z).Magnitude }
	end
	local camp = Vector3.new(-Config.Map.PlotSize / 3, 0, -Config.Map.PlotSize / 3)
	PATHS = {
		areaFront(0, 1, 0, -15.5), -- pantry
		areaFront(-1, 1, -3, -23), -- fishing pond
		areaFront(-1, 0, 0, -13.5), -- kitchen
		areaFront(-1, -1, 0, -17.5), -- training ground
		{ 180, Config.Map.PlotSize / 2 - 1 }, -- the gate
		{ math.deg(math.atan2(camp.X, camp.Z)), camp.Magnitude - (CAMP_R - 2) }, -- campfire
		areaFront(1, 0, 4, -20), -- breeding pen
		areaFront(1, 1, 0, -13), -- garden
	}
end
-- the gaps between the paths, round the plaza (degrees): halfway from each path to the next clockwise
local GAPS: { number } = {}
for i, p in PATHS do
	local q = PATHS[i % #PATHS + 1]
	local span = (q[1] - p[1]) % 360
	local g = p[1] + span / 2
	table.insert(GAPS, if g > 180 then g - 360 else g)
end

local CENTRE_FOOT = { 0, 9, 11, 12.5, 13.5 }

-- the era's models and their real heights. The lamp posts, flower pots, planters and the market's cart are the
-- owner's era sheets (2026-11-18, art/models/village_props, one Meshy model a piece); the older kit models stand in
-- while their meshes have not loaded
local LAMPS = { "PropLampWood", "PropLampPainted", "PropLampStone", "PropLampTech", "PropLampRoyal" }
local OLD_LAMPS = { "VillageLamp", "PaintedLampPost", "IronStreetLamp", "SteelStreetLamp", "GoldenLampPost" }
-- (which way each era lamp's arm turns: the stone one's model hangs its lantern on the other side)
local LAMP_SIDE = { 1, 1, -1, 1, 1 }
local LAMP_HEIGHT = { 8.6, 9, 9.2, 9.6, 10 }
local POTS = { "PropPotClay", "PropPotBarrel", "PropPotStone", "PropPotCrown", "PropPotUrn" }
local CARTS = { "PropCartBarrow", "PropCartAwning", "PropCartRoofed", "PropCartGlass", "PropCartRoyal" }
-- (a barrow 1.2 m; a cart with its awning or roof 2.3 m: its seller stands under it, as the fair's other carts)
local CART_HEIGHT = { 3.4, 6.6, 6.6, 6.6, 6.6 }
-- (era 4's backless modern bench gave way to the Polyfork park bench, the owner, 2026-11-25: 1.8 m long, 0.94 m high)
local BENCHES = { "LogBench", "ParkBench", "IronBench", "PfParkBench", "MarbleBench" }
local BENCH_HEIGHT = { 1.8, 2.7, 2.7, 2.7, 2.8 }
local BENCH_FOOT = { 4.4, 4.4, 4.4, 5.2, 4.4 }
local NOTICES = { "Signpost", "NoticeBoard", "ClockPost", "InfoKiosk", "HoloBoard" }
-- (the signpost 2.3 m, its boards over a person's eye: at 1.4 m it read as a toy, the scale checker, 2026-11-25.
-- The other four were left at a foot of 3.6, which is what really set their size - the era 2 board came out 1.24 m,
-- the kiosk 1.5 and the holoboard 1.4, all of them lecterns. A board a village reads standing is 2.1 m, so each foot
-- is now wide enough for its model to reach the height asked for; measured in play, 2026-12-02)
-- (and the scale checker's three on the new sizes, 2026-12-02: a clock post is never shorter than the street lamp
-- beside it, so era 3 is 3.85 m; an info totem is read standing, 2.45 m; and a display board on the marble plaza
-- cannot be the smallest thing in the square, 2.80 m)
local NOTICE_HEIGHT = { 6.6, 6, 11, 7, 8 }
local NOTICE_FOOT = { 6, 6.2, 3.6, 6.1, 8 }
-- (the first three eras' pieces are the Polyfork ones the owner approved, 2026-11-25, for the birdbath, the cone
-- topiary and the sundial: a birdhouse on its post 1.8 m, a flower bed 1 x 1 m and 0.4 m high, a stone well 1.6 m
-- across and 1.86 m to its beam; the old ones stand in while their meshes have not loaded)
local GARDENS = { "PfBirdhouse", "PfFlowerBed", "PfWell", "LightTree", "SlimeCrystal" }
local GARDEN_HEIGHT = { 5.15, 1.15, 5.3, 6.5, 4.6 }
local OLD_GARDENS = { "Birdbath", "ClippedTopiary", "Sundial", "LightTree", "SlimeCrystal" }
local OLD_GARDEN_HEIGHT = { 3, 4.4, 3, 6.5, 4.6 }
-- the market street's arch: the era's gate (the village props review, 2026-11-18: one look an era, the owner's sheet)
local MARKET_GATES = { "PropGateThatch", "PropGateTiled", "PropGateVine", "PropGateTech", "PropGateRoyal" }
-- the planters lining the gate avenue, each era's own (generated models, the owner, 2026-10-28:
-- props as fine as the greenhouse vegetables); their length along the path
local BEDS = { "PropPlanterWood", "PropPlanterRiveted", "PropPlanterStone", "PropPlanterCrown", "PropPlanterRoyal" }
local OLD_BEDS = { "FlowerBedWood", "FlowerBedWood", "FlowerBedBrick", "FlowerBedSteel2", "FlowerBedMarble" }
local BED_LENGTH = 5.4
-- the shelter over the picnic table: a timber gazebo, then a marble one
local PAVILIONS = { "", "PavilionWood", "PavilionWood", "PavilionMarble", "PavilionMarble" }
local PAVILION_HEIGHT = { 0, 12.5, 12.5, 15.5, 15.5 }
-- the plaza's seating nooks, in the path gaps either side of the gate avenue and of the sides
local NOOKS = { 2, 4, 5, 7 }
-- the village fair (the owner, 2026-11-24: the market's stalls were toy-sized in a narrow green, the village too
-- empty): a fair street along the kitchen's lane (path 3) from the ring road to the kitchen's yard, stalls at their
-- real size either side facing the lane, festoon lights criss-crossing over it
local MARKET = Vector3.new(math.sin(math.rad(PATHS[3][1])), 0, math.cos(math.rad(PATHS[3][1])))
local MARKET_ACROSS = Vector3.new(MARKET.Z, 0, -MARKET.X)
local FAIR_FROM = Config.VillagePlan.RingRadius + Config.VillagePlan.RingWidth / 2 + 3 -- (the lane's outer stretch)
local FAIR_TO = PATHS[3][2] - 16 -- (the kitchen's grown yard begins there)
local FAIR_HALF = 44 -- (the stalls, the squares behind them, the outer rows and their stock)
local function inMarket(p: Vector3): boolean
	local along = p:Dot(MARKET)
	return along > FAIR_FROM - 3 and along < FAIR_TO + 2 and math.abs(p:Dot(MARKET_ACROSS)) < FAIR_HALF
end
-- The fair ground is the lane's stretch between the ring road and the kitchen's yard (34 studs) and 44 studs either
-- side of it: the big stalls face the lane, behind them a paved square of parasol tables each side, the small stalls
-- and carts in the outer rows face the squares across them. Every slot is filled from the fair's first level; a later
-- era puts a finer stall in a slot (never a smaller one). Each entry: the kit model, its real height in studs (metres
-- x 2.86: a market stall 2.8-2.9 m, a cart or kiosk 2.0-2.7 m, a display shelf 1.6 m), the era it comes in, its row
-- ("in" faces the lane, "out" the square), its side and its slot along the row; a slot shows its newest entry.
-- "Cart" is the era's own market cart (CARTS).
local FAIR_STALLS: { { any } } = {
	{ "Stall_Thatch", 8.3, 1, "in", 1, 1 },
	{ "Stall_RedStripe", 8, 1, "in", -1, 1 },
	{ "Stall_BlueStripe", 8, 1, "in", 1, 2 },
	{ "Stall_Thatch", 8.3, 1, "in", -1, 2 },
	{ "Shelf_Vegetables", 4.6, 1, "out", 1, 1 },
	{ "Shelf_Jars", 4.6, 1, "out", -1, 1 },
	{ "FlowerCart", 6.6, 1, "out", 1, 2 },
	{ "Stall_Empty", 6.9, 1, "out", -1, 2 },
	{ "Cart", 0, 1, "out", 1, 3 }, -- (the -1 side has two outer slots: the dock's yard comes close beyond)
	{ "FruitStall", 7.7, 2, "out", -1, 2 },
	{ "IceCreamCart", 6.6, 3, "out", 1, 1 },
	{ "BakeryKiosk", 8.3, 3, "out", -1, 1 },
	{ "Canopy_Glass", 8.3, 4, "in", -1, 2 },
	{ "GooVending", 6.6, 5, "out", 1, 2 }, -- (not the cart's slot: the capital shows its royal cart)
}
-- the fair's pieces redrawn in Blender (the owner, 2026-11-24: the Meshy ones were uneven and loud; approved from the
-- previews, tools/blender/village_fair.py, ConfigFairKit): each old kit model's own, at its drawn real size; the old
-- one stands in while the new meshes have not loaded
local FAIR_NEW: { [string]: string } = {
	Stall_Thatch = "FairStallThatch",
	Stall_RedStripe = "FairStallRed",
	Stall_BlueStripe = "FairStallBlue",
	Canopy_Glass = "FairStallGlass",
	FlowerCart = "FairFlowerCart",
	FruitStall = "FairFruitStall",
	IceCreamCart = "FairIceCream",
	BakeryKiosk = "FairBakery",
	GooVending = "FairGooVending",
	Stall_Empty = "FairStallEmpty",
	Shelf_Vegetables = "FairShelfVeg",
	Shelf_Jars = "FairShelfJars",
	ParasolTable_Red = "FairParasolRed",
	ParasolTable_Blue = "FairParasolBlue",
	ParasolTable_Cream = "FairParasolCream",
	RoundTable_Lantern = "FairLanternTable",
	FarmCrate_Apple = "FairCrateApple",
	FarmCrate_Carrot = "FairCrateCarrot",
	Barrel_Apples = "FairBarrelApples",
	BarrelStack_Three = "FairBarrelStack",
}
for era, key in CARTS do
	FAIR_NEW[key] = `FairCart{era}`
end
-- (the scale-checker, 2026-11-24: the stack was drawn with 0.7 m barrels; one barrel is 0.9-1 m)
local FAIR_K: { [string]: number } = { FairBarrelStack = 1.33 }
-- a fair piece's height (studs): the top of its highest mesh, times its FAIR_K
local function fairHeight(key: string): number
	local top = 0
	for name, rows in Config.LibraryKit.Props :: any do
		if string.sub(name, 1, #key + 1) == key .. "_" then
			local r = rows[1]
			top = math.max(top, r.at[2] + r.size[2] / 2)
		end
	end
	return top * (FAIR_K[key] or 1)
end
local FAIR_POLE = 12 -- the festoon poles (4.2 m: the bulbs hang well over a player's head)
-- the bulbs' colours an era: warm white and amber, then the later eras' coloured ones
local FAIR_BULBS = {
	{ Color3.fromRGB(255, 226, 160), Color3.fromRGB(255, 180, 90) },
	{ Color3.fromRGB(255, 226, 160), Color3.fromRGB(255, 150, 120), Color3.fromRGB(255, 200, 90) },
	{
		Color3.fromRGB(255, 226, 160),
		Color3.fromRGB(255, 120, 120),
		Color3.fromRGB(140, 220, 140),
		Color3.fromRGB(255, 200, 90),
	},
	{
		Color3.fromRGB(255, 236, 190),
		Color3.fromRGB(120, 220, 255),
		Color3.fromRGB(255, 140, 210),
		Color3.fromRGB(180, 150, 255),
	},
	{
		Color3.fromRGB(255, 220, 120),
		Color3.fromRGB(255, 150, 200),
		Color3.fromRGB(150, 230, 255),
		Color3.fromRGB(255, 255, 230),
	},
}
-- (read by tools/map/village_footprints.luau: no tree, bush or flower is planted in the market street)
VillageStages.InMarket = inMarket

-- What a level holds: the era, its step within the era (1-10), each build's tier (plaza, paths,
-- fence walls, fence pillars, gate).
function VillageStages.state(level: number): (number, number, { number })
	local era = math.clamp(math.ceil(level / 10), 1, 5)
	local s = level - (era - 1) * 10
	local tiers = {}
	for k = 1, 5 do
		tiers[k] = if s >= k + 5 then era + 1 else era
	end
	return era, s, tiers
end

-- The village's level from its areas' levels: their average, rounded down.
function VillageStages.levelOf(areaLevels: { number }): number
	local sum = 0
	for _, l in areaLevels do
		sum += l
	end
	return math.clamp(math.floor(sum / math.max(1, #areaLevels)), 1, VillageStages.MaxLevel)
end

function VillageStages.tierName(level: number): string
	local _, _, tiers = VillageStages.state(level)
	return TIERS[tiers[1]].name
end

-- An ivy vine climbing a wall from the ground: `face` stands at the wall's face at its foot, its
-- front away from the wall. A wandering stem with two side branches, the kit's ivy leaf along them
-- by turns either side, smaller as it climbs (the owner, 2026-10-28: the vine made of green slabs
-- was not pretty). The leaf is one generated mesh shared by every copy.
local function ivyVine(parent: Instance, face: CFrame, height: number, seed: number)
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
		local p = part(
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

local function dirOf(degrees: number): Vector3
	local a = math.rad(degrees)
	return Vector3.new(math.sin(a), 0, math.cos(a))
end

-- A point beside path `i` outside the square: `t` of the way from the ring road's outer edge to its end, `side`
-- (-1, 1) and `edge` studs out from the road's side (its width: the avenue's or a lane's, shared/VillagePlan); and the
-- way to face the path from there. The campfire's old path (6) is the pasture now: nothing stands beside it.
local RING_OUT = Config.VillagePlan.RingRadius + Config.VillagePlan.RingWidth / 2
local function besidePath(i: number, t: number, side: number, edge: number): (Vector3, Vector3)
	local d = dirOf(PATHS[i][1])
	local across = Vector3.new(d.Z, 0, -d.X)
	local w = if i == 5 then Config.VillagePlan.AvenueWidth else Config.VillagePlan.LaneWidth
	local off = w / 2 + edge
	local along = RING_OUT + (PATHS[i][2] - RING_OUT) * t
	return d * along + across * side * off, -across * side
end

-- The village's layer for a level. `village` is the plot's Village model (paving, well, gate,
-- fence, lamps); `frame` is the plot's frame at the ground's top.
-- The village's notice on the board on the plaza (the owner, 2026-12-02: "Làm bảng tin"; the words are
-- shared/NoticeBoard): a parchment card over the board's own panel, a BillboardGui sized in Offset pixels so it is
-- the same size on a phone as on a screen (the owner's rule for world labels) and can be read from where the player
-- stands. Letters painted on the board itself could not be: the boards are a metre and a quarter tall, so at the
-- game's camera distance the lines came out a pixel or two high on a phone. It shows only inside NOTICE_READ studs,
-- so it is not clutter from across the village, and every era's board being a different model, the card is measured
-- from the one it belongs to.
local NOTICE_PAPER = Color3.fromRGB(246, 236, 207)
local NOTICE_INK = Color3.fromRGB(74, 54, 38)
local NOTICE_FADED = Color3.fromRGB(124, 104, 86)
-- (the owner, 2026-12-02: "bảng tin hiện lên quá to ... khi đến ngay bên cạnh thì nó mới hiện thông tin để tránh che
-- khuất tầm nhìn". At 60 studs the card hung over half the village from across the plaza; a board is read standing at
-- it, so it only lights up within a few steps, and it is smaller.)
local NOTICE_CARD = Vector2.new(250, 98) -- the card on screen, in pixels
local NOTICE_READ = 15 -- studs: beyond this the card hides (about five steps from the board)
local function nailNotice(model: Model, level: number)
	local pivot, size = model:GetBoundingBox()
	local notice = NoticeBoard.notice(level)
	-- over the board's top edge, not on its panel: a card standing on the panel is cut into by the board's own frame
	-- (seen in play, 2026-12-02), and these boards are small enough that the card would hide the whole of one
	local at = pivot.Position + Vector3.new(0, size.Y * 0.5 + 1.6, 0)
	local anchor = part(model, "Notice", Vector3.new(0.2, 0.2, 0.2), CFrame.new(at), NOTICE_PAPER)
	anchor.Transparency = 1
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	local gui = Instance.new("BillboardGui")
	gui.Name = "NoticeCard"
	gui.Adornee = anchor
	gui.Size = UDim2.fromOffset(NOTICE_CARD.X, NOTICE_CARD.Y)
	gui.AlwaysOnTop = false
	gui.LightInfluence = 0
	gui.MaxDistance = NOTICE_READ
	gui.Parent = anchor
	local back = Instance.new("Frame")
	back.Name = "Paper"
	back.Size = UDim2.fromScale(1, 1)
	back.BackgroundColor3 = NOTICE_PAPER
	back.BorderSizePixel = 0
	back.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = back
	-- a line of the notice, `top` pixels down the card and `high` tall, its `letters` so many pixels. The headline alone
	-- is scaled to its box (a long village name must still fit); the three lines under it are fixed and step down, so
	-- the footnotes can never shout over the headline. They were scaled too at first, and a short lower line filled
	-- its box and came out bigger than the long line above it - a UITextSizeConstraint did not hold it back (measured
	-- in Studio, 2026-12-02: a cap of 12 still drew at 20) - so their size is written, not computed.
	local function line(text: string, top: number, high: number, letters: number, colour: Color3, bold: boolean)
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Position = UDim2.fromOffset(10, top)
		label.Size = UDim2.fromOffset(NOTICE_CARD.X - 20, high)
		label.Font = if bold then Enum.Font.FredokaOne else Enum.Font.Gotham
		label.TextColor3 = colour
		label.Text = text
		label.Parent = back
		if bold then
			label.TextScaled = true
			local limit = Instance.new("UITextSizeConstraint")
			limit.MinTextSize = 11
			limit.MaxTextSize = letters
			limit.Parent = label
		else
			label.TextSize = letters
			label.TextTruncate = Enum.TextTruncate.AtEnd
		end
	end
	line(notice.title, 6, 25, 20, NOTICE_INK, true)
	line(notice.where, 33, 22, 13, NOTICE_INK, false)
	line(notice.later, 56, 20, 11, NOTICE_FADED, false)
	line(notice.footer, 77, 18, 10, NOTICE_FADED, false)
end

function VillageStages.build(village: Instance, frame: CFrame, level: number): Model
	local era, s, tiers = VillageStages.state(level)
	-- what a level step of the era adds stays in every later era (the owner: the village never gets
	-- smaller with a level), in the new era's look
	local function has(step: number): boolean
		return era > 1 or s >= step
	end
	-- the era look of the pieces of a step: this era's from its step on, the last era's before it (one change a
	-- level, never everything at the era's first)
	local function eraOf(step: number): number
		return if s >= step then era else math.max(era - 1, 1)
	end
	local m = Instance.new("Model")
	m.Name = "VillageStage"
	m:SetAttribute("Level", level)
	local at = function(x: number, y: number, z: number): CFrame
		return frame * CFrame.new(x, y, z)
	end
	-- ===== free ground: nothing is set on the paving, in an area, on the fence line or on top of
	-- something already standing (the owner, 2026-10-28: a lamp in front of a bench, flowers in the
	-- middle of a path) =====
	local paved: { [string]: boolean } = {}
	for _, d in village:GetChildren() do
		if d.Name == "Paving" and d:IsA("BasePart") then
			local q = frame:PointToObjectSpace(d.Position)
			paved[math.floor(q.X / 2) .. "," .. math.floor(q.Z / 2)] = true
		end
	end
	local function onPaving(p: Vector3, r: number): boolean
		for _, o in
			{ Vector3.zero, Vector3.new(r, 0, 0), Vector3.new(-r, 0, 0), Vector3.new(0, 0, r), Vector3.new(0, 0, -r) }
		do
			local q = p + o
			if paved[math.floor(q.X / 2) .. "," .. math.floor(q.Z / 2)] then
				return true
			end
		end
		return false
	end
	-- the areas' boxes, in their own frames
	local areaBoxes: { { cf: CFrame, size: Vector3 } } = {}
	local plot = village.Parent
	if plot then
		for _, a in plot:GetChildren() do
			if a:IsA("Model") and string.match(a.Name, "L1$") then
				local cf, size = a:GetBoundingBox()
				table.insert(areaBoxes, { cf = cf, size = size })
			end
		end
	end
	local taken: { { at: Vector3, r: number } } = {} -- flat positions in the plot's frame
	local smallPlants: { { plant: Instance, at: Vector3 } } = {}
	-- (an area's own flowers that stand on the village's paving in front of its gate move too)
	for _, a in (if plot then plot:GetChildren() else {}) :: { Instance } do
		local areaNature = if a:IsA("Model") and string.match(a.Name, "L1$") then a:FindFirstChild("Nature") else nil
		for _, d in (if areaNature then areaNature:GetChildren() else {}) :: { Instance } do
			if d:IsA("Model") and (d.Name == "FlowerPatch" or d.Name == "GrassTuft" or d.Name == "Fern") then
				local q = frame:PointToObjectSpace(d:GetPivot().Position)
				local flat = Vector3.new(q.X, 0, q.Z)
				if onPaving(flat, 1.1) then
					local plant: Instance = d
					table.insert(smallPlants, { plant = plant, at = flat })
				end
			end
		end
	end
	-- the farm land that stands at this level (VillageFarm): nothing else is set in it, and the trees and plants that
	-- grew there go when it comes
	local zones = VillageFarm.zones(era, s)
	local function inFarm(p: Vector3, r: number): boolean
		for _, z in zones do
			if VillagePlan.inZone(z, p.X, p.Z, -r - 1) then
				return true
			end
		end
		return false
	end
	-- what already stands in the village: trees, logs, stumps, the old planters, the campfire
	local nature = village:FindFirstChild("Nature")
	for _, d in (if nature then nature:GetChildren() else {}) :: { Instance } do
		local cf: CFrame, size: Vector3
		if d:IsA("Model") then
			cf, size = d:GetBoundingBox()
		elseif d:IsA("BasePart") then
			cf, size = d.CFrame, d.Size
		else
			continue
		end
		local q = frame:PointToObjectSpace(cf.Position)
		local flat = Vector3.new(q.X, 0, q.Z)
		if inFarm(flat, math.min(size.X, size.Z) / 2) then
			d.Parent = nil
			continue
		end
		local small = d.Name == "FlowerPatch" or d.Name == "GrassTuft" or d.Name == "Fern"
		if not small and has(4) and inMarket(flat) then
			d.Parent = nil -- (the fair's ground: a tree or a log there goes when the fair comes)
			continue
		end
		if small then
			-- (they never block: see put; once the plaza has grown, those on paving move: see below)
			table.insert(smallPlants, { plant = d, at = flat })
		else
			table.insert(taken, { at = flat, r = math.min(math.min(size.X, size.Z) / 2, 3) })
		end
	end
	for _, d in village:GetChildren() do
		if d.Name == "Planter" and d:IsA("Model") then
			local q = frame:PointToObjectSpace(d:GetPivot().Position)
			table.insert(taken, { at = Vector3.new(q.X, 0, q.Z), r = 1.2 })
		end
	end
	table.insert(taken, { at = CAMP, r = CAMP_R })
	local function free(p: Vector3, r: number): boolean
		if math.abs(p.X) > HALF - 4 - r or math.abs(p.Z) > HALF - 4 - r or onPaving(p, r * 0.8) or inFarm(p, r) then
			return false
		end
		local world = frame:PointToWorldSpace(p)
		for _, b in areaBoxes do
			local q = b.cf:PointToObjectSpace(world)
			if math.abs(q.X) < b.size.X / 2 + r and math.abs(q.Z) < b.size.Z / 2 + r then
				return false
			end
		end
		for _, t in taken do
			if (t.at - p).Magnitude < t.r + r + 1.2 then -- (room to walk between)
				return false
			end
		end
		return true
	end
	-- the nearest free spot for something of radius `r` meant for `pos`: it slides along `slide` (2
	-- studs a step, either way) and a little back from what it faces, or there is none
	local function findSpot(pos: Vector3, look: Vector3, r: number, slide: Vector3?): Vector3?
		local step = (slide or Vector3.new(look.Z, 0, -look.X)).Unit * 2
		local back = -look.Unit
		for _, out in { 0, 1.5, 3 } do
			for k = 0, 8 do
				for _, sign in (if k == 0 then { 1 } else { 1, -1 }) :: { number } do
					local p = pos + step * k * sign + back * out
					if free(p, r) then
						return p
					end
				end
			end
		end
		return nil
	end
	-- a kit model standing at `pos`, its front turned toward `look`, on free ground: if the spot is
	-- taken it slides (findSpot) until it is free, or is left out
	local function put(
		key: string,
		pos: Vector3,
		look: Vector3,
		height: number,
		foot: number,
		lift: number?,
		slide: Vector3?
	): Model?
		local spot = frame * CFrame.new(pos) * CFrame.lookAt(Vector3.zero, look)
		local model = place(m, spot, key, 0, 0, height, foot, lift)
		if not model then
			return nil
		end
		local _, size = model:GetBoundingBox()
		local r = math.max(size.X, size.Z) / 2
		local p = findSpot(pos, look, r, slide)
		if p then
			model:PivotTo(model:GetPivot() + frame:VectorToWorldSpace(p - pos))
			table.insert(taken, { at = p, r = r })
			-- (a flower patch or a tuft of grass under it goes rather than push it aside)
			for _, sp in smallPlants do
				if (sp.at - p).Magnitude < r + 0.6 then
					sp.plant.Parent = nil
				end
			end
			return model
		end
		model:Destroy()
		-- (named on the layer, so a model that found no room can be looked up in a play test)
		m:SetAttribute(
			"Skipped",
			((m:GetAttribute("Skipped") or "") :: string) .. string.format("%s@%.0f,%.0f ", key, pos.X, pos.Z)
		)
		return nil
	end
	local function glow(name: string, size: Vector3, cf: CFrame, colour: Color3, range: number?): BasePart
		local p = part(m, name, size, cf, colour, Enum.Material.Neon)
		p.CastShadow = false
		if range then
			local light = Instance.new("PointLight")
			light.Color = colour
			light.Range = range
			light.Brightness = 0.8
			light.Parent = p
		end
		return p
	end

	-- ===== the old kit pieces this layer takes over =====
	for _, d in village:GetChildren() do
		if
			d.Name == "VillageLamp"
			or d.Name == "GateSign" -- (no name sign over the gate: the owner, 2026-10-28)
			or (d.Name == "StoneWell" and eraOf(2) >= 2)
			or (d.Name == "VillageGate" and era >= 2)
			or (d.Name == "Fence" and d:IsA("Folder") and era >= 2)
		then
			d.Parent = nil
		end
	end

	-- ===== 1, 2 the paving: each era its pattern, each tier its colours =====
	local tiles: { [string]: BasePart } = {}
	for _, d in village:GetChildren() do
		if d.Name == "Paving" and d:IsA("BasePart") then
			local q = frame:PointToObjectSpace(d.Position)
			if (Vector3.new(q.X, 0, q.Z) - CAMP).Magnitude > CAMP_R then
				tiles[math.floor(q.X / 2) .. "," .. math.floor(q.Z / 2)] = d
			end
		end
	end
	for key, d in tiles do
		local gx, gz = string.match(key, "(-?%d+),(-?%d+)")
		local x, z = tonumber(gx) :: number, tonumber(gz) :: number
		local edge = not (
			tiles[(x + 1) .. "," .. z]
			and tiles[(x - 1) .. "," .. z]
			and tiles[x .. "," .. (z + 1)]
			and tiles[x .. "," .. (z - 1)]
		)
		local q = frame:PointToObjectSpace(d.Position)
		local r = Vector2.new(q.X, q.Z).Magnitude
		if d:GetAttribute("BuiltColor") == nil then
			d:SetAttribute("BuiltColor", d.Color)
		end
		local inPlaza = r <= PLAZA
		local tier = if inPlaza then tiers[1] else tiers[2]
		local t = TIERS[tier]
		local colour: Color3
		if tier <= 1 and era <= 1 then
			colour = d:GetAttribute("BuiltColor") :: Color3
		elseif inPlaza then
			-- the plaza: a darker ring at its edge; from era 3 rings, from era 4 spokes too
			local ring = r > PLAZA - 2.2
			local band = era >= 3 and math.floor(r / 2.6) % 2 == 1
			local a = math.deg(math.atan2(q.X, q.Z)) % 45
			local spoke = era >= 4 and r > 6 and (a < 4 or a > 41)
			colour = if ring or spoke then t.edge elseif band then t.yard else t.base
		else
			-- the paths: from era 2 a border, from era 3 a checked middle, every path paved as finely as
			-- the avenue from the gate (the owner, 2026-10-28: the other paths looked unfinished)
			local check = era >= 3 and (x + z) % 2 == 0
			local border = edge and era >= 2
			colour = if border then t.edge elseif check then t.base else t.yard
		end
		d.Color = colour
		PondStages.studLook(d, Enum.Material.Plastic)
	end

	-- ===== the plaza grows each era, never smaller (ChatGPT's 1st village review: the heart of the
	-- village was only a crossroads): a ring of tiles round it, out to plazaR, in the plaza's colours
	-- with a darker rim =====
	local plazaR = PLAZA + (era - 1) * Config.VillagePlan.PlazaGrow -- (the bigger square, the owner's site plan)
	do
		local tp1 = TIERS[tiers[1]]
		local gr = math.ceil(plazaR / 2)
		for gx = -gr, gr - 1 do
			for gz = -gr, gr - 1 do
				local key = gx .. "," .. gz
				local cx, cz = gx * 2 + 1, gz * 2 + 1
				local r = Vector2.new(cx, cz).Magnitude
				if not paved[key] and r <= plazaR and r > PLAZA - 1 then
					paved[key] = true
					local tile = part(
						m,
						"PlazaTile",
						Vector3.new(2, 0.4, 2),
						at(cx, 0.2, cz),
						if r > plazaR - 2.2 then tp1.edge else tp1.base,
						Enum.Material.Plastic
					)
					tile.CastShadow = false
				end
			end
		end
	end

	-- ===== small plants on the paving (the plaza's ring, a path's edge) or in the market street move
	-- to the nearest free lawn (the owner, 2026-10-28: flowers growing on the path) =====
	for _, sp in smallPlants do
		if onPaving(sp.at, 1.1) or (has(4) and inMarket(sp.at)) then
			local to: Vector3? = nil
			for ring = 1, 6 do
				for k = 0, 7 do
					local a = k * math.pi / 4 + ring * 0.4
					local p = sp.at + Vector3.new(math.cos(a), 0, math.sin(a)) * ring * 1.6
					if not to and free(p, 1.1) and not (has(4) and inMarket(p)) then
						to = p
					end
				end
			end
			local plant = sp.plant
			if to then
				local shift = frame:VectorToWorldSpace(to - sp.at)
				if plant:IsA("Model") then
					plant:PivotTo(plant:GetPivot() + shift)
				elseif plant:IsA("BasePart") then
					plant.CFrame += shift
				end
				sp.at = to
			else
				plant.Parent = nil
			end
		end
	end

	-- ===== the plaza's centrepiece: the era's fountain, built with its moving water (VillageFountain)
	-- (at the era's level 2, with the seating round it)
	local ec = eraOf(2)
	if ec >= 2 then
		VillageFountain.build(m, frame, ec, tiers[1])
		table.insert(taken, { at = Vector3.zero, r = CENTRE_FOOT[ec] / 2 })
	end

	-- ===== 3, 4, 5 the fence and the main gate, each era's own (VillageWalls) =====
	VillageWalls.build(m, frame, era, tiers, { glow = glow, ivy = ivyVine })

	-- ===== the farm land: the pasture, the orchard, the field (VillageFarm, the owner's site plan) =====
	VillageFarm.build(m, frame, era, s)

	-- ===== the lamps: 12 at the era's start (one in each of the plaza's four seating nooks, beside
	-- where its bench comes, one beside each path), 8 more at its level 3 (the paths' far halves,
	-- the other side); all on the lawn, off the paving; the first 12 give light =====
	local lampSpots: { { Vector3 } } = {}
	for _, gi in NOOKS do
		local d = dirOf(GAPS[gi])
		table.insert(lampSpots, { d * (plazaR + 3.2) + Vector3.new(d.Z, 0, -d.X) * 4.8, -d })
	end
	-- (no lamp in the fair street: its festoon lights light it)
	local function lampBeside(i: number, t: number, side: number)
		if i == 6 then
			return
		end
		local p, look = besidePath(i, t, side, 2.6)
		if has(4) and inMarket(p) then
			return
		end
		table.insert(lampSpots, { p, look })
	end
	for i = 1, #PATHS do
		lampBeside(i, 0.5, if i % 2 == 0 then 1 else -1)
	end
	if has(3) then
		for i = 1, #PATHS do
			lampBeside(i, 0.85, if i % 2 == 0 then -1 else 1)
		end
	end
	-- (all the lamps take the era's look at its level 3)
	local el = eraOf(3)
	for _, spot in lampSpots do
		-- (5 studs of foot: the era lamps' lanterns hang on an arm, a narrower slot shrank them. The arm is the model's
		-- -X side, so the model turns a quarter for its lantern to hang over the path it lights (the owner, 2026-11-25:
		-- "xoay các đèn đường ra đúng hướng với đường đi"); it slides along the path, not off it)
		-- (the stone era's lamp hangs its lantern on the model's +X side: it turns the other way, LAMP_SIDE)
		local look, along = spot[2], Vector3.new(spot[2].Z, 0, -spot[2].X)
		local arm = Vector3.new(-look.Z, 0, look.X) * LAMP_SIDE[el]
		-- (no light here: client/WorldLights lights every lamp's lantern by night, Config.World.Lights.Lamps)
		local _ = put(LAMPS[el], spot[1], arm, LAMP_HEIGHT[el], 5, nil, along)
			or put(OLD_LAMPS[el], spot[1], look, LAMP_HEIGHT[el], 3, nil, along)
	end

	local tPath = TIERS[tiers[2]]
	local function bit(name: string, size: Vector3, cf: CFrame, colour: Color3, material: Enum.Material?): BasePart
		local p = part(m, name, size, cf, colour, material or Enum.Material.SmoothPlastic)
		p.CanCollide = false
		p.CastShadow = false
		return p
	end
	-- a line of bunting between two points `h` high: a cord and little coloured flags
	local bunt = {
		Color3.fromRGB(240, 110, 110),
		Color3.fromRGB(250, 210, 90),
		Color3.fromRGB(110, 180, 240),
		Color3.fromRGB(150, 220, 130),
	}
	local function bunting(a: Vector3, b: Vector3, h: number)
		local len = (b - a).Magnitude
		local dir = (b - a).Unit
		local along = CFrame.lookAt(Vector3.zero, dir)
		bit(
			"BuntingCord",
			Vector3.new(0.06, 0.06, len),
			frame * CFrame.new((a + b) / 2 + Vector3.new(0, h, 0)) * along,
			Color3.fromRGB(240, 240, 240)
		)
		local n = math.floor(len / 1.4)
		for k = 1, n - 1 do
			local p = a:Lerp(b, k / n)
			local sag = -0.6 * math.sin(math.pi * k / n)
			local flag = Instance.new("WedgePart")
			flag.Name = "BuntingFlag"
			flag.Size = Vector3.new(0.08, 0.8, 0.7)
			flag.CFrame = frame
				* CFrame.new(p + Vector3.new(0, h + sag - 0.4, 0))
				* along
				* CFrame.Angles(math.pi, 0, 0)
			flag.Color = bunt[k % 4 + 1]
			flag.Anchored = true
			flag.CanCollide = false
			flag.CastShadow = false
			PondStages.studLook(flag, Enum.Material.SmoothPlastic)
			flag.Parent = m
		end
	end
	local function pole(x: number, z: number, h: number)
		part(m, "Pole", Vector3.new(0.35, h, 0.35), at(x, h / 2, z), tPath.frame, tPath.frameMat)
	end

	-- ===== level 2: seating with a purpose (the owner, 2026-10-28: benches set anyhow beside the paths
	-- had no reason to be there). Four nooks round the plaza, a bench in each facing the centrepiece
	-- with its lamp on one side and a flower pot on the other; the two front greens =====
	if has(2) then
		local e2 = eraOf(2)
		-- (one system with small local differences, ChatGPT's 3rd village review: the second nook
		-- has its lamp only, the fourth a pot either side of its bench)
		for k, gi in NOOKS do
			local d = dirOf(GAPS[gi])
			local side = Vector3.new(d.Z, 0, -d.X)
			local bench = put(BENCHES[e2], d * (plazaR + 3.2), -d, BENCH_HEIGHT[e2], BENCH_FOOT[e2], nil, d)
			if bench and k ~= 2 then
				local q = frame:PointToObjectSpace(bench:GetPivot().Position)
				local at0 = Vector3.new(q.X, 0, q.Z)
				local _ = put(POTS[e2], at0 - side * 4.3, -d, 2.6, 2.4, nil, d)
					or put("FlowerPot", at0 - side * 4.3, -d, 2.6, 2.2, nil, d)
				if k == 4 then
					local _ = put(POTS[e2], at0 + side * 7.4, -d, 2.2, 2, nil, d)
						or put("FlowerPot", at0 + side * 7.4, -d, 2.2, 1.9, nil, d)
				end
			end
		end

		-- the picnic green, front-left of the gate path: a shade tree, a picnic table laid for a meal
		-- under a gazebo from the painted era, a planter in front; half the green left open
		local g = dirOf(GAPS[4])
		local gc = g * 41
		local across = Vector3.new(g.Z, 0, -g.X)
		VillageGreenery.tree(m, frame, gc - across * 9, 20)
		table.insert(taken, { at = gc - across * 9, r = 5 })
		local tc = gc + g * 3 -- (clear of the avenue's planters)
		local here = frame * CFrame.new(tc) * CFrame.lookAt(Vector3.zero, g)
		if PAVILIONS[e2] ~= "" then
			place(m, here, PAVILIONS[e2], 0, 0, PAVILION_HEIGHT[e2], 15)
		end
		table.insert(taken, { at = tc, r = if PAVILIONS[e2] ~= "" then 7.5 else 0 })
		-- (the picnic table on the open lawn between the gazebo and the shade tree, not inside the
		-- gazebo: the owner, 2026-10-28)
		-- (its top at 0.78 m, the jug and loaf on it above: at 4.6 the top stood 1 m high)
		put("PicnicTable", gc - g * 6 - across * 3, across, 3.5, 4.7)

		-- the community green, front-right: a worn clearing in a half ring of benches that face its
		-- open side, where the notice board stands, and from the brick era a little stage
		local h = dirOf(GAPS[5])
		local hc = h * 40
		local stageAt = hc - h * 6
		-- (the audience: two short rows of benches square to the stage behind a clear apron, as seats
		-- in front of a stage stand; the owner, 2026-11-25: benches set in order. The worn cream blobs
		-- of the clearing read as cut card on the lawn and went)
		local hAcross = Vector3.new(h.Z, 0, -h.X)
		for _, row in { 9, 15 } do -- (a walk between the rows: put keeps 1.2 studs round each)
			for _, side in { -1, 1 } do
				put(BENCHES[e2], stageAt + h * row + hAcross * side * 3, -h, BENCH_HEIGHT[e2], BENCH_FOOT[e2])
			end
		end
		local apron = stageAt + h * 5.5
		table.insert(taken, { at = apron, r = 3.2 }) -- (kept clear: the players' standing room)
		if e2 >= 3 then
			put("VillageStagePlatform", stageAt, h, 5.5, 6.4)
		else
			put(NOTICES[e2], stageAt, h, NOTICE_HEIGHT[e2], NOTICE_FOOT[e2])
			if e2 == 2 then
				local poleA, poleB = hc - h * 7 + hAcross * 7, hc - h * 7 - hAcross * 7
				pole(poleA.X, poleA.Z, 6)
				pole(poleB.X, poleB.Z, 6)
				bunting(poleA, poleB, 5.8)
			end
		end
	end

	-- ===== level 4: the village fair (the owner, 2026-11-24: the stalls too small, the village too
	-- empty, more decoration and twinkling lights): the kitchen lane's outer stretch is its main aisle,
	-- the era's arch over the way in from the ring road, the big stalls either side facing the lane, a
	-- paved square of parasol tables behind each row, the small stalls and the era's cart in the outer
	-- rows facing the squares, festoon lights criss-crossing over the lane and the squares, bunting
	-- along them; the notice board at the gate =====
	if has(4) then
		local em = eraOf(4)
		local mFace = CFrame.lookAt(Vector3.zero, -MARKET)
		local lane = Config.VillagePlan.LaneWidth / 2
		local function m2(along: number, side: number): Vector3
			return MARKET * (FAIR_FROM + along) + MARKET_ACROSS * side
		end
		local length = FAIR_TO - FAIR_FROM
		-- a fair piece: its Blender redraw at its own size, else the old kit model at `height`
		local function fput(
			key: string,
			pos: Vector3,
			look: Vector3,
			height: number,
			foot: number,
			lift: number?,
			slide: Vector3?
		): Model?
			local new = FAIR_NEW[key]
			return new and put(new, pos, look, fairHeight(new), 100, lift, slide)
				or put(key, pos, look, height, foot, lift, slide)
		end
		-- how far out a side's outer row stands (36; the -1 side's 31: the dock's bait shed and bench stand beyond
		-- it), its festoon poles 5.5 in from that, and its square between the big stalls' backs and those poles
		local function outer(side: number): number
			return if side == -1 then 31 else 36
		end
		local function poleOff(side: number): number
			return outer(side) - 5.5
		end
		local sqFrom = lane + 11
		local function sqMid(side: number): number
			return (sqFrom + poleOff(side)) / 2
		end
		-- the squares behind the big stalls, paved in the paths' colours
		for _, side in { 1, -1 } do
			part(
				m,
				"FairSquare",
				Vector3.new(poleOff(side) - sqFrom + 1, 0.16, length),
				frame * CFrame.new(m2(length / 2, side * sqMid(side))) * mFace * CFrame.new(0, 0.08, 0),
				tPath.yard,
				tPath.baseMat
			)
		end
		-- the stalls, each slot its newest (the big ones 17 studs apart, the small ones 11)
		local newest: { [string]: { any } } = {}
		for _, st in FAIR_STALLS do
			local slot = st[4] .. st[5] .. st[6]
			if st[3] <= em and (not newest[slot] or newest[slot][3] <= st[3]) then
				newest[slot] = st
			end
		end
		-- (in a fixed order, the big stalls first, so a slid stall never takes another's slot)
		local slots = {}
		for key in newest do
			table.insert(slots, key)
		end
		table.sort(slots)
		for _, key in slots do
			local st = newest[key]
			do
				local side = st[5] :: number
				local inner = st[4] == "in"
				local along = if inner then 8.5 + (st[6] - 1) * 17 else 6 + (st[6] - 1) * 11
				local off = if inner then lane + 6.5 else outer(side)
				local look = MARKET_ACROSS * (if inner then -side else side)
				if st[1] == "Cart" then
					local _ = fput(CARTS[em], m2(along, side * off), look, CART_HEIGHT[em], 9, nil, MARKET)
						or put("HandCart", m2(along, side * off), look, 3, 3, nil, MARKET)
				else
					local stall = fput(st[1], m2(along, side * off), look, st[2], if inner then 13 else 10, nil, MARKET)
					if stall and inner then
						-- (the big stalls are a roof on posts: their goods under it, a 1.3 m display)
						local q = frame:PointToObjectSpace(stall:GetPivot().Position)
						local shelf = if (st[6] + (side + 1) / 2) % 2 == 0 then "Shelf_Vegetables" else "Shelf_Jars"
						local under = frame * CFrame.new(q.X, 0, q.Z) * CFrame.lookAt(Vector3.zero, look)
						local _ = place(m, under, FAIR_NEW[shelf], 0, 0, 3.7, 7) or place(m, under, shelf, 0, 0, 3.7, 7)
					end
				end
			end
		end
		-- the squares' seating: two parasol tables a side (2.5 m parasols) and a lantern table between them
		-- (1.4 m with its lantern), the era's flower pots at the squares' corners (0.9 m)
		local parasols = { "ParasolTable_Red", "ParasolTable_Blue", "ParasolTable_Cream" }
		for k, t in { { 7, 1 }, { 7, -1 }, { 27.5, 1 }, { 27.5, -1 } } do
			fput(parasols[(k + em) % 3 + 1], m2(t[1], t[2] * sqMid(t[2])), MARKET, 7.2, 7.5, nil, MARKET)
		end
		for _, side in { 1, -1 } do
			fput("RoundTable_Lantern", m2(length / 2, side * sqMid(side)), MARKET, 4, 5.5, nil, MARKET)
			for _, c in { { 1, sqFrom + 2.5 }, { 1, poleOff(side) - 1 } } do
				for _, a in { c[1], length - c[1] } do
					local _ = put(POTS[em], m2(a, side * c[2]), MARKET, 2.6, 2.4, nil, MARKET)
						or put("FlowerPot", m2(a, side * c[2]), MARKET, 2.6, 2.2, nil, MARKET)
				end
			end
		end
		-- the stalls' stock behind the outer rows: crates of apples and carrots, barrels (the free library)
		local back1, back2 = outer(1) + 6, -(outer(-1) + 5)
		fput("FarmCrate_Apple", m2(11.5, back1), MARKET_ACROSS, 1.3, 2.6)
		fput("FarmCrate_Carrot", m2(11.5, back2), -MARKET_ACROSS, 1.6, 2.6)
		local _ = fput("Barrel_Apples", m2(1, back1), -MARKET_ACROSS, 2.8, 2.2)
		local _ = put("CrateStack_Wood", m2(1, back2), MARKET_ACROSS, 2.8, 3)
			or put("CrateStack", m2(1, back2), MARKET_ACROSS, 2.6, 2.4)
		if em >= 2 then
			fput("BarrelStack_Three", m2(length - 2, back1), MARKET_ACROSS, 4, 7)
		end
		-- the arch over the way in (3.7 m: well over a player's head)
		local archAt = frame * CFrame.new(m2(-2.5, 0)) * mFace
		local _ = place(m, archAt, MARKET_GATES[em], 0, 0, 10.5, 15) or place(m, archAt, "MarketArch", 0, 0, 10.5, 15)
		table.insert(taken, { at = m2(-2.5, 0), r = 1 })

		-- the festoon poles: three on each edge of the lane, three on each square's outer edge
		local alongs = { 0.5, length / 2, length - 0.5 }
		local lanePoles: { [number]: { Vector3 } } = { [1] = {}, [-1] = {} }
		local outerPoles: { [number]: { Vector3 } } = { [1] = {}, [-1] = {} }
		for _, side in { 1, -1 } do
			for j, a in alongs do
				lanePoles[side][j] = m2(a, side * (lane + 1))
				outerPoles[side][j] = m2(a, side * poleOff(side))
			end
		end
		for _, set in { lanePoles, outerPoles } do
			for _, side in { 1, -1 } do
				for _, p in set[side] do
					part(
						m,
						"FairPole",
						Vector3.new(0.45, FAIR_POLE, 0.45),
						at(p.X, FAIR_POLE / 2, p.Z),
						-- (timber poles, then dark iron from the steel era)
						if em >= 4 then Color3.fromRGB(58, 58, 64) else Color3.fromRGB(122, 84, 52),
						if em >= 4 then Enum.Material.Metal else Enum.Material.Wood
					)
					table.insert(taken, { at = p, r = 0.5 })
				end
			end
		end
		-- a festoon from a to b: a sagging cord with a bulb every 1.6 studs, the era's colours in turn, and
		-- (a few lines only, for cheap phones) one light at its middle
		local bulbs = FAIR_BULBS[em]
		local n = 0
		local function festoon(a: Vector3, b: Vector3, lit: boolean)
			local h, sag = FAIR_POLE - 0.4, 1.3
			local function point(t: number): Vector3
				return a:Lerp(b, t) + Vector3.new(0, h - sag * 4 * t * (1 - t), 0)
			end
			local segs = 8
			for k = 1, segs do
				local p0, p1 = point((k - 1) / segs), point(k / segs)
				bit(
					"FestoonCord",
					Vector3.new(0.06, 0.06, (p1 - p0).Magnitude),
					frame * CFrame.lookAt((p0 + p1) / 2, p1),
					Color3.fromRGB(60, 55, 50)
				)
			end
			local count = math.floor((b - a).Magnitude / 1.6)
			for k = 1, count - 1 do
				n += 1
				local bulb = part(
					m,
					"FestoonBulb",
					Vector3.new(0.32, 0.32, 0.32),
					frame * CFrame.new(point(k / count) - Vector3.new(0, 0.3, 0)),
					bulbs[n % #bulbs + 1],
					Enum.Material.Neon
				) :: Part
				bulb.Shape = Enum.PartType.Ball
				bulb.CanCollide = false
				bulb.CastShadow = false
				bulb:AddTag("Twinkle") -- (client/FairTwinkle)
			end
			if lit then
				local mid = Instance.new("Attachment")
				mid.Parent = m:FindFirstChild("FairPole") :: BasePart
				mid.WorldPosition = frame:PointToWorldSpace(point(0.5))
				local light = Instance.new("PointLight")
				light.Color = Color3.fromRGB(255, 210, 150)
				light.Range = 14
				light.Brightness = 0.7
				light.Parent = mid
			end
		end
		local L, R = lanePoles[1], lanePoles[-1]
		for j = 1, 2 do
			-- criss-cross over the lane
			festoon(L[j], R[j + 1], true)
			festoon(R[j], L[j + 1], true)
		end
		for _, side in { 1, -1 } do
			for j = 1, 3 do
				-- across the square, from the lane's edge to its outer edge
				festoon(lanePoles[side][j], outerPoles[side][j], j == 2)
			end
			-- bunting along the outer edge, over the outer rows' fronts
			bunting(outerPoles[side][1], outerPoles[side][2], 9.5)
			bunting(outerPoles[side][2], outerPoles[side][3], 9.5)
		end
		-- and straight over the lane at its ends
		bunting(L[1], R[1], 10)
		bunting(L[3], R[3], 10)
		-- the notice board on the plaza, not at the gate (the owner, 2026-12-02: "bảng tin cho vào khu giữa trung tâm
		-- làng đi, khu đó có nhiều chỗ trống"): on the plaza's paving in the path gap across from the gate, one of the
		-- four with no seating nook (NOOKS), facing the centrepiece, so a player coming up the avenue reads its face
		local gap = dirOf(GAPS[1])
		local board = put(NOTICES[em], gap * (plazaR - 2.5), -gap, NOTICE_HEIGHT[em], NOTICE_FOOT[em])
		if board then
			nailNotice(board, level)
		end
	end

	-- ===== level 5: the garden pieces behind the nooks and in the back gaps, each kind once (the
	-- newest first, then the eras before it; the owner, 2026-10-28: two sundials side by side), and
	-- the era's planters spread through the village (the owner, 2026-10-28: all at the gate and
	-- nothing inside): a pair either side of the gate avenue, and one beside every other path where
	-- it leaves the plaza, along it =====
	if has(5) then
		local eg = eraOf(5)
		for j, gg in ipairs({ 1, 7, 2, 3 }) do
			local e = eg - (j - 1)
			if e >= 1 then
				local d = dirOf(GAPS[gg])
				local _ = put(GARDENS[e], d * (plazaR + 9), -d, GARDEN_HEIGHT[e], 4.8)
					or put(OLD_GARDENS[e], d * (plazaR + 9), -d, OLD_GARDEN_HEIGHT[e], 4.5)
			end
		end
		local function bed(p: Vector3, look: Vector3, along: Vector3): Model?
			-- (the era planters' painted face is the model's back, +Z: turned so it faces the path; the owner,
			-- 2026-11-24, "các chậu hoa bị đặt ngược")
			-- (1 m with its plants, the box about 0.55 m: at 1.25 m the box came to a player's waist)
			return put(BEDS[eg], p, -look, 3, BED_LENGTH, nil, along)
				or put(OLD_BEDS[eg], p, look, 4, BED_LENGTH, nil, along)
		end
		for _, t in { 0.3, 0.62 } do
			for _, side in { -1, 1 } do
				local p, look = besidePath(5, t, side, 3.4)
				bed(p, look, dirOf(PATHS[5][1]))
			end
		end
		for i = 1, #PATHS do
			if i ~= 5 and i ~= 6 then
				local side = if i % 2 == 0 then -1 else 1
				local p, look = besidePath(i, 0.3, side, 3.4)
				if inMarket(p) then
					continue -- (the fair street has its stalls)
				end
				if not bed(p, look, dirOf(PATHS[i][1])) then
					p, look = besidePath(i, 0.3, -side, 3.4)
					bed(p, look, dirOf(PATHS[i][1]))
				end
			end
		end
	end

	-- ===== the greenery last, on the ground everything else left free (VillageGreenery): the ring road's shade
	-- trees and flower border, groves on the open land; never in the fair's street =====
	local spokes = {}
	for _, p in PATHS do
		table.insert(spokes, p[1])
	end
	VillageGreenery.build(m, frame, {
		free = function(p: Vector3, r: number): boolean
			return free(p, r) and not (has(4) and inMarket(p))
		end,
		claim = function(p: Vector3, r: number)
			table.insert(taken, { at = p, r = r })
		end,
		spokes = spokes,
		ringIn = RING_OUT - Config.VillagePlan.RingWidth,
		ringOut = RING_OUT,
		half = HALF,
		plaza = plazaR,
	})
	return m
end

return VillageStages
