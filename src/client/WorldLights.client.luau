--!strict
-- The world's fires and lamps (Config.World.Lights; the owner, 2026-11-15: "where there is a flame, put real fire;
-- where there is a lamp, make it glow"). Every torch burns with the VFX library's fire, day and night, on an unseen
-- anchor at its bowl (VfxLib's own distance rules keep only the near ones alive). Every lamp lights up at night
-- (shared/DayClock): its own lights switch on and its head wears the library's lamp glow on an unseen anchor (with a
-- light of ours when the lamp has none); by day both go. The village's houses throw a light before each lit window by
-- night. Only this client's copy changes; parts that stream in later are taken as they come.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local DayClock = require(ReplicatedStorage.Shared.DayClock)
local VfxLib = require(ReplicatedStorage.Shared.VfxLib)

local W = Config.World.Lights
local torches: { [string]: boolean } = {}
for _, name in W.Torches do
	torches[name] = true
end
type Lamp = { at: number?, x: number?, size: number, colour: string?, part: string? }
local LAMPS: { [string]: Lamp } = W.Lamps :: any
local WORN: { [string]: string } = W.Worn :: any
local houses: { [string]: boolean } = {}
for _, name in W.Houses do
	houses[name] = true
end

-- (plain tables: a weak one lost lamps still in the world, their Luau handles collected; streamed-out ones are pruned)
local lights: { [Light]: boolean } = {}
local glows: { [BasePart]: Model } = {}
local windows: { [BasePart]: Model } = {}
local lit = false

-- A kit name without its era's number (DockLamp4 is DockLamp).
local function bare(name: string): string
	return (string.gsub(name, "%d+$", ""))
end

local function lampOf(name: string): Lamp?
	return LAMPS[name] or LAMPS[bare(name)]
end

-- An unseen part on a mesh, `at` of its height up from its foot and `x` of its width across (it goes when the mesh
-- streams out).
local function anchorAt(mesh: BasePart, name: string, size: Vector3, at: number, x: number?): Part
	local anchor = Instance.new("Part")
	anchor.Name = name
	anchor.Size = size
	anchor.CFrame = mesh.CFrame * CFrame.new(mesh.Size.X * (x or 0), -mesh.Size.Y / 2 + mesh.Size.Y * at, 0)
	anchor.Transparency = 1
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.CastShadow = false
	anchor.Parent = mesh
	return anchor
end

local function show(light: Light)
	light.Enabled = lit
end

-- A torch's mesh came in: the fire sits on an anchor parented to it, so it goes when the mesh streams out.
local function burn(mesh: BasePart)
	if mesh:FindFirstChild("FireAnchor") then
		return
	end
	local anchor =
		anchorAt(mesh, "FireAnchor", Vector3.new(1, W.FireHeight, 1), W.FireAt + W.FireHeight / 2 / mesh.Size.Y)
	VfxLib.attach(anchor, W.Fire)
end

-- A lamp's head: by night an unseen anchor there wears the glow (and our light, for a lamp with none of its own), and a
-- Neon bulb waits there for when the camera is far (W.Bulb, shown by the loop below); by day all of it goes.
local function glow(mesh: BasePart)
	local anchor = mesh:FindFirstChild("GlowAnchor")
	if not lit then
		if anchor then
			VfxLib.detach(anchor)
			anchor:Destroy()
		end
		local bulb = mesh:FindFirstChild("Bulb")
		if bulb then
			bulb:Destroy()
		end
		return
	end
	if anchor then
		return
	end
	local model = glows[mesh]
	local lamp = lampOf(model.Name) :: Lamp
	local at = lamp.at or 0.5
	local made = anchorAt(mesh, "GlowAnchor", Vector3.one * lamp.size, at, lamp.x)
	local c = if lamp.colour then Color3.fromHex(lamp.colour) else mesh.Color
	local bulb = anchorAt(mesh, "Bulb", Vector3.one * lamp.size, at, lamp.x)
	bulb.Shape = Enum.PartType.Ball
	bulb.Material = Enum.Material.Neon
	bulb.Color = c
	bulb.Transparency = W.Bulb.Transparency
	bulb.LocalTransparencyModifier = 1
	VfxLib.attach(made, W.Glow, { palette = { core = { c.R * 255, c.G * 255, c.B * 255 } } })
	if not model:FindFirstChildWhichIsA("Light", true) then
		local L = W.LampLight
		local light = Instance.new("PointLight")
		light.Color = c
		light.Brightness = L.Brightness
		light.Range = L.Range
		light.Shadows = false
		light.Parent = made
	end
