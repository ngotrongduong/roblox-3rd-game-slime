--!strict
-- Runs the rewards for coming back (rules in shared/Rewards): once a second it makes the day's quests when there are none,
-- writes the minutes played into the save every Config.Rewards.OnlineFlushSeconds (and when the player leaves), and
-- publishes on the player's village folder what the client draws: Rewards (JSON of Rewards.view), RewardsReady (how many
-- wait), RewardsOpen (after the tutorial), OnlineSince (the server time today's clock would have started), LuckUntil (the
-- luck potion's end, 0 for none), Found (JSON of the kinds of slime found, for the Index), IndexGift (the coins the Index
-- just paid for a new find, for a toast) and IndexReady (how many Index cards hold a gift not taken yet, the book's badge). The Lucky Wheel (shared/Wheel) is published as Wheel (JSON of Wheel.view: the free
-- spins, the bank, the slices with their odds) and WheelSpins (free + bank, for a badge). Claims, quest redraws and wheel
-- spins come through the Village remote (shared/VillageRequests). Also makes the week's quests when a new UTC week starts.
-- WelcomeBack (JSON of WelcomeBack.view: days, big, grant; "" for no gift waiting) is published the same way. So are the Town
-- Hall's orders: Orders (JSON of TownOrders.view: open, reset, orders { kind, id, name, count, have, coins, tokens, done }),
-- rolled here when the day turns.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Boosts = require(ReplicatedStorage.Shared.Boosts)
local Config = require(ReplicatedStorage.Shared.Config)
local Hatching = require(ReplicatedStorage.Shared.Hatching)
local RewardRules = require(ReplicatedStorage.Shared.Rewards)
local Social = require(ReplicatedStorage.Shared.Social)
local TownOrders = require(ReplicatedStorage.Shared.TownOrders)
local WelcomeBack = require(ReplicatedStorage.Shared.WelcomeBack)
local Wheel = require(ReplicatedStorage.Shared.Wheel)
local PlayerData = require(script.Parent.PlayerData)
local Village = require(script.Parent.Village)

local Rewards = {}

-- Whether the player is a VIP (one more free wheel spin a day): the save's mirror of the pass (server/Purchases keeps it).
function Rewards.isVip(player: Player): boolean
	local farm = PlayerData.get(player)
	return farm ~= nil and Boosts.isVip(farm)
end

-- The server time each player's play was last written into the save.
local flushedAt: { [Player]: number } = {}
-- The last Found count published, so the list is encoded only when it grows.
local foundCount: { [Player]: number } = {}
-- The kinds found at the last look, and how many gifts have been announced (announceFinds).
local foundSeen: { [Player]: { [string]: string } } = {}
local giftCount: { [Player]: number } = {}

local function set(inst: Instance, name: string, value: any)
	if inst:GetAttribute(name) ~= value then
		inst:SetAttribute(name, value)
	end
end

-- Seconds played since the last write; asking takes them (the caller adds them to the save).
function Rewards.unsavedPlay(player: Player): number
	local now = os.time()
	local last = flushedAt[player]
	flushedAt[player] = now
	return if last then math.max(0, now - last) else 0
end

-- Every kind found, as "bucket/id" keys.
local function foundKeys(farm: any): { [string]: string }
	local keys: { [string]: string } = {}
	for _, bucket in { "base", "dual", "secret", "material" } do
		for id in farm.discoveries[bucket] do
			keys[bucket .. "/" .. id] = if bucket == "base" then "plain" else bucket
		end
	end
	return keys
end

-- A find the player has just made (the Index already paid for it, in shared/Hatching): the toast's number goes out as the
-- village folder's IndexGift (JSON { n, coins }); n counts up so the client can tell a new gift from the old one. The first
-- look after joining only learns what is already found, so finds made while away are not announced again.
local function announceFinds(player: Player, root: Folder, farm: any)
	local keys = foundKeys(farm)
	local known = foundSeen[player]
	foundSeen[player] = keys
	if not known then
		return
	end
	local coins = 0
	for key, kind in keys do
		if not known[key] then
			coins += Hatching.discoveryCoins(kind)
		end
	end
	if coins > 0 then
		giftCount[player] = (giftCount[player] or 0) + 1
		set(root, "IndexGift", HttpService:JSONEncode({ n = giftCount[player], coins = coins }))
	end
