--!strict
-- The Town Hall's orders (the owner, 2026-12-03; Config.TownHall): each UTC day three orders for goods the player already
-- makes, rolled once and saved as rolled (`farm.orders`, like the daily quests), handed in at the Town Hall for coins and, for
-- the hard one, a Recruit Token. A hand-in is all or nothing: it takes exactly the goods and pays exactly the reward.
-- Pure rules: no Roblox. Where the player stands is the server's to check (VillageRequests env.atTownHall).
local Boosts = if script then require(script.Parent.Boosts) else require("./Boosts")
local Config = if script then require(script.Parent.Config) else require("./Config")
local FarmState = if script then require(script.Parent.FarmState) else require("./FarmState")
local Food = if script then require(script.Parent.Food) else require("./Food")
local Harvest = if script then require(script.Parent.Harvest) else require("./Harvest")
local Rewards = if script then require(script.Parent.Rewards) else require("./Rewards")
local Rng = if script then require(script.Parent.Rng) else require("./Rng")

type Farm = typeof(FarmState.newFarm(0))
type Order = typeof(FarmState.newOrders().list[1])

local C = Config.TownHall

local TownOrders = {}

-- Whether the Town Hall stands at this village level.
function TownOrders.open(farm: Farm): boolean
	return FarmState.villageLevel(farm.areas) >= Config.VillagePlan.TownHall[4]
end

-- ===== what can be asked for =====

-- Raw fish and vegetables whose rarity the pond or the garden has reached: a rarity opens at the kitchen level its dishes do
-- (Config.Food.DishRarities), read against the level of the area that makes it. (Meat needs a paddock: never asked.)
local function foods(farm: Farm): { string }
	local out = {}
	local kinds = Config.Food.Kinds :: any
	for _, source in { { "fishing", Config.Food.FishOrder }, { "garden", Config.Food.VegOrder } } :: { { any } } do
		local area, order = source[1], source[2]
		for _, id in order do
			local opens = (Config.Food.DishRarities :: any)[kinds[id].rarity].kitchenLevel
			if (farm.areas :: any)[area].level >= opens then
				table.insert(out, id)
			end
		end
	end
	return out
end

-- The materials of the Config.Harvest tiers the village level and the Forge's pickaxes open.
local function materials(farm: Farm): { string }
	local out = {}
	for tier, def in Config.Harvest.Tiers do
		if
			FarmState.villageLevel(farm.areas) >= Harvest.openLevel(tier)
			and farm.pickaxes >= Harvest.picksNeeded(tier)
		then
			table.insert(out, def.item)
		end
	end
	return out
end

-- The dishes the kitchen can cook now that the Market also buys (a spice dish is a batch that cannot be sold).
local function dishes(farm: Farm): { string }
	local out = {}
	for _, id in Config.Food.DishOrder do
		if Food.sellable(id) and Food.recipeUnlocked(id, farm.areas.kitchen.level) then
			table.insert(out, id)
		end
	end
	return out
end

-- The goods a tier may ask for, by its source.
local function pool(farm: Farm, source: string): { string }
	if source == "food" then
		return foods(farm)
	elseif source == "material" then
		return materials(farm)
	end
	return dishes(farm)
end

-- ===== the roll =====

-- The three orders of `day` for this farm (the same seed and day on the same farm always give the same ones). A tier with
-- nothing to ask for is left out.
function TownOrders.make(farm: Farm, seed: number, day: number): { Order }
	local rng = Rng.new(math.floor(seed) % 2147483647 * 7919 + day * 104729 + 977)
	local level = FarmState.villageLevel(farm.areas)
	local list: { Order } = {}
	for _, tier in C.Tiers do
		local goods = pool(farm, tier.source)
		if #goods > 0 then
			local id = rng:pick(goods)
			local count = tier.base + level // tier.step
			local coins = Rewards.grant({ coins = tier.coins }, farm).coins
			if tier.source == "dish" then
				local price = Food.dishValue((Config.Food.Dishes :: any)[id], "price")
				coins = math.max(coins, math.ceil(price * count * C.Markup))
			end
			table.insert(list, { kind = tier.source, id = id, count = count, coins = coins, tokens = tier.tokens })
		end
	end
	return list