end

-- A house's lit window piece: by night a light Out studs before its face (away from the house's middle), in its colour.
local function shine(pane: BasePart)
	local old = pane:FindFirstChild("WindowLight")
	if not lit then
		if old then
			old:Destroy()
		end
		return
	end
	if old then
		return
	end
	local house = windows[pane]
	local centre = house:GetBoundingBox().Position
	local away = (pane.Position - centre) * Vector3.new(1, 0, 1)
	local dir = if away.Magnitude > 0.1 then away.Unit else pane.CFrame.LookVector
	-- (how far the piece reaches along that way: a deep one, the town hall's, spans both its front windows)
	local cf, s = pane.CFrame, pane.Size / 2
	local reach = math.abs(dir:Dot(cf.RightVector)) * s.X
		+ math.abs(dir:Dot(cf.UpVector)) * s.Y
		+ math.abs(dir:Dot(cf.LookVector)) * s.Z
	local H = W.HouseLight
	local spot = Instance.new("Attachment")
	spot.Name = "WindowLight"
	spot.Parent = pane
	spot.WorldPosition = pane.Position + dir * (reach + H.Out)
	local light = Instance.new("PointLight")
	light.Color = pane.Color
	light.Brightness = H.Brightness
	light.Range = H.Range
	light.Shadows = false
	light.Parent = spot
end

-- The kit model (a torch, a lamp or a house) a part or light sits in: kit meshes come wrapped in a "body" model.
local function kitOf(inst: Instance): Model?
	local at = inst.Parent
	for _ = 1, 3 do
		if not at or at == workspace then
			return nil
		end
		if at:IsA("Model") and (torches[at.Name] or lampOf(at.Name) ~= nil or houses[bare(at.Name)]) then
			return at
		end
		at = at.Parent
	end
	return nil
end

local function take(inst: Instance)
	if inst:IsA("Light") then
		local kit = kitOf(inst)
		if kit and lampOf(kit.Name) ~= nil and inst.Parent and inst.Parent.Name ~= "GlowAnchor" then
			lights[inst] = true
			show(inst)
		end
		return
	end
	if not inst:IsA("BasePart") or inst.Name == "FireAnchor" or inst.Name == "GlowAnchor" or inst.Name == "Bulb" then
		return
	end
	local worn = WORN[inst.Name]
	if worn then
		VfxLib.attach(inst, worn)
		return
	end
	local kit = kitOf(inst)
	if not kit then
		return
	end
	if torches[kit.Name] then
		burn(inst)
		return
	end
	local lamp = lampOf(kit.Name)
	if lamp then
		-- (a lamp of several pieces glows once, on the piece its config names)
		if inst:IsA("MeshPart") and (lamp.part == nil or string.find(inst.Name, lamp.part, 1, true)) then
			glows[inst] = kit
			glow(inst)
		end
	elseif string.find(inst.Name, "Glow", 1, true) then
		windows[inst] = kit
		shine(inst)
	end
end

for _, inst in workspace:GetDescendants() do
	take(inst)
end
workspace.DescendantAdded:Connect(take)

-- (the lamps follow the hour on the clock Lighting shows: a Dungeon map's dusk counts as its own hour)
while true do
	local now = DayClock.night(Lighting.ClockTime) >= W.LampsOnAt
	if now ~= lit then
		lit = now
		for light in lights do
			if light.Parent then
				show(light)
			else
				lights[light] = nil
			end
		end
		for mesh in glows do
			if mesh.Parent then
				glow(mesh)
			else
				glows[mesh] = nil
			end
		end
		for pane in windows do
			if pane.Parent then
				shine(pane)
			else
				windows[pane] = nil
			end
		end
	end
	-- (far lamps: the bulb shows, grown with the distance so it stays a few pixels wide; near, the glow takes over)
	local camera = workspace.CurrentCamera
	if lit and camera then
		local eye = camera.CFrame.Position
		for mesh, model in glows do
			local bulb = mesh:FindFirstChild("Bulb") :: Part?
			if bulb then
				local away = (bulb.Position - eye).Magnitude
				local far = away > W.Bulb.From
				bulb.LocalTransparencyModifier = if far then 0 else 1
				if far then
					local least = (lampOf(model.Name) :: Lamp).size
					bulb.Size = Vector3.one * math.clamp(away * W.Bulb.PerStud, least, W.Bulb.Max)
				end
			end
		end
	end
	task.wait(1)
end
