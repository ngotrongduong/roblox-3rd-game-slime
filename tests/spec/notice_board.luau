--!strict
-- The notice board on the village plaza (the owner, 2026-12-02: "Làm bảng tin"): what the village is built of now,
-- what to break out there for it and in which land, and the material the next era wants.
local Config = require("../../src/shared/Config")
local Harvest = require("../../src/shared/Harvest")
local NoticeBoard = require("../../src/shared/NoticeBoard")
local Village = require("../../src/shared/Village")
local WorldPlan = require("../../src/shared/WorldPlan")

local function materialName(item: string): string
	return (Config.Dungeon.Materials :: any)[item].name
end

local function placeName(region: string): string
	for _, place in WorldPlan.Regions do
		if place.id == region then
			return place.name
		end
	end
	return ""
end

return function(T: any)
	T.test("the first board sends the player to the Home Vale for Timber", function()
		local notice = NoticeBoard.notice(1)
		T.eq(notice.title, "The village is built of Timber")
		T.eq(notice.where, "Chop Timber Trees in the Home Vale")
		T.eq(notice.later, `Clay from village level {Harvest.openLevel(2)}`)
		T.ok(#notice.footer > 0, "the squads' line is there")
	end)

	-- the board is the one place that tells a player where to go, so what it says must follow the village's own era
	-- and the nodes' own words exactly
	T.test("every era's board names its material, its land and the one after it", function()
		local waiting = {}
		for level = 1, Config.Village.MaxLevel do
			local notice = NoticeBoard.notice(level)
			local item = Village.upgradeMaterial(level)
			local tier = 0
			for index, def in Config.Harvest.Tiers do
				if def.item == item then
					tier = index
				end
			end
			T.ok(tier > 0, "the village's material at level " .. level .. " is a harvest tier")
			local def = Config.Harvest.Tiers[tier]
			T.eq(notice.title, `The village is built of {materialName(item)}`)
			T.eq(notice.where, `{def.action} {def.object}s in the {placeName(def.region)}`)
			local after = Config.Harvest.Tiers[tier + 1]
			local opens = Harvest.openLevel(tier)
			if level < opens then
				-- the one level of each era that asks for a material the player may not break yet
				T.eq(notice.later, `Yours to break at village level {opens}`)
				table.insert(waiting, level)
			elseif after then
				T.eq(notice.later, `{materialName(after.item)} from village level {Harvest.openLevel(tier + 1)}`)
			else
				T.eq(notice.later, "Every land is yours to work")
			end
			-- the card is 300 pixels wide; past this the letters shrink out of reading
			for _, text in { notice.title, notice.where, notice.later, notice.footer } do
				T.ok(#text > 0 and #text <= 40, `a line that fits the card at level {level}: {text}`)
			end
		end
		-- the last level of each era but the last asks for the next era's material before its land opens
		T.eq(table.concat(waiting, ","), "10,20,30,40")
	end)
end
