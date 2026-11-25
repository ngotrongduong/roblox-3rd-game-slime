--!strict
-- The fight move library (Config.Moves): where a move puts the body at a moment of it, the kicks and dust it gives on
-- the way, and which move a fighter picks next. Pure, so Lune checks it; client/ZombieFight plays it.
local Config = if script then require(script.Parent.Config) else require("./Config")

local M = Config.Moves
local LIBRARY: { [string]: any } = M.Library :: any

local FightMoves = {}

local function eased(x: number, ease: string?): number
	if ease == "out" then
		return 1 - (1 - x) * (1 - x)
	elseif ease == "in" then
		return x * x
	elseif ease == "lin" then
		return x
	end
	return x * x * (3 - 2 * x)
end

local function value(key: any, field: string): number
	return key[field] or 0
end

-- The body's offset (forward, side, up in body heights) and turn (pitch, roll, yaw in turns) at `t` (clamped to 0..1).
function FightMoves.sample(name: string, t: number): (number, number, number, number, number, number)
	local move = LIBRARY[name]
	local keys = if move then move.keys else nil
	if not keys or t ~= t then
		return 0, 0, 0, 0, 0, 0
	end
	t = math.clamp(t, 0, 1)
	local index = 2
	while index < #keys and keys[index].t < t do
		index += 1
	end
	local a, b = keys[index - 1], keys[index]
	local x = eased(math.clamp((t - a.t) / math.max(b.t - a.t, 1e-6), 0, 1), b.ease)
	local function at(field: string): number
		local from = value(a, field)
		return from + (value(b, field) - from) * x
	end
	return at("f"), at("s"), at("u"), at("p"), at("r"), at("y")
end

-- The squash kicks summed, and whether dust is thrown, by the keys passed after `t0` up to `t1`.
function FightMoves.crossed(name: string, t0: number, t1: number): (number, boolean)
	local move = LIBRARY[name]
	local kick, dust = 0, false
	if not move then
		return kick, dust
	end
	for _, key in move.keys do
		if key.t > t0 and key.t <= t1 then
			kick += key.k or 0
			dust = dust or key.dust == true
		end
	end
	return kick, dust
end

-- How long a move takes: an attack (`hit`) so that its hit comes after `lead` seconds, the rest their own seconds
-- (`fallback` when they have none); times `slow`.
function FightMoves.seconds(name: string, lead: number, fallback: number, slow: number): number
	local move = LIBRARY[name]
	if not move then
		return fallback
	end
	if move.hit then
		return math.clamp(lead / move.hit, M.MinSeconds, M.MaxSeconds)
	end
	return (move.seconds or fallback) * slow
end

-- The next move out of `list` for a fighter (its `seed`, its blow number `count`), never `last` while there is another.
function FightMoves.pick(list: { string }, seed: number, count: number, last: string?): string
	local index = (seed + count) % #list + 1
	if list[index] == last and #list > 1 then
		index = index % #list + 1
	end
	return list[index]
end

return FightMoves
