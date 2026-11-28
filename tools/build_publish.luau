-- Builds the one place that may go to players (assets/raw/Publish.rbxl): the world saved in the work place
-- (assets/raw/MapWork.rbxlx) with the code of the Rojo build (GooLineage.rbxlx), without the work place's test stages and
-- labs, with streaming on. The Rojo build alone has no world; the work place alone has labs and whatever code it last got.
-- Studio scripts cannot set most streaming properties, so they are set here. Fails loudly if anything needed is missing.
-- Run tools/check.ps1 first (it writes GooLineage.rbxlx), then:
--   lune run tools/build_publish.luau
-- `lune run tools/build_publish.luau studio` builds the same place WITH the owner's debug menu, for Studio play tests only,
-- into assets/raw/StudioTest.rbxl (Studio scripts cannot add modules to Shared, so a test place is built here instead).
local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local Enum = roblox.Enum
local Config = require("../src/shared/Config")

local WORLD = "assets/raw/MapWork.rbxlx"
local CODE = "GooLineage.rbxlx"
local STUDIO_TEST = process.args[1] == "studio"
local OUT = if STUDIO_TEST then "assets/raw/StudioTest.rbxl" else "assets/raw/Publish.rbxl"

-- All that stays of the work place's Workspace. (Map holds the village template Plots.start needs and the Market, World
-- the big world's scenery and places, docs/WORLD.md; the rest are stages.)
local KEEP_IN_WORKSPACE = { Camera = true, Terrain = true, Map = true, World = true }
-- (OldValley: the first valley's scenery, parked by tools/world/switch_over.luau. LibraryKit: the game builds it itself
-- at start (server/LibraryKit.luau), so the copies Studio play tests left in the work place were ~96% of the place and
-- never read. The other kits are read only by tools, never by the game.)
local DROP_FROM_SERVER_STORAGE =
	{ "AssetTest", "OldValley", "LibraryKit", "KitCache", "FishKit", "FoodKit", "WorldKit", "StudTexture1x1" }

local problems: { string } = {}
local function problem(text: string)
	table.insert(problems, text)
end

local place = roblox.deserializePlace(fs.readFile(WORLD))
local code = roblox.deserializePlace(fs.readFile(CODE))

local function replaceCode(service: string, path: { string }, name: string)
	local function walk(root: any): any
		local node = root:GetService(service)
		for _, step in path do
			node = node and node:FindFirstChild(step)
		end
		return node
	end
	local into, from = walk(place), walk(code)
	local source = from and from:FindFirstChild(name)
	if not into or not source then
		problem("no " .. service .. "/" .. name .. " to copy")
		return
	end
	-- (the labs and old copies of scripts live beside the code: nothing else in these containers stays)
	for _, child in into:GetChildren() do
		child:Destroy()
	end
	source:Clone().Parent = into
end

replaceCode("ServerScriptService", {}, "Server")
replaceCode("StarterPlayer", { "StarterPlayerScripts" }, "Client")
replaceCode("ReplicatedFirst", {}, "Loading")
local shared = place:GetService("ReplicatedStorage"):FindFirstChild("Shared")
if shared then
	shared:Destroy()
end
code:GetService("ReplicatedStorage").Shared:Clone().Parent = place:GetService("ReplicatedStorage")
-- The Arena scene (tools/map/build_arena_stage.luau, assets/ArenaStage.rbxm) is carried by the Rojo build, so it comes
-- from the code build like Shared, and an older copy left in the work place never goes along. The old MonsterKit goes
-- too: the monsters are uploaded meshes now (Config.Dungeon.Looks, client/ClipRig), not models in the place.
for _, name in { "ArenaStage", "MonsterKit" } do
	local old = place:GetService("ReplicatedStorage"):FindFirstChild(name)
	if old then
		old:Destroy()
	end
	local new = code:GetService("ReplicatedStorage"):FindFirstChild(name)
	if new then
		new:Clone().Parent = place:GetService("ReplicatedStorage")
	end
end

-- The owner's debug menu is for Studio only: these modules (and nothing else) never reach players. The game finds the menu
-- by name and runs without it (Main.server.luau, UiHud.luau); DebugPresets is read by the menu alone, so without the menu it
-- would only be sent to every client unused. The check below fails the build if any of them is still here.
local DEBUG_ONLY = { OwnerDebug = "Server", UiDebug = "Client", DebugPresets = "Shared" }
for _, service in place:GetChildren() do
	for _, d in service:GetDescendants() do
		if not STUDIO_TEST and DEBUG_ONLY[d.Name] and d:IsA("LuaSourceContainer") then
			print("left out of the game (Studio only):", d:GetFullName())
			d:Destroy()
		end
	end
end

local workspace = place:GetService("Workspace")
for _, child in workspace:GetChildren() do
	if not KEEP_IN_WORKSPACE[child.Name] then
		print("left out of the world:", child.Name)
		child:Destroy()
	end
end
for _, name in DROP_FROM_SERVER_STORAGE do
	-- (every copy: play tests left dozens of the same name)
	local count = 0
	local child = place:GetService("ServerStorage"):FindFirstChild(name)
	while child do
		child:Destroy()
		count += 1
		child = place:GetService("ServerStorage"):FindFirstChild(name)
	end
	if count > 0 then
		print("left out of ServerStorage:", name, count)
	end
