--!strict
-- The Meshy and Tripo models wear their colours in a picture (TextureID). On Plastic or SmoothPlastic the game's light
-- puts a shine over that picture, so they looked varnished; the owner (2026-11-24) wanted their true texture colours.
-- Fabric is the matte material that keeps the picture's colours (tested beside Plastic, SmoothPlastic, Concrete, Sand
-- and Slate on the royal planter). Gold statues keep their mirror shine (the owner's one exception). Models with a
-- SurfaceAppearance are left alone: their own maps decide.
local Matte = {}

local SHINY = {
	[Enum.Material.Plastic] = true,
	[Enum.Material.SmoothPlastic] = true,
}

-- An untextured piece's real material, read from its colour: pale is plaster, grey is stone, brown is wood, green is
-- leaves; anything else (a painted part, a flower) plaster, which keeps its colour without a shine.
local function byColour(c: Color3): Enum.Material
	local h, s, v = c:ToHSV()
	if s < 0.15 then
		return if v > 0.75 then Enum.Material.Plaster else Enum.Material.Concrete
	elseif h > 0.04 and h < 0.13 and v < 0.75 then
		return Enum.Material.Wood
	elseif h >= 0.17 and h <= 0.45 then
		return Enum.Material.Grass
	end
	return Enum.Material.Plaster
end

local function fix(d: Instance)
	if not d:IsA("BasePart") or not SHINY[d.Material] then
		return
	end
	if d:FindFirstChildWhichIsA("SurfaceAppearance") or string.find(d.Name, "Statue") then
		return
	end
	-- (a lamp's or a window's lit piece is light, not paint: the fair's lantern tables turned dull plaster, 2026-11-25)
	if string.find(d.Name, "Glow", 1, true) then
		d.Material = Enum.Material.Neon
		return
	end
	if d:IsA("MeshPart") and d.TextureID ~= "" then
		d.Material = Enum.Material.Fabric
	elseif d.TopSurface ~= Enum.SurfaceType.Studs and d.Transparency == 0 and d:FindFirstAncestor("VillageStage") then
		-- (the village's decoration, the owner, 2026-11-25: "Không dùng chất liệu plastic nữa"; the stud-look floors
		-- and builds, his chosen look, keep theirs)
		local part = d :: BasePart
		part.Material = byColour(part.Color)
	end
end

function Matte.start()
	for _, name in { "Map", "World" } do
		local root = workspace:FindFirstChild(name)
		if root then
			root.DescendantAdded:Connect(fix)
			task.spawn(function()
				for i, d in root:GetDescendants() do
					fix(d)
					if i % 2000 == 0 then
						task.wait()
					end
				end
			end)
		end
	end
end

return Matte
