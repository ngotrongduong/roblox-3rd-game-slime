--!strict
-- The egg potions (the owner, 2026-12-01): only on an egg in an incubator, once each per egg; Mutation makes the Secret chance
-- five times, Stat the parents' best stats; refusals spend nothing; the save, the rewards and the request.
local Breeding = require("../../src/shared/Breeding")
local Config = require("../../src/shared/Config")
local FarmKit = require("../lib/FarmKit")
local FarmSave = require("../../src/shared/FarmSave")
local FarmState = require("../../src/shared/FarmState")
local Potions = require("../../src/shared/Potions")
local ProfileLogic = require("../../src/shared/ProfileLogic")
local Rewards = require("../../src/shared/Rewards")
local Rng = require("../../src/shared/Rng")
local SecretRecipes = require("../../src/shared/SecretRecipes")
local Stats = require("../../src/shared/Stats")
local VillageRequests = require("../../src/shared/VillageRequests")

local NOW = 1000000
local RECIPE = SecretRecipes.List[1]

-- A farm with an egg "egg-1" in an incubator that hatches in 100 s; its Secret chance is p and its parents range low..best.
local function setup(p: number, low: any, best: any): (any, any)
	local farm: any = FarmKit.farm(NOW)
	farm.potions = { mutation = 3, stat = 3 }
	local egg: any = {
		id = "egg-1",
		parentIds = { "gone-a", "gone-b" },
		createdAt = NOW - 10,
		hatchAt = NOW + 100,
		place = "incubator",
		slot = 1,
		offspringId = "slime-9",
		embryo = {
			stats = Stats.copy(low),
			colourGenotype = { alleles = { "navy", "navy" } },
			appearanceMutation = { type = "none" },
		},
		status = "incubating",
		secretChance = p,
		secretIds = if p > 0 then { RECIPE.id } else {},
		parentBest = best,
		parentLow = low,
	}
	farm.eggs = { egg }
	return farm, egg
end

local LOW = { attack = 1, defence = 1, speed = 1, hp = 10 }
local BEST = { attack = 10, defence = 10, speed = 10, hp = 100 }

