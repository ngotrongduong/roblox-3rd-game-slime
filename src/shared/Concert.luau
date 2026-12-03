--!strict
-- The bandstand's concert (the owner, 2026-12-03: one slime performs, the free ones cheer like the keenest crowd, ten at
-- most; Config.Concert). Pure: the show's clock, which act of the show a moment is in, and the face each one wears then. The
-- server publishes the clock (server/EventClock: ReplicatedStorage ConcertStart / ConcertEnd); Brain sends the slimes;
-- the clients play the show from the same numbers (SlimeMotion's perform / cheer, client/ConcertStage), so every screen
-- is in step.
local Config = if script then require(script.Parent.Config) else require("./Config")

local C = Config.Concert

local Concert = {}

-- Studio's debug menu starts a show by hand (module state, set only by the server's debug action).
local forcedStart = -math.huge

function Concert.force(startAt: number)
	forcedStart = startAt
end

-- Whether a show runs at `now` (server seconds), how far into it, and when it ends.
function Concert.clock(now: number): (boolean, number, number)
	if now >= forcedStart and now < forcedStart + C.ShowSeconds then
		return true, now - forcedStart, forcedStart + C.ShowSeconds
	end
	local into = (now - C.Offset) % C.CycleSeconds
	return into < C.ShowSeconds, into, now - into + C.ShowSeconds
end

-- Seconds a beat lasts.
function Concert.beatSeconds(): number
	return 60 / C.Bpm
end

-- The act at `t` seconds into the show ("intro", one of Config.Concert.Acts, "finale", "bow"), the beat counted from the
-- act's start, and the share of that beat gone (0..1).
function Concert.moment(t: number): (string, number, number)
	local beat = Concert.beatSeconds()
	local act, from
	if t < C.IntroSeconds then
		act, from = "intro", 0
	elseif t >= C.ShowSeconds - C.BowSeconds then
		act, from = "bow", C.ShowSeconds - C.BowSeconds
	elseif t >= C.ShowSeconds - C.BowSeconds - C.FinaleSeconds then
		act, from = "finale", C.ShowSeconds - C.BowSeconds - C.FinaleSeconds
	else
		local phrase = C.PhraseBeats * beat
		local index = math.floor((t - C.IntroSeconds) / phrase)
		act, from = C.Acts[index % #C.Acts + 1], C.IntroSeconds + index * phrase
	end
	local into = (t - from) / beat
	return act, math.floor(into), into - math.floor(into)
end

-- The face of the performer (`slot` 0) or of crowd place `slot` at `t` seconds into the show.
function Concert.face(slot: number, t: number): string
	local act, beat = Concert.moment(t)
	local faces = ((if slot == 0 then C.Faces.stage else C.Faces.crowd) :: any)[act] :: { string }
	if act == "call" then
		-- (the first half of every 8 beats the performer calls, the second the crowd answers)
		return faces[if beat % 8 >= 4 then 2 else 1]
	end
	if slot == 0 then
		-- (the performer's faces take turns every 4 beats)
		return faces[(beat // 4) % #faces + 1]
	end
	return faces[slot % #faces + 1]
end

return Concert
