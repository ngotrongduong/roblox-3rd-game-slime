--!strict
-- The Town Hall's orders: three a day rolled from a seed and saved as rolled, only goods the player can get now, a hand-in
-- that is all or nothing, and the schema-21 save.
local Config = require("../../src/shared/Config")
local FarmKit = require("../lib/FarmKit")
local FarmSave = require("../../src/shared/FarmSave")
local FarmState = require("../../src/shared/FarmState")
local Food = require("../../src/shared/Food")
local ProfileLogic = require("../../src/shared/ProfileLogic")
local TownOrders = require("../../src/shared/TownOrders")
local VillageRequests = require("../../src/shared/VillageRequests")

local DAY = 20000
local NOW = DAY * 86400 + 100
local HALL = Config.VillagePlan.TownHall[4]

-- A farm with every area at `level`.
local function farm(level: number): any
	local f: any = FarmKit.farm(NOW)
	for _, area in f.areas do
		area.level = level
	end
	return f
end

local function copy(v: any): any
	return ProfileLogic.deepCopy(v)
end

-- A farm at the hall's level with today's orders rolled and every order's goods in the right store (3 more than asked).
local function stocked(): any
	local f = farm(HALL)
	TownOrders.ensure(f, 11, NOW)
	for _, order in f.orders.list do
		local store = if order.kind == "material"
			then f.materials
			elseif order.kind == "food" then f.storehouse
			else f.fridge
		store[order.id] = order.count + 3
	end
	return f
end

