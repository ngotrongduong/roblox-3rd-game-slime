--!strict
-- The village fair's festoon bulbs (tagged "Twinkle" by server/VillageStages) twinkle: each bulb on its own slow
-- wave, dimmed for a moment now and then, so the lines shimmer without blinking all at once (the owner, 2026-11-24:
-- "đèn nháy"). Only bulbs near the camera change, four times a second, and only when their state flips: cheap on
-- phones.
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local TAG = "Twinkle"
local RANGE = 140 -- studs from the camera
local STEP = 1 / 4
local DIM = 0.6 -- a dimmed bulb's transparency

type Bulb = { part: BasePart, phase: number, speed: number, dim: boolean }

local bulbs: { [BasePart]: Bulb } = {}

local function add(inst: Instance)
	if inst:IsA("BasePart") and not bulbs[inst] then
		bulbs[inst] = { part = inst, phase = math.random() * 100, speed = 0.6 + math.random() * 0.8, dim = false }
	end
end

for _, inst in CollectionService:GetTagged(TAG) do
	add(inst)
end
CollectionService:GetInstanceAddedSignal(TAG):Connect(add)
CollectionService:GetInstanceRemovedSignal(TAG):Connect(function(inst: Instance)
	bulbs[inst :: BasePart] = nil
end)

local acc = 0
RunService.RenderStepped:Connect(function(dt: number)
	acc += dt
	if acc < STEP then
		return
	end
	acc = 0
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local eye = camera.CFrame.Position
	local t = os.clock()
	for _, b in bulbs do
		if (b.part.Position - eye).Magnitude <= RANGE then
			-- dim about a fifth of the time
			local dim = math.sin(t * b.speed + b.phase) > 0.8
			if dim ~= b.dim then
				b.dim = dim
				b.part.Transparency = if dim then DIM else 0
			end
		end
	end
end)
