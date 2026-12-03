--!strict
-- One throttled, validated command surface; all profile mutations go through PlayerData.update.
-- The rules themselves are in shared/VillageRequests, where the tests hold them.
local GroupService = game:GetService("GroupService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Layout = require(ReplicatedStorage.Shared.Layout)
local VillageRequests = require(ReplicatedStorage.Shared.VillageRequests)
local Analytics = require(script.Parent.Analytics)
local Dungeon = require(script.Parent.Dungeon)
local Guide = require(script.Parent.Guide)
local Inn = require(script.Parent.Inn)
local PlayerData = require(script.Parent.PlayerData)
local Plots = require(script.Parent.Plots)
local Purchases = require(script.Parent.Purchases)
local Rewards = require(script.Parent.Rewards)
local Village = require(script.Parent.Village)
local ZombieFights = require(script.Parent.ZombieFights)

local VillageRemotes = {}
local limits: { [Player]: { number } } = {}
local areaChanged: BindableEvent? = nil

local function rateAllowed(player: Player): boolean
	-- A rolling window prevents a burst on either side of a whole-second boundary.
	local now = os.clock()
	local recent = limits[player]
	if not recent then
		recent = {}
		limits[player] = recent
	end
	for i = #recent, 1, -1 do
		if now - recent[i] >= Config.Village.TickSeconds then
			table.remove(recent, i)
		end
	end
	if #recent >= Config.Village.RequestsPerSecond then
		return false
	end
	table.insert(recent, now)
	return true
end

-- Whether the player is in the owner's group (Config.Social.GroupId). The server may keep the answer it had when the player
-- came in, so a "no" is asked again from the player's list of groups (a join made a moment ago in Roblox's prompt shows
-- there).
local function inGroup(player: Player): boolean
	local id = Config.Social.GroupId
	if id <= 0 then
		return false
	end
	local ok, member = pcall(function(): boolean
		return player:IsInGroupAsync(id)
	end)
	if ok and member then
		return true
	end
	local listed, groups = pcall(function(): any
		return GroupService:GetGroupsAsync(player.UserId)
	end)
	if listed and type(groups) == "table" then
		for _, group in groups do
			if type(group) == "table" and group.Id == id then
				return true
			end
		end
	end
	return false
end

-- A community reward's claim asks Roblox's web services: once every CheckCooldownSeconds a player.
local socialAt: { [Player]: number } = {}

