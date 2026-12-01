--!strict
-- The Welcome Back gift (docs/EVENTS.md row 3): a farm that was away MinDays or more finds a gift box at its next join, a
-- bigger one after BigDays. The box waits in farm.welcomeBack (the days away) until claimed, across rejoins, and pays through
-- shared/Rewards like every other reward. The server calls offer at join (before the offline catch-up moves lastSimulatedAt).
local Config = if script then require(script.Parent.Config) else require("./Config")
local FarmState = if script then require(script.Parent.FarmState) else require("./FarmState")
local Rewards = if script then require(script.Parent.Rewards) else require("./Rewards")

type Farm = typeof(FarmState.newFarm(0))

local W = Config.Events.WelcomeBack
local DAY = 86400

local WelcomeBack = {}

-- 1 for the small box, 2 for the big one.
local function tier(days: number): number
	return if days >= W.BigDays then 2 else 1
end

-- The reward a box of `days` away holds, in the shape shared/Rewards pays.
function WelcomeBack.spec(days: number): any
	return { coins = W.Coins, luck = W.LuckMinutes, items = if tier(days) == 2 then W.BigItems else W.Items }
end

-- Puts a gift on the farm when it was away (seconds) long enough; a box still unclaimed is replaced only by a bigger one.
-- Returns the days away when a gift was put, nil otherwise.
function WelcomeBack.offer(farm: Farm, awaySeconds: number): number?
	local days = math.floor(awaySeconds / DAY)
	if days < W.MinDays then
		return nil
	end
	local waiting = farm.welcomeBack
	if waiting and tier(waiting.days) >= tier(days) then
		return nil
	end
	farm.welcomeBack = { days = days }
	return days
end

-- Pays the waiting box once and clears it. (ok, reason?, coins?): "NONE" when there is nothing to claim.
function WelcomeBack.claim(farm: Farm, now: number): (boolean, string?, number?)
	local waiting = farm.welcomeBack
	if not waiting then
		return false, "NONE", nil
	end
	local _, coins = Rewards.pay(farm, Rewards.grant(WelcomeBack.spec(waiting.days), farm), now)
	farm.welcomeBack = nil
	return true, nil, coins
end

-- What the client draws: { days, big, grant = { coins, luck, items } } (the coins as they will be paid), nil for no box.
function WelcomeBack.view(farm: Farm, now: number): any
	local waiting = farm.welcomeBack
	if not waiting then
		return nil
	end
	return {
		days = waiting.days,
		big = tier(waiting.days) == 2,
		grant = Rewards.shown(WelcomeBack.spec(waiting.days), farm, now),
	}
end

return WelcomeBack
