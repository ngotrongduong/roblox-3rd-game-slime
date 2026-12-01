--!strict
-- What a player hears and sees while they break a harvest node (Config.Harvest; the server stands the nodes, decides
-- and pays: server/Harvest). The axe lands once a SwingSeconds for as long as the prompt is held, so the hold reads as
-- chopping rather than waiting, and when the node gives way the dust bursts where it stood and a toast says what was
-- taken. Only this client's sound and picture; nothing here is asked of the server.
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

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

-- The colour the node's dust wears, from the tier that material belongs to.
local function dustOf(item: string): Color3
	for _, tier in H.Tiers do
		if tier.item == item then
			local c = tier.burstColour
			return Color3.fromRGB(c[1], c[2], c[3])
		end
	end
	return Color3.fromRGB(200, 200, 200)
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
	local at = if post and post:IsA("BasePart") then post.Position else nil
	stopSwings()
	-- (only the client hears a prompt being held, so the server is told: it puts the tool in the hand and swings the arm)
	harvest:FireServer(true)
	swinging = task.spawn(function()
		-- (the blade lands at the end of its fall, not at the top of the swing: the same beat server/Harvest turns the
		-- arm through, so the sound is on the stroke)
		task.wait(H.SwingSeconds * H.Swing.SwingShare)
		while true do
			SoundKit.play("chop", at)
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
		local dust = dustOf(data.item)
		pcall(VfxLib.play, H.Burst, at, { palette = { light = dust, glow = dust } })
	end
	SoundKit.play("chop", at)
	UiKit.toast("+" .. data.count .. " " .. known.name)
end)
