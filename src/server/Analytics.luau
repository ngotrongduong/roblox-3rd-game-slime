--!strict
-- What players do, sent to Roblox's analytics for the owner's Creator Hub dashboards (docs/ANALYTICS.md): the coins earned
-- and spent by reason (Economy), how far new players get through the tutorial (Funnels: onboarding), and a few events of
-- the game (Custom: hatches by rarity, fights, Dungeon runs, feedback stars, where a player stood when they left). Roblox
-- records them only from a published game's server; a Studio play test prints them instead.
local AnalyticsService = game:GetService("AnalyticsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local AnalyticsMap = require(ReplicatedStorage.Shared.AnalyticsMap)
local Config = require(ReplicatedStorage.Shared.Config)
local FarmState = require(ReplicatedStorage.Shared.FarmState)
local Mutations = require(ReplicatedStorage.Shared.Mutations)

local A = Config.Analytics
local PREFIX = Config.LogPrefix
local STUDIO = RunService:IsStudio()

type Flow = { source: number, sink: number }
type Count = { name: string, labels: { string }, n: number }

local Analytics = {}
local flows: { [Player]: { [string]: Flow } } = {}
-- Frequent events (hatches, pack fights), counted and sent as one event a kind with the count as its value.
local counts: { [Player]: { [string]: Count } } = {}
local balances: { [Player]: number } = {}
local steps: { [Player]: string } = {}

-- One call to Roblox, never allowed to break the game.
local function send(what: string, fn: () -> ())
	if STUDIO then
		print(PREFIX, "analytics:", what)
		return
	end
	local ok, err = pcall(function(): any
		fn()
		return nil
	end)
	if not ok then
		warn(PREFIX, "analytics:", what, "failed:", err)
	end
end

-- A number put in a few wide bands, so the dashboard's filters stay short.
local function band(value: number, edges: { number }, unit: string): string
	local low = 0
	for _, edge in edges do
		if value < edge then
			return string.format("%d-%d%s", low, edge - 1, unit)
		end
		low = edge
	end
	return string.format("%d+%s", low, unit)
end

-- A save change moved the player's coins by `delta`, to `balance`, for `why`: summed until the next flush.
function Analytics.coins(player: Player, delta: number, balance: number, why: string)
	balances[player] = balance
	if delta == 0 then
		return
	end
	local byWhy = flows[player]
	if not byWhy then
		byWhy = {}
		flows[player] = byWhy
	end
	local flow = byWhy[why]
	if not flow then
		flow = { source = 0, sink = 0 }
		byWhy[why] = flow
	end
	if delta > 0 then
		flow.source += delta
	else
		flow.sink -= delta
	end
end

local function logFlow(
	player: Player,
	flowType: Enum.AnalyticsEconomyFlowType,
	total: number,
	balance: number,
	why: string
)
	local amount = math.floor(total + 0.5)
	if amount <= 0 then
		return
	end
	local kind = AnalyticsMap.kind(why)
	send(string.format("%s %s %d coins (%s), balance %d", flowType.Name, kind, amount, why, balance), function()
		AnalyticsService:LogEconomyEvent(player, flowType, A.Currency, amount, balance, kind, why)
	end)
end

-- A custom event: a count (value 1) or a value, with up to three labels to filter by.
function Analytics.event(player: Player, name: string, value: number?, labels: { string }?)
	local list = labels or {}
	local fields = AnalyticsMap.fields(list)
	send(string.format("%s %s %s", name, tostring(value or 1), table.concat(list, ", ")), function()
		AnalyticsService:LogCustomEvent(player, name, value or 1, fields)
	end)
end

-- A frequent event: counted, and sent with the next flush as one event with the count as its value.
function Analytics.count(player: Player, name: string, labels: { string })
	local byKey = counts[player]
	if not byKey then
		byKey = {}
		counts[player] = byKey
	end
	local key = name .. "|" .. table.concat(labels, "|")
	local entry = byKey[key]
	if entry then
		entry.n += 1
	else
		byKey[key] = { name = name, labels = labels, n = 1 }
	end
end

local function flush(player: Player)
	local byWhy = flows[player]
	flows[player] = nil
	if byWhy then
		local balance = math.floor((balances[player] or 0) + 0.5)
		for why, flow in byWhy do
			logFlow(player, Enum.AnalyticsEconomyFlowType.Source, flow.source, balance, why)
			logFlow(player, Enum.AnalyticsEconomyFlowType.Sink, flow.sink, balance, why)
		end
	end
	local byKey = counts[player]
	counts[player] = nil
	if byKey then
		for _, entry in byKey do
			Analytics.event(player, entry.name, entry.n, entry.labels)
		end
	end
end

-- The player's tutorial step (server/Guide, every look): a new step is the next stage of the onboarding funnel.
function Analytics.tutorial(player: Player, step: string)
	local last = steps[player]
	if last == step then
		return
	end
	steps[player] = step
	-- (a player who finished it before this visit has nothing new to tell)
	if last == nil and step == AnalyticsMap.Done then
		return
	end
	local index, name = AnalyticsMap.tutorialStep(step)
	if index and name then
		send("tutorial " .. name, function()
			AnalyticsService:LogOnboardingFunnelStepEvent(player, index, name)
		end)
	end
end

-- The player skipped the tutorial at `step`: told as its own event, and not as a finished funnel.
function Analytics.skipped(player: Player, step: string)
	steps[player] = AnalyticsMap.Done
	Analytics.event(player, "TutorialSkipped", 1, { "Step - " .. step })
end

-- An egg hatched (server/Village): which rarity came out, counted.
function Analytics.hatched(player: Player, farm: any, slimeId: string?, away: boolean)
	local slime = if farm and slimeId then FarmState.findSlime(farm, slimeId) else nil
	if not slime then
		return
	end
	Analytics.count(player, "SlimeHatched", {
		"Rarity - " .. Mutations.rarity(slime.appearanceMutation),
		if away then "While away" else "In game",
	})
end

-- The player leaves (server/PlayerData, after the systems' last writes): their coin flows go now, and where they stood.
function Analytics.leave(player: Player, farm: any)
	flush(player)
	if farm then
		Analytics.event(player, "LeftGame", FarmState.villageLevel(farm.areas), {
			"Tutorial - " .. tostring(farm.guide.step),
			"Played - " .. band(farm.lifetime.secsPlayed / 3600, { 1, 3, 10, 30 }, "h"),
			"Slimes - " .. band(#farm.slimes, { 6, 16, 41 }, ""),
		})
	end
	balances[player], steps[player] = nil, nil
end

function Analytics.start()
	task.spawn(function()
		while true do
			task.wait(A.FlushSeconds)
			for _, player in Players:GetPlayers() do
				flush(player)
			end
			-- (what is left belongs to players who left without a leave: dropped)
			for _, list in { flows, counts, balances, steps } :: { any } do
				for player in list do
					if player.Parent ~= Players then
						list[player] = nil
					end
				end
			end
		end
	end)
end

return Analytics
