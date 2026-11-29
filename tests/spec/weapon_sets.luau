--!strict
-- docs/WEAPONS.md §4b: the extra weapon sets, Common to Epic. Each is a real choice beside its family's line: its own
-- recipe (another pair of basics, so another Dungeon map to farm), its own stat leaning on the same points, its own skills.
local Classes = require("../../src/shared/Classes")
local Config = require("../../src/shared/Config")

local SETS: { [string]: string } = { axe = "sword", ember = "bow", crystal = "staff" }
local TIERS = { "wood", "iron", "core" }

-- what a piece's stats weigh in level points (HP counts a point every TemperHp)
local function points(stats: { [string]: number }): number
	local total = 0
	for key, value in stats do
		total += if key == "hp" then value / Config.Smithy.TemperHp else value
	end
	return total
end

-- the basic a recipe asks for most
local function main(recipe: any): string
	local best, most = "", -1
	for item, amount in recipe.materials do
		if amount > most then
			best, most = item, amount
		end
	end
	return best
end

local function equal(a: { [string]: number }, b: { [string]: number }): boolean
	for key, value in a do
		if b[key] ~= value then
			return false
		end
	end
	for key in b do
		if a[key] == nil then
			return false
		end
	end
	return true
end

return function(T: any)
	local Gear: any = Config.Smithy.Gear
	local Recipes: any = Config.Smithy.Recipes

	T.test("each set has a Common, an Uncommon and an Epic piece of its family, and nothing higher", function()
		for line, family in SETS do
			for _, tier in TIERS do
				local id = line .. "-" .. tier
				local piece = Gear[id]
				T.ok(piece ~= nil, id)
				T.eq(piece.family, family, id)
				T.eq(piece.tier, tier, id)
				local class = Classes.ofSlime({ gear = { hand = id } })
				T.eq(class, Config.Classes.Families[family], id .. " grants its family's class")
			end
			T.eq(Gear[line .. "-bramble"], nil, line .. " stops at Epic")
			T.eq(Gear[line .. "-legend"], nil, line .. " stops at Epic")
		end
	end)

	T.test("each recipe is the set's own: another main basic than its family's piece, the tier's price", function()
		for line, family in SETS do
			for _, tier in TIERS do
				local id = line .. "-" .. tier
				local recipe = Recipes[id]
				local twin = Recipes[family .. "-" .. tier]
				T.ok(recipe ~= nil, id .. " has a recipe")
				T.eq(recipe.gear, id)
				T.eq(recipe.coins, twin.coins, id .. " costs its tier's coins")
				T.ok(main(recipe) ~= main(twin), id .. " asks most for another basic than " .. family)
				T.ok(not equal(recipe.materials, twin.materials), id .. " is not its twin's recipe")
				for item in recipe.materials do
					T.ok((Config.Dungeon.Materials :: any)[item] ~= nil, id .. " asks for a real material " .. item)
				end
			end
		end
		-- the three sets differ from each other too
		T.ok(main(Recipes["axe-wood"]) ~= main(Recipes["ember-wood"]), "axe and ember")
		T.ok(main(Recipes["ember-wood"]) ~= main(Recipes["crystal-wood"]), "ember and crystal")
	end)

	T.test("a set's piece weighs what its family's piece of the tier weighs, spent on other stats", function()
		for line, family in SETS do
			for _, tier in TIERS do
				local id = line .. "-" .. tier
				local own, twin = Gear[id].stats, Gear[family .. "-" .. tier].stats
				T.eq(points(own), points(twin), id .. " points")
				T.ok(not equal(own, twin), id .. " is not a reskin of " .. family .. "-" .. tier)
			end
		end
	end)

	T.test("each piece shares its family's basic skill, the rest its own, and above Common a tempered twin", function()
		for line, family in SETS do
			for _, tier in TIERS do
				local id = line .. "-" .. tier
				local skills = Gear[id].skills
				local twin = Gear[family .. "-" .. tier].skills
				T.eq(skills[1], twin[1], id .. " shares its family's basic skill")
				for index = 2, #skills do
					T.ok(not table.find(twin, skills[index]), id .. " " .. skills[index] .. " is its own")
				end
				T.eq(Gear[id .. "-t"] ~= nil, tier ~= "wood", id .. " tempered twin")
			end
		end
	end)
end
