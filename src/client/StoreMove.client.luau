--!strict
-- The granary's moving things (models tagged "StoreMove" by the server, server/PantryStages; the owner, 2026-11-24: "nếu
-- có thể thiết kế một số chuyển động cho thêm phần sinh động"): a sack hoisted to the loft and let down again, a sack
-- swinging on its hook, a robot arm slewing. Each repeats every `Period` seconds, `Phase` seconds on: `Move` (a
-- Vector3 in the world) is how far it travels, out and back with a short rest at each end; `Swing` (degrees about its
-- pivot's own x, y, z) swings it to and fro. A part called "Rope" under it keeps its top where it was and reaches down to the load. Drawn on this client
-- only, and only near the camera, at 30 updates a second, to stay cheap on phones.
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local TAG = "StoreMove"
local RANGE = 150 -- studs from the camera
local STEP = 1 / 30

type Mover = {
	home: CFrame,
	move: Vector3,
	swing: Vector3,
	period: number,
	phase: number,
	rope: BasePart?,
	ropeHome: CFrame,
	ropeSize: Vector3,
}

local movers: { [Model]: Mover } = {}

local function vec(inst: Instance, name: string): Vector3
	local v = inst:GetAttribute(name)
	return if typeof(v) == "Vector3" then v else Vector3.zero
end

local function add(inst: Instance)
	if not inst:IsA("Model") or movers[inst] then
		return
	end
	local period, phase = inst:GetAttribute("Period"), inst:GetAttribute("Phase")
	local m: Mover = {
		home = inst:GetPivot(),
		move = vec(inst, "Move"),
		swing = vec(inst, "Swing") * math.pi / 180,
		period = if typeof(period) == "number" and period > 0 then period else 6,
		phase = if typeof(phase) == "number" then phase else 0,
		rope = nil,
		ropeHome = CFrame.identity,
		ropeSize = Vector3.zero,
	}
	movers[inst] = m
	-- with streaming the rope can arrive after the model's tag, so it is taken when it comes; it keeps its place in the
	-- model while the model moves, so its resting place is found from where the model is now
	local function rope(d: Instance)
		if d:IsA("BasePart") and d.Name == "Rope" then
			m.rope, m.ropeSize = d, d.Size
			m.ropeHome = m.home * inst:GetPivot():ToObjectSpace(d.CFrame)
		end
	end
	for _, d in inst:GetChildren() do
		rope(d)
	end
	inst.ChildAdded:Connect(rope)
end

local function remove(inst: Instance)
	movers[inst :: Model] = nil
end

for _, inst in CollectionService:GetTagged(TAG) do
	add(inst)
end
CollectionService:GetInstanceAddedSignal(TAG):Connect(add)
CollectionService:GetInstanceRemovedSignal(TAG):Connect(remove)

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
	for model, m in movers do
		if not model.Parent then
			movers[model] = nil
		elseif (m.home.Position - eye).Magnitude <= RANGE then
			local u = ((t + m.phase) / m.period) % 1
			-- out and back, resting a moment at each end
			local along = math.clamp((0.5 - 0.5 * math.cos(u * 2 * math.pi) - 0.08) / 0.84, 0, 1)
			local wave = math.sin(u * 2 * math.pi)
			local offset = m.move * along
			model:PivotTo(m.home * CFrame.Angles(m.swing.X * wave, m.swing.Y * wave, m.swing.Z * wave) + offset)
			if m.rope then
				local rope = m.rope :: BasePart
				rope.Size = Vector3.new(m.ropeSize.X, math.max(0.1, m.ropeSize.Y - offset.Y), m.ropeSize.Z)
				rope.CFrame = m.ropeHome + Vector3.new(offset.X, offset.Y / 2, offset.Z)
			end
		end
	end
end)
