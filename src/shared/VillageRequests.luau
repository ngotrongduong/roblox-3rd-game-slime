--!strict
-- The rules of every request a player can send through the Village remote, without services so a test can hold them:
-- valid checks the shape of what arrived, run decides and changes the farm. What only the server can know (where the
-- character stands, who is out marching) comes in through env. Rate limit, saving and effects: server/VillageRemotes.
local Breeding = if script then require(script.Parent.Breeding) else require("./Breeding")
local Config = if script then require(script.Parent.Config) else require("./Config")
local FarmState = if script then require(script.Parent.FarmState) else require("./FarmState")
local Food = if script then require(script.Parent.Food) else require("./Food")
local Gear = if script then require(script.Parent.Gear) else require("./Gear")
local Guide = if script then require(script.Parent.Guide) else require("./Guide")
local Potions = if script then require(script.Parent.Potions) else require("./Potions")
local Products = if script then require(script.Parent.Products) else require("./Products")
local RngModule = if script then require(script.Parent.Rng) else require("./Rng")
local Rewards = if script then require(script.Parent.Rewards) else require("./Rewards")
local Shop = if script then require(script.Parent.Shop) else require("./Shop")
local Social = if script then require(script.Parent.Social) else require("./Social")
local Stations = if script then require(script.Parent.Stations) else require("./Stations")
local TownOrders = if script then require(script.Parent.TownOrders) else require("./TownOrders")
local Village = if script then require(script.Parent.Village) else require("./Village")
local Wanderers = if script then require(script.Parent.Wanderers) else require("./Wanderers")
local WelcomeBack = if script then require(script.Parent.WelcomeBack) else require("./WelcomeBack")
local Wheel = if script then require(script.Parent.Wheel) else require("./Wheel")
local WorldPacks = if script then require(script.Parent.WorldPacks) else require("./WorldPacks")
local Zombies = if script then require(script.Parent.Zombies) else require("./Zombies")

export type Env = {
	isOut: (slimeId: string) -> boolean,
	atMarket: () -> boolean,
	-- The Blacksmith's stall: within Config.Market.SmithyRangeStuds plus its slack.
	atSmithy: () -> boolean,
	teamOut: (team: number) -> boolean,
	-- Whether the player stands at their own team banner, inside the village gate (a line-up is set up at home).
	atHome: () -> boolean,
	-- Whether the character stands beside seat `slot` of the Inn's bar on the player's own plot.
	atInn: (slot: number) -> boolean,
	-- Whether the character stands at the steps of the Town Hall on the player's own plot.
	atTownHall: () -> boolean,
	-- Calls a team that is out exploring back (ZombieFights.recall).
	recall: (team: number) -> (),
	attack: (farm: any, team: number, groupId: string, now: number) -> (boolean, string?),
	clearWounds: (slimeId: string) -> (),
	freeUpgrades: boolean,
	-- Seconds played since the server last wrote the online clock into the save; asking takes them (server/Rewards).
	unsavedPlay: () -> number,
	-- The player's user id (the dice of the day's quests), a fresh random seed for a wheel spin, and whether the player is a
	-- VIP (one more free wheel spin a day; no VIP pass exists yet, so the server says false).
	userId: number,
	seed: () -> number,
	isVip: () -> boolean,
	-- A community reward's proof (shared/Social): the server asked Roblox whether the player is in the group, or the client
	-- said the favorite was set. Missing = not done.
	socialDone: ((kind: string) -> boolean)?,
}

local VillageRequests = {}

local function integer(n: any): boolean
	return type(n) == "number" and n == n and n ~= math.huge and n ~= -math.huge and n % 1 == 0
end

-- An id sent by a client: text no longer than Config.Smithy.IdMaxLength (what it names is checked when it runs).
local function shortText(value: any): boolean
	return type(value) == "string" and value ~= "" and #value <= Config.Smithy.IdMaxLength
end

-- A team number: a whole number from 1 to the number of teams.
local function teamNumber(n: any): boolean
	return integer(n) and n >= 1 and n <= Config.Zombies.Teams
end

-- A plain list of text ids no longer than a team.
local function idList(value: any): boolean
	if type(value) ~= "table" or #value > Config.Zombies.TeamSize then
		return false
	end
	local count = 0
	for key, id in value do
		if type(key) ~= "number" or type(id) ~= "string" then
			return false
		end
		count += 1
	end
	return count == #value
