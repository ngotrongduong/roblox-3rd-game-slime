--!strict
-- The Market's two highscore boards: "Most Slimes Hatched" and "Most Mutations Found" (Config.Highscores.Boards; the owner,
-- 2026-12-01). The same road as the Top Slimes board (server/Leaderboard): the server reads each player's farm, sends a score to
-- an OrderedDataStore when it grew (at most once a minute a player, and when they leave), reads the top every minute and merges
-- this server's players in with their live scores. A Studio play test keeps it in memory (LeaderboardStore.memory).
-- Published: ReplicatedStorage.<board Folder> with attributes Title, Count and Row1..RowN, each "player<TAB>score" in board
-- order (Highscores.decodeRow); ui-dev draws them.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Board = require(ReplicatedStorage.Shared.Highscores)
local Names = require(ReplicatedStorage.Shared.Leaderboard)
local LeaderboardStore = require(script.Parent.LeaderboardStore)
local PlayerData = require(script.Parent.PlayerData)

local PREFIX = Config.LogPrefix
local H = Config.Highscores
local ROWS = Config.Leaderboard.Rows

type Entry = Board.Entry
type Tracked = { sent: number, sentAt: number? }

local Highscores = {}
local pending = 0

local function nameOf(player: Player): string
	return Names.cleanName(player.DisplayName, Names.cleanName(player.Name, Config.Leaderboard.FallbackPlayer))
end

-- One board: its store pair, what is stored, what is published, who was sent what.
local function runBoard(spec: typeof(H.Boards[1]))
	local scores: any, names: any = nil, nil
	local real = false
	local memoryOnly = (RunService:IsStudio() and not Config.Leaderboard.StudioUsesRealStore) or game.PlaceId == 0
	if not memoryOnly then
		real = pcall(function()
			scores = DataStoreService:GetOrderedDataStore(spec.ScoreStore)
			names = DataStoreService:GetDataStore(spec.NameStore)
		end)
	end
	if not real then
		scores, names = LeaderboardStore.memory()
	end

	local folder = ReplicatedStorage:FindFirstChild(spec.Folder)
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = spec.Folder
		folder.Parent = ReplicatedStorage
	end
	folder:SetAttribute("Title", spec.Title)
	folder:SetAttribute("Count", 0)

	local tracked: { [Player]: Tracked } = {}
	local stored: { Entry } = {}
	local published = ""
	local cache: { [number]: { score: number, player: string } } = {}

	local function scoreOf(farm: any): number
		return Board.score(farm, spec.id)
	end

	local function liveEntries(): { Entry }
		local entries: { Entry } = {}
		for _, player in Players:GetPlayers() do
			local farm = PlayerData.get(player)
			if farm then
				table.insert(entries, { userId = player.UserId, player = nameOf(player), score = scoreOf(farm) })
			end
		end
		return entries
	end

	local function publish()
		local rows = Board.merge(stored, liveEntries(), ROWS)
		local texts: { string } = {}
		for _, row in rows do
			table.insert(texts, Board.encodeRow(row))
		end
		local signature = table.concat(texts, "\n")
		if signature == published then
			return
		end
		published = signature
		folder:SetAttribute("Count", #texts)
		for index = 1, ROWS do
			folder:SetAttribute("Row" .. index, texts[index])
		end
		local top = rows[1]
		print(
			PREFIX,
			"highscores:",
			spec.id,
			#rows,
			"rows",
			if top then string.format("(first: %s, %d)", top.player, top.score) else "(empty)"
		)
	end

	-- Sends a score if it beats the stored one (the transform decides afresh each time and never yields).
	local function submit(entry: Entry): (boolean, boolean)
		local improved = false
		local ok, err = pcall(function()
			scores:UpdateAsync(tostring(entry.userId), function(old: any): ...any
				improved = false
				if type(old) == "number" and old >= entry.score then
					return nil
				end
				improved = true
				return entry.score
			end)
		end)
		if not ok then
			warn(PREFIX, "highscores:", spec.id, "could not send", entry.userId, err)
			return false, true
		end
		if improved then
			pcall(function()
				names:SetAsync(tostring(entry.userId), { p = entry.player, l = entry.score }, { entry.userId })
			end)
			print(PREFIX, "highscores:", spec.id, entry.player, "now", entry.score)
		end
		return improved, false
	end

	local function top(): { Entry }?
		local ok, page = pcall(function(): any
			return scores:GetSortedAsync(false, ROWS):GetCurrentPage()
		end)
		if not ok then
			warn(PREFIX, "highscores:", spec.id, "could not read the top:", page)
			return nil
		end
		local entries: { Entry } = {}
		for _, item in page :: { any } do
			local userId = tonumber(item.key)
			if userId == nil or type(item.value) ~= "number" then
				continue
			end
			local known = cache[userId]
			if known == nil or known.score ~= item.value then
				local read, record = pcall(function(): any
					return names:GetAsync(tostring(userId))
				end)
				if read and type(record) == "table" then
					known =
						{ score = item.value, player = Names.cleanName(record.p, Config.Leaderboard.FallbackPlayer) }
					cache[userId] = known
				end
			end
			table.insert(entries, {
				userId = userId,
				player = if known then known.player else Config.Leaderboard.FallbackPlayer,
				score = item.value,
			})
		end
		return entries
	end

	local function sendDue(player: Player, leaving: boolean, data: any?)
		local farm = data or PlayerData.get(player)
		if not farm then
			return
		end
		local t = tracked[player]
		if not t then
			t = { sent = 0, sentAt = nil }
			tracked[player] = t
		end
		local score = scoreOf(farm)
		if not Board.writeDue(t.sent, t.sentAt, score, os.time(), leaving) then
			return
		end
		local before = t.sent
		t.sent, t.sentAt = score, os.time()
		local entry: Entry = { userId = player.UserId, player = nameOf(player), score = score }
		pending += 1
		task.spawn(function()
			local improved, failed = submit(entry)
			if improved then
				stored = Board.merge(stored, { entry }, ROWS)
				publish()
			elseif failed and tracked[player] == t then
				-- (a failed send is tried again at the next check)
				t.sent = before
			end
			pending -= 1
		end)
	end

	PlayerData.onLeaving(function(player: Player, data: any)
		sendDue(player, true, data)
		tracked[player] = nil
	end)
	task.spawn(function()
		while true do
			publish()
			task.wait(H.LiveSeconds)
		end
	end)
	task.spawn(function()
		while true do
			task.wait(H.WriteCheckSeconds)
			for _, player in Players:GetPlayers() do
				sendDue(player, false)
			end
		end
	end)
	task.spawn(function()
		while true do
			local list = top()
			if list then
				stored = list
				publish()
			end
			task.wait(H.ReadSeconds)
		end
	end)
	print(PREFIX, "highscores:", spec.id, "ready (" .. (if real then "DataStore" else "in-memory") .. ")")
end

function Highscores.start()
	for _, spec in H.Boards do
		runBoard(spec)
	end
	game:BindToClose(function()
		-- (PlayerData's own shutdown runs the leaving callbacks, which send; give them a moment to begin)
		task.wait(0.5)
		local waited = 0.5
		while pending > 0 and waited < H.ShutdownSeconds do
			task.wait(0.2)
			waited += 0.2
		end
	end)
end

return Highscores
