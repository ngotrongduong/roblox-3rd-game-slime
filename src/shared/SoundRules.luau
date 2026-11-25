--!strict
-- The rules of the game's sound (docs/SOUND.md), pure: which group a cue plays in and how loud, which take comes next,
-- which place a point of the plan is and what it sounds like there, a skill's cues and a monster's voice. Read by
-- client/SoundKit, client/SoundScape and client/ZombieFight; checked by tests/spec/sound.luau.
local Config = if script then require(script.Parent.Config) else require("./Config")
local WorldPacks = if script then require(script.Parent.WorldPacks) else require("./WorldPacks")
local WorldPlan = if script then require(script.Parent.WorldPlan) else require("./WorldPlan")

local S = Config.Sound
local Mix = S.Mix

local SoundRules = {}

export type Cue = {
	Group: string,
	Volume: number,
	Cooldown: number,
	MinDistance: number,
	MaxDistance: number,
	Steady: boolean, -- the same pitch and volume every time (a reward sound the player learns), no jitter
}

-- A cue's group by the part of its key before the first dot (or the whole key).
SoundRules.Groups = {
	World = {
		"egg",
		"hatch",
		"breed",
		"eat",
		"fish",
		"dig",
		"plant",
		"water",
		"harvest",
		"chop",
		"sizzle",
		"train",
	},
	Ui = { "ui", "page", "book", "buy", "chest", "wheel", "travel", "toast" },
	Ambience = { "birds", "owl", "crow", "gust", "frog", "forest", "crowd" },
}
local groupOf: { [string]: string } = {}
for group, prefixes in SoundRules.Groups :: { [string]: { string } } do
	for _, prefix in prefixes do
		groupOf[prefix] = group
	end
end

local cues: { [string]: Cue } = {}

-- The cue's settings: its own (Config.Sound.Cues) over its prefix's group (Combat for every fight sound).
function SoundRules.cue(key: string): Cue
	local kept = cues[key]
	if kept then
		return kept
	end
	local own: { [string]: any } = (S.Cues :: any)[key] or {}
	local prefix = string.match(key, "^[^%.]+") or key
	local made: Cue = {
		Group = own.Group or groupOf[prefix] or "Combat",
		Volume = own.Volume or Mix.Volume,
		Cooldown = own.Cooldown or Mix.Cooldown,
		MinDistance = own.MinDistance or Mix.MinDistance,
		MaxDistance = own.MaxDistance or Mix.MaxDistance,
		Steady = own.Steady == true,
	}
	cues[key] = made
	return made
end

-- The next take of `count`, never `last` again (when there is more than one); `roll` is 0..1.
function SoundRules.take(count: number, last: number?, roll: number): number
	if count <= 1 then
		return 1
	end
	if last and last >= 1 and last <= count then
		local pick = math.floor(roll * (count - 1)) + 1
		return if pick >= last then pick + 1 else pick
	end
	return math.min(count, math.floor(roll * count) + 1)
end

-- ===== Places =====

-- Where a plan point is: "village", "market", "heart", or its region (meadow, mushroom, ember, frost; the open Vale
-- sounds like the meadow).
function SoundRules.place(x: number, z: number): string
	for _, village in WorldPlan.Villages do
		if (x - village.x) ^ 2 + (z - village.z) ^ 2 <= village.radius ^ 2 then
			return "village"
		end
	end
	local hub = WorldPlan.Hub
	if (x - hub.x) ^ 2 + (z - hub.z) ^ 2 <= hub.radius ^ 2 then
		return "market"
	end
	local heart = WorldPlan.Heart
	if (x - heart.x) ^ 2 + (z - heart.z) ^ 2 <= heart.RimRadius ^ 2 then
		return "heart"
	end
	local region = WorldPacks.region(x, z)
	return if region == "vale" then "meadow" else region
end

-- A Dungeon map's place (its region's sounds): meadow, mushroom, ember, frost.
local DUNGEON_PLACE = { meadow = "meadow", mushroom = "mushroom", lava = "ember", ice = "frost" }
function SoundRules.dungeonPlace(map: string): string
	return DUNGEON_PLACE[map] or "meadow"
end

-- The music list key of a place ("dungeon" places name their map).
function SoundRules.music(place: string, night: boolean, map: string?): string
	if map then
		return "dungeon_" .. map
	end
	if place == "village" then
		return if night then "village_night" else "village_day"
	end
	return place
end

-- The ambience bed key of a place by day or night (a Dungeon map's own, the Arena's crowd).
local DUNGEON_BED = { meadow = "meadow_day", mushroom = "mushroom_night", lava = "ember", ice = "frost_day" }
function SoundRules.bed(place: string, night: boolean, map: string?): string
	if map then
		return DUNGEON_BED[map] or "meadow_day"
	end
	if place == "arena" or place == "ember" or place == "heart" then
		return place
	end
	if place == "market" then
		return if night then "market_night" else "market_day"
	end
	return place .. (if night then "_night" else "_day")