end

-- Phones hold only what is near; the owner's rule. MinRadius and TargetRadius: .claude/skills/studio-build/RESEARCH.md.
workspace.StreamingEnabled = true
-- (the target is the most a strong device holds: a village pad and the land to the next landmark, docs/WORLD.md 6;
-- a weak one keeps less)
workspace.StreamingMinRadius = 64
workspace.StreamingTargetRadius = 700
workspace.StreamOutBehavior = Enum.StreamOutBehavior.Opportunistic
workspace.ModelStreamingBehavior = Enum.ModelStreamingBehavior.Improved
-- (PauseOutsideLoadedArea froze the character whenever it ran past what had streamed in; this pauses only when the
-- ground right around it is missing)
workspace.StreamingIntegrityMode = Enum.StreamingIntegrityMode.MinimumRadiusPause

local map = workspace:FindFirstChild("Map")

-- Cheap phones: small props cast no shadow, and meshes that are not skinned may use fewer triangles far away.
local shadowsOff, fidelityAuto = 0, 0
if map then
	for _, d in map:GetDescendants() do
		if d:IsA("BasePart") then
			if d.CastShadow and d.Size.Magnitude < Config.Perf.SmallShadowStuds then
				d.CastShadow = false
				shadowsOff += 1
			end
			if
				d:IsA("MeshPart")
				and d.RenderFidelity == Enum.RenderFidelity.Precise
				and not d:FindFirstChildWhichIsA("Bone", true)
			then
				d.RenderFidelity = Enum.RenderFidelity.Automatic
				fidelityAuto += 1
			end
		end
	end
end
print(string.format("small parts without shadow: %d, meshes to automatic detail: %d", shadowsOff, fidelityAuto))
-- The lamps stay on every device however far they are (about 70 small models), so a village lit at night is seen from
-- afar (client/WorldLights, Config.World.Lights.Bulb; the owner, 2026-11-16).
local kept = 0
for _, d in workspace:GetDescendants() do
	if d:IsA("Model") and (Config.World.Lights.Lamps :: any)[d.Name] ~= nil then
		d.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
		kept += 1
	end
end
print("lamps kept on every device:", kept)
local template = if map then map:FindFirstChild("Plot" .. Config.Plots.TemplatePlot) else nil
local parts = 0
if template then
	for _, d in template:GetDescendants() do
		if d:IsA("BasePart") then
			parts += 1
		end
	end
end
if parts == 0 then
	problem("no village template: Workspace.Map.Plot" .. Config.Plots.TemplatePlot)
end
if not (map and map:FindFirstChild("Market")) then
	problem("no Workspace.Map.Market")
end
local world = workspace:FindFirstChild("World")
if not (world and world:FindFirstChild("Scenery") and world:FindFirstChild("Sites")) then
	problem("no Workspace.World (Scenery and Sites): the big world is missing")
end
-- The village template and the Market must stand in the big world, not in the first valley (tools/world/switch_over.luau).
if template and not template:GetAttribute("InWorld") then
	problem("the village template is still in the old valley: run tools/world/switch_over.luau in the work place")
end
if not place:GetService("ReplicatedStorage"):FindFirstChild("ClientKit") then
	problem("no ReplicatedStorage.ClientKit")
end
-- The Arena scene (client/ArenaStage): without it a fight is replayed in front of the player.
if not place:GetService("ReplicatedStorage"):FindFirstChild("ArenaStage") then
	problem("no ReplicatedStorage.ArenaStage (run lune run tools/map/build_arena_stage.luau, then tools/check.ps1)")
end

-- The debug menu must be gone (a second look at the finished place, not a trust in the step above).
for _, service in place:GetChildren() do
	for _, d in service:GetDescendants() do
		if not STUDIO_TEST and DEBUG_ONLY[d.Name] and d:IsA("LuaSourceContainer") then
			problem("the owner's debug menu is still in the place: " .. d:GetFullName())
		end
	end
end

-- Nothing may run for players but the repo's code.
for _, service in place:GetChildren() do
	for _, d in service:GetDescendants() do
		if d:IsA("LuaSourceContainer") then
			local name = d:GetFullName()
			if
				not string.find(name, "^ServerScriptService%.Server%.")
				and not string.find(name, "^StarterPlayer%.StarterPlayerScripts%.Client%.")
				and not string.find(name, "^ReplicatedStorage%.Shared%.")
				and not string.find(name, "^ReplicatedFirst%.Loading%.")
			then
				problem("a script from outside the repo: " .. name)
			end
		end
	end
end

if
	Config.Save.StudioUsesRealStore
	or Config.Pads.FreeUpgrades
	or Config.Leaderboard.StudioUsesRealStore
	or Config.Arena.StudioUsesRealStore
	or Config.Robux.TestGrant
	or Config.Village.DevFreeUpgrades
then
	problem("a test switch in Config is on")
end

if #problems > 0 then
	for _, text in problems do
		print("PROBLEM:", text)
	end
	print("PUBLISH PLACE FAILED")
	process.exit(1)
end

fs.writeFile(OUT, roblox.serializePlace(place))
print(string.format("village template: %d parts", parts))
print("PUBLISH PLACE OK:", OUT)
