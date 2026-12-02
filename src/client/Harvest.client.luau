--!strict
-- What a player hears and sees while they break a harvest node (Config.Harvest; the server stands the nodes, decides
-- and pays: server/Harvest). The axe lands once a SwingSeconds for as long as the prompt is held, so the hold reads as
-- chopping rather than waiting, and when the node gives way the dust bursts where it stood and a toast says what was
-- taken. Only this client's sound and picture; nothing here is asked of the server.
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

local Config = require(ReplicatedStorage.Shared.Config)
local VfxLib = require(ReplicatedStorage.Shared.VfxLib)
local SoundKit = require(script.Parent.SoundKit)
local UiKit = require(script.Parent.UiKit)

local H = Config.Harvest
local PROMPT = "HarvestPrompt"
local player = Players.LocalPlayer
local swinging: thread? = nil
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local harvest = remotes:WaitForChild(H.Remote) :: RemoteEvent

-- The harvest tool is a real Tool, so Roblox would draw a backpack hotbar for it. Nothing else in the game is ever
-- held, and the HUD keeps its middle empty (the owner's rule), so the hotbar is turned off for good.
pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
end)

-- The tier that gives this material, or nil (a holder the server has not named yet).
local function tierOf(item: any): any
	for _, tier in H.Tiers do
		if tier.item == item then
			return tier
		end
	end
	return nil
end

-- The colour a node's dust and chips wear: its own tier's.
local function colourOf(tier: any): Color3
	local c = if tier then tier.burstColour else { 200, 200, 200 }
	return Color3.fromRGB(c[1], c[2], c[3])
end

-- Where the blade lands on this node: up its own height (never higher than a trunk is chopped) and out towards the
-- player, from the foot of its post (Config.Harvest.Hit).
local function contact(post: BasePart, tier: any): Vector3
	local foot = post.Position - Vector3.new(0, post.Size.Y * 0.5, 0)
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local toward = Vector3.zero
	if root and root:IsA("BasePart") then
		local out = root.Position - foot
		out = Vector3.new(out.X, 0, out.Z)
		if out.Magnitude > 0.5 then
			toward = out.Unit * H.Hit.ReachStuds
		end
	end
	return foot + Vector3.new(0, math.min(tier.height * H.Hit.HeightShare, H.Hit.HeightStuds), 0) + toward
end

local function stopSwings()
	local running = swinging
	swinging = nil
	if running then
		task.cancel(running)
	end
end

ProximityPromptService.PromptButtonHoldBegan:Connect(function(prompt: ProximityPrompt, who: Player)
	if who ~= player or prompt.Name ~= PROMPT then
		return
	end
	local post = prompt.Parent
	local body = if post and post:IsA("BasePart") then post else nil
	local at = if body then body.Position else nil
	local holder = if post then post.Parent else nil
	local tier = tierOf(if holder then holder:GetAttribute("Item") else nil)
	stopSwings()
	-- (only the client hears a prompt being held, so the server is told: it puts the tool in the hand and swings the arm)
	harvest:FireServer(true)
	swinging = task.spawn(function()
		-- (the blade lands partway through its fall, not at the top of the swing: the same instant server/Harvest turns
		-- the arm through, so the sound and the chips are on the stroke)
		local stroke = if tier then (H.Swing :: any)[tier.tool.swing] else H.Swing.axe
		task.wait(H.SwingSeconds * stroke.Land)
		while true do
			SoundKit.play("chop", at)
			if body and tier then
				pcall(VfxLib.play, H.Hit.Effect, contact(body, tier), {
					variant = tier.chip,
					palette = { chip = colourOf(tier) },
				})
			end
			task.wait(H.SwingSeconds)
		end
	end)
end)

ProximityPromptService.PromptButtonHoldEnded:Connect(function(prompt: ProximityPrompt, who: Player)
	if who == player and prompt.Name == PROMPT then
		stopSwings()
		harvest:FireServer(false)
	end
end)

ProximityPromptService.PromptTriggered:Connect(function(prompt: ProximityPrompt, who: Player)
	if who == player and prompt.Name == PROMPT then
		stopSwings()
		harvest:FireServer(false)
	end
end)

harvest.OnClientEvent:Connect(function(data: any)
	if type(data) ~= "table" then
		return
	end
	local at = if typeof(data.at) == "Vector3" then data.at else nil
	-- (the refusal arrives in the words it is shown in: the village level the tier waits for, or the Forge's pickaxe)
	if type(data.why) == "string" then
		UiKit.toast(data.why)
		return
	end
	local known = (Config.Dungeon.Materials :: any)[data.item]
	if not known or type(data.count) ~= "number" then
		return
	end
	if at then
		local dust = colourOf(tierOf(data.item))
		pcall(VfxLib.play, H.Burst, at, { palette = { light = dust, glow = dust } })
	end
	SoundKit.play("chop", at)
	UiKit.toast("+" .. data.count .. " " .. known.name)
end)