end

-- Whether today's orders are not rolled yet (the server looks, then calls ensure). A day already rolled is never rolled
-- again, even with an empty list (a repair that dropped damaged orders keeps the day, so paid orders cannot come back).
function TownOrders.stale(farm: Farm, now: number): boolean
	return TownOrders.open(farm) and farm.orders.day ~= Rewards.dayOf(now)
end

-- Rolls today's orders when the Town Hall stands and the farm has none for today. Returns whether it did.
function TownOrders.ensure(farm: Farm, seed: number, now: number): boolean
	if not TownOrders.stale(farm, now) then
		return false
	end
	local list = TownOrders.make(farm, seed, Rewards.dayOf(now))
	local done = {}
	for _ in list do
		table.insert(done, false)
	end
	farm.orders = { day = Rewards.dayOf(now), list = list, done = done }
	return true
end

-- ===== handing in =====

-- The store an order's goods are kept in.
local function stock(farm: Farm, kind: string): { [string]: number }
	if kind == "material" then
		return farm.materials
	end
	return if kind == "food" then farm.storehouse else farm.fridge
end

-- Hands in order `index` of `day` (the day the player's card showed), all or nothing. (ok, reason?, coins credited?):
-- "NO_HALL", "NO_ORDER" (no such order, or the day turned since the card was drawn), "TAKEN" (done already), "SHORT" (not
-- enough of the goods in their store).
function TownOrders.deliver(farm: Farm, index: any, day: any, now: number): (boolean, string?, number?)
	if not TownOrders.open(farm) then
		return false, "NO_HALL", nil
	end
	local orders = farm.orders
	local order = if type(index) == "number" then orders.list[index] else nil
	if order == nil or orders.day ~= Rewards.dayOf(now) or day ~= orders.day then
		return false, "NO_ORDER", nil
	elseif orders.done[index] then
		return false, "TAKEN", nil
	end
	local store = stock(farm, order.kind)
	local held = store[order.id] or 0
	if held < order.count then
		return false, "SHORT", nil
	end
	if order.kind == "material" then
		(store :: any)[order.id] = if held > order.count then held - order.count else nil
	else
		Food.take(store, order.id, order.count)
	end
	local items = if order.tokens > 0
		then { { kind = "material", id = Config.Inn.Token, count = order.tokens } }
		else {}
	local _, coins = Rewards.pay(farm, { coins = order.coins, luck = 0, spins = 0, items = items }, now)
	orders.done[index] = true
	return true, nil, coins
end

-- ===== what the client draws =====

local function nameOf(order: Order): string
	local named: any = if order.kind == "food"
		then Config.Food.Kinds
		elseif order.kind == "dish" then Config.Food.Dishes
		else Config.Dungeon.Materials
	return named[order.id].name
end

-- What the client draws (the server sends it as JSON): `open` the Town Hall stands, `day` the orders' day (sent back with a
-- hand-in), `reset` the server time of the next
-- UTC midnight (new orders), `orders` today's, each { kind, id, name, count, have, coins, tokens, done }: `have` is what
-- the right store holds now, `coins` is what the hand-in pays (the boosts on it, as Rewards.view shows quests).
function TownOrders.view(farm: Farm, now: number): { [string]: any }
	local orders: { { [string]: any } } = {}
	if farm.orders.day == Rewards.dayOf(now) then
		for index, order in farm.orders.list do
			table.insert(orders, {
				kind = order.kind,
				id = order.id,
				name = nameOf(order),
				count = order.count,
				have = stock(farm, order.kind)[order.id] or 0,
				coins = Boosts.earn(farm, order.coins, now),
				tokens = order.tokens,
				done = farm.orders.done[index] == true,
			})
		end
	end
	return {
		open = TownOrders.open(farm),
		day = farm.orders.day,
		reset = (Rewards.dayOf(now) + 1) * 86400,
		orders = orders,
	}
end

return TownOrders
