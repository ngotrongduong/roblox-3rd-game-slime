--!strict
-- Keeps the server-wide event state current for the clients: ReplicatedStorage attribute RainbowUntil = the server time
-- Rainbow Hour ends while it runs, 0 otherwise (the client counts down with workspace:GetServerTimeNow()).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Events = require(ReplicatedStorage.Shared.Events)

local EventClock = {}

function EventClock.start()
	local until0 = 0
	task.spawn(function()
		while true do
			local active, endsAt = Events.rainbow(os.time())
			local value = if active and endsAt then endsAt else 0
			if value ~= until0 then
				if until0 == 0 then
					print(Config.LogPrefix, "events: Rainbow Hour started (until " .. value .. ")")
				elseif value == 0 then
					print(Config.LogPrefix, "events: Rainbow Hour ended")
				end
				until0 = value
				ReplicatedStorage:SetAttribute("RainbowUntil", value)
			end
			task.wait(1)
		end
	end)
	ReplicatedStorage:SetAttribute("RainbowUntil", 0)
end

return EventClock
