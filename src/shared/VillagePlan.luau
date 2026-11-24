--!strict
-- The village's roads and open zones in the plot's frame (Config.VillagePlan; the owner's site plan, 2026-11-24): the
-- avenue from the gate to the plaza, the square's three cross paths, the ring road round the square, a lane from the
-- ring out to each landmark's front and the hamlet's lane to the campfire. tools/map/lay_roads lays the tiles from it;
-- server/VillageStages stands its lamps and planters beside it; server/VillageFarm keeps its zones off it.
local Config = if script then require(script.Parent.Config) else require("./Config")
local Layout = if script then require(script.Parent.Layout) else require("./Layout")

local LuneRoblox = if script then nil else (require :: any)("@lune/roblox")
local CFrame: typeof(CFrame) = if LuneRoblox then LuneRoblox.CFrame else CFrame

local P = Config.VillagePlan
local VillagePlan = {}

-- each landmark's front point in its own frame, where its lane ends (tools/map/build_village FRONTS)
VillagePlan.Fronts = {
	fishing = { -3, -23 },
	pantry = { 0, -15.5 },
	garden = { 0, -13 },
	kitchen = { 0, -13.5 },
	breeding = { 4, -20 },
	training = { 0, -17.5 },
}
-- the paths that run on into the square to the plaza (the gate's avenue too); the others start at the ring
local INNER = { pantry = true, kitchen = true, breeding = true }
-- the campfire's middle and its earth floor (tools/map/build_village)
VillagePlan.Camp = { x = -Config.Map.PlotSize / 3, z = -Config.Map.PlotSize / 3, r = 13 }

export type Segment = { ax: number, az: number, bx: number, bz: number, w: number, name: string }

-- The straight roads: from a to b, w wide. Every plot is laid the same, so plot 1's frame is read.
function VillagePlan.segments(): { Segment }
	local frame = Layout.plotFrame(1)
	local plaza = Config.Map.PlazaRadius - 1
	local out: { Segment } = {}
	for _, a in Layout.PlotAreas do
		local f = VillagePlan.Fronts[a.id]
		if f then
			local p =
				frame:PointToObjectSpace((Layout.plotAreaFacing(1, a.col, a.row) * CFrame.new(f[1], 0, f[2])).Position)
			local len = math.sqrt(p.X * p.X + p.Z * p.Z)
			local from = if INNER[a.id] then plaza else P.RingRadius
			table.insert(
				out,
				{ ax = p.X / len * from, az = p.Z / len * from, bx = p.X, bz = p.Z, w = P.LaneWidth, name = a.id }
			)
		end
	end
	table.insert(
		out,
		{ ax = 0, az = -plaza, bx = 0, bz = -Config.Map.PlotSize / 2 + 1, w = P.AvenueWidth, name = "gate" }
	)
	-- (along the front of the pasture to below the campfire, then up to its floor)
	local c = VillagePlan.Camp
	local z = P.HamletLaneZ
	table.insert(out, { ax = -P.AvenueWidth / 2 + 1, az = z, bx = c.x, bz = z, w = P.LaneWidth, name = "hamlet" })
	table.insert(out, { ax = c.x, az = z, bx = c.x, bz = c.z - c.r + 1, w = P.LaneWidth, name = "hamlet" })
	return out
end

-- How far (x, z) lies from the middle line of segment s.
local function off(s: Segment, x: number, z: number): number
	local vx, vz = s.bx - s.ax, s.bz - s.az
	local t = math.clamp(((x - s.ax) * vx + (z - s.az) * vz) / (vx * vx + vz * vz), 0, 1)
	local px, pz = s.ax + vx * t - x, s.az + vz * t - z
	return math.sqrt(px * px + pz * pz)
end

-- Whether (x, z) is on a road or within `margin` of one: a segment, the ring, the plaza.
function VillagePlan.onRoad(x: number, z: number, margin: number, segments: { Segment }?): boolean
	local r = math.sqrt(x * x + z * z)
	if math.abs(r - P.RingRadius) < P.RingWidth / 2 + margin or r < Config.Map.PlazaRadius + margin then
		return true
	end
	for _, s in segments or VillagePlan.segments() do
		if off(s, x, z) < s.w / 2 + margin then
			return true
		end
	end
	return false
end

-- Whether (x, z) lies in the zone { x0, x1, z0, z1 }, `margin` inside its edge.
function VillagePlan.inZone(zone: { number }, x: number, z: number, margin: number): boolean
	return x > zone[1] + margin and x < zone[2] - margin and z > zone[3] + margin and z < zone[4] - margin
end

return VillagePlan
