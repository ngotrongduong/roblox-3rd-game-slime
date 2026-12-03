-- Every prop of one area measured against a real person and against its house, in a running Play (Server): the
-- owner's rule (2026-11-24) that nothing stands toy-sized beside a big house, nor giant beside small things.
--   node tools/studio_mcp.js run tools/map/prop_scale.luau <studio_id> Server ARGS=<file>
-- The ARGS file holds one line, as for prop_overlaps: `<AreaName> <areaId> <level> <level> ...`.
-- The village's layer (its level set beforehand, e.g. by the Debug sheet's presets): `Village <prop pattern> <house
-- pattern> <label>`, e.g. `Village ^Inn ^Inn%d$ 16`: the VillageStage's models whose names match the first pattern, the
-- house the one matching the second, as it stands now.
-- The yardstick: a player is 5 studs and stands for 1.75 m, so 1 m is 5 / 1.75 studs. Each prop (a Model in the area
-- or its stage, or loose parts sharing a `Prop` attribute) is named by the first pattern of SIZES its name matches,
-- with the height a real one has (metres, lowest and highest); its measured height is printed in metres and marked
-- TOO SMALL or TOO BIG outside that band. A prop no pattern names is printed UNRATED with its height: the checker
-- judges it by eye and adds its pattern here. The house's height is printed first; a prop taller than the house, or
-- a building-sized one under a third of it, is named as well.
local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")

