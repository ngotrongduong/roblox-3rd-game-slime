local Stations = require("../../src/shared/Stations")
local FarmKit = require("../lib/FarmKit")
local Food = require("../../src/shared/Food")
local Rng = require("../../src/shared/Rng")
local VillageSim = require("../../src/shared/VillageSim")
return function(T)
	T.test("a trainee with no stat chosen trains its weakest stat", function()
		local now = 1000000
		local farm = FarmKit.farm(now)
		farm.slimes[1].stats = { attack = 5, defence = 2, speed = 4, hp = 60 }
		farm.slimes[1].createdAt = now - 10000 -- grown up at its higher level
		T.ok(Stations.assign(farm, "slime-1", "training", 1, false, now))
		T.eq(farm.work.training.slots[1].stat, "defence")
		-- an old save with a trainee and no stat gets one on the next step
		farm.work.training.slots[1].stat = nil
		local online = { workReady = { ["slime-1"] = "work:training:1" } }
		farm = VillageSim.step(farm, now + 60, 60, Rng.new(1), online)
		T.eq(farm.work.training.slots[1].stat, "defence")
		T.ok(farm.work.training.slots[1].progress > 0, "it trains")
	end)
	T.test("a trainee's needs hold while it trains, and it eats at its place", function()
		local now = 1000000
		local farm = FarmKit.farm(now)
		T.ok(Stations.assign(farm, "slime-1", "training", 1, false, now))
		farm.slimes[1].needs = { fullness = 80, energy = 70, fun = 60 }
		farm.slimes[1].sleeping = true
		local online = { errands = false, workReady = { ["slime-1"] = "work:training:1" } }
		farm = VillageSim.step(farm, now + 600, 600, Rng.new(1), online)
		T.eq(farm.slimes[1].needs.energy, 70)
		T.eq(farm.slimes[1].needs.fullness, 80)
		T.eq(farm.slimes[1].sleeping, nil)
		farm.slimes[1].needs.fullness = 10
		local before = Food.total(farm.storehouse) + Food.total(farm.fridge)
		farm = VillageSim.step(farm, now + 660, 60, Rng.new(1), online)
		T.ok(farm.slimes[1].needs.fullness > 10, "it ate")
		T.eq(Food.total(farm.storehouse) + Food.total(farm.fridge), before - 1)
		-- a slime that does not train still tires
		farm.slimes[2].needs.energy = 70
		farm = VillageSim.step(farm, now + 1260, 600, Rng.new(1), online)
		T.ok(farm.slimes[2].needs.energy < 70, "the others tire")
	end)
	T.test("training runs only while its owner is online", function()
		local now = 1000000
		local farm = FarmKit.farm(now)
		T.ok(Stations.assign(farm, "slime-1", "training", 1, false, now))
		local before = farm.slimes[1].stats
		local away = VillageSim.catchUp(farm, now, now + 6 * 3600, Rng.new(3))
		T.eq(away.work.training.slots[1].progress, 0)
		T.eq(away.slimes[1].stats.attack, before.attack)
		T.eq(away.slimes[1].stats.hp, before.hp)
	end)
	T.test("work slots grow only at the three milestones", function()
		for _, row in { { 1, 1 }, { 10, 1 }, { 11, 2 }, { 21, 3 }, { 31, 4 }, { 50, 4 } } do
			T.eq(Stations.slotCount(row[1]), row[2])
		end
	end)
	T.test("reasons, exclusive assignments and reserve handoff", function()
		local now = 1000000
		local farm = FarmKit.farm(now)
		T.eq(select(2, Stations.canAssign(farm, "bad", "fishing", 1, false, now)), "MISSING_SLIME")
		T.eq(select(2, Stations.canAssign(farm, "slime-1", "fishing", 5, false, now)), "NO_SLOT")
		local ok = Stations.assign(farm, "slime-1", "fishing", 1, false, now)
		T.ok(ok)
		T.eq(select(2, Stations.canAssign(farm, "slime-1", "garden", 1, false, now)), "ALREADY_ASSIGNED")
		T.ok(Stations.assign(farm, "slime-2", "fishing", 1, true, now))
		T.eq(Stations.activeWorker(farm, farm.work.fishing.slots[1], now).id, "slime-1")
		farm.slimes[1].needs.energy = 20
		T.eq(Stations.activeWorker(farm, farm.work.fishing.slots[1], now).id, "slime-2")
		farm.slimes[1].needs.energy = 100
		farm.slimes[1].needs.fullness = 25
		T.eq(Stations.activeWorker(farm, farm.work.fishing.slots[1], now).id, "slime-2")
		farm.slimes[2].needs.fullness = 25
		T.eq(Stations.activeWorker(farm, farm.work.fishing.slots[1], now).id, "slime-1")
		T.ok(Stations.unassign(farm, "fishing", 1, false))
		T.ok(Stations.setTrainingStat(farm, 1, "hp"))
		T.eq(farm.work.training.slots[1].stat, "hp")
		local baby = FarmKit.slime("baby", { createdAt = now })
		table.insert(farm.slimes, baby)
		T.eq(select(2, Stations.canAssign(farm, "baby", "garden", 1, false, now)), "BABY")
		farm.slimes[3].ghostUntil = now + 100
		T.eq(select(2, Stations.canAssign(farm, "slime-3", "garden", 1, false, now)), "GHOST")
	end)
	T.test("a full box pauses the producer and a kitchen without ingredients waits", function()
		local now = 1000000
		local farm = FarmKit.farm(now)
		T.ok(Stations.assign(farm, "slime-1", "fishing", 1, false, now))
		T.ok(Stations.assign(farm, "slime-2", "kitchen", 1, false, now))
		farm.work.fishing.box = { fish = 10 }
		local after = VillageSim.step(farm, now + 240, 240, Rng.new(5), { errands = false })
		T.eq(after.work.fishing.box.fish, 10)
		T.eq(after.work.fishing.slots[1].progress, 0)
		T.same(after.work.kitchen.box, {})
		T.eq(after.work.kitchen.slots[1].progress, 0)
		after.counter = { fish = 2 }
		local cooked = VillageSim.step(after, now + 360, 120, Rng.new(5), { errands = false })
		T.eq(cooked.work.kitchen.box.grilledFish, 1)
		T.eq(cooked.counter.fish, nil)
	end)
	T.test("a kitchen requires a cook, spare raw food, and fridge room", function()
		local now = 1000000
		local farm = FarmKit.farm(now)
		farm.storehouse = { fish = 10 }
		T.same(Food.ingredientsWanted(farm), {}, "no cook")
		T.ok(Stations.assign(farm, "slime-2", "kitchen", 1, false, now))
		T.same(Food.ingredientsWanted(farm), { fish = 2 }, "a staffed cook orders its recipe")
		farm.storehouse = { fish = 4 }
		T.same(Food.ingredientsWanted(farm), {}, "reserve protects the last meal per slime")
		farm.storehouse = { fish = 10 }
		farm.fridge = { grilledFish = Food.fridgeCapacity(farm.areas.kitchen.level) }
		T.same(Food.ingredientsWanted(farm), {}, "a full fridge stops the orders")
	end)
end
