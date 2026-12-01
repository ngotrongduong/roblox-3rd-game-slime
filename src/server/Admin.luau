--!strict
-- The owner's admin panel, the server side (the owner, 2026-12-01). It answers ONLY a player whose UserId is in
-- Config.Admin.UserIds, checked on every call; anyone else gets nothing back and a log line.
--
-- Remotes.Admin (RemoteFunction), the client asks { action = ..., ... } and gets a table { ok = bool, reason = string?, ... }:
--   { action = "state" }
--       -> { ok, events = { rainbow = endTime, fastHatch = endTime }, players = { { userId, name } }, passes = { key, ... } }
--   { action = "gift", target = "<user name or UserId>", gift = { coins?, spins?, luck?, gold?, hatch?, materials?, mutation?,
--       stat?, pass? } }                       (shared/AdminGift.check says what a gift may hold)
--       -> { ok, userId, name, id, here }      here = the target is in this server and gets it now; otherwise it is queued
--                                              and applied by the server that holds them, or at their next join
--   { action = "event", event = "rainbow" | "fastHatch", minutes = n }     start (n > 0) or, with 0, stop, in every server
--       -> { ok, events = { rainbow, fastHatch } }
--   { action = "stopEvent", event = "rainbow" | "fastHatch" }               stop
-- reasons: NOT_READY, RATE, BAD_REQUEST, NO_SUCH_PLAYER, BAD_GIFT, TOO_MUCH, BAD_MATERIAL, BAD_PASS, EMPTY, FULL, STORE_FAILED
--
-- Published: Player attribute Config.Admin.Attribute (IsAdmin = true) on the admin only (the client shows the button);
-- on a gift's receiver Config.Admin.NoticeAttribute (AdminGiftNotice) = JSON { id, text, parts = { { kind, id?, count } } }
-- once the gift is applied and saved (shared/AdminGift.parts names the kinds); ReplicatedStorage attributes FastHatchUntil and
-- RainbowUntil (server/EventClock).
--
-- A gift is queued in AdminStore under the target's UserId, announced on MessagingService, and applied by the server that holds
-- the player (or at their join): inside PlayerData.update, then saved, and only then taken out of the queue. The farm keeps the
-- gift ids, so a gift that comes twice pays once. In Studio the queue and the events are kept in memory.
local HttpService = game:GetService("HttpService")
local DataStoreService = game:GetService("DataStoreService")
local MessagingService = game:GetService("MessagingService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local AdminGift = require(ReplicatedStorage.Shared.AdminGift)
local Config = require(ReplicatedStorage.Shared.Config)
local Events = require(ReplicatedStorage.Shared.Events)
local Products = require(ReplicatedStorage.Shared.Products)
local AdminStore = require(script.Parent.AdminStore)
local PlayerData = require(script.Parent.PlayerData)
local Purchases = require(script.Parent.Purchases)

local PREFIX = Config.LogPrefix
local A = Config.Admin

local Admin = {}

local store: AdminStore.Store? = nil
local messaging = false
local lastCall: { [Player]: number } = {}
-- players whose queue is being applied right now (a message and a join must not run it side by side)
local busy: { [Player]: boolean } = {}

local function isAdmin(player: Player): boolean
	return AdminGift.isAdmin(player.UserId)
end

local function reply(ok: boolean, reason: string?, extra: { [string]: any }?): { [string]: any }
	local out: { [string]: any } = { ok = ok, reason = reason }
	if extra then
		for k, v in extra do
			out[k] = v
		end
	end
	return out
end

local function eventsView(): { [string]: number }
	local _, rainbow = Events.rainbow(os.time())
	local _, fast = Events.fastHatch(os.time())
	return { rainbow = rainbow or 0, fastHatch = fast or 0 }
end

-- ===== gifts =====

local function noticeJson(id: string, gift: any): string
	return HttpService:JSONEncode({ id = id, text = A.NoticeText, parts = AdminGift.parts(gift) })
end

-- Applies every gift waiting for the player, one at a time: pay, save, take out of the queue. A gift that cannot be saved or
-- taken out stays queued (and is then a DUPLICATE next time, saved and cleared without paying again).
local function deliverQueue(player: Player)
	local s = store
	if not s or busy[player] or not PlayerData.isReady(player) then
		return
	end
	busy[player] = true
	local list: { AdminStore.Entry } = s.list(player.UserId) or {}
	for _, entry in list do
		if player.Parent ~= Players then
			break
		end
		local gift = AdminGift.check(entry.gift)
		if type(entry.id) ~= "string" or not gift then
			warn(PREFIX, "admin: a queued gift for", player.Name, "is not valid and is dropped")
			s.remove(player.UserId, tostring(entry.id))
			continue
		end
		local applied, what = false, ""
		-- (in a pcall: an error must not leave busy set, which would block every later gift in this server)
		local ok, changed = pcall(PlayerData.update, player, function(farm: any)
			applied, what = AdminGift.apply(farm, entry.id, gift, os.time())
		end, "AdminGift")
		if not ok then
			warn(PREFIX, "admin: gift", entry.id, "for", player.Name, "failed:", changed)
		end
		if not (ok and changed) then
			break
		end
		PlayerData.markKeyMoment(player, "admin gift")
		if not PlayerData.saveNow(player) then
			warn(
				PREFIX,
				"admin: gift",
				entry.id,
				"for",
				player.Name,
				"is in their farm but not saved yet, it stays queued"
			)
			continue
		end
		s.remove(player.UserId, entry.id)
		if applied then
			print(PREFIX, "admin gift:", entry.from, "->", player.Name, what, "id", entry.id)
			player:SetAttribute(A.NoticeAttribute, noticeJson(entry.id, gift))
			Purchases.refresh(player)
		else
			print(PREFIX, "admin gift:", entry.id, "was already applied to", player.Name, "- cleared from the queue")
		end
	end
	busy[player] = nil
end

local function publishMessage(message: { [string]: any })
	if not messaging then
		return
	end
	local ok, err = pcall(function()
		MessagingService:PublishAsync(A.Topic, message)
	end)
	if not ok then
		warn(PREFIX, "admin: could not announce to the other servers:", err)
	end
end

-- The player named by the admin: a UserId (number or digits) or a user name. (userId, name) or nil.
local function resolve(target: any): (number?, string?)
	local userId: number? = nil
	if type(target) == "number" and target == math.floor(target) and target > 0 then
		userId = target
	elseif type(target) == "string" and #target > 0 and #target <= 50 then
		if string.match(target, "^%d+$") then
			userId = tonumber(target)
		else
			local lower = string.lower(target)
			for _, p in Players:GetPlayers() do
				if string.lower(p.Name) == lower or string.lower(p.DisplayName) == lower then
					return p.UserId, p.Name
				end
			end
			local ok, id = pcall(function(): number
				return Players:GetUserIdFromNameAsync(target)
			end)
			if ok then
				userId = id
			end
		end
	end
	if userId == nil then
		return nil, nil
	end
	local here = Players:GetPlayerByUserId(userId)
	if here then
		return userId, here.Name
	end
	local ok, name = pcall(function(): string
		return Players:GetNameFromUserIdAsync(userId :: number)
	end)
	if ok then
		return userId, name
	end
	return nil, nil
end

local function giftTo(admin: Player, request: any): { [string]: any }
	local s = store
	if not s then
		return reply(false, "NOT_READY")
	end
	local gift, why = AdminGift.check(request.gift)
	if not gift then
		return reply(false, why)
	end
	local userId, name = resolve(request.target)
	if not userId or not name then
		return reply(false, "NO_SUCH_PLAYER")
	end
	local id = HttpService:GenerateGUID(false)
	local pushed, pushWhy = s.push(userId, { id = id, gift = gift, from = admin.Name, at = os.time() })
	if not pushed then
		return reply(false, if pushWhy == "FULL" then "FULL" else "STORE_FAILED")
	end
	print(PREFIX, "admin:", admin.Name, "gifted", HttpService:JSONEncode(gift), "to", name, "id", id)
	local here = Players:GetPlayerByUserId(userId)
	if here then
		task.spawn(deliverQueue, here)
	end
	publishMessage({ kind = "gift", userId = userId })
	return reply(true, nil, { userId = userId, name = name, id = id, here = here ~= nil })
end

-- ===== events =====

-- The running admin events as a record are made current here; a Fast Hatch that has just begun speeds up the eggs already
-- incubating here (new eggs are timed with it by Boosts.hatchFactor).
local function applyEvents(record: any)
	local before = Events.fastHatch(os.time())
	Events.applyAdmin(record)
	local after = Events.fastHatch(os.time())
	if after and not before then
		for _, player in Players:GetPlayers() do
			-- (pcall: an error here must not stop the events poll loop)
			local ok, err = pcall(PlayerData.update, player, function(farm: any)
				Products.speedUpEggs(farm, os.time(), Config.Events.FastHatch.Factor)
			end, "AdminFastHatch")
			if not ok then
				warn(PREFIX, "admin: Fast Hatch could not speed up", player.Name, "eggs:", err)
			end
		end
	end
end

local function setEvent(admin: Player, kind: string, minutes: number): { [string]: any }
	local s = store
	if not s then
		return reply(false, "NOT_READY")
	end
	local untilTime = if minutes > 0 then os.time() + minutes * 60 else 0
	local record, err = s.setEvent(kind, untilTime)
	if not record then
		return reply(false, "STORE_FAILED", { detail = err })
	end
	applyEvents(record)
	publishMessage({ kind = "events", record = record })
	print(PREFIX, "admin:", admin.Name, if minutes > 0 then "started" else "stopped", kind, "for", minutes, "minutes")
	return reply(true, nil, { events = eventsView() })
end

-- ===== the remote =====

local function handle(player: Player, data: any): any
	if not isAdmin(player) then
		warn(PREFIX, "admin: refused", player.Name, player.UserId, "(not the owner)")
		return nil
	end
	local clock = os.clock()
	if clock - (lastCall[player] or -math.huge) < A.GapSeconds then
		return reply(false, "RATE")
	end
	lastCall[player] = clock
	if type(data) ~= "table" or type(data.action) ~= "string" then
		return reply(false, "BAD_REQUEST")
	end
	if data.action == "state" then
		local players: { { userId: number, name: string } } = {}
		for _, p in Players:GetPlayers() do
			table.insert(players, { userId = p.UserId, name = p.Name })
		end
		local passes: { string } = {}
		for _, product in Config.Robux.Products do
			if product.kind == "pass" then
				table.insert(passes, product.key)
			end
		end
		return reply(true, nil, { events = eventsView(), players = players, passes = passes })
	elseif data.action == "gift" then
		return giftTo(player, data)
	elseif data.action == "event" or data.action == "stopEvent" then
		local kind = data.event
		if kind ~= "rainbow" and kind ~= "fastHatch" then
			return reply(false, "BAD_REQUEST")
		end
		local minutes = 0
		if data.action == "event" then
			if type(data.minutes) ~= "number" or data.minutes ~= data.minutes then
				return reply(false, "BAD_REQUEST")
			end
			minutes = math.clamp(math.floor(data.minutes), 0, A.EventMaxMinutes)
		end
		return setEvent(player, kind, minutes)
	end
	return reply(false, "BAD_REQUEST")
end

-- ===== start =====

local function openStore(): (AdminStore.Store, boolean)
	local gifts: any, events: any
	local real = false
	if not (RunService:IsStudio() or game.PlaceId == 0) then
		real = pcall(function()
			gifts = DataStoreService:GetDataStore(A.GiftStore)
			events = DataStoreService:GetDataStore(A.EventStore)
		end)
	end
	if not real then
		gifts, events = AdminStore.memory(), AdminStore.memory()
	end
	return AdminStore.new({
		gifts = gifts,
		events = events,
		log = function(message: string)
			warn(message)
		end,
	}),
		real
end

function Admin.start()
	assert(store == nil, "Admin.start called twice")
	local s, real = openStore()
	store = s

	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	if not remotes then
		remotes = Instance.new("Folder")
		remotes.Name = "Remotes"
		remotes.Parent = ReplicatedStorage
	end
	local remote = remotes:FindFirstChild(A.Remote)
	if not remote then
		remote = Instance.new("RemoteFunction")
		remote.Name = A.Remote
		remote.Parent = remotes
	end
	assert(remote:IsA("RemoteFunction"), "Admin remote must be a RemoteFunction")
	remote.OnServerInvoke = handle

	local function mark(player: Player)
		if isAdmin(player) then
			player:SetAttribute(A.Attribute, true)
		end
	end
	Players.PlayerAdded:Connect(mark)
	for _, player in Players:GetPlayers() do
		mark(player)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		lastCall[player] = nil
		busy[player] = nil
	end)

	-- a joining player's queue is applied once their farm is loaded
	PlayerData.onReady(function(player: Player, _data: any)
		deliverQueue(player)
	end)

	if real then
		messaging = pcall(function()
			MessagingService:SubscribeAsync(A.Topic, function(message: any)
				local body = message.Data
				if type(body) ~= "table" then
					return
				elseif body.kind == "gift" and type(body.userId) == "number" then
					local target = Players:GetPlayerByUserId(body.userId)
					if target then
						task.spawn(deliverQueue, target)
					end
				elseif body.kind == "events" then
					applyEvents(body.record)
				end
			end)
		end)
		if not messaging then
			warn(
				PREFIX,
				"admin: MessagingService is not available, the queues and the polls carry the gifts and events"
			)
		end
	end

	-- the events in the store are read at start and then every EventPollSeconds (a message lost, or a server that was not here)
	-- and the queues of the players here are looked at now and then (a gift whose message was lost)
	task.spawn(function()
		local sinceQueues = 0
		while true do
			local record = s.readEvents()
			if record then
				applyEvents(record)
			end
			task.wait(A.EventPollSeconds)
			sinceQueues += A.EventPollSeconds
			if sinceQueues >= A.QueueCheckSeconds then
				sinceQueues = 0
				for _, player in Players:GetPlayers() do
					task.spawn(deliverQueue, player)
				end
			end
		end
	end)
	print(PREFIX, "admin ready (" .. (if real then "DataStore" else "in-memory") .. ")")
end

return Admin
