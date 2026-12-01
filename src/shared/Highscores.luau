--!strict
-- The Market's two highscore boards, the plain part: a farm's two numbers, how the top is merged and ranked, and how a row
-- travels to the clients. Same road as shared/Leaderboard (the Top Slimes board); the server reads the farms and the stores.
local Config = if script then require(script.Parent.Config) else require("./Config")
local FarmState = if script then require(script.Parent.FarmState) else require("./FarmState")
local Hatching = if script then require(script.Parent.Hatching) else require("./Hatching")

type Farm = typeof(FarmState.newFarm(0))

-- One line of a board: whose, the name and the score.
export type Entry = { userId: number, player: string, score: number }

local Highscores = {}

-- Slimes hatched: every hatch the Index counted, without the starter slimes (they are in the Index as hatched, but nobody
-- hatched them: the Goals subtract them the same way).
function Highscores.hatched(farm: Farm): number
	return math.max(0, Hatching.totalHatched(farm.discoveries) - Config.Farm.StarterCount)
end

-- Mutations found: the dual and secret kinds in the Index (base colours and materials are not mutations).
function Highscores.mutations(farm: Farm): number
	local count = 0
	for _, bucket in { farm.discoveries.dual, farm.discoveries.secret } do
		for _ in bucket do
			count += 1
		end
	end
	return count
end

-- The farm's score on a board (Config.Highscores.Boards[].id).
function Highscores.score(farm: Farm, id: string): number
	return if id == "hatched" then Highscores.hatched(farm) else Highscores.mutations(farm)
end

local function above(a: Entry, b: Entry): boolean
	if a.score ~= b.score then
		return a.score > b.score
	end
	return a.userId < b.userId
end

-- The stored top and the players here with their live scores, one line a player (the higher score), ranked, `count` lines.
-- Scores only grow, so a stored one is never lost when the live one is lower (a farm not loaded yet counts for nothing).
function Highscores.merge(stored: { Entry }, live: { Entry }, count: number): { Entry }
	local byUser: { [number]: Entry } = {}
	for _, list in { stored, live } do
		for _, entry in list do
			local known = byUser[entry.userId]
			if known == nil or entry.score > known.score or (entry.score == known.score and list == live) then
				byUser[entry.userId] = entry
			end
		end
	end
	local all: { Entry } = {}
	for _, entry in byUser do
		if entry.score > 0 then
			table.insert(all, entry)
		end
	end
	table.sort(all, above)
	for i = #all, count + 1, -1 do
		all[i] = nil
	end
	return all
end

-- Whether a score should be sent now: it grew past the last one sent, and that send was WriteGapSeconds ago (or they leave).
function Highscores.writeDue(sent: number, sentAt: number?, score: number, now: number, leaving: boolean): boolean
	if score <= sent then
		return false
	end
	return leaving or sentAt == nil or now - sentAt >= Config.Highscores.WriteGapSeconds
end

function Highscores.encodeRow(entry: Entry): string
	return entry.player .. "\t" .. tostring(entry.score)
end

-- player and score of a published line; both nil when the text is not one.
function Highscores.decodeRow(text: any): (string?, number?)
	if type(text) ~= "string" then
		return nil, nil
	end
	local player, score = string.match(text, "^([^\t]*)\t(%d+)$")
	if player == nil or score == nil then
		return nil, nil
	end
	return player, tonumber(score)
end

return Highscores
