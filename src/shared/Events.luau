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

-- Fast Hatch has no clock: only the owner's admin panel starts it (module state like forceRainbow, set by server/Admin).
local fastUntil = 0

function Events.forceFastHatch(untilTime: number)
	fastUntil = untilTime
end

-- (active, endsAt): whether Fast Hatch runs at `now`.
function Events.fastHatch(now: number): (boolean, number?)
	if now < fastUntil then
		return true, fastUntil
	end
	return false, nil
end

-- The events the admin started, as the stores keep them: { rainbow = end time, fastHatch = end time } (0 or absent: none).
-- The one place a record is read into the running state, so a message and a poll do the same thing. A field the record does
-- not have leaves that event as it is (Studio's debug menu may be running a Rainbow Hour of its own).
function Events.applyAdmin(record: any)
	if type(record) ~= "table" then
		return
	end
	if type(record.rainbow) == "number" then
		Events.forceRainbow(record.rainbow)
	end
	if type(record.fastHatch) == "number" then
		Events.forceFastHatch(record.fastHatch)
	end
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
