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
		local got, need = Harvest.chop(farm, 1, NOW)
		T.eq(got, Config.Harvest.Tiers[1].yield)
		T.eq(need, nil)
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
		local got, need = Harvest.chop(farm, 3, NOW)
		T.eq(got, 0)
		T.eq(need, Harvest.openLevel(3))
		T.eq(farm.materials.stone, nil)
		-- and the same tier pays once the village is far enough along
		local grown = atLevel(Harvest.openLevel(3))
		T.eq(Harvest.chop(grown, 3, NOW), Config.Harvest.Tiers[3].yield)
	end)

	T.test("a tier that does not exist is refused", function()
		local farm = atLevel(50)
		T.eq(Harvest.chop(farm, #Config.Harvest.Tiers + 1, NOW), 0)
	end)
end
