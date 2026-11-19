-- The owner's windows that are seen through (Architecture opens each one whose ghost wall it crosses), read off the
-- landmark previews in the Edit datamodel of the test place, for tools/blender/landmark_bodies.py to cut the bodies' walls
-- by the same openings. Build the previews first (tools/map/real_kit_preview.luau, then tools/map/landmark_preview.luau
-- for each landmark), then:
--   node tools/studio_mcp.js run tools/map/window_openings.luau <studio_id> Edit
-- and save what it returns to a file, then put only the eras remodelled into art/models/windows/openings.json with
-- tools/map/merge_openings.py (the others stay as they are). Per landmark and era ("Granary3"), each opened window: its
-- prop, where it is held in the landmark's frame (CFrame components) and its scale (Blender finds the wall behind it).
local HttpService = game:GetService("HttpService")

local openings, notes = {}, {}
for _, folder in workspace:GetChildren() do
	local house = folder.Name:match("^(%a+)Preview$")
	if house and folder:IsA("Folder") then
		for _, m in folder:GetChildren() do
			local level = tonumber(m.Name:match("^L(%d+)$"))
			if level then
				-- the body's own first word (window_cut reads "Breeding1" off BreedingBody1, "Training1" off TrainingBody1;
				-- the Boathouse module wears DockBody*)
				local key = (house == "Boathouse" and "Dock" or house:match("^%u%l+")) .. math.ceil(level / 10)
				local list, blind = {}, 0
				for _, d in m:GetDescendants() do
					local window = d:GetAttribute("Window")
					if window then
						if d:GetAttribute("Open") then
							local s = d:GetAttribute("Scale")
							table.insert(list, {
								window = window,
								place = { d:GetAttribute("Place"):GetComponents() },
								scale = { s.X, s.Y, s.Z },
							})
						else
							blind += 1
						end
					end
				end
				openings[key] = list
				table.insert(notes, key .. ": " .. #list .. " open, " .. blind .. " dark")
			end
		end
	end
end
return HttpService:JSONEncode({ openings = openings, notes = notes })