-- What the rules need to know about this player that only the server can see. `social`: the proof of a community reward,
-- found before the save is opened (asking Roblox yields).
local function envOf(player: Player, social: boolean?): VillageRequests.Env
	return {
		socialDone = function(): boolean
			return social == true
		end,
		isOut = function(slimeId: string): boolean
			return Village.isOut(player, slimeId)
		end,
		-- The slime buyer's counter in the Market: the player must stand at it (they walked or travelled there).
		atMarket = function(): boolean
			return ZombieFights.near(player, Layout.marketPoint(Config.Market.Buyer), Config.Zombies.ShopRangeStuds)
		end,
		-- The Blacksmith's stall in the Market: the sheet stays open within SmithyRangeStuds, a craft takes the slack too.
		atSmithy = function(): boolean
			return ZombieFights.near(
				player,
				Layout.marketPoint(Config.Market.Smithy),
				Config.Market.SmithyRangeStuds + Config.Market.SmithyRangeSlackStuds
			)
		end,
		teamOut = function(team: number): boolean
			return ZombieFights.teamOut(player, team)
		end,
		-- The team banner inside the player's own gate (the sheet there closes a little farther off, so the slack is double).
		atHome = function(): boolean
			local plot = Plots.of(player)
			return plot ~= nil
				and ZombieFights.near(player, Layout.plotMuster(plot).Position, Config.Zombies.GateRangeStuds * 2)
		end,
		-- A seat of the Inn's bar on the player's own plot.
		atInn = function(slot: number): boolean
			local plot = Plots.of(player)
			local seat = if plot then Inn.seat(plot, Inn.eraOf(player), slot) else nil
			return seat ~= nil and ZombieFights.near(player, seat, Config.Inn.InviteStuds)
		end,
		-- The Town Hall's steps on the player's own plot (the village layer's frame, as Inn.seat builds it).
		atTownHall = function(): boolean
			local plot = Plots.of(player)
			if not plot then
				return false
			end
			local hall = Config.VillagePlan.TownHall
			local door = Config.TownHall.Door
			local at = Layout.plotFrame(plot)
				* CFrame.new(0, Config.Map.GroundY or 2, 0)
				* CFrame.new(hall[1], 0, hall[2])
				* CFrame.Angles(0, math.rad(hall[3]), 0)
				* CFrame.new(door[1], 0, -door[2])
			return ZombieFights.near(player, at.Position, Config.TownHall.RangeStuds)
		end,
		recall = function(team: number)
			ZombieFights.recall(player, team)
		end,
		attack = function(farm: any, team: number, groupId: string, now: number): (boolean, string?)
			return ZombieFights.attack(player, farm, team, groupId, now)
		end,
		clearWounds = function(slimeId: string)
			ZombieFights.clearWounds(player, slimeId)
		end,
		freeUpgrades = Config.Pads.FreeUpgrades or (Config.Village.DevFreeUpgrades and RunService:IsStudio()),
		unsavedPlay = function(): number
			return Rewards.unsavedPlay(player)
		end,
		userId = player.UserId,
		-- (the wheel's roll: every spin its own random seed, rolled on the server)
		seed = function(): number
			return Random.new():NextInteger(1, 2147483646)
		end,
		-- (no VIP pass is on sale yet; the Robux code answers here later)
		isVip = function(): boolean
			return Rewards.isVip(player)
		end,
	}
end

local function request(player: Player, data: any): { ok: boolean, reason: string?, value: number? }
	if not PlayerData.isReady(player) then
		return { ok = false, reason = "NOT_READY" }
	end
	if not rateAllowed(player) then
		return { ok = false, reason = "RATE_LIMIT" }
	end
	if type(data) ~= "table" or type(data.action) ~= "string" then
		return { ok = false, reason = "BAD_REQUEST" }
	end
	local action = data.action
	if not VillageRequests.valid(data, Plots.of(player) ~= nil) then
		return { ok = false, reason = "INVALID_ARGUMENT" }
	end
	-- The Slime Dungeon's requests run the arena (server/Dungeon), which checks where the player stands, what they own and
	-- how often they ask.
	if string.sub(action, 1, 7) == "Dungeon" then
		local done, result = pcall(Dungeon.request, player, data)
		if not done then
			warn(Config.LogPrefix, "dungeon request failed:", result)
			return { ok = false, reason = "SERVER_ERROR" }
		end
		return { ok = result.ok, reason = result.reason, value = nil }
	end
	-- A community reward: the group is checked with Roblox here; a favorite cannot be seen by a server, the client's word
	-- is taken (shared/Social).
	local social: boolean? = nil
	if action == "ClaimSocial" then
		local last = socialAt[player]
		if last and os.clock() - last < Config.Social.CheckCooldownSeconds then
			return { ok = false, reason = "RATE_LIMIT" }
		end
		socialAt[player] = os.clock()
		social = if data.kind == "group" then inGroup(player) else true
	end
	local now = os.time()
	local ok = false
	local why: string? = "NOT_READY"
	local value: number? = nil
	local upgradedLevel: number? = nil

	local before = PlayerData.get(player)
	local stepBefore = if before then tostring(before.guide.step) else "?"
	local success, err = pcall(function()
		PlayerData.update(player, function(farm: any)
			ok, why, value = VillageRequests.run(farm, data, now, envOf(player, social))
			if ok and action == "UpgradeArea" then
				upgradedLevel = (farm.areas :: any)[data.areaId].level
			end
		end, action)
	end)
	if not success then
		warn(Config.LogPrefix, "village request failed:", err)
		return { ok = false, reason = "SERVER_ERROR" }
	end
	if not ok then
		return { ok = false, reason = why }
	end
	if action == "Sell" then
		print(Config.LogPrefix, "shop: sold", data.slimeId, "for", value)
	elseif action == "SellMany" then
		print(Config.LogPrefix, "shop: sold", #data.slimeIds, "slimes for", value)
	elseif action == "SellDish" then
		print(Config.LogPrefix, "shop: sold dish", data.dish, "for", value)
	elseif action == "BuySpice" then
		print(Config.LogPrefix, "shop:", player.Name, "bought", data.count, data.spice, "for", value)
		PlayerData.markKeyMoment(player, "buyspice")
	elseif action == "Recruit" then
		print(Config.LogPrefix, "inn:", player.Name, "recruited seat", data.slot, "of hour", data.hour, "for", value)
		PlayerData.markKeyMoment(player, "inn recruit")
		-- (the recruit steps down off its seat, onto the ground a stride behind it)
		local plot = Plots.of(player)
		local era = Inn.eraOf(player)
		local seat, facing
		if plot then
			seat, facing = Inn.seat(plot, era, data.slot)
		end
		if seat and facing then
			local height = Config.Inn.Seats[era][data.slot][2] * Config.Inn.Scale
			Village.arriveAt(player, `inn-{data.hour}-{data.slot}`, seat - facing * 3 - Vector3.new(0, height, 0))
		end
		-- the recruit is saved and paid: a failed refresh must not answer the client with an error
		local refreshed, refreshErr = (pcall :: any)(Inn.refresh, player)
		if not refreshed then
			warn(Config.LogPrefix, "inn: refresh after recruit failed:", refreshErr)
		end
	elseif action == "DeliverOrder" then
		print(
			Config.LogPrefix,
			"orders:",
			player.Name,
			"handed in order",
			data.index,
			"and was paid",
			value or 0,
			"coins"
		)
		PlayerData.markKeyMoment(player, "town order")
		task.spawn(Rewards.refresh, player)
	elseif action == "SetTeam" then
		print(Config.LogPrefix, "zombies: team", data.team, "line-up", table.concat(data.slimeIds, ","))
	elseif action == "SetTeamRepeat" then
		print(Config.LogPrefix, "zombies: team", data.team, "repeat", if data.on then "on" else "off")
	elseif action == "SetTeamExplore" then
		print(Config.LogPrefix, "zombies: team", data.team, "explore band", data.band)
		PlayerData.markKeyMoment(player, "team explore")
	elseif action == "SetTeamRow" then
		print(Config.LogPrefix, "zombies: team", data.team, "slime", data.slimeId, "row", data.row)
	elseif action == "SetTeamTactic" then
		print(Config.LogPrefix, "zombies: team", data.team, "tactic", data.tactic)
	elseif action == "Revive" then
		print(Config.LogPrefix, "zombies: revived", data.slimeId)
	elseif action == "SmithyCraft" then
		print(Config.LogPrefix, "smithy:", player.Name, "crafted", data.recipeId)
		PlayerData.markKeyMoment(player, "smithy craft")
	elseif action == "SmithyTemper" then
		print(Config.LogPrefix, "smithy:", player.Name, "tempered", data.gearId)
		PlayerData.markKeyMoment(player, "smithy temper")
	elseif action == "GearEquip" then
		print(Config.LogPrefix, "gear:", player.Name, "put", data.gearId, "on", data.slimeId)
		PlayerData.markKeyMoment(player, "gear equip")
	elseif action == "GearUnequip" then
		print(Config.LogPrefix, "gear:", player.Name, "took", data.slot, "off", data.slimeId)
		PlayerData.markKeyMoment(player, "gear unequip")
	elseif action == "GuideSkip" or action == "GuideSeen" or action == "GuideNext" then
		print(Config.LogPrefix, "guide:", player.Name, action, data.step or "")
		PlayerData.markKeyMoment(player, "guide")
		if action == "GuideSkip" then
			Analytics.skipped(player, stepBefore)
		end
	elseif action == "WheelSpin" then
		local slice = Config.Wheel.Slices[value or 0]
		print(Config.LogPrefix, "wheel:", player.Name, "spun, slice", value or 0, slice and slice.id or "?")
		PlayerData.markKeyMoment(player, "wheel spin")
		task.spawn(Rewards.refresh, player)
	elseif action == "UsePotion" then
		print(Config.LogPrefix, "potions:", player.Name, "used a", data.potion, "potion on egg", data.eggId)
		PlayerData.markKeyMoment(player, "egg potion")
	elseif action == "UseBanked" then
		print(Config.LogPrefix, "purchases:", player.Name, "used a banked", data.key)
		PlayerData.markKeyMoment(player, "robux banked use")
		task.spawn(Purchases.refresh, player)
	elseif action == "RerollQuest" then
		print(Config.LogPrefix, "rewards:", player.Name, "redrew daily quest", data.index)
		PlayerData.markKeyMoment(player, "rewards")
		task.spawn(Rewards.refresh, player)
	elseif action == "ClaimWelcomeBack" then
		print(Config.LogPrefix, "events:", player.Name, "claimed the welcome gift, paid", value or 0)
		PlayerData.markKeyMoment(player, "rewards")
		task.spawn(Rewards.refresh, player)
	elseif string.sub(action, 1, 5) == "Claim" or action == "IndexSeen" then
		print(
			Config.LogPrefix,
			"rewards:",
			player.Name,
			action,
			data.index or data.step or data.id or data.kind or "",
			"paid",
			value or 0
		)
		PlayerData.markKeyMoment(player, "rewards")
		task.spawn(Rewards.refresh, player)
	end
	-- The owner's rule (2026-10-29): an assigned worker appears at its work place at once and starts working.
	if action == "Assign" and data.asReserve == false then
		Village.placeAtWork(player, data.slimeId, data.area, data.slot)
	end
	if
		action == "Revive"
		or action == "Sell"
		or action == "SellMany"
		or action == "SellDish"
		or action == "FeedDish"
	then
		PlayerData.markKeyMoment(player, string.lower(action))
	end
	if upgradedLevel then
		PlayerData.markKeyMoment(player, "village upgrade")
		local event = areaChanged
		if event then
			event:Fire(player, data.areaId, upgradedLevel)
		end
	end
	-- (the tutorial's line moves on at once after what the player did, not at the next look)
	task.spawn(Guide.refresh, player)
	return { ok = true, value = value }
end

-- E prompts use exactly the same saved, validated purchase as the remote.
function VillageRemotes.upgrade(player: Player, areaId: string): { ok: boolean, reason: string?, value: number? }
	return request(player, { action = "UpgradeArea", areaId = areaId })
end

function VillageRemotes.start()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	if not remotes then
		remotes = Instance.new("Folder")
		remotes.Name = "Remotes"
		remotes.Parent = ReplicatedStorage
	end
	local remote = remotes:FindFirstChild("Village")
	if not remote then
		remote = Instance.new("RemoteFunction")
		remote.Name = "Village"
		remote.Parent = remotes
	end
	assert(remote:IsA("RemoteFunction"), "Village remote must be a RemoteFunction")
	remote.OnServerInvoke = function(player: Player, data: any)
		return request(player, data)
	end
	local events = ServerStorage:FindFirstChild("VillageEvents")
	if not events then
		events = Instance.new("Folder")
		events.Name = "VillageEvents"
		events.Parent = ServerStorage
	end
	local changed = events:FindFirstChild("AreaLevelChanged")
	if not changed then
		changed = Instance.new("BindableEvent")
		changed.Name = "AreaLevelChanged"
		changed.Parent = events
	end
	assert(changed:IsA("BindableEvent"), "AreaLevelChanged must be a BindableEvent")
	areaChanged = changed
	Players.PlayerRemoving:Connect(function(player: Player)
		limits[player] = nil
		socialAt[player] = nil
	end)
end

return VillageRemotes
