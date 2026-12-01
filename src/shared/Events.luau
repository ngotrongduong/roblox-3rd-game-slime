--!strict
-- Rainbow Hour (docs/EVENTS.md row 1): twice a day, by the UTC clock, luck is doubled (Config.Events.RainbowHour). Pure; the
-- server publishes it (server/EventClock) and Luck.multiplier applies it.
local Config = if script then require(script.Parent.Config) else require("./Config")

local DAY = 86400

local Events = {}

-- Studio's debug menu forces a window by hand (module state, set only by the server's debug action).
local forcedUntil = 0

function Events.forceRainbow(untilTime: number)
	forcedUntil = untilTime
end

-- (active, endsAt, nextAt): whether Rainbow Hour runs at `now`, when it ends (nil when not), and when the next one starts.
function Events.rainbow(now: number): (boolean, number?, number)
	local R = Config.Events.RainbowHour
	local day = math.floor(now / DAY)
	local endsAt: number? = if now < forcedUntil then forcedUntil else nil
	local nextAt = math.huge
	for offset = -1, 1 do
		for _, hour in R.StartHoursUtc do
			local start = (day + offset) * DAY + hour * 3600
			if start <= now and now < start + R.Seconds then
				endsAt = math.max(endsAt or 0, start + R.Seconds)
			elseif start > now then
				nextAt = math.min(nextAt, start)
			end
		end
	end
	return endsAt ~= nil, endsAt, nextAt
end

return Events
