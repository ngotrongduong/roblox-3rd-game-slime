--!strict
-- The village Forge as the player meets it (Config.Harvest.Tools; rules shared/Harvest; the owner, 2026-12-02: "Lò rèn
-- bán cuốc"). A counter stands at the Forge's door with a ProximityPrompt: the plot's owner buys the next pickaxe there
-- with coins and the material of the era just finished, and from then on may break that tier's nodes out in the world.
-- The whole shop is the prompt's own line of text - there is nothing to choose, only the next pickaxe up.
--
-- The counter lives in the plot's own folder, not in the village layer, which is thrown away and rebuilt whenever the
-- village's level moves on (the paddocks' gates stand there for the same reason: server/Pens).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local HarvestRules = require(ReplicatedStorage.Shared.Harvest)
local PlayerData = require(script.Parent.PlayerData)
local Plots = require(script.Parent.Plots)

local H = Config.Harvest

local ForgeShop = {}

type Shop = {
	plot: number,
	post: BasePart,
	prompt: ProximityPrompt,
	level: number,
}
local shops: { Shop } = {}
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

-- What the counter says now, and whether the player standing there can act on it (no farm: the plot has no owner
-- loaded, so the counter says nothing at all).
local function sign(shop: Shop): (string, boolean)
	local owner = Plots.ownerOf(shop.plot)
	local farm = if owner then PlayerData.get(owner) else nil
	if not farm or shop.level < Config.VillagePlan.Forge[4] then
		return "", false -- (no owner loaded, or the Forge itself is not built yet)
	end
	local def = H.Tools[farm.pickaxes + 1]
	if not def then
		return "Every pickaxe bought", false
	end
	-- the pickaxe is sold at the village level of the tier it digs: the one above the ones already in hand
	local need = HarvestRules.openLevel(farm.pickaxes + 2)
	if shop.level < need then
		return `{def.name} - needs village level {need}`, false
	end
	local kind = (Config.Dungeon.Materials :: any)[def.item]
	local material = if kind then kind.name else def.item
	local can = farm.coins >= def.coins and (farm.materials[def.item] or 0) >= def.count
	return `Buy {def.name} - {money(def.coins)} and {def.count} {material}`, can
end

-- (a prompt the player cannot act on still reads: it says what the next pickaxe costs, and pressing it does nothing,
-- because the rules refuse it)
local function refresh(shop: Shop)
	local text, canDo = sign(shop)
	shop.prompt.ActionText = text
	shop.prompt.Enabled = text ~= ""
	shop.prompt.HoldDuration = if canDo then 0.3 else 0
end

local function use(shop: Shop, player: Player)
	if Plots.ownerOf(shop.plot) ~= player then
		return
	end
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if not root or not root:IsA("BasePart") then
		return
	end
	if (root.Position - shop.post.Position).Magnitude > H.PromptRangeStuds + 6 then
		return
	end
	local bought, why, name = false, nil :: string?, ""
	PlayerData.update(player, function(farm: any)
		local def = H.Tools[farm.pickaxes + 1]
		name = if def then def.name else "a pickaxe"
		bought, why = HarvestRules.buyPick(farm)
	end)
	if bought then
		PlayerData.markKeyMoment(player, "bought " .. name)
		print(Config.LogPrefix, "forge:", player.Name, "bought", name)
	elseif why then
		print(Config.LogPrefix, "forge:", player.Name, "cannot buy", name, ":", why)
	end
	refresh(shop)
end

-- The Forge's counter into `parent`. The returned function tells it the village's level: below the Forge's own step
-- there is nothing standing to buy from, and below a pickaxe's level the counter only says what it waits for.
function ForgeShop.attach(parent: Instance, plot: number, frame: CFrame): (number) -> ()
	local c = Config.VillagePlan.Forge
	-- the counter in front of the Forge's door: the building faces -Z in its own frame and its door is on its middle
	-- line, with a flower pot 9 studs either side (server/VillageCivic), so 5 studs out is clear ground to walk up to
	local spot = frame * CFrame.new(c[1], 0, c[2]) * CFrame.Angles(0, math.rad(c[3]), 0) * CFrame.new(0, 0, -5)
	local post = Instance.new("Part")
	post.Name = "ForgeCounter"
	post.Size = Vector3.new(1, 5, 1)
	post.CFrame = spot * CFrame.new(0, 2.5, 0)
	post.Transparency = 1
	post.Anchored = true
	post.CanCollide = false
	post.CanQuery = false
	post.CanTouch = false
	post.Parent = parent
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "ForgePrompt"
	prompt.ObjectText = "Forge"
	prompt.ActionText = ""
	prompt.Enabled = false
	prompt.MaxActivationDistance = H.PromptRangeStuds
	prompt.RequiresLineOfSight = false
	prompt.Parent = post
	local shop: Shop = { plot = plot, post = post, prompt = prompt, level = 0 }
	prompt.Triggered:Connect(function(player: Player)
		use(shop, player)
	end)
	table.insert(shops, shop)
	if not running then
		running = true
		task.spawn(function()
			while true do
				task.wait(Config.Pens.RefreshSeconds)
				for at = #shops, 1, -1 do
					if not shops[at].post.Parent then
						table.remove(shops, at)
					else
						refresh(shops[at])
					end
				end
			end
		end)
	end
	return function(level: number)
		shop.level = level
		refresh(shop)
	end
end

return ForgeShop
