-- The yard props of one area measured for overlaps at several levels, in a running Play (Server).
--   node tools/studio_mcp.js run tools/map/prop_overlaps.luau <studio_id> Server ARGS=<file>
-- The ARGS file holds one line: `<AreaName> <areaId> <level> <level> ...`, e.g. `PantryL1 pantry 10 20 30 40 50`.
-- Each level is applied through VillageEvents.AreaLevelChanged (the real upgrade path), then:
--   * a prop is a Model in the area or its AreaStage (kit pieces, worn sheet pieces, stations), or a group of loose
--     parts sharing a `Prop` attribute;
--   * every prop's box (in the area's own axes, 0.1 shrunk) is tested against every other prop's box (two that cross
--     are then tested part against part by the engine's geometry), and against
--     every part of the house, fence and paths by the engine's own geometry (GetPartsInPart with a probe the prop's
--     box for the candidates, then the prop's own parts against them; the meshes are made queryable for the test and
--     put back), ground flats left out (top under 0.7);
--   * a prop whose foot is under the ground's top is named too.
-- Prints one line a finding, `OVERLAPS 0` when a level is clean.
local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")

local args = string.split((ARGS :: string):gsub("%s+$", ""), " ")
local areaName, areaId = args[1], args[2]
local player = Players:GetPlayers()[1]
local plotN = player:GetAttribute("Plot") or 1
local area = workspace.Map:FindFirstChild("Plot" .. plotN):FindFirstChild(areaName)
local changed = ServerStorage.VillageEvents.AreaLevelChanged
-- a house piece that stands in a prop by design (the Garden's irrigation arches have their feet in the beds' soil)
-- (a nest wears its ribbon or tag, the hay store its broom)
local FITS = { Beds = "^IrrigationArch", BirdNest = "^Nest", HayBales_Stack = "^Broom" }
-- two props that stand one on the other by design (the fourth rod stands on the blue rock)
local PAIR_OK = { ["FishRock|RodStand"] = true, ["RodStand|FishRock"] = true }
-- (the pond's banks, jetty and water lie under the lawn: what stands there is not sunk)
local LOW_GROUND = { FishingPondL1 = true }
local SKIP = {} -- names that are not props (the area's own markers)
for _, n in { "UpgradePoint", "Highlight" } do
	SKIP[n] = true
end

-- areas without a floor part (the pond) are measured in the frame their stages are built in (AreaUpgrade)
local COLROW = { FishingPondL1 = { -1, 1 } }
local function frameOf(): CFrame
	local floor = area:FindFirstChild("Floor") or area:FindFirstChild("PenFloor")
	if not floor then
		local Layout = require(game.ReplicatedStorage.Shared.Layout) :: any
		local Config = require(game.ReplicatedStorage.Shared.Config) :: any
		local cr = COLROW[areaName]
		return Layout.plotAreaFacing(plotN, cr[1], cr[2]) * CFrame.new(0, Config.Map.GroundY or 2, 0)
	end
	local top = floor.Position.Y + floor.Size.Y / 2
	return CFrame.new(floor.Position.X, top, floor.Position.Z) * floor.CFrame.Rotation
end

local CORNERS = {}
for _, x in { -1, 1 } do
	for _, y in { -1, 1 } do
		for _, z in { -1, 1 } do
			table.insert(CORNERS, Vector3.new(x, y, z))
		end
	end
end

local function partBox(frame: CFrame, p: BasePart): (Vector3, Vector3)
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	local h = p.Size / 2
	for _, c in CORNERS do
		local q = frame:PointToObjectSpace((p.CFrame * CFrame.new(h * c)).Position)
		lo, hi = lo:Min(q), hi:Max(q)
	end
	return lo, hi
end

local function visible(d: Instance): boolean
	return d:IsA("BasePart") and (d.Transparency < 0.95 or d.CanCollide)
end

local function measure(level: number): { string }
	local frame = frameOf()
	local found = {}
	local props = {}
	local owned: { [BasePart]: boolean } = {}
	local function addProp(name: string, parts: { BasePart })
		local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
		for _, p in parts do
			local a, b = partBox(frame, p)
			lo, hi = lo:Min(a), hi:Max(b)
			owned[p] = true
		end
		-- (a model whose foot is high on the house is the house's own ornament, an emblem on a gable; furniture on a
		-- hall floor, up to 2.2, is a prop: it was missed while this read 1.5, 2026-11-24)
		if #parts > 0 and lo.Y < 2.6 then
			table.insert(props, { name = name, lo = lo + Vector3.one * 0.1, hi = hi - Vector3.one * 0.1, parts = parts })
		end
	end
	local stage = area:FindFirstChild("AreaStage") or area:FindFirstChild("PondStage")
	local groups: { [string]: { BasePart } } = {}
	for _, holder in { area, stage } do
		if holder then
			for _, d in holder:GetChildren() do
				if d:IsA("Model") and d ~= stage and not SKIP[d.Name] then
					local parts = {}
					for _, p in d:GetDescendants() do
						if visible(p) then
							table.insert(parts, p)
						end
					end
					addProp(d.Name, parts)
				elseif d:IsA("BasePart") and d:GetAttribute("Prop") then
					local key = d:GetAttribute("Prop") :: string
					groups[key] = groups[key] or {}
					table.insert(groups[key], d)
				end
			end
		end
	end
	for key, parts in groups do
		addProp(key, parts)
	end
	-- the house, fence and paths: every other part of the area that stands above the ground, queryable for the test
	local others, wasQuery = {}, {}
	for _, holder in { area, stage } do
		if holder then
			for _, d in holder:GetDescendants() do
				if visible(d) and not owned[d] and not d:FindFirstAncestor("Nature") and not SKIP[d.Name] then
					local _, hi = partBox(frame, d)
					if hi.Y > 0.7 then
						table.insert(others, d)
						wasQuery[d] = d.CanQuery
						d.CanQuery = true
					end
				end
			end
		end
	end
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = others
	local probe = Instance.new("Part")
	probe.Anchored, probe.CanCollide, probe.Transparency = true, false, 1
	probe.Parent = workspace
	-- two props whose boxes cross are then tested part by part, by the engine's geometry (a hoist's load hangs over
	-- the cart it serves: their boxes cross, their parts must not)
	for _, a in props do
		for _, p in a.parts do
			wasQuery[p] = if wasQuery[p] == nil then p.CanQuery else wasQuery[p]
			p.CanQuery = true
		end
	end
	local function partsCross(a: any, b: any): boolean
		local only = OverlapParams.new()
		only.FilterType = Enum.RaycastFilterType.Include
		only.FilterDescendantsInstances = b.parts
		for _, p in a.parts do
			if #workspace:GetPartsInPart(p, only) > 0 then
				return true
			end
		end
		return false
	end
	for i, a in props do
		for j = i + 1, #props do
			local b = props[j]
			local o = a.hi:Min(b.hi) - a.lo:Max(b.lo)
			if o.X > 0 and o.Y > 0 and o.Z > 0 and not PAIR_OK[a.name .. "|" .. b.name] and partsCross(a, b) then
				table.insert(
					found,
					string.format("L%d prop %s x %s by %.1f,%.1f,%.1f", level, a.name, b.name, o.X, o.Y, o.Z)
				)
			end
		end
		local hitNames = {}
		probe.Size = a.hi - a.lo
		probe.CFrame = frame * CFrame.new((a.lo + a.hi) / 2)
		-- (the box finds the candidates; a prop's own parts must really cross one: a rod leaning out over a rail
		-- widens the box, not the stand)
		local near = {}
		for _, p in workspace:GetPartsInPart(probe, params) do
			if not (FITS[a.name] and p.Name:match(FITS[a.name])) then
				table.insert(near, p)
			end
		end
		if #near > 0 then
			local only = OverlapParams.new()
			only.FilterType = Enum.RaycastFilterType.Include
			only.FilterDescendantsInstances = near
			for _, own in a.parts do
				for _, p in workspace:GetPartsInPart(own, only) do
					hitNames[p.Name] = true
				end
			end
		end
		local list = {}
		for n in hitNames do
			table.insert(list, n)
		end
		if #list > 0 then
			table.sort(list)
			local c = (a.lo + a.hi) / 2
			table.insert(
				found,
				string.format("L%d prop %s (%.1f,%.1f) x %s", level, a.name, c.X, c.Z, table.concat(list, ","))
			)
		end
		if a.lo.Y < -0.4 and not LOW_GROUND[areaName] then
			table.insert(found, string.format("L%d prop %s sinks %.1f", level, a.name, a.lo.Y))
		end
	end
	probe:Destroy()
	for d, q in wasQuery do
		d.CanQuery = q
	end
	if #found == 0 then
		table.insert(found, string.format("L%d OVERLAPS 0 (%d props)", level, #props))
	end
	return found
end

local out = {}
for k = 3, #args do
	local level = tonumber(args[k]) :: number
	changed:Fire(player, areaId, level)
	task.wait(2.5)
	for _, line in measure(level) do
		table.insert(out, line)
	end
end
return table.concat(out, "\n")
