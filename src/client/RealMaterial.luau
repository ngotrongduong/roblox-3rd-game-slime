--!strict
-- Puts a real material under the weapons', worn pieces' and monsters' pictures instead of plastic (Config.Weapons.Real;
-- the owner, 2026-11-25: plastic made them glossy and smooth, he wants them as real as can be). A piece with its own
-- SurfaceAppearance, a light (Neon) or a see-through one keeps what it has.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local R = Config.Weapons.Real

local RealMaterial = {}

local SHINY = {
	[Enum.Material.Plastic] = true,
	[Enum.Material.SmoothPlastic] = true,
}

local function enum(name: string): Enum.Material
	local ok, value = pcall(function(): any
		return (Enum.Material :: any)[name]
	end)
	return if ok and value then value else Enum.Material.Fabric
end

-- The material of a weapon of this family and tier.
function RealMaterial.weapon(family: string, tier: string): Enum.Material
	local name = (R.Tier :: any)[tier] or (R.Family :: any)[if tier == "legend" then "legend" else family] or R.Wear
	return enum(name)
end

-- Every plain plastic piece under `root` (or `root` itself) takes the material named `name` (a key of
-- Config.Weapons.Real: "Wear" or "Monster"); `skip` names pieces to leave alone (the unseen slime body under a monster).
function RealMaterial.apply(root: Instance, name: string, skip: { [string]: boolean }?)
	local material = enum((R :: any)[name] or R.Wear)
	local function fix(d: Instance)
		if not d:IsA("BasePart") or not SHINY[d.Material] or d.Transparency > 0 then
			return
		end
		if (skip and skip[d.Name]) or d:FindFirstChildWhichIsA("SurfaceAppearance") then
			return
		end
		d.Material = material
	end
	fix(root)
	for _, d in root:GetDescendants() do
		fix(d)
	end
end

return RealMaterial
