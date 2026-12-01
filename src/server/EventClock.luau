--!strict
-- Keeps the server-wide event state current for the clients: ReplicatedStorage attribute RainbowUntil = the server time
-- Rainbow Hour ends while it runs, 0 otherwise; FastHatchUntil the same for Fast Hatch, the event only the owner's admin panel
-- starts (the client counts down with workspace:GetServerTimeNow()).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Events = require(ReplicatedStorage.Shared.Events)

local EventClock = {}

-- Publishes one event's end time when it changed, with a line for its start and end.
local function track(attribute: string, name: string, current: (number) -> (boolean, number?)): () -> ()
	local last = 0
	ReplicatedStorage:SetAttribute(attribute, 0)
	return function()
		local active, endsAt = current(os.time())
		local value = if active and endsAt then endsAt else 0
		if value ~= last then
			if last == 0 then
				print(Config.LogPrefix, "events: " .. name .. " started (until " .. value .. ")")
			elseif value == 0 then
				print(Config.LogPrefix, "events: " .. name .. " ended")
			end
			last = value
			ReplicatedStorage:SetAttribute(attribute, value)
		end
	end
end

function EventClock.start()
	local rainbow = track("RainbowUntil", "Rainbow Hour", Events.rainbow :: any)
	local fast = track("FastHatchUntil", "Fast Hatch", Events.fastHatch)
	task.spawn(function()
		while true do
			rainbow()
			fast()
			task.wait(1)
		end
	end)
end

return EventClock