return function(T: any)
	T.test(
		"a potion is refused (and not spent) on a nest egg, a hatched or missing egg, with none held, and twice",
		function()
			local farm, egg = setup(0.01, LOW, BEST)
			egg.place = "nest"
			T.same({ Potions.use(farm, "egg-1", "stat", NOW, Rng.new(1)) }, { false, "NOT_INCUBATING" })
			egg.place = "incubator"
			T.same({ Potions.use(farm, "nope", "stat", NOW, Rng.new(1)) }, { false, "NO_EGG" })
			T.same({ Potions.use(farm, "egg-1", "stat", NOW + 100, Rng.new(1)) }, { false, "HATCHED" })
			T.same({ Potions.use(farm, "egg-1", "salt", NOW, Rng.new(1)) }, { false, "BAD_POTION" })
			farm.potions.stat = 0
			T.same({ Potions.use(farm, "egg-1", "stat", NOW, Rng.new(1)) }, { false, "NO_POTION" })
			T.same(farm.potions, { mutation = 3, stat = 0 })
			T.eq(egg.statBoosted, nil)
			farm.potions.stat = 3
			T.same({ Potions.use(farm, "egg-1", "stat", NOW, Rng.new(1)) }, { true, nil })
			T.eq(farm.potions.stat, 2)
			T.eq(egg.statBoosted, true)
			T.same({ Potions.use(farm, "egg-1", "stat", NOW, Rng.new(2)) }, { false, "ALREADY_USED" })
			T.eq(farm.potions.stat, 2)
			T.same({ Potions.use(farm, "egg-1", "mutation", NOW, Rng.new(1)) }, { true, nil })
			T.eq(egg.injected, true)
			T.same({ Potions.use(farm, "egg-1", "mutation", NOW, Rng.new(2)) }, { false, "ALREADY_USED" })
			T.eq(farm.potions.mutation, 2)
		end
	)

	T.test("Mutation: NO_SECRET and ALREADY_SECRET are refused unspent; a fizzle still spends the potion", function()
		local farm, egg = setup(0, LOW, BEST)
		T.same({ Potions.use(farm, "egg-1", "mutation", NOW, Rng.new(1)) }, { false, "NO_SECRET" })
		T.eq(farm.potions.mutation, 3)
		T.eq(egg.injected, nil)
		local farm2, egg2 = setup(0.01, LOW, BEST)
		egg2.embryo.appearanceMutation = { type = "secret", definitionId = RECIPE.id }
		T.same({ Potions.use(farm2, "egg-1", "mutation", NOW, Rng.new(1)) }, { false, "ALREADY_SECRET" })
		T.eq(farm2.potions.mutation, 3)
		local farm3, egg3 = setup(0.01, LOW, BEST)
		-- a roll of 0.99 is far above the upgrade chance: nothing changes, the potion is gone
		T.same({ Potions.use(farm3, "egg-1", "mutation", NOW, Rng.sequence({ 0.99 })) }, { true, nil })
		T.eq(egg3.embryo.appearanceMutation.type, "none")
		T.eq(farm3.potions.mutation, 2)
		T.eq(egg3.injected, true)
		-- a roll of 0 succeeds: a Secret of the parents' pool, its colours from the recipe
		local farm4, egg4 = setup(0.01, LOW, BEST)
		T.ok(Potions.use(farm4, "egg-1", "mutation", NOW, Rng.sequence({ 0, 0 })))
		T.same(egg4.embryo.appearanceMutation, { type = "secret", definitionId = RECIPE.id })
		T.same(egg4.embryo.colourGenotype.alleles, { RECIPE.parentPair[1], RECIPE.parentPair[2] })
	end)

	T.test("Mutation makes the Secret chance five times: about 1 % laid, about 5 % with the potion", function()
		local trials, plain, withPotion = 20000, 0, 0
		local farm, egg = setup(0.01, LOW, BEST)
		for seed = 1, trials do
			local rng = Rng.new(seed)
			if rng:next() < 0.01 then
				plain += 1
				withPotion += 1
			else
				egg.embryo.appearanceMutation = { type = "none" }
				farm.potions.mutation, egg.injected = 1, nil
				Potions.use(farm, "egg-1", "mutation", NOW, rng)
				if egg.embryo.appearanceMutation.type == "secret" then
					withPotion += 1
				end
			end
		end
		T.near(plain / trials, 0.01, 0.003)
		T.near(withPotion / trials, 0.05, 0.006)
		-- a chance already near the cap goes to the cap, never over
		local capped, capEgg = setup(0.5, LOW, BEST)
		local hits = 0
		for seed = 1, 2000 do
			capEgg.embryo.appearanceMutation, capped.potions.mutation, capEgg.injected = { type = "none" }, 1, nil
			Potions.use(capped, "egg-1", "mutation", NOW, Rng.new(seed))
			if capEgg.embryo.appearanceMutation.type == "secret" then
				hits += 1
			end
		end
		-- (the egg was plain, so the chance among plain eggs is (0.95 - 0.5) / 0.5)
		T.near(hits / 2000, 0.9, 0.03)
	end)

	T.test("Stat never lowers a stat and lifts the rate of the parents' best", function()
		local trials, before, after = 4000, 0, 0
		local farm, egg = setup(0, LOW, BEST)
		for seed = 1, trials do
			local rng = Rng.new(seed)
			local stats = {}
			for _, key in Stats.Keys do
				stats[key] = rng:int(Stats.get(LOW, key), Stats.get(BEST, key))
			end
			egg.embryo.stats, farm.potions.stat, egg.statBoosted = Stats.copy(stats :: any), 1, nil
			Potions.use(farm, "egg-1", "stat", NOW, rng)
			for _, key in Stats.Keys do
				T.ok(Stats.get(egg.embryo.stats, key) >= stats[key], key .. " was lowered")
			end
			if stats.attack == 10 then
				before += 1
			end
			if egg.embryo.stats.attack >= 10 then
				after += 1
			end
		end
		-- attack: 10 values between 1 and 10: 10 % of babies have the best, with the potion 50 %; the bonus roll (50 %, one of
		-- four stats) lifts half of the rest: 0.5 + 0.5 * 0.5 * 0.25 * 0.5 + ... = about 0.5625
		T.near(before / trials, 0.10, 0.02)
		T.near(after / trials, 0.5625, 0.03)
	end)

	T.test("Stat: the bonus roll lifts one stat above the parents' best, inside the limits", function()
		local farm, egg = setup(0, LOW, BEST)
		-- rolls: no stat raised (0.99 x 4), the bonus roll hits (0), the stat is the first (0), the bonus is +1 (0)
		local rolls = { 0.99, 0.99, 0.99, 0.99, 0, 0, 0 }
		T.ok(Potions.use(farm, "egg-1", "stat", NOW, Rng.sequence(rolls)))
		T.eq(egg.embryo.stats.attack, 10 + Config.Breeding.StatBonusMin)
		T.eq(egg.embryo.stats.defence, 1)
	end)

	T.test("a laid egg records what the potions need; an older egg reads its parents, or is refused", function()
		local farm: any = FarmKit.farm(NOW)
		local a = FarmKit.slime("a", { colours = { RECIPE.parentPair[1], RECIPE.parentPair[1] } })
		local b = FarmKit.slime("b", { colours = { RECIPE.parentPair[2], RECIPE.parentPair[2] } })
		b.stats = { attack = 7, defence = 1, speed = 1, hp = 10 }
		farm.slimes = { a, b }
		local made = Breeding.createEgg(farm, "a", "b", NOW, Rng.new(3), FarmKit.ids())
		T.ok(made.ok)
		local egg: any = made.egg
		T.ok(egg.secretChance > 0 and #egg.secretIds > 0)
		T.eq(egg.parentBest.attack, 7)
		T.eq(egg.parentLow.attack, 1)
		-- the record survives the save's repair
		local mended = FarmState.repair(made.farm, NOW)
		T.eq(mended.eggs[1].secretChance, egg.secretChance)
		T.same(mended.eggs[1].secretIds, egg.secretIds)
		T.same(mended.eggs[1].parentBest, egg.parentBest)
		-- an egg without the record, parents still here: it works; parents sold: refused and unspent
		local old: any = made.farm
		old.potions = { mutation = 1, stat = 1 }
		local oldEgg: any = old.eggs[1]
		oldEgg.place, oldEgg.hatchAt = "incubator", NOW + 50
		oldEgg.secretChance, oldEgg.secretIds, oldEgg.parentBest, oldEgg.parentLow = nil, nil, nil, nil
		T.ok(Potions.use(old, oldEgg.id, "stat", NOW, Rng.new(1)))
		old.slimes = {}
		T.same({ Potions.use(old, oldEgg.id, "mutation", NOW, Rng.new(1)) }, { false, "NO_PARENTS" })
		T.eq(old.potions.mutation, 1)
	end)

	T.test("schema 17 to 18 keeps an old save and adds empty potions; repair caps what is held", function()
		T.eq(Config.Save.SchemaVersion, 20)
		local farm: any = FarmKit.farm(NOW)
		farm.coins = 4321
		farm.potions = nil
		local loaded = ProfileLogic.prepareLoad({ schemaVersion = 17, data = farm }, FarmSave.hooks(), NOW + 1)
		T.ok(loaded.ok and loaded.migrated)
		T.eq(loaded.data.coins, 4321)
		T.same(loaded.data.potions, { mutation = 0, stat = 0 })
		T.same(FarmState.newFarm(NOW).potions, { mutation = 0, stat = 0 })
		local rich: any = FarmKit.farm(NOW)
		rich.potions = { mutation = 5000, stat = -2 }
		T.same(FarmState.repair(rich, NOW).potions, { mutation = Config.Potions.HoldCap, stat = 0 })
	end)

	T.test("a reward pays potions, up to the cap", function()
		local farm: any = FarmKit.farm(NOW)
		local grant = Rewards.grant({ items = { { kind = "potion", id = "stat", count = 3 } } }, farm)
		Rewards.pay(farm, grant, NOW)
		T.eq(farm.potions.stat, 3)
		farm.potions.mutation = Config.Potions.HoldCap
		local lost =
			Rewards.pay(farm, Rewards.grant({ items = { { kind = "potion", id = "mutation", count = 2 } } }, farm), NOW)
		T.eq(farm.potions.mutation, Config.Potions.HoldCap)
		T.eq(lost, 2)
	end)

	T.test("the UsePotion request: a bad shape is refused, a good one answers only ok or why", function()
		local env: any = {
			seed = function()
				return 7
			end,
		}
		T.eq(VillageRequests.valid({ action = "UsePotion", eggId = "egg-1", potion = "stat" }, true), true)
		T.eq(VillageRequests.valid({ action = "UsePotion", eggId = "egg-1", potion = "salt" }, true), false)
		T.eq(VillageRequests.valid({ action = "UsePotion", eggId = 5, potion = "stat" }, true), false)
		local farm = setup(0.01, LOW, BEST)
		T.same(
			{ VillageRequests.run(farm, { action = "UsePotion", eggId = "egg-1", potion = "stat" }, NOW, env) },
			{ true, nil }
		)
		T.same(
			{ VillageRequests.run(farm, { action = "UsePotion", eggId = "egg-1", potion = "stat" }, NOW, env) },
			{ false, "ALREADY_USED" }
		)
	end)
end
