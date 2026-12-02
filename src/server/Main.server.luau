--!strict
-- Starts the server services. The server decides everything; clients draw and ask.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")

local Config = require(ReplicatedStorage.Shared.Config)
local FarmSave = require(ReplicatedStorage.Shared.FarmSave)
local Admin = require(script.Parent.Admin)
local Analytics = require(script.Parent.Analytics)
local Arena = require(script.Parent.Arena)
local AreaUpgrade = require(script.Parent.AreaUpgrade)
local Dungeon = require(script.Parent.Dungeon)
local DungeonPortal = require(script.Parent.DungeonPortal)
local HonorBoards = require(script.Parent.HonorBoards)
local EventClock = require(script.Parent.EventClock)
local Feedback = require(script.Parent.Feedback)
local Guide = require(script.Parent.Guide)
local Harvest = require(script.Parent.Harvest)
local Highscores = require(script.Parent.Highscores)
local Inn = require(script.Parent.Inn)
local Leaderboard = require(script.Parent.Leaderboard)
local LibraryKit = require(script.Parent.LibraryKit)
local Matte = require(script.Parent.Matte)
local PlayerData = require(script.Parent.PlayerData)
local Plots = require(script.Parent.Plots)
local Purchases = require(script.Parent.Purchases)
local QuickTravel = require(script.Parent.QuickTravel)
local Rewards = require(script.Parent.Rewards)
local Treasure = require(script.Parent.Treasure)
local Village = require(script.Parent.Village)
local VillageRemotes = require(script.Parent.VillageRemotes)
local WavingFlag = require(script.Parent.WavingFlag)
local ZombieFights = require(script.Parent.ZombieFights)
local ZoneGuards = require(script.Parent.ZoneGuards)

-- Every character spawns walking at the world's speed.
StarterPlayer.CharacterWalkSpeed = Config.World.WalkSpeed

-- The flag's and the library props' meshes start loading before any plot needs one.
WavingFlag.start()
LibraryKit.start()
-- The Meshy and Tripo models wear their texture's true colours, matte, not varnished.
Matte.start()

-- Register callbacks before profiles can load. The plots come first: a joining player is handed a plot (and spawns in it)
-- before anything else looks at them, and the hand-built village leaves the world to become the template.
Plots.start()
VillageRemotes.start()
Village.start()
AreaUpgrade.start()
Inn.start()
ZombieFights.start()
QuickTravel.start()
Guide.start()
Rewards.start()
EventClock.start()
DungeonPortal.start()
HonorBoards.start()
ZoneGuards.start()
Treasure.start()
Harvest.start()
Dungeon.start()

-- Player profiles: load, save, session lock. The farm rules give the data its shape.
PlayerData.start(FarmSave.hooks(function(line: string)
	warn(line)
end))

-- Robux: receipts, game passes and the shop's prompts (after the profiles it grants into; its onReady joins the loaded ones).
Purchases.start()

-- What players do, for the owner's dashboards, and the feedback card's messages.
Analytics.start()
Feedback.start()

-- The Market's leaderboard reads the loaded farms and sends the best slime of each player to its stores.
Leaderboard.start()
Highscores.start()

-- The owner's admin panel: gifts and events, for his account only (after the profiles it grants into).
Admin.start()

-- The Arena: its remote, the ladder's leader ticks and the matches in flight (after the profiles it reads).
Arena.start()

-- The owner's debug menu: Studio only. It is found by name and not required at the top, because the publish build removes
-- the module (tools/build_publish.luau) and the published game must start without it.
if RunService:IsStudio() then
	local debugModule = script.Parent:FindFirstChild("OwnerDebug")
	if debugModule and debugModule:IsA("ModuleScript") then
		(require(debugModule) :: any).start()
	end
end

print(Config.LogPrefix, "server started")
