--!strict
-- The pasture's animals walking about their own paddock (models tagged "PenAnimal" by server/Pens; the owner,
-- 2026-12-03: "gắn chuyển động cơ bản cho chúng và chú ý để chúng chỉ đi lại trong khu vực riêng của chúng"). Each
-- stands a while, a hen pecking and a pig rooting, then turns on the spot and walks to another place in its paddock,
-- rising with every footfall and swaying with its stride (Config.Pens: walk, steps, bob, sway, dip). The models are
-- rigid meshes, so the whole body moves. Server/Pens puts on each:
--   Animal (its Config.Pens row's `animal`), Pen (CFrame: the middle of the ground it may walk, on the ground, in its
--   paddock's frame), HalfX and HalfZ (that ground's half sizes, already shrunk by the animal's own reach)
-- Every step is clamped into that box, so an animal never leaves its paddock, and pen-mates keep out of each other's
-- way. Only animals near the camera move, at 30 updates a second, to stay cheap on phones; the moves are this client's
-- alone, which is all they are for.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)

local C = Config.Pens
local TAG = "PenAnimal"
local RANGE = 150 -- studs from the camera
local STEP = 1 / 30
local TURN = math.rad(150) -- how fast it turns, radians a second
local SETS_OFF = math.rad(30) -- it turns on the spot until it faces where it goes this closely
local EASE = 6 -- how quickly its steps' bob and sway come and go, 1/s