local METRE = 5 / 1.75
-- name pattern (Lua, matched against the model's name) -> real height in metres { lowest, highest }; first match wins
local SIZES: { { any } } = {
	-- (the garden's, 2026-11-24: before the general names they contain)
	{ "VegBin", 0.5, 1.2 }, -- (a harvest crate on legs)
	{ "CompostBin", 0.8, 1.5 },
	{ "FruitTree", 3.5, 6 },
	{ "PottedTree", 1.8, 3.2 }, -- (a young fruit tree in a tub, indoors)
	{ "BushPot", 1, 2.2 },
	{ "PotGroup", 0.4, 1.3 },
	{ "PropPotUrn", 0.7, 1.4 }, -- (a garden urn on its foot)
	{ "PropPot", 0.5, 1.1 }, -- (a big patio flower pot)
	{ "PottingBench", 1.5, 2.3 },
	{ "GardenTools", 1.6, 2.4 },
	{ "VineTrellis", 1.6, 3 },
	{ "VineCanopy", 0.1, 0.6 },
	{ "GrapeBunch", 0.25, 0.7 }, -- (with its leaves)
	{ "HerbRack", 0.3, 0.8 },
	-- (the breeding house's, 2026-11-24)
	{ "BreedNest", 0.4, 1.6 }, -- (a raised nest bowl, a canopy over it in the later eras)
	{ "NurseryBed", 0.4, 1.6 },
	{ "SlimeBed", 0.3, 1.4 },
	{ "FeedStation", 0.8, 1.9 },
	{ "EggCare", 0.8, 1.9 },
	{ "WarmLamp", 1.2, 2.6 },
	{ "WaterTrough", 0.4, 1.2 },
	{ "EggShelf", 1.2, 2.4 },
	{ "BroodShelter", 2.4, 5 },
	{ "Incubator", 1.2, 2.6 },
	-- (the dock's, 2026-11-24)
	{ "FishCounter", 0.8, 1.6 }, -- (a cleaning table, a canopy pole in the later eras)
	{ "Workbench", 0.8, 1.2 },
	{ "BaitShed", 3.4, 7 }, -- (worn larger beside the grown boathouse)
	{ "BoatRepair", 0.9, 1.8 }, -- (a rowing boat up on trestles)
	{ "Bollard", 0.4, 1 },
	{ "TrapStack", 0.6, 1.5 },
	{ "FishBucket", 0.3, 0.7 },
	{ "FishBin", 0.5, 1.2 },
	{ "FishCooler", 0.4, 1 },
	{ "FishRock", 0.3, 1.5 },
	{ "RodStand", 0.8, 1.8 },
	{ "Buoy", -0.5, 1.5 }, -- (floating: its foot under the water)
	{ "^Dock$", 0.6, 1.6 }, -- (the pier: its rails over its planks)
	-- (the training ground's, 2026-11-24)
	{ "StrengthRig", 0.9, 2.4 },
	{ "AgilityRig", 0.3, 2.8 }, -- (a tyre run lies low, a climbing wall stands tall)
	{ "RestStation", 0.4, 2.2 },
	{ "GearStand", 1.1, 2.2 },
	{ "TrainDummy", 1.6, 2.2 }, -- (a person-sized target)
	{ "ArcheryButt", 1.5, 2.2 },
	{ "PunchBag", 2, 2.8 },
	{ "HallRack", 1.8, 3 }, -- (a tall hall's wall rack, spears standing in it)
	{ "Bleacher", 1.1, 2.4 },
	{ "GearShed", 2.8, 5.5 },
	{ "WavingFlag", 3, 8 },
	{ "Scarecrow", 1.5, 2.3 },
	{ "Tumbler", 0.8, 1.6 },
	{ "Composter", 1.2, 2.2 },
	{ "Pump", 1, 1.8 },
	{ "Sprinkler", 0.5, 2.5 },
	{ "Tiller", 0.8, 1.4 },
	{ "Spreader", 0.7, 1.4 },
	{ "Drone", 0.2, 0.8 },
	{ "GardenBot", 0.8, 1.6 },
	{ "WateringCan", 0.3, 0.6 },
	{ "Repeller", 1.5, 3 },
	{ "Pinwheel", 1.5, 3 },
	{ "Fern", 0.3, 1.2 },
	{ "Wildflower", 0.2, 0.8 },
	{ "Rotor", 4, 15 }, -- (a windmill's sails or wheel)
	{ "Shelter", 2.8, 5.5 },
	{ "Shed", 2.8, 5.5 },
	{ "Hut", 2.8, 5.5 },
	{ "Canopy", 2.8, 5.5 },
	{ "Gazebo", 2.8, 5 },
	{ "Silo", 4, 14 },
	{ "Container", 2.3, 3 },
	{ "Tank", 1.2, 8 },
	{ "Vat", 1, 2.5 },
	{ "Bin", 1.6, 2.6 },
	{ "Hopper", 1.5, 3.5 },
	{ "Urn", 0.8, 2 },
	{ "BarrelRack", 0.8, 2 }, -- (barrels lying in a cradle)
	{ "Rack", 2, 2.8 },
	{ "Shelf", 1.4, 2.6 },
	{ "Cupboard", 1.6, 2.4 },
	{ "Cabinet", 1.2, 2.4 },
	{ "Dresser", 1.5, 2.4 },
	{ "Scale", 1.2, 2.2 },
	{ "Barrel", 0.7, 1.3 },
	{ "Firewood", 0.6, 1.5 }, -- (logs stacked against a wall)
	{ "Pallet", 0.9, 1.9 },
	{ "Tote", 0.3, 0.8 },
	{ "Crate", 0.4, 2 },
	{ "Box", 0.3, 1.2 },
	{ "Sack", 0.4, 1.1 },
	{ "Table", 0.7, 1.1 },
	{ "Bench", 0.4, 1.1 },
	{ "Chair", 0.8, 1.1 },
	{ "Stool", 0.4, 0.9 },
	{ "Hob", 0.8, 2.4 },
	{ "Stove", 0.8, 2.4 },
	{ "Oven", 1, 2.4 },
	{ "Lamp", 1.8, 3.5 },
	{ "LanternPost", 2.4, 3.5 }, -- (a yard post over a person's head, not a hand lantern)
	{ "Lantern", 0.3, 3.5 },
	{ "Wheelbarrow", 0.6, 1.1 },
	{ "Vault", 1, 2.2 },
	{ "Statue", 1, 6 },
	{ "Cart", 0.9, 2 },
	{ "Wagon", 1.5, 3 },
	{ "Forklift", 2, 2.6 },
	{ "Conveyor", 0.8, 1.6 },
	{ "HoistJib", 2, 4 }, -- (an arm on the loft's edge, not a post on the ground)
	{ "Hoist", 2.5, 5.5 },
	{ "Jib", 2.5, 5.5 },
	{ "Crane", 3, 8 },
	{ "RobotArm", 1.5, 3.5 },
	{ "Ladder", 2, 5 },
	{ "Well", 1, 3 },
	{ "Fence", 0.8, 1.6 },
	{ "Bed", 0.3, 1.2 },
	{ "Hay", 0.4, 2 },
	{ "Tree", 3, 15 },
	{ "Bush", 0.4, 2 },
	{ "Flower", 0.1, 1.2 },
	{ "Plant", 0.2, 1.5 },
	{ "Bucket", 0.25, 0.5 },
	{ "Sign", 1, 3 },
	-- (the pasture's livestock, 2026-12-01: a real hen, pig and cow at the withers; Config.Pens.height places them)
	{ "PfHen", 0.4, 0.8 },
	{ "PfPig", 0.7, 1.0 },
	{ "PfCow", 1.3, 1.7 },
	-- (the Inn's bar terrace, 2026-12-03: a counter 1.1 m under a roof a player walks under, 2.4 m at its lowest edge;
	-- built 1.5x real by the owner's word the same day, sized to the slimes: Config.Inn.Scale)
	{ "InnBar", 5.1, 6.9 },
	{ "InnSupply", 1.0, 2.0 }, -- (the bar's barrels and crates beside it, at its 1.5x)
	{ "^Inn%d$", 8, 14 }, -- (the Inn itself: two storeys and a roof)
}
-- names that stand for a whole small building: under a quarter of the house they read as toys
local BUILDING = { "Shelter", "Shed", "Hut", "Canopy", "Gazebo", "Silo" }

local args = string.split((ARGS :: string):gsub("%s+$", ""), " ")
local areaName, areaId = args[1], args[2]
local player = Players:GetPlayers()[1]
local plotN = player:GetAttribute("Plot") or 1
local area = workspace.Map:FindFirstChild("Plot" .. plotN):FindFirstChild(areaName)
-- (the village's layer: only the models matching `only`, its house the one matching `housePattern`)
local only = if areaName == "Village" then areaId else nil
local housePattern = if only then args[3] else nil
local changed = ServerStorage.VillageEvents.AreaLevelChanged

local function frameOf(): CFrame
	local floor = area:FindFirstChild("Floor") or area:FindFirstChild("PenFloor")
	if not floor then
		local shared = game:GetService("ReplicatedStorage").Shared
		local groundY = require(shared.Config).Map.GroundY or 2
		if not area:IsA("PVInstance") then
			-- (a holder with no part of its own, like the pasture's Pens folder: the plot's own frame is the yardstick)
			return require(shared.Layout).plotFrame(plotN) * CFrame.new(0, groundY, 0)
		end
		-- (the pond has no floor part: its lawn is the village's ground)
		local pivot = area:GetPivot()
		return CFrame.new(pivot.X, groundY, pivot.Z) * pivot.Rotation
	end
	return CFrame.new(floor.Position.X, floor.Position.Y + floor.Size.Y / 2, floor.Position.Z) * floor.CFrame.Rotation
end

-- (a rope is the hoist's reach, not its load's size)
local function visible(d: Instance): boolean
	return d:IsA("BasePart") and d.Transparency < 0.95 and d.Name ~= "Rope"
end

local function rate(name: string): (number?, number?, string?)
	for _, s in SIZES do
		if name:find(s[1]) then
			return s[2], s[3], s[1]
		end
	end
	return nil
end

local function measure(level: number): { string }
	local frame = frameOf()
	local out = {}
	local function box(parts: { BasePart }): (Vector3, Vector3)
		local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
		for _, p in parts do
			local h = p.Size / 2
			for _, x in { -1, 1 } do
				for _, y in { -1, 1 } do
					for _, z in { -1, 1 } do
						local q = frame:PointToObjectSpace((p.CFrame * CFrame.new(h * Vector3.new(x, y, z))).Position)
						lo, hi = lo:Min(q), hi:Max(q)
					end
				end
			end
		end
		return lo, hi
	end
	local stage = area:FindFirstChild("AreaStage")
		or area:FindFirstChild("PondStage")
		or area:FindFirstChild("VillageStage")
	-- the house: the stage's own parts (not its props' parts), their top above the floor
	local houseParts = {}
	if stage and housePattern then
		for _, d in stage:GetChildren() do
			if d:IsA("Model") and d.Name:find(housePattern) then
				for _, p in d:GetDescendants() do
					if visible(p) then
						table.insert(houseParts, p)
					end
				end
			end
		end
	elseif stage then
		for _, d in stage:GetChildren() do
			if visible(d) then
				table.insert(houseParts, d)
			end
		end
	end
	local _, houseHi = box(houseParts)
	local house = if #houseParts > 0 then houseHi.Y else 0
	table.insert(out, string.format("L%d house %.1f studs = %.1f m", level, house, house / METRE))
	local props: { [string]: { BasePart } } = {}
	local n = 0
	-- the pasture's paddocks keep their animals one level deeper (Pens/Pen_Hen/PfHen), so each one is a holder too
	local holders: { Instance? } = { area, stage }
	for _, d in area:GetChildren() do
		if d:IsA("Model") and d.Name:find("^Pen_") then
			table.insert(holders, d)
		end
	end
	for _, holder in holders do
		if holder then
			for _, d in holder:GetChildren() do
				if only and not d.Name:find(only) then
					continue
				end
				if d:IsA("Model") and d ~= stage and not d.Name:find("^Pen_") then
					local parts = {}
					for _, p in d:GetDescendants() do
						if visible(p) then
							table.insert(parts, p)
						end
					end
					if #parts > 0 then
						n += 1
						props[d.Name .. "#" .. n] = parts
					end
				elseif d:IsA("BasePart") and d:GetAttribute("Prop") then
					local key = d:GetAttribute("Prop") :: string
					props[key] = props[key] or {}
					table.insert(props[key], d)
				end
			end
		end
	end
	local lines = {}
	for key, parts in props do
		local name = string.split(key, "#")[1]
		local lo, hi = box(parts)
		local h = hi.Y - math.max(lo.Y, 0)
		local wide = math.max(hi.X - lo.X, hi.Z - lo.Z)
		local m = h / METRE
		local low, high, kind = rate(name)
		local mark = "UNRATED"
		if low and high then
			mark = if m < low then "TOO SMALL" elseif m > high then "TOO BIG" else "ok"
		end
		local note = ""
		if house > 0 and h > house then
			note = " (taller than the house)"
		end
		for _, b in BUILDING do
			if kind == b and house > 0 and h < house / 4 then
				note ..= " (a building under a quarter of the house)"
			end
		end
		if lo.Y > 1.5 then
			note ..= string.format(" (raised %.1f)", lo.Y)
		end
		table.insert(
			lines,
			string.format(
				"L%d %-9s %s: %.1f m high, %.1f m wide%s%s",
				level,
				mark,
				name,
				m,
				wide / METRE,
				if low then string.format(" (a real %s: %.1f-%.1f m)", kind, low, high) else "",
				note
			)
		)
	end
	table.sort(lines)
	for _, l in lines do
		table.insert(out, l)
	end
	return out
end

local out = {}
if only then
	return table.concat(measure(tonumber(args[4]) or 0), "\n")
end
for k = 3, #args do
	local level = tonumber(args[k]) :: number
	changed:Fire(player, areaId, level)
	task.wait(2.5)
	for _, line in measure(level) do
		table.insert(out, line)
	end
end
return table.concat(out, "\n")
