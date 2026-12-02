--!strict
-- The village Inn as the player meets it (rules shared/Village: `innRoom`, `innRest`). The Inn was a model with no job;
-- now it is the bed. A slime that has worked itself tired lies down on a bench for about seven minutes before it works
-- again, and the player who would rather not wait walks to the Inn's door and pays for the whole room at once.
-- The whole Inn is the prompt's own line of text, as the Forge's counter is: there is nothing to choose, only how many
-- are tired and what the night costs.
--
-- The door post lives in the plot's own folder, not in the village layer, which is thrown away and rebuilt whenever the
-- village's level moves on (the Forge's counter and the paddocks' gates stand there for the same reason).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Village = require(ReplicatedStorage.Shared.Village)
local PlayerData = require(script.Parent.PlayerData)
local Plots = require(script.Parent.Plots)

local H = Config.Harvest

local InnRest = {}

type Desk = {
	plot: number,
	post: BasePart,
	prompt: ProximityPrompt,
	level: number,
}
local desks: { Desk } = {}
local running = false

-- 1,234,567
local function money(amount: number): string
	local text = string.format("%d", math.floor(amount))
	local more = 1
	while more > 0 do
		text, more = string.gsub(text, "^(%-?%d+)(%d%d%d)", "%1,%2")
	end
	return text
end

-- What the door says now, and whether the player standing there can act on it (no farm: the plot has no owner loaded,
-- so the door says nothing at all).
local function sign(desk: Desk): (string, boolean)
	local owner = Plots.ownerOf(desk.plot)
	local farm = if owner then PlayerData.get(owner) else nil
	if not farm or desk.level < Config.VillagePlan.Inn[4] then
		return "", false -- (no owner loaded, or the Inn itself is not built yet)
	end
	local heads, coins = Village.innRoom(farm)
	if heads == 0 then
		return "Everyone is rested", false
	end
	local who = if heads == 1 then "1 slime" else `{heads} slimes`
	return `Rest {who} - {money(coins)}`, farm.coins >= coins
end

-- (a prompt the player cannot act on still reads: it says what the room costs, and pressing it does nothing, because
-- the rules refuse it)
local function refresh(desk: Desk)
	local text, canDo = sign(desk)
	desk.prompt.ActionText = text
	desk.prompt.Enabled = text ~= ""
	desk.prompt.HoldDuration = if canDo then 0.3 else 0
end

local function use(desk: Desk, player: Player)
	if Plots.ownerOf(desk.plot) ~= player then
		return
	end
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if not root or not root:IsA("BasePart") then
		return
	end
	if (root.Position - desk.post.Position).Magnitude > H.PromptRangeStuds + 6 then
		return
	end
	local rested, why, heads = false, nil :: string?, 0
	PlayerData.update(player, function(farm: any)
		rested, why, heads = Village.innRest(farm)
	end)
	if rested then
		PlayerData.markKeyMoment(player, "rested " .. heads .. " at the inn")
		print(Config.LogPrefix, "inn:", player.Name, "rested", heads)
	elseif why then
		print(Config.LogPrefix, "inn:", player.Name, "cannot rest:", why)
	end
	refresh(desk)
end

-- The Inn's door post into `parent`. The returned function tells it the village's level: below the Inn's own step there
-- is no Inn standing to knock at.
function InnRest.attach(parent: Instance, plot: number, frame: CFrame): (number) -> ()
	local c = Config.VillagePlan.Inn
	-- in front of the Inn's door: the building faces -Z in its own frame and its door is 6.6 studs off its middle line
	-- (server/VillageCivic's DOOR), so this is clear ground a step out from the porch
	local spot = frame * CFrame.new(c[1], 0, c[2]) * CFrame.Angles(0, math.rad(c[3]), 0) * CFrame.new(6.6, 0, -5)
	local post = Instance.new("Part")
	post.Name = "InnDoor"
	post.Size = Vector3.new(1, 5, 1)
	post.CFrame = spot * CFrame.new(0, 2.5, 0)
	post.Transparency = 1
	post.Anchored = true
	post.CanCollide = false
	post.CanQuery = false
	post.CanTouch = false
	post.Parent = parent
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "InnPrompt"
	prompt.ObjectText = "Inn"
	prompt.ActionText = ""
	prompt.Enabled = false
	prompt.MaxActivationDistance = H.PromptRangeStuds
	prompt.RequiresLineOfSight = false
	prompt.Parent = post
	local desk: Desk = { plot = plot, post = post, prompt = prompt, level = 0 }
	prompt.Triggered:Connect(function(player: Player)
		use(desk, player)
	end)
	table.insert(desks, desk)
	if not running then
		running = true
		task.spawn(function()
			while true do
				task.wait(Config.Pens.RefreshSeconds)
				for at = #desks, 1, -1 do
					if not desks[at].post.Parent then
						table.remove(desks, at)
					else
						refresh(desks[at])
					end
				end
			end
		end)
	end
	return function(level: number)
		desk.level = level
		refresh(desk)
	end
end

return InnRest
