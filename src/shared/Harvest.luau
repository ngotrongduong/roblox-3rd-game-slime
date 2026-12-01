--!strict
-- Taking a village build material out of the world by hand (Config.Harvest; the owner, 2026-12-01: "lúc đầu người chơi
-- phải chạy ra ngoài chặt cây", "người chơi có thể thu thập trực tiếp trong map nhưng có giới hạn bởi level của làng").
-- Pure rules; the server (server/Harvest) stands the nodes on the real ground, holds the prompts and pays. Positions are
-- the plan's (x east, z south).
-- Nothing of this is saved: a node's yield goes straight into farm.materials, and the throttle is the world itself -
-- the swings, the walk between nodes and how long a node takes to grow back (tools/balance/material_road.luau).
local Config = if script then require(script.Parent.Config) else require("./Config")
local FarmState = if script then require(script.Parent.FarmState) else require("./FarmState")
local Rewards = if script then require(script.Parent.Rewards) else require("./Rewards")
local Rng = if script then require(script.Parent.Rng) else require("./Rng")
local Village = if script then require(script.Parent.Village) else require("./Village")
local WorldPacks = if script then require(script.Parent.WorldPacks) else require("./WorldPacks")

type Farm = typeof(FarmState.newFarm(0))
type Rng = typeof(Rng.new(0))

local H = Config.Harvest

local Harvest = {}

local cells: { { id: string, x: number, z: number } }? = nil

-- The village level a tier's nodes open at: tier 1 from the first level, each next tier an era later, so the level of
-- the village is what lets a player take the richer material at all.
function Harvest.openLevel(tier: number): number
	return (tier - 1) * H.TierLevels + 1
end

-- How long one node of this tier takes to break, in seconds.
function Harvest.holdSeconds(tier: number): number
	local def = H.Tiers[tier]
	return if def then def.hits * H.SwingSeconds else 0
end

-- Studs a tier keeps between its nodes: the walk its numbers were balanced for, at the world's own walking speed.
function Harvest.apartStuds(tier: number): number
	local def = H.Tiers[tier]
	return if def then def.walkSeconds * Config.World.WalkSpeed else 0
end

-- A spot for one node of `tier`, or nil when Tries tries found none: a random cell of the packs' grid, jittered, inside
-- the tier's own region, clear of places, at least apartStuds from every point of `taken` ({ x, z } each) and, when
-- given, accepted by `ground` (the server's look at the real land there).
function Harvest.spot(
	rng: Rng,
	tier: number,
	taken: { { number } },
	ground: ((x: number, z: number) -> boolean)?
): (number?, number?)
	local def = H.Tiers[tier]
	if not def then
		return nil, nil
	end
	local all = cells or WorldPacks.cells()
	cells = all
	local jitter = Config.World.Packs.JitterStuds
	local apart = Harvest.apartStuds(tier)
	for _ = 1, H.Tries do
		local cell = rng:pick(all)
		local x = cell.x + (rng:next() * 2 - 1) * jitter
		local z = cell.z + (rng:next() * 2 - 1) * jitter
		local free = WorldPacks.region(x, z) == def.region and WorldPacks.clear(x, z)
		if free then
			for _, other in taken do
				if (x - other[1]) ^ 2 + (z - other[2]) ^ 2 < apart ^ 2 then
					free = false
					break
				end
			end
		end
		if free and (ground == nil or ground(x, z)) then
			return x, z
		end
	end
	return nil, nil
end

-- Breaks one node of `tier` into the farm: the tier's yield of its material, or 0 with the village level it waits for
-- when the farm is not far enough along.
function Harvest.chop(farm: Farm, tier: number, now: number): (number, number?)
	local def = H.Tiers[tier]
	if not def then
		return 0, nil
	end
	local need = Harvest.openLevel(tier)
	if Village.level(farm) < need then
		return 0, need
	end
	Rewards.pay(farm, {
		coins = 0,
		luck = 0,
		spins = 0,
		items = { { kind = "material", id = def.item, count = def.yield } },
	}, now)
	return def.yield, nil
end

return Harvest
