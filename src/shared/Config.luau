--!strict
-- Every tunable number of the game lives here. Values come from the original web game
-- (docs/reference/*.md, each with its source module); change them here, never in the logic.
-- Each area owns its own block below.

local Config = {}

Config.GameName = "Goo Lineage V2"
Config.LogPrefix = "[GooLineage]"

-- ===== Farm rules: stats, breeding, genetics, mutations, eggs, growth, luck =====
-- (owned by the farm-rules modules: FarmState, Stats, Genetics, Mutations, Breeding, Hatching)
-- Source: docs/reference/01-core-farm.md. Every time is in SECONDS (the original used ms).

Config.Stats = {
	-- New slimes and the four starters: level 4.
	Starter = { attack = 1, defence = 1, speed = 1, hp = 10 },
	-- Inclusive integer limits; speed starts at 1 so a job can never take zero time.
	Limits = {
		attack = { min = 1, max = 99 },
		defence = { min = 1, max = 99 },
		speed = { min = 1, max = 99 },
		hp = { min = 10, max = 9990 },
	},
	-- level = floor(attack + defence + speed + hp / HpPerLevel)
	HpPerLevel = 10,
}

Config.Breeding = {
	-- Incubation: (Base + a second a baby level above IncubationLevelBase) * IncubationAreaFactor per area level.
	IncubationSeconds = 60,
	-- An egg left in its nest hatches too, this many times slower than in an incubator (the owner, 2026-10-29).
	NestSlowFactor = 2,
	-- Parent rest: round((Base + max(0, bestParentLevel - 1) * PerLevel) * Factor ^ min(MaxLevel, upgradeLevel)).
	CooldownSeconds = 60,
	CooldownPerLevelSeconds = 1,
	CooldownUpgradeFactor = 0.95,
	CooldownMaxLevel = 20,
	-- One stat may beat the stronger parent (chance × luck, capped by Config.Mutation.ChanceCap).
	ImproveChance = 0.10,
	StatBonusMin = 1,
	StatBonusMax = 3,
	HpBonusMin = 10,
	HpBonusMax = 30,
	MaxActiveEggs = 4,
	-- Slots: Base + min(MaxLevel, slimeStorage) * PerLevel → 20 .. 220. Eggs reserve a slot.
	PopulationBase = 20,
	PopulationPerLevel = 5,
	PopulationMaxLevel = 40,
	-- The tutorial's first egg: a new homozygous colour, this many stats beat the parents.
	TutorialBoostedStats = 2,
	-- While the tutorial runs, breeding is quick so a new player does not wait (the owner, 2026-11-03): every egg
	-- hatches in this long in an incubator (NestSlowFactor times longer in a nest) and a courtship takes this long.
	TutorialHatchSeconds = 10,
	TutorialCourtshipSeconds = 10,
	-- How many fresh ids to ask for before giving up (a counter or GUID never collides).
	IdAttempts = 32,
	-- Two places at level 1, one extra at each milestone.
	SlotLevels = { 21, 41 },
	BasePlaces = 2,
	-- Each level of the breeding area above the first speeds a courtship and an incubation by these factors, down to
	-- their floors, and lifts the chance of a rare baby (secret, dual, material) by RareChancePerLevel of its base (the
	-- owner, 2026-11-04: an upgrade should breed faster, hatch faster and give more rare mutations, not only more
	-- nests). Level 10: courtship 42 s, hatch 42 s, rare x1.18; level 20: 28 s, 28 s, x1.38; level 50: x1.98.
	CourtshipSeconds = 60,
	CourtshipAreaFactor = 0.96,
	CourtshipMinSeconds = 15,
	-- A courtship takes this much longer for each level of the stronger parent above LevelBase: a little, while an
	-- incubation grows by IncubationPerBabyLevel a level (the owner, 2026-11-04: the higher the slime, the longer the
	-- hatch; courting is not slowed much). (2 -> 6 s a level, the owner 2026-11-27: the higher the egg, the longer it
	-- hatches, and it should be felt: a level-40 egg 4 min 36 s instead of 2 min 12 s at area level 1)
	CourtshipPerLevelSeconds = 0.5,
	CourtshipLevelBase = 4,
	LayEnergy = 30,
	IncubationPerBabyLevel = 6,
	IncubationLevelBase = 4,
	IncubationAreaFactor = 0.96,
	IncubationFloorSeconds = 10,
	RareChancePerLevel = 0.02,
}

Config.Mutation = {
	-- A material roll only follows the Plain category (docs/GAMEPLAY.md).
	MaterialChance = 0.02,
	-- Luck-multiplied chances (secret, material, dual, stat improvement) never go above this.
	ChanceCap = 0.95,
	-- The PityThreshold-th plain egg in a row is forced rare: PitySecretShare secret, else dual.
	-- Pity never gives a material.
	PityThreshold = 25,
	PitySecretShare = 0.10,
}

-- The two egg potions (the owner, 2026-12-01), used only on an egg in an incubator, once each per egg (shared/Potions).
-- Mutation: the egg's chance of a Secret becomes MutationFactor times what it was (up to Mutation.ChanceCap).
-- Stat: each stat's chance of the parents' best becomes StatFactor times, and the improvement roll's chance too.
Config.Potions = {
	Order = { "mutation", "stat" },
	MutationFactor = 5,
	StatFactor = 5,
	Names = { mutation = "Mutation Potion", stat = "Stat Potion" },
	-- A farm holds at most this many of each (a reward past it is lost).
	HoldCap = 99,
}

-- Categorical inheritance (docs/GAMEPLAY.md §1.2); Plain is the remaining share.
Config.Inheritance = {
	plainSame = { secret = 0.01, dual = 0, random = 0.10 },
	plainOther = { secret = 0.01, dual = 0.04, random = 0.10 },
	dualPlain = { secret = 0.02, dual = 0.25, random = 0.10 },
	dualSame = { secret = 0.03, dual = 0.50, random = 0.10 },
	dualOther = { secret = 0.04, dual = 0.40, random = 0.10 },
	secretPlain = { secret = 0.03, dual = 0.20, random = 0.10 },
	secretDual = { secret = 0.05, dual = 0.40, random = 0.10 },
	secretSame = { secret = 0.10, dual = 0.60, random = 0.10 },
	secretOther = { secret = 0.07, dual = 0.45, random = 0.10 },
}

-- Material slimes (docs/MATERIALS.md): a rare appearance next to Dual and Secret. Which material is a
-- weighted pick; TierWeight is each material's weight by tier, SellBase its sell value by tier.
Config.Material = {
	TierWeight = { common = 6, rare = 3, precious = 1 },
	SellBase = { common = 1500, rare = 3000, precious = 8000 },
	-- The outline hull of a material slime is its drawn colour times this.
	HullShade = 0.6,
}

-- Selling a slime (docs/reference/01-core-farm.md §8.1): floor(base × (1 + level × SellLevelStep)).
-- Base by appearance; a material slime uses Config.Material.SellBase by its tier.
Config.Economy = {
	SellBase = { none = 100, dual = 1000, secret = 10000 },
	SellLevelStep = 0.05,
}

-- Fights (docs/reference/02-battle.md §8): the original's damage, cooldown and crit numbers; dodge is new.
Config.Combat = {
	DefenceK = 50,
	DefenceCap = 0.75,
	-- a fight lasts about 40 s to watch at any level (0.3 gave 25 s; the owner, 2026-11-25: longer, more tense fights).
	-- Class heals go through the same scale; a monster healer's own heal is scaled by HealScale to keep pace.
	DamageScale = 0.18,
	-- Display only: every blow, heal and HP the player sees is this many times the real one, so the numbers feel big
	-- (the owner, 2026-11-26: "Nhân 100 lần"; blows of 1-3 looked weak). Fights are reckoned unscaled.
	ShowScale = 100,
	HealScale = 0.6,
	MinDamage = 0.05,
	MinCooldown = 0.25,
	CooldownPerSpeed = 0.04,
	OpeningCooldown = 0.5,
	-- A flat crit on plain blows only (docs/WEAPONS.md §2): speed no longer adds to it, since per point it is already the
	-- weakest stat and its beat and walk are reward enough. Dodge is against plain blows only.
	CritBase = 0.10,
	CritPerSpeed = 0,
	CritCap = 0.30,
	CritFactor = 1.6,
	DodgePerSpeed = 0.005,
	DodgeCap = 0.20,
	-- Each fighter opens somewhere in OpeningCooldown .. + OpeningSpread seconds and every blow is up to CooldownJitter
	-- off its beat, so a team never strikes as one (the owner, 2026-11-03: "4 independent slimes"). An "aim" event goes
	-- out WindupSeconds before each blow for the wind-up.
	OpeningSpread = 1.5,
	CooldownJitter = 0.15,
	WindupSeconds = 0.3,
	-- A slime's way of fighting is its strongest stat (Combat.role), in this order on a tie broken by its seed.
	Roles = { "attack", "defence", "speed", "hp" },
	-- Whom each way of fighting goes for (a slime's role or a zombie's kind; the rest pick anyone): a fast slime finishes
	-- the one with the least health left, a strong one goes for the hardest hitter, a toxic zombie for the weakest slime.
	-- (a dungeon hunter, like the toxic zombie, finishes the one with the least health)
	Aims = { speed = "weakest", attack = "strongest", toxic = "weakest", hunter = "weakest" },
	-- A healer (dungeon monsters, docs/reference/02-battle.md §10) does not strike while a team-mate is wounded: the most
	-- wounded one gets back `share` times the healer's attack (the original's attack x 3 at its damage weight), and the
	-- healer waits `extraCooldown` seconds more before its next turn.
	Heals = { healer = { share = 0.9, extraCooldown = 1 } },
	-- A ranged fighter strikes as any other; its events say `ranged` so the client keeps it at a distance.
	Ranged = { ranged = true },
	-- A plain blow of this way of fighting slows the one it hits: its beat runs at (1 - slow) speed for `seconds`
	-- (Honey Bee: 70% for 2 s, docs/reference/02-battle.md §7). A new sting only renews the time; it never stacks.
	Stings = { hunter = { slow = 0.7, seconds = 2 } },
	-- How much more often a fighter that picks anyone picks one of these: the guard draws the blows to itself.
	Pull = { defence = 3 },
	-- Every way of fighting has its own skill, struck instead of every `every`-th blow (the owner, 2026-11-03), its name
	-- shouted by the one who strikes it. `factor` is the weight of each of its blows against a plain one.
	--   splash: the target, and up to `spread` others beside it at `splash`;   multi: `hits` quick blows at the target;
	--   guard: for `seconds` the guard takes every blow aimed at a team-mate, its defence times `defence`;
	--   all: every foe at once, each knocked `stun` seconds off its beat;   single: one heavy blow.
	--   any kind may carry `stun` (each foe it strikes is knocked off its beat) and `slow` + `slowSeconds` (each runs at
	--   (1 - slow) speed meanwhile). mend: a healer's, on its heal turns: every `every`-th mending heals every wounded
	--   team-mate by `share` x its attack. The monsters' own specials are in Config.Dungeon.Skills (copied in below).
	--   any kind but mend may carry `windup`: it is called that many seconds before it lands instead of WindupSeconds,
	--   and never lands sooner than that after the blow before (a boss's or mini-boss's, so its charge plays whole: the
	--   wind-up effects are drawn for about 1.2 s, longer than any beat).
	Skills = {
		attack = { kind = "splash", name = "Goo Slam", every = 4, factor = 1.4, splash = 0.4, spread = 2 },
		speed = { kind = "multi", name = "Dash Strike", every = 4, factor = 0.5, hits = 3 },
		defence = { kind = "guard", name = "Jelly Guard", every = 5, factor = 1, seconds = 3, defence = 1.3 },
		hp = { kind = "all", name = "Belly Bounce", every = 5, factor = 0.5, stun = 0.4 },
		rotten = { kind = "single", name = "Chomp", every = 5, factor = 1.6 },
		toxic = { kind = "all", name = "Acid Rain", every = 5, factor = 0.45 },
		plague = { kind = "all", name = "Plague Burst", every = 4, factor = 0.6, stun = 0.4 },
		-- The Slime Dungeon's Sunny Meadow mini-boss (Config.Dungeon): the Rotbloom's bloom bursts a wave of pollen round
		-- itself, every slime it catches sneezing off its beat (the boss skills plan, step 4). Its Root Snare and the
		-- Meadow's other bosses' specials are in Config.Dungeon.Skills, picked by the fight.
		bloomshell = {
			kind = "area",
			name = "Pollen Shockwave",
			shape = "circle",
			at = "self",
			radius = 15,
			windup = 1.2,
			travel = 0.4,
			factor = 0.5,
			stun = 0.6,
			cooldown = 8,
		},
		-- The two of the Mushroom Grove (the boss skills plan, step 4): the Sporegorge's spore sacs burst a cloud round
		-- itself, every slime caught coughing off its beat; the Hollowheart leaps onto the ground its target stood on as it
		-- crouched, throwing the slimes there out. Their other specials are in Config.Dungeon.Skills, picked by the fight.
		sporeburst = {
			kind = "area",
			name = "Spore Burst",
			shape = "circle",
			at = "self",
			radius = 14,
			windup = 1.2,
			travel = 0.5,
			factor = 0.5,
			stun = 0.5,
			cooldown = 8,
		},
		bearslam = {
			kind = "area",
			name = "Den Slam",
			shape = "circle",
			at = "target",
			radius = 8,
			windup = 1.4,
			travel = 0.6,
			factor = 2,
			throw = 4,
			cooldown = 8,
		},
		-- The two of Ember Lava (docs/BOSS-SKILLS-PLAN.md): the Magmaw stamps a circle round itself, throwing the slimes
		-- in it; the Calderos makes the ground erupt in a small circle under every slime at once, stunning.
		lavastomp = {
			kind = "area",
			name = "Magma Stomp",
			shape = "circle",
			at = "self",
			radius = 13,
			windup = 1.2,
			travel = 0.3,
			factor = 2,
			throw = 4,
			stun = 0.4,
			cooldown = 8,
		},
		eruption = {
			kind = "area",
			name = "Eruption",
			shape = "spots",
			at = "far",
			count = 5,
			radius = 5,
			windup = 1.6,
			travel = 0.8,
			factor = 1.2,
			stun = 0.6,
			cooldown = 10,
		},
		-- The two of Frozen Ice: the Rimetusk lowers its tusks and rushes down a lane, ramming and throwing what it meets;
		-- the Frostmaw's blizzard spreads in a big circle round it and stuns a moment longer than the eruption.
		tuskcharge = {
			kind = "area",
			name = "Tusk Charge",
			shape = "line",
			at = "target",
			length = 24,
			width = 9,
			windup = 1.2,
			travel = 0.4,
			rush = 14,
			factor = 1.6,
			tip = 2,
			throw = 4,
			cooldown = 9,
		},
		blizzard = {
			kind = "area",
			name = "Blizzard",
			shape = "circle",
			at = "self",
			radius = 16,
			windup = 1.6,
			travel = 0.6,
			factor = 1,
			stun = 0.7,
			cooldown = 10,
		},
	},
}

-- Props from the free library (art/library, CC0): Quaternius' Fantasy Props MegaKit, made small by tools/library/take_props.ps1,
-- imported by the owner (2026-11-08); the server puts each together from its meshes (server/LibraryKit) and the stages place
-- them by name like the kit's own models. Each part: its mesh, its picture (a trim sheet, Textures), its size and its centre
-- from the prop's foot, in studs of the imported model (any size: `place` scales a prop to its slot).
Config.LibraryKit = if script then require(script.Parent.ConfigLibraryKit) else require("./ConfigLibraryKit")
-- The owner's Meshy pieces are props of this kit too; they grow with every sheet he sends, so they live in ConfigMeshyKit.
local meshyKit = if script then require(script.Parent.ConfigMeshyKit) else require("./ConfigMeshyKit")
for key, id in meshyKit.Textures do
	(Config.LibraryKit.Textures :: any)[key] = id
end
for name, parts in meshyKit.Props do
	(Config.LibraryKit.Props :: any)[name] = parts
end

-- The waving flag (the owner, 2026-11-03: "thin, flying softly like a real flag"): tools/blender/flag.py, imported by the
-- owner; the server puts it together from these meshes (server/WavingFlag) and the client waves it (client/FlagWave).
-- Offsets are from the pole's foot, in studs of the imported model (ModelHeight tall, cloth flying along -X).
Config.Flag = {
	PoleMesh = "rbxassetid://112369592171464",
	FinialMesh = "rbxassetid://86258054180806",
	ClothMesh = "rbxassetid://99599710505900",
	ClothTexture = "rbxassetid://71768414532152",
	ModelHeight = 10.58,
	PoleAt = { 0, 5, 0 },
	FinialAt = { 0, 10.23, 0 },
	ClothAt = { -2.517, 8.25, 0 },
	-- the first bone at the cloth's pole edge, then Bones in a chain BoneStep apart (as in the import)
	BoneAt = { -0.117, 8.25, 0 },
	Bones = 8,
	BoneStep = 0.6,
	PoleColour = { 110, 70, 38 },
	FinialColour = { 232, 182, 64 },
	-- the flag of the training ground stands on its FlagBase this tall
	TrainingHeight = 9.5,
}

-- The weapon classes (docs/WEAPONS.md); their skills join the skills Combat looks up, by their key.
Config.Classes = if script then require(script.Parent.ConfigClasses) else require("./ConfigClasses")
for key, skill in Config.Classes.Skills do
	(Config.Combat.Skills :: any)[key] = skill
end

-- The zombie slimes outside the village (the owner, 2026-11-02, docs/ECONOMY.md).
Config.Zombies = if script then require(script.Parent.ConfigZombies) else require("./ConfigZombies")
-- The fight move library (the owner, 2026-11-25: leaps, flips, rolls, tumbles), drawn by client/ZombieFight.
Config.Moves = if script then require(script.Parent.ConfigMoves) else require("./ConfigMoves")

-- The Slime Dungeon (the owner, 2026-11-04): a private arena where the team fights monsters that come in waves; each wave
-- a set number of them, stronger from wave to wave and from dungeon level to dungeon level. The numbers are the original's
-- (docs/reference/02-battle.md §5 waves, §6 level ladder, §7 roster, §13 loot); the rules are shared/Dungeon.
Config.Dungeon = if script then require(script.Parent.ConfigDungeon) else require("./ConfigDungeon")
-- The monsters' specials (Config.Dungeon.Skills) join the skills Combat looks up, by their key.
for key, skill in Config.Dungeon.Skills do
	(Config.Combat.Skills :: any)[key] = skill
end
-- The stronger specials a boss's phase trades in (Config.Dungeon.Stronger): each is its own special `from`, with the
-- numbers given changed, wearing that one's art (`look`).
for key, change: any in Config.Dungeon.Stronger :: any do
	local skill = table.clone((Config.Combat.Skills :: any)[change.from])
	for field, value in change do
		if field ~= "from" then
			skill[field] = value
		end
	end
	skill.look = change.from;
	(Config.Combat.Skills :: any)[key] = skill
end

-- The World Boss of the Heart, King Goo, and his court; their specials join the skills Combat looks up, by their key.
Config.Raid = if script then require(script.Parent.ConfigRaid) else require("./ConfigRaid")
for key, skill in Config.Raid.Skills do
	(Config.Combat.Skills :: any)[key] = skill
end

-- The fights of the big world's zones (docs/WORLD.md §7, M5): short Dungeon runs in the open; the rules are shared/ZoneFights.
Config.World = if script then require(script.Parent.ConfigWorld) else require("./ConfigWorld")

-- Gear and the Smithy (the owner, 2026-11-04; docs/SMITHY.md): three slots on every slime, four tiers, a piece each crafted
-- from dungeon drops at the Blacksmith. Gear adds flat points to a slime's stats in every fight (shared/Gear.bonus); it
-- never changes the slime's own stats, level or price. Rules: shared/Gear; requests: shared/VillageRequests.
Config.Smithy = {
	-- A gear, recipe or slot id sent by a client is at most this many characters (a request longer than that is refused).
	IdMaxLength = 40,
	-- The slots in the order the sheet shows them, and what each piece of a slot is called on screen.
	Slots = { "hand", "head", "tail" },
	-- (the owner, 2026-11-04: the hand slot shows as Weapon, the tail slot as Charm; the saved ids stay)
	SlotNames = { hand = "Weapon", head = "Head", tail = "Charm" },
	-- Tiers from the weakest. The rarity colour is only for screens (the original's veto: no glow in the world). Legendary
	-- (the owner, 2026-11-12, his own 3D set) is weapons only: Head and Charm stop at Mythic.
	TierOrder = { "wood", "iron", "core", "bramble", "legend" },
	Tiers = {
		wood = { rarity = "Common", colour = "#8f97a0" },
		iron = { rarity = "Uncommon", colour = "#3a9b3a" },
		core = { rarity = "Epic", colour = "#8a4fd0" },
		bramble = { rarity = "Mythic", colour = "#f08a24" },
		legend = { rarity = "Legendary", colour = "#f7c600" },
	},
	-- Every piece of gear: its name, slot, tier and the flat points it adds (stat keys of shared/Stats; a stat left out adds
	-- nothing). A hand piece is a weapon, a head piece a helm, a tail piece a charm.
	GearOrder = {
		"sword-wood",
		"helm-wood",
		-- (each tier's extra helms right after its helm, so the Head list runs by rarity)
		"helm-mooncap",
		"helm-toadstool",
		"helm-paper",
		"helm-leaf",
		"helm-straw",
		"charm-wood",
		"sword-iron",
		"helm-iron",
		"helm-circlet",
		"helm-horned",
		"helm-feather",
		"charm-iron",
		"sword-core",
		"helm-core",
		"helm-tiara",
		"helm-sun-tiara",
		"helm-wizard",
		"charm-core",
		"sword-bramble",
		"helm-bramble",
		"helm-seraph",
		"helm-antler",
		"helm-crown",
		"charm-bramble",
		"sword-legend",
		"shield-wood",
		"shield-iron",
		"shield-core",
		"shield-bramble",
		"shield-legend",
		"bow-wood",
		"bow-iron",
		"bow-core",
		"bow-bramble",
		"bow-legend",
		"focus-wood",
		"focus-iron",
		"focus-core",
		"focus-bramble",
		"focus-legend",
		"staff-wood",
		"staff-iron",
		"staff-core",
		"staff-bramble",
		"staff-legend",
		"kit-wood",
		"kit-iron",
		"kit-core",
		"kit-bramble",
		"kit-legend",
		"axe-wood",
		"axe-iron",
		"axe-core",
		"ember-wood",
		"ember-iron",
		"ember-core",
		"crystal-wood",
		"crystal-iron",
		"crystal-core",
	},
	Gear = {
		-- Weapons use the owner's original art; each family grants its class at every tier.
		["shield-wood"] = {
			name = "Wooden Shield",
			slot = "hand",
			family = "shield",
			tier = "wood",
			stats = { defence = 1 },
			icon = "rbxassetid://84928930460596",
		},
		["shield-iron"] = {
			name = "Iron Shield",
			slot = "hand",
			family = "shield",
			tier = "iron",
			stats = { defence = 2, hp = 10 },
			icon = "rbxassetid://79907995295146",
		},
		["shield-core"] = {
			name = "Warden Shield",
			slot = "hand",
			family = "shield",
			tier = "core",
			stats = { defence = 4, hp = 20 },
			icon = "rbxassetid://86103832759452",
		},
		["shield-bramble"] = {
			name = "Aegis of Goo",
			slot = "hand",
			family = "shield",
			tier = "bramble",
			stats = { defence = 5, hp = 40 },
			icon = "rbxassetid://137552517196617",
		},
		["bow-wood"] = {
			name = "Wooden Bow",
			slot = "hand",
			family = "bow",
			tier = "wood",
			stats = { attack = 1 },
			icon = "rbxassetid://93958107174767",
		},
		["bow-iron"] = {
			name = "Iron Bow",
			slot = "hand",
			family = "bow",
			tier = "iron",
			stats = { attack = 2, speed = 1 },
			icon = "rbxassetid://94521275054756",
		},
		["bow-core"] = {
			name = "Windwhisper Bow",
			slot = "hand",
			family = "bow",
			tier = "core",
			stats = { attack = 3, speed = 2 },
			icon = "rbxassetid://123955097028838",
		},
		["bow-bramble"] = {
			name = "Starfall Bow",
			slot = "hand",
			family = "bow",
			tier = "bramble",
			stats = { attack = 5, speed = 2, hp = 20 },
			icon = "rbxassetid://74469585897273",
		},
		["focus-wood"] = {
			name = "Arcane Focus",
			slot = "hand",
			family = "focus",
			tier = "wood",
			stats = { attack = 1 },
			icon = "rbxassetid://104986195515058",
		},
		["focus-iron"] = {
			name = "Iron-bound Focus",
			slot = "hand",
			family = "focus",
			tier = "iron",
			stats = { attack = 2, speed = 1 },
			icon = "rbxassetid://140142152690616",
		},
		["focus-core"] = {
			name = "Prism Focus",
			slot = "hand",
			family = "focus",
			tier = "core",
			stats = { attack = 3, speed = 2 },
			icon = "rbxassetid://91222316863600",
		},
		["focus-bramble"] = {
			name = "Mythic Focus",
			slot = "hand",
			family = "focus",
			tier = "bramble",
			stats = { attack = 5, speed = 2, hp = 20 },
			icon = "rbxassetid://138774108715212",
		},
		["staff-wood"] = {
			name = "Healing Staff",
			slot = "hand",
			family = "staff",
			tier = "wood",
			stats = { hp = 10 },
			icon = "rbxassetid://139875318089887",
		},
		["staff-iron"] = {
			name = "Iron-shod Staff",
			slot = "hand",
			family = "staff",
			tier = "iron",
			stats = { defence = 1, hp = 20 },
			icon = "rbxassetid://88442861529702",
		},
		["staff-core"] = {
			name = "Enchanted Staff",
			slot = "hand",
			family = "staff",
			tier = "core",
			stats = { attack = 1, defence = 1, hp = 40 },
			icon = "rbxassetid://102932731135237",
		},
		["staff-bramble"] = {
			name = "Lifebloom Staff",
			slot = "hand",
			family = "staff",
			tier = "bramble",
			stats = { attack = 2, defence = 1, hp = 50 },
			icon = "rbxassetid://96105913237235",
		},
		["kit-wood"] = {
			name = "Alchemy Kit",
			slot = "hand",
			family = "kit",
			tier = "wood",
			stats = { speed = 1 },
			icon = "rbxassetid://125482769696185",
		},
		["kit-iron"] = {
			name = "Iron Kit",
			slot = "hand",
			family = "kit",
			tier = "iron",
			stats = { speed = 2, hp = 10 },
			icon = "rbxassetid://78313998911607",
		},
		["kit-core"] = {
			name = "Alchemist's Satchel",
			slot = "hand",
			family = "kit",
			tier = "core",
			stats = { attack = 1, speed = 3 },
			icon = "rbxassetid://107138467869242",
		},
		["kit-bramble"] = {
			name = "Philosopher's Kit",
			slot = "hand",
			family = "kit",
			tier = "bramble",
			stats = { attack = 2, speed = 4, hp = 20 },
			icon = "rbxassetid://96985155253549",
		},
		-- Legendary: the owner's own 3D set (art/models/weapons/source/legendary.glb); the pictures are renders of it
		-- (tools/blender/weapon_icons.ps1). About 12 level points each, a third over Mythic.
		["sword-legend"] = {
			name = "Sunfire Blade",
			slot = "hand",
			family = "sword",
			tier = "legend",
			stats = { attack = 7, speed = 2, hp = 30 },
			icon = "rbxassetid://132802169884969",
		},
		["shield-legend"] = {
			name = "Royal Bastion",
			slot = "hand",
			family = "shield",
			tier = "legend",
			stats = { defence = 7, hp = 50 },
			icon = "rbxassetid://121255860151167",
		},
		["bow-legend"] = {
			name = "Moonsong Bow",
			slot = "hand",
			family = "bow",
			tier = "legend",
			stats = { attack = 6, speed = 3, hp = 30 },
			icon = "rbxassetid://100440456507272",
		},
		["focus-legend"] = {
			name = "Astral Scepter",
			slot = "hand",
			family = "focus",
			tier = "legend",
			stats = { attack = 6, speed = 3, hp = 30 },
			icon = "rbxassetid://124216830470375",
		},
		["staff-legend"] = {
			name = "Everbloom Staff",
			slot = "hand",
			family = "staff",
			tier = "legend",
			stats = { attack = 3, defence = 2, hp = 70 },
			icon = "rbxassetid://107335820651194",
		},
		["kit-legend"] = {
			name = "Grand Elixir Pack",
			slot = "hand",
			family = "kit",
			tier = "legend",
			stats = { attack = 3, speed = 6, hp = 30 },
			icon = "rbxassetid://71919804799017",
		},
		-- (`icon`: ChatGPT, 2026-11-04, in the style of the drop icons; art/icons/gear_*.png)
		["sword-wood"] = {
			name = "Wooden Sword",
			slot = "hand",
			family = "sword",
			tier = "wood",
			stats = { attack = 1 },
			icon = "rbxassetid://97081179497878",
		},
		["helm-wood"] = {
			name = "Melon Helm",
			slot = "head",
			tier = "wood",
			passive = "hard_hat",
			stats = { defence = 1 },
			icon = "rbxassetid://131909078009466",
		},
		["charm-wood"] = {
			name = "Twig Charm",
			slot = "tail",
			tier = "wood",
			passive = "lucky_twig",
			stats = { speed = 1 },
			icon = "rbxassetid://85641589605360",
		},
		["sword-iron"] = {
			name = "Iron Sword",
			slot = "hand",
			family = "sword",
			tier = "iron",
			stats = { attack = 2 },
			icon = "rbxassetid://115806701784990",
		},
		["helm-iron"] = {
			name = "Iron Helm",
			slot = "head",
			tier = "iron",
			passive = "second_wind",
			stats = { defence = 2, hp = 10 },
			icon = "rbxassetid://138308832995627",
		},
		["charm-iron"] = {
			name = "Iron Charm",
			slot = "tail",
			tier = "iron",
			passive = "swift_hands",
			stats = { speed = 1, hp = 10 },
			icon = "rbxassetid://99177471454710",
		},
		["sword-core"] = {
			name = "Runeblade",
			slot = "hand",
			family = "sword",
			tier = "core",
			stats = { attack = 4, speed = 1 },
			icon = "rbxassetid://118787761776736",
		},
		["helm-core"] = {
			name = "Wolf Helm",
			slot = "head",
			tier = "core",
			passive = "spiked_guard",
			stats = { defence = 3, hp = 30 },
			icon = "rbxassetid://109538174424438",
		},
		["charm-core"] = {
			name = "Core Charm",
			slot = "tail",
			tier = "core",
			passive = "life_siphon",
			stats = { attack = 1, speed = 3 },
			icon = "rbxassetid://105675835742715",
		},
		["sword-bramble"] = {
			name = "Dawnbreaker",
			slot = "hand",
			family = "sword",
			tier = "bramble",
			stats = { attack = 5, speed = 1, hp = 20 },
			icon = "rbxassetid://121762848225486",
		},
		-- (Epic since the owner moved it, 2026-11-30: an Epic's points, its own passive kept)
		["helm-bramble"] = {
			name = "Bramble Crown",
			slot = "head",
			tier = "core",
			passive = "bramble_ward",
			stats = { attack = 1, defence = 3, hp = 20 },
			icon = "rbxassetid://95915590928899",
		},
		["charm-bramble"] = {
			name = "Bramble Charm",
			slot = "tail",
			tier = "bramble",
			passive = "executioner",
			stats = { defence = 2, speed = 3, hp = 30 },
			icon = "rbxassetid://131165304696818",
		},
		-- More helms (the owner, 2026-11-30: "tìm thêm chừng 5-10 mẫu ... để tăng số lượng equip"), from his low-poly
		-- library and his Tripo hats (tools/blender/helm_kit.py, the numbers he approved): each tier's points spent its own
		-- way, the passive of its tier's helm (bramble_ward from Mythic up); the pictures are renders of the models.
		["helm-mooncap"] = {
			name = "Moon Cap",
			slot = "head",
			tier = "wood",
			passive = "hard_hat",
			stats = { hp = 10 },
			icon = "rbxassetid://104285669805033",
		},
		["helm-toadstool"] = {
			name = "Toadstool Cap",
			slot = "head",
			tier = "wood",
			passive = "hard_hat",
			stats = { speed = 1 },
			icon = "rbxassetid://107833234045422",
		},
		["helm-paper"] = {
			name = "Paper Hat",
			slot = "head",
			tier = "wood",
			passive = "hard_hat",
			stats = { attack = 1 },
			icon = "rbxassetid://77310292957883",
		},
		["helm-leaf"] = {
			name = "Leaf Hat",
			slot = "head",
			tier = "wood",
			passive = "hard_hat",
			stats = { speed = 1 },
			icon = "rbxassetid://123402303744635",
		},
		["helm-straw"] = {
			name = "Straw Hat",
			slot = "head",
			tier = "wood",
			passive = "hard_hat",
			stats = { hp = 10 },
			icon = "rbxassetid://99618948930738",
		},
		["helm-circlet"] = {
			name = "Silver Circlet",
			slot = "head",
			tier = "iron",
			passive = "second_wind",
			stats = { defence = 1, speed = 1, hp = 10 },
			icon = "rbxassetid://73538985969579",
		},
		["helm-horned"] = {
			name = "Horned Helm",
			slot = "head",
			tier = "iron",
			passive = "second_wind",
			stats = { attack = 1, defence = 2 },
			icon = "rbxassetid://90876033790432",
		},
		["helm-feather"] = {
			name = "Feather Cap",
			slot = "head",
			tier = "iron",
			passive = "second_wind",
			stats = { attack = 1, speed = 2 },
			icon = "rbxassetid://95905962135092",
		},
		["helm-tiara"] = {
			name = "Crystal Tiara",
			slot = "head",
			tier = "core",
			passive = "spiked_guard",
			stats = { speed = 2, hp = 40 },
			icon = "rbxassetid://123252701714690",
		},
		["helm-sun-tiara"] = {
			name = "Sun Tiara",
			slot = "head",
			tier = "core",
			passive = "spiked_guard",
			stats = { attack = 2, defence = 2, hp = 20 },
			icon = "rbxassetid://84619250926386",
		},
		["helm-wizard"] = {
			name = "Wizard Hat",
			slot = "head",
			tier = "core",
			passive = "spiked_guard",
			stats = { attack = 3, speed = 2, hp = 10 },
			icon = "rbxassetid://101927615825042",
		},
		["helm-seraph"] = {
			name = "Seraph Wings",
			slot = "head",
			tier = "bramble",
			passive = "bramble_ward",
			stats = { defence = 3, speed = 3, hp = 40 },
			icon = "rbxassetid://107257785315632",
		},
		["helm-antler"] = {
			name = "Antler Crown",
			slot = "head",
			tier = "bramble",
			passive = "bramble_ward",
			stats = { attack = 2, defence = 4, hp = 40 },
			icon = "rbxassetid://135224423549388",
		},
		-- (the one Legendary helm)
		["helm-crown"] = {
			name = "Royal Crown",
			slot = "head",
			tier = "legend",
			passive = "bramble_ward",
			stats = { attack = 3, defence = 6, hp = 50 },
			icon = "rbxassetid://72682962008981",
		},
		-- Extra weapon sets, Common to Epic (the owner, 2026-11-30: more choice, each with its own recipe; docs/WEAPONS.md
		-- §4b): a set is a second line of its family (the same class and moves) with the family's points per tier spent
		-- another way, its own pair of basics (Pairs, by the id's first word) and its own skills. Models from the owner's
		-- low-poly library (tools/blender/weapon_sets.ps1); the pictures are renders of them.
		-- Axe (Warrior): a bruiser, health where the sword has speed.
		["axe-wood"] = {
			name = "Stone Axe",
			slot = "hand",
			family = "sword",
			tier = "wood",
			stats = { hp = 10 },
			icon = "rbxassetid://138039352194876",
		},
		["axe-iron"] = {
			name = "Iron Battle Axe",
			slot = "hand",
			family = "sword",
			tier = "iron",
			stats = { attack = 1, hp = 10 },
			icon = "rbxassetid://86647329545858",
		},
		["axe-core"] = {
			name = "Frostbite Axe",
			slot = "hand",
			family = "sword",
			tier = "core",
			stats = { attack = 3, hp = 20 },
			icon = "rbxassetid://123235082624139",
		},
		-- Ember bow (Ranger): raw attack where the bow is balanced.
		["ember-wood"] = {
			name = "Recurve Bow",
			slot = "hand",
			family = "bow",
			tier = "wood",
			stats = { speed = 1 },
			icon = "rbxassetid://104330921167394",
		},
		["ember-iron"] = {
			name = "Antler Bow",
			slot = "hand",
			family = "bow",
			tier = "iron",
			stats = { attack = 3 },
			icon = "rbxassetid://116914633422385",
		},
		["ember-core"] = {
			name = "Ember Bow",
			slot = "hand",
			family = "bow",
			tier = "core",
			stats = { attack = 5 },
			icon = "rbxassetid://95292438769397",
		},
		-- Crystal staff (Healer): defence where the staff has health.
		["crystal-wood"] = {
			name = "Quartz Staff",
			slot = "hand",
			family = "staff",
			tier = "wood",
			stats = { defence = 1 },
			icon = "rbxassetid://133076925863219",
		},
		["crystal-iron"] = {
			name = "Sapphire Staff",
			slot = "hand",
			family = "staff",
			tier = "iron",
			stats = { defence = 2, hp = 10 },
			icon = "rbxassetid://73173953277699",
		},
		["crystal-core"] = {
			name = "Rose Crystal Staff",
			slot = "hand",
			family = "staff",
			tier = "core",
			stats = { defence = 3, speed = 1, hp = 20 },
			icon = "rbxassetid://127530096555471",
		},
	},
	-- One recipe a piece (the recipe's id is the piece's id), built below from Pairs and Cost: `materials` are keys of
	-- Config.Dungeon.Materials with how many, `coins` the price. A craft takes them once and adds one piece to the bag (an
	-- all-or-nothing step).
	Recipes = {},
	-- The two basics (Config.Dungeon.Maps `basic`) every piece of a family costs, the larger share first (the owner,
	-- 2026-11-15: every recipe needs two groups). The helm and the charm are the families "helm" and "charm", listed in `Half`:
	-- they cost half of every amount, rounded up.
	Pairs = {
		sword = { "ore", "wood" },
		shield = { "ore", "crystal" },
		bow = { "wood", "silk" },
		focus = { "crystal", "silk" },
		staff = { "wood", "crystal" },
		kit = { "silk", "ore" },
		helm = { "ore", "silk" },
		charm = { "crystal", "wood" },
		-- the extra sets lean on another Dungeon map than their family's line: the axe on Hardwood (the sword on Iron Ore),
		-- the Ember bow on Mushroom Silk (the bow on Hardwood), the Crystal staff on Frost Crystal and Iron Ore
		axe = { "wood", "ore" },
		ember = { "silk", "wood" },
		crystal = { "crystal", "ore" },
	},
	Half = { helm = true, charm = true },
	-- What a piece of each tier costs: `a` of the pair's first basic, `b` of its second, the `catalysts` (keys of
	-- Config.Dungeon.Materials) and the coins.
	Cost = {
		wood = { a = 3, b = 2, catalysts = {}, coins = 0 },
		iron = { a = 6, b = 4, catalysts = {}, coins = 500 },
		core = { a = 12, b = 8, catalysts = { rare_part = 2 }, coins = 3000 },
		bramble = { a = 20, b = 12, catalysts = { monster_core = 3 }, coins = 12000 },
		legend = { a = 30, b = 20, catalysts = { monster_core = 5, boss_essence = 2 }, coins = 30000 },
	},
	-- Tempering (the owner, 2026-11-15: gear from the Dungeon is a little better): a plain piece of tier iron and up becomes
	-- its tempered twin (id .. "-t", built below: the same card, `base` the plain id, `tempered` true) with one more point in
	-- its main stat, the one with the most points (TemperHp when that is HP). The cost, by tier, in the trophies of the two
	-- Dungeon maps whose basics the family's pair is: `of` "either" is `count` of the trophy the bag has more of, "each"
	-- `count` of both; `extra` the catalysts on top.
	TemperHp = 10,
	Temper = {
		iron = { of = "either", count = 1, extra = {} },
		core = { of = "each", count = 1, extra = {} },
		bramble = { of = "each", count = 1, extra = { monster_core = 2 } },
		legend = { of = "each", count = 2, extra = { boss_essence = 2 } },
	},
}

-- (by the piece's own tier, its pair by its id's first word: "helm-mooncap" costs as a helm of its tier)
for id, piece in Config.Smithy.Gear :: { [string]: any } do
	local family = string.match(id, "^[^-]+") :: string
	local pair = (Config.Smithy.Pairs :: any)[family]
	local cost = (Config.Smithy.Cost :: any)[piece.tier]
	local function share(amount: number): number
		return if (Config.Smithy.Half :: any)[family] then math.ceil(amount / 2) else amount
	end
	local materials: { [string]: number } = {}
	materials[pair[1]] = share(cost.a)
	materials[pair[2]] = share(cost.b)
	for item, amount in cost.catalysts do
		materials[item] = share(amount)
	end
	local recipes: any = Config.Smithy.Recipes
	recipes[id] = { gear = id, materials = materials, coins = share(cost.coins) }
end

-- Each weapon's own skills (Config.Classes.Weapons, docs/WEAPONS.md §3.8); the tempered twins below clone them.
for id, list in Config.Classes.Weapons do
	(Config.Smithy.Gear :: any)[id].skills = list
end

do
	local keys = { "attack", "defence", "speed", "hp" }
	for _, id in Config.Smithy.GearOrder do
		local plain: any = (Config.Smithy.Gear :: any)[id]
		if plain.tier ~= "wood" then
			local stats: { [string]: number } = table.clone(plain.stats)
			local main = keys[1]
			for _, key in keys do
				if (stats[key] or 0) > (stats[main] or 0) then
					main = key
				end
			end
			stats[main] = (stats[main] or 0) + (if main == "hp" then Config.Smithy.TemperHp else 1)
			local tempered: any = table.clone(plain)
			tempered.name = plain.name .. " +"
			tempered.stats = stats
			tempered.tempered = true
			tempered.base = id
			local gear: any = Config.Smithy.Gear
			gear[id .. "-t"] = tempered
		end
	end
end

Config.Growth = {
	-- Grow-up: round((Base + max(0, level - 1) * PerLevel) * Factor ^ min(MaxLevel, upgradeLevel)) → 303 s at level 4.
	GrowUpSeconds = 300,
	GrowUpPerLevelSeconds = 1,
	UpgradeFactor = 0.95,
	UpgradeMaxLevel = 20,
	-- A hatchling is drawn at BabyScale and eases to 1 while it grows.
	BabyScale = 0.62,
	-- A slime hatched while the tutorial runs grows up in this long (its birth time is set back; the owner, 2026-11-03).
	TutorialGrowUpSeconds = 30,
}

Config.Luck = {
	-- New-player luck after the tutorial ends: ×First for one window, ×Second for the next, then ×1. It is a REAL factor on
	-- the chances, outside the curve below.
	WindowSeconds = 30 * 60,
	First = 5,
	Second = 3,
	ServerBonus = 1,
	-- Luck LABELS (docs/MONETIZATION.md §1), each multiplying the others: a Luck Potion (30 minutes, sold), VIP, the highest
	-- Perm Luck pass (Config.Robux.Products, field `luck`) and the server's bonus. The label becomes the real factor on the
	-- chances by a falling curve, real = 1 + PerDoubling * log2(label): each doubling adds this share of the base chance.
	Potion = 2,
	Vip = 1.5,
	PerDoubling = 0.4,
}

-- Events that bring players back (docs/EVENTS.md; rules in shared/Events and shared/WelcomeBack), run by the UTC clock.
Config.Events = {
	-- Rainbow Hour: this long from each start hour (UTC; 01:00 is the US evening, 13:00 Asia's), every luck chance is
	-- LuckFactor times, a REAL factor outside the luck-label curve (the new-player boost's kind).
	RainbowHour = { StartHoursUtc = { 1, 13 }, Seconds = 3600, LuckFactor = 2 },
	-- Fast Hatch (an event only the owner's admin panel starts): while it runs, eggs hatch Factor times faster, on top of VIP
	-- and the Hatch Potion (Boosts.hatchFactor).
	FastHatch = { Factor = 2 },
	-- Welcome Back gift: a farm away MinDays or more finds a box at the next join (BigDays or more: the bigger box). Coins are
	-- a share of the cheapest next upgrade, as the check-in's day 7 pays (Config.Rewards.Daily[7]); LuckMinutes of luck potion.
	WelcomeBack = {
		MinDays = 3,
		BigDays = 7,
		Coins = 3,
		LuckMinutes = 30,
		Items = { { kind = "potion", id = "stat", count = 1 } },
		BigItems = { { kind = "potion", id = "stat", count = 1 }, { kind = "potion", id = "mutation", count = 1 } },
	},
}

Config.Farm = {
	-- (the owner, 2026-11-04: eight, so a new player fills a team of TeamSize and still has slimes to work and breed)
	StarterCount = 8,
	StarterColour = "navy",
	StartingFood = 20,
	StartingCoins = 0,
	-- Pantry: Base + foodStorage level * PerLevel.
	FoodCapacityBase = 100,
	FoodCapacityPerLevel = 100,
	MaxHunger = 100,
	StartingHunger = 100,
	-- hunger <= this is "hungry" (and eats); <= 0 is "starving".
	HungryThreshold = 35,
	-- Workstation definition ids in buy order; the farm keeps one station entry for each.
	Stations = { "ws.berry-bush", "ws.farm-plot", "ws.fishing-pond", "ws.cooking-kitchen" },
	StartUnlockedStations = { "ws.berry-bush" },
	StationMaxWorkers = 3,
	-- Starter gear, all in the inventory: { item id, definition id }.
	StarterItems = {
		{ "item-sword-1", "sword" },
		{ "item-bow-1", "bow" },
		{ "item-staff-1", "healing_staff" },
		{ "item-staff-2", "healing_staff-2" },
		{ "item-shield-1", "shield" },
		{ "item-focus-1", "arcane_focus" },
		{ "item-focus-2", "arcane_focus-2" },
		{ "item-kit-1", "alchemy_kit" },
		{ "item-kit-2", "alchemy_kit-2" },
	},
	-- Gear retired from the original; stripped from loaded farms.
	RemovedItemDefinitions = { "sword-2", "bow-2", "shield-2" },
	-- The player's own avatar slime (not a farm slime).
	AvatarName = "You",
	AvatarNameMaxLength = 16,
	AvatarStats = { attack = 1, defence = 1, speed = 1, hp = 10 },
	AvatarFrame = "wood",
	AvatarBackground = "meadow",
	AvatarHatchesPerRank = 50,
	-- Secret art with wide features ("big" in SecretRecipes) draws its body this much larger.
	SecretBodyBoost = 1.2,
	-- A loaded farm keeps at most max(population limit, this) slimes: only absurd arrays are cut.
	RepairSlimeHardCap = 500,
}

-- ===== Living village (docs/GAMEPLAY.md §§3-8) =====
Config.Village = {
	Areas = { "fishing", "garden", "kitchen", "pantry", "training", "breeding" },
	Traits = { "hardworking", "lazy", "playful", "shy", "chatty", "glutton" },
	MaxFriends = 8,
	StartLevel = 1,
	-- A published progress clock keeps its times while a new estimate lies within this many seconds (the
	-- simulation steps once a second; this stops a running clock from rewriting its attributes every tick).
	ClockKeepSeconds = 0.6,
	MaxLevel = 50,
	-- How many times each landmark's house grows over the size it is drawn at (the owner, 2026-11-17: a house body
	-- at least 1.5 fishing piers wide and one pier deep, the Granary the largest; he approved these from the top-down
	-- line-up). A fence keeps its own size and stands round the grown house, the yard before it as wide as that fence
	-- (the owner, 2026-11-17). docs/VILLAGE_SCALE.md §6. One a era (the owner, 2026-11-23: "những toà nhà cùng cấp có
	-- kích thước tương đối đồng đều với nhau, những toà nhà cấp cao hơn thì to hơn một chút"): set from the line-up so
	-- the six houses of an era are about one size (the cube root of body width x depth x height about 38, 40.5, 43,
	-- 45.5, 48 studs, the Granary 1.15 times that), every body still 37 wide and 25 deep. The fence and yard stand
	-- round the largest era's house.
	HouseScale = {
		Granary = { 1.69, 1.38, 1.51, 1.44, 1.57 },
		Kitchen = { 0.99, 1.06, 1.01, 1.32, 1.07 },
		Garden = { 2.94, 2.9, 3.1, 3.02, 3.02 },
		BreedingHouse = { 2.36, 2.23, 2.13, 2.74, 2.55 },
		TrainingHall = { 2.12, 2.32, 2.29, 2.67, 2.54 },
		Boathouse = { 2.47, 2.64, 2.93, 3.38, 3.36 },
	},
	-- The garden's beds by era (the owner, 2026-11-17: "more garden beds ... after the upgrades", then "only about four
	-- beds, the rest of the soil for side works and ornaments"): the map's two, then one pair outside them BedPitch
	-- studs away, ten crop plots a bed (Work.GardenMaxPlotCount is only the cap). The soil is the whole fenced garden
	-- at every level (his word the same day). (2026-11-23: at 12 the four stood close together by the gate with free
	-- soil either side: 18 spreads them with even gaps, the outer pair clear of the tool store of the eras 4 and 5)
	GardenYard = { Beds = { 2, 4, 4, 4, 4 }, BedPitch = 18 },
	-- The fishing pond: its water is these circles (the fishing area's own x, z, radius). Lobes is the level-1 pond:
	-- the first three are the old pond, whose front bank the pier, the shed and the fishing places stand on; the last
	-- three are the water behind it (the owner, 2026-11-17: "three times the water's area"; measured 3.04 times).
	-- Grow adds a lobe on each side at 21 and at 41 (x, z, radius, from which level): three times the old grown pond
	-- too. Read by PondStages and by tools/map (stud_floor, pond_water_l1, prepare_plots).
	Pond = {
		Lobes = {
			{ 0, 6.5, 20.8 },
			{ 11.7, 14.3, 14.3 },
			{ -11.7, 2.6, 14.3 },
			{ 0, 34, 25 },
			{ -25, 34, 23 },
			{ 27, 35, 23 },
		},
		Grow = { { 19.5, 1.3, 9.75, 21 }, { 46, 44, 12, 21 }, { -18.2, -6.5, 9.1, 41 }, { -44, 42, 12, 41 } },
		-- The Boathouse's bank (house, landing, lighthouse) stands this far behind where it is drawn: on the back shore
		-- of the grown pond.
		BoathouseBack = 34,
		-- Its back stays where it stands at this house scale, inside the plot's fence: a bigger era grows towards the
		-- pond and the plot's middle instead of through the fence (the owner, 2026-11-23). The plot itself cannot grow:
		-- the Village Lane passes 1.5 studs from Reedbank's fence.
		BoathouseHold = 2.45,
	},
	-- Smooth capacity progression: interpolate between these checkpoints. Every village level adds 1 or 2 slimes,
	-- never a sudden 15-slime jump (the owner, 2026-11-04: "my village is level 6 and the slime limit did not grow";
	-- levels 1-6 used to stay at 12). Keep all old-save slimes.
	PopulationProgression = {
		{ level = 1, cap = 12 },
		{ level = 20, cap = 31 },
		{ level = 30, cap = 43 },
		{ level = 40, cap = 57 },
		{ level = 50, cap = 72 },
	},
	-- The owner's road, 2026-11-15: village levels 1-20 within about an hour, 21-30 in 2-4 hours more, every level after
	-- that slower than the one before. Solved by tools/balance/road_sim.luau (`solve`) for a village that trains its
	-- fighters a little: a village level takes 0.6 min at first and 15.5 % longer each level up to 20, then 12 % longer
	-- each level (20 at about 1 h, 30 at 3.6 h, 40 at 12 h, 50 at 38 h). The steep stretch 20-38 is where the third and
	-- fourth teams open and the fighters' levels climb; from 38 the world's packs pay no more (level 150), so prices
	-- rise 12 % a level. A village that never trains is on the same road to 20 and about twice as slow to 30
	-- (docs/ECONOMY.md). Before: 150 at level 1 to 99,000 at 49 (the 2026-11-04 table), which a village that trains
	-- walked to 50 in 10 hours.
	UpgradePrices = {
		{ level = 1, price = 70 },
		{ level = 5, price = 120 },
		{ level = 10, price = 260 },
		{ level = 15, price = 800 },
		{ level = 20, price = 2700 },
		{ level = 25, price = 9500 },
		{ level = 30, price = 28000 },
		{ level = 35, price = 110000 },
		{ level = 38, price = 200000 },
		{ level = 40, price = 250000 },
		{ level = 45, price = 440000 },
		{ level = 49, price = 700000 },
	},
	-- What an upgrade asks for beside its coins (the owner, 2026-12-01: "người chơi phải chạy ra ngoài chặt cây để lấy gỗ
	-- nâng cấp nhà"). One material an era, each what that era's buildings are actually made of (the looks in
	-- server/Granary.luau): the step that raises an area into era n is paid in era n's material, so the Granary's step to
	-- level 11 asks for the Clay of its painted era. `first` and `last` are how many the era's first and last of its ten
	-- steps ask for, in a straight line between. The player gathers them by hand from the world and the packs of each
	-- material's own region drop them.
	-- FIRST PASS: tools/balance/material_road.luau settles these five pairs against docs/ECONOMY.md's hours.
	UpgradeMaterials = {
		{ item = "timber", first = 1, last = 5 },
		{ item = "clay", first = 4, last = 12 },
		{ item = "stone", first = 10, last = 22 },
		{ item = "copper", first = 16, last = 34 },
		{ item = "marble", first = 24, last = 48 },
	},
	CoinCapMin = 2000,
	-- (six upgrades of the pantry's level: one village level's worth of one area)
	CoinCapPriceFactor = 6,
	OfflineCapSeconds = 8 * 60 * 60,
	StepSeconds = 60,
	-- How long a dead slime waits to be revived with food before it is lost for good (the owner, 2026-11-02).
	GhostSeconds = 15 * 60,
	WalkSpeed = 1.5 / 0.55,
	WalkPerSpeed = 0.02,
	HopSeconds = 0.55,
	HopStuds = 1.5,
	-- (1: the railed dock from level 21 is too narrow for a wider agent; the jelly body squeezes past rails)
	PathMinRadius = 1,
	PathRadiusPerScale = 0.8,
	PathHeightPerScale = 3,
	PathWaypointStuds = 3,
	PathWaterCost = 1000000,
	PathStraightTolerance = 0.07,
	PathPointEpsilon = 0.08,
	PathCacheSeconds = 30,
	PathRefreshSeconds = 3,
	PathRefreshStuds = 3,
	PathWarningSeconds = 30,
	PathAvoidStuds = 2.5,
	PathWaitSeconds = 0.55,
	PathConflictPasses = 3,
	CarryPromptDistance = 10,
	CarryPromptHeight = 1.5,
	CarryPromptAboveObject = 1,
	CarryPromptRefreshSeconds = 0.5,
	CarryPromptHoldSeconds = 0,
	CarryReachStuds = 12,
	CarryModelScale = 0.42,
	CarryHeadOffset = 0.7,
	-- held in the player's hand: the item's middle sits this share of its half-height below the hand's end, and
	-- this many studs in front of it
	CarryHandSink = 0.6,
	CarryHandForward = 0.3,
	DevFreeUpgrades = false,
	TickSeconds = 1,
	RequestsPerSecond = 4,
	SpotNames = {
		Work = { "WorkSpot1", "WorkSpot2", "WorkSpot3", "WorkSpot4" },
		Nest = { "Nest1", "Nest2", "Nest3", "Nest4", "Nest5", "Nest6" },
		Incubator = { "Incubator1", "Incubator2", "Incubator3", "Incubator4", "Incubator5", "Incubator6" },
		Storehouse = { "StorehouseDoor", "PantryDoor", "Entrance" },
		StorehouseModels = { "PantryDoor", "Door" },
		-- the Deposit store prompt: the pantry's sign board, else its door
		StorehouseSign = { "SignPantry", "PantryDoor", "Door" },
		Box = { "FishBin", "VegBin", "CollectionBox", "FishBucket", "HarvestBox", "DishBox" },
		CounterModels = { "KitchenCounter", "Counter", "PrepCounter" },
		FridgeModels = { "Fridge", "Refrigerator" },
		-- the real fridges among the kitchen's props: the Fridge prompt exists only with one of them
		FridgeProps = { "IceBox", "GooFridge", "Fridge", "Refrigerator" },
		NapModels = { "Bench", "Stump", "Log" },
		FountainModels = { "Well", "StoneWell", "Fountain" },
		CampfireModels = { "Campfire", "FirePit", "Fire" },
		Plaza = { "Plaza", "PlazaCentre" },
		Gate = { "Gate", "FrontGate" },
		Counter = { "KitchenCounter", "Counter", "WorkSpot1" },
		Fridge = { "Fridge", "Refrigerator" },
		Nursery = { "Nursery", "NurserySpot", "Nest1" },
		Nap = { "CampfireSeat", "Bench", "Seat" },
		Fountain = { "Fountain", "VillageFountain", "Well" },
		Flowers = { "FlowerBed", "Planter", "Flowers" },
		-- (not a fishing place: a watcher must not stand where the fisher casts)
		Pond = { "PondEdge", "Dock" },
		Campfire = { "Campfire", "FirePit" },
	},
	SpotSearchStuds = 30,
	SpotDoorOffset = 2,
	-- Near-door candidates before wider/forward detours if the obvious point is blocked.
	SpotOutsideOffsets = { { 0, 0 }, { 0, 2 }, { -3, 2 }, { 3, 2 }, { -6, 4 }, { 6, 4 } },
	SpotCounterOffsetX = -2,
	SpotFridgeOffsetX = 4,
	SpotBoxOffsetX = -4,
	SpotNapOffset = 5,
	-- Standing on the ground (the owner, 2026-10-29: "slimes have collision and do not go through objects").
	-- A ray looks for the ground from GroundProbeUp above a point down to GroundProbeDown below it.
	GroundProbeUp = 3,
	GroundProbeDown = 8,
	-- How far below a point in the air (beside a player on a roof) the floor is looked for.
	FloorProbeDown = 60,
	-- (a ball, not a thin ray: a ray falls through the gaps between dock planks into the water)
	GroundProbeRadius = 0.6,
	-- A path waypoint looks for the floor from this little above itself (never from above a roof).
	PathGroundProbe = 0.5,
	-- The box a standing slime needs (a grown slime is about 3 studs high and wide); it starts SpotClearLift
	-- above the feet so a kerb or a plank edge does not count as a wall.
	SpotClearWidth = 2.6,
	SpotClearHeight = 2.2,
	SpotClearLift = 0.5,
	-- A standing place may be at most this much higher than the spot it came from (no slime on a log or a lid).
	SpotMaxRise = 0.6,
	-- A spread or a step short of a partner may be at most this much lower than the spot it spreads from.
	SpotMaxDrop = 1,
	-- A spread standing place keeps at least this far from where another slime stands or is going.
	SpotApartStuds = 4,
	-- A spot inside a model moves out in rings this far apart, up to this many rings.
	SpotSettleStep = 1,
	SpotSettleRings = 14,
	SpotSettleMinAngles = 8,
	SpotSettleAnglesPerRing = 6,
	-- A spot moved further than this faces the thing it was moved out of.
	SpotFacePull = 0.5,
	-- From the middle of a bin to the slime that tosses fish or vegetables into it (a bin is about 3 studs
	-- wide, a slime too: this leaves a step of about one and a half studs between them).
	BinStandStuds = 4.5,
	-- A gardener stands this far from the middle of the plant it tends.
	CropStandStuds = 2.2,
	-- Taking from a bin or a stand, and tossing into a bin (seconds; the item flies in an arc).
	TakeSeconds = 0.9,
	TossSeconds = 0.8,
	-- A slime assigned to a work place pops into it (the owner, 2026-10-29: no walk there).
	PopSeconds = 0.5,
	-- How often the breeding area's footprint is measured again (a courting slime strolls only inside it).
	BreedingBoxSeconds = 5,
	-- An item tossed flies this high above the straight line between the slime and the bin.
	TossArcStuds = 2.5,
	-- Seats (the owner, 2026-10-30: resting and sleeping slimes sit on the benches' seats, never on a backrest).
	-- Models with these exact names anywhere in the plot are seats (every era's bench, logs and stumps), and so are
	-- the parts named SeatParts (the area stages' plank benches, with their BenchBack beside them).
	SeatModels = { "LogBench", "ParkBench", "IronBench", "ModernBench", "MarbleBench", "Stump", "Bench" },
	SeatParts = { "BenchSeat" },
	-- A part bench's back and legs are the plank's siblings within this many studs.
	SeatPartReach = 1.6,
	-- Rays from above on a SeatProbeGrid x SeatProbeGrid grid across the footprint; a seat surface lies between
	-- SeatMinRise and SeatMaxRise above the ground and faces up (normal Y at least SeatFlatNormal).
	SeatProbeGrid = 9,
	SeatMinRise = 0.6,
	SeatMaxRise = 3.2,
	SeatFlatNormal = 0.5,
	-- Hits within SeatBand of each other are one flat surface; hits more than SeatBackRise above the seat are the
	-- backrest (the slime faces away from it).
	SeatBand = 0.35,
	SeatBackRise = 0.6,
	-- The fewest hits that make a seat, the width one sitting slime needs, and the most slimes on one seat.
	SeatMinHits = 3,
	SeatPlaceStuds = 2.4,
	SeatMaxPlaces = 3,
	-- A seat without a back faces the campfire within this many studs, else the plaza.
	SeatCampfireStuds = 16,
	-- The slime walks to the ground this far in front of its place, then hops up.
	SeatApproachStuds = 2.2,
	-- A slime warming itself takes a seat within this distance of the fire; else it stands by the fire.
	SeatWarmStuds = 14,
}

-- Taking the village's build materials out of the world by hand (the owner, 2026-12-01: "người chơi có thể thu thập
-- trực tiếp trong map nhưng có giới hạn bởi level của làng, level làng cao thì cho phép khai thác nhiều nguyên liệu
-- hơn"). One tier a village era, in the order of Config.Village.UpgradeMaterials: tier n opens at village level
-- (n - 1) * TierLevels + 1 and its nodes stand in `region`, so the village's level is what lets a player take the richer
-- material at all - 2 timber from a tree, 6 marble from a block - and the Forge's tools raise it further.
--   walkSeconds   the walk from one node of the tier to the next
--   hits          swings to break it, at SwingSeconds each
--   yield         what one node gives
--   nodes         how many of them stand within that walk
--   respawnSeconds how long one takes to grow back
-- Timber is limited by the swinging, the other four by how fast their patch regrows.
--   dropPerFight  what a won fight against a pack of that region brings home (the owner: "tỷ lệ drop đồ cần phải tính
--                 toán để phù hợp với tốc độ phát triển của làng")
-- tools/balance/material_road.luau settles every number here: hand gathering covers about half of what the road needs
-- an hour and the squads the rest, except tier 1, which is the player's own hands ("lúc đầu người chơi phải chạy ra
-- ngoài chặt cây").
Config.Harvest = {
	SwingSeconds = 0.8,
	TierLevels = 10,
	-- the folder the nodes stand in, and the event that tells one player what they just took
	Folder = "HarvestNodes",
	Remote = "Harvest",
	PromptRangeStuds = 14,
	-- tries at one node's spot before it is left out of the world. A try picks a cell anywhere on the plan and throws it
	-- away unless it falls in the tier's own region, so most of them are spent before one counts.
	Tries = 6000,
	-- the burst where a node gives way: the dust of it. The chips that fly are Hit.Effect's, which the blow throws.
	Burst = "burst.cghow_dust_shockwave",
	-- The tool in the player's hand and one swing of it (the owner, 2026-12-01: "người chơi khi thực hiện việc chặt cây
	-- thì họ cầm 1 cây rìu và có action vung rìu chém cây thật khớp cùng với mỗi nhịp"). server/Harvest hands the player
	-- a real Roblox Tool, so the avatar's own hold pose and its hand's grip attachment do the holding, and plays the
	-- swing on the character's own Animator, so every player in the world sees it and it works on any rig (an avatar's
	-- joints may be AnimationConstraints, which no script may turn by hand).
	-- The stroke, one a tool. Generated clips were tried first and all of them threw the arm out of reach or turned the
	-- head back over the shoulder, so both tools swing Roblox's own one-handed R15 tool stroke (522635514): the arm
	-- lifts and falls once in front, the fist stays on the haft and the head leads it down, which is the simple
	-- up-and-down the owner asked for ("cầm bằng 1 tay thôi, dùng động tác vung lên xuống đơn giản thôi là được rồi",
	-- 2026-12-02). Which way the head faces as it falls is the tool's own `turn`, not the clip's.
	-- A clip may hold several strokes and a settle at the end, so only a window of it is played: `From` is where the
	-- stroke begins and `Cycle` how long it runs, chosen so the pose at the end of the window is the pose at its start
	-- and the beat repeats without a jump. `Land` is where in that window the blade reaches the wood or the stone,
	-- measured in Studio off the head's own path (stepping TimePosition and reading the head in root space), so the
	-- node's kick, the chop sound and the chip burst all fall on the same instant. The window is stretched over
	-- SwingSeconds: one stroke a beat, whatever the beat. Two rows, not one, so a tool can be given its own clip later
	-- without touching anything else.
	Swing = {
		axe = { Animation = 522635514, From = 0, Cycle = 0.5, Land = 0.4 },
		pick = { Animation = 522635514, From = 0, Cycle = 0.5, Land = 0.4 },
	},
	-- (the owner, 2026-12-02: "Animation cho việc chặt cây và phá đá còn quá thô. cần làm lại. các khối quặng cũng cần
	-- làm lại. dựng bằng các khối rời, khi vung cuốc sẽ tạo hiệu ứng va chạm và khi khối quặng bị phá vỡ chúng sẽ nổ
	-- tung văng làm nhiều mảnh ra xung quanh")
	-- What one landed blow does: the chip burst at the blade's contact point, in the node's own colour, and the kick the
	-- node takes away from the player. The kick is measured at the TOP of whatever stands, so a 12 m tree and a 2 m
	-- boulder both move one hand's width and neither looks rubbery. The picture is the client's and the kick the
	-- server's; both land on the beat the chop sound is on.
	Hit = {
		Effect = "hit.harvest_chip",
		KickStuds = 0.5,
		Seconds = 0.2,
		-- where the blade lands on what stands: this share of its height, never higher than HeightStuds (a tree is
		-- chopped at the trunk, not in its crown), and this far out from its middle towards the player
		HeightShare = 0.22,
		HeightStuds = 3.2,
		ReachStuds = 0.8,
	},
	-- The tree going over: it creaks back on itself first, goes over faster and faster away from the player, and bounces
	-- once where it lands. (The stepped half-second pivot before this read as a plank being pushed over.)
	Fall = {
		CreakDegrees = 4,
		CreakSeconds = 0.24,
		OverDegrees = 88,
		OverSeconds = 0.62,
		BounceDegrees = 5,
		BounceSeconds = 0.22,
	},
	-- A mined node is a deposit of loose chunks (Deposits below), and breaking it throws them: every piece is cut free of
	-- the ground, thrown out and up from the middle of the deposit, spun, and faded where it lands.
	-- (the owner, 2026-12-02: "gắn khối lượng vật lý cho chúng để chúng văng ra như thật": every piece is given the
	-- weight of real rock, so it tumbles, knocks against the others and rolls to rest instead of drifting. Density is
	-- Roblox's own for stone, friction high and bounce low: a chunk of ore does not skip like a ball.)
	Shatter = {
		OutStuds = { 12, 26 },
		UpStuds = { 26, 48 },
		SpinRadians = { 8, 26 },
		Density = 3.2,
		Friction = 0.65,
		Elasticity = 0.18,
		LifeSeconds = 1.7,
		FadeSeconds = 0.5,
	},
	-- What a mined node stands as, by its tier's item: the owner's own Blender deposits (tools/blender/ore_deposits.py;
	-- the owner, 2026-12-02: "phải dựng khối quặng bằng blender, dựng nhiều khối nhỏ riêng biệt, sau đó ghép chúng lại
	-- thành một khối quặng lớn") - a tall core with six or seven loose chunks leaning round it, each its own mesh, so
	-- breaking the node can throw them. One uploaded Model a tier (ids in art/models/village_ids.json, the pieces and
	-- their sizes in art/models/granary/blender/ore_rows.txt).
	-- Every piece is painted here: Material and Colour for the body, and Pieces by the end of the piece's name
	-- (OreCopper2_Vein -> Vein) for the ones that differ, so a player tells the four deposits apart at a glance (the
	-- owner, 2026-12-02: "nhớ gắn thêm texture cho chúng để dễ phân biệt"). A tier with no row here (the timber tree)
	-- stands as one kit model and falls over instead.
	-- A kit node repainted where the library's own look is wrong, by its tier's item. The dead tree wears an overlay
	-- texture that can only darken the part's colour, so in full sun it came out near black and read as burnt rather
	-- than dry; the node drops the overlay and paints the bark itself, pale sun-bleached wood on a real material.
	Paints = {
		timber = { Colour = "#9C8870", Material = "Wood" },
	},
	Deposits = {
		-- (Slate, not Sandstone: looked at in the MapWork play test 2026-12-02, Sandstone's grain did not show at all on
		-- a brown bank at the game's camera distance, and Ground and Mud both swallowed the warm colour. Slate's layers
		-- are what a clay bank really is, and they show.)
		clay = {
			Asset = 120415277528209,
			Material = "Slate",
			Colour = "#C47E52",
			Pieces = {
				Shelf = { Colour = "#A4613F", Material = "Slate" },
				Back = { Colour = "#A4613F", Material = "Slate" },
				Crumb = { Colour = "#A4613F", Material = "Slate" },
			},
		},
		stone = {
			Asset = 91119141472844,
			Material = "Slate",
			Colour = "#96969A",
			Pieces = {
				Shoulder = { Colour = "#7C7C82", Material = "Slate" },
				Front = { Colour = "#7C7C82", Material = "Slate" },
				Crumb = { Colour = "#7C7C82", Material = "Slate" },
			},
		},
		copper = {
			Asset = 75493862032086,
			Material = "Rock",
			Colour = "#8E9298",
			-- the veins are weathered copper in the grey host rock, the two nuggets bright metal: what tells a copper
			-- vein from a boulder at the game's camera distance
			Pieces = {
				Vein = { Colour = "#C4783E", Material = "CorrodedMetal" },
				VeinLow = { Colour = "#C4783E", Material = "CorrodedMetal" },
				Nugget = { Colour = "#EE923C", Material = "Metal" },
				NuggetSmall = { Colour = "#EE923C", Material = "Metal" },
			},
		},
		marble = {
			Asset = 138272806964358,
			Material = "Marble",
			Colour = "#E6E4DE",
			Pieces = {
				Left = { Colour = "#CFCCC6", Material = "Marble" },
				Cap = { Colour = "#CFCCC6", Material = "Marble" },
			},
		},
	},
	-- The village Forge's pickaxes (the owner, 2026-12-02: "Lò rèn bán cuốc", from his direction of 2026-12-01: "lò rèn
	-- trong làng làm nguồn cung cấp / nâng cấp dụng cụ khai thác khoáng vật"). Tier 1 is the axe every player carries;
	-- every tier above it needs a pickaxe of its own rank, bought at the Forge's counter one after the other -
	-- Tools[n] is the nth pickaxe and tier n + 1 is what it can dig (farm.pickaxes counts the ones owned).
	-- It costs coins and the material of the era just finished, so the surplus of one era buys the tool of the next:
	-- about one area upgrade's coins (Config.Village.UpgradePrices) and a third of one village level's material
	-- (UpgradeMaterials across the six areas) at the level it opens at. tools/balance/material_road.luau charges those
	-- materials to the era that gathers them, and the yields below carry them: the road has to stay on the coins.
	-- All four swing the same pickaxe model; only what it may break changes.
	Tools = {
		{ name = "Pickaxe I", coins = 400, item = "timber", count = 8 },
		{ name = "Pickaxe II", coins = 4000, item = "clay", count = 16 },
		{ name = "Pickaxe III", coins = 45000, item = "stone", count = 35 },
		{ name = "Pickaxe IV", coins = 300000, item = "copper", count = 55 },
	},
	Tiers = {
		{
			item = "timber",
			region = "vale",
			-- (the owner, 2026-12-02: "Phân bố các mỏ quặng và gỗ quá thưa thớt, khó tìm. cần tăng số lượng phân bố
			-- lên". Every tier now stands its nodes half as far apart and several times as many of them, so a player
			-- walking out meets the next one without hunting for it. tools/balance/material_road.luau was run again on
			-- the shorter walk: the road still lands on the hours docs/ECONOMY.md allots.)
			walkSeconds = 6,
			hits = 4,
			yield = 2,
			-- what the Home Vale really fits at this spacing, counted by tests/spec/harvest (which fails when a region
			-- cannot hold its tier's nodes). The patch still grows back faster than a player can swing, so the hours
			-- material_road settled do not move.
			nodes = 15,
			respawnSeconds = 90,
			dropPerFight = 1,
			-- the models one node wears (kit keys, one picked a node) and what is left standing while it grows back.
			-- Bare dead trees, because the owner could not tell a tree he may chop from the scenery beside it (2026-12-02:
			-- "cây lấy gỗ rất giống với những cây trang trí, hãy thay cây đang dùng bằng một cây khô, không có lá").
			-- The Vale scatters only green leafy trees (tools/world/build_scatter.luau), and QtDeadTree is scattered
			-- nowhere but Ember, so a leafless trunk here can only be a timber node. 34 studs is the height the scatter
			-- gives its own trees, so the node still belongs to the wood. The stump is knee high (0.84 m) and as wide as
			-- the trunk it is cut from.
			kit = { "QtDeadTree_1", "QtDeadTree_3", "QtDeadTree_5" },
			-- chip: which chips fly where the blade lands (hit.harvest_chip's variants).
			chip = "wood",
			height = 34,
			stump = "Stump",
			stumpHeight = 2.4,
			burstColour = { 122, 86, 54 },
			action = "Chop",
			object = "Timber Tree",
			-- The tool in the fist: one uploaded mesh (`mesh` and its picture) or a model of several the library holds
			-- (`kit`), at `lengthStuds` along its longest side. `grip` and `turn` are the Tool's own Grip, measured from
			-- the hand's grip attachment and not from the hand's middle, so the fist closes near the butt of the handle
			-- and the head stands out at the far end; `swing` names the stroke the arm makes with it (Swing above).
			-- Here: the Stone Axe of the owner's own weapon set (Config.Weapons.Models["axe-wood"]), at the length of a
			-- real felling axe (0.9 m) rather than the slime's. Its handle runs along the mesh's own Y with the head at
			-- the +Y end, so the fist sits 0.95 studs back down the handle.
			tool = {
				mesh = 82094551334869,
				texture = "rbxassetid://99476749570444",
				kit = "",
				lengthStuds = 2.6,
				grip = { 0, -0.95, 0 },
				-- The head has a broad blade on the mesh's +X side and a blunt poll on its -X; this roll about
				-- the handle turns the BLADE down the way the head falls, so it is the blade and not the poll
				-- that bites the trunk (the owner, 2026-12-02: "rìu đang cầm ngược"). Solved in the play test by
				-- searching the roll whose +X side best matches the head's own travel over the frames before it
				-- lands: at 270 the blade points (-0.03, -0.99, -0.15) in root space, straight down the fall. The
				-- first solve scored the absolute value of that match and so happily put the poll in the wood.
				turn = { 0, 270, 0 },
				swing = "axe",
			},
		},
		{
			item = "clay",
			region = "meadow",
			walkSeconds = 7,
			hits = 4,
			-- (one more than the road alone needs: the era also has to pay for the Forge's next pickaxe, Tools above)
			yield = 4,
			nodes = 30,
			-- (three times the nodes, each three times as slow to grow back: the patch gives the same clay an hour
			-- material_road balanced, and a player looking for one never has to hunt. The same holds for the three
			-- tiers below.)
			respawnSeconds = 900,
			dropPerFight = 4,
			-- A mined tier stands as its Blender deposit (Deposits above); the kit piece is what is left while it grows
			-- back, the owner's own Polyfork bank (tools/blender/polyfork_kit.py) worn down into the ground.
			kit = { "PfClayBank" },
			chip = "stone",
			height = 7.2,
			stump = "PfClayBank",
			stumpHeight = 2.9,
			burstColour = { 176, 108, 74 },
			action = "Dig",
			object = "Clay Bank",
			-- the pickaxe the owner asked for, 2026-12-01: "khi nào khai thác quặng bằng cuốc cũng như vậy"; from the same
			-- pack ("cuốc có rất nhiều trong asset pack"), at the length of a real one (0.9 m)
			tool = {
				mesh = 0,
				texture = "",
				kit = "PfPickaxe",
				lengthStuds = 2.57,
				-- (the pickaxe's handle runs along its own Z, the axe's along Y, so it is turned a quarter round to lie
				-- along the grip attachment; looked at in the MapWork play test 2026-12-02). The pickaxe's head is
				-- a bar across the end with a point at either side of it, and the second number is the roll about the
				-- handle: 91 degrees stands that bar upright, so a point is aimed straight down at the stone as the
				-- head falls (the owner, 2026-12-02: "khi mũi cuốc hạ xuống, mũi nhọn phải là điểm hướng xuống phía
				-- dưới"). Solved in the play test by searching the roll that stands the bar most nearly vertical.
				grip = { 0, 0, -0.95 },
				turn = { 90, 91, 0 },
				swing = "pick",
			},
		},
		{
			item = "stone",
			region = "mushroom",
			walkSeconds = 9,
			hits = 5,
			-- one node gives more than the balance first set, because its region holds fewer of them (below) and the era
			-- also has to pay for the Forge's next pickaxe (Tools above)
			yield = 7,
			nodes = 18,
			respawnSeconds = 1800,
			dropPerFight = 1.5,
			-- what the Mushroom Grove fits at 9 s apart, counted by tests/spec/harvest
			kit = { "PfStoneOutcrop" },
			chip = "stone",
			height = 5.9,
			stump = "PfStoneOutcrop",
			stumpHeight = 2.4,
			burstColour = { 150, 150, 152 },
			action = "Mine",
			object = "Boulder",
			tool = {
				mesh = 0,
				texture = "",
				kit = "PfPickaxe",
				lengthStuds = 2.57,
				-- (the pickaxe's handle runs along its own Z, the axe's along Y, so it is turned a quarter round to lie
				-- along the grip attachment; looked at in the MapWork play test 2026-12-02). The pickaxe's head is
				-- a bar across the end with a point at either side of it, and the second number is the roll about the
				-- handle: 91 degrees stands that bar upright, so a point is aimed straight down at the stone as the
				-- head falls (the owner, 2026-12-02: "khi mũi cuốc hạ xuống, mũi nhọn phải là điểm hướng xuống phía
				-- dưới"). Solved in the play test by searching the roll that stands the bar most nearly vertical.
				grip = { 0, 0, -0.95 },
				turn = { 90, 91, 0 },
				swing = "pick",
			},
		},
		{
			item = "copper",
			region = "ember",
			walkSeconds = 11,
			hits = 6,
			-- (one more than the road alone needs: the era also has to pay for the Forge's last pickaxe, Tools above)
			yield = 7,
			-- what the Ember Lava fits at 11 s apart, counted by tests/spec/harvest
			nodes = 14,
			respawnSeconds = 3360,
			dropPerFight = 0.6,
			-- (raised from 3.7 after the play test 2026-12-02: at the game's camera the knee-high version was lost among
			-- the Ember Lava's own rocks)
			kit = { "PfCopperVein" },
			chip = "stone",
			height = 5.1,
			stump = "PfCopperVein",
			stumpHeight = 2.1,
			burstColour = { 196, 120, 62 },
			action = "Mine",
			object = "Copper Vein",
			tool = {
				mesh = 0,
				texture = "",
				kit = "PfPickaxe",
				lengthStuds = 2.57,
				-- (the pickaxe's handle runs along its own Z, the axe's along Y, so it is turned a quarter round to lie
				-- along the grip attachment; looked at in the MapWork play test 2026-12-02). The pickaxe's head is
				-- a bar across the end with a point at either side of it, and the second number is the roll about the
				-- handle: 91 degrees stands that bar upright, so a point is aimed straight down at the stone as the
				-- head falls (the owner, 2026-12-02: "khi mũi cuốc hạ xuống, mũi nhọn phải là điểm hướng xuống phía
				-- dưới"). Solved in the play test by searching the roll that stands the bar most nearly vertical.
				grip = { 0, 0, -0.95 },
				turn = { 90, 91, 0 },
				swing = "pick",
			},
		},
		{
			item = "marble",
			region = "frost",
			walkSeconds = 15,
			hits = 8,
			yield = 9,
			-- what the Frozen Ice fits at 15 s apart, counted by tests/spec/harvest
			nodes = 9,
			respawnSeconds = 8100,
			dropPerFight = 0.3,
			kit = { "PfMarbleSpire" },
			chip = "stone",
			height = 7.2,
			stump = "PfMarbleSpire",
			stumpHeight = 2.9,
			burstColour = { 226, 224, 218 },
			action = "Mine",
			object = "Marble Column",
			tool = {
				mesh = 0,
				texture = "",
				kit = "PfPickaxe",
				lengthStuds = 2.57,
				-- (the pickaxe's handle runs along its own Z, the axe's along Y, so it is turned a quarter round to lie
				-- along the grip attachment; looked at in the MapWork play test 2026-12-02). The pickaxe's head is
				-- a bar across the end with a point at either side of it, and the second number is the roll about the
				-- handle: 91 degrees stands that bar upright, so a point is aimed straight down at the stone as the
				-- head falls (the owner, 2026-12-02: "khi mũi cuốc hạ xuống, mũi nhọn phải là điểm hướng xuống phía
				-- dưới"). Solved in the play test by searching the roll that stands the bar most nearly vertical.
				grip = { 0, 0, -0.95 },
				turn = { 90, 91, 0 },
				swing = "pick",
			},
		},
	},
}

-- The pasture's three paddocks, left to right (ConfigVillagePlan.Pasture and Paddocks). The owner, 2026-12-01: "trong
-- làng còn có 3 khu farm plot có thể dùng để chăn nuôi gia súc, sẽ có sản phẩm là thịt có thể dùng để nấu ăn". A
-- paddock is bought once with coins and then gives its meat on its own clock for good: the player walks out to its gate
-- and takes what is waiting, which is the interaction. `villageLevel` is where the paddock opens; it is never below the
-- kitchen level of the dish its meat cooks into (Config.Food.DishRarities), so a meat is never held before it can be
-- cooked.
--   kit            the Polyfork model of the animal (tools/blender/polyfork_kit.py, Config.PolyforkKit)
--   height         the real animal's height in metres, what the model is placed at (server/Pens)
--   animals        how many of them stand in the paddock
--   cycleSeconds   how long one meat takes
--   stackMax       how many wait at the gate before the clock stops, about two hours' worth: an idle player loses
--                  nothing over a session, but the pasture still has to be visited
-- How each animal walks about its paddock (client/PenAnimals; the owner, 2026-12-03: "gắn chuyển động cơ bản cho chúng
-- và chú ý để chúng chỉ đi lại trong khu vực riêng của chúng"):
--   walk           studs a second (a real hen ambles at about 0.5 m/s, a pig 0.7, a grazing cow 0.9)
--   steps          footfalls a second; the body rises once a footfall and sways once a stride
--   bob, sway      how far it rises (studs) and rolls (degrees) with its steps
--   dip            degrees it tips forward, standing, as it pecks or roots (0: it only looks about)
Config.Pens = {
	PromptRangeStuds = 12,
	-- how often a gate's sign is rewritten (the meat waiting there counts up while the player stands at it)
	RefreshSeconds = 2,
	-- where the animals may walk: the paddock's near strip, this many studs deep from its front fence (the hay and the
	-- trough stand from 26 on, server/VillageFarm, and the brook beyond), and this far clear of every fence
	WanderDepthStuds = 25,
	FenceGapStuds = 1.5,
	-- how long an animal stands between two walks (seconds, the least and the most)
	RestSeconds = { 2, 8 },
	Pens = {
		{
			animal = "Hen",
			kit = "PfHen",
			height = 0.65,
			meat = "poultry",
			dish = "henSkewer",
			villageLevel = 6,
			price = 800,
			animals = 4,
			cycleSeconds = 300,
			stackMax = 24,
			walk = 1.4,
			steps = 4,
			bob = 0.07,
			sway = 4,
			dip = 25,
		},
		{
			animal = "Pig",
			kit = "PfPig",
			-- (the shoulder of a real adult pig; at 1.1 the scale-checker read it as bulky as a cow, 2026-12-01)
			height = 0.9,
			meat = "pork",
			dish = "porkBun",
			villageLevel = 20,
			price = 15000,
			animals = 3,
			cycleSeconds = 600,
			stackMax = 12,
			walk = 2,
			steps = 3,
			bob = 0.06,
			sway = 3,
			dip = 4,
		},
		{
			animal = "Cow",
			kit = "PfCow",
			height = 1.46,
			meat = "beef",
			dish = "beefStew",
			villageLevel = 35,
			price = 600000,
			animals = 2,
			cycleSeconds = 1200,
			stackMax = 8,
			walk = 2.6,
			steps = 2.2,
			bob = 0.08,
			sway = 2,
			dip = 0,
		},
	},
}

-- Slimes choose a destination rather than receiving instantaneous food/energy effects.
Config.Brain = {
	CarryAmount = 3,
	ThinksPerTick = 4,
	MaxFriends = 3,
	NearbyStuds = 25,
	PlayerStuds = 30,
	-- a slime walking to the player follows them only while they stay this close: one who went far (into the Dungeon, out
	-- to a march) is not walked after across the world
	PlayerFollowStuds = 60,
	StopStuds = 4,
	SpotSpread = 4,
	SpotSpreadPlaces = 6,
	IdleSeconds = 6,
	Noise = 2,
	ErrandScore = 35,
	-- Added to every carrying errand whatever the trait (a full bin, a dish to put away, an egg to move): above the
	-- calm pastimes of any trait, so free slimes haul while things wait; only a bored playful or chatty slime may
	-- play or chat first (the owner, 2026-10-30: "many idle slimes but they do not take hauling jobs").
	ErrandUrgency = 70,
	EggScore = 45,
	BabyFoodScore = 52,
	PlayScore = 12,
	SocialScore = 10,
	DailyScore = 8,
	PlayerScore = 14,
	FunGain = 10,
	FunScore = 20,
	FriendGain = 2,
	FriendLoss = 1,
	Duration = {
		ghost = 20,
		sleep = 12,
		eat = 4,
		nursery = 8,
		court = 8,
		work = 10,
		carryBox = 3,
		carryKitchen = 3,
		carryDish = 3,
		carryEgg = 3,
		feedBaby = 4,
		playBaby = 8,
		walkBaby = 10,
		chat = 6,
		tag = 8,
		greet = 4,
		argue = 6,
		makeup = 6,
		watchFish = 8,
		flowers = 8,
		splash = 6,
		warm = 10,
		wander = 8,
		player = 5,
	},
	TraitWeights = {
		hardworking = { errands = 4, care = 1, play = 0.4, social = 0.7, daily = 0.7 },
		lazy = { errands = 0.3, care = 0.6, play = 0.6, social = 0.8, daily = 4 },
		playful = { errands = 0.2, care = 2, play = 5, social = 1.5, daily = 1 },
		shy = { errands = 1.2, care = 1.5, play = 0.8, social = 0.3, daily = 2 },
		chatty = { errands = 0.5, care = 1, play = 1.3, social = 6, daily = 0.7 },
		glutton = { errands = 2, care = 1.2, play = 0.5, social = 0.8, daily = 2 },
	},
}

Config.Needs = {
	Max = 100,
	Start = 100,
	-- Balanced for starter SPD, not the fastest possible worker.
	IdleFullnessPerMinute = 1.5,
	WorkFullnessPerMinute = 2.25,
	IdleEnergyPerMinute = 0.5,
	WorkEnergyPerMinute = 2,
	-- (was 5: a nap from Tired to Rested took 14 minutes, the longest wait of a fighting team; the owner, 2026-11-04)
	SleepEnergyPerMinute = 10,
	FunFallPerMinute = 0.5,
	BabyFactor = 0.5,
	WantsFood = 50,
	PairFullness = 60,
	Hungry = 25,
	HungryWorkFactor = 0.5,
	Tired = 20,
	Rested = 90,
}

-- Raw food kinds (the owner, 2026-10-30: several kinds of fish and vegetables with rarities, for recipes later).
-- `group` says where it comes from (fishing or the garden), `weight` is its share of one roll within its group
-- (a group's weights add up to 100, so a weight is a percent), `fullness` what a slime gains eating it raw, `crop` the
-- CropKit model prefix of a vegetable (Carrot4 is the ripe carrot). Ids `fish`, `carrot` and `cabbage` are the first
-- kinds and keep their saves; every other id is new. The model of a kind is ClientKit.Items.<id>.
local FoodKinds = {
	fish = { name = "Koi", group = "fish", rarity = "common", fullness = 25, weight = 40, topWeight = 25 },
	blueFish = { name = "Blue Fish", group = "fish", rarity = "common", fullness = 22, weight = 30, topWeight = 20 },
	trout = { name = "Trout", group = "fish", rarity = "uncommon", fullness = 28, weight = 18, topWeight = 30 },
	salmon = { name = "Salmon", group = "fish", rarity = "rare", fullness = 40, weight = 8, topWeight = 13 },
	pufferfish = { name = "Pufferfish", group = "fish", rarity = "rare", fullness = 40, weight = 3, topWeight = 7 },
	goldenCarp = { name = "Golden Carp", group = "fish", rarity = "epic", fullness = 60, weight = 1, topWeight = 5 },
	carrot = {
		name = "Carrot",
		group = "veg",
		rarity = "common",
		fullness = 20,
		weight = 30,
		topWeight = 23,
		crop = "Carrot",
	},
	cabbage = {
		name = "Cabbage",
		group = "veg",
		rarity = "common",
		fullness = 20,
		weight = 30,
		topWeight = 22,
		crop = "Cabbage",
	},
	tomato = {
		name = "Tomato",
		group = "veg",
		rarity = "uncommon",
		fullness = 24,
		weight = 18,
		topWeight = 17,
		crop = "Tomato",
	},
	corn = {
		name = "Corn",
		group = "veg",
		rarity = "uncommon",
		fullness = 28,
		weight = 12,
		topWeight = 13,
		crop = "Corn",
	},
	pumpkin = {
		name = "Pumpkin",
		group = "veg",
		rarity = "rare",
		fullness = 40,
		weight = 8,
		topWeight = 20,
		crop = "Pumpkin",
	},
	starfruit = {
		name = "Starfruit",
		group = "veg",
		rarity = "epic",
		fullness = 60,
		weight = 2,
		topWeight = 5,
		crop = "Starfruit",
	},
	-- The meat of the pasture's three paddocks (the owner, 2026-12-01: "3 khu farm plot có thể dùng để chăn nuôi gia
	-- súc, sẽ có sản phẩm là thịt có thể dùng để nấu ăn"). It is never rolled, so it carries no weight: one paddock
	-- gives one meat on its own clock (Config.Pens), and the kitchen's carriers fetch it like any other raw.
	poultry = { name = "Poultry", group = "meat", rarity = "uncommon", fullness = 30 },
	pork = { name = "Pork", group = "meat", rarity = "rare", fullness = 45 },
	beef = { name = "Beef", group = "meat", rarity = "epic", fullness = 65 },
}
local FishOrder = { "fish", "blueFish", "trout", "salmon", "pufferfish", "goldenCarp" }
local VegOrder = { "carrot", "cabbage", "tomato", "corn", "pumpkin", "starfruit" }
local MeatOrder = { "poultry", "pork", "beef" }
local FoodRaw: { [string]: number } = {}
local FoodRawOrder: { string } = {}
for _, list in { FishOrder, VegOrder, MeatOrder } do
	for _, id in list do
		FoodRaw[id] = (FoodKinds :: any)[id].fullness
		table.insert(FoodRawOrder, id)
	end
end

Config.Food = {
	Kinds = FoodKinds,
	FishOrder = FishOrder,
	VegOrder = VegOrder,
	MeatOrder = MeatOrder,
	Rarities = {
		common = { name = "Common", colour = "#7d6a55", order = 1 },
		uncommon = { name = "Uncommon", colour = "#3f9a38", order = 2 },
		rare = { name = "Rare", colour = "#2f7fd0", order = 3 },
		epic = { name = "Epic", colour = "#9a45c8", order = 4 },
		legendary = { name = "Legendary", colour = "#e0a020", order = 5 },
	},
	-- Cooking spices (the owner, 2026-11-15): bought at the Market for coins, kept in farm.spices apart from raw food (never
	-- eaten, never revive, not in the storehouse). A dish that needs one is cooked as a batch and cannot be sold.
	Spices = {
		honey = { name = "Wild Honey", rarity = "uncommon", price = 500 },
		truffle = { name = "Moon Truffle", rarity = "epic", price = 8000 },
		saffron = { name = "Golden Saffron", rarity = "legendary", price = 40000 },
	},
	SpiceOrder = { "honey", "truffle", "saffron" },
	SpiceCap = 99,
	SpiceBuyMax = 10,
	-- Dishes one cook of a spice dish puts in the box.
	SpiceBatch = 4,
	-- A slime that eats by itself does not take a buff dish while its buff has more than this share of its time left.
	RebuffShare = 0.1,
	-- Raw fullness by id and the order every store, bin and picker walks (derived from Kinds above).
	Raw = FoodRaw,
	RawOrder = FoodRawOrder,
	-- A vegetable's seedling, young and growing stages use these CropKit models (<prefix>1..3) when it has none of
	-- its own; only the ripe stage (<crop>4) is its own model.
	SproutCrop = "Cabbage",
	DishRarities = {
		common = { kitchenLevel = 1, percent = 4, buffSeconds = 600, cookSeconds = 120, price = 1000 },
		uncommon = { kitchenLevel = 8, percent = 6, buffSeconds = 660, cookSeconds = 150, price = 1100 },
		rare = { kitchenLevel = 20, percent = 9, buffSeconds = 780, cookSeconds = 200, price = 1300 },
		epic = { kitchenLevel = 35, percent = 12, buffSeconds = 900, cookSeconds = 300, price = 2000 },
		legendary = { kitchenLevel = 45, percent = 20, buffSeconds = 1500, cookSeconds = 360, price = 0 },
	},
	DefaultRecipe = "grilledFish",
	CookReservePerSlime = 1,
	Dishes = {
		grilledFish = {
			name = "Grilled Fish",
			ingredients = { fish = 2 },
			stat = "attack",
			fullness = 60,
			rarity = "common",
		},
		veggieStew = {
			name = "Veggie Stew",
			ingredients = { carrot = 2, cabbage = 1 },
			stat = "defence",
			fullness = 65,
			rarity = "common",
		},
		blueFishSkewer = {
			name = "Blue Fish Skewer",
			ingredients = { blueFish = 2 },
			stat = "speed",
			fullness = 60,
			rarity = "common",
		},
		fishVegSoup = {
			name = "Fish and Veggie Soup",
			ingredients = { fish = 1, carrot = 1, cabbage = 1 },
			stat = "hp",
			fullness = 90,
			rarity = "common",
		},
		bakedTrout = {
			name = "Baked Trout",
			ingredients = { trout = 1, fish = 1 },
			stat = "attack",
			fullness = 70,
			rarity = "uncommon",
		},
		cornChowder = {
			name = "Corn Chowder",
			ingredients = { corn = 1, cabbage = 1, carrot = 1 },
			stat = "defence",
			fullness = 85,
			rarity = "uncommon",
		},
		sweetCornSalad = {
			name = "Sweet Corn Salad",
			ingredients = { corn = 1, tomato = 1 },
			stat = "speed",
			fullness = 70,
			rarity = "uncommon",
		},
		tomatoFishStew = {
			name = "Tomato Fish Stew",
			ingredients = { tomato = 1, blueFish = 1 },
			stat = "hp",
			fullness = 75,
			rarity = "uncommon",
		},
		salmonSteak = {
			name = "Salmon Steak",
			ingredients = { salmon = 1, tomato = 1 },
			stat = "attack",
			fullness = 80,
			rarity = "rare",
		},
		pumpkinStew = {
			name = "Pumpkin Stew",
			ingredients = { pumpkin = 1, corn = 1 },
			stat = "defence",
			fullness = 85,
			rarity = "rare",
		},
		pufferfishRolls = {
			name = "Pufferfish Rolls",
			ingredients = { pufferfish = 1, cabbage = 1 },
			stat = "speed",
			fullness = 80,
			rarity = "rare",
		},
		salmonPumpkinBisque = {
			name = "Salmon Pumpkin Bisque",
			ingredients = { salmon = 1, pumpkin = 1 },
			stat = "hp",
			fullness = 100,
			rarity = "rare",
		},
		goldenCarpFeast = {
			name = "Golden Carp Feast",
			ingredients = { goldenCarp = 1, salmon = 1 },
			stat = "attack",
			fullness = 100,
			rarity = "epic",
		},
		starfruitGlazedPuffer = {
			name = "Starfruit Glazed Puffer",
			ingredients = { starfruit = 1, pufferfish = 1 },
			stat = "defence",
			fullness = 100,
			rarity = "epic",
		},
		starfruitTart = {
			name = "Starfruit Tart",
			ingredients = { starfruit = 1, pumpkin = 1 },
			stat = "speed",
			fullness = 100,
			rarity = "epic",
		},
		goldenBanquet = {
			name = "Golden Banquet",
			ingredients = { goldenCarp = 1, starfruit = 1 },
			stat = "hp",
			fullness = 100,
			rarity = "epic",
		},
		-- Spice dishes: a spice among the ingredients. A Lasting dish carries its own numbers (percent, buffSeconds,
		-- kitchenLevel, cookSeconds) over its rarity row (Food.dishValue) and lifts all four stats.
		lastingStew = {
			name = "Lasting Stew",
			ingredients = { honey = 1, trout = 1, carrot = 1 },
			stat = "all",
			fullness = 90,
			rarity = "uncommon",
			percent = 3,
			buffSeconds = 3600,
			kitchenLevel = 10,
			cookSeconds = 240,
		},
		lastingStewII = {
			name = "Grand Lasting Stew",
			ingredients = { truffle = 1, salmon = 1, pumpkin = 1 },
			stat = "all",
			fullness = 90,
			rarity = "epic",
			percent = 5,
			buffSeconds = 5400,
			kitchenLevel = 25,
			cookSeconds = 240,
		},
		goldenCarpRoyale = {
			name = "Golden Carp Royale",
			ingredients = { goldenCarp = 1, salmon = 1, saffron = 1 },
			stat = "attack",
			fullness = 100,
			rarity = "legendary",
		},
		saffronPufferCrown = {
			name = "Saffron Puffer Crown",
			ingredients = { starfruit = 1, pufferfish = 1, saffron = 1 },
			stat = "defence",
			fullness = 100,
			rarity = "legendary",
		},
		saffronStarTart = {
			name = "Saffron Star Tart",
			ingredients = { starfruit = 1, pumpkin = 1, saffron = 1 },
			stat = "speed",
			fullness = 100,
			rarity = "legendary",
		},
		saffronBanquet = {
			name = "Saffron Banquet",
			ingredients = { goldenCarp = 1, starfruit = 1, saffron = 1 },
			stat = "hp",
			fullness = 100,
			rarity = "legendary",
		},
		-- The pasture's meat dishes (the owner, 2026-12-01). Each is of the rarity whose kitchen level matches the
		-- paddock that feeds it (Config.Pens), so a player never holds a meat he cannot cook yet.
		henSkewer = {
			name = "Hen Skewer",
			ingredients = { poultry = 2, carrot = 1 },
			stat = "speed",
			fullness = 70,
			rarity = "common",
		},
		porkBun = {
			name = "Pork Bun",
			ingredients = { pork = 1, cabbage = 1 },
			stat = "defence",
			fullness = 85,
			rarity = "rare",
		},
		beefStew = {
			name = "Beef Stew",
			ingredients = { beef = 1, pumpkin = 1, carrot = 1 },
			stat = "attack",
			fullness = 95,
			rarity = "epic",
		},
	},
	DishOrder = {
		"grilledFish",
		"veggieStew",
		"blueFishSkewer",
		"henSkewer",
		"fishVegSoup",
		"bakedTrout",
		"cornChowder",
		"sweetCornSalad",
		"tomatoFishStew",
		"lastingStew",
		"lastingStewII",
		"salmonSteak",
		"pumpkinStew",
		"pufferfishRolls",
		"porkBun",
		"salmonPumpkinBisque",
		"goldenCarpFeast",
		"beefStew",
		"starfruitGlazedPuffer",
		"starfruitTart",
		"goldenBanquet",
		"goldenCarpRoyale",
		"saffronPufferCrown",
		"saffronStarTart",
		"saffronBanquet",
	},
	Start = { fish = 10, carrot = 10 },
	StorehouseBase = 100,
	StorehousePerLevel = 20,
	FridgeBase = 20,
	FridgePerLevel = 4,
	CounterCapacity = 10,
}

Config.Work = {
	Areas = { "fishing", "garden", "kitchen", "training" },
	SlotLevels = { 11, 21, 31 },
	BaseSlots = 1,
	BoxCapacity = 10,
	-- (training 90 -> 180, the owner 2026-11-16: stats rose too fast; half the speed; 180 -> 540, the owner
	-- 2026-11-27: still too fast, three times the time, and it trains only while its owner plays: VillageSim)
	CycleSeconds = { fishing = 60, garden = 240, kitchen = 120, training = 540 },
	CycleLevelFactor = 0.99,
	FishingYield = 1,
	SpeedBonusPerSpd = 0.05,
	SpeedBonusMax = 3,
	GardenPlotCount = 20,
	GardenMaxPlotCount = 60,
	-- Crop plots in one bed; each gardener tends its own beds (GardenPlots.choose).
	GardenPlotsPerBed = 10,
	GardenStageSeconds = 75,
	GardenDryGrowthFactor = 0.15,
	GardenWaterBoostSeconds = 12,
	-- Six tending actions per harvest: 3600 / (6 * 13.5) ~= 44 vegetables/hour, near the old 45.
	GardenActionSeconds = 13.5,
	FishCastSeconds = 3,
	FishReelSeconds = 3,
	WorkDropSeconds = 2,
	GardenCropScaleStart = 0.78,
	GardenCropGrowSteps = 5,
	GardenCropGrowStepSeconds = 0.06,
	GardenCropLift = 0.2,
	-- A crop stands on its bed: the soil is found by a ray from GardenSoilProbeUp above the marker down
	-- GardenSoilProbeDown below it, and the crop's lowest point goes GardenCropSink into it.
	GardenSoilProbeUp = 1.5,
	GardenSoilProbeDown = 4,
	GardenCropSink = 0.05,
	WorkToolOffset = 0.55,
	WorkRodTiltDegrees = 26,
	WorkHoeTiltDegrees = 40,
	WorkWaterTiltDegrees = 70,
	WorkBobHz = 1.2,
	WorkBobStuds = 0.12,
	WorkShakeHz = 2.6,
	WorkShakeDegrees = 14,
	WorkDropsPerWater = 3,
	WorkWaterDropTexture = "rbxasset://textures/particles/sparkles_main.dds",
	WorkWaterDropColour = { 130, 205, 255 },
	WorkWaterDropSize = 0.14,
	WorkWaterDropLifetime = 0.4,
	WorkWaterDropSpeed = 1.6,
	WorkWaterDropGravity = 5,
	WorkDropDistance = 0.65,
	WorkToolScale = 0.55,
	KitchenYield = 1,
}

-- Short, client-only construction reveal. The server changes gameplay immediately;
-- clients fade changed stage pieces into view, with a focused celebration on the upgraded area.
Config.UpgradeFx = {
	Tag = "AreaUpgradeReveal",
	PartAttribute = "UpgradeFxPart",
	-- the biggest changed pieces fade in; anything past this just appears (too small to notice)
	MaxChangedParts = 150,
	OutlinedParts = 6,
	BurstMaxStuds = 24, -- wider and the sparkles thin out to specks at the play camera (seen in play)
	ClientSettleSeconds = 0.25,
	ViewDistanceStuds = 175,
	MaxEventAgeSeconds = 8,
	JoinGraceSeconds = 0.5,
	RevealSeconds = 1.35,
	RevealStaggerSeconds = 0.95,
	OutlineSeconds = 2.2,
	-- (long enough to read the line of what the level gives, Config.Pads.Gives)
	MessageSeconds = 3.6,
	MessageHeightStuds = 5,
	MessageRiseStuds = 3,
	MessageWidthPixels = 340,
	MessageHeightPixels = 130,
	ScreenBaseY = 900,
	ScreenMin = 0.7,
	ScreenMax = 1.3,
	SparkleCount = 90,
	SparkleSecondCount = 40,
	EraStepLevels = 10,
	FirstEraUpgradeLevel = 11,
	EraSparkleMultiplier = 1.8,
	SparkleSecondDelay = 0.55,
	SparkleLifetimeMin = 0.75,
	SparkleLifetimeMax = 1.35,
	SparkleSpeedMin = 8,
	SparkleSpeedMax = 16,
	SparkleAccelerationY = -12,
	SparkleSize = 1.1,
	DustCount = 24,
	DustSizeStart = 3,
	DustSizeEnd = 8,
	DustTransparency = 0.3,
	DustLifetimeMin = 1,
	DustLifetimeMax = 1.6,
	DustSpeedMin = 4,
	DustSpeedMax = 8,
	FxLifetimeSeconds = 4,
	Dust = { 240, 232, 214 },
	Gold = { 255, 211, 105 },
	Cream = { 255, 247, 220 },
	Shadow = { 55, 34, 24 },
}

Config.Training = {
	Base = 0.60,
	Soft = 10,
	ChancePerLevel = 1 / 49,
	Gain = 1,
	HpGain = 10,
}

-- ===== Upgrade pads and work places (the owner, 2026-10-29, docs/GAMEPLAY.md §10) =====
Config.Pads = {
	-- Area upgrades now spend actual coins, following the anchored village price progression.
	FreeUpgrades = false,
	Radius = 2.4, -- studs; the pad's disc
	StandHeight = 6, -- a player this far above the ground still stands on it
	CheckSeconds = 0.1,
	-- where each pad stands: x, z in the area's own frame, beside the path near the entrance
	Spots = {
		-- (moved clear of props and off the paths, the owner 2026-10-29: the garden pad overlapped a bench;
		-- checked at levels 1, 21 and 41 with tools/map/probe_pads.luau)
		-- (2026-10-30, the village scale: beside the 14-stud paths; checked at level 1 only, 21 and 41 in phase C)
		fishing = { -14, -26 },
		garden = { 8, -23 },
		pantry = { 9.5, -18 },
		kitchen = { 10.5, -20 }, -- (the kitchen and training ground spread inside too, 2026-10-30)
		training = { 8.5, -24.5 },
		breeding = { 15, -24 },
	},
	-- What an upgrade of each area does, shown under the pad's price and with the level-up title (the owner,
	-- 2026-11-04: players should know why they upgrade). Workers come at Config.Work.SlotLevels, nests at
	-- Config.Breeding.SlotLevels; work is CycleLevelFactor faster a level; rarer fish and vegetables from Food.roll.
	Gives = {
		-- (short enough for one line over a pad at the play camera, seen 2026-11-04)
		fishing = "Faster fishing, rarer fish",
		garden = "Faster crops, rarer veggies",
		kitchen = "Faster cooking, new recipes",
		training = "Faster training, bigger gains",
		pantry = "More storage, bigger vault",
		breeding = "Faster eggs, rarer babies",
	},
}

Config.WorkPlaces = {
	BinCapacity = 10, -- fish, or vegetables of any kind, a bin shows
	-- the bins outside the pond and the garden, beside the path: x, z in the area's frame, turn in degrees
	FishBin = { 12.4, -26.7, 0 }, -- (the pond of the village scale, spread by 1.3)
	-- (the garden's stands inside its fence, right of the gate: the owner, 2026-11-23, the yard takes in the whole
	-- build; at -7.5, -17.5 it stood outside the gate)
	VegBin = { 11, -8.5, 0 },
	-- the fourth fishing place: a blue-grey boulder on the pond's bank (x, z in the pond's frame, its real
	-- height, the widest it may be); the kit model and its tint
	FishRock = { x = -25.4, z = 7.8, height = 3.4, width = 7, model = "WideBoulder", tint = { 112, 148, 200 } },
	-- the dock's first place stands this many studs in from its far end (the second is mid-dock); the pier's
	-- place, at its end (pond frame)
	DockEndInset = 1.0,
	-- the garden: how far the four places stand off the beds' edges, and the side ones shifted along the beds
	GardenGap = 2.2,
	GardenSideShift = 4,
	PierPlace = { x = 19.8, z = -0.5 },
}

-- ===== The Goo Valley map (docs/MAP.md) =====
-- (owned by Layout and the map builder). Studs; the valley centre is the origin.

Config.Map = {
	-- The height of the terrain's surface on flat ground. Terrain voxels are 4 studs with centres on
	-- multiples of 4, so a floor filled up to y = 0 shows its surface at y = 2 (measured by raycast,
	-- 2026-10-27). Everything that stands on the ground is placed from this height.
	GroundY = 2,
	-- Home plots on the rim; the Market takes one more rim slot (north).
	PlotCount = 8,
	-- The village scale (docs/VILLAGE_SCALE.md, the owner 2026-10-30: "double the area, sized to the slime"). The
	-- standard slime at scale 1, and the clearances every builder keeps from it.
	SlimeWidth = 3.5,
	SlimeHeight = 3,
	-- The village paths keep the owner's 6 studs (2026-10-30: "narrow the paths back to the size they had
	-- before"); slimes pass each other on the lawn beside them. The plaza's round paving has this radius.
	PathWidth = 6,
	MainPathWidth = 6,
	PlazaRadius = 16,
	-- Free ground in front of a work place, nest, incubator, bin, seat or door; between two props; corner turns.
	WorkFront = 7,
	PropGap = 7,
	TurnRadius = 7,
	-- The least open lane between two neighbouring plots on the rim.
	PlotLane = 40,
	-- Distance from the centre to the middle of each rim slot.
	RimRadius = 500,
	-- A home plot is a square this wide (a 3x3 grid of areas, 130 a cell). It was 160, then 228; the owner,
	-- 2026-11-17: the houses grew about twice as big and "the plot grows with its house" (docs/VILLAGE_SCALE.md §6).
	PlotSize = 390,
	-- How far (studs) an area stands from the middle of its cell toward the plot's middle (Layout.plotAreaFacing). A
	-- corner cell closes to the fence's corner behind it, so a grown house there needs its room in front (the owner,
	-- 2026-11-17: no big house squeezed into its old ground): the pond with the Boathouse behind it, and the Garden.
	-- Areas not named stand at the middle of their cell. (2026-11-23, the owner: the yard takes in the whole build. The
	-- Garden's and the Training Hall's back fences moved out past their largest halls, and both areas moved in so
	-- their fences' back corners stay 2.5 inside the plot's wall, 1.5 clear of its pillars and planters; at 12 and 0
	-- they crossed it by 1 and 3.6.)
	AreaPull = { fishing = 60, garden = 23, training = 20 },
	-- The Market's footprint (across the rim, along the radius).
	MarketWidth = 200,
	MarketDepth = 160,
	-- The flat valley floor; hills rise beyond it.
	FloorRadius = 690,
	HillOuterRadius = 830,
	HillHeight = 80,
	-- The ring road joining every plot and the Market.
	RingRoadRadius = 356,
	RingRoadWidth = 24,
	-- The Wild Garden and its Heart (World Boss clearing) with two Duel Rings at its edge.
	WildRadius = 334,
	HeartRadius = 64,
	DuelRingRadius = 14,
	DuelRingDistance = 108,
	-- No z-fighting (src/server/ZFight.luau): top faces closer than ZFightTolerance that overlap by more than
	-- ZFightEdge in plan flicker; the smaller part rises by ZFightStep (up to ZFightPasses times). ZFightCell is
	-- the plan grid of the search.
	ZFightTolerance = 0.02,
	ZFightEdge = 0.01,
	ZFightStep = 0.03,
	ZFightPasses = 12,
	ZFightCell = 8,
	-- Rocks rest on the ground (src/server/RockSeat.luau): under the edge of a rock the ground is looked for from
	-- RockProbeUp above its base to RockProbeDown below; it sinks RockBury into it, at most RockMaxSink, and
	-- moves toward higher ground in rings RockShiftStep apart (RockShiftSteps rings) when that is not enough.
	RockProbeUp = 1,
	RockProbeDown = 8,
	RockBury = 0.25,
	RockMaxSink = 1.2,
	RockMaxBuried = 0.6,
	RockShiftStep = 0.5,
	RockShiftSteps = 8,
	RockSeatTolerance = 0.05,
}

-- ===== Frame cost on phones (src/client/EffectsLod.client.luau, tools/build_publish.luau) =====
Config.Perf = {
	-- The world's particle emitters and lights (fires, fountain, lamps; under Workspace.Map) draw only this near the
	-- camera. Measured 2026-11-04: scripts take under 1 ms a frame, but every plot's fires and lamps stayed on at any
	-- distance, and big soft smoke particles are what phones pay for most.
	EmitterStuds = 170,
	LightStuds = 150,
	-- How often a second the distances are looked at again.
	CheckHz = 4,
	-- In the place that goes to players, parts smaller than this (the length of their size) cast no shadow.
	SmallShadowStuds = 6,
}

-- ===== The Market (docs/MAP.md 1.3; the owner, 2026-11-02: one slime buyer, one VIP counter, one leaderboard) =====
-- Spots are local to Layout.marketFrame() (turn them into world positions with Layout.marketPoint): x across the square,
-- z along the radius. The frame looks at the valley centre, so -z is the front (the open side towards the valley) and +z the
-- back (towards the valley's edge); +x is the left of someone walking in from the valley. The prompts and the landing
-- stand at these spots whether or not the scene artist's models are there yet. The square is Map.MarketWidth x MarketDepth.
Config.Market = {
	-- The square (the owner, 2026-11-05: tidy): a round plaza on the fountain, five places on one circle of about 56 round it, each
	-- facing the fountain: the buyer front left, the VIP counter front right, the Blacksmith back left, the Dungeon portal back right
	-- (Config.Dungeon.Portal.Market), the board at the back in the middle; the way in at the front. tools/map/build_market.luau
	-- keeps a copy of these numbers: change both.
	-- Where quick travel lands: on the way in, in front of the plaza, facing the back.
	Landing = { x = 0, z = -56 },
	-- The slime buyer's counter (left) and the VIP counter (right), 60 degrees either side of the way in.
	Buyer = { x = 48, z = -28 },
	Vip = { x = -48, z = -28 },
	-- The leaderboard, at the back in the middle.
	Board = { x = 0, z = 62 },
	-- The Blacksmith (docs/SMITHY.md §6), back left, 120 degrees from the way in, facing the fountain (tools/map/build_smithy.luau).
	Smithy = { x = 48, z = 28 },
	-- What the scene artist names things in workspace.Map.Market (the board's picture goes on its part ScreenName).
	Model = "Market",
	BuyerModel = "SlimeBuyer",
	VipModel = "VipStall",
	BoardModel = "Leaderboard",
	SmithyModel = "Blacksmith",
	ScreenName = "Screen",
	-- How close the VIP counter's prompt shows and its sheet stays open (the buyer's are Zombies.ShopRangeStuds).
	VipRangeStuds = 40,
	-- How close the Blacksmith's prompt shows and its sheet stays open; the server takes a craft within this plus Slack.
	SmithyRangeStuds = 30,
	SmithyRangeSlackStuds = 12,
}

-- Quick travel (src/server/QuickTravel.luau): the HUD's Home and Market buttons.
Config.Travel = {
	-- One move per player this often.
	CooldownSeconds = 3,
	-- A character lands this high above the ground and drops.
	LiftStuds = 4,
	-- Home lands this far inside the plot's front edge, in the gate's opening, facing in.
	HomeInsideStuds = 12,
}

-- Robux goods of the VIP counter (docs/MONETIZATION.md §2: the owner approved this list and these prices on 2026-11-06; a
-- new product or a changed price is asked again, skill robux-products). ONE table holds everything sold: `kind` is "pass"
-- (a game pass, owned for ever, asked of Roblox) or "product" (a developer product, bought again and again, delivered on its
-- receipt). `id` is the Creator Hub id; 0 means it does not exist there yet: the shop shows SOON and the server refuses to
-- prompt for it. `name` is the Hub name (no digits: they are filtered); `label` is the card's title when it may hold digits.
-- What a good does is read from its own fields (shared/Products.grant, shared/Boosts):
--   luck = n        Perm Luck label x n (only the highest owned counts)         teams = n   Extra Team passes: +n team
--   vip = true      the VIP pass                                                slots = n   Bigger Ranch: +n slime slots
--   requires = key  can be bought only with that pass owned
--   gold = n        coins = n x Rewards.coinBase (the village's cheapest next upgrade); never multiplied by a boost
--   spins = n       n wheel spins into the bank (a paid random item: hidden where PolicyService restricts them)
--   potion = kind, minutes   "luck" | "gold" | "hatch" potion for that long, added to the time left
--   effect = "energy" | "hatchAll" | "reroll" | "saver"   an act on the farm
--   starter = { gold, spins, luckMinutes, items }        the Starter Pack, once an account
--   vault = true    the Big Vault pass: the vault x VaultCapFactor, offline time VaultOfflineSeconds
--   bundle = { key, ... }   every good named, granted at once (Boost Trio); its "Save n%" is from their prices
export type Product = {
	key: string,
	name: string,
	label: string?,
	icon: string,
	price: number,
	kind: string,
	id: number,
	luck: number?,
	vip: boolean?,
	teams: number?,
	slots: number?,
	requires: string?,
	gold: number?,
	spins: number?,
	potion: string?,
	minutes: number?,
	effect: string?,
	starter: { gold: number, spins: number, luckMinutes: number, items: { { kind: string, id: string, count: number } } }?,
	vault: boolean?,
	bundle: { string }?,
}

Config.Robux = {
	-- A test switch, OFF in anything committed. Studio only: a "buy" request hands the good out through the same function as
	-- a real receipt (shared/Products.redeem, server/Purchases.deliver), without Roblox and for any id, and logs the grant.
	TestGrant = false,
	-- A client may ask for a purchase prompt this often (seconds).
	PromptGapSeconds = 1.5,
	-- A receipt that arrives while the save is still loading waits this long for it before Roblox is told to ask again.
	ReceiptWaitSeconds = 20,
	-- A save keeps the last this many receipt ids (Roblox repeats a receipt only until it is granted, so old ones go).
	ReceiptsKept = 200,
	-- Game passes are asked of Roblox at joining: PassTries times, PassRetrySeconds apart (UserOwnsGamePassAsync can fail); a
	-- pass bought in the game is granted from the server's purchase event (clients cannot fire it).
	PassTries = 3,
	PassRetrySeconds = 4,
	-- What the server publishes on each player (attributes) is looked at this often.
	RefreshSeconds = 2,
	-- The boosts (docs/MONETIZATION.md §2). VIP pays 1.5 x on coins EARNED (fights, slime and dish sales, rewards; never
	-- Robux gold), the Gold Potion 2 x; they multiply. Eggs hatch VIP x faster and Hatch Potion x faster (incubation time,
	-- its floor kept). The luck labels are Config.Luck.
	CoinFactorVip = 1.5,
	CoinFactorPotion = 2,
	HatchFactorVip = 1.5,
	HatchFactorPotion = 2,
	-- The Big Vault pass (approved 2026-11-27): the vault holds this many times what the pantry's level gives
	-- (Village.farmCoinCap), and the village keeps working this long while its owner is away (Config.Village.OfflineCapSeconds
	-- without it).
	VaultCapFactor = 2,
	VaultOfflineSeconds = 16 * 60 * 60,
	-- The gold [VIP] chat tag and the small VIP badge (the Player attribute Vip, client/VipTag).
	VipTag = { Text = "[VIP]", Colour = "FFC83D" },
	Products = {
		-- ===== game passes =====
		{ key = "vip", name = "VIP", icon = "vip", price = 249, kind = "pass", id = 2098194962, vip = true },
		{
			key = "luck2",
			name = "Lucky Clover",
			label = "Luck x2",
			icon = "luck_clover",
			price = 19,
			kind = "pass",
			id = 2098650917,
			luck = 2,
		},
		{
			key = "luck4",
			name = "Lucky Horseshoe",
			label = "Luck x4",
			icon = "luck_horseshoe",
			price = 59,
			kind = "pass",
			id = 2100450873,
			luck = 4,
		},
		{
			key = "luck8",
			name = "Lucky Star",
			label = "Luck x8",
			icon = "luck_star",
			price = 159,
			kind = "pass",
			id = 2099568890,
			luck = 8,
		},
		{
			key = "team5",
			name = "Extra Team",
			icon = "team_slot",
			price = 99,
			kind = "pass",
			id = 2100108908,
			teams = 1,
		},
		{
			key = "team6",
			name = "Extra Team Plus",
			icon = "team_slot_plus",
			price = 149,
			kind = "pass",
			id = 2099256899,
			teams = 1,
			requires = "team5",
		},
		{
			key = "ranch",
			name = "Bigger Ranch",
			icon = "ranch_slot",
			price = 79,
			kind = "pass",
			id = 2099376989,
			slots = 50,
		},
		-- (the three below approved by the owner on 2026-11-27, docs/MONETIZATION.md §7)
		{
			key = "ranch2",
			name = "Bigger Ranch Plus",
			icon = "ranch_slot_plus",
			price = 129,
			kind = "pass",
			id = 2100186876,
			slots = 50,
			requires = "ranch",
		},
		{
			key = "vault",
			name = "Big Vault",
			icon = "big_vault",
			price = 99,
			kind = "pass",
			id = 2099874924,
			vault = true,
		},
		-- ===== developer products =====
		{
			key = "goldPouch",
			name = "Pouch of Gold",
			icon = "gold_pouch",
			price = 29,
			kind = "product",
			id = 3736775180,
			gold = 2,
		},
		{
			key = "goldSack",
			name = "Sack of Gold",
			icon = "gold_sack",
			price = 89,
			kind = "product",
			id = 3736775224,
			gold = 7,
		},
		{
			key = "goldChest",
			name = "Chest of Gold",
			icon = "gold_chest",
			price = 199,
			kind = "product",
			id = 3736775241,
			gold = 18,
		},
		{
			key = "goldVault",
			name = "Vault of Gold",
			icon = "gold_vault",
			price = 499,
			kind = "product",
			id = 3736775254,
			gold = 50,
		},
		{ key = "spin1", name = "Lucky Spin", icon = "spin", price = 25, kind = "product", id = 3736775270, spins = 1 },
		{
			key = "spin5",
			name = "Spin Bundle",
			icon = "spin_bundle",
			price = 99,
			kind = "product",
			id = 3736775291,
			spins = 5,
		},
		{
			key = "spin12",
			name = "Spin Crate",
			icon = "spin_crate",
			price = 199,
			kind = "product",
			id = 3736775303,
			spins = 12,
		},
		{
			key = "luckPotion",
			name = "Luck Potion",
			icon = "potion_luck",
			price = 29,
			kind = "product",
			id = 3736775314,
			potion = "luck",
			minutes = 30,
		},
		{
			key = "goldPotion",
			name = "Gold Potion",
			icon = "potion_gold",
			price = 29,
			kind = "product",
			id = 3736775326,
			potion = "gold",
			minutes = 30,
		},
		{
			key = "hatchPotion",
			name = "Hatch Potion",
			icon = "potion_hatch",
			price = 19,
			kind = "product",
			id = 3736775366,
			potion = "hatch",
			minutes = 30,
		},
		{
			key = "boostTrio",
			name = "Boost Trio",
			icon = "boost_trio",
			price = 59,
			kind = "product",
			id = 3736775380,
			bundle = { "luckPotion", "goldPotion", "hatchPotion" },
		},
		{
			key = "energyDrink",
			name = "Energy Drink",
			icon = "energy_drink",
			price = 19,
			kind = "product",
			id = 3736775390,
			effect = "energy",
		},
		{
			key = "hatchAll",
			name = "Hatch All Now",
			icon = "hatch_now",
			price = 19,
			kind = "product",
			id = 3736775402,
			effect = "hatchAll",
		},
		{
			key = "questReroll",
			name = "Quest Reroll",
			icon = "quest_reroll",
			price = 9,
			kind = "product",
			id = 3736775426,
			effect = "reroll",
		},
		{
			key = "streakSaver",
			name = "Streak Saver",
			icon = "streak_saver",
			price = 19,
			kind = "product",
			id = 3736775438,
			effect = "saver",
		},
		{
			key = "starterPack",
			name = "Starter Pack",
			icon = "starter_pack",
			price = 49,
			kind = "product",
			id = 3736775452,
			starter = {
				gold = 7,
				spins = 5,
				luckMinutes = 60,
				items = { { kind = "material", id = "ore", count = 5 } },
			},
		},
	} :: { Product },
}

-- The leaderboard of the Market (src/server/Leaderboard.luau, LeaderboardStore, shared/Leaderboard, and the client's
-- LeaderboardScreen): the top Rows slimes of the whole game by level, one per player.
Config.Leaderboard = {
	-- Few rows, so the letters read from across the square on a phone.
	Rows = 6,
	-- The OrderedDataStore holds each player's best score, the second store the names that go with it (a score is one number).
	ScoreStore = "GooLineage_Board_v1",
	NameStore = "GooLineage_BoardNames_v1",
	-- score = level * TimeScale + (TimeScale - 1 - the second that level was first seen): higher level first, earlier first.
	TimeScale = 10_000_000_000,
	-- A player's best is sent when it improved, at most this often, and when they leave.
	WriteGapSeconds = 60,
	-- The server looks for bests to send this often, reads the top this often, and re-reads the players here this often.
	WriteCheckSeconds = 10,
	ReadSeconds = 60,
	LiveSeconds = 5,
	-- Leaving writes may use this long at shutdown.
	ShutdownSeconds = 15,
	-- Names longer than this are cut; empty ones become the fallbacks.
	MaxNameLength = 24,
	FallbackPlayer = "Player",
	FallbackSlime = "Slime",
	-- A Studio play test keeps the board in memory. Switch on only to try the real store from Studio (never commit it on).
	StudioUsesRealStore = false,
	-- Published for the clients: ReplicatedStorage.<Folder> with attributes Row1..RowN ("player<TAB>slime<TAB>level").
	Folder = "Leaderboard",
	-- The screen: the face of the Screen part it is drawn on, canvas pixels per stud of that face, and its words.
	Face = "Front",
	PixelsPerStud = 40,
	Title = "Top Slimes",
	Empty = "No slimes yet",
	-- The title takes this share of the canvas height; the letters grow to fill their row between these sizes; a missing
	-- screen is looked for this often (seconds).
	TitleShare = 0.14,
	TextMin = 8,
	TextMax = 96,
	ScreenLookSeconds = 3,
}

-- ===== The owner's admin panel (src/server/Admin.luau; the owner, 2026-12-01) =====
Config.Admin = {
	-- The only accounts the panel answers (Mue_you). Checked on the server at every call.
	UserIds = { 2366260872 },
	-- RemoteFunction name in ReplicatedStorage.Remotes; the admin's own Player attribute that tells the client to show the button.
	Remote = "Admin",
	Attribute = "IsAdmin",
	-- A call is refused when it comes sooner than this after the last one (seconds).
	GapSeconds = 0.3,
	-- Gifts wait in GiftStore under the target's UserId until they are applied and saved; Topic carries the "apply now" message
	-- to the server holding the player. EventStore holds the events the admin started (every server reads it, so a server that
	-- starts later joins in and a missed message heals) and is read every EventPollSeconds.
	GiftStore = "GooLineage_AdminGifts_v1",
	EventStore = "GooLineage_AdminEvents_v1",
	Topic = "GooLineage_Admin",
	EventPollSeconds = 30,
	-- A queue holds at most this many gifts a player; a save remembers the ids of the last GiftIdsKept applied gifts.
	QueueMax = 50,
	GiftIdsKept = 200,
	-- A server looks at the queues of its players this often as well (a gift whose message was lost).
	QueueCheckSeconds = 60,
	-- The most one gift may hold.
	Max = { coins = 1_000_000_000, spins = 100, minutes = 1440, potions = 20, material = 1000 },
	-- Admin events run at most this long (minutes).
	EventMaxMinutes = 720,
	-- Published on the receiving player: JSON { id, text, parts = { { kind, id, count } } }, a new one for each applied gift.
	NoticeAttribute = "AdminGiftNotice",
	NoticeText = "A gift from the game owner!",
	-- The panel (client/UiAdmin): the edge button's picture, the sheet's greatest size, the minutes an event button starts, and
	-- the gift's amount fields (field = the gift's key, icon = a Config.Ui.Icons name).
	Panel = {
		Icon = "admin_tools",
		Width = 560,
		Height = 600,
		EventMinutes = { 15, 30, 60, 120 },
		Fields = {
			{ field = "coins", icon = "coins" },
			{ field = "spins", icon = "spin" },
			{ field = "luck", icon = "potion_luck" },
			{ field = "gold", icon = "potion_gold" },
			{ field = "hatch", icon = "potion_hatch" },
			{ field = "mutation", icon = "potion_mutation" },
			{ field = "stat", icon = "potion_stat" },
		},
		-- The two events: the Events key, the picture and the word on its row.
		Events = {
			{ event = "rainbow", icon = "rainbow_hour", text = "Rainbow Hour", clock = "RainbowUntil" },
			{ event = "fastHatch", icon = "fast_hatch", text = "Fast Hatch", clock = "FastHatchUntil" },
		},
	},
}

-- ===== The Market's highscore boards (src/server/Highscores.luau; the owner, 2026-12-01) =====
-- Same stores and rules as Config.Leaderboard: one row a player, the top Config.Leaderboard.Rows, memory in Studio. Published:
-- ReplicatedStorage.<Folder> with attributes Title, Count and Row1..RowN ("player<TAB>score").
Config.Highscores = {
	-- A player's score is sent when it grew, at most this often, and when they leave.
	WriteGapSeconds = 60,
	WriteCheckSeconds = 10,
	ReadSeconds = 60,
	LiveSeconds = 5,
	ShutdownSeconds = 15,
	Empty = "No scores yet",
	-- Each board is its own honour monument (the owner's Tripo models from art/concepts/honor_boards, cleaned in
	-- tools/blender/honor_boards.py; the owner, 2026-12-01), loaded by server/HonorBoards into workspace.Map.Market as
	-- <Model>, its foot at Spot (local to the Market's frame, as Config.Market's places) and its front turned to the fountain.
	-- Screen: the flat part the scores are drawn on, laid on the model's dark panel; its centre in studs from the model's foot
	-- (x across, y up, z out of the front, the front looking along -Z) and its size.
	ScreenDepth = 0.1,
	-- Each model is two meshes on one texture: <Model>Gold wears GoldMaterial (its shine comes from the game's light), the
	-- rest BodyMaterial (a real material, never plastic).
	GoldMaterial = "Metal",
	BodyMaterial = "Fabric",
	-- The bush the saved Market still has where a board stands (server/HonorBoards takes it out): its name and how near.
	ReplacesDecor = "QtBush_Common_Flowers",
	ReplacesWithin = 6,
	-- The boards face each other, so one stands in shade for half the day and the sky turns its colours blue: a warm
	-- spotlight this far out in front and up, aimed at the board's middle, keeps them true. No shadows (cheap on phones).
	Fill = { Out = 9, Up = 9, AimUp = 8, Brightness = 4, Range = 30, Angle = 90, Colour = "#FFF1DC" },
	Boards = {
		-- the eggs a player hatched (the starter slimes are not counted: nobody hatched them)
		{
			id = "hatched",
			Folder = "HighscoreHatched",
			Title = "Most Slimes Hatched",
			Model = "HonorHatched",
			-- built in Blender (tools/blender/honor_hatched_build.py), one mesh a colour: the upload keeps no colours, so
			-- each part <Model><name> is painted from Colours
			Asset = 99810404649356,
			Colours = {
				Gold = "#F6B31F",
				Cream = "#FBE9C3",
				Stone = "#DFC49B",
				EggSpot = "#F27E98",
				RoofTile = "#2A45B8",
				Banner = "#E2405C",
				Slime = "#EE4C84",
				Wood = "#B0622A",
				Ink = "#4A1A2C",
				Glint = "#FFFFFF",
				Panel = "#2B2125",
			},
			-- flat colours, not a texture: Fabric's weave greyed and darkened them in Studio, so the body is smooth and
			-- only the stone and the wood wear their own material
			BodyMaterial = "SmoothPlastic",
			Materials = { Stone = "Limestone", Wood = "Wood" },
			-- the two boards face each other across the fountain, between the way in from the bridge and the Blacksmith
			-- (+x) and before the Dungeon portal (-x); behind the Top Slimes board the Blacksmith hid their faces
			Spot = { x = 66, z = 0 },
			Screen = { x = 0, y = 7.97, z = -0.71, width = 6.17, height = 7.04 },
			ScoreStore = "GooLineage_ScoreHatched_v1",
			NameStore = "GooLineage_ScoreHatchedNames_v1",
		},
		-- the dual and secret kinds of slime a player found
		{
			id = "mutations",
			Folder = "HighscoreMutations",
			Title = "Most Mutations Found",
			Model = "HonorMutations",
			-- built in Blender (tools/blender/honor_mutations_build.py), painted and finished as the Hatched board
			Asset = 115834634613516,
			-- (purple and gold a touch warmer than the render: in the shade the sky light pulls them to blue and olive)
			Colours = {
				Gold = "#F7A51E",
				Stone = "#8A55A6",
				StoneDark = "#674C80",
				Teal = "#2E7F7A",
				Potion = "#8EE830",
				Glass = "#EAFBF4",
				CrystalCyan = "#5FE6EC",
				CrystalViolet = "#A75BE6",
				Panel = "#2B2125",
				GemRed = "#E8352F",
				GemOrange = "#FBC21E",
				GemGreen = "#5CD613",
				GemBlue = "#2E9BF0",
				GemViolet = "#A23FE0",
				SlimePink = "#EE4C84",
				SlimeCyan = "#3FD6C8",
				Ink = "#3A1F2E",
			},
			BodyMaterial = "SmoothPlastic",
			Materials = { Stone = "Limestone", StoneDark = "Limestone" },
			Spot = { x = -66, z = 0 },
			Screen = { x = -0.06, y = 7.11, z = -0.67, width = 7.27, height = 7.95 },
			ScoreStore = "GooLineage_ScoreMutations_v1",
			NameStore = "GooLineage_ScoreMutationsNames_v1",
		},
		-- (any: a board's Colours, BodyMaterial and Materials are its own, so the two rows differ in shape)
	} :: { any },
}

-- ===== The plots of a server (src/server/Plots.luau; the owner, 2026-11-02: up to 8 players, a plot each) =====
Config.Plots = {
	-- The hand-built village the others are copies of: workspace.Map.Plot5 in the work place. At server start it moves to
	-- ServerStorage under TemplateName and every plot, this one too, is left empty until a player joins.
	TemplatePlot = 5,
	TemplateName = "PlotTemplate",
	-- A village is copied (and a plot a player left is cleared) in steps: after this many seconds of work the server
	-- gives the frame back. A container holding more parts than ChunkParts is copied child by child.
	StepSeconds = 0.006,
	ChunkParts = 400,
	-- A player appears this many studs from the plaza towards the gate, this high above the ground.
	SpawnAhead = 16,
	SpawnLift = 0.1,
	-- A plot nobody holds is one stud-lawn part over the sunken ground (its top this far under the village floor's top).
	EmptyColour = "#68b23e",
	EmptyDrop = 0.05,
	EmptyThickness = 2,
	-- Vector3 attributes in world space that turn with a copied village: tag -> attribute names (the fish loops of the pond).
	Turned = { PondFish = { "Centre" } },
	-- How often a player waiting for a plot's copy to be built looks again.
	WaitSeconds = 0.1,
	-- Shown to a ninth player (the place should allow 8).
	FullMessage = "This server is full. Please join another one - your farm is safe.",
}

-- ===== The slime body, face and motion =====
-- (owned by SlimeShape, SlimeMotion, Expressions and the client's SlimeFace / SlimeActor). Lengths are in
-- body heights (one slime is 1.0 high at scale 1); the farm scales the model, the code multiplies by it.

Config.Slime = {
	-- The skinned body (art/models/slime_body/rounds.md): mesh height, and the bone weight divisor
	-- (a vertex is pulled by its height / BoneK toward the Top bone, by its width / BoneK toward a side bone).
	MeshHeight = 0.999933,
	-- (the body MeshPart's centre is this far above the feet)
	MeshCentre = 0.4999665,
	BoneK = 1.5,
	-- The face's centre sits this far up the body (the original game: 0.51), and a face picture is
	-- drawn 0.64 body widths wide.
	FaceHeight = 0.51,
	-- Where the eye and mouth plates sit on the face (x from the middle, y from the face centre).
	EyeX = 0.215,
	EyeY = 0,
	MouthY = -0.1,
	-- A face plate stands this far off the skin so it never fights the body's own pixels.
	PlateOffset = 0.006,
	-- Pixels of face picture per body height (the owner's face pictures are about this sharp).
	CanvasPerUnit = 365,

	-- The jelly: damped springs. Hz = how fast it rings, Damping = 0 rings forever, 1 never rings.
	SquashHz = 3.2,
	SquashDamping = 0.28,
	LeanHz = 2.2,
	LeanDamping = 0.4,
	YawHz = 3,
	YawDamping = 0.6,
	PuffHz = 4,
	PuffDamping = 0.35,
	-- Width follows the squash by this much (1 would keep the volume); jelly bulges a little less.
	VolumeBulge = 0.55,
	-- Hops: gravity in body heights per second squared, the crouch before the jump, the stretch
	-- while airborne and the landing's push into the squash spring (the owner, 2026-10-29: a soft body
	-- with weight, crouch before a hop, a landing squash and a wobble that dies down).
	Gravity = 10,
	CrouchSeconds = 0.13,
	CrouchSquash = -0.26,
	AirStretch = 0.12,
	LandKick = 3,
	-- The physics never takes a step longer than this, and integrates in pieces of SubStep.
	MaxStep = 1 / 15,
	SubStep = 1 / 120,

	-- Blinks: the face only, with a hardly visible dip of the body.
	BlinkMinSeconds = 3.5,
	BlinkMaxSeconds = 6,
	BlinkSeconds = 0.12,
	BlinkShut = 0.88,
	DoubleBlinkChance = 0.18,
	DoubleBlinkGapSeconds = 0.22,
	BlinkBodyKick = -0.7,
	-- Eyes: how fast they turn toward a target, and how far they may move inside the face.
	GazeRate = 9,
	GazeX = 0.022,
	GazeY = 0.015,
	-- An emotion swap swells the face by PopSize for PopSeconds.
	PopSeconds = 0.15,
	PopSize = 0.08,
	-- Emotes pop once; sleep, love and dizzy effects keep their own short lifetimes.
	EmoteShowSeconds = 1.8,
	EmoteFadeSeconds = 0.45,
	ZzzEverySeconds = 0.9,
	ZzzLifeSeconds = 2.6,
	-- hearts rise one at a time, slowly (the owner, 2026-10-29)
	HeartsLifeSeconds = 2.6,
	-- an emote is this many body heights across, in the world (it scales with the camera's distance like the slime)
	EmoteSize = 0.55,
	OrbitStars = 3,
	OrbitHz = 0.7,

	-- Cost: every slime closer than FullStuds is drawn every frame, up to FarStuds at 10 Hz,
	-- beyond that only its physics runs (and not even that beyond SleepStuds).
	FullStuds = 70,
	FarStuds = 160,
	SleepStuds = 400,
	FarHz = 10,
}

-- ===== Worn pieces of a Secret slime (the owner, 2026-11-10: "phụ kiện cho từng con slime") =====
-- Drawn by client/SlimeWear; the kits grow with every Secret dressed, so they live in ConfigWear.
Config.Wear = if script then require(script.Parent.ConfigWear) else require("./ConfigWear")

-- ===== The weapons the slimes hold and wear (docs/WEAPONS.md §9): the owner's models, places and moves =====
Config.Weapons = if script then require(script.Parent.ConfigWeapons) else require("./ConfigWeapons")

-- ===== Gaits: how a slime moves along a leg =====
-- (the owner chose them in the movement lab, 2026-10-29: tools/slime/hop_lab_lanes.luau; docs/GAMEPLAY.md 10.1;
-- chosen by shared Gaits.choose, timed by VillagePath, played by SlimeActor / SlimeMotion).
-- A hop gait: HopHeight in body heights, HopStuds the distance of one hop at the starting speed stat, Rest the pause
-- after a landing before the next crouch, Ease = the hop's travel eases in and out of the air time (false = even),
-- HopLean the forward tip while airborne; the rest are the jelly's springs of Config.Slime with this gait's own values
-- (Gravity, CrouchSeconds, CrouchSquash, AirStretch, LandKick, SquashHz, SquashDamping, LeanHz, LeanDamping,
-- VolumeBulge). One hop takes CrouchSeconds + air time + Rest. A glide gait has no hops: GlideSpeed in studs a
-- second, GlideBob / GlideBobHz the squash wave while it slides, GlideLean the forward tip, GlideRampSeconds the
-- time to reach (and leave) full speed. The speed stat scales HopStuds and GlideSpeed (Config.Village.WalkPerSpeed).
Config.Gaits = {
	walk = { -- lab lane E "Big leaps": going to work, errands, carrying
		HopHeight = 0.8,
		HopStuds = 4.5,
		Rest = 0.4,
		Ease = false,
		HopLean = 0.12,
		Gravity = 12,
		CrouchSeconds = 0.22,
		CrouchSquash = -0.34,
		AirStretch = 0.2,
		LandKick = 3.5,
		SquashHz = 3.2,
		SquashDamping = 0.25,
		LeanHz = 2.2,
		LeanDamping = 0.35,
		VolumeBulge = 0.55,
	},
	stroll = { -- lab lane F "Slow and soft": wandering, sightseeing, courting
		HopHeight = 0.2,
		HopStuds = 1.4,
		Rest = 0.45,
		Ease = true,
		HopLean = 0.05,
		Gravity = 5,
		CrouchSeconds = 0.3,
		CrouchSquash = -0.2,
		AirStretch = 0.1,
		LandKick = 1.5,
		SquashHz = 2,
		SquashDamping = 0.3,
		LeanHz = 1.6,
		LeanDamping = 0.4,
		VolumeBulge = 0.55,
	},
	baby = { -- lab lane A "Gentle": babies walking
		HopHeight = 0.15,
		HopStuds = 1.2,
		Rest = 0.25,
		Ease = false,
		HopLean = 0.04,
		Gravity = 9,
		CrouchSeconds = 0.16,
		CrouchSquash = -0.18,
		AirStretch = 0.08,
		LandKick = 2,
		SquashHz = 2.8,
		SquashDamping = 0.35,
		LeanHz = 2.2,
		LeanDamping = 0.4,
		VolumeBulge = 0.55,
	},
	babyQuick = { -- lab lane D "Quick hops": babies hurrying (following an adult, playing)
		HopHeight = 0.12,
		HopStuds = 1,
		Rest = 0.02,
		Ease = false,
		HopLean = 0.05,
		Gravity = 18,
		CrouchSeconds = 0.06,
		CrouchSquash = -0.16,
		AirStretch = 0.1,
		LandKick = 1.8,
		SquashHz = 4.5,
		SquashDamping = 0.4,
		LeanHz = 3,
		LeanDamping = 0.45,
		VolumeBulge = 0.5,
	},
	glide = { -- lab lane G "Glide": tired or hungry slimes, sad feelings
		GlideSpeed = 2,
		GlideBob = 0.035,
		GlideBobHz = 2.2,
		GlideLean = 0.07,
		GlideRampSeconds = 0.4,
		SquashHz = 3,
		SquashDamping = 0.35,
		LeanHz = 2.2,
		LeanDamping = 0.4,
		VolumeBulge = 0.55,
	},
	bouncy = { -- lab lane B "Bouncy": kept, unused
		HopHeight = 0.45,
		HopStuds = 2.5,
		Rest = 0.1,
		Ease = false,
		HopLean = 0.08,
		Gravity = 14,
		CrouchSeconds = 0.1,
		CrouchSquash = -0.32,
		AirStretch = 0.18,
		LandKick = 3.5,
		SquashHz = 4,
		SquashDamping = 0.2,
		LeanHz = 2.6,
		LeanDamping = 0.35,
		VolumeBulge = 0.55,
	},
	heavy = { -- lab lane C "Heavy jelly": kept, unused
		HopHeight = 0.22,
		HopStuds = 1.6,
		Rest = 0.3,
		Ease = false,
		HopLean = 0.03,
		Gravity = 12,
		CrouchSeconds = 0.22,
		CrouchSquash = -0.38,
		AirStretch = 0.05,
		LandKick = 4.5,
		SquashHz = 2.2,
		SquashDamping = 0.22,
		LeanHz = 1.8,
		LeanDamping = 0.4,
		VolumeBulge = 0.7,
	},
}

-- ===== Player profiles and saving =====
-- (owned by ProfileLogic, server ProfileStore and PlayerData)
-- The owner's sharpest complaint about the web game was lost progress, and they also disliked
-- constant saving (docs/reference/05-owner-history-part1.md §2-3): save at key moments plus every
-- few minutes, on leave and on shutdown, and never load or write over data we are unsure of.

Config.Save = {
	-- DataStore name and key: one key a player, Save.KeyPrefix .. userId.
	StoreName = "GooLineage_Profiles_v1",
	KeyPrefix = "Player_",
	-- A test switch, off in anything committed: a Studio play test may use the real store only when on.
	StudioUsesRealStore = false,
	-- The data shape's version. Bump it with each change of shape and add a migration for it.
	-- 2: discoveries gained the material bucket (docs/MATERIALS.md).
	-- 3: appearance determines colour genes; the pattern gene is retired.
	-- 4: living-village needs, jobs, pantry, pairs and incubators replace legacy farm fields.
	-- 5: plot-by-plot growing vegetables with safe migration from the old timed output.
	-- 6: per-cook recipes and per-slime automatic dishes and buff sources.
	-- 7: the tutorial's step and the intros seen (`guide`).
	-- 8: the daily check-in, quests and online gifts (`rewards`), lifetime counts of slimes sold and meals eaten.
	-- 9: the Slime Dungeon's best level cleared (`dungeon`).
	-- 10: gear: the bag (`gear` on the farm) and what each slime wears (`gear` on the slime).
	-- 11: the Arena (`arena`: points, team, tickets, the match in flight, season rewards claimed, quests, shop).
	-- 12: the Lucky Wheel (`rewards.wheel`), weekly quests, goals, check-in totals and milestones, redraws of the day's quests,
	--     and lifetime counts of waves, Arena attacks, gear made, dishes, fish, crops, wheel spins and seconds played.
	-- 13: what Robux sells (docs/MONETIZATION.md): `boosts` (Gold and Hatch Potion end times), `robux` (receipts granted,
	--     the passes Roblox said the player owns, the Starter Pack flag, quest redraws and Streak Savers bought and not
	--     used yet), and six teams in place of four.
	-- 14: the community rewards taken (`rewards.social`: favorite, group).
	-- 15: the zones of the big world won (`world.beaten`: zone id -> the time of the last win).
	-- 16: four dungeons and their shared depth (`dungeon.maps`: each dungeon's highest level cleared; `dungeon.best` moved to
	--     the new ladder).
	-- 17: the cooking spices (`spices`).
	-- 18: the egg potions held (`potions`: mutation, stat).
	-- 19: the pasture's paddocks (`pens`: one clock a paddock, 0 while it stands empty).
	-- 20: the Inn's wanderers of the hour (`inn`: what their roll was made from, and the seats already recruited).
	-- 21: the Town Hall's orders of the day (`orders`: the day, the three orders as rolled, which are handed in).
	SchemaVersion = 21,
	-- A stored envelope without a version is this one.
	FirstSchemaVersion = 1,

	-- Session lock: a lock not refreshed for LockStaleSeconds belongs to a dead server and may be
	-- taken over. A live server refreshes its locks every LockRefreshSeconds even when idle.
	-- (long enough to outlast a few minutes of DataStore trouble: a failed write also delays the lock's refresh)
	LockStaleSeconds = 300,
	LockRefreshSeconds = 60,
	-- Joining while another server still holds a fresh lock (a quick server hop): retry this many
	-- times, this far apart, then kick with a friendly "rejoin in a few minutes" instead of loading stale data.
	LoadLockRetries = 6,
	LoadLockWaitSeconds = 5,

	-- Each DataStore call: up to Retries tries, waiting RetryBase * 2^(try-1) seconds (at most RetryMax).
	Retries = 5,
	RetryBaseSeconds = 1,
	RetryMaxSeconds = 16,
	-- When the server's DataStore request budget is empty, wait for it in steps, up to a limit.
	BudgetPollSeconds = 1,
	BudgetMaxWaitSeconds = 20,
	-- Poll step while a profile's previous write is still in flight.
	BusyPollSeconds = 0.1,

	-- When to write: a changed (dirty) profile every AutosaveSeconds (the owner: "every 5 minutes is
	-- enough"); a key moment (hatch, breed, sell, buy, run end) KeyMomentDelaySeconds after the
	-- first one, so a burst of moments becomes one write; never two writes of one key closer than
	-- MinSecondsBetweenWrites (Roblox allows one write a key every 6 s).
	AutosaveSeconds = 300,
	KeyMomentDelaySeconds = 4,
	MinSecondsBetweenWrites = 7,
	-- After a write failed every retry, wait this long before the next try (the data stays dirty).
	FailedSaveRetrySeconds = 30,
	-- How often the server looks for profiles to write.
	TickSeconds = 1,
	-- BindToClose gives 30 s; flush every profile within this.
	ShutdownSeconds = 25,

	-- Size budget (characters of JSON; Roblox's limit is 4,194,304 a key). Warn at WarnBytes, keep
	-- the last-good copy only while the whole envelope stays under LastGoodMaxBytes, refuse to
	-- write above MaxBytes (the previous save stays intact).
	WarnBytes = 2_000_000,
	LastGoodMaxBytes = 3_000_000,
	MaxBytes = 4_000_000,
	-- The last-good copy is the previous save, refreshed at most this often, so it is minutes to
	-- half an hour old when a bad save needs it.
	LastGoodEverySeconds = 30 * 60,
}

-- ===== Village client only: images, animation update budget and compact touch UI =====
Config.VillageClient = {
	UpdateSeconds = 1 / 20,
	FarUpdateSeconds = 1 / 5,
	HopHeight = 0.18,
	SlimeSeparationStuds = 2.5,
	SeparationBlend = 0.3,
	FacingTurnSeconds = 0.2,
	SeparationMaxStuds = 0.65,
	SeparationSmoothSeconds = 0.15,
	CarryTopOffset = 0.1,
	-- Feet on the ground: the client measures the ground again after the slime moved this far.
	GroundRecastStuds = 0.25,
	GroundProbeUp = 2.5,
	-- (far enough to find the floor under a slime the server placed in the air: it then stands, not hovers)
	GroundProbeDown = 40,
	GroundProbeRadius = 0.6,
	-- A tossed or taken item meets the bin this high above the bin's foot.
	HandBinHeight = 1.6,
	-- The fishing rod (the owner, 2026-10-29: "far too small and facing the wrong way"): its size against
	-- the kit model (5.4 studs, nearly two slime heights), the grip in front of the body (studs for a full-size
	-- slime: up, forward) and its tilt forward from upright while fishing, walking, at the top of the
	-- cast's back swing and while reeling in.
	RodScale = 1,
	RodGripUp = 1.1,
	RodGripForward = 1.75,
	RodFishTilt = 55,
	RodWalkTilt = 12,
	RodBackTilt = -25,
	RodReelTilt = 30,
	-- The cast: the back swing takes this share of the cast, the bobber flies the rest; it lands this far
	-- in front of the slime, bobs this much, and dips this much when a fish bites.
	CastBackShare = 0.35,
	CastStuds = 7,
	BobberBobStuds = 0.08,
	BobberBobHz = 0.8,
	BobberBiteDip = 0.35,
	-- the bobber a little larger than the kit rod's, so it reads on the water from the game's camera
	BobberScale = 1.6,
	-- the bite takes this share of the reel; the rest pulls the bobber back to the tip
	BiteShare = 0.3,
	-- the jelly's lean into a toss (a take leans the other way) and the squash of the reach
	TossLeanKick = 2.5,
	TossSquashKick = 1.2,
	-- a slime popping into its work place on assignment
	PopSquashKick = -3,
	PopHop = 0.35,
	LineWidth = 0.07,
	LineColour = "#fff4dd",
	-- Hoe and watering can, held at a believable size for a 3-stud slime (kit models: 4.4 and about 2 studs).
	HoeScale = 0.85,
	HoeSwingDegrees = 50,
	HoeSwingHz = 1.3,
	CanScale = 0.8,
	-- The can over the head (the owner, 2026-10-29: it lay on the ground): its foot this high above the feet
	-- and this far forward (studs for a full-size slime), the spout (+X end of the kit can when 1, -X when -1)
	-- turned to the front and tipped down this many degrees, wobbling as it pours.
	CanUp = 3.2,
	CanForward = 0.3,
	CanSpoutSign = 1,
	CanPourDegrees = 30,
	CanPourWobble = 8,
	CanPourHz = 0.9,
	-- The cook's frying pan (src/client/WorkMoves.luau; the owner, 2026-11-04: cooks get a pan, trainees a dummy): its
	-- size against the built pan (about 2.4 studs long), its handle's end in front of the body (studs for a full-size
	-- slime: up, forward); one toss every TossSeconds, the pan flicking up this many degrees and the ingredient flying
	-- this high, turning over, for TossAirShare of the toss; the pan jiggles in between; the ingredient is this big.
	Cook = {
		PanScale = 1.25,
		PanUp = 0.6,
		PanForward = 1.35,
		TossSeconds = 1.6,
		FlickDegrees = 28,
		FlickShare = 0.12,
		TossAirShare = 0.55,
		TossStuds = 1.6,
		JiggleDegrees = 3,
		JiggleHz = 6,
		FoodStuds = 1,
		TossLeanKick = -1.4,
		TossSquashKick = 1,
		-- the steam off the pan (Roblox's own smoke picture), a few puffs a second
		SteamRate = 4,
	},
	-- The trainee at the training ground's dummy or punching bag (whichever stands nearest its spot): every BeatSeconds a
	-- windup, a lunge to the target's skin and back, a mark in the style of the stat it trains (FightFx, the battle art),
	-- every HeavyEvery-th blow a heavy one; the target rocks from its foot. A target farther than MaxLungeStuds (the
	-- archery target) is spat at with goo instead.
	Train = {
		BeatSeconds = 1.5,
		WindupShare = 0.3,
		ContactShare = 0.42,
		HoldShare = 0.52,
		BackShare = 0.85,
		WindupStuds = 0.4,
		WindupSquash = -2.2,
		LungeHop = 0.18,
		SlimeRadius = 1.3,
		MaxLungeStuds = 9,
		HeavyEvery = 4,
		RockDegrees = 7,
		HeavyRock = 1.8,
		RockHz = 2.2,
		RockDamp = 3.5,
		RockSeconds = 1.6,
		-- the goo spat at a far target, and at the archery target's board: this share of its height above its box's middle,
		-- this deep from the face
		Shot = "gooBlob",
		BoardLift = 0.12,
		BoardDepth = 0.3,
		-- The trained stat's icon over a trainee: a disc of Pixels at a ScaleReference px high screen (scaled between the
		-- limits), the icon IconShare of it; LiftBody / SideBody body heights up and toward the viewer's right (a dish
		-- buff's badge takes the left); seen up to MaxStuds.
		Badge = {
			Pixels = 34,
			IconShare = 0.74,
			StrokePixels = 2,
			ScaleReference = 900,
			ScaleMin = 0.8,
			ScaleMax = 1.3,
			LiftBody = 0.75,
			SideBody = 0.5,
			MaxStuds = 65,
		},
	},
	GhostFloat = 0.35,
	GhostFloatHz = 0.35,
	-- A dungeon monster drawn by its pieces walks (its legs swing in full) while it moves faster than this, studs a second.
	CreatureWalkSpeed = 0.8,
	EggWobbleWindow = 8,
	EggWobbleDegrees = 10,
	EggWobbleHz = 4,
	EggHeight = 1.4,
	-- An egg stands on the bed found by a ray from this far above its marker down this far, this much above it.
	EggRestProbeUp = 1.2,
	EggRestProbeDown = 3,
	EggRestLift = 0.02,
	-- What the breeding sheet says when a set pair waits (Breeding.pairReady's reason, published on the Pairs attribute).
	PairWaiting = {
		PARENT_ON_COOLDOWN = "Resting",
		PARENT_NEEDS = "Hungry or tired",
		PARENT_TOO_YOUNG = "Too young",
		PARENT_FALLEN = "Ghost",
		EGG_CAP_REACHED = "Nests full",
		SLIME_CAP_REACHED = "Village full",
		MISSING_PARENT = "Pick two slimes",
	},
	-- an egg is drawn this many times its kit size, the same real size in a nest, an incubator and on a slime's head
	-- (the owner: 3x in the nest, then 30% smaller, 2026-10-30)
	EggScale = 2.1,
	-- The progress clock over a slime at work, a courting pair or an egg (owner, 2026-10-30). Sizes are fractions of
	-- the slime's own scale (about 3 studs), so the clock scales with the camera like the slime; it sits to the
	-- camera's right of the head so it never covers the emote above it.
	ClockSize = 0.62,
	ClockSideStuds = 0.7,
	ClockLiftStuds = 0.05,
	-- an egg's clock: its size, and how far above the egg's top it floats
	EggClockSize = 2,
	EggClockGap = 0.9,
	ClockMaxDistance = 90,
	-- ring and face (fractions of the clock's size; the ring's pixel thickness)
	ClockRingInset = 0.1,
	ClockRingPixels = 6,
	ClockIconShare = 0.44,
	-- appear (grows in), complete (a small pop) and leave (shrinks away); a clock never flickers
	ClockInSeconds = 0.2,
	ClockPopSeconds = 0.3,
	ClockPopGrow = 0.3,
	ClockOutSeconds = 0.2,
	-- a clock that leaves with at least this much done counts as finished and pops first
	ClockDoneFraction = 0.97,
	-- which owner icon (Config.Ui.Icons) sits in the middle of each kind of clock
	ClockIcons = {
		fishing = "fishing",
		garden = "garden",
		kitchen = "kitchen",
		training = "training",
		court = "breeding",
		egg = "slimes",
	},
	CarryHeight = 1.1,
	CarryScale = 0.42,
	SleepBillboardPixels = 32,
	SocialBillboardPixels = 38,
	BillboardDistance = 65,
	MaxDrawDistance = 400,
	-- A slime's body (and its face rig) exists only while the camera is within MaxDrawDistance of it, and is dropped again
	-- once it is MaxDrawDistance x BodyDropMargin away: the villages of a server of 8 cost nothing from across the valley.
	BodyDropMargin = 1.25,
	NearWorkDistance = 80,
	StandInSize = 1,
	BodyHeight = 3,
	ScaleRebuildThreshold = 0.06,
	BabyFollowStuds = 2,
	WorkShiftStuds = 0.65,
	WorkShiftHz = 0.6,
	FacingThreshold = 0.01,
	GhostTransparency = 0.55,
	GhostWhiten = 0.5,
	MinimumBodyScale = 0.1,
	EggSlotSpacing = 2,
	SheetWalkAwayStuds = 22,
	PromptDistance = 12,
	PromptHoldSeconds = 0,
	UiWidth = 430,
	UiHeight = 300,
	UiRowHeight = 54,
	UiButtonSize = 48,
	UiPadding = 12,
	ToastSeconds = 3,
	HudIconSize = 22,
	HudHeight = 40,
	FontTiny = 14,
	FontSmall = 15,
	FontNormal = 16,
	FontSub = 18,
	FontHeader = 20,
	-- The body and its skin use the owner's existing stage textures.
	WhiteMap = "rbxassetid://71688274727636",
	NormalMap = "rbxassetid://79029102102054",
	RoughMap = "rbxassetid://105770337560670",
	RoughMetalMap = "rbxassetid://135625603344269",
	MirrorMap = "rbxassetid://138184721337623",
	StandInColour = "#dedbd3",
	Parchment = "#fff4dd",
	Brown = "#69472a",
	Button = "#c98a3d",
	Cream = "#fffdf4",
	Card = "#f5e7c7",
}

-- ===== The dish buff on a slime (src/client/SlimeBuffs.client.luau) =====
-- The server publishes BuffStat / BuffPercent / BuffUntil / BuffRarity on each slime; the client draws a small badge
-- beside the emote and a few particles of the stat's own design while the buff lives. Sizes marked "body" are shares
-- of the slime's body height (studs); a rate is particles a second before the rarity and effects-tier multipliers.
Config.SlimeBuffFx = {
	-- master switch for the particles (the badge is a plain GUI and stays)
	Enabled = true,
	-- how often the live buffs are looked at (seconds); expiry, streaming and distance are checked here, never per frame
	PollSeconds = 0.5,
	-- Budget: particles only for the nearest MaxFx buffed slimes within FxStuds of the camera, badges within
	-- BadgeStuds (at most MaxBadges), at most MaxBursts start bursts alive at once. A slime keeps its place until it is
	-- ReleaseMargin x the distance away (no flapping at the edge).
	FxStuds = 60,
	MaxFx = 6,
	BadgeStuds = 65,
	MaxBadges = 16,
	MaxBursts = 4,
	ReleaseMargin = 1.2,
	-- Effects setting: the graphics quality level (1..21) at or below which particles are off, and at or below which
	-- they are the light version (rates and bursts times LightShare). Phones sit low, so the particles stay few.
	LowQualityMax = 2,
	LightQualityMax = 5,
	LightShare = 0.5,
	-- a buff to all four stats (the Lasting dishes) wears the four stats' effects together, each at this share of its rate
	AllShare = 0.3,
	-- a buff that shows up within this long of the slime appearing is its first state, not a dish eaten: no burst
	AnnounceAfterSeconds = 2,
	-- a burst that could not be drawn (no body yet) is forgotten after this long
	BurstStaleSeconds = 3,
	BurstLifeSeconds = 1.6,
	-- The badge (pixels at a 900 px high screen, scaled with the screen between the two limits). It sits where the emote
	-- sits (1.25 body heights up) but on the other side: SideBody body heights toward the viewer's left.
	Badge = {
		Width = 84,
		Height = 30,
		TextSize = 19,
		StrokePixels = 2,
		ScaleReference = 900,
		ScaleMin = 0.8,
		ScaleMax = 1.3,
		LiftBody = 0.75,
		SideBody = 0.5,
		PopSeconds = 0.22,
		IconPixels = 22,
	},
	-- Rarity: rate / size multipliers, the faintest the particle gets at its peak (0 = solid; lower = brighter) and the
	-- burst multiplier. The badge frame takes the colour from Config.Food.Rarities.
	Rarity = {
		common = { rate = 1, size = 1, alpha = 0.3, burst = 1 },
		uncommon = { rate = 1.4, size = 1.1, alpha = 0.2, burst = 1.4 },
		rare = { rate = 1.9, size = 1.2, alpha = 0.1, burst = 1.9 },
		epic = { rate = 2.6, size = 1.35, alpha = 0, burst = 2.6 },
		-- (the saffron dishes, 2026-11-15)
		legendary = { rate = 3.2, size = 1.5, alpha = 0, burst = 3.4 },
	},
	-- Every particle is the owner's icon of its stat (Config.Ui.Icons), untinted, each with its own motion: soft sparks,
	-- flames and smoke all vanished on the bright village ground in a play test. Sizes are shares of the body's height.
	-- ---- attack: stars spinning up from the body, fast ----
	Attack = {
		Rate = 4,
		Size = 0.2,
		LifeMin = 0.6,
		LifeMax = 0.9,
		SpeedMin = 0.9,
		SpeedMax = 1.5,
		Rise = 1,
		Spread = 14,
		BurstCount = 7,
		BurstSize = 0.3,
		BurstSpeedMin = 2.2,
		BurstSpeedMax = 3.6,
		BurstLife = 0.55,
	},
	-- ---- defence: a few of the owner's shields breathing in and out on the body's skin ----
	Defence = {
		Rate = 1.5,
		Size = 0.3,
		Life = 1.7,
		Drift = 0.25,
		Peak = 0.3,
		BurstCount = 3,
		BurstSize = 0.5,
		BurstSpeed = 1.1,
		BurstLife = 0.7,
	},
	-- ---- speed: bolts thrown back behind the body; fewer while it stands still ----
	Speed = {
		Rate = 5,
		IdleShare = 0.6,
		Size = 0.2,
		LifeMin = 0.35,
		LifeMax = 0.5,
		SpeedMin = 2.2,
		SpeedMax = 3.6,
		Alpha = 0.15,
		BurstCount = 7,
		BurstSize = 0.28,
		BurstSpeed = 5,
		BurstLife = 0.4,
	},
	-- ---- hp: small hearts that float up slowly and fade ----
	Hp = {
		Rate = 2.5,
		Size = 0.2,
		LifeMin = 1.3,
		LifeMax = 1.9,
		SpeedMin = 0.5,
		SpeedMax = 0.9,
		Spread = 28,
		BurstCount = 5,
		BurstSize = 0.26,
		BurstSpeedMin = 1.2,
		BurstSpeedMax = 2,
		BurstFall = 1.6,
		BurstLife = 1.1,
	},
}

-- ===== The hatch reveal (src/client/HatchReveal.luau, started by Village.client when a hatched egg leaves the nest) =====
-- A plain hatch is a small clean pop; a Dual, a Material and a Secret each have their OWN design, bigger with rarity:
-- anticipation (the egg shakes harder, a light builds) -> flash -> main picture -> secondary glitter -> decay. The
-- baby's body stays off until the flash. Everything is the owner's battle art or Roblox's own sparkles, never a code
-- shape; no camera effect, no white screen flash (docs/reference/04-vfx-animation.md §14, §15). Times are seconds from
-- the moment the egg leaves the nest; sizes are studs (the egg is about 3 studs tall); a count is particles.
Config.HatchFx = {
	Enabled = true,
	-- a hatch farther than this from the camera is not drawn (the baby just appears)
	ViewStuds = 220,
	-- at most this many reveals at once; one more only gets the small pop (and the baby shows at once)
	MaxLive = 3,
	-- another player's hatch (their village) is drawn with this share of the particles and no title
	OthersShare = 0.6,
	-- a removed egg counts as hatched when its HatchAt is at most this far ahead of the server clock; the baby's data may
	-- arrive a moment later than the egg's removal: wait this long for it before drawing a plain pop
	HatchSlackSeconds = 3,
	WaitSlimeSeconds = 1.5,
	-- 1 = real time. A play test sets it below 1 to slow a reveal down so a screenshot can catch it; 1 in anything committed
	TimeScale = 1,
	-- Effects setting (as Config.SlimeBuffFx): the graphics quality (1..21) at or below which the reveal has no particles
	-- and no light (a short shake and the title only), and at or below which it is the light version.
	LowQualityMax = 2,
	LightQualityMax = 5,
	LightShare = 0.5,
	LowAnticipationSeconds = 0.3,
	-- Where each picture comes from: Roblox's own sparkles, and the owner's battle art (Config.Zombies.View.Fx.Textures).
	Textures = {
		sparkle = "rbxasset://textures/particles/sparkles_main.dds",
		-- sparkStar, a silver four-point star: tinted, it is every glint and streak
		star = "rbxassetid://106004463491821",
		-- holyHit, a golden sunburst of rays: the Dual's picture
		sunburst = "rbxassetid://123273947779821",
		-- shockwave, a white spiked flash with a cool edge: the Material's picture
		prism = "rbxassetid://94188471939456",
		-- burstArcane, a violet star with lightning: the Secret's picture; moteArcane its small violet star
		arcane = "rbxassetid://75506448951291",
		arcaneStar = "rbxassetid://118302010408844",
	},
	-- ---- plain: a quick double shake, then the baby's own colour pops out in a few sparkles ----
	Plain = {
		Anticipation = 0.4,
		WobbleFrom = 5,
		WobbleTo = 9,
		HzFrom = 7,
		HzTo = 11,
		Swell = 0.04,
		Sparkles = 12,
		SparkleSize = 0.55,
		Stars = 5,
		StarSize = 0.6,
		SpeedMin = 5,
		SpeedMax = 9,
		LifeMin = 0.45,
		LifeMax = 0.8,
		-- how much white the baby's colour gets in its sparkles (0 = its colour, 1 = white)
		WhiteShare = 0.45,
		EndSeconds = 0.9,
	},
	-- ---- dual: a golden sunburst with a fountain of stars in the design's own two colours ----
	Dual = {
		Anticipation = 0.9,
		WobbleFrom = 6,
		WobbleTo = 15,
		HzFrom = 8,
		HzTo = 15,
		Swell = 0.1,
		-- the light that builds in the egg (brightness at the flash's start, range) and flares at the flash
		Glow = 1.2,
		GlowRange = 12,
		GlowColour = "#ffd75e",
		FlashLight = 2.4,
		LightSeconds = 0.7,
		-- the egg's tint (the glow colour): how see-through it still is at the end (1 = none)
		TintEnd = 0.72,
		-- stars gathering into the egg while it shakes (a second, at the start and at the end)
		GatherRateFrom = 10,
		GatherRateTo = 80,
		GatherSize = 0.9,
		GatherRadius = 3.2,
		-- the sunburst: the picture's size and seconds, its turn (degrees a second), and a smaller one turning back
		SunSize = 8,
		SunSeconds = 0.6,
		SunSpin = 45,
		SunBackSize = 5.5,
		SunBackDelay = 0.1,
		-- the fountain: stars in the two colours of the design (more white = brighter), and gold sparkles
		Stars = 18,
		StarSize = 0.85,
		StarSpeedMin = 9,
		StarSpeedMax = 15,
		StarGravity = 20,
		Sparkles = 24,
		SparkleSize = 0.6,
		Gold = "#ffd75e",
		Cream = "#fff6e0",
		-- the second and third showers (seconds after the flash) and how many stars each
		LaterAt = { 0.28, 0.6 },
		LaterStars = 9,
		-- the label over the egg: seconds shown and the size (pixels at a 900 px high screen)
		LabelSeconds = 1.6,
		EndSeconds = 2.2,
	},
	-- ---- material: the shell glints like polished stuff, then a prism flash and falling glitter in the material's colour ----
	Material = {
		Anticipation = 0.85,
		WobbleFrom = 4,
		WobbleTo = 11,
		HzFrom = 7,
		HzTo = 13,
		Swell = 0.08,
		Glow = 1,
		GlowRange = 11,
		FlashLight = 2,
		LightSeconds = 0.6,
		TintEnd = 0.6,
		-- glints on the shell: sparkles a second, rising (the shell is the sphere of GlintRadius)
		GlintRateFrom = 12,
		GlintRateTo = 80,
		GlintSize = 1.1,
		GlintRadius = 1.7,
		-- the prism flash and a second turned one
		PrismSize = 7,
		PrismSeconds = 0.42,
		PrismSpin = -70,
		PrismBackSize = 4.5,
		-- glitter: sparkles and tinted stars falling slowly, counted for a common material; rare x RareShare, precious x PreciousShare
		Glitter = 30,
		GlitterSize = 0.45,
		GlitterSpeedMin = 3,
		GlitterSpeedMax = 8,
		GlitterGravity = 5,
		GlitterLifeMin = 1,
		GlitterLifeMax = 1.7,
		Stars = 12,
		StarSize = 0.8,
		RareShare = 1.3,
		PreciousShare = 1.8,
		-- precious materials (Gold, Silver) add a second prism flash this long after the first
		PreciousPrismDelay = 0.16,
		LaterAt = { 0.4 },
		LaterGlitter = 14,
		LabelSeconds = 1.5,
		EndSeconds = 2.2,
	},
	-- ---- secret: the egg rises and shakes while violet stars pour into it and a column of light streaks goes up; the star bursts
	-- with lightning, rainbow glints rain down, and a title owns the middle for a moment ----
	Secret = {
		Anticipation = 1.5,
		WobbleFrom = 4,
		WobbleTo = 18,
		HzFrom = 6,
		HzTo = 17,
		Swell = 0.14,
		-- the egg floats up this many studs while it gathers power
		Rise = 0.7,
		Glow = 1.6,
		GlowRange = 14,
		GlowColour = "#b478ff",
		FlashLight = 2.2,
		LightSeconds = 1,
		TintEnd = 0.62,
		-- violet stars pour in from a sphere (a second at the start and at the end)
		GatherRateFrom = 12,
		GatherRateTo = 110,
		GatherSize = 2,
		GatherRadius = 6,
		-- the column of light: tall streaks of the star rising from the egg, from this share of the anticipation on
		ColumnFrom = 0.35,
		ColumnRateFrom = 5,
		ColumnRateTo = 34,
		ColumnSize = 1,
		ColumnSpeed = 30,
		ColumnLife = 0.7,
		ColumnBurst = 22,
		-- the burst: the lightning star, and a smaller one turning back
		StarSize = 12,
		StarSeconds = 0.75,
		StarSpin = 35,
		StarBackSize = 7.5,
		StarBackDelay = 0.12,
		-- rainbow glints and violet motes, and sparkles floating up
		Glints = 34,
		GlintSize = 0.95,
		GlintSpeedMin = 8,
		GlintSpeedMax = 16,
		GlintGravity = 9,
		Motes = 26,
		MoteSize = 0.9,
		Sparkles = 30,
		SparkleSize = 0.6,
		Violet = "#b478ff",
		-- the second wave (seconds after the flash) and how many glints it has
		LaterAt = { 0.35, 0.8 },
		LaterGlints = 16,
		-- the title: a delay after the flash, the pop-in, how long it holds, the fade, and how far it rises
		TitleDelay = 0.15,
		TitlePopSeconds = 0.4,
		TitleHoldSeconds = 1.5,
		TitleFadeSeconds = 0.45,
		EndSeconds = 3,
	},
	-- the rainbow of the Secret (the original's palette, docs/reference/04-vfx-animation.md §7)
	Rainbow = { "#ff6ad5", "#6ad5ff", "#ffe66a", "#8dff6a", "#c48dff", "#ffffff" },
	-- The title / label over the egg: pixels at a 900 px high screen (scaled with the screen between the limits), studs
	-- above the egg's top, how far it floats up while shown.
	Title = {
		Width = 460,
		Height = 120,
		SmallWidth = 240,
		SmallHeight = 64,
		ScaleReference = 900,
		ScaleMin = 0.8,
		ScaleMax = 1.4,
		Lift = 2.8,
		Rise = 1.2,
		Stroke = "#3a2466",
		Cream = "#fffdf4",
		DualText = "#ffd75e",
		SecretText = "#e8dcff",
		StrokePixels = 2,
	},
}

-- ===== A new kind's debut (src/client/SlimeDebut.luau; the owner, 2026-12-01) =====
-- The first time a farm hatches a kind of slime (a colour, a Dual, a Material, a Secret) it is shown on the whole screen at
-- the egg's flash (the original's overlay, docs/reference/04-vfx-animation.md §7, made bigger); later ones only get the
-- reveal over the egg (Config.HatchFx). The screen dims, a wheel of rays turns, the slime pops in as a shadow and its colour
-- comes back with a shower of stars, the words pop. A tap closes it after MinSeconds; it closes by itself at Hold. Sizes are
-- shares of the screen's short side; times are seconds from the flash. Each kind has its OWN pictures (Config.HatchFx.Textures).
Config.HatchDebut = {
	DisplayOrder = 60,
	Dim = "#0a100a",
	DimTransparency = 0.18,
	FadeIn = 0.3,
	FadeOut = 0.35,
	MinSeconds = 1.2,
	-- the shadow pops in (0.3 -> 1.15 -> 1) over Pop, holds black until ColourAt, its colour returns over ColourSeconds
	Portrait = 0.46,
	PortraitY = 0.37,
	Pop = 0.4,
	ColourAt = 0.55,
	ColourSeconds = 0.35,
	-- after the colour: a slow zoom by this much over the hold, and a soft bob (share of the short side, seconds a bob)
	Zoom = 0.1,
	Bob = 0.012,
	BobSeconds = 1.6,
	-- the burst at the flash: two pictures that swell (Burst times the short side) and fade
	Burst = 1.1,
	BurstSeconds = 0.6,
	BurstBackDelay = 0.12,
	-- the wheel of rays behind the slime: grows with one turn over WheelGrow, then a turn every WheelSpin seconds
	Wheel = 1.15,
	WheelGrow = 1,
	WheelSpin = 6,
	WheelTransparency = 0.35,
	-- stars going round the slime (radius, seconds a turn, picture size)
	OrbitRadius = 0.3,
	OrbitSeconds = 3.4,
	OrbitSize = 0.045,
	-- the shower at ColourAt: pieces thrown out (Fly) then falling (Fall), spinning, over Life
	FlyMin = 0.22,
	FlyMax = 0.5,
	Fall = 0.35,
	LifeMin = 1.4,
	LifeMax = 2.2,
	PieceMin = 0.022,
	PieceMax = 0.05,
	-- the words: they pop at WordsAt (0.3 -> 1.18 -> 1 over WordsPop); the hint shows at HintAt
	WordsAt = 0.85,
	WordsPop = 0.5,
	WordsY = 0.64,
	HintAt = 2,
	Title = "NEW SLIME DISCOVERED!",
	Hint = "Tap to continue",
	Stroke = "#2a1a4a",
	Cream = "#fffdf4",
	-- the pictures, the shower and the music of each kind (Wheel2: a second wheel turning the other way)
	Kinds = {
		plain = {
			Tag = "New Colour",
			Burst = "star",
			Wheel = "star",
			Pieces = 28,
			Orbit = 6,
			Hold = 5,
			Stinger = "new_slime",
		},
		dual = {
			Tag = "Dual",
			Burst = "sunburst",
			Wheel = "sunburst",
			Gold = "#ffd75e",
			Pieces = 40,
			Orbit = 8,
			Hold = 6,
			Stinger = "dual",
		},
		material = {
			Tag = "Material",
			Burst = "prism",
			Wheel = "prism",
			Pieces = 40,
			Orbit = 8,
			-- the Material's glitter falls from above the whole screen instead of being thrown out
			Rain = true,
			Hold = 6,
			Stinger = "new_slime",
		},
		secret = {
			Tag = "Secret",
			Burst = "arcane",
			Wheel = "sunburst",
			Wheel2 = "arcane",
			Wheel2Spin = 9,
			Violet = "#b478ff",
			Pieces = 64,
			Orbit = 12,
			Hold = 8,
			Stinger = "secret",
		},
	},
}

-- ===== The tutorial and the intros (docs/GAMEPLAY.md §12; rules in shared/Guide, server/Guide, client/UiGuide) =====
Config.Guide = {
	-- The first-time tutorial, in order; after the last step it is "done". Each step's line, target and check: shared/Guide.
	Steps = {
		"book",
		"fish",
		"garden",
		"food",
		"pair",
		"egg",
		"hatch",
		"market",
		"sell",
		"smithy",
		"home",
		"pads",
		"team",
		"attack",
		"win",
		"social",
	},
	-- The intros of later features, most urgent first: each opens once, when its feature starts to matter.
	Intros = {
		"ghost",
		"vault",
		"full",
		"upgrade",
		"repeat",
		"team2",
		"team3",
		"team4",
		"kitchen",
		"dish",
		"training",
		"recipes",
		"rewards",
		"index",
		"dungeon",
	},
	-- The Smithy step pays this into the materials when it opens (the owner, 2026-11-15: enough for the first Common weapon).
	StarterKit = { wood = 3, silk = 3, ore = 3, crystal = 3 },
	-- (a step or intro id a request may name is at most this long)
	IdMaxLength = 16,
	-- The server looks at every player's step this often.
	CheckSeconds = 1,
	-- "Home" and "at the Market": the character stands within this share of a plot's side of its plot's (or the Market's)
	-- centre.
	HomeShare = 0.55,
	-- The client. The line sits on a card at the top edge, under the topbar; buttons at its ends.
	CardWidth = 440,
	CardHeight = 52,
	-- The world pointer: the owner's gold arrow over the target, pointing down, bobbing; pixels and studs.
	PointerSize = 64,
	PointerLift = 5,
	PointerBobStuds = 0.8,
	PointerBobSeconds = 0.9,
	PointerMaxDistance = 2000,
	-- The arrow beside a button on the screen, and the button's slow pulse.
	HudPointerSize = 44,
	HudPointerGap = 2,
	HudPointerBobPixels = 8,
	PulseScale = 1.12,
	PulseSeconds = 0.6,
	-- The trail of arrows on the ground from the character's feet to the target, shown while farther than TrailMinStuds:
	-- at most TrailMaxArrows, TrailSpacing apart, creeping forward at TrailSpeed (studs, studs a second).
	TrailArrowStuds = 1.8,
	TrailMaxArrows = 20,
	TrailSpacing = 3,
	TrailSpeed = 3,
	TrailStartStuds = 2,
	TrailEndStuds = 3,
	TrailMinStuds = 14,
	TrailFootDrop = 2.6,
	TrailLift = 0.6,
	TrailTransparency = 0.1,
	-- A screen the server cannot see (the book, the food panel) is looked for this often while its step waits.
	SeenPollSeconds = 0.25,
}

-- ===== Rewards for coming back (docs/GAMEPLAY.md §13; rules in shared/Rewards, server/Rewards, client/UiRewards) =====
-- A day is the UTC day. Coins in a reward are `coins` times the price of the village's cheapest next upgrade (so a reward
-- keeps its worth as the farm grows), rounded to two figures, never under CoinFloor. `luck` is minutes of the luck
-- potion (Config.Luck.Potion): it adds to the time left, up to LuckMaxMinutes. Paid coins are not held by the vault.
-- A reward (docs/MONETIZATION.md §4) is { coins = share, luck = minutes, spins = n, items = { { kind, id, count } } }; an
-- item's kind is "food" (a raw food, into the storehouse), "dish" (into the fridge), "material" (farm.materials, an id of
-- Config.Dungeon.Materials) or "gear" (the gear bag, an id of Config.Smithy.Gear). Food and dishes that do not fit the
-- storehouse or the fridge are lost, as the Dungeon's food drop is.
type RewardItem = { kind: string, id: string, count: number }
type Reward = { coins: number?, luck: number?, spins: number?, items: { RewardItem }? }
type Gift = { minutes: number, coins: number?, luck: number?, spins: number?, items: { RewardItem }? }
type Milestone = { total: number, coins: number?, luck: number?, spins: number?, items: { RewardItem }? }
type Goal = {
	id: string,
	kind: string,
	need: number,
	coins: number?,
	luck: number?,
	spins: number?,
	items: { RewardItem }?,
}
type WeeklyQuest = { kind: string, need: number, reward: Reward }
type WheelSlice = { id: string, name: string, weight: number, reward: Reward }

local function food(id: string, count: number): RewardItem
	return { kind = "food", id = id, count = count }
end
local function material(id: string, count: number): RewardItem
	return { kind = "material", id = id, count = count }
end
local function potion(id: string, count: number): RewardItem
	return { kind = "potion", id = id, count = count }
end
-- The food basket: a few of the farm's ordinary foods.
local FoodBasket = { food("fish", 3), food("carrot", 3), food("cabbage", 3) }

Config.Rewards = {
	CoinFloor = 100,
	LuckMaxMinutes = 120,
	FoodBasket = FoodBasket,
	-- The daily check-in: day n of a run of days in a row, then day 1 again. A day missed starts the run over.
	Daily = {
		{ coins = 0.5, items = FoodBasket },
		{ coins = 0.75, spins = 1 },
		{ coins = 1, items = { material("ore", 5) } },
		{ luck = 30, items = { material("rare_part", 2) } },
		{ coins = 1.5, spins = 2, items = { material("recruit_token", 1) } },
		{ coins = 2, items = { material("monster_core", 1) } },
		{ coins = 3, luck = 60, spins = 3, items = { material("monster_core", 2), material("recruit_token", 2) } },
	} :: { Reward },
	-- Milestones of the total check-ins taken (a run broken does not lose them): each is claimed once, by hand.
	CheckinMilestones = {
		{ total = 14, coins = 4, spins = 3 },
		{ total = 30, coins = 6, spins = 5, items = { { kind = "gear", id = "charm-core", count = 1 } } },
		{ total = 60, coins = 10, spins = 8, items = { material("monster_core", 3) } },
		{ total = 100, coins = 16, spins = 12, luck = 60, items = { material("boss_essence", 2) } },
	} :: { Milestone },
	-- Daily quests: QuestCount a day (easy, medium, medium, hard), drawn from the kinds that fit the farm by a dice of the
	-- player and the day; quest n asks the n-th share of its kind's { least, most } and pays QuestRewards[n]. All of them
	-- claimed: QuestBonus once. FreeRerolls redraws a day are free; more come from Robux (Rewards.rerollQuest, paid).
	-- The kinds are measured by a lifetime count (shared/Rewards.count): wave = Slime Dungeon waves cleared, arena =
	-- Arena attacks settled, craft = gear made at the Smithy, cook = dishes cooked, fish = fish caught, harvest = crops
	-- harvested, find = kinds of slime found, spin = Lucky Wheel spins, play = minutes played.
	QuestCount = 4,
	QuestKinds = {
		"breed",
		"hatch",
		"sell",
		"feed",
		"win",
		"upgrade",
		"wave",
		"arena",
		"craft",
		"cook",
		"fish",
		"harvest",
		"find",
		"spin",
		"play",
	},
	QuestNeed = {
		breed = { 1, 3 },
		hatch = { 1, 3 },
		sell = { 1, 3 },
		feed = { 10, 30 },
		win = { 4, 12 },
		upgrade = { 1, 2 },
		wave = { 2, 6 },
		arena = { 1, 3 },
		craft = { 1, 2 },
		cook = { 2, 6 },
		fish = { 4, 12 },
		harvest = { 4, 12 },
		find = { 1, 2 },
		spin = { 1, 1 },
		play = { 5, 20 },
	},
	QuestRewards = {
		{ coins = 0.3, items = FoodBasket },
		{ coins = 0.5, items = { material("ore", 2) } },
		{ coins = 0.7, items = { material("rare_part", 1) } },
		{ coins = 1, items = { material("monster_core", 1) } },
	} :: { Reward },
	QuestBonus = { luck = 20, spins = 1 } :: Reward,
	FreeRerolls = 1,
	-- "sell" is drawn only for a village of at least this many slimes (the last ones cannot be sold).
	QuestSellMinSlimes = 6,
	-- These kinds are drawn only for a village of at least this level (the Dungeon's own door, Config.Dungeon.EnterMinVillageLevel,
	-- is 15: the waves, the Smithy's materials and a team for the Arena all come from there). cook, fish and harvest are drawn
	-- only while a slime works in that area.
	QuestMinVillage = { wave = 15, arena = 15, craft = 15 },
	QuestWorkArea = { cook = "kitchen", fish = "fishing", harvest = "garden" },
	-- Weekly quests (a UTC week from Monday 00:00, as the Arena's): these five every week, each measured from the week's
	-- start. All five claimed: the Weekly Chest, once. Kept to what any village can do.
	Weekly = {
		{ kind = "hatch", need = 15, reward = { spins = 2 } },
		{ kind = "feed", need = 150, reward = { coins = 2, items = { material("ore", 5) } } },
		{ kind = "win", need = 100, reward = { items = { material("monster_core", 1) } } },
		{ kind = "breed", need = 20, reward = { coins = 1.5, items = { material("rare_part", 3) } } },
		{ kind = "play", need = 120, reward = { spins = 3 } },
	} :: { WeeklyQuest },
	WeeklyChest = {
		coins = 8,
		spins = 5,
		items = { material("monster_core", 2), material("boss_essence", 1), material("recruit_token", 3) },
	} :: Reward,
	-- Online gifts: minutes played this UTC day (earlier visits count); each taken once a day.
	Online = {
		{ minutes = 1, coins = 0.2 },
		{ minutes = 3, items = FoodBasket },
		{ minutes = 5, coins = 0.4 },
		{ minutes = 10, luck = 10 },
		{ minutes = 15, items = { material("ore", 3) } },
		{ minutes = 20, coins = 0.8 },
		{ minutes = 30, luck = 10, items = { material("rare_part", 1) } },
		{ minutes = 45, coins = 1, items = { { kind = "dish", id = "grilledFish", count = 1 } } },
		-- (the hour's gift also brings the Inn's Recruit Token, the owner 2026-12-02: "thưởng daily/hourly rewards")
		{ minutes = 60, coins = 1.5, spins = 1, items = { material("recruit_token", 1) } },
	} :: { Gift },
	-- The server writes the minutes played into the save this often (and when the player leaves).
	OnlineFlushSeconds = 60,
	-- The server looks at every player's rewards this often.
	CheckSeconds = 1,
	-- The client: the rewards sheet, a tile of the check-in and online grids, a quest row, a card of the Index.
	SheetWidth = 520,
	SheetHeight = 440,
	-- (four check-in days a row, three online gifts a row)
	TileWidth = 108,
	OnlineTileWidth = 148,
	TileHeight = 112,
	-- a row of the Quests, Weekly and Goals lists: its height (a touch button inside), the one for a narrow screen where the
	-- buttons go on a second line, the reward's width, a picture in a tile and in a row, the Claim button's width, the red dot
	-- on a tab
	QuestRowHeight = 64,
	QuestRowHeightNarrow = 98,
	RewardWidth = 116,
	TilePartIcon = 22,
	RowPartIcon = 20,
	ClaimWidth = 76,
	TabDot = 14,
	IndexCell = 96,
	IndexCellHeight = 118,
	-- The pictures of a gift waiting on an Index card (client/UiIndex).
	IndexGiftIcon = 20,
	-- An Index card whose slime is not found yet shows the slime's own picture, darkened: the only light on it is this
	-- ambient colour (its textures still read, so the player sees what to look for). A found Secret has no art yet and
	-- stays a golden shadow (Ui.Colours.Gold).
	LockedAmbient = "#55463d",
	-- The Index builds its cards this many a frame, and the pictures of the cards in view this many a frame, so opening
	-- it (150 kinds) never stalls a phone for a frame.
	IndexCardsPerFrame = 10,
	IndexPicturesPerFrame = 2,
	-- The red dot on the Rewards button while something waits.
	BadgeSize = 18,
}

-- ===== Community rewards: favorite the game, join the owner's group (shared/Social; the tutorial's last step) =====
-- Each is paid once per player, a reward of Config.Rewards' kind (coins are shares of the cheapest next upgrade).
Config.Social = {
	-- The owner's Roblox community (group) id. 0 = not set yet: the group's reward and button stay hidden.
	GroupId = 0,
	-- The place the favorite prompt names; 0 = the place being played (game.PlaceId).
	PlaceId = 0,
	Favorite = { coins = 3, luck = 30, spins = 3 } :: Reward,
	Group = { coins = 5, luck = 60, spins = 5, items = { material("monster_core", 2) } } :: Reward,
	-- A player may ask the server to check them again only this often (each check asks Roblox's web services).
	CheckCooldownSeconds = 3,
	-- The client waits at most this long for the player to answer Roblox's favorite prompt.
	PromptWaitSeconds = 60,
}

-- ===== What players do, for the owner's Creator Hub dashboards (server/Analytics, docs/ANALYTICS.md) =====
Config.Analytics = {
	-- The one currency the Economy page shows.
	Currency = "Coins",
	-- Coin flows are summed per player and reason and sent this often (and when the player leaves): Roblox takes at most
	-- 120 + 20 x players events a minute, and a fight or a sale burst one by one would pass it.
	FlushSeconds = 60,
}

-- ===== The players' own words: stars, a topic and a short line (server/Feedback, client/UiFeedback) =====
Config.Feedback = {
	-- The topics a player can pick, in order.
	Topics = { "Fun", "Too hard", "Too slow", "Bug", "Idea" },
	-- The longest line a player can write.
	MaxChars = 300,
	-- One message a player this often.
	CooldownSeconds = 600,
	-- The card opens by itself once, after this much play with the tutorial done.
	AskAfterSeconds = 1800,
	-- How often the server looks whether a player is due to be asked.
	CheckSeconds = 30,
	-- The DataStore the messages are kept in: one key a day (UTC, "2026-11-27"), at most DayCap messages a day.
	StoreName = "Feedback1",
	DayCap = 2000,
}

-- ===== Goals: permanent milestones, each paid once (shared/Rewards, the Goals tab of the Rewards sheet) =====
-- A goal is claimed by hand once its count (shared/Rewards.goalCount) reaches `need`; the reward is Config.Rewards' kind of
-- reward. kind: hatch (eggs hatched), find (kinds of slime found), village (the village level), sell (slimes sold), dungeon
-- (the best Slime Dungeon level cleared), arena (Arena attacks), craft (gear made), wave (Dungeon waves cleared). The list
-- order is the order the tab shows. An id is saved when claimed: never rename one.
Config.Goals = {
	List = {
		{ id = "hatch10", kind = "hatch", need = 10, coins = 1 },
		{ id = "hatch50", kind = "hatch", need = 50, coins = 2, spins = 1 },
		{ id = "hatch200", kind = "hatch", need = 200, coins = 4, spins = 2, items = { material("rare_part", 3) } },
		{
			id = "hatch1000",
			kind = "hatch",
			need = 1000,
			coins = 12,
			spins = 5,
			items = { material("monster_core", 2) },
		},
		{ id = "find10", kind = "find", need = 10, coins = 1 },
		{ id = "find25", kind = "find", need = 25, coins = 2, spins = 1 },
		{ id = "find50", kind = "find", need = 50, coins = 4, spins = 2 },
		{ id = "find100", kind = "find", need = 100, coins = 8, spins = 4, items = { material("monster_core", 1) } },
		{ id = "find150", kind = "find", need = 150, coins = 15, spins = 8, items = { material("boss_essence", 1) } },
		{ id = "village10", kind = "village", need = 10, coins = 2 },
		{ id = "village20", kind = "village", need = 20, coins = 4, spins = 2 },
		{
			id = "village30",
			kind = "village",
			need = 30,
			coins = 6,
			spins = 3,
			items = { material("monster_core", 1) },
		},
		{ id = "village40", kind = "village", need = 40, coins = 8, spins = 4 },
		{
			id = "village50",
			kind = "village",
			need = 50,
			coins = 12,
			spins = 6,
			items = { material("boss_essence", 1) },
		},
		{ id = "sell10", kind = "sell", need = 10, coins = 0.5 },
		{ id = "sell100", kind = "sell", need = 100, coins = 2, spins = 1 },
		{ id = "sell500", kind = "sell", need = 500, coins = 5, spins = 3 },
		{ id = "dungeon3", kind = "dungeon", need = 3, spins = 1, items = { material("ore", 5) } },
		{ id = "dungeon10", kind = "dungeon", need = 10, spins = 2, items = { material("rare_part", 5) } },
		{ id = "dungeon25", kind = "dungeon", need = 25, spins = 4, items = { material("monster_core", 2) } },
		{ id = "wave10", kind = "wave", need = 10, items = { material("ore", 3) } },
		{ id = "wave50", kind = "wave", need = 50, spins = 2 },
		{ id = "wave200", kind = "wave", need = 200, spins = 5, items = { material("monster_core", 1) } },
		{ id = "arena10", kind = "arena", need = 10, spins = 1 },
		{ id = "arena50", kind = "arena", need = 50, coins = 3, spins = 3 },
		{ id = "arena200", kind = "arena", need = 200, spins = 6, items = { material("monster_core", 2) } },
		{ id = "craft1", kind = "craft", need = 1, coins = 1, spins = 1 },
		{ id = "craft5", kind = "craft", need = 5, spins = 2, items = { material("rare_part", 3) } },
		{ id = "craft20", kind = "craft", need = 20, spins = 5, items = { material("boss_essence", 1) } },
	} :: { Goal },
}

-- ===== The Inn's wanderers (the owner, 2026-12-02; rules shared/Wanderers, server/Inn, client/UiInn) =====
-- Every CycleSeconds of server time (the same hour for everyone) a new group of wandering slimes sits at the bar in front
-- of the Inn for StaySeconds, then leaves, and the bar stands empty until the next hour. Guests: how many come, by the
-- Inn's era (it is built at village level Config.VillagePlan.Inn[4] and takes the next era's look every EraLevels levels
-- after that). A guest is born by breeding's own rules, from two plain parents of different colours (Config.Inheritance
-- plainOther, with the farm's luck and its breeding area's rare factor), at LevelBand of the farm's strongest slime.
-- Inviting one costs Recruit Tokens (Token, a Config.Dungeon.Materials id): Price by its kind (a material slime by its
-- tier), times 1 + Surcharge for every share of level above the farm's strongest (+10 %, the band's top: x1.5), rounded up.
Config.Inn = {
	CycleSeconds = 3600,
	StaySeconds = 2700,
	Guests = { 2, 3, 4, 5, 6 },
	EraLevels = 10,
	LevelBand = { 0.95, 1.10 },
	Price = { none = 3, dual = 12, secret = 60, material = { common = 15, rare = 25, precious = 50 } },
	Surcharge = 5,
	Token = "recruit_token",
	-- The bar terrace (InnBar1..5, one an era, server/VillageCivic): the middle of its counter's front edge stands this far
	-- across the Inn's front from its middle (its door's line) and this far out before it, turned as the Inn, its back to
	-- the Inn's door, in the lawn between the ring road (inner edge 53 from the plaza's middle), the plaza (26 at era 5)
	-- and the pantry's lane: the spot that keeps the 1.5x era 5 bar off all three (searched in play, 2026-12-03).
	Bar = { 9, 28.5 },
	-- how many times its real size the whole bar is built, its counter, seats and guests' spots with it (the owner,
	-- 2026-12-03: "hơi nhỏ so với kích thước của slime", sized to the slimes; every number below is the real one)
	Scale = 1.5,
	-- the counter's solid (players and slimes keep out of it): its length by era, its top and depth (studs; 1.1 x 0.6 m)
	Counter = { 6.86, 9.15, 11.44, 14.3, 17.16 },
	CounterTop = 3.15,
	CounterDeep = 1.72,
	-- how far the bar reaches on its +x side by era (studs before Scale, from the Blender log): its barrels and lamp
	-- stand past it
	BarEnd = { 6.0, 6.6, 9.2, 9.8, 11.1 },
	-- the string lights from the bar's back corner posts to the Inn (the owner, 2026-12-03; then: "dây đèn lơ lửng
	-- trong không khí", each end now on an iron eye in a real member): where they meet the Inn's floor beam across its
	-- front (studs from its middle, either side of the bay window; the door is at -6.5), the beam's height and face, the
	-- cords' sag; and on the bar,
	-- an era's two posts' back faces just under the beam over them (x, y, z in the bar's frame, measured by rays on each
	-- era's model at its 1.5x; era 4's steel frame is not quite even)
	-- (the riveted floor beam between the storeys, 10.1-10.9 up, face -2.07 to -2.22: either side of the porch roof,
	-- clear of the bay window's roof on the left; 16.4 up they had landed on the upper storey's plaster by a window)
	Festoon = { 0.5, 13.5 },
	FestoonHeight = 10.5,
	FestoonFront = -2.15,
	FestoonSag = 1.5,
	FestoonBar = {
		{ { -7, 9.8, 7.68 }, { 7, 9.8, 7.68 } },
		{ { -8.8, 10.9, 7.62 }, { 8.8, 10.9, 7.62 } },
		{ { -10.6, 10.8, 8.27 }, { 10.6, 10.8, 8.27 } },
		{ { -12.4, 10.2, 7.7 }, { 12.2, 9.7, 7.64 } },
		{ { -14, 11.8, 8.3 }, { 14, 11.8, 8.3 } },
	},
	-- the greenery round them (the owner, 2026-12-03): the Inn's side walls (studs from its middle, every era) and the
	-- bar's back an era: the farthest its model reaches towards the Inn below 2.5 studs, by rays (the first era's bar
	-- has no back wall and its two keg barrels stand out to 9.4: "các bồn hoa ... bị chèn đè lên các vật phẩm khác")
	InnWall = 15.75,
	BarBack = { 9.4, 8.7, 8.7, 8.7, 8.6 },
	-- Where the guests sit, by the Inn's era: { x, y, z, face } in the bar's frame (x across, y the seat's top over the
	-- ground, z towards the Inn: guests at -z; face in degrees, the way the guest looks = (sin, cos): 0 the counter, 90 /
	-- -90 across to a table), from art/models/granary/blender/innbar_seats.txt. The first `count` seats are used.
	Seats = {
		{ { -2.43, 2.15, -1.29, 0 }, { 2.43, 2.15, -1.29, 0 } },
		{ { -3.57, 2.15, -1.29, 0 }, { 0, 2.15, -1.29, 0 }, { 3.57, 2.15, -1.29, 0 } },
		{ { -4.72, 2.15, -1.29, 0 }, { 4.72, 2.15, -1.29, 0 }, { -5.09, 1.29, -6.58, 90 }, { -1.2, 1.29, -6.58, -90 } },
		{
			{ -6.15, 2.15, -1.29, 0 },
			{ -3.07, 2.15, -1.29, 0 },
			{ 0, 2.15, -1.29, 0 },
			{ 3.07, 2.15, -1.29, 0 },
			{ 6.15, 2.15, -1.29, 0 },
		},
		{
			{ -7.58, 2.15, -1.29, 0 },
			{ 7.58, 2.15, -1.29, 0 },
			{ -7.38, 1.29, -6.58, 90 },
			{ -3.49, 1.29, -6.58, -90 },
			{ 3.49, 1.29, -6.58, 90 },
			{ 7.38, 1.29, -6.58, -90 },
		},
	},
	-- how close (studs, on the ground) the character stands to a seat to recruit its guest
	InviteStuds = 10,
	-- how often the server looks at whether the guests must change (seconds)
	RefreshSeconds = 5,
	-- what the player is told when a recruit is refused
	Reasons = {
		GONE = "They have left",
		NO_GUEST = "Nobody there",
		TAKEN = "Already recruited",
		SLIME_CAP_REACHED = "Village full",
		NO_TOKENS = "Not enough tokens",
		TOO_FAR = "Stand beside the guest",
	},
}

-- ===== The Town Hall's orders (the owner, 2026-12-03; rules shared/TownOrders, requests via VillageRequests) =====
-- Each UTC day three orders are rolled for the player (saved as rolled, `farm.orders`), one a tier, for goods the player
-- already makes, handed in at the Town Hall (open from its step, Config.VillagePlan.TownHall[4]). A tier takes its goods
-- from one store: `source` "food" a raw fish or vegetable of the storehouse, "material" a build material of the bag (a
-- Config.Harvest tier the village level and the pickaxes already open), "dish" a dish of the fridge (a recipe the kitchen
-- can cook that the Market also buys). How many: `base` plus one for every `step` village levels. Reward: `coins` is a share
-- of the cheapest next upgrade (Rewards.coinBase, as the daily quests pay) and a dish order pays at least Markup times what
-- its dishes sell for at the Market, so handing in is never worse than selling; `tokens` Recruit Tokens (the hard order only:
-- one a day keeps the token road near the plan's 3-4 a day for a keen player).
Config.TownHall = {
	Tiers = {
		{ id = "easy", source = "food", base = 6, step = 5, coins = 0.3, tokens = 0 },
		{ id = "medium", source = "material", base = 6, step = 5, coins = 0.6, tokens = 0 },
		{ id = "hard", source = "dish", base = 2, step = 10, coins = 1.2, tokens = 1 },
	},
	Markup = 1.25,
	-- A saved order past these is damaged (repair drops the day's orders; the next look rolls afresh).
	MaxCount = 99,
	MaxCoins = 100000000,
	MaxTokens = 9,
	-- Where the player must stand: this far (studs, on the ground) from the point `Door` = { across, out } before the Town
	-- Hall's front-centre foot (out along the way its front looks), i.e. at its steps. The hall is 45 studs wide.
	Door = { 0, 6 },
	RangeStuds = 16,
	Reasons = {
		NO_HALL = "The Town Hall is not built yet",
		NO_ORDER = "That order is gone",
		TAKEN = "Already handed in",
		SHORT = "Not enough goods",
		TOO_FAR = "Stand at the Town Hall's steps",
	},
}

-- ===== The bandstand's concert (the owner, 2026-12-03; rules shared/Concert, the show client/ConcertStage) =====
-- Every CycleSeconds (server clock, from Offset) a show of ShowSeconds: ONE free slime takes the stage and up to #Crowd
-- others cheer in the crowd's places before it; only slimes with no job come (Brain: a worker never gets this far), each
-- keeps its place until the show ends. PerformScore / CheerScore: how strongly a free slime wants to go (a "play" pastime,
-- above every other pastime, below a waiting errand). None set out with less than LastCallSeconds of the show left.
-- The places: the performer on the bandstand's drum, StageForward from its middle toward the ramp (ahead of the music stand
-- and drum that stand in the middle), up its ramp (EdgeInset in from the drum's rim at the top, FootOut out from the ramp's
-- foot on the ground); the crowd on the ground before it, { across, out } from the ramp's foot
-- (two rows, 4.5 studs apart: more than Brain.StopStuds, so nobody is pushed out of its place).
-- The show (all clients in step by the server's ConcertStart / ConcertEnd): Intro, then one Act a Phrase of PhraseBeats at
-- Bpm, in turn, then the Finale and the Bow at the end.
Config.Concert = {
	CycleSeconds = 1200,
	ShowSeconds = 180,
	Offset = 0,
	PerformScore = 45,
	CheerScore = 40,
	LastCallSeconds = 25,
	EdgeInset = 1.5,
	FootOut = 1.5,
	StageForward = 3,
	Crowd = {
		{ -4.5, 5 },
		{ 4.5, 5 },
		{ -9, 5 },
		{ 9, 5 },
		{ -2.2, 9.5 },
		{ 2.2, 9.5 },
		{ -6.7, 9.5 },
		{ 6.7, 9.5 },
		{ -11.2, 9.5 },
		{ 11.2, 9.5 },
	},
	Bpm = 120,
	IntroSeconds = 12,
	PhraseBeats = 16,
	Acts = { "groove", "spin", "jump", "wave", "call" },
	FinaleSeconds = 16,
	BowSeconds = 5,
	-- The faces (Expressions ids) by act: the performer's, and the crowd's (a slot takes the (slot % n + 1)-th, so a crowd
	-- does not wear one face); `call` has two halves, the performer calling and the crowd answering.
	Faces = {
		stage = {
			intro = { "proud" },
			groove = { "wink", "happy" },
			spin = { "exciting" },
			jump = { "dare", "exciting" },
			wave = { "happy" },
			call = { "laughing", "proud" },
			finale = { "exciting", "laughing" },
			bow = { "loved" },
		},
		crowd = {
			intro = { "curious", "admiring", "happy" },
			groove = { "happy", "laughing", "wink" },
			spin = { "laughing", "exciting", "surprise" },
			jump = { "exciting", "laughing", "dare" },
			wave = { "laughing", "happy", "exciting" },
			call = { "admiring", "exciting" },
			finale = { "loved", "exciting", "laughing" },
			bow = { "loved", "admiring", "happy" },
		},
	},
	-- The performer slides along the stage's front while it grooves and in the finale (studs either way, a slide a phrase).
	SlideStuds = 3.5,
	-- The show's lights, built on this client only while a show runs and the camera is within ShowStuds of the stage: Spots
	-- lights above the drum's rim Lift high, each a SpotLight and a beam onto the stage or swept over the crowd; Glow a light
	-- on the performer. The colours go round, one a beat.
	Lights = {
		ShowStuds = 220,
		Spots = 4,
		Lift = 10,
		RimShare = 0.85,
		Colours = {
			{ 255, 70, 170 },
			{ 70, 200, 255 },
			{ 255, 200, 60 },
			{ 140, 255, 110 },
			{ 190, 110, 255 },
		},
		Texture = "band_white",
		Core = { Width = { 0.6, 3.5 }, Fade = { 0.35, 0.92 }, Brightness = 2.2 },
		Haze = { Width = { 2, 8 }, Fade = { 0.75, 0.97 }, Brightness = 1 },
		Spot = { Brightness = 6, Range = 30, Angle = 30 },
		Glow = { Brightness = 3, Range = 14 },
		-- how far a crowd beam's spot sweeps (studs either way of the crowd's middle) and how often (beats a sweep)
		Sweep = 9,
		SweepBeats = 8,
	},
	-- The effects (VfxLib ids): Land on the performer's big landings, Hearts over a cheering slime now and then (Every beats,
	-- one at a time), Bubbles over the crowd's wave, Finale on the stage at the finale's peak beats.
	Fx = {
		Land = "burst.reward_glitter",
		Hearts = "skill.cghow_heart_attack",
		HeartsEvery = 6,
		Bubbles = "burst.cghow_bubbles",
		Finale = { "burst.prism_pop", "burst.reward_glitter" },
		Scale = 0.8,
	},
}

-- ===== The Lucky Wheel (docs/MONETIZATION.md §3; rules in shared/Wheel, the screen in client) =====
-- Spins: FreePerDay a UTC day, lost if not used (VipFreePerDay more for a VIP), and a bank of spins that never expires (check-in
-- days, quests, the 60-minute online gift, the wheel itself and Robux fill it; BankCap is only a sanity ceiling for a damaged
-- save). The server rolls the slice by Weight (the odds are shown on the wheel's screen as Weight / the sum); `reward` is a
-- Config.Rewards reward (coins as a share of Rewards.coinBase). Never reorder the slices without the screen: the client draws
-- them in this order and turns the wheel to the index the server answers.
Config.Wheel = {
	FreePerDay = 1,
	VipFreePerDay = 1,
	BankCap = 9999,
	Slices = {
		{ id = "coinsSmall", name = "Coins", weight = 30, reward = { coins = 0.5 } },
		{ id = "coinsBig", name = "Big Coins", weight = 14, reward = { coins = 1.5 } },
		{ id = "food", name = "Food Basket", weight = 14, reward = { items = FoodBasket } },
		{ id = "luck", name = "Luck Potion", weight = 12, reward = { luck = 20 } },
		-- The Inn's Recruit Token took Iron Ore's place (the owner, 2026-12-02), at a low weight because spins are also sold
		-- for Robux: the rest of Iron Ore's 10 went back to the small coins. Same place, so the painted face still fits.
		{ id = "token", name = "Recruit Token", weight = 4, reward = { items = { material("recruit_token", 1) } } },
		{ id = "fragment", name = "Core Fragments", weight = 9, reward = { items = { material("rare_part", 3) } } },
		{ id = "spin", name = "Free Spin", weight = 7, reward = { spins = 1 } },
		{ id = "core", name = "Monster Core", weight = 5, reward = { items = { material("monster_core", 1) } } },
		{
			id = "jackpot",
			name = "JACKPOT",
			weight = 3,
			reward = { coins = 5, luck = 60, items = { material("boss_essence", 1) } },
		},
		-- The two egg potions, 1 % each (taken from the small coins' 26; the weights still sum to 100). Appended: the wheel's
		-- art reads the slices in this order.
		{ id = "potionMutation", name = "Mutation Potion", weight = 1, reward = { items = { potion("mutation", 1) } } },
		{ id = "potionStat", name = "Stat Potion", weight = 1, reward = { items = { potion("stat", 1) } } },
	} :: { WheelSlice },
}

-- ===== The Index pays for finding (shared/Hatching, server/Rewards, client toast) =====
-- The first time a kind of slime is hatched on a farm it pays coins once, by how hard it is to find: a plain colour, a Dual,
-- a Material, a Secret. A camp-1 fight pays about 800 and a plain slime sells for 100 (Economy.SellBase), so a plain find is
-- a small thank-you and a Secret is a prize. Paid straight into the purse like a sale: the vault's ceiling does not hold it.
-- Kinds found before this paid nothing (they were never asked to).
-- Each kind found also holds a gift on its own card in the Index (the owner, 2026-11-27: "thêm phần thưởng khi unlock các
-- màu trong index"), claimed by tapping the card (shared/Rewards.claimIndex), once per kind: a Config.Rewards reward, by how
-- hard the kind is to find (11 colours, 55 Duals, 18 Materials, 66 Secrets). The starter colour's gift is there from the start.
Config.Index = {
	DiscoverCoins = { plain = 100, dual = 400, material = 800, secret = 2000 },
	Gifts = {
		plain = { spins = 1 },
		dual = { luck = 10, items = { material("rare_part", 1) } },
		material = { spins = 1, items = { material("ore", 5) } },
		secret = { spins = 1, items = { material("monster_core", 1) } },
	} :: { [string]: Reward },
}

-- ===== The screen kit (src/client/Ui*.luau): the owner's art, palette, fonts and sizes =====
-- Every image is the owner's own art from reference/goo-lineage-web/assets, trimmed to its bounds only and uploaded
-- (art-pipeline). An id of 0 is a picture that does not exist yet: the client logs it once and shows a stand-in.
Config.Ui = if script then require(script.Parent.ConfigUi) else require("./ConfigUi")
Config.Sound = if script then require(script.Parent.ConfigSound) else require("./ConfigSound")

-- A weapon's own skill (Config.Classes.Skills `does`) draws and sounds like its behaviour until it gets an art of its own
-- (docs/WEAPONS.md §3.8): the behaviour's entry is borrowed where the skill's key has none.
do
	local looks: any = Config.Zombies.View.Skill.Looks
	local slowed: any = Config.Zombies.View.Status.Looks.slowed.variants
	local sound: any = Config.Sound
	for key, skill: any in Config.Classes.Skills :: any do
		local does = skill.does
		if does then
			looks[key] = looks[key] or looks[does]
			slowed[key] = slowed[key] or slowed[does]
			sound.Elements[key] = sound.Elements[key] or sound.Elements[does]
			sound.Impacts[key] = sound.Impacts[key] or sound.Impacts[does]
		end
	end
end

-- Asynchronous Arena: a broad beginner ladder, with a small summit for established teams.
Config.Arena = if script then require(script.Parent.ConfigArena) else require("./ConfigArena")

-- The village's roads and open zones between the six landmarks (shared/VillagePlan).
Config.VillagePlan = if script then require(script.Parent.ConfigVillagePlan) else require("./ConfigVillagePlan")

return Config
