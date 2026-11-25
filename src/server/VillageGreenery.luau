--!strict
-- The village's trees, bushes and flowers (the owner, 2026-11-25: "cây cối, bụi hoa cần phải chọn lọc lại và sắp xếp
-- hợp lý hơn ... tránh những khoảng thừa đất trống quá lớn"). One family, the big world's own (WildKit: Yasu's round
-- trees with their leaf maps, Quaternius bushes and flower clumps, warm rocks), so the village and the land round it
-- read as one place. Set with a purpose:
--   * shade trees line the ring road's outside, a row in each gap between two paths (a boulevard);
--   * a border of bushes and flower clumps runs round the ring road's inside, framing the lawns round the plaza;
--   * the open land that is left (between the yards, the civic houses and the fence) gets groves: three trees, bushes
--     under them, flowers at their edge, a rock;
--   * nothing on a path, in a yard, on the farm land or on what already stands (VillageStages' free ground).
-- Real sizes (1 m = 2.86 studs): a shade tree 6.3-9 m, a small lawn tree 4.5-5.6 m, a bush 1.1-1.6 m, a clump of
-- flowers 0.5-0.8 m high, a rock 0.8-1.3 m.
local ServerStorage = game:GetService("ServerStorage")
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local LibraryKit = require(script.Parent.LibraryKit)

local VillageGreenery = {}

local G = Config.VillagePlan.Greenery

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
-- (the tints the big world proved, tools/world/build_scatter.luau)
local LEAF = { rgb(158, 210, 66), rgb(128, 196, 58), rgb(118, 186, 60), rgb(96, 176, 62) }
local BUSH_GREEN = { rgb(110, 180, 64), rgb(78, 164, 74) }
local ROCK_WARM = { rgb(255, 232, 196), rgb(250, 226, 190) }

type Entry = { name: string, tints: { Color3 }?, wide: boolean?, stretch: number?, size: { number } }

local function entry(name: string, size: { number }, tints: { Color3 }?, wide: boolean?, stretch: number?): Entry
	return { name = name, size = size, tints = tints, wide = wide, stretch = stretch }
end
local TREES: { Entry } = {}
-- (not 03: stretched, its crown spread 17 m over a 9 m tree)
for _, n in { 1, 5, 6, 13, 15 } do
	-- (drawn slim; the references' trees are wide)
	table.insert(TREES, entry(string.format("YasuTree%02d", n), G.Tree, LEAF, false, 1.4))
end
-- (the Polyfork birch, the owner, 2026-11-25, for variety among the round trees; its many-coloured maple went, "không
-- hợp với những cây chúng ta đang dùng": our own round trees with golden and red leaves instead)
table.insert(TREES, entry("PfBirch", G.Tree))
table.insert(TREES, entry("YasuTree13", G.Tree, { rgb(240, 192, 64), rgb(230, 172, 50) }, false, 1.4))
table.insert(TREES, entry("YasuTree06", G.Tree, { rgb(218, 96, 58), rgb(204, 76, 52) }, false, 1.4))
local BUSHES: { Entry } = {
	entry("YasuBush01", G.Bush, BUSH_GREEN),
	entry("QtBush_Common_Green", G.Bush, nil, true),
	entry("QtBush_Common_Flowers", G.Bush, nil, true),
}
local FLOWERS: { Entry } = {
	-- (by their height: sized by their width they stood 1-1.5 m, taller than a garden's flowers)
	entry("QtFlower_3_Group", G.Flower),
	entry("QtFlower_4_Group", G.Flower),
	entry("PfWildflowers", G.Flower), -- (Polyfork wildflowers, a clump of four, the owner, 2026-11-25)
}
-- (the lone purple spike, DokiFlower4, read as a stray weed on a lawn: the clumps only)
local ROCKS: { Entry } = { entry("QtRock_Medium_2", G.Rock, ROCK_WARM), entry("QtRock_Medium_1", G.Rock, ROCK_WARM) }

local function source(name: string): Instance?
	local kit = ServerStorage:FindFirstChild("WildKit")
	return (kit and kit:FindFirstChild(name)) or LibraryKit.find(name)
end

local function setTint(p: BasePart, tint: Color3)
	local sa = p:FindFirstChildOfClass("SurfaceAppearance")
	if sa then
		sa.Color = tint
	else
		p.Color = tint
	end
end

-- One plant of `list` stood at `p` (the plot's frame, on the ground), at a height (or width, for a wide one) between
-- its least and most, or at `height` when given. It never blocks a walker; a tree casts a shadow.
local function stand(parent: Instance, frame: CFrame, list: { Entry }, p: Vector3, rng: Random, height: number?): Model?
	local e = list[rng:NextInteger(1, #list)]
	local src = source(e.name)
	if not src then
		return nil
	end
	local copy = src:Clone()
	local model: Model
	if copy:IsA("Model") then
		model = copy
	else
		model = Instance.new("Model")
		copy.Parent = model
	end
	model.Name = e.name
	model.PrimaryPart = nil
	model.WorldPivot = CFrame.new()
	local _, size = model:GetBoundingBox()
	local want = height or rng:NextNumber(e.size[1], e.size[2])
	local ref = if e.wide then math.max(size.X, size.Z) else size.Y
	model:ScaleTo(model:GetScale() * want / math.max(ref, 0.01))
	local box, scaled = model:GetBoundingBox()
	local foot = box.Position - Vector3.new(0, scaled.Y / 2, 0)
	local stretch = e.stretch
	if stretch then
		for _, d in model:GetDescendants() do
			if d:IsA("BasePart") then
				local rel = d.Position - foot
				d.Size = Vector3.new(d.Size.X * stretch, d.Size.Y, d.Size.Z * stretch)
				d.Position = foot + Vector3.new(rel.X * stretch, rel.Y, rel.Z * stretch)
			end
		end
	end
	model.WorldPivot = CFrame.new(foot)
	model:PivotTo(frame * CFrame.new(p.X, -0.25, p.Z) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0))
	local tint = e.tints and e.tints[rng:NextInteger(1, #e.tints)]
	local tall = want >= 12
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanTouch = false
			d.CanQuery = false
			d.CastShadow = tall
			if tint then
				local lower = string.lower(d.Name)
				if not (string.find(lower, "trunk") or string.find(lower, "branch") or string.find(lower, "bark")) then
					setTint(d, tint)
				end
			end
		end
	end
	model.Parent = parent
	return model
end

-- A shade tree at `p`, `height` studs tall (or the usual), for a building's yard or a green.
function VillageGreenery.tree(parent: Instance, frame: CFrame, p: Vector3, height: number?, seed: number?): Model?
	return stand(parent, frame, TREES, p, Random.new(seed or math.floor(p.X * 7 + p.Z * 13)), height)
end

export type Ground = {
	free: (Vector3, number) -> boolean, -- is the ground free for something of this radius
	claim: (Vector3, number) -> (), -- take it
	spokes: { number }, -- the paths' angles out of the plaza (degrees, atan2(x, z))
	ringIn: number, -- the ring road's inner and outer edges (radius)
	ringOut: number,
	half: number, -- the fence line
	plaza: number, -- the plaza's radius
}

local function dirOf(degrees: number): Vector3
	local a = math.rad(degrees)
	return Vector3.new(math.sin(a), 0, math.cos(a))
end

-- the arcs between the paths, each from one path's angle to the next one's (clockwise), kept `clear` degrees off both
local function arcs(spokes: { number }, clear: number): { { number } }
	local s = table.clone(spokes)
	table.sort(s)
	local out = {}
	for i, a in s do
		local b = s[i % #s + 1] + (if i == #s then 360 else 0)
		if b - a > 2 * clear then
			table.insert(out, { a + clear, b - clear })
		end
	end
	return out
end

-- The greenery of the village's layer `m` (frame: the plot's at the ground's top).
function VillageGreenery.build(m: Instance, frame: CFrame, ground: Ground)
	local rng = Random.new(2611)
	local folder = Instance.new("Model")
	folder.Name = "Greenery"
	folder.Parent = m

	-- the boulevard: shade trees along the ring road's outside, evenly in each arc between two paths
	do
		local r = ground.ringOut + G.RingTrees[1]
		for _, arc in arcs(ground.spokes, G.RingTrees[3]) do
			local len = math.rad(arc[2] - arc[1]) * r
			local n = math.max(1, math.floor(len / G.RingTrees[2]) + 1)
			for k = 0, n - 1 do
				local a = if n == 1 then (arc[1] + arc[2]) / 2 else arc[1] + (arc[2] - arc[1]) * k / (n - 1)
				local p = dirOf(a) * r
				if ground.free(p, 3) then
					stand(folder, frame, TREES, p, rng)
					ground.claim(p, 3)
				end
			end
		end
	end

	-- the border inside the ring road: little planted beds, a bush with a clump of flowers either side along the road
	-- (single plants one by one read as scattered, not planted)
	do
		local r = ground.ringIn - G.RingBorder[1]
		for _, arc in arcs(ground.spokes, G.RingBorder[3]) do
			local len = math.rad(arc[2] - arc[1]) * r
			local n = math.max(1, math.floor(len / G.RingBorder[2]) + 1)
			for k = 0, n - 1 do
				local a = if n == 1 then (arc[1] + arc[2]) / 2 else arc[1] + (arc[2] - arc[1]) * k / (n - 1)
				local p = dirOf(a) * r
				if ground.free(p, 3.4) then
					ground.claim(p, 3.4)
					stand(folder, frame, BUSHES, p, rng)
					local along = Vector3.new(p.Z, 0, -p.X).Unit
					for _, s in { -1, 1 } do
						stand(folder, frame, FLOWERS, p + along * s * 2.3, rng)
					end
				end
			end
		end
	end

	-- garden islands on the lawns between the plaza and the ring road (they read as wide bare greens): a small tree,
	-- three bushes round it, flowers at its edge, wherever the nooks, greens and paths leave room (spots on a fine grid
	-- between the plaza and the border, in a shuffled order)
	do
		local step, room, most = G.Islands[1], G.Islands[2], G.Islands[3]
		local spots = {}
		local lim = ground.ringIn
		local x = -lim
		while x <= lim do
			local z = -lim
			while z <= lim do
				local p = Vector3.new(x, 0, z)
				if p.Magnitude > ground.plaza + room + 2 and p.Magnitude < ground.ringIn - room - 3 then
					table.insert(spots, p)
				end
				z += step
			end
			x += step
		end
		for i = #spots, 2, -1 do
			local j = rng:NextInteger(1, i)
			spots[i], spots[j] = spots[j], spots[i]
		end
		local made = 0
		for _, p in spots do
			if made < most and ground.free(p, room) then
				made += 1
				ground.claim(p, room)
				stand(folder, frame, TREES, p, rng, rng:NextNumber(G.SmallTree[1], G.SmallTree[2]))
				local turn = rng:NextNumber(0, math.pi * 2)
				for j = 0, 2 do
					local a = turn + j * math.pi * 2 / 3
					stand(folder, frame, BUSHES, p + Vector3.new(math.cos(a), 0, math.sin(a)) * 3.2, rng)
				end
				for j = 0, 3 do
					local a = turn + math.pi / 3 + j * math.pi / 2
					stand(folder, frame, FLOWERS, p + Vector3.new(math.cos(a), 0, math.sin(a)) * 4.4, rng)
				end
			end
		end
	end

	-- groves on the open land that is left: the spots on a grid with room for one, taken in a shuffled order so they
	-- spread over the whole village, as many as allowed
	do
		local step, least, room, most = G.Groves[1], G.Groves[2], G.Groves[3], G.Groves[4]
		local spots = {}
		local lim = ground.half - room - 4
		local x = -lim
		while x <= lim do
			local z = -lim
			while z <= lim do
				local p = Vector3.new(x, 0, z)
				if p.Magnitude >= least then
					table.insert(spots, p)
				end
				z += step
			end
			x += step
		end
		for i = #spots, 2, -1 do
			local j = rng:NextInteger(1, i)
			spots[i], spots[j] = spots[j], spots[i]
		end
		local made = 0
		for _, p in spots do
			if made >= most then
				break
			end
			if ground.free(p, room) then
				made += 1
				ground.claim(p, room)
				-- three trees round its middle, bushes under them, flowers on its sunny edge, a rock
				-- (one kind a grove: a red tree among green ones read as a red splash in one crown, 2026-11-25)
				local kind = { TREES[rng:NextInteger(1, #TREES)] }
				local turn = rng:NextNumber(0, math.pi * 2)
				for k = 0, 2 do
					local a = turn + k * math.pi * 2 / 3
					stand(folder, frame, kind, p + Vector3.new(math.cos(a), 0, math.sin(a)) * 4.5, rng)
				end
				for k = 0, 2 do
					local a = turn + math.pi / 3 + k * math.pi * 2 / 3
					stand(folder, frame, BUSHES, p + Vector3.new(math.cos(a), 0, math.sin(a)) * 5.5, rng)
				end
				for k = 0, 2 do
					local a = turn + k * 0.5
					stand(folder, frame, FLOWERS, p + Vector3.new(math.cos(a), 0, math.sin(a)) * 8, rng)
				end
				local a = turn + math.pi
				stand(folder, frame, ROCKS, p + Vector3.new(math.cos(a), 0, math.sin(a)) * 9, rng) -- (clear of a leaning trunk)
			end
		end
	end
end

return VillageGreenery
