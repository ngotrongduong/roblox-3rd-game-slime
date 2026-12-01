local Config = require("../../src/shared/Config")
local Food = require("../../src/shared/Food")
local Pens = require("../../src/shared/Pens")
local Village = require("../../src/shared/Village")
local FarmKit = require("../lib/FarmKit")

local NOW = 1000

-- Raises every area to `level`, so the village level is that level too.
local function atLevel(farm: any, level: number)
	for _, area in farm.areas do
		area.level = level
	end
end

return function(T)
	T.test("a fresh farm's paddocks stand empty", function()
		local farm = FarmKit.farm(NOW)
		T.eq(#farm.pens, #Config.Pens.Pens)
		for index in Config.Pens.Pens do
			T.eq(farm.pens[index], 0)
			T.eq(Pens.ready(farm, index, NOW + 100000), 0)
		end
	end)

	T.test("a paddock is bought once, with the village level and the coins", function()
		local farm = FarmKit.farm(NOW)
		local def = Config.Pens.Pens[1]
		T.eq(select(2, Pens.buy(farm, 99, NOW)), "NO_PEN")
		farm.coins = def.price
		T.eq(select(2, Pens.buy(farm, 1, NOW)), "NO_LEVEL")
		atLevel(farm, def.villageLevel)
		farm.coins = def.price - 1
		T.eq(select(2, Pens.buy(farm, 1, NOW)), "NO_COINS")
		T.eq(farm.pens[1], 0)
		farm.coins = def.price
		T.ok(Pens.buy(farm, 1, NOW))
		T.eq(farm.coins, 0)
		T.eq(farm.pens[1], NOW)
		-- and never twice
		farm.coins = def.price
		T.eq(select(2, Pens.buy(farm, 1, NOW)), "TAKEN")
		T.eq(farm.coins, def.price)
	end)

	T.test("meat arrives on the paddock's clock and stops at its cap", function()
		local farm = FarmKit.farm(NOW)
		local def = Config.Pens.Pens[1]
		atLevel(farm, def.villageLevel)
		farm.coins = def.price
		T.ok(Pens.buy(farm, 1, NOW))
		T.eq(Pens.ready(farm, 1, NOW), 0)
		T.eq(Pens.ready(farm, 1, NOW + def.cycleSeconds - 1), 0)
		T.eq(Pens.ready(farm, 1, NOW + def.cycleSeconds), 1)
		T.eq(Pens.ready(farm, 1, NOW + def.cycleSeconds * 3), 3)
		-- a player away for a week finds the cap, not a week's worth
		T.eq(Pens.ready(farm, 1, NOW + def.cycleSeconds * def.stackMax * 10), def.stackMax)
	end)

	T.test("collecting fills the storehouse and starts the clock again", function()
		local farm = FarmKit.farm(NOW)
		local def = Config.Pens.Pens[1]
		atLevel(farm, def.villageLevel)
		farm.coins = def.price
		T.ok(Pens.buy(farm, 1, NOW))
		farm.storehouse = {}
		-- three meats and most of a fourth: the three come home and the part-grown one is not thrown away
		local at = NOW + def.cycleSeconds * 4 - 1
		T.eq(Pens.collect(farm, 1, at), 3)
		T.eq(farm.storehouse[def.meat], 3)
		T.eq(Pens.ready(farm, 1, at), 0)
		T.eq(Pens.ready(farm, 1, at + 1), 1)
		T.eq(Pens.collect(farm, 1, at), 0)
		-- a paddock that had filled to its cap starts again from now, not from its old clock
		local late = at + def.cycleSeconds * def.stackMax * 5
		T.eq(Pens.collect(farm, 1, late), def.stackMax)
		T.eq(Pens.ready(farm, 1, late), 0)
		T.eq(farm.storehouse[def.meat], 3 + def.stackMax)
	end)

	T.test("a full storehouse loses no meat", function()
		local farm = FarmKit.farm(NOW)
		local def = Config.Pens.Pens[1]
		atLevel(farm, def.villageLevel)
		farm.coins = def.price
		T.ok(Pens.buy(farm, 1, NOW))
		local cap = Food.storehouseCapacity(farm.areas.pantry.level)
		farm.storehouse = { carrot = cap }
		local at = NOW + def.cycleSeconds * 3
		T.eq(Pens.collect(farm, 1, at), 0)
		T.eq(Pens.ready(farm, 1, at), 3)
		-- room for one, and only one leaves the paddock
		Food.take(farm.storehouse, "carrot", 1)
		T.eq(Pens.collect(farm, 1, at), 1)
		T.eq(Pens.ready(farm, 1, at), 2)
	end)

	-- The design (the owner, 2026-12-01): a paddock never opens before the dish its meat cooks into, so a player never
	-- holds a meat he cannot cook, and it costs a few upgrades of that level - worth saving for, never a wall.
	T.test("every paddock opens with its dish and costs a few upgrades of its level", function()
		for index, def in Config.Pens.Pens do
			local dish = Config.Food.Dishes[def.dish]
			T.ok(dish ~= nil, "paddock " .. index .. " cooks into " .. def.dish)
			T.ok(dish.ingredients[def.meat] ~= nil, def.dish .. " must be cooked from " .. def.meat)
			T.ok(
				Config.Food.DishRarities[dish.rarity].kitchenLevel <= def.villageLevel,
				"paddock " .. index .. " opens before " .. def.dish .. " does"
			)
			T.ok(Config.Food.Kinds[def.meat] ~= nil, def.meat .. " must be a food kind")
			T.ok(table.find(Config.Food.RawOrder, def.meat) ~= nil, def.meat .. " must be in RawOrder")
			T.ok(table.find(Config.Food.DishOrder, def.dish) ~= nil, def.dish .. " must be in DishOrder")
			local upgrades = def.price / Village.upgradeCost(def.villageLevel)
			T.ok(
				upgrades >= 3 and upgrades <= 8,
				string.format("paddock %d costs %.1f upgrades of level %d", index, upgrades, def.villageLevel)
			)
		end
	end)
end
