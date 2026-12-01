--!strict
-- The words on the village notice board (the owner, 2026-12-02: "Làm bảng tin"; plan step 6). It stands on the plaza,
-- where everyone passes (the owner, the same day: "bảng tin cho vào khu giữa trung tâm làng đi"), and says the one
-- thing nothing else in the game says: which build material the village is being raised with now, what to break out
-- there to get it and in which land. What a step
-- costs is the upgrade pad's to say, so no amount is written here (the owner's rule: never show how a number is
-- worked out), and only the material in hand is named: the pad asks for it the moment the era turns, and this is
-- where the player reads where to go for it.
-- Four short lines, no table: the board is read from the player's own distance, so the letters have to be big (the
-- owner's rule for world text: few words, read at a glance). Pure words; server/VillageStages puts them on the board
-- it raises at level 4 of every era.
local Config = if script then require(script.Parent.Config) else require("./Config")
local Harvest = if script then require(script.Parent.Harvest) else require("./Harvest")
local Village = if script then require(script.Parent.Village) else require("./Village")
local WorldPlan = if script then require(script.Parent.WorldPlan) else require("./WorldPlan")

export type Notice = { title: string, where: string, later: string, footer: string }

local NoticeBoard = {}

local function materialName(item: string): string
	local known = (Config.Dungeon.Materials :: any)[item]
	return if known then known.name else item
end

local function placeName(region: string): string
	for _, place in WorldPlan.Regions do
		if place.id == region then
			return place.name
		end
	end
	return region
end

-- The board at a village level: what the village is built of, where that comes from, the land that opens next, and
-- the line that says the squads bring the same material home (shared/WorldPacks.loot).
function NoticeBoard.notice(level: number): Notice
	local item = Village.upgradeMaterial(level)
	local tier = 1
	for index, def in Config.Harvest.Tiers do
		if def.item == item then
			tier = index
		end
	end
	local def = Config.Harvest.Tiers[tier]
	local after = Config.Harvest.Tiers[tier + 1]
	local opens = Harvest.openLevel(tier)
	local ahead = if after
		then `{materialName(after.item)} from village level {Harvest.openLevel(tier + 1)}`
		else "Every land is yours to work"
	return {
		title = `The village is built of {materialName(item)}`,
		-- the node's own prompt words (Config.Harvest.Tiers.action / .object), so the board and the thing out there
		-- in the grass say the same
		where = `{def.action} {def.object}s in the {placeName(def.region)}`,
		-- an era asks for its material one level before the land opens to the player's own hands (Harvest.openLevel),
		-- so for that one level the board says when he may break it himself - until then the footer's squads are the
		-- only way, which is how the first of every material comes home (shared/WorldPacks.loot)
		later = if level < opens then `Yours to break at village level {opens}` else ahead,
		footer = "A squad sent there brings it home too",
	}
end

return NoticeBoard