end

-- The place's echo (an Enum.ReverbType name).
local REVERB = {
	village = "NoReverb",
	meadow = "NoReverb",
	market = "City",
	mushroom = "Forest",
	ember = "Quarry",
	frost = "Mountains",
	heart = "Mountains",
	arena = "Arena",
}
function SoundRules.reverb(place: string): string
	return REVERB[place] or "NoReverb"
end

-- The single calls a place hears now and then.
function SoundRules.calls(place: string, night: boolean): { string }
	if place == "village" or place == "meadow" then
		return if night then { "owl", "frog" } else { "birds" }
	elseif place == "mushroom" then
		return if night then { "owl", "frog", "forest" } else { "birds", "forest" }
	elseif place == "ember" then
		return { "crow" }
	elseif place == "frost" or place == "heart" then
		return { "gust" }
	end
	return {}
end

-- ===== Fights =====

-- An element's cues (nil where it has none of that step).
export type SkillCues = { charge: string?, release: string?, hit: string?, impact: string? }
SoundRules.Elements = {
	arcane = { charge = "charge.arcane", release = "release.arcane", hit = "hit.magic" },
	fire = { charge = "charge.fire", release = "release.fire", hit = "hit.fire" },
	ice = { charge = "charge.ice", release = "release.ice", hit = "hit.ice" },
	holy = { charge = "charge.holy", release = "release.holy", hit = "hit.holy" },
	acid = { charge = "charge.acid", release = "release.acid", hit = "hit.acid" },
	dark = { charge = "charge.dark", release = "release.dark", hit = "hit.magic" },
	nature = { charge = "charge.nature", release = "release.nature" },
	wind = { charge = "charge.war", release = "release.wind" },
	volley = { release = "release.volley" },
	guard = { charge = "charge.guard", release = "shield" },
	war = { charge = "charge.war" },
	heal = { release = "heal" },
	shield = { release = "shield" },
	slam = { charge = "charge.nature", impact = "impact.ground" },
	blast = { impact = "impact.explosion" },
} :: { [string]: SkillCues }

-- A monster's map element (Config.Dungeon.Fx.Monsters .element) as a sound element.
local MAP_ELEMENT = { meadow = "nature", grove = "dark", lava = "fire", ice = "ice" }

-- A skill's cues: a class skill's by Config.Sound.Elements; a monster's special (`map` its monster's element) by its
-- kind (a mend heals, a wall shields, a slam or stomp shakes the ground, a boss's burst explodes) else by its map.
function SoundRules.skillCues(id: string, skill: { [string]: any }?, map: string?, burst: boolean?): SkillCues?
	local element = (S.Elements :: any)[id]
	if not element and map then
		local kind = if skill then skill.kind else nil
		if kind == "mend" or string.find(id, "mend") then
			element = "heal"
		elseif string.find(id, "wall") or string.find(id, "shell") or string.find(id, "guard") then
			element = "shield"
		elseif string.find(id, "slam") or string.find(id, "stomp") or string.find(id, "quake") then
			element = "slam"
		elseif burst then
			element = "blast"
		else
			element = MAP_ELEMENT[map]
		end
	end
	local found = if element then SoundRules.Elements[element] else nil
	local own = (S.Impacts :: any)[id]
	if own then
		local merged = table.clone(found or {})
		merged.impact = own
		return merged
	end
	return found
end

-- A monster's voice cue (its Config.Dungeon.Fx.Monsters id).
function SoundRules.voice(defId: string?): string
	return "voice." .. ((if defId then (S.Voices :: any)[defId] else nil) or "slime")
end

-- The swing of a weapon family (nil: no weapon), and the hit it lands.
local SWINGS = {
	sword = "swing.sword",
	legend = "swing.sword",
	shield = "swing.shield",
	staff = "swing.staff",
	focus = "cast.focus",
	kit = "throw.kit",
	bow = "bow.release",
}
local HITS = {
	sword = "hit.slash",
	legend = "hit.slash",
	bow = "hit.pierce",
	staff = "hit.blunt",
	shield = "hit.blunt",
	focus = "hit.magic",
	kit = "hit.acid",
}
function SoundRules.swing(family: string?, heavy: boolean): string
	if heavy and (family == nil or family == "sword" or family == "legend") then
		return "swing.heavy"
	end
	return if family then SWINGS[family] or "swing.body" else "swing.body"
end
function SoundRules.hit(family: string?): string
	return if family then HITS[family] or "hit.blunt" else "hit.blunt"
end

-- A lasting effect's cue (nil: none).
local STATUS = {
	empowered = "buff",
	lucky_twig = "buff",
	swift_hands = "buff",
	shielded = "shield",
	warded = "shield",
	walled = "shield",
	bulwarked = "shield",
	guarded = "shield",
	melted = "curse",
	taunted = "curse",
	stunned = "stun",
	slowed = "slow",
}
function SoundRules.status(name: string?): string?
	return if name then STATUS[name] else nil
end

return SoundRules
