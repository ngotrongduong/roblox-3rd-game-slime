-- Lays the village's roads again from shared/VillagePlan (the owner's site plan, 2026-11-24): the plaza, the avenue from
-- the gate, the square's cross paths, the ring road round the square, a lane from the ring to each landmark's front and
-- the hamlet's lane to the campfire, in 2-stud tiles in the colours the old tiles had; the campfire's earth floor stays
-- as it is. VillageStages paints the tiles each era (the plaza's inside PlazaRadius, the rest the paths').
-- In Edit, after a sync:
--   node tools/studio_mcp.js run tools/map/lay_roads.luau <studio_id> Edit
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Layout = require(ReplicatedStorage.Shared.Layout)
local VillagePlan = require(ReplicatedStorage.Shared.VillagePlan)

local PLOT = Config.Plots.TemplatePlot
local GROUND = Config.Map.GroundY or 2
local PLAZA = Config.Map.PlazaRadius
local P = Config.VillagePlan
local village = workspace.Map["Plot" .. PLOT].Village
local frame = Layout.plotFrame(PLOT)
local camp = VillagePlan.Camp

local tiles: { BasePart } = {}
for _, c in village:GetChildren() do
	if c.Name == "Paving" and c:IsA("BasePart") then
		local q = frame:PointToObjectSpace(c.Position)
		if Vector2.new(q.X - camp.x, q.Z - camp.z).Magnitude > camp.r then
			table.insert(tiles, c)
		end
	end
end
assert(#tiles > 0, "no paving to lay from")
local function colourAt(x: number, z: number): Color3
	local best, colour = math.huge, tiles[1].Color
	for _, t in tiles do
		local q = frame:PointToObjectSpace(t.Position)
		local d = Vector2.new(q.X - x, q.Z - z).Magnitude
		if d < best then
			best, colour = d, t.Color
		end
	end
	return colour
end
local STONE, STONE_DARK = colourAt(1, 5), colourAt(1, PLAZA - 1)
local PATH = colourAt(1, -(PLAZA + 10))
local template = tiles[1]:Clone()
local had = #tiles
for _, t in tiles do
	t:Destroy()
end
task.wait()

-- the campfire's own tiles keep their places
local laid: { [string]: boolean } = {}
for _, c in village:GetChildren() do
	if c.Name == "Paving" and c:IsA("BasePart") then
		local q = frame:PointToObjectSpace(c.Position)
		laid[math.floor(q.X / 2) .. "," .. math.floor(q.Z / 2)] = true
	end
end
local count = 0
local holder = Instance.new("Folder")
local function flush()
	for _, c in holder:GetChildren() do
		c.Parent = village
	end
	task.wait()
end
local function tile(gx: number, gz: number, colour: Color3)
	local key = gx .. "," .. gz
	if laid[key] then
		return
	end
	laid[key] = true
	local t = template:Clone()
	t.CFrame = frame * CFrame.new(gx * 2 + 1, GROUND + 0.15, gz * 2 + 1)
	t.Color = colour
	t.Parent = holder
	count += 1
	if count % 300 == 0 then
		flush()
	end
end

-- the plaza first (its colours), then every cell whose middle lies on a road
local cells = math.ceil(PLAZA / 2)
for gx = -cells, cells - 1 do
	for gz = -cells, cells - 1 do
		local r = Vector2.new(gx * 2 + 1, gz * 2 + 1).Magnitude
		if r <= PLAZA then
			tile(gx, gz, if r > PLAZA - 2.2 then STONE_DARK else STONE)
		end
	end
end
local segments = VillagePlan.segments()
local half = math.floor(Config.Map.PlotSize / 4)
for gx = -half, half - 1 do
	for gz = -half, half - 1 do
		if VillagePlan.onRoad(gx * 2 + 1, gz * 2 + 1, 0, segments) then
			tile(gx, gz, PATH)
		end
	end
end
flush()
holder:Destroy()
template:Destroy()

-- the village's trees, bushes and stumps that stood where a road now runs go
local gone = 0
local nature = village:FindFirstChild("Nature")
for _, d in (if nature then nature:GetChildren() else {}) :: { Instance } do
	if d:IsA("PVInstance") then
		local q = frame:PointToObjectSpace(d:GetPivot().Position)
		local r = 1
		if d:IsA("Model") then
			local _, size = d:GetBoundingBox()
			r = math.min(math.min(size.X, size.Z) / 2, 3)
		end
		if VillagePlan.onRoad(q.X, q.Z, r, segments) then
			d:Destroy()
			gone += 1
		end
	end
end
return string.format(
	"%d -> %d road tiles (ring r %d, avenue %d, lanes %d); %d plants off the roads",
	had,
	count,
	P.RingRadius,
	P.AvenueWidth,
	P.LaneWidth,
	gone
)
