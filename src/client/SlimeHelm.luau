--!strict
-- A slime's helm on its head (Config.Weapons.Helms; the owner's models, tools/blender/helm_export.ps1). Each mesh was
-- fitted on the slime body in Blender as the owner approved it, so here it is only put at its place in the body's mesh
-- space, riding the skin with the jelly's hop and lean (SlimeActor's loop calls SlimeHelm.pose, as SlimeWeapon.pose),
-- and scaled with the slime. The meshes load from Roblox once a helm (AssetService:CreateMeshPartAsync); a slime given a
-- helm before it has loaded gets it when it does.
local AssetService = game:GetService("AssetService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local SlimeShape = require(ReplicatedStorage.Shared.SlimeShape)
local RealMaterial = require(script.Parent.RealMaterial)

type Helm = { mesh: number, size: { number }, at: { number }, texture: string }
type Worn = { gear: string, part: BasePart?, scale: number }

local HELMS: { [string]: Helm } = Config.Weapons.Helms :: any
local GEAR: { [string]: any } = Config.Smithy.Gear :: any
local S = Config.Slime

local SlimeHelm = {}

local templates: { [string]: BasePart } = {}
local loading: { [string]: boolean } = {}
local worn: { [Model]: Worn } = setmetatable({} :: any, { __mode = "k" })

local function sizeOf(gear: string, s: number): Vector3
	local t = HELMS[gear].size
	return Vector3.new(t[1], t[2], t[3]) * s
end

local function give(model: Model, w: Worn)
	local template = templates[w.gear]
	if not template or w.part then
		return
	end
	local part = template:Clone()
	local body = model:FindFirstChild("SlimeBody")
	local s = if body and body:IsA("BasePart") then body.Size.Y / S.MeshHeight else 1
	part.Size = sizeOf(w.gear, s)
	part.Name = "Helm"
	part.Parent = model
	w.part = part
	w.scale = s
end

local function load(gear: string)
	if templates[gear] or loading[gear] then
		return
	end
	loading[gear] = true
	task.spawn(function()
		local ok, part = pcall(function()
			return AssetService:CreateMeshPartAsync(Content.fromAssetId(HELMS[gear].mesh))
		end)
		if not ok then
			warn(Config.LogPrefix, "helm", gear, "mesh did not load:", part)
			return
		end
		part.TextureID = HELMS[gear].texture
		part.Color = Color3.new(1, 1, 1)
		part.Material = RealMaterial.weapon("helm", GEAR[gear].tier)
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		templates[gear] = part
		for model, w in worn do
			if w.gear == gear and model.Parent then
				give(model, w)
			end
		end
	end)
end

-- Gives the slime drawn by `model` the helm of this head gear id (nil, or a piece with no model: none).
function SlimeHelm.wear(model: Model, head: string?)
	-- (a tempered piece looks like its plain one)
	local twin = if head then GEAR[head] else nil
	local gear: string? = if twin and twin.base then twin.base else head
	local current = worn[model]
	if current and current.gear == gear then
		return
	end
	SlimeHelm.remove(model)
	if not gear or not HELMS[gear] then
		return
	end
	local w: Worn = { gear = gear, part = nil, scale = 1 }
	worn[model] = w
	load(gear)
	give(model, w)
end

function SlimeHelm.remove(model: Model)
	local w = worn[model]
	if not w then
		return
	end
	worn[model] = nil
	if w.part then
		w.part:Destroy()
	end
end

-- Adds the helm's part and frame to SlimeActor's move list for this frame: its middle where that point of the skin is
-- now, upright along the skin's lean and squash (as SlimeWeapon). Returns the new count.
function SlimeHelm.pose(
	model: Model,
	feet: CFrame,
	b: SlimeShape.Bones,
	s: number,
	parts: { BasePart },
	cfs: { CFrame },
	n: number
): number
	local w = worn[model]
	local part = if w then w.part else nil
	if not w or not part then
		return n
	end
	if math.abs(w.scale - s) > 1e-3 then
		-- (a slime that grew)
		part.Size = sizeOf(w.gear, s)
		w.scale = s
	end
	local at = HELMS[w.gear].at
	local x, y, z = SlimeShape.deform(at[1], at[2], at[3], b)
	local up = Vector3.new(b.top.x / S.BoneK, 1 + b.top.y / S.BoneK, b.top.z / S.BoneK).Unit
	local tilt = CFrame.fromMatrix(Vector3.zero, (Vector3.xAxis - up * up.X).Unit, up)
	n += 1
	parts[n] = part
	cfs[n] = feet * CFrame.new(x * s, y * s, z * s) * tilt
	return n
end

return SlimeHelm