return function(T: any)
	T.test("three orders a day, one a tier; the same seed and day give the same ones, a new day new ones", function()
		local f = farm(HALL)
		T.eq(TownOrders.stale(f, NOW), true)
		T.eq(TownOrders.ensure(f, 5, NOW), true)
		T.eq(#f.orders.list, #Config.TownHall.Tiers)
		T.eq(#f.orders.done, #f.orders.list)
		T.eq(f.orders.day, DAY)
		T.eq(f.orders.list[#f.orders.list].tokens, 1, "the hard order pays a Recruit Token")
		T.eq(f.orders.list[1].tokens, 0)
		-- (rolled once: asking again the same day changes nothing, whatever the seed)
		local rolled = copy(f.orders)
		T.eq(TownOrders.ensure(f, 99, NOW + 3000), false)
		T.same(f.orders, rolled)
		T.same(TownOrders.make(farm(HALL), 5, DAY), rolled.list)
		-- (a new day rolls again; over a week at least one of the lists differs from the first)
		local differs = false
		for step = 1, 7 do
			differs = differs or not pcall(T.same, TownOrders.make(farm(HALL), 5, DAY + step), rolled.list)
		end
		T.ok(differs)
		T.eq(TownOrders.ensure(f, 5, NOW + 86400), true)
		T.eq(f.orders.day, DAY + 1)
		T.eq(f.orders.done[1], false)
	end)

	T.test("no orders before the Town Hall stands", function()
		local f = farm(HALL - 1)
		T.eq(TownOrders.stale(f, NOW), false)
		T.eq(TownOrders.ensure(f, 5, NOW), false)
		T.same(f.orders, FarmState.newOrders())
	end)

	T.test("only goods the player can get now", function()
		local seen: { [string]: boolean } = {}
		for seed = 1, 300 do
			-- level 10: the first tier of timber only, no pickaxe, the kitchen's recipes of level 10, rarities opened by 10
			local f = farm(HALL)
			for _, order in TownOrders.make(f, seed, DAY) do
				seen[order.kind .. "/" .. order.id] = true
				if order.kind == "material" then
					T.eq(order.id, "timber")
				elseif order.kind == "food" then
					local rarity = (Config.Food.Kinds :: any)[order.id].rarity
					T.ok((Config.Food.DishRarities :: any)[rarity].kitchenLevel <= 10, order.id)
					T.ok((Config.Food.Kinds :: any)[order.id].group ~= "meat", order.id)
				else
					T.ok(Food.sellable(order.id) and Food.recipeUnlocked(order.id, 10), order.id)
				end
			end
			-- level 20 with the first pickaxe: clay opens too
			f = farm(20)
			f.pickaxes = 1
			for _, order in TownOrders.make(f, seed, DAY) do
				if order.kind == "material" then
					T.ok(order.id == "timber" or order.id == "clay", order.id)
					seen["clay"] = seen["clay"] or order.id == "clay"
				end
			end
		end
		T.ok(seen["clay"], "clay is asked once its tier is open")
		T.ok(seen["material/timber"] and next(seen) ~= nil)
	end)

	T.test("amounts grow with the village level and a dish order pays above the Market's price", function()
		local low, high = farm(HALL), farm(40)
		high.pickaxes = 4
		local a, b = TownOrders.make(low, 3, DAY), TownOrders.make(high, 3, DAY)
		for index = 1, #a do
			T.ok(b[index].count > a[index].count, "tier " .. index)
			T.ok(b[index].coins > a[index].coins, "tier " .. index)
		end
		for seed = 1, 50 do
			local dish = TownOrders.make(low, seed, DAY)[3]
			local price = Food.dishValue((Config.Food.Dishes :: any)[dish.id], "price")
			T.ok(dish.coins >= price * dish.count * Config.TownHall.Markup, dish.id)
		end
	end)

	T.test("a hand-in takes exactly the goods and pays exactly the reward", function()
		local f = stocked()
		for index, order in copy(f.orders.list) do
			local store = if order.kind == "material"
				then f.materials
				elseif order.kind == "food" then f.storehouse
				else f.fridge
			local coins, tokens = f.coins, f.materials[Config.Inn.Token] or 0
			local earned = f.lifetime.coinsEarned
			local ok, why, paid = TownOrders.deliver(f, index, DAY, NOW)
			T.ok(ok, tostring(why))
			T.eq(store[order.id], 3, "took exactly " .. order.count)
			T.eq(paid, order.coins)
			T.eq(f.coins, coins + order.coins)
			T.eq(f.lifetime.coinsEarned, earned + order.coins)
			T.eq(f.materials[Config.Inn.Token] or 0, tokens + order.tokens)
			T.eq(f.orders.done[index], true)
		end
	end)

	T.test("every refusal changes nothing", function()
		local f = stocked()
		local function refused(what: string, why: string, index: any, at: number?, day: any?)
			local before = copy(f)
			local ok, reason = TownOrders.deliver(f, index, day or DAY, at or NOW)
			T.eq(ok, false, what)
			T.eq(reason, why, what)
			T.same(f, before, what)
		end
		refused("the day turned", "NO_ORDER", 1, NOW + 86400)
		refused("the card showed another day", "NO_ORDER", 1, NOW, DAY - 1)
		refused("no day sent", "NO_ORDER", 1, NOW, "x")
		refused("no such order", "NO_ORDER", 9)
		refused("a fraction", "NO_ORDER", 1.5)
		-- short of the goods
		local order = f.orders.list[1]
		f.storehouse[order.id] = order.count - 1
		refused("short", "SHORT", 1)
		f.storehouse[order.id] = nil
		refused("none at all", "SHORT", 1)
		-- the goods are in the wrong store
		f.materials[order.id] = order.count
		refused("wrong store", "SHORT", 1)
		-- done
		f.orders.done[2] = true
		refused("done", "TAKEN", 2)
		-- the Town Hall does not stand yet
		for _, area in f.areas do
			area.level = HALL - 1
		end
		refused("no hall", "NO_HALL", 3)
	end)

	T.test("a second hand-in of the same order is refused", function()
		local f = stocked()
		T.ok(TownOrders.deliver(f, 3, DAY, NOW))
		local before = copy(f)
		local ok, why = TownOrders.deliver(f, 3, DAY, NOW)
		T.eq(ok, false)
		T.eq(why, "TAKEN")
		T.same(f, before)
	end)

	T.test("the request needs the Town Hall's steps and a plot, and runs the same rules", function()
		local f = stocked()
		local function request(index: any): any
			return { action = "DeliverOrder", index = index, day = DAY }
		end
		T.eq(VillageRequests.valid(request(1), true), true)
		T.eq(
			VillageRequests.valid({ action = "DeliverOrder", index = 1 }, true),
			false,
			"the day is part of the request"
		)
		T.eq(VillageRequests.valid(request(1), false), false)
		T.eq(VillageRequests.valid(request(0), true), false)
		T.eq(VillageRequests.valid(request(#Config.TownHall.Tiers + 1), true), false)
		T.eq(VillageRequests.valid(request(1.5), true), false)
		T.eq(VillageRequests.valid(request("1"), true), false)
		local away: any = {
			atTownHall = function()
				return false
			end,
		}
		local there: any = {
			atTownHall = function()
				return true
			end,
		}
		local before = copy(f)
		T.same({ VillageRequests.run(f, request(1), NOW, away) }, { false, "TOO_FAR" })
		T.same(f, before)
		local ok, _, paid = VillageRequests.run(f, request(1), NOW, there)
		T.ok(ok)
		T.eq(paid, before.orders.list[1].coins)
	end)

	T.test("a version 20 save opens as 21 with no orders; damaged orders are dropped, good ones kept", function()
		T.eq(Config.Save.SchemaVersion, 21)
		local stored = FarmState.repair(farm(HALL), NOW)
		stored.orders = nil
		local result =
			ProfileLogic.prepareLoad({ schemaVersion = 20, savedAt = 0, data = stored }, FarmSave.hooks(), NOW)
		T.ok(result.ok)
		T.ok(result.migrated)
		T.same(result.data.orders, FarmState.newOrders())
		-- good orders and a done flag survive a repair
		local f = stocked()
		f.orders.done[2] = true
		T.same(FarmState.repair(copy(f), NOW).orders, f.orders)
		-- damaged: unknown goods, a count out of range, a reward that is not a whole number; the list goes but the day stays,
		-- so the day is not rolled again and an order already paid cannot be handed in twice
		local emptyToday = { day = DAY, list = {}, done = {} }
		local function broken(change: (any) -> ()): any
			local g = copy(f)
			change(g.orders)
			return FarmState.repair(g, NOW).orders
		end
		T.same(
			broken(function(o)
				o.list[1].id = "nonsense"
			end),
			emptyToday
		)
		T.same(
			broken(function(o)
				o.list[2].count = 0
			end),
			emptyToday
		)
		T.same(
			broken(function(o)
				o.list[3].kind = "dish"
				o.list[3].id = "timber"
			end),
			emptyToday
		)
		T.same(
			broken(function(o)
				o.list[1].coins = 1.5
			end),
			emptyToday
		)
		T.same(
			broken(function(o)
				o.list[1].tokens = -1
			end),
			emptyToday
		)
		-- a day from the future drops everything
		T.same(
			broken(function(o)
				o.day = DAY + 1
			end),
			FarmState.newOrders()
		)
		-- after a dropped list the same day stays empty: nothing to hand in until tomorrow's roll
		local g = copy(f)
		g.orders.done[1] = true
		g.orders.list[2].id = "nonsense"
		g = FarmState.repair(g, NOW)
		T.eq(TownOrders.ensure(g, 11, NOW), false)
		T.eq((TownOrders.deliver(g, 1, DAY, NOW)), false)
		T.eq(TownOrders.ensure(g, 11, NOW + 86400), true)
	end)
end