type Animal = {
	model: Model,
	gait: any, -- its Config.Pens row
	pen: CFrame,
	hx: number,
	hz: number,
	y: number, -- its pivot's height over the ground
	reach: number,
	pos: Vector2, -- where it stands in the pen's frame (x, z)
	yaw: number, -- its nose (-Z) turned about the pen's up
	goal: Vector2?,
	wake: number, -- when it sets off again, standing
	stood: number, -- how long it has stood (its pecks' clock)
	phase: number, -- its steps
	walking: number, -- 0 standing .. 1 walking, eased
	herd: { Animal }, -- the animals of its paddock, itself too
}

local animals: { [Instance]: Animal } = {}
local herds: { [Instance]: { Animal } } = {}

local function restFor(): number
	local r = C.RestSeconds
	return r[1] + math.random() * (r[2] - r[1])
end

local function inside(a: Animal, p: Vector2): Vector2
	return Vector2.new(math.clamp(p.X, -a.hx, a.hx), math.clamp(p.Y, -a.hz, a.hz))
end

local function add(inst: Instance)
	if not inst:IsA("Model") or animals[inst] or not inst.Parent then
		return
	end
	local model = inst :: Model
	local pen, hx, hz = model:GetAttribute("Pen"), model:GetAttribute("HalfX"), model:GetAttribute("HalfZ")
	local kind: any = nil
	for _, row in C.Pens do
		if row.animal == model:GetAttribute("Animal") then
			kind = row
		end
	end
	if typeof(pen) ~= "CFrame" or type(hx) ~= "number" or type(hz) ~= "number" or not kind then
		return
	end
	local rel = pen:ToObjectSpace(model:GetPivot())
	local box, size = model:GetBoundingBox()
	local off = model:GetPivot().Position - box.Position
	local herd = herds[model.Parent :: Instance] or {}
	herds[model.Parent :: Instance] = herd
	local a: Animal = {
		model = model,
		gait = kind,
		pen = pen,
		hx = hx,
		hz = hz,
		y = rel.Y,
		reach = math.max(size.X, size.Z) / 2 + Vector2.new(off.X, off.Z).Magnitude,
		pos = Vector2.zero,
		yaw = math.atan2(-rel.LookVector.X, -rel.LookVector.Z),
		goal = nil,
		wake = os.clock() + restFor(),
		stood = math.random() * 4,
		phase = 0,
		walking = 0,
		herd = herd,
	}
	a.pos = inside(a, Vector2.new(rel.X, rel.Z))
	animals[inst] = a
	table.insert(herd, a)
end

local function remove(inst: Instance)
	local a = animals[inst]
	if a then
		animals[inst] = nil
		local at = table.find(a.herd, a)
		if at then
			table.remove(a.herd, at)
		end
	end
end

for _, inst in CollectionService:GetTagged(TAG) do
	add(inst)
end
CollectionService:GetInstanceAddedSignal(TAG):Connect(add)
CollectionService:GetInstanceRemovedSignal(TAG):Connect(remove)

-- Somewhere else in its paddock to walk to: of a few tries, the one with the most room from its pen-mates and where
-- they are going, and a walk worth the name (but no need to cross the whole paddock every time).
local function pick(a: Animal): Vector2
	local best, score = a.pos, -math.huge
	for _ = 1, 6 do
		local p = Vector2.new((math.random() * 2 - 1) * a.hx, (math.random() * 2 - 1) * a.hz)
		local s = math.min((p - a.pos).Magnitude, 10)
		for _, b in a.herd do
			if b ~= a then
				local gap = a.reach + b.reach
				s = math.min(s, (p - b.pos).Magnitude - gap)
				if b.goal then
					s = math.min(s, (p - b.goal).Magnitude - gap)
				end
			end
		end
		if s > score then
			best, score = p, s
		end
	end
	return best
end

-- Would a step to `p` walk into a pen-mate? (only a step that closes in counts, so two that touch can part again)
local function crowds(a: Animal, p: Vector2): boolean
	for _, b in a.herd do
		if b ~= a then
			local d = (p - b.pos).Magnitude
			if d < (a.reach + b.reach) * 0.7 and d < (a.pos - b.pos).Magnitude then
				return true
			end
		end
	end
	return false
end

local function move(a: Animal, dt: number, t: number)
	local g = a.gait
	local goal = a.goal
	if goal then
		local to = goal - a.pos
		local dist = to.Magnitude
		if dist < 0.2 then
			a.goal, a.wake, a.stood = nil, t + restFor(), 0
		else
			local diff = (math.atan2(-to.X, -to.Y) - a.yaw + math.pi) % (2 * math.pi) - math.pi
			a.yaw += math.clamp(diff, -TURN * dt, TURN * dt)
			a.phase += dt * g.steps * math.pi -- (it steps round as it turns, too)
			if math.abs(diff) < SETS_OFF then
				local p =
					inside(a, a.pos + Vector2.new(-math.sin(a.yaw), -math.cos(a.yaw)) * math.min(g.walk * dt, dist))
				if crowds(a, p) then
					a.goal, a.wake, a.stood = nil, t + 1, 0 -- (it waits a moment, then goes somewhere else)
				else
					a.pos = p
				end
			end
		end
	elseif t >= a.wake then
		a.goal = pick(a)
	else
		a.stood += dt
	end
	a.walking += ((if a.goal then 1 else 0) - a.walking) * (1 - math.exp(-EASE * dt))
	local s = math.sin(a.phase)
	local lift = math.abs(s) * g.bob * a.walking
	local roll = s * math.rad(g.sway) * a.walking
	-- a peck every 4 / steps seconds, the nose down (-X turn), fading out as it sets off
	local dip = -math.rad(g.dip) * (0.5 - 0.5 * math.cos(a.stood * g.steps * math.pi / 2)) * (1 - a.walking)
	-- (it tips and rolls about the ground under its pivot, so its feet stay down)
	a.model:PivotTo(
		a.pen
			* CFrame.new(a.pos.X, lift, a.pos.Y)
			* CFrame.Angles(0, a.yaw, 0)
			* CFrame.Angles(dip, 0, roll)
			* CFrame.new(0, a.y, 0)
	)
end

local acc = 0
RunService.RenderStepped:Connect(function(dt: number)
	acc += dt
	if acc < STEP then
		return
	end
	local step = math.min(acc, 0.2) -- (after a hitch it carries on, it does not leap)
	acc = 0
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local eye = camera.CFrame.Position
	local t = os.clock()
	for _, a in animals do
		if (a.pen:PointToWorldSpace(Vector3.new(a.pos.X, 0, a.pos.Y)) - eye).Magnitude <= RANGE then
			move(a, step, t)
		end
	end
end)
