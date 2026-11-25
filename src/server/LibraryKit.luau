--!strict
-- The props from the free library (Config.LibraryKit): put together once from the owner's imported meshes, each a Model
-- whose pivot is the middle of its foot, kept in ServerStorage.LibraryKit. The stages place them by name like the kit's own
-- models (PantryStages.place), waiting for the meshes the first time.
local AssetService = game:GetService("AssetService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local L = Config.LibraryKit

type PropPart = { mesh: number, tex: string, size: { number }, at: { number } }
local PROPS: { [string]: { PropPart } } = L.Props :: any
local TEXTURES: { [string]: string } = L.Textures :: any

local LibraryKit = {}

-- The village fair's Blender pieces (ConfigFairKit: rows with a `colour`, one mesh a material, `<Key>_<Slot>`) are
-- also put together whole: a Model `<Key>` of all its meshes, each in its own paint, so the stages place it by name.
local function keyOf(name: string): string?
	return string.match(name, "^(%w+)_%w+$")
end
local WHOLE: { [string]: boolean } = {}
for name, parts in PROPS do
	local key = keyOf(name)
	if key and (parts[1] :: any).colour then
		WHOLE[key] = true
	end
end
-- a slot's material: glass and goo see-through, timber in wood, the rest smooth (the colours were set for it)
local function look(slot: string): (Enum.Material, number)
	if string.find(slot, "Glass") then
		return Enum.Material.Glass, 0.4
	elseif string.find(slot, "Timber") or string.find(slot, "Plank") or string.find(slot, "Wood") then
		return Enum.Material.Wood, 0
	end
	return Enum.Material.SmoothPlastic, 0
end

local folder: Folder? = nil
local building = false

local function v3(t: { number }): Vector3
	return Vector3.new(t[1], t[2], t[3])
end

local function build(): Folder
	local out = Instance.new("Folder")
	out.Name = "LibraryKit"
	local pending = 0
	for name, parts in PROPS do
		local model = Instance.new("Model")
		model.Name = name
		model.WorldPivot = CFrame.identity
		model.Parent = out
		for _, p in parts do
			if p.mesh == 0 then
				continue -- (not uploaded yet: the prop is left out below, and what uses it builds a stand-in)
			end
			pending += 1
			-- (every mesh loads at once: one at a time held the first plot several seconds)
			task.spawn(function()
				local ok, mesh = pcall(function()
					return AssetService:CreateMeshPartAsync(Content.fromAssetId(p.mesh))
				end)
				if ok then
					mesh.Name = name .. "Part"
					mesh.Size = v3(p.size)
					-- (the village's pieces went up as files, tools/kit/upload_village_pieces.js, and Roblox brings a
					-- GLB or FBX in half a turn round, its front to +Z: the sheet pieces wear a "Meshy..." picture, the
					-- Blender ones none)
					local file = p.tex == "" or string.sub(p.tex, 1, 5) == "Meshy"
					mesh.CFrame = CFrame.new(v3(p.at)) * CFrame.Angles(0, if file then math.pi else 0, 0)
					mesh.TextureID = TEXTURES[p.tex] or ""
					mesh.Color = Color3.new(1, 1, 1)
					mesh.Material = Enum.Material.SmoothPlastic
					mesh.Anchored = true
					mesh.CastShadow = p.size[2] > 2
					mesh.Parent = model
				else
					warn(Config.LogPrefix, "library prop", name, "mesh did not load:", mesh)
				end
				pending -= 1
			end)
		end
	end
	while pending > 0 do
		task.wait(0.1)
	end
	-- (a prop missing a part is left out rather than shown broken)
	for _, model in out:GetChildren() do
		if #model:GetChildren() < #PROPS[model.Name] then
			model:Destroy()
		end
	end
	for key in WHOLE do
		local whole = Instance.new("Model")
		whole.Name = key
		whole.WorldPivot = CFrame.identity
		local complete = true
		for name, parts in PROPS do
			local c = (parts[1] :: any).colour
			if keyOf(name) == key and c then
				local piece = out:FindFirstChild(name)
				if not piece then
					complete = false
					break
				end
				local material, see = look(string.sub(name, #key + 2))
				-- (the Polyfork models keep their flat low-poly faces: plaster, not the grass or concrete grain Matte
				-- would give their leaves and stones by colour; a hedge-like crown, 2026-11-25)
				if string.sub(key, 1, 2) == "Pf" and material == Enum.Material.SmoothPlastic then
					material = Enum.Material.Plaster
				end
				for _, p in piece:GetChildren() do
					local q = p:Clone() :: BasePart
					q.Color = Color3.fromRGB(c[1], c[2], c[3])
					q.Material, q.Transparency = material, see
					q.Parent = whole
				end
			end
		end
		if complete then
			whole.Parent = out
		else
			whole:Destroy()
		end
	end
	out.Parent = ServerStorage
	return out
end

local function ready(): Folder?
	local waited = 0
	while building and waited < L.WaitSeconds do
		waited += task.wait(0.1)
	end
	if folder or building then
		return folder
	end
	building = true
	folder = build()
	building = false
	return folder
end

-- The library prop called `name`, nil if there is none or its meshes did not load in time.
function LibraryKit.find(name: string): Model?
	if not PROPS[name] and not WHOLE[name] then
		return nil
	end
	local f = ready()
	local m = f and f:FindFirstChild(name)
	return if m and m:IsA("Model") then m else nil
end

-- Starts loading the meshes at once, so the first plot does not wait for them.
function LibraryKit.start()
	task.spawn(ready)
end

return LibraryKit
