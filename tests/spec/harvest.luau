local Config = require("../../src/shared/Config")
local Harvest = require("../../src/shared/Harvest")
local Village = require("../../src/shared/Village")
local FarmKit = require("../lib/FarmKit")

local NOW = 1000

-- every area at `level`, so the village level is that level
local function atLevel(level: number): any
	local farm = FarmKit.farm(NOW)
	for _, area in farm.areas do
		area.level = level
	end
	return farm
end

return function(T)
	T.test("a tier opens at the first level of the era it builds", function()
		T.eq(Harvest.openLevel(1), 1)
		T.eq(Harvest.openLevel(2), 11)
		T.eq(Harvest.openLevel(5), 41)
	end)

	T.test("every tier gathers the material its own era is built of", function()
		T.eq(#Config.Harvest.Tiers, #Config.Village.UpgradeMaterials)
		for index, tier in Config.Harvest.Tiers do
			T.eq(tier.item, Config.Village.UpgradeMaterials[index].item)
		end
	end)

	T.test("a node takes its swings and its walk", function()
		T.near(Harvest.holdSeconds(1), Config.Harvest.Tiers[1].hits * Config.Harvest.SwingSeconds, 0.001)
		T.near(Harvest.apartStuds(1), Config.Harvest.Tiers[1].walkSeconds * Config.World.WalkSpeed, 0.001)
	end)

	-- the Home Vale could not hold the 14 timber nodes the balance first asked for, so every tier's region is held to
	-- the count it is given: a region too small for its nodes is a hole in the material road, not a cosmetic miss
	T.test("every region has room for all of its tier's nodes", function()
		local Rng = require("../../src/shared/Rng")
		for tier, def in Config.Harvest.Tiers do
			local rng = Rng.new(tier * 31 + 5)
			local taken: { { number } } = {}
			for _ = 1, def.nodes do
				local x, z = Harvest.spot(rng, tier, taken)
				if x and z then
					table.insert(taken, { x, z })
				end
			end
			T.eq(#taken, def.nodes)
		end
	end)

	T.test("chopping a tree puts its timber in the farm", function()
		local farm = atLevel(1)
		local got, why = Harvest.chop(farm, 1, NOW)
		T.eq(got, Config.Harvest.Tiers[1].yield)
		T.eq(why, nil)
		T.eq(farm.materials.timber, Config.Harvest.Tiers[1].yield)
		Harvest.chop(farm, 1, NOW)
		T.eq(farm.materials.timber, Config.Harvest.Tiers[1].yield * 2)
	end)

	T.test("one tree pays the village's first upgrade", function()
		local farm = atLevel(1)
		local item, count = Village.upgradeMaterial(Village.level(farm))
		T.eq(item, "timber")
		T.ok(Harvest.chop(farm, 1, NOW) >= count, "a tree gives at least the first step's timber")
	end)

	T.test("a tier the village has not reached gives nothing and says what it waits for", function()
		local farm = atLevel(1)
		local got, why = Harvest.chop(farm, 3, NOW)
		T.eq(got, 0)
		T.eq(why, `Village level {Harvest.openLevel(3)} needed`)
		T.eq(farm.materials.stone, nil)
		-- and the same tier pays once the village is far enough along and the Forge's pickaxes are in hand
		local grown = atLevel(Harvest.openLevel(3))
		grown.pickaxes = Harvest.picksNeeded(3)
		T.eq(Harvest.chop(grown, 3, NOW), Config.Harvest.Tiers[3].yield)
	end)

	T.test("a tier above the axe gives nothing without the Forge's pickaxe", function()
		local farm = atLevel(Harvest.openLevel(3))
		farm.pickaxes = 1
		local got, why = Harvest.chop(farm, 3, NOW)
		T.eq(got, 0)
		T.eq(why, `{Config.Harvest.Tools[2].name} needed from the Forge`)
		T.eq(farm.materials.stone, nil)
		-- tier 1 is the axe every player carries, so it never waits for one
		T.eq(Harvest.picksNeeded(1), 0)
		T.ok(Harvest.chop(atLevel(1), 1, NOW) > 0, "a tree is chopped with no pickaxe bought")
	end)

	T.test("the Forge sells its pickaxes one after the other, each for coins and the era before it", function()
		local farm = atLevel(Harvest.openLevel(2))
		local def = Config.Harvest.Tools[1]
		-- nothing in the purse: a refusal changes nothing
		local ok, why = Harvest.buyPick(farm)
		T.eq(ok, false)
		T.eq(why, "NO_COINS")
		T.eq(farm.pickaxes, 0)
		farm.coins = def.coins
		T.eq(select(2, Harvest.buyPick(farm)), "NO_MATERIAL")
		farm.materials[def.item] = def.count
		T.eq(Harvest.buyPick(farm), true)
		T.eq(farm.pickaxes, 1)
		T.eq(farm.coins, 0)
		T.eq(farm.materials[def.item], nil)
		-- the second one waits for the village level of the tier it digs
		T.eq(select(2, Harvest.buyPick(farm)), "NO_LEVEL")
	end)

	T.test("the Forge runs out of pickaxes at the last tier", function()
		local farm = atLevel(50)
		farm.pickaxes = #Config.Harvest.Tools
		T.eq(select(2, Harvest.buyPick(farm)), "NO_TOOL")
		-- one pickaxe a tier above the axe, so the last tier is reachable and no pickaxe is left over
		T.eq(#Config.Harvest.Tools, #Config.Harvest.Tiers - 1)
		T.eq(Harvest.picksNeeded(#Config.Harvest.Tiers), #Config.Harvest.Tools)
	end)

	T.test("a tier that does not exist is refused", function()
		local farm = atLevel(50)
		T.eq(Harvest.chop(farm, #Config.Harvest.Tiers + 1, NOW), 0)
	end)
end