end

local function foundList(farm: any): string
	local out = {}
	for _, kind in { "base", "dual", "secret", "material" } do
		local ids = {}
		for id in farm.discoveries[kind] do
			table.insert(ids, id)
		end
		table.sort(ids)
		out[kind] = ids
	end
	return HttpService:JSONEncode(out)
end

-- Makes today's quests, writes the play time when due, then publishes. Safe to call at any time.
function Rewards.refresh(player: Player)
	local root = Village.rootOf(player)
	local farm = PlayerData.get(player)
	if not root or not farm or not PlayerData.isReady(player) then
		return
	end
	local now = os.time()
	local due = now - (flushedAt[player] or now) >= Config.Rewards.OnlineFlushSeconds
	local fresh = RewardRules.stale(farm, now)
	local ordersDue = TownOrders.stale(farm, now)
	if due or fresh or ordersDue then
		PlayerData.update(player, function(live: any)
			if due then
				RewardRules.addPlayed(live, now, Rewards.unsavedPlay(player))
			end
			if RewardRules.ensureQuests(live, player.UserId, now) then
				print(Config.LogPrefix, "rewards:", player.Name, "has new daily or weekly quests")
			end
			if TownOrders.ensure(live, player.UserId, now) then
				print(
					Config.LogPrefix,
					"orders:",
					player.Name,
					"has",
					#live.orders.list,
					"Town Hall orders for day",
					live.orders.day
				)
			end
		end)
		farm = PlayerData.get(player)
		if not farm then
			return
		end
	end
	local unsaved = now - (flushedAt[player] or now)
	local played = RewardRules.played(farm, now) + unsaved
	-- (the community rewards ride in the same view, and count on the trophy's badge until taken)
	local view = RewardRules.view(farm, now)
	view.social = Social.view(farm, now)
	set(root, "Rewards", HttpService:JSONEncode(view))
	set(root, "Orders", HttpService:JSONEncode(TownOrders.view(farm, now)))
	set(root, "RewardsReady", RewardRules.ready(farm, now, unsaved) + Social.waiting(farm))
	local vip = Rewards.isVip(player)
	set(root, "Wheel", HttpService:JSONEncode(Wheel.view(farm, now, vip)))
	set(root, "WheelSpins", Wheel.spinsLeft(farm, now, vip))
	-- (the tutorial's last step points at the trophy: the community rewards are on its sheet)
	set(root, "RewardsOpen", farm.tutorialDone ~= false or farm.guide.step == "social")
	local welcome = WelcomeBack.view(farm, now)
	set(root, "WelcomeBack", if welcome then HttpService:JSONEncode(welcome) else "")
	set(root, "IndexSeen", farm.rewards.indexSeen)
	set(root, "IndexReady", RewardRules.indexReady(farm))
	set(root, "OnlineSince", now - played)
	set(root, "LuckUntil", if farm.luckPotionUntil and farm.luckPotionUntil > now then farm.luckPotionUntil else 0)
	local count = RewardRules.found(farm)
	if foundCount[player] ~= count or root:GetAttribute("Found") == nil then
		foundCount[player] = count
		set(root, "Found", foundList(farm))
		announceFinds(player, root, farm)
	end
end

function Rewards.start()
	PlayerData.onReady(function(player: Player, _data: any)
		flushedAt[player] = os.time()
	end)
	PlayerData.onLeaving(function(player: Player, _data: any)
		PlayerData.update(player, function(live: any)
			RewardRules.addPlayed(live, os.time(), Rewards.unsavedPlay(player))
		end)
		flushedAt[player] = nil
		foundCount[player] = nil
		foundSeen[player] = nil
		giftCount[player] = nil
	end)
	task.spawn(function()
		while true do
			task.wait(Config.Rewards.CheckSeconds)
			for _, player in Players:GetPlayers() do
				local ok, err = pcall(function(): any
					Rewards.refresh(player)
					return nil
				end)
				if not ok then
					warn(Config.LogPrefix, "rewards failed for", player.Name, err)
				end
			end
		end
	end)
end

return Rewards