end

-- The slimes of one multi-sale: a plain list of one up to Config.Zombies.SellManyMax short ids (duplicates are refused when
-- it runs).
local function sellList(value: any): boolean
	if type(value) ~= "table" or #value < 1 or #value > Config.Zombies.SellManyMax then
		return false
	end
	local count = 0
	for key, id in value do
		if type(key) ~= "number" or not shortText(id) then
			return false
		end
		count += 1
	end
	return count == #value
end

-- The teams a Dungeon run brings: a plain list of one team number up to Config.Dungeon.RunTeams, none twice.
local function teamList(value: any): boolean
	if type(value) ~= "table" or #value < 1 or #value > math.min(Config.Dungeon.RunTeams, Config.Zombies.Teams) then
		return false
	end
	local count = 0
	local seen: { [number]: boolean } = {}
	for key, team in value do
		if type(key) ~= "number" or not teamNumber(team) or seen[team] then
			return false
		end
		seen[team] = true
		count += 1
	end
	return count == #value
end

-- hasPlot: the player holds a plot (upgrades and teams need one).
function VillageRequests.valid(data: any, hasPlot: boolean): boolean
	local action = data.action
	if action == "DungeonEnter" then
		-- (a zone of the big world is fought as a Dungeon run: `zone` names it and no level is asked)
		if data.zone ~= nil then
			return type(data.zone) == "string"
				and (Config.World.Zones :: any)[data.zone] ~= nil
				and teamList(data.teams)
				and hasPlot
		end
		-- (`map` the dungeon picked: Config.Dungeon.Maps)
		return integer(data.level)
			and data.level >= Config.Dungeon.FirstLevel
			and type(data.map) == "string"
			and (Config.Dungeon.Maps :: any)[data.map] ~= nil
			and teamList(data.teams)
			and hasPlot
	elseif
		action == "DungeonNext"
		or action == "DungeonJump"
		or action == "DungeonReplay"
		or action == "DungeonLeave"
		or action == "DungeonHome"
	then
		return hasPlot
	elseif action == "SetPair" then
		return integer(data.index)
			and (data.a == nil or type(data.a) == "string")
			and (data.b == nil or type(data.b) == "string")
	elseif action == "Assign" then
		return type(data.area) == "string"
			and integer(data.slot)
			and type(data.slimeId) == "string"
			and type(data.asReserve) == "boolean"
	elseif action == "Unassign" or action == "Revive" or action == "Sell" then
		return type(data.slimeId) == "string"
	elseif action == "SellMany" then
		return sellList(data.slimeIds)
	elseif action == "SetTrainingStat" then
		return integer(data.slot) and type(data.stat) == "string"
	elseif action == "SetCookRecipe" then
		return integer(data.slot) and type(data.recipe) == "string"
	elseif action == "FeedDish" or action == "SetAutoDish" then
		return type(data.slimeId) == "string"
			and (action == "SetAutoDish" and data.dish == nil or type(data.dish) == "string")
	elseif action == "SellDish" then
		return type(data.dish) == "string"
			and integer(data.count)
			and data.count >= 1
			and data.count <= Food.fridgeCapacity(Config.Village.MaxLevel)
	elseif action == "BuySpice" then
		return type(data.spice) == "string"
			and integer(data.count)
			and data.count >= 1
			and data.count <= Config.Food.SpiceBuyMax
	elseif action == "UpgradeArea" then
		return type(data.areaId) == "string" and table.find(Config.Village.Areas, data.areaId) ~= nil and hasPlot
	elseif action == "SetTeam" then
		return teamNumber(data.team) and idList(data.slimeIds) and hasPlot
	elseif action == "SetTeamRepeat" then
		return teamNumber(data.team) and type(data.on) == "boolean" and hasPlot
	elseif action == "SetTeamExplore" then
		-- (band 0 calls the team back)
		return teamNumber(data.team)
			and integer(data.band)
			and data.band >= 0
			and data.band <= WorldPacks.bands()
			and hasPlot
	elseif action == "SetTeamRow" then
		return teamNumber(data.team) and shortText(data.slimeId) and type(data.row) == "string" and hasPlot
	elseif action == "SetTeamTactic" then
		return teamNumber(data.team) and type(data.tactic) == "string" and hasPlot
	elseif action == "AttackGroup" then
		return teamNumber(data.team)
			and type(data.groupId) == "string"
			and #data.groupId <= Config.Zombies.TargetIdMaxLength
			and hasPlot
	elseif action == "SmithyCraft" then
		return shortText(data.recipeId)
	elseif action == "SmithyTemper" then
		return shortText(data.gearId)
	elseif action == "GearEquip" then
		return shortText(data.slimeId) and shortText(data.gearId)
	elseif action == "GearUnequip" then
		return shortText(data.slimeId) and shortText(data.slot)
	elseif action == "GuideSeen" or action == "GuideNext" then
		return type(data.step) == "string" and #data.step <= Config.Guide.IdMaxLength
	elseif
		action == "GuideSkip"
		or action == "ClaimDaily"
		or action == "ClaimWelcomeBack"
		or action == "ClaimQuestBonus"
		or action == "ClaimWeeklyChest"
		or action == "IndexSeen"
		or action == "WheelSpin"
	then
		return true
	elseif action == "ClaimQuest" or action == "RerollQuest" then
		return integer(data.index) and data.index >= 1 and data.index <= Config.Rewards.QuestCount
	elseif action == "ClaimWeekly" then
		return integer(data.index) and data.index >= 1 and data.index <= #Config.Rewards.Weekly
	elseif action == "ClaimMilestone" then
		return integer(data.index) and data.index >= 1 and data.index <= #Config.Rewards.CheckinMilestones
	elseif action == "ClaimGoal" then
		return shortText(data.id)
	elseif action == "ClaimIndex" then
		return type(data.bucket) == "string" and Rewards.indexGift(data.bucket) ~= nil and shortText(data.id)
	elseif action == "UseBanked" then
		return shortText(data.key)
	elseif action == "UsePotion" then
		return shortText(data.eggId) and (data.potion == "mutation" or data.potion == "stat")
	elseif action == "ClaimOnline" then
		return integer(data.step) and data.step >= 1 and data.step <= #Config.Rewards.Online
	elseif action == "ClaimSocial" then
		return type(data.kind) == "string" and table.find(Social.Kinds, data.kind) ~= nil
	elseif action == "Recruit" then
		return integer(data.hour)
			and data.hour >= 1
			and integer(data.slot)
			and data.slot >= 1
			and data.slot <= Config.Inn.Guests[#Config.Inn.Guests]
			and hasPlot
	elseif action == "DeliverOrder" then
		return integer(data.index)
			and data.index >= 1
			and data.index <= #Config.TownHall.Tiers
			and integer(data.day)
			and hasPlot
	end
	return false
end

local function unassign(farm: any, slimeId: string): (boolean, string?)
	if not FarmState.findSlime(farm, slimeId) then
		return false, "MISSING_SLIME"
	end
	for _, area in Config.Work.Areas do
		for index, slot in farm.work[area].slots do
			if slot.worker == slimeId and Stations.unassign(farm, area, index, false) then
				return true, nil
			elseif slot.reserve == slimeId and Stations.unassign(farm, area, index, true) then
				return true, nil
			end
		end
	end
	return false, "NOT_ASSIGNED"
end

-- Runs a valid request on the farm: whether it went, why not, and the coins paid (a sale). A refusal changes nothing.
function VillageRequests.run(farm: any, data: any, now: number, env: Env): (boolean, string?, number?)
	local action = data.action
	if action == "SetPair" then
		if (data.a and env.isOut(data.a)) or (data.b and env.isOut(data.b)) then
			return false, "OUT"
		end
		return Breeding.setPair(farm, data.index, data.a, data.b, now)
	elseif action == "Assign" then
		if env.isOut(data.slimeId) then
			return false, "OUT"
		end
		return Stations.assign(farm, data.slimeId, data.area, data.slot, data.asReserve, now)
	elseif action == "Unassign" then
		return unassign(farm, data.slimeId)
	elseif action == "SetTrainingStat" then
		if Stations.setTrainingStat(farm, data.slot, data.stat) then
			return true, nil
		end
		return false, "INVALID_STAT_OR_SLOT"
	elseif action == "SetCookRecipe" then
		if Stations.setCookRecipe(farm, data.slot, data.recipe) then
			return true, nil
		end
		return false, "INVALID_RECIPE_OR_SLOT"
	elseif action == "FeedDish" then
		-- (a slime that is out with its team is fed too: a team's sheet gives each member its dish, the owner 2026-11-14)
		return Food.feed(farm, data.slimeId, data.dish, now)
	elseif action == "SetAutoDish" then
		return Food.setAutoDish(farm, data.slimeId, data.dish)
	elseif action == "SellDish" then
		if not env.atMarket() then
			return false, "TOO_FAR"
		elseif data.count > Food.fridgeCapacity(farm.areas.kitchen.level) then
			return false, "INVALID_ARGUMENT"
		end
		local value, why = Shop.sellDish(farm, data.dish, data.count, now)
		return value ~= nil, why, value
	elseif action == "BuySpice" then
		if not env.atMarket() then
			return false, "TOO_FAR"
		end
		local cost, why = Shop.buySpice(farm, data.spice, data.count)
		return cost ~= nil, why, cost
	elseif action == "UpgradeArea" then
		return Village.upgrade(farm, data.areaId, env.freeUpgrades)
	elseif action == "SetTeam" then
		-- a line-up is set at home, at the team banner, and only while that team is in the village (the owner, 2026-11-14)
		if not env.atHome() then
			return false, "TOO_FAR"
		elseif env.teamOut(data.team) then
			return false, "TEAM_OUT"
		end
		return Zombies.setTeam(farm, data.team, data.slimeIds, now, env.isOut)
	elseif action == "SetTeamExplore" then
		local team = farm.teams[data.team]
		if data.band == 0 then
			-- called back, from anywhere: it comes home after the fight in hand
			team.explore = nil
			env.recall(data.team)
			return true, nil
		elseif not env.atHome() then
			return false, "TOO_FAR"
		elseif not Zombies.teamOpen(farm, data.team) then
			return false, "LOCKED"
		elseif env.teamOut(data.team) then
			return false, "TEAM_OUT"
		elseif #team.members == 0 then
			return false, "NO_MEMBERS"
		end
		-- (the team sets out by itself: ZombieFights looks at every team at home a few times a second)
		team.explore = data.band
		team.repeatOn = false
		return true, nil
	elseif action == "SetTeamRow" or action == "SetTeamTactic" then
		if not teamNumber(data.team) or not farm.teams[data.team] then
			return false, "BAD_TEAM"
		elseif not Zombies.teamOpen(farm, data.team) then
			return false, "LOCKED"
		elseif env.teamOut(data.team) then
			return false, "TEAM_OUT"
		end
		local team = farm.teams[data.team]
		if action == "SetTeamTactic" then
			if not table.find(Config.Classes.Tactics.Order, data.tactic) then
				return false, "BAD_TACTIC"
			end
			team.tactic = if data.tactic == "balanced" then nil else data.tactic
			return true, nil
		end
		if not table.find(team.members, data.slimeId) then
			return false, "NO_SLIME"
		elseif not table.find(Config.Classes.Rows.Order, data.row) then
			return false, "BAD_ROW"
		end
		local slime = FarmState.findSlime(farm, data.slimeId)
		local default = Zombies.defaultRow(slime)
		if data.row == default then
			if team.formation then
				team.formation[data.slimeId] = nil
				if next(team.formation) == nil then
					team.formation = nil
				end
			end
		else
			if not team.formation then
				team.formation = {}
			end
			team.formation[data.slimeId] = data.row
		end
		return true, nil
	elseif action == "SetTeamRepeat" then
		local team = farm.teams[data.team]
		if data.on and not Zombies.teamOpen(farm, data.team) then
			return false, "LOCKED"
		elseif data.on and #team.members == 0 then
			return false, "NO_MEMBERS"
		end
		team.repeatOn = data.on
		return true, nil
	elseif action == "AttackGroup" then
		return env.attack(farm, data.team, data.groupId, now)
	elseif action == "Revive" then
		if env.isOut(data.slimeId) then
			return false, "OUT"
		end
		local ok, why = Zombies.revive(farm, data.slimeId, now)
		if ok then
			env.clearWounds(data.slimeId)
		end
		return ok, why
	elseif action == "Sell" then
		if not env.atMarket() then
			return false, "TOO_FAR"
		elseif env.isOut(data.slimeId) then
			return false, "OUT"
		end
		local value, why = Shop.sell(farm, data.slimeId, now)
		return value ~= nil, why, value
	elseif action == "SellMany" then
		if not env.atMarket() then
			return false, "TOO_FAR"
		end
		for _, slimeId in data.slimeIds do
			if env.isOut(slimeId) then
				return false, "OUT"
			end
		end
		local value, why = Shop.sellMany(farm, data.slimeIds, now)
		return value ~= nil, why, value
	elseif action == "SmithyCraft" then
		if not env.atSmithy() then
			return false, "FAR"
		end
		local gearId, why = Gear.craft(farm, data.recipeId)
		return gearId ~= nil, why
	elseif action == "SmithyTemper" then
		if not env.atSmithy() then
			return false, "FAR"
		end
		local gearId, why = Gear.temper(farm, data.gearId)
		return gearId ~= nil, why
	elseif action == "GearEquip" then
		-- (a slime that is out on a march or in the dungeon keeps the gear it set out with)
		if env.isOut(data.slimeId) then
			return false, "OUT"
		end
		local slot, why = Gear.equip(farm, data.slimeId, data.gearId)
		return slot ~= nil, why
	elseif action == "GearUnequip" then
		if env.isOut(data.slimeId) then
			return false, "OUT"
		end
		local gearId, why = Gear.unequip(farm, data.slimeId, data.slot)
		return gearId ~= nil, why
	elseif action == "GuideSeen" then
		return Guide.seen(farm, data.step, now)
	elseif action == "GuideNext" then
		return Guide.next(farm, data.step, now)
	elseif action == "GuideSkip" then
		return Guide.skip(farm, now)
	elseif action == "ClaimDaily" then
		return Rewards.claimDaily(farm, now)
	elseif action == "ClaimWelcomeBack" then
		return WelcomeBack.claim(farm, now)
	elseif action == "ClaimQuest" then
		return Rewards.claimQuest(farm, data.index, now)
	elseif action == "ClaimQuestBonus" then
		return Rewards.claimBonus(farm, now)
	elseif action == "ClaimOnline" then
		-- (the time played since the server last wrote it counts first)
		Rewards.addPlayed(farm, now, env.unsavedPlay())
		return Rewards.claimOnline(farm, data.step, now)
	elseif action == "RerollQuest" then
		-- (the free redraw of the day, then the ones bought with Robux and banked)
		return Rewards.reroll(farm, data.index, env.userId, now)
	elseif action == "ClaimWeekly" then
		return Rewards.claimWeekly(farm, data.index, now)
	elseif action == "ClaimWeeklyChest" then
		return Rewards.claimChest(farm, now)
	elseif action == "ClaimMilestone" then
		return Rewards.claimMilestone(farm, data.index, now)
	elseif action == "ClaimGoal" then
		return Rewards.claimGoal(farm, data.id, now)
	elseif action == "ClaimIndex" then
		return Rewards.claimIndex(farm, data.bucket, data.id, now)
	elseif action == "UseBanked" then
		-- (an Energy Drink or Hatch All Now that did nothing when it was paid: Products.useBanked)
		return Products.useBanked(farm, data.key, now)
	elseif action == "UsePotion" then
		-- (the result stays inside the egg: the answer is only ok or why; the seed is the server's)
		return Potions.use(farm, data.eggId, data.potion, now, RngModule.new(env.seed()))
	elseif action == "WheelSpin" then
		-- (the value answered is the slice's index on the wheel; the prize is already paid)
		local ok, why, slice = Wheel.spin(farm, env.seed(), now, env.isVip())
		return ok, why, slice
	elseif action == "ClaimSocial" then
		local proof = env.socialDone
		return Social.claim(farm, data.kind, proof ~= nil and proof(data.kind), now)
	elseif action == "Recruit" then
		-- (the answer's value is the tokens paid)
		if not env.atInn(data.slot) then
			return false, "TOO_FAR"
		end
		local held = farm.materials[Config.Inn.Token] or 0
		local ok, why = Wanderers.recruit(farm, data.hour, data.slot, now)
		return ok, why, if ok then held - (farm.materials[Config.Inn.Token] or 0) else nil
	elseif action == "DeliverOrder" then
		-- (the answer's value is the coins paid)
		if not env.atTownHall() then
			return false, "TOO_FAR"
		end
		return TownOrders.deliver(farm, data.index, data.day, now)
	elseif action == "IndexSeen" then
		if farm.rewards.indexSeen then
			return false, "TAKEN"
		end
		farm.rewards.indexSeen = true
		return true, nil
	end
	return false, "BAD_REQUEST"
end

return VillageRequests
