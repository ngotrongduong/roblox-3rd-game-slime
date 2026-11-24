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

local function fix(d: Instance)
	if
		d:IsA("MeshPart")
		and d.TextureID ~= ""
		and SHINY[d.Material]
		and not string.find(d.Name, "Statue")
		and not d:FindFirstChildWhichIsA("SurfaceAppearance")
	then
		d.Material = Enum.Material.Fabric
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
