--!strict
-- The players' own words about the game (docs/ANALYTICS.md): the feedback card (client/UiFeedback) sends stars, a topic
-- and a short line through the Feedback remote; they are checked (shared/Feedback), the line is filtered by Roblox, and the
-- message is kept, without a name or user id, under the day's key of the Feedback store, where the owner reads them
-- (tools/read_feedback.luau). The stars also go to the analytics. The card opens by itself once (player attribute
-- FeedbackAsk) after Config.Feedback.AskAfterSeconds of play.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")

local Config = require(ReplicatedStorage.Shared.Config)
local FeedbackRules = require(ReplicatedStorage.Shared.Feedback)
local Analytics = require(script.Parent.Analytics)
local PlayerData = require(script.Parent.PlayerData)

local F = Config.Feedback
local PREFIX = Config.LogPrefix

local Feedback = {}
-- (nil in a Studio play test unless Save.StudioUsesRealStore: test messages are only printed)
local store: DataStore? = nil

-- The line as Roblox lets everyone read it, or nil when the filter could not be reached.
local function filtered(player: Player, text: string): string?
	if text == "" then
		return ""
	end
	local ok, result = pcall(function(): string
		local filter = TextService:FilterStringAsync(text, player.UserId, Enum.TextFilterContext.PublicChat)
		return filter:GetNonChatStringForBroadcastAsync()
	end)
	return if ok then result else nil
end

local function keep(entry: { [string]: any })
	local s = store
	if not s then
		print(PREFIX, "feedback (not kept, Studio):", entry.r, "stars,", entry.c, "-", entry.m)
		return
	end
	local ok, err = pcall(function()
		s:UpdateAsync(FeedbackRules.dayKey(entry.t), function(old: any): any
			local list = if type(old) == "table" then old else {}
			if #list >= F.DayCap then
				return nil
			end
			table.insert(list, entry)
			return list
		end)
	end)
	if not ok then
		warn(PREFIX, "feedback: could not keep a message:", err)
	end
end

local function send(player: Player, data: any): { ok: boolean, reason: string? }
	local farm = PlayerData.get(player)
	if not farm then
		return { ok = false, reason = "NOT_READY" }
	end
	local now = os.time()
	local message, why = FeedbackRules.check(data, farm.feedbackAt, now)
	if not message then
		return { ok = false, reason = why }
	end
	-- (marked first: a second tap while the filter answers is refused)
	PlayerData.update(player, function(live: any)
		live.feedbackAt = now
		live.feedbackAsked = true
	end)
	player:SetAttribute("FeedbackAsk", false)
	-- (the stars and the topic are kept; a line Roblox could not check is not)
	local text: string = filtered(player, message.text) or ""
	keep(FeedbackRules.entry(message, text, farm, now, game.PlaceVersion))
	Analytics.event(player, "Feedback", message.rating, { "Stars - " .. message.rating, "Topic - " .. message.topic })
	print(PREFIX, "feedback:", player.Name, "sent", message.rating, "stars,", message.topic)
	return { ok = true }
end

local function request(player: Player, data: any): { ok: boolean, reason: string? }
	if not PlayerData.isReady(player) then
		return { ok = false, reason = "NOT_READY" }
	end
	if type(data) ~= "table" then
		return { ok = false, reason = "BAD_REQUEST" }
	end
	if data.action == "Send" then
		return send(player, data)
	elseif data.action == "Asked" then
		-- the card opened by itself: it does not again
		local farm = PlayerData.get(player)
		if farm and farm.feedbackAsked ~= true then
			PlayerData.update(player, function(live: any)
				live.feedbackAsked = true
			end)
		end
		player:SetAttribute("FeedbackAsk", false)
		return { ok = true }
	end
	return { ok = false, reason = "BAD_REQUEST" }
end

function Feedback.start()
	if not RunService:IsStudio() or Config.Save.StudioUsesRealStore then
		local ok, result = pcall(function(): DataStore
			return DataStoreService:GetDataStore(F.StoreName)
		end)
		if ok then
			store = result
		else
			warn(PREFIX, "feedback: no store, messages are only printed:", result)
		end
	end
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	if not remotes then
		remotes = Instance.new("Folder")
		remotes.Name = "Remotes"
		remotes.Parent = ReplicatedStorage
	end
	local remote = remotes:FindFirstChild("Feedback")
	if not remote then
		remote = Instance.new("RemoteFunction")
		remote.Name = "Feedback"
		remote.Parent = remotes
	end
	assert(remote:IsA("RemoteFunction"), "Feedback remote must be a RemoteFunction")
	-- (one request at a time a player: the filter yields, a burst waits its turn or is refused)
	local busy: { [Player]: boolean } = {}
	remote.OnServerInvoke = function(player: Player, data: any)
		if busy[player] then
			return { ok = false, reason = "RATE_LIMIT" }
		end
		busy[player] = true
		local ok, answer = pcall(request, player, data)
		busy[player] = nil
		if not ok then
			warn(PREFIX, "feedback: request failed:", answer)
			return { ok = false, reason = "SERVER_ERROR" }
		end
		return answer :: any
	end
	-- Whether each player is due to be asked, now and then.
	task.spawn(function()
		while true do
			task.wait(F.CheckSeconds)
			for _, player in Players:GetPlayers() do
				local farm = PlayerData.get(player)
				if farm and FeedbackRules.due(farm) and player:GetAttribute("FeedbackAsk") ~= true then
					player:SetAttribute("FeedbackAsk", true)
				end
			end
		end
	end)
end

return Feedback
