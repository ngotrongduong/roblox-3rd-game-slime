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
	-- hatch; courting is not slowed much).
	CourtshipPerLevelSeconds = 0.5,
	CourtshipLevelBase = 4,
	LayEnergy = 30,
	IncubationPerBabyLevel = 2,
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
	-- a fight lasts about 25 s to watch at any level
	DamageScale = 0.3,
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
		-- The two bosses of the Slime Dungeon's Sunny Meadow (Config.Dungeon): the Rotbloom shakes every slime at once,
		-- Bramblehorn charges the target with a heavy blow that throws the thorns about it (the original's charge: x2.0 on
		-- the target, x0.6 beside it).
		bloomshell = { kind = "all", name = "Pollen Shockwave", every = 5, factor = 0.5, stun = 0.6, windup = 1.2 },
		bramblehorn = {
			kind = "splash",
			name = "Thorn Charge",
			every = 4,
			factor = 2,
			splash = 0.6,
			spread = 2,
			windup = 1.2,
		},
		-- The two of the Mushroom Grove: the Sporegorge bursts a cloud of spores over every slime, the Hollowheart slams the
		-- ground under its target and the slimes beside it.
		sporeburst = { kind = "all", name = "Spore Burst", every = 4, factor = 0.5, stun = 0.5, windup = 1.2 },
		bearslam = {
			kind = "splash",
			name = "Den Slam",
			every = 4,
			factor = 2.4,
			splash = 0.7,
			spread = 3,
			windup = 1.2,
		},
		-- The two of Ember Lava: the Magmaw stamps its target and the slimes beside it, the Calderos makes the ground
		-- erupt under every slime at once (a step heavier than the Grove's, as the map's monsters are).
		lavastomp = {
			kind = "splash",
			name = "Magma Stomp",
			every = 4,
			factor = 2.6,
			splash = 0.75,
			spread = 3,
			windup = 1.2,
		},
		eruption = { kind = "all", name = "Eruption", every = 5, factor = 0.6, stun = 0.6, windup = 1.2 },
		-- The two of Frozen Ice, each a skill kind of its own: the Rimetusk lowers its tusks and rams its target twice
		-- (two blows that each weigh a step more than the Magmaw's share of a stomp), the Frostmaw howls a blizzard over every
		-- slime at once, and the cold holds each one a moment longer than the eruption's heat.
		tuskcharge = { kind = "multi", name = "Tusk Charge", every = 4, factor = 1.4, hits = 2, windup = 1.2 },
		blizzard = { kind = "all", name = "Blizzard", every = 5, factor = 0.65, stun = 0.7, windup = 1.2 },
	},
}

-- Props from the free library (art/library, CC0): Quaternius' Fantasy Props MegaKit, made small by tools/library/take_props.ps1,
-- imported by the owner (2026-11-08); the server puts each together from its meshes (server/LibraryKit) and the stages place
-- them by name like the kit's own models. Each part: its mesh, its picture (a trim sheet, Textures), its size and its centre
-- from the prop's foot, in studs of the imported model (any size: `place` scales a prop to its slot).
Config.LibraryKit = {
	Textures = {
		F = "rbxassetid://88131378238308", -- wood (T_Trim_Furniture, art/models/props/quaternius)
		M = "rbxassetid://71855764790861", -- iron
		-- the produce (apples, carrots) is painted in the mesh's own vertex colours: the trim sheet over them read black
		P = "",
		C = "rbxassetid://71397049359621", -- cloth
	},
	Props = {
		Barrel = {
			{ mesh = 136375007718158, tex = "F", size = { 2.784, 3.592, 2.784 }, at = { 0, 1.796, 0 } },
			{ mesh = 127037148208044, tex = "M", size = { 2.792, 2.334, 2.792 }, at = { 0, 1.751, 0 } },
		},
		Barrel_Apples = {
			{ mesh = 132533726279302, tex = "F", size = { 2.784, 3.592, 2.784 }, at = { 0, 1.796, 0 } },
			{ mesh = 131374859428781, tex = "M", size = { 2.792, 2.334, 2.792 }, at = { 0, 1.751, 0 } },
			{ mesh = 78986540689423, tex = "P", size = { 1.733, 0.95, 1.773 }, at = { 0.002, 3.032, -0.014 } },
		},
		Bench = {
			{ mesh = 82983925864215, tex = "F", size = { 11.107, 2.133, 2.137 }, at = { 0, 1.066, 0 } },
			{ mesh = 140163533106589, tex = "M", size = { 7.356, 0.115, 1.409 }, at = { 0, 1.998, 0.025 } },
		},
		Bucket_Wooden_1 = {
			{ mesh = 132508416890620, tex = "F", size = { 1.502, 1.171, 1.462 }, at = { 0.005, 0.586, -0.036 } },
			{ mesh = 81812337491409, tex = "M", size = { 1.736, 0.135, 0.846 }, at = { 0, 1.041, 0.344 } },
		},
		Cauldron = {
			{ mesh = 137876148545744, tex = "M", size = { 3.956, 3.262, 3.776 }, at = { 0, 1.631, 0 } },
		},
		Crate_Wooden = {
			{ mesh = 131790322916575, tex = "F", size = { 3.369, 3.52, 3.425 }, at = { 0, 1.862, -0.008 } },
			{ mesh = 105661159718332, tex = "M", size = { 3.253, 3.724, 3.633 }, at = { -0.019, 1.862, 0 } },
		},
		FarmCrate_Apple = {
			{ mesh = 94764161420810, tex = "F", size = { 2.855, 0.975, 1.588 }, at = { 0, 0.488, 0 } },
			{ mesh = 75018336870446, tex = "M", size = { 2.32, 0.755, 1.657 }, at = { 0.005, 0.51, 0 } },
			{ mesh = 109037019181785, tex = "P", size = { 2.25, 0.784, 1.426 }, at = { -0.013, 0.411, -0.011 } },
		},
		FarmCrate_Carrot = {
			{ mesh = 131712433745343, tex = "P", size = { 2.662, 0.942, 2.206 }, at = { 0.05, 1.175, 0.031 } },
			{ mesh = 126065041271513, tex = "F", size = { 2.855, 0.975, 1.588 }, at = { 0, 0.488, -0.306 } },
			{ mesh = 123714214047372, tex = "M", size = { 2.32, 0.755, 1.657 }, at = { 0.005, 0.51, -0.306 } },
		},
		FarmCrate_Empty = {
			{ mesh = 100028304019085, tex = "F", size = { 2.855, 0.975, 1.588 }, at = { 0, 0.488, 0 } },
			{ mesh = 109150201003884, tex = "M", size = { 2.32, 0.755, 1.657 }, at = { 0.005, 0.51, 0 } },
		},
		Lantern_Wall = {
			{ mesh = 85249417263972, tex = "M", size = { 1.429, 5.348, 5.209 }, at = { 0, 2.674, 0 } },
		},
		Stall_Cart_Empty = {
			{ mesh = 133346702422863, tex = "M", size = { 7.31, 7.868, 4.239 }, at = { -2.386, 3.934, 0 } },
			{ mesh = 114639508008462, tex = "F", size = { 12.063, 10.297, 4.076 }, at = { 0.01, 5.156, 0 } },
			{ mesh = 73567020016753, tex = "C", size = { 7.267, 3.324, 3.756 }, at = { -2.386, 8.865, -0.035 } },
		},
		Stall_Empty = {
			{ mesh = 70775102318080, tex = "M", size = { 7.379, 2.449, 3.277 }, at = { 0, 2.219, 0.036 } },
			{ mesh = 127707752377149, tex = "F", size = { 7.311, 10.308, 3.491 }, at = { 0, 5.154, 0.02 } },
			{ mesh = 140105739714888, tex = "C", size = { 7.297, 6.588, 3.729 }, at = { 0, 7.215, 0 } },
		},
		Stool = {
			{ mesh = 97282599980451, tex = "F", size = { 1.898, 2.355, 1.898 }, at = { 0, 1.177, 0 } },
		},
		Table_Large = {
			{ mesh = 72020217389011, tex = "F", size = { 11.394, 3.246, 4.353 }, at = { 0, 1.623, 0.017 } },
			{ mesh = 72743792577672, tex = "M", size = { 8.707, 0.318, 4.376 }, at = { 0, 3.095, -0.005 } },
		},
		-- The dungeon meadow's scenery (Quaternius' Ultimate Nature Pack, recoloured in its vertex colours by
		-- tools/library/fbx_to_glb.py, packed into one file by combine_glb.py and imported by the owner, 2026-11-08).
		BirchTree_1 = {
			{ mesh = 139444343818531, tex = "P", size = { 1.702, 3.568, 2.428 }, at = { 0, 1.784, 0 } },
		},
		BushBerries_1 = {
			{ mesh = 98755479798740, tex = "P", size = { 1.392, 1.266, 1.716 }, at = { 0, 0.633, 0 } },
		},
		Bush_1 = {
			{ mesh = 115781284840420, tex = "P", size = { 1.328, 1.242, 1.69 }, at = { 0, 0.621, 0 } },
		},
		Bush_2 = {
			{ mesh = 106685108364171, tex = "P", size = { 1.346, 1.111, 1.328 }, at = { 0, 0.555, 0 } },
		},
		CommonTree_1 = {
			{ mesh = 103359265744370, tex = "P", size = { 1.886, 2.477, 2.741 }, at = { 0, 1.238, 0 } },
		},
		CommonTree_2 = {
			{ mesh = 119490308149469, tex = "P", size = { 1.659, 3.092, 2.508 }, at = { 0, 1.546, 0 } },
		},
		CommonTree_3 = {
			{ mesh = 126889590117941, tex = "P", size = { 1.277, 3.438, 1.521 }, at = { 0, 1.719, 0 } },
		},
		CommonTree_4 = {
			{ mesh = 136184488317389, tex = "P", size = { 1.567, 2.781, 1.801 }, at = { 0, 1.39, 0 } },
		},
		CommonTree_5 = {
			{ mesh = 137764274843200, tex = "P", size = { 1.28, 2.535, 2.246 }, at = { 0, 1.267, 0 } },
		},
		Flowers = {
			{ mesh = 134067909108589, tex = "P", size = { 0.479, 0.828, 0.604 }, at = { 0, 0.414, 0 } },
		},
		Flowers_Gold = {
			{ mesh = 127315168636363, tex = "P", size = { 0.479, 0.828, 0.604 }, at = { 0, 0.414, 0 } },
		},
		Flowers_Pink = {
			{ mesh = 90565517534449, tex = "P", size = { 0.479, 0.828, 0.604 }, at = { 0, 0.414, 0 } },
		},
		Flowers_White = {
			{ mesh = 83992252834730, tex = "P", size = { 0.479, 0.828, 0.604 }, at = { 0, 0.414, 0 } },
		},
		PineTree_2 = {
			{ mesh = 70532459082860, tex = "P", size = { 1.784, 3.568, 1.955 }, at = { 0, 1.784, 0 } },
		},
		PineTree_4 = {
			{ mesh = 114815845598921, tex = "P", size = { 1.248, 3.345, 1.38 }, at = { 0, 1.672, 0 } },
		},
		Rock_1 = {
			{ mesh = 119572610685766, tex = "P", size = { 0.485, 0.878, 0.467 }, at = { 0, 0.439, 0 } },
		},
		Rock_2 = {
			{ mesh = 115963105141504, tex = "P", size = { 0.561, 0.646, 0.565 }, at = { 0, 0.323, 0 } },
		},
		Rock_3 = {
			{ mesh = 95882723669756, tex = "P", size = { 0.738, 0.676, 0.803 }, at = { 0, 0.338, 0 } },
		},
		Rock_4 = {
			{ mesh = 116688203820067, tex = "P", size = { 0.744, 0.784, 1.251 }, at = { 0, 0.392, 0 } },
		},
		Rock_5 = {
			{ mesh = 92356299110908, tex = "P", size = { 0.663, 0.653, 0.915 }, at = { 0, 0.326, 0 } },
		},
		Rock_Moss_1 = {
			{ mesh = 120420035752313, tex = "P", size = { 0.485, 0.95, 0.467 }, at = { 0, 0.475, 0 } },
		},
		Rock_Moss_3 = {
			{ mesh = 114892369901374, tex = "P", size = { 0.738, 0.557, 0.803 }, at = { 0, 0.278, 0 } },
		},
		TreeStump = {
			{ mesh = 77391363848171, tex = "P", size = { 1.36, 0.622, 1.031 }, at = { 0, 0.311, 0 } },
		},
		TreeStump_Moss = {
			{ mesh = 73489273110803, tex = "P", size = { 1.36, 0.622, 1.031 }, at = { 0, 0.311, 0 } },
		},
		WoodLog = {
			{ mesh = 120837366948236, tex = "P", size = { 0.633, 0.748, 2.67 }, at = { 0, 0.374, 0 } },
		},
		WoodLog_Moss = {
			{ mesh = 111123259457669, tex = "P", size = { 0.894, 0.688, 2.67 }, at = { 0, 0.344, 0 } },
		},
		-- The Mushroom Grove's scenery (tools/library/build_grove.ps1: the recoloured Quaternius pieces and the procedural
		-- mushrooms, roots and stones, one file MushroomProps.glb, imported by the owner, 2026-11-08).
		Arch_Round_Grove = {
			{ mesh = 88178210630935, tex = "P", size = { 3.092, 3.533, 0.491 }, at = { 0, 1.766, 0 } },
		},
		Bricks_Grove = {
			{ mesh = 107984017723307, tex = "P", size = { 1.824, 0.546, 1.610 }, at = { 0, 0.273, 0 } },
		},
		Bush_1_Grove = {
			{ mesh = 93520277136821, tex = "P", size = { 1.332, 1.228, 1.690 }, at = { 0, 0.614, 0 } },
		},
		Bush_2_Grove = {
			{ mesh = 130082336287283, tex = "P", size = { 1.346, 1.111, 1.328 }, at = { 0, 0.555, 0 } },
		},
		Column_Round_Grove = {
			{ mesh = 100390927091504, tex = "P", size = { 0.659, 3.990, 0.659 }, at = { 0, 1.995, 0 } },
		},
		Column_Round_Short_Grove = {
			{ mesh = 102096065413340, tex = "P", size = { 0.489, 1.830, 0.489 }, at = { 0, 0.915, 0 } },
		},
		CommonTree_2_Grove = {
			{ mesh = 124286681619024, tex = "P", size = { 1.659, 3.092, 2.508 }, at = { 0, 1.546, 0 } },
		},
		CommonTree_Dead_3_Grove = {
			{ mesh = 136066234974098, tex = "P", size = { 0.638, 3.002, 0.813 }, at = { 0, 1.501, 0 } },
		},
		CommonTree_Dead_4_Grove = {
			{ mesh = 71567418145919, tex = "P", size = { 0.819, 2.369, 1.084 }, at = { 0, 1.185, 0 } },
		},
		Flowers_GroveBlue = {
			{ mesh = 114126707411773, tex = "P", size = { 0.479, 0.828, 0.604 }, at = { 0, 0.414, 0 } },
		},
		Flowers_GrovePink = {
			{ mesh = 114446490885346, tex = "P", size = { 0.479, 0.828, 0.604 }, at = { 0, 0.414, 0 } },
		},
		Flowers_GrovePurple = {
			{ mesh = 136034666784827, tex = "P", size = { 0.479, 0.828, 0.604 }, at = { 0, 0.414, 0 } },
		},
		GroveBlock_1 = {
			{ mesh = 136498865034717, tex = "P", size = { 1.704, 1.114, 1.456 }, at = { 0, 0.557, 0 } },
		},
		GroveBlock_2 = {
			{ mesh = 107270301683421, tex = "P", size = { 1.239, 0.813, 1.181 }, at = { 0, 0.407, 0 } },
		},
		GroveRoot_1 = {
			{ mesh = 130947608834036, tex = "P", size = { 5.393, 1.532, 1.876 }, at = { 0, 0.766, 0 } },
		},
		GroveRoot_2 = {
			{ mesh = 82174900626929, tex = "P", size = { 7.019, 2.172, 2.459 }, at = { 0, 1.086, 0 } },
		},
		GroveRoot_3 = {
			{ mesh = 129653513206045, tex = "P", size = { 4.356, 1.191, 1.554 }, at = { 0, 0.595, 0 } },
		},
		GroveRoot_4 = {
			{ mesh = 72693051242033, tex = "P", size = { 8.033, 2.317, 2.749 }, at = { 0, 1.158, 0 } },
		},
		GroveRoot_5 = {
			{ mesh = 124430086850497, tex = "P", size = { 3.672, 1.704, 1.581 }, at = { 0, 0.852, 0 } },
		},
		GroveSlab_1 = {
			{ mesh = 105908454229057, tex = "P", size = { 1.054, 3.240, 0.589 }, at = { 0, 1.620, 0 } },
		},
		GroveSlab_2 = {
			{ mesh = 100988617531247, tex = "P", size = { 1.311, 2.415, 0.774 }, at = { 0, 1.207, 0 } },
		},
		GroveSlab_3 = {
			{ mesh = 71093832379376, tex = "P", size = { 0.967, 2.000, 0.962 }, at = { 0, 1.000, 0 } },
		},
		MushBig_Blue = {
			{ mesh = 105249084598537, tex = "P", size = { 3.439, 4.350, 3.389 }, at = { 0, 2.175, 0 } },
		},
		MushBig_Purple = {
			{ mesh = 84378256361786, tex = "P", size = { 3.752, 4.800, 3.867 }, at = { 0, 2.400, 0 } },
		},
		MushBig_Teal = {
			{ mesh = 113976765253227, tex = "P", size = { 3.113, 4.050, 3.136 }, at = { 0, 2.025, 0 } },
		},
		MushGlow_Blue_1 = {
			{ mesh = 113399732892887, tex = "P", size = { 1.004, 1.370, 0.980 }, at = { 0, 0.685, 0 } },
		},
		MushGlow_Blue_2 = {
			{ mesh = 101534783014598, tex = "P", size = { 0.844, 0.940, 0.799 }, at = { 0, 0.470, 0 } },
		},
		MushGlow_Pink_1 = {
			{ mesh = 107114224793779, tex = "P", size = { 1.004, 1.370, 0.980 }, at = { 0, 0.685, 0 } },
		},
		MushGlow_Pink_2 = {
			{ mesh = 84776363110484, tex = "P", size = { 0.844, 0.940, 0.799 }, at = { 0, 0.470, 0 } },
		},
		MushGlow_Purple_1 = {
			{ mesh = 103669983144973, tex = "P", size = { 1.004, 1.370, 0.980 }, at = { 0, 0.685, 0 } },
		},
		MushGlow_Purple_2 = {
			{ mesh = 120063581041886, tex = "P", size = { 0.844, 0.940, 0.799 }, at = { 0, 0.470, 0 } },
		},
		Plant_1_Grove = {
			{ mesh = 128405745871615, tex = "P", size = { 1.188, 0.505, 0.940 }, at = { 0, 0.252, 0 } },
		},
		Plant_3_Grove = {
			{ mesh = 122612462968813, tex = "P", size = { 1.072, 0.941, 0.973 }, at = { 0, 0.470, 0 } },
		},
		Plant_4_Grove = {
			{ mesh = 124134557917628, tex = "P", size = { 1.903, 0.800, 2.112 }, at = { 0, 0.400, 0 } },
		},
		Rock_6_Grove = {
			{ mesh = 119017456110249, tex = "P", size = { 0.912, 0.708, 1.142 }, at = { 0, 0.354, 0 } },
		},
		Rock_7_Grove = {
			{ mesh = 126785006935665, tex = "P", size = { 0.876, 0.849, 1.098 }, at = { 0, 0.425, 0 } },
		},
		Rock_Moss_1_Grove = {
			{ mesh = 123370299800741, tex = "P", size = { 0.485, 0.950, 0.467 }, at = { 0, 0.475, 0 } },
		},
		Rock_Moss_2_Grove = {
			{ mesh = 95410338686555, tex = "P", size = { 0.613, 0.692, 0.650 }, at = { 0, 0.346, 0 } },
		},
		Rock_Moss_4_Grove = {
			{ mesh = 121138786250161, tex = "P", size = { 0.744, 0.784, 1.251 }, at = { 0, 0.392, 0 } },
		},
		Rock_Moss_5_Grove = {
			{ mesh = 109806645878392, tex = "P", size = { 0.663, 0.577, 0.915 }, at = { 0, 0.288, 0 } },
		},
		Rock_Moss_7_Grove = {
			{ mesh = 139912600194223, tex = "P", size = { 0.876, 0.774, 1.098 }, at = { 0, 0.387, 0 } },
		},
		Wall_Broken_Grove = {
			{ mesh = 82561138554681, tex = "P", size = { 1.988, 1.947, 0.286 }, at = { 0, 0.974, 0 } },
		},
		Wall_Double_Broken_Grove = {
			{ mesh = 103302874853166, tex = "P", size = { 1.989, 0.986, 0.566 }, at = { 0, 0.493, 0 } },
		},
		Wall_Half_Grove = {
			{ mesh = 130165192026734, tex = "P", size = { 0.996, 2.001, 0.286 }, at = { 0, 1.000, 0 } },
		},
		Willow_1_Grove = {
			{ mesh = 76034894423338, tex = "P", size = { 1.433, 2.830, 2.555 }, at = { 0, 1.415, 0 } },
		},
		Willow_3_Grove = {
			{ mesh = 135483415854515, tex = "P", size = { 1.306, 2.347, 1.986 }, at = { 0, 1.173, 0 } },
		},
		Willow_Dead_1_Grove = {
			{ mesh = 118235263036754, tex = "P", size = { 0.498, 2.692, 1.812 }, at = { 0, 1.346, 0 } },
		},
		Willow_Dead_3_Grove = {
			{ mesh = 117932356743380, tex = "P", size = { 0.311, 1.906, 1.578 }, at = { 0, 0.953, 0 } },
		},
		-- Ember Lava's (art/library/converted/LavaProps.glb, re-imported 2026-11-09 for round 4)
		LavaBoulder_1 = {
			{ mesh = 136262590650396, tex = "P", size = { 1.692, 1.175, 2.104 }, at = { 0, 0.588, 0 } },
		},
		LavaBoulder_2 = {
			{ mesh = 133160707813778, tex = "P", size = { 1.797, 1.150, 2.711 }, at = { 0, 0.575, 0 } },
		},
		LavaBoulder_3 = {
			{ mesh = 110064537160234, tex = "P", size = { 2.168, 1.515, 2.170 }, at = { 0, 0.757, 0 } },
		},
		LavaFissure_1 = {
			{ mesh = 105394039797071, tex = "P", size = { 24.179, 0.300, 16.161 }, at = { 0, 0.150, 0 } },
		},
		LavaFissure_2 = {
			{ mesh = 125002752972030, tex = "P", size = { 26.336, 0.300, 13.860 }, at = { 0, 0.150, 0 } },
		},
		LavaFissure_3 = {
			{ mesh = 76556525121560, tex = "P", size = { 21.973, 0.300, 9.718 }, at = { 0, 0.150, 0 } },
		},
		LavaFissure_4 = {
			{ mesh = 134812736660128, tex = "P", size = { 28.332, 0.300, 20.371 }, at = { 0, 0.150, 0 } },
		},
		LavaLedge_1 = {
			{ mesh = 96780386446623, tex = "P", size = { 12.838, 4.062, 10.340 }, at = { 0, 2.031, 0 } },
		},
		LavaLedge_2 = {
			{ mesh = 86199735009200, tex = "P", size = { 11.596, 2.992, 10.281 }, at = { 0, 1.496, 0 } },
		},
		LavaLedge_3 = {
			{ mesh = 88768925313860, tex = "P", size = { 12.890, 4.062, 11.813 }, at = { 0, 2.031, 0 } },
		},
		LavaMass_1 = {
			{ mesh = 126158809574000, tex = "P", size = { 18.216, 8.556, 17.550 }, at = { 0, 4.278, 0 } },
		},
		LavaMass_2 = {
			{ mesh = 130222315037742, tex = "P", size = { 23.436, 8.320, 23.218 }, at = { 0, 4.160, 0 } },
		},
		LavaMass_3 = {
			{ mesh = 103337344761113, tex = "P", size = { 20.244, 9.055, 20.720 }, at = { 0, 4.527, 0 } },
		},
		LavaMass_4 = {
			{ mesh = 106613319552706, tex = "P", size = { 25.374, 7.604, 23.051 }, at = { 0, 3.802, 0 } },
		},
		LavaPeak_1 = {
			{ mesh = 74436766905220, tex = "P", size = { 10.152, 10.000, 8.059 }, at = { 0, 5.000, 0 } },
		},
		LavaPeak_2 = {
			{ mesh = 122599360401308, tex = "P", size = { 8.824, 10.000, 7.597 }, at = { 0, 5.000, 0 } },
		},
		LavaPeak_3 = {
			{ mesh = 133363040217282, tex = "P", size = { 10.911, 10.000, 7.136 }, at = { 0, 5.000, 0 } },
		},
		LavaPlate_1 = {
			{ mesh = 96189998264266, tex = "P", size = { 11.186, 0.255, 7.283 }, at = { 0, 0.128, 0 } },
		},
		LavaPlate_2 = {
			{ mesh = 122436832985513, tex = "P", size = { 11.081, 0.255, 7.896 }, at = { 0, 0.128, 0 } },
		},
		LavaPlate_3 = {
			{ mesh = 78772015733558, tex = "P", size = { 11.934, 0.255, 8.526 }, at = { 0, 0.128, 0 } },
		},
		LavaPool_1 = {
			{ mesh = 140207913557398, tex = "P", size = { 12.228, 0.550, 7.915 }, at = { 0, 0.275, 0 } },
		},
		LavaPool_2 = {
			{ mesh = 116477501453488, tex = "P", size = { 9.730, 0.550, 8.216 }, at = { 0, 0.275, 0 } },
		},
		LavaPool_3 = {
			{ mesh = 131177167201142, tex = "P", size = { 10.849, 0.550, 10.614 }, at = { 0, 0.275, 0 } },
		},
		LavaPool_4 = {
			{ mesh = 104916821881907, tex = "P", size = { 9.630, 0.550, 6.481 }, at = { 0, 0.275, 0 } },
		},
		LavaStump_1 = {
			{ mesh = 115679444372201, tex = "P", size = { 7.241, 7.591, 8.145 }, at = { 0, 3.796, 0 } },
		},
		LavaStump_2 = {
			{ mesh = 79703866409281, tex = "P", size = { 8.047, 7.169, 7.848 }, at = { 0, 3.584, 0 } },
		},
		LavaStump_3 = {
			{ mesh = 72455173056730, tex = "P", size = { 8.179, 7.469, 5.544 }, at = { 0, 3.735, 0 } },
		},
		Rock_1_Lava = {
			{ mesh = 98962634157089, tex = "P", size = { 0.485, 0.878, 0.467 }, at = { 0, 0.439, 0 } },
		},
		Rock_2_Lava = {
			{ mesh = 134260206375231, tex = "P", size = { 0.561, 0.646, 0.565 }, at = { 0, 0.323, 0 } },
		},
		Rock_3_Lava = {
			{ mesh = 84716651710154, tex = "P", size = { 0.738, 0.676, 0.803 }, at = { 0, 0.338, 0 } },
		},
		Rock_4_Lava = {
			{ mesh = 93042374472366, tex = "P", size = { 0.744, 0.784, 1.251 }, at = { 0, 0.392, 0 } },
		},
		Rock_5_Lava = {
			{ mesh = 101777159754433, tex = "P", size = { 0.663, 0.653, 0.915 }, at = { 0, 0.327, 0 } },
		},
		-- Frozen Ice's (art/library/converted/IceProps.glb, re-imported 2026-11-09 with the round-4 meshes)
		Bush_Snow_1_Ice = {
			{ mesh = 109629374321597, tex = "P", size = { 1.384, 1.271, 1.776 }, at = { 0, 0.635, 0 } },
		},
		Bush_Snow_2_Ice = {
			{ mesh = 86315062307433, tex = "P", size = { 1.362, 1.158, 1.359 }, at = { 0, 0.579, 0 } },
		},
		CommonTree_Dead_Snow_3_Ice = {
			{ mesh = 82596345673035, tex = "P", size = { 0.638, 3.002, 0.813 }, at = { 0, 1.501, 0 } },
		},
		CommonTree_Dead_Snow_4_Ice = {
			{ mesh = 84757499741988, tex = "P", size = { 0.819, 2.370, 1.082 }, at = { 0, 1.185, 0 } },
		},
		IceBank_1 = {
			{ mesh = 126232137183409, tex = "P", size = { 7.808, 2.073, 3.836 }, at = { 0, 1.036, 0 } },
		},
		IceBank_2 = {
			{ mesh = 117918765199226, tex = "P", size = { 6.870, 1.945, 3.918 }, at = { 0, 0.973, 0 } },
		},
		IceBank_3 = {
			{ mesh = 76169625155685, tex = "P", size = { 8.528, 2.175, 3.460 }, at = { 0, 1.087, 0 } },
		},
		IceBank_4 = {
			{ mesh = 90667313993296, tex = "P", size = { 5.530, 1.415, 5.321 }, at = { 0, 0.708, 0 } },
		},
		IceBoulder_1 = {
			{ mesh = 88854164745033, tex = "P", size = { 1.966, 1.172, 1.901 }, at = { 0, 0.586, 0 } },
		},
		IceBoulder_2 = {
			{ mesh = 74384128659852, tex = "P", size = { 1.969, 1.068, 2.438 }, at = { 0, 0.534, 0 } },
		},
		IceBoulder_3 = {
			{ mesh = 88280603186113, tex = "P", size = { 2.013, 1.493, 1.967 }, at = { 0, 0.747, 0 } },
		},
		IceCliff_1 = {
			{ mesh = 136765315852170, tex = "P", size = { 23.285, 14.000, 23.165 }, at = { 0, 7.000, 0 } },
		},
		IceCliff_2 = {
			{ mesh = 86644216872883, tex = "P", size = { 20.214, 12.000, 18.188 }, at = { 0, 6.000, 0 } },
		},
		IceCliff_3 = {
			{ mesh = 101552065135755, tex = "P", size = { 25.765, 15.000, 24.138 }, at = { 0, 7.500, 0 } },
		},
		IceCliff_4 = {
			{ mesh = 121018561671771, tex = "P", size = { 18.702, 11.500, 17.510 }, at = { 0, 5.750, 0 } },
		},
		IceCrack_1 = {
			{ mesh = 80188698455799, tex = "P", size = { 10.816, 0.080, 2.675 }, at = { 0, 0.040, 0 } },
		},
		IceCrack_2 = {
			{ mesh = 125015794177127, tex = "P", size = { 10.300, 0.080, 10.097 }, at = { 0, 0.040, 0 } },
		},
		IceCrack_3 = {
			{ mesh = 118693035256664, tex = "P", size = { 7.113, 0.080, 3.679 }, at = { 0, 0.040, 0 } },
		},
		IceCrack_4 = {
			{ mesh = 75168936759383, tex = "P", size = { 8.833, 0.080, 5.498 }, at = { 0, 0.040, 0 } },
		},
		IceCrystalHero_1 = {
			{ mesh = 125946448278090, tex = "P", size = { 8.410, 13.000, 7.882 }, at = { 0, 6.500, 0 } },
		},
		IceCrystalHero_2 = {
			{ mesh = 116420020984836, tex = "P", size = { 10.542, 14.000, 9.284 }, at = { 0, 7.000, 0 } },
		},
		IceCrystalHero_3 = {
			{ mesh = 126132487068728, tex = "P", size = { 7.520, 12.000, 7.977 }, at = { 0, 6.000, 0 } },
		},
		IceCrystalHero_4 = {
			{ mesh = 83385289318042, tex = "P", size = { 9.172, 13.000, 9.254 }, at = { 0, 6.500, 0 } },
		},
		IceCrystalMid_1 = {
			{ mesh = 124279069887716, tex = "P", size = { 3.495, 5.600, 3.897 }, at = { 0, 2.800, 0 } },
		},
		IceCrystalMid_2 = {
			{ mesh = 71623198352085, tex = "P", size = { 4.290, 6.200, 4.206 }, at = { 0, 3.100, 0 } },
		},
		IceCrystalMid_3 = {
			{ mesh = 82677496730144, tex = "P", size = { 3.779, 5.000, 3.841 }, at = { 0, 2.500, 0 } },
		},
		IceCrystalSmall_1 = {
			{ mesh = 138906445335210, tex = "P", size = { 2.736, 2.600, 0.946 }, at = { 0, 1.300, 0 } },
		},
		IceCrystalSmall_2 = {
			{ mesh = 73730997728307, tex = "P", size = { 1.715, 2.200, 2.374 }, at = { 0, 1.100, 0 } },
		},
		IceCrystalSmall_3 = {
			{ mesh = 77409621367242, tex = "P", size = { 1.249, 2.800, 3.282 }, at = { 0, 1.400, 0 } },
		},
		IceCrystal_1 = {
			{ mesh = 102454138987518, tex = "P", size = { 5.001, 7.000, 5.169 }, at = { 0, 3.500, 0 } },
		},
		IceCrystal_2 = {
			{ mesh = 130730608318344, tex = "P", size = { 4.797, 8.500, 5.955 }, at = { 0, 4.250, 0 } },
		},
		IceCrystal_3 = {
			{ mesh = 85632430791895, tex = "P", size = { 3.698, 6.000, 4.221 }, at = { 0, 3.000, 0 } },
		},
		IceCrystal_4 = {
			{ mesh = 133922013551164, tex = "P", size = { 6.415, 9.000, 2.708 }, at = { 0, 4.500, 0 } },
		},
		IceFar_1 = {
			{ mesh = 133913939139370, tex = "P", size = { 200.000, 40.000, 70.000 }, at = { 0, 20.000, 0 } },
		},
		IceFar_2 = {
			{ mesh = 73970256829534, tex = "P", size = { 210.000, 38.000, 70.000 }, at = { 0, 19.000, 0 } },
		},
		IceFar_3 = {
			{ mesh = 90655589383930, tex = "P", size = { 190.000, 42.000, 66.000 }, at = { 0, 21.000, 0 } },
		},
		IceFence_1 = {
			{ mesh = 102744608904169, tex = "P", size = { 5.300, 1.888, 0.595 }, at = { 0, 0.944, 0 } },
		},
		IceFence_2 = {
			{ mesh = 81600390306724, tex = "P", size = { 7.700, 1.865, 0.625 }, at = { 0, 0.932, 0 } },
		},
		IceFence_3 = {
			{ mesh = 124359585247892, tex = "P", size = { 2.900, 1.639, 0.544 }, at = { 0, 0.820, 0 } },
		},
		IceFrostBush_1 = {
			{ mesh = 125630450988296, tex = "P", size = { 4.151, 3.169, 4.480 }, at = { 0, 1.585, 0 } },
		},
		IceFrostBush_2 = {
			{ mesh = 73281625371297, tex = "P", size = { 4.079, 3.231, 4.332 }, at = { 0, 1.615, 0 } },
		},
		IceFrostBush_3 = {
			{ mesh = 91423953440207, tex = "P", size = { 4.838, 3.426, 4.356 }, at = { 0, 1.713, 0 } },
		},
		IceGrove_1 = {
			{ mesh = 107641632480211, tex = "P", size = { 11.239, 13.680, 10.221 }, at = { 0, 6.840, 0 } },
		},
		IceGrove_2 = {
			{ mesh = 123912489338479, tex = "P", size = { 11.276, 13.680, 10.314 }, at = { 0, 6.840, 0 } },
		},
		IceGrove_3 = {
			{ mesh = 114047785465322, tex = "P", size = { 9.548, 13.680, 11.849 }, at = { 0, 6.840, 0 } },
		},
		IceGrove_4 = {
			{ mesh = 88043783625549, tex = "P", size = { 11.079, 13.680, 11.093 }, at = { 0, 6.840, 0 } },
		},
		IceMound_1 = {
			{ mesh = 105548164034361, tex = "P", size = { 12.448, 2.363, 10.555 }, at = { 0, 1.181, 0 } },
		},
		IceMound_2 = {
			{ mesh = 134531357117045, tex = "P", size = { 15.390, 2.524, 13.671 }, at = { 0, 1.262, 0 } },
		},
		IceMound_3 = {
			{ mesh = 115093632959818, tex = "P", size = { 10.837, 2.807, 10.751 }, at = { 0, 1.403, 0 } },
		},
		IceMound_4 = {
			{ mesh = 71420473578672, tex = "P", size = { 13.411, 2.822, 12.015 }, at = { 0, 1.411, 0 } },
		},
		IcePatch_1 = {
			{ mesh = 101416279151980, tex = "P", size = { 10.391, 0.070, 10.050 }, at = { 0, 0.035, 0 } },
		},
		IcePatch_2 = {
			{ mesh = 114447597202875, tex = "P", size = { 12.363, 0.070, 11.291 }, at = { 0, 0.035, 0 } },
		},
		IcePatch_3 = {
			{ mesh = 112796256787864, tex = "P", size = { 10.415, 0.070, 8.727 }, at = { 0, 0.035, 0 } },
		},
		IceRidge_1 = {
			{ mesh = 98333394082224, tex = "P", size = { 34.000, 20.000, 22.000 }, at = { 0, 10.000, 0 } },
		},
		IceRidge_2 = {
			{ mesh = 107335280544453, tex = "P", size = { 36.000, 22.000, 24.000 }, at = { 0, 11.000, 0 } },
		},
		IceRidge_3 = {
			{ mesh = 138555956000103, tex = "P", size = { 32.000, 18.000, 20.000 }, at = { 0, 9.000, 0 } },
		},
		IceRidge_4 = {
			{ mesh = 131746644540245, tex = "P", size = { 38.000, 21.000, 24.000 }, at = { 0, 10.500, 0 } },
		},
		IceRidge_5 = {
			{ mesh = 113068332518628, tex = "P", size = { 30.000, 17.000, 20.000 }, at = { 0, 8.500, 0 } },
		},
		IceRock_1 = {
			{ mesh = 79678896022977, tex = "P", size = { 17.430, 10.014, 17.806 }, at = { 0, 5.007, 0 } },
		},
		IceRock_2 = {
			{ mesh = 93787167744071, tex = "P", size = { 20.489, 7.676, 19.506 }, at = { 0, 3.838, 0 } },
		},
		IceRock_3 = {
			{ mesh = 86329577672340, tex = "P", size = { 19.554, 10.282, 21.045 }, at = { 0, 5.141, 0 } },
		},
		IceRock_4 = {
			{ mesh = 87033316848003, tex = "P", size = { 15.966, 9.448, 18.858 }, at = { 0, 4.724, 0 } },
		},
		IceShard_1 = {
			{ mesh = 118215808168269, tex = "P", size = { 5.380, 5.200, 4.631 }, at = { 0, 2.600, 0 } },
		},
		IceShard_2 = {
			{ mesh = 124019687786895, tex = "P", size = { 5.393, 5.200, 5.072 }, at = { 0, 2.600, 0 } },
		},
		IceShard_3 = {
			{ mesh = 107126844783500, tex = "P", size = { 4.208, 5.200, 5.031 }, at = { 0, 2.600, 0 } },
		},
		IceShrub_1 = {
			{ mesh = 77679941456915, tex = "P", size = { 6.531, 3.946, 6.370 }, at = { 0, 1.973, 0 } },
		},
		IceShrub_2 = {
			{ mesh = 115000926197297, tex = "P", size = { 6.417, 4.078, 6.204 }, at = { 0, 2.039, 0 } },
		},
		IceSprig_1 = {
			{ mesh = 83224760780086, tex = "P", size = { 3.126, 4.022, 3.455 }, at = { 0, 2.011, 0 } },
		},
		IceSprig_2 = {
			{ mesh = 94911508092213, tex = "P", size = { 3.696, 3.945, 3.495 }, at = { 0, 1.972, 0 } },
		},
		IceSprig_3 = {
			{ mesh = 102700511981081, tex = "P", size = { 2.961, 3.572, 2.818 }, at = { 0, 1.786, 0 } },
		},
		PineTree_Snow_1_Ice = {
			{ mesh = 125182804674344, tex = "P", size = { 1.951, 2.700, 1.802 }, at = { 0, 1.350, 0 } },
		},
		PineTree_Snow_2_Ice = {
			{ mesh = 110668183415234, tex = "P", size = { 1.784, 3.568, 1.951 }, at = { 0, 1.784, 0 } },
		},
		PineTree_Snow_4_Ice = {
			{ mesh = 82081149381174, tex = "P", size = { 1.242, 3.345, 1.379 }, at = { 0, 1.673, 0 } },
		},
		PineTree_Snow_5_Ice = {
			{ mesh = 109342342407495, tex = "P", size = { 1.460, 2.695, 1.326 }, at = { 0, 1.347, 0 } },
		},
		Rock_Snow_1_Ice = {
			{ mesh = 95597779943119, tex = "P", size = { 0.485, 0.984, 0.467 }, at = { 0, 0.492, 0 } },
		},
		Rock_Snow_3_Ice = {
			{ mesh = 138690893762289, tex = "P", size = { 0.738, 0.579, 0.803 }, at = { 0, 0.289, 0 } },
		},
		Rock_Snow_4_Ice = {
			{ mesh = 136361339169131, tex = "P", size = { 0.744, 0.798, 1.251 }, at = { 0, 0.399, 0 } },
		},
		Rock_Snow_5_Ice = {
			{ mesh = 95003282720416, tex = "P", size = { 0.663, 0.606, 0.915 }, at = { 0, 0.303, 0 } },
		},
		Rock_Snow_6_Ice = {
			{ mesh = 87595149976287, tex = "P", size = { 0.909, 0.737, 1.142 }, at = { 0, 0.368, 0 } },
		},
		TreeStump_Snow_Ice = {
			{ mesh = 106845180938282, tex = "P", size = { 1.360, 0.622, 1.031 }, at = { 0, 0.311, 0 } },
		},
		Willow_Dead_Snow_1_Ice = {
			{ mesh = 94801897905922, tex = "P", size = { 0.498, 2.692, 1.808 }, at = { 0, 1.346, 0 } },
		},
		Willow_Dead_Snow_3_Ice = {
			{ mesh = 133980749855049, tex = "P", size = { 0.301, 1.906, 1.578 }, at = { 0, 0.953, 0 } },
		},
		Willow_Dead_Snow_4_Ice = {
			{ mesh = 81598078693718, tex = "P", size = { 1.010, 2.719, 2.588 }, at = { 0, 1.359, 0 } },
		},
		WoodLog_Snow_Ice = {
			{ mesh = 118142207603457, tex = "P", size = { 0.627, 0.586, 2.494 }, at = { 0, 0.293, 0 } },
		},
		-- The Granary's hard shapes (tools/blender/granary_pieces.py, art/models/granary/blender; the list is
		-- docs/areas/village-v2/hard-pieces.md): one colour slot a prop, no picture, painted by server/Granary. A mesh of 0
		-- is not uploaded yet: the Granary then keeps its stand-in of parts. `at` is from where the Granary holds the piece
		-- (the middle of its own foot; the elbow by its corner, the gear by its middle).
		ConeRoof_Tiles = { { mesh = 130017263319172, tex = "", size = { 2, 1.3, 2 }, at = { 0, 0.65, 0 } } },
		ConeRoof_Finial = { { mesh = 98546825835580, tex = "", size = { 0.22, 0.24, 0.22 }, at = { 0, 0.12, 0 } } },
		GlassDome_Glass = { { mesh = 136352181387433, tex = "", size = { 2, 1, 2 }, at = { 0, 0.5, 0 } } },
		GlassDome_Frame = { { mesh = 110962289134561, tex = "", size = { 2.12, 1.045, 2.12 }, at = { 0, 0.522, 0 } } },
		GlassDome_Finial = { { mesh = 98529564553237, tex = "", size = { 0.2, 0.37, 0.2 }, at = { 0, 0.185, 0 } } },
		RoyalDome_Shell = { { mesh = 87256337293453, tex = "", size = { 2, 1.17, 2 }, at = { 0, 0.635, 0 } } },
		RoyalDome_Gold = { { mesh = 95917356110227, tex = "", size = { 2.14, 1.95, 2.14 }, at = { 0, 0.975, 0 } } },
		Column_Base = { { mesh = 116795160851499, tex = "", size = { 1.3, 0.45, 1.3 }, at = { 0, 0.225, 0 } } },
		Column_Capital = { { mesh = 127228979168042, tex = "", size = { 1.42, 0.7, 1.42 }, at = { 0, 0.35, 0 } } },
		Balustrade_Run = { { mesh = 134564110139883, tex = "", size = { 4, 1.1, 0.35 }, at = { 0, 0.55, 0 } } },
		Balustrade_Post = { { mesh = 97676975648105, tex = "", size = { 0.6, 1.3, 0.6 }, at = { 0, 0.65, 0 } } },
		Balustrade_Urn = { { mesh = 137628397632669, tex = "", size = { 0.4, 0.5, 0.4 }, at = { 0, 0.25, 0 } } },
		Pipe_Elbow = { { mesh = 92598710660955, tex = "", size = { 1.06, 1.06, 0.685 }, at = { 0.17, 0.17, 0 } } },
		Gear_Wheel = { { mesh = 79217322052881, tex = "", size = { 1.994, 1.994, 0.46 }, at = { 0, 0, 0 } } },
		-- the Kitchen's two, painted by server/Kitchen
		ChimneyCrown_Gold = { { mesh = 102649343939594, tex = "", size = { 2.14, 1.136, 2.14 }, at = { 0, 0.568, 0 } } },
		VentHood_Copper = { { mesh = 110062836024957, tex = "", size = { 2.08, 0.75, 2.08 }, at = { 0, 0.375, 0 } } },
		-- the Garden's two (the wheel is held at its hub, the hoop at the middle of its foot)
		WindWheel_Blades = { { mesh = 130921108933275, tex = "", size = { 1.96, 1.96, 0.192 }, at = { 0, 0, 0.004 } } },
		IrrigationArch_Copper = {
			{ mesh = 117821427646952, tex = "", size = { 2.17, 1.042, 0.19 }, at = { 0, 0.521, 0 } },
		},
		-- the Breeding House's two, painted by server/BreedingHouse (the egg is held at the middle of its foot, the
		-- heart at its middle)
		EggDome_Shell = { { mesh = 94059752117520, tex = "", size = { 2, 1.9, 2 }, at = { 0, 0.95, 0 } } },
		EggDome_Spots = {
			{ mesh = 116017624112093, tex = "", size = { 1.957, 1.267, 1.948 }, at = { -0.003, 1.035, -0.004 } },
		},
		EggDome_Ribs = { { mesh = 73371878916612, tex = "", size = { 2.1, 1.862, 2.1 }, at = { 0, 0.916, 0 } } },
		EggDome_Bands = { { mesh = 94619901701614, tex = "", size = { 2.12, 1.65, 2.12 }, at = { 0, 1.075, 0 } } },
		HeartEmblem_Rim = { { mesh = 82531523818942, tex = "", size = { 2.02, 1.845, 0.3 }, at = { 0, -0.003, 0 } } },
		HeartEmblem_Heart = { { mesh = 95188600262517, tex = "", size = { 1.8, 1.625, 0.44 }, at = { 0, -0.003, 0 } } },
		HeartEmblem_Egg = { { mesh = 87029284867655, tex = "", size = { 0.808, 1, 0.54 }, at = { 0, 0.06, 0 } } },
		-- the Training Hall's one, painted by server/TrainingHall (a shield one stud in radius, held at its middle, the
		-- crossed swords on its front)
		ShieldEmblem_Disc = { { mesh = 107244292759568, tex = "", size = { 1.72, 1.72, 0.4 }, at = { 0, 0, 0 } } },
		ShieldEmblem_Rim = { { mesh = 121852647378034, tex = "", size = { 2, 2, 0.36 }, at = { 0, 0, 0 } } },
		ShieldEmblem_Blades = {
			{ mesh = 107735602486578, tex = "", size = { 1.704, 1.283, 0.15 }, at = { 0, 0.21, -0.28 } },
		},
		ShieldEmblem_Hilts = {
			{ mesh = 94017421951329, tex = "", size = { 1.739, 0.732, 0.16 }, at = { 0, -0.504, -0.28 } },
		},
		-- the Dock's fish (Boathouse.luau)
		FishEmblem_Disc = { { mesh = 107244292759568, tex = "", size = { 1.72, 1.72, 0.4 }, at = { 0, 0, 0 } } },
		FishEmblem_Rim = { { mesh = 121852647378034, tex = "", size = { 2, 2, 0.36 }, at = { 0, 0, 0 } } },
		FishEmblem_Fish = {
			{ mesh = 104108967528532, tex = "", size = { 1.32, 0.84, 0.28 }, at = { -0.04, 0.02, -0.24 } },
		},
		FishEmblem_Eye = {
			{ mesh = 95038916372153, tex = "", size = { 0.114, 0.12, 0.115 }, at = { 0.42, 0.07, -0.358 } },
		},
		-- the garden's tool stores of eras 4 and 5: whole small buildings from Blender, one mesh a material
		ToolStoreTech_Plinth = { { mesh = 84599544983246, tex = "", size = { 10.6, 0.8, 8.6 }, at = { 0, 0.4, 0 } } },
		ToolStoreTech_Brick = { { mesh = 120834039442078, tex = "", size = { 9.2, 5, 7.2 }, at = { 0, 3.3, 0 } } },
		ToolStoreTech_Glass = {
			{ mesh = 97235304546928, tex = "", size = { 9, 6.04, 7.88 }, at = { 0, 5.37, -0.44 } },
		},
		ToolStoreTech_Frame = {
			{ mesh = 99641835007724, tex = "", size = { 11.41, 10.6, 9.447 }, at = { 0, 5.3, 0 } },
		},
		ToolStoreTech_Roof = {
			{ mesh = 124890735574936, tex = "", size = { 10.9, 3.409, 8.933 }, at = { 0, 8.204, 0 } },
		},
		ToolStoreTech_Gold = {
			{ mesh = 134978011511880, tex = "", size = { 10.985, 11.661, 9.492 }, at = { 0, 6.359, -0.254 } },
		},
		ToolStoreTech_Copper = {
			{ mesh = 137887959400106, tex = "", size = { 5.98, 8.5, 6.581 }, at = { -2.56, 6.35, -1.12 } },
		},
		ToolStoreTech_Door = {
			{ mesh = 107747949715685, tex = "", size = { 3.2, 5.2, 0.3 }, at = { 0, 2.6, -4.05 } },
		},
		ToolStoreRoyal_Marble = {
			{ mesh = 112907389740034, tex = "", size = { 10.6, 8.95, 9.35 }, at = { 0, 4.475, -0.375 } },
		},
		ToolStoreRoyal_Gold = {
			{ mesh = 102131852145448, tex = "", size = { 10.7, 12.5, 9.9 }, at = { 0, 6.25, -0.65 } },
		},
		ToolStoreRoyal_Roof = {
			{ mesh = 94441673358978, tex = "", size = { 10, 3.407, 8.725 }, at = { 0, 8.653, -0.438 } },
		},
		ToolStoreRoyal_Glass = {
			{ mesh = 136223009795590, tex = "", size = { 6.27, 5.1, 0.6 }, at = { -0.335, 2.55, -3.8 } },
		},
		YardHoist_Iron = {
			{ mesh = 112246422385103, tex = "", size = { 1.084, 9.7, 8.602 }, at = { 0, 5.65, -3.759 } },
		},
		YardHoist_Rope = {
			{ mesh = 92213334146875, tex = "", size = { 0.52, 2.11, 0.495 }, at = { 0, 7.435, -7.7 } },
		},
		YardHoist_Sack = {
			{ mesh = 135558810779499, tex = "", size = { 1.72, 1.9, 1.341 }, at = { 0, 5.85, -7.7 } },
		},
		YardHoist_Stone = {
			{ mesh = 108675970774496, tex = "", size = { 2, 0.8, 2 }, at = { 0, 0.4, 0 } },
		},
		YardHoist_Timber = {
			{ mesh = 125745038458313, tex = "", size = { 1, 9.44, 9.4 }, at = { 0, 5.52, -4 } },
		},
		StoreHutRoyal_Door = {
			{ mesh = 102164552835814, tex = "", size = { 3.3, 4.8, 0.14 }, at = { 0, 2.9, -1.99 } },
		},
		StoreHutRoyal_Gold = {
			{ mesh = 134048301496720, tex = "", size = { 7.92, 9.53, 4.92 }, at = { 0, 5.265, 0 } },
		},
		StoreHutRoyal_Marble = {
			{ mesh = 88940817476779, tex = "", size = { 8.2, 7.15, 5.2 }, at = { 0, 3.575, 0 } },
		},
		StoreHutRoyal_Roof = {
			{ mesh = 116378193834591, tex = "", size = { 8.1, 1.915, 5.136 }, at = { 0, 8.058, 0 } },
		},
		PicnicTable_Frame = {
			{ mesh = 77540368165045, tex = "", size = { 3.44, 2.456, 3.8 }, at = { 0, 1.17, 0 } },
		},
		PicnicTable_Planks = {
			{ mesh = 116113889373116, tex = "", size = { 4.8, 1.175, 3.52 }, at = { 0, 1.913, 0 } },
		},
		PicnicTable_Pole = {
			{ mesh = 83756614718093, tex = "", size = { 4.092, 6.23, 4.092 }, at = { 0, 3.115, 0 } },
		},
		PicnicTable_Shade = {
			{ mesh = 116073226352678, tex = "", size = { 4.527, 1.372, 4.527 }, at = { 0, 5.114, 0 } },
		},
		-- the Kitchen's interior (tools/blender/kitchen_interior.py, worn by KitchenStages): the cooks' hobs, the prep
		-- tables and the wall shelves of each era
		KitchenHob2_Body = {
			{ mesh = 139358221097817, tex = "", size = { 3.4, 2.7, 2.6 }, at = { 0, 1.35, 0 } },
		},
		KitchenHob2_Food = {
			{ mesh = 100841238118261, tex = "", size = { 0.85, 0.04, 0.85 }, at = { -0.8, 3.73, 0.05 } },
		},
		KitchenHob2_Glow = {
			{ mesh = 86451727010907, tex = "", size = { 2.52, 2.69, 1.83 }, at = { 0, 1.695, -0.405 } },
		},
		KitchenHob2_Iron = {
			{ mesh = 113244452574507, tex = "", size = { 2.92, 3.5, 2.08 }, at = { -0.04, 1.99, -0.37 } },
		},
		KitchenHob2_Pot = {
			{ mesh = 80663804085255, tex = "", size = { 1.08, 0.7, 1.08 }, at = { -0.8, 3.51, 0.05 } },
		},
		KitchenHob2_Top = {
			{ mesh = 130260211017440, tex = "", size = { 3.56, 0.3, 2.76 }, at = { 0, 2.85, 0 } },
		},
		KitchenHob3_Body = {
			{ mesh = 139358221097817, tex = "", size = { 3.4, 2.7, 2.6 }, at = { 0, 1.35, 0 } },
		},
		KitchenHob3_Food = {
			{ mesh = 100841238118261, tex = "", size = { 0.85, 0.04, 0.85 }, at = { -0.8, 3.73, 0.05 } },
		},
		KitchenHob3_Glow = {
			{ mesh = 80683635756746, tex = "", size = { 2.52, 2.72, 1.87 }, at = { 0, 1.68, -0.425 } },
		},
		KitchenHob3_Iron = {
			{ mesh = 79867107637872, tex = "", size = { 2.92, 3.34, 2.116 }, at = { -0.04, 2.07, -0.388 } },
		},
		KitchenHob3_Pot = {
			{ mesh = 80663804085255, tex = "", size = { 1.08, 0.7, 1.08 }, at = { -0.8, 3.51, 0.05 } },
		},
		KitchenHob3_Top = {
			{ mesh = 130260211017440, tex = "", size = { 3.56, 0.3, 2.76 }, at = { 0, 2.85, 0 } },
		},
		KitchenHob3_Trim = {
			{ mesh = 136998929821874, tex = "", size = { 3.2, 0.95, 0.352 }, at = { 0, 2.185, -1.476 } },
		},
		KitchenHob4_Body = {
			{ mesh = 112877497568858, tex = "", size = { 3.4, 2.7, 2.895 }, at = { 0, 1.35, -0.147 } },
		},
		KitchenHob4_Food = {
			{ mesh = 100966043685897, tex = "", size = { 0.646, 0.04, 0.646 }, at = { -0.8, 3.73, 0.55 } },
		},
		KitchenHob4_Glow = {
			{ mesh = 124063793367385, tex = "", size = { 2.4, 3.1, 2.45 }, at = { 0, 2.2, -0.155 } },
		},
		KitchenHob4_Iron = {
			{ mesh = 130788017317708, tex = "", size = { 2.68, 3.34, 2.37 }, at = { -0.04, 2.07, -0.185 } },
		},
		KitchenHob4_Pot = {
			{ mesh = 90856366115534, tex = "", size = { 0.821, 0.7, 0.821 }, at = { -0.8, 3.51, 0.55 } },
		},
		KitchenHob4_Top = {
			{ mesh = 134847805369892, tex = "", size = { 3.56, 1.2, 2.76 }, at = { 0, 3.3, 0 } },
		},
		KitchenHob4_Trim = {
			{ mesh = 103230019634976, tex = "", size = { 2.66, 0.26, 0.18 }, at = { 0, 2.52, -1.41 } },
		},
		KitchenHob5_Body = {
			{ mesh = 79004820511181, tex = "", size = { 3.4, 2.4, 2.6 }, at = { 0, 1.5, 0 } },
		},
		KitchenHob5_Food = {
			{ mesh = 100966043685897, tex = "", size = { 0.646, 0.04, 0.646 }, at = { -0.8, 3.73, 0.55 } },
		},
		KitchenHob5_Glow = {
			{ mesh = 90341178566868, tex = "", size = { 2.18, 0.05, 1.63 }, at = { 0, 3.015, 0.025 } },
		},
		KitchenHob5_Iron = {
			{ mesh = 138140579886853, tex = "", size = { 2.484, 0.67, 1.658 }, at = { -0.138, 3.405, 0.025 } },
		},
		KitchenHob5_Pot = {
			{ mesh = 128871610066312, tex = "", size = { 2.84, 1.5, 0.06 }, at = { 0, 1.4, -1.37 } },
		},
		KitchenHob5_Top = {
			{ mesh = 134847805369892, tex = "", size = { 3.56, 1.2, 2.76 }, at = { 0, 3.3, 0 } },
		},
		KitchenHob5_Trim = {
			{ mesh = 82892041988467, tex = "", size = { 3.5, 3.86, 3.022 }, at = { 0, 1.93, -0.161 } },
		},
		KitchenTable1_Board = {
			{ mesh = 122643559365307, tex = "", size = { 1.5, 0.185, 0.95 }, at = { 0.9, 3.092, -0.1 } },
		},
		KitchenTable1_Body = {
			{ mesh = 100030110638473, tex = "", size = { 4.1, 2.834, 2.2 }, at = { 0, 1.383, 0 } },
		},
		KitchenTable1_Food = {
			{ mesh = 136394889209301, tex = "", size = { 0.623, 0.18, 0.336 }, at = { 0.661, 3.22, -0.29 } },
		},
		KitchenTable1_Iron = {
			{ mesh = 79012787357160, tex = "", size = { 0.7, 0.04, 0.12 }, at = { 1.25, 3.14, 0.15 } },
		},
		KitchenTable1_Leaf = {
			{ mesh = 129796049695323, tex = "", size = { 0.571, 0.6, 0.571 }, at = { 1.25, 3.4, -0.3 } },
		},
		KitchenTable1_Top = {
			{ mesh = 120861482516404, tex = "", size = { 5, 0.2, 2.36 }, at = { 0, 2.9, 0 } },
		},
		KitchenTable2_Board = {
			{ mesh = 122643559365307, tex = "", size = { 1.5, 0.185, 0.95 }, at = { 0.9, 3.092, -0.1 } },
		},
		KitchenTable2_Body = {
			{ mesh = 114155627225904, tex = "", size = { 4.7, 3.4, 2.1 }, at = { 0, 1.7, 0 } },
		},
		KitchenTable2_Food = {
			{ mesh = 136394889209301, tex = "", size = { 0.623, 0.18, 0.336 }, at = { 0.661, 3.22, -0.29 } },
		},
		KitchenTable2_Iron = {
			{ mesh = 131189460549740, tex = "", size = { 2.77, 0.68, 1.351 }, at = { 0.215, 2.82, -0.465 } },
		},
		KitchenTable2_Leaf = {
			{ mesh = 129796049695323, tex = "", size = { 0.571, 0.6, 0.571 }, at = { 1.25, 3.4, -0.3 } },
		},
		KitchenTable2_Top = {
			{ mesh = 133876231959300, tex = "", size = { 5, 0.2, 2.4 }, at = { 0, 2.9, 0 } },
		},
		KitchenTable2_Trim = {
			{ mesh = 130515089938438, tex = "", size = { 3.8, 0.36, 0.06 }, at = { 0, 2.55, -1.02 } },
		},
		KitchenTable3_Board = {
			{ mesh = 72955873932403, tex = "", size = { 4, 2.56, 1.3 }, at = { 0, 1.905, 0 } },
		},
		KitchenTable3_Body = {
			{ mesh = 131760552521663, tex = "", size = { 4.75, 3.4, 2.15 }, at = { 0, 1.7, 0 } },
		},
		KitchenTable3_Food = {
			{ mesh = 72107297559412, tex = "", size = { 2.743, 2.13, 0.755 }, at = { -0.399, 2.245, -0.08 } },
		},
		KitchenTable3_Iron = {
			{ mesh = 88035978956625, tex = "", size = { 1.84, 2.11, 1.6 }, at = { 1.82, 2.105, 0 } },
		},
		KitchenTable3_Leaf = {
			{ mesh = 129796049695323, tex = "", size = { 0.571, 0.6, 0.571 }, at = { 1.25, 3.4, -0.3 } },
		},
		KitchenTable3_Top = {
			{ mesh = 77300063264678, tex = "", size = { 5, 0.6, 2.4 }, at = { 0, 2.7, 0 } },
		},
		KitchenTable4_Board = {
			{ mesh = 122643559365307, tex = "", size = { 1.5, 0.185, 0.95 }, at = { 0.9, 3.092, -0.1 } },
		},
		KitchenTable4_Body = {
			{ mesh = 121633752104492, tex = "", size = { 4.8, 2.725, 2.2 }, at = { 0, 1.362, 0 } },
		},
		KitchenTable4_Food = {
			{ mesh = 136394889209301, tex = "", size = { 0.623, 0.18, 0.336 }, at = { 0.661, 3.22, -0.29 } },
		},
		KitchenTable4_Iron = {
			{ mesh = 87932439542311, tex = "", size = { 4.94, 3.16, 2.34 }, at = { 0, 1.58, 0 } },
		},
		KitchenTable4_Leaf = {
			{ mesh = 129796049695323, tex = "", size = { 0.571, 0.6, 0.571 }, at = { 1.25, 3.4, -0.3 } },
		},
		KitchenTable4_Top = {
			{ mesh = 94689606597705, tex = "", size = { 5, 0.16, 2.4 }, at = { 0, 2.92, 0 } },
		},
		KitchenTable4_Trim = {
			{ mesh = 118103840803200, tex = "", size = { 5.04, 2.76, 2.44 }, at = { 0, 2.02, 0 } },
		},
		KitchenTable5_Board = {
			{ mesh = 122643559365307, tex = "", size = { 1.5, 0.185, 0.95 }, at = { 0.9, 3.092, -0.1 } },
		},
		KitchenTable5_Body = {
			{ mesh = 120906468420105, tex = "", size = { 4.8, 2.4, 2.36 }, at = { 0, 1.5, 0 } },
		},
		KitchenTable5_Food = {
			{ mesh = 136394889209301, tex = "", size = { 0.623, 0.18, 0.336 }, at = { 0.661, 3.22, -0.29 } },
		},
		KitchenTable5_Iron = {
			{ mesh = 79012787357160, tex = "", size = { 0.7, 0.04, 0.12 }, at = { 1.25, 3.14, 0.15 } },
		},
		KitchenTable5_Leaf = {
			{ mesh = 129796049695323, tex = "", size = { 0.571, 0.6, 0.571 }, at = { 1.25, 3.4, -0.3 } },
		},
		KitchenTable5_Top = {
			{ mesh = 99472813110807, tex = "", size = { 5.1, 0.24, 2.5 }, at = { 0, 2.88, 0 } },
		},
		KitchenTable5_Trim = {
			{ mesh = 70395040910259, tex = "", size = { 5, 3.4, 2.4 }, at = { 0, 1.7, 0 } },
		},
		KitchenShelf1_Body = {
			{ mesh = 108316049249505, tex = "", size = { 3.2, 4.2, 0.855 }, at = { 0, 2.5, 0.123 } },
		},
		KitchenShelf1_Food = {
			{ mesh = 81420048536656, tex = "", size = { 0.84, 0.44, 0.381 }, at = { 1.4, 2.85, 0 } },
		},
		KitchenShelf1_Jars = {
			{ mesh = 99431715120458, tex = "", size = { 3.26, 2.3, 0.704 }, at = { 0.022, 3.43, 0 } },
		},
		KitchenShelf1_Top = {
			{ mesh = 82841968105862, tex = "", size = { 4, 1.86, 0.9 }, at = { 0, 3.05, 0 } },
		},
		KitchenShelf1_Trim = {
			{ mesh = 118049304103792, tex = "", size = { 0.9, 0.5, 0.7 }, at = { 1.4, 2.55, 0 } },
		},
		KitchenShelf2_Body = {
			{ mesh = 95088579273505, tex = "", size = { 4.2, 5.57, 1.15 }, at = { 0, 2.785, 0.025 } },
		},
		KitchenShelf2_Jars = {
			{ mesh = 99259852627945, tex = "", size = { 2.44, 0.4, 0.44 }, at = { 0, 2.96, -0.1 } },
		},
		KitchenShelf2_Plates = {
			{ mesh = 71237791435330, tex = "", size = { 3.8, 2, 0.05 }, at = { 0, 4.52, 0.255 } },
		},
		KitchenShelf2_Top = {
			{ mesh = 86418059693524, tex = "", size = { 4.2, 2.1, 1.25 }, at = { 0, 3.65, -0.05 } },
		},
		KitchenShelf2_Trim = {
			{ mesh = 101988781447641, tex = "", size = { 3.5, 2, 0.179 }, at = { 0, 1.3, -0.63 } },
		},
		KitchenShelf3_Body = {
			{ mesh = 123367670102585, tex = "", size = { 4, 5.6, 1.1 }, at = { 0, 2.8, 0 } },
		},
		KitchenShelf3_Food = {
			{ mesh = 98354252253545, tex = "", size = { 2.5, 0.33, 1.2 }, at = { -0.35, 2.135, 0 } },
		},
		KitchenShelf3_Jars = {
			{ mesh = 88114511525195, tex = "", size = { 3.26, 2.15, 0.66 }, at = { 0, 4.595, 0 } },
		},
		KitchenShelf3_Top = {
			{ mesh = 81988681486005, tex = "", size = { 4, 4.79, 1.1 }, at = { 0, 2.675, 0 } },
		},
		KitchenShelf3_Trim = {
			{ mesh = 70574163160510, tex = "", size = { 2.371, 0.6, 0.571 }, at = { -0.3, 0.72, 0 } },
		},
		KitchenShelf4_Body = {
			{ mesh = 117343780256131, tex = "", size = { 4, 5.6, 1.1 }, at = { 0, 2.8, 0 } },
		},
		KitchenShelf4_Glow = {
			{ mesh = 136205009761780, tex = "", size = { 3.35, 2.3, 0.5 }, at = { 0.025, 3.15, 0 } },
		},
		KitchenShelf4_Jars = {
			{ mesh = 102072322304560, tex = "", size = { 3.2, 4.78, 1.08 }, at = { 0, 2.85, 0 } },
		},
		KitchenShelf4_Trim = {
			{ mesh = 99633278706792, tex = "", size = { 3.8, 4.7, 0.795 }, at = { 0, 2.845, -0.127 } },
		},
		KitchenShelf5_Body = {
			{ mesh = 80588854135379, tex = "", size = { 4, 5.55, 1.18 }, at = { 0, 2.775, -0.04 } },
		},
		KitchenShelf5_Jars = {
			{ mesh = 88860152408723, tex = "", size = { 2.884, 1.65, 0.732 }, at = { 0, 3.585, 0.046 } },
		},
		KitchenShelf5_Plates = {
			{ mesh = 85953349026690, tex = "", size = { 3.5, 0.8, 0.05 }, at = { 0, 5.18, 0.225 } },
		},
		KitchenShelf5_Top = {
			{ mesh = 93703184366704, tex = "", size = { 4.2, 2.16, 1.25 }, at = { 0, 3.68, -0.05 } },
		},
		KitchenShelf5_Trim = {
			{ mesh = 74583660752869, tex = "", size = { 4.3, 5.68, 1.339 }, at = { 0, 2.84, -0.07 } },
		},
		-- the Granary's inside and yard, an era each (tools/blender/granary_interior.py, 2026-11-24)
		GranaryBin1_Grain = {
			{ mesh = 123859492338966, tex = "", size = { 3.35, 0.8, 2.663 }, at = { 0, 3.15, 0 } },
		},
		GranaryBin1_Sack = {
			{ mesh = 79361590629818, tex = "", size = { 1, 1.54, 1 }, at = { 2.35, 0.77, -0.6 } },
		},
		GranaryBin1_Trim = {
			{ mesh = 103610341909043, tex = "", size = { 3.4, 2.32, 2.92 }, at = { 0, 1.55, 0 } },
		},
		GranaryBin1_Wood = {
			{ mesh = 129353017969926, tex = "", size = { 3.62, 3.539, 2.82 }, at = { 0, 1.77, 0 } },
		},
		GranaryBin2_Grain = {
			{ mesh = 89848226411268, tex = "", size = { 3.3, 0.6, 2.591 }, at = { 0, 3.2, -0.046 } },
		},
		GranaryBin2_Iron = {
			{ mesh = 109018806813649, tex = "", size = { 0.3, 0.45, 0.08 }, at = { 0, 2.65, -1.46 } },
		},
		GranaryBin2_Trim = {
			{ mesh = 132120519654338, tex = "", size = { 3.72, 3.12, 2.92 }, at = { 0, 1.56, 0 } },
		},
		GranaryBin2_Wood = {
			{ mesh = 84937113307313, tex = "", size = { 3.6, 5.775, 3.903 }, at = { 0, 2.888, 0.472 } },
		},
		GranaryBin3_Grain = {
			{ mesh = 84316943051337, tex = "", size = { 3.3, 3.3, 3.8 }, at = { 0, 2.5, -0.65 } },
		},
		GranaryBin3_Iron = {
			{ mesh = 75587278495241, tex = "", size = { 3.64, 1.84, 2.972 }, at = { 0, 2.05, 0 } },
		},
		GranaryBin3_Sack = {
			{ mesh = 77586141717821, tex = "", size = { 0.84, 0.935, 0.84 }, at = { 0, 0.468, -2.25 } },
		},
		GranaryBin3_Stone = {
			{ mesh = 106254313610061, tex = "", size = { 3.8, 0.6, 3 }, at = { 0, 0.3, 0 } },
		},
		GranaryBin3_Wood = {
			{ mesh = 83106312344255, tex = "", size = { 3.62, 3.287, 3.475 }, at = { 0, 2.157, -0.328 } },
		},
		GranaryBin4_Iron = {
			{ mesh = 116957314241290, tex = "", size = { 2.623, 3.619, 2.796 }, at = { 0, 1.791, 0.087 } },
		},
		GranaryBin4_Sack = {
			{ mesh = 71682587925377, tex = "", size = { 0.6, 0.275, 0.6 }, at = { 0, 0.138, 0 } },
		},
		GranaryBin4_Trim = {
			{ mesh = 114537914263519, tex = "", size = { 2.82, 2.65, 2.82 }, at = { 0, 3.025, 0 } },
		},
		GranaryBin4_Wood = {
			{ mesh = 95720671084206, tex = "", size = { 2.7, 3.65, 2.7 }, at = { 0, 2.125, 0 } },
		},
		GranaryBin5_Grain = {
			{ mesh = 115720169602950, tex = "", size = { 1.1, 0.4, 1.046 }, at = { 0, 0.2, -1.95 } },
		},
		GranaryBin5_Stone = {
			{ mesh = 80827800416145, tex = "", size = { 3, 3.2, 3 }, at = { 0, 1.6, 0 } },
		},
		GranaryBin5_Trim = {
			{ mesh = 139482705725538, tex = "", size = { 3.08, 3.693, 3.449 }, at = { 0, 2.604, -0.185 } },
		},
		GranaryRack1_Goods = {
			{ mesh = 134312603708277, tex = "", size = { 3.4, 2, 1 }, at = { 0.2, 3.06, -0.05 } },
		},
		GranaryRack1_Jars = {
			{ mesh = 124864427427002, tex = "", size = { 2.316, 2.24, 0.616 }, at = { -0.55, 3.18, -0.05 } },
		},
		GranaryRack1_Sack = {
			{ mesh = 91544570661762, tex = "", size = { 3.12, 4.025, 0.84 }, at = { -0.14, 2.473, 0 } },
		},
		GranaryRack1_Top = {
			{ mesh = 130471030638789, tex = "", size = { 4.4, 3.32, 1.18 }, at = { 0, 2, 0 } },
		},
		GranaryRack1_Wood = {
			{ mesh = 98886045552729, tex = "", size = { 4.32, 4.6, 1.22 }, at = { 0, 2.3, 0 } },
		},
		GranaryRack2_Goods = {
			{ mesh = 108749132841420, tex = "", size = { 2.975, 3.2, 0.95 }, at = { 0.012, 1.96, -0.05 } },
		},
		GranaryRack2_Jars = {
			{ mesh = 122983319868412, tex = "", size = { 3.55, 2.95, 0.55 }, at = { 0, 3.035, 0 } },
		},
		GranaryRack2_Sack = {
			{ mesh = 95524988819800, tex = "", size = { 1.5, 0.576, 0.72 }, at = { -0.8, 3.048, 0 } },
		},
		GranaryRack2_Top = {
			{ mesh = 81079389614154, tex = "", size = { 4.2, 3.7, 1.2 }, at = { 0, 2.1, 0 } },
		},
		GranaryRack2_Trim = {
			{ mesh = 140246244945537, tex = "", size = { 4.2, 3.76, 1.095 }, at = { 0, 2.1, -0.092 } },
		},
		GranaryRack2_Wood = {
			{ mesh = 98841421793491, tex = "", size = { 4.6, 4.79, 1.4 }, at = { 0, 2.395, 0 } },
		},
		GranaryRack3_Goods = {
			{ mesh = 73213681213328, tex = "", size = { 3.777, 2.45, 1.04 }, at = { 0, 2.995, -0.05 } },
		},
		GranaryRack3_Jars = {
			{ mesh = 79930916983128, tex = "", size = { 3.861, 0.9, 0.528 }, at = { 0.003, 2.22, -0.05 } },
		},
		GranaryRack3_Sack = {
			{ mesh = 97756328176300, tex = "", size = { 3.727, 1.155, 0.9 }, at = { 0, 0.797, -0.05 } },
		},
		GranaryRack3_Top = {
			{ mesh = 92816909251352, tex = "", size = { 4.4, 4.71, 1.3 }, at = { 0, 2.435, 0 } },
		},
		GranaryRack3_Trim = {
			{ mesh = 125557836058535, tex = "", size = { 3.837, 0.728, 1.01 }, at = { 0, 3.745, -0.05 } },
		},
		GranaryRack3_Wood = {
			{ mesh = 99928198140306, tex = "", size = { 4.4, 4.8, 1.3 }, at = { 0, 2.4, 0 } },
		},
		GranaryRack4_Goods = {
			{ mesh = 126744693646834, tex = "", size = { 4, 4.4, 1.15 }, at = { 0, 2.2, 0 } },
		},
		GranaryRack4_Sack = {
			{ mesh = 75000859540778, tex = "", size = { 3.4, 0.544, 0.68 }, at = { 0, 0.512, 0 } },
		},
		GranaryRack4_Top = {
			{ mesh = 99913519291791, tex = "", size = { 4.1, 3.19, 1.1 }, at = { 0, 3.345, 0 } },
		},
		GranaryRack4_Trim = {
			{ mesh = 72272950272798, tex = "", size = { 4.38, 4.9, 1.28 }, at = { 0, 2.45, 0 } },
		},
		GranaryRack4_Wood = {
			{ mesh = 103161954704324, tex = "", size = { 4.3, 3.37, 1.24 }, at = { 0, 3.225, 0 } },
		},
		GranaryRack5_Glow = {
			{ mesh = 107470603503531, tex = "", size = { 3.52, 0.77, 0.52 }, at = { 0, 2.915, 0.27 } },
		},
		GranaryRack5_Top = {
			{ mesh = 85696747379810, tex = "", size = { 4.6, 2.12, 1.42 }, at = { 0, 3.45, -0.03 } },
		},
		GranaryRack5_Trim = {
			{ mesh = 76414306636377, tex = "", size = { 4.7, 5, 1.539 }, at = { 0, 2.5, -0.07 } },
		},
		GranaryRack5_Wood = {
			{ mesh = 116134136019574, tex = "", size = { 4.4, 4.9, 1.38 }, at = { 0, 2.45, -0.04 } },
		},
		GranaryScale1_Iron = {
			{ mesh = 86981997638314, tex = "", size = { 2.757, 2.638, 0.06 }, at = { 0, 2.881, 0 } },
		},
		GranaryScale1_Sack = {
			{ mesh = 123576041028105, tex = "", size = { 0.56, 0.55, 0.56 }, at = { -1.05, 1.705, 0 } },
		},
		GranaryScale1_Stone = {
			{ mesh = 122007481911892, tex = "", size = { 0.36, 0.3, 0.3 }, at = { 1.05, 1.57, 0 } },
		},
		GranaryScale1_Wood = {
			{ mesh = 130608985117022, tex = "", size = { 2.94, 4.385, 2.298 }, at = { 0, 2.15, -0.346 } },
		},
		GranaryScale2_Iron = {
			{ mesh = 105454291695799, tex = "", size = { 1.1, 1.1, 0.252 }, at = { 0, 2.9, 0.544 } },
		},
		GranaryScale2_Sack = {
			{ mesh = 120390203826922, tex = "", size = { 0.84, 0.99, 0.84 }, at = { 0.2, 0.945, -0.3 } },
		},
		GranaryScale2_Trim = {
			{ mesh = 107297423866455, tex = "", size = { 1.94, 3.19, 1.88 }, at = { 0, 1.985, -0.01 } },
		},
		GranaryScale2_Wood = {
			{ mesh = 102974320272109, tex = "", size = { 2, 2.96, 1.9 }, at = { 0, 1.52, -0.05 } },
		},
		GranaryScale3_Iron = {
			{ mesh = 140430029439116, tex = "", size = { 2.35, 2.6, 2.07 }, at = { 0.125, 1.3, -0.015 } },
		},
		GranaryScale3_Sack = {
			{ mesh = 76154907025305, tex = "", size = { 0.76, 0.88, 0.76 }, at = { -0.3, 0.87, -0.35 } },
		},
		GranaryScale3_Trim = {
			{ mesh = 84971948702595, tex = "", size = { 3.06, 2.56, 0.78 }, at = { -0.12, 1.28, 0.49 } },
		},
		GranaryScale3_Wood = {
			{ mesh = 135559197963792, tex = "", size = { 1.9, 0.78, 1.5 }, at = { 0, 0.74, -0.2 } },
		},
		GranaryScale4_Glow = {
			{ mesh = 111021456402428, tex = "", size = { 0.72, 0.34, 0.04 }, at = { 0.9, 3.25, 0.76 } },
		},
		GranaryScale4_Grain = {
			{ mesh = 81944988581234, tex = "", size = { 0.6, 0.18, 0.6 }, at = { -0.1, 1.19, -0.25 } },
		},
		GranaryScale4_Iron = {
			{ mesh = 72055648045669, tex = "", size = { 0.9, 3.525, 0.2 }, at = { 0.9, 1.763, 0.87 } },
		},
		GranaryScale4_Sack = {
			{ mesh = 137386611403965, tex = "", size = { 1, 1, 0.8 }, at = { -0.1, 0.66, -0.25 } },
		},
		GranaryScale4_Trim = {
			{ mesh = 111627005941562, tex = "", size = { 2.22, 1.04, 1.82 }, at = { 0, 0.52, -0.2 } },
		},
		GranaryScale4_Wood = {
			{ mesh = 115107896552450, tex = "", size = { 2.2, 0.16, 1.8 }, at = { 0, 0.08, -0.2 } },
		},
		GranaryScale5_Glow = {
			{ mesh = 96689549553161, tex = "", size = { 0.36, 0.48, 0.312 }, at = { -1.1, 2.61, 0 } },
		},
		GranaryScale5_Stone = {
			{ mesh = 115752489260644, tex = "", size = { 1.5, 1.85, 1.5 }, at = { 0, 0.925, 0 } },
		},
		GranaryScale5_Trim = {
			{ mesh = 101556148452282, tex = "", size = { 3, 2.24, 0.8 }, at = { 0, 2.97, 0 } },
		},
		HoistJib_Iron = {
			{ mesh = 109812189132310, tex = "", size = { 0.91, 2.7, 2.12 }, at = { 0.345, 2.22, -1 } },
		},
		HoistJib_Wood = {
			{ mesh = 104064671012381, tex = "", size = { 0.96, 4, 2.35 }, at = { 0.08, 2, -0.775 } },
		},
		HoistSack_Iron = {
			{ mesh = 105409754141280, tex = "", size = { 0.239, 0.56, 0.104 }, at = { 0.001, -0.26, 0 } },
		},
		HoistSack_Rope = {
			{ mesh = 76535862109628, tex = "", size = { 0.44, 0.18, 0.44 }, at = { 0, -0.53, 0 } },
		},
		HoistSack_Sack = {
			{ mesh = 133201755942403, tex = "", size = { 1.1, 1.485, 1.1 }, at = { 0, -1.257, 0 } },
		},
		StoreTote_Box = {
			{ mesh = 139593783816087, tex = "", size = { 1.5, 0.84, 1.1 }, at = { 0, 0.42, 0 } },
		},
		StoreTote_Goods = {
			{ mesh = 88884510378358, tex = "", size = { 1.345, 0.6, 0.845 }, at = { 0.025, 0.89, -0.025 } },
		},
		StoreTote_Trim = {
			{ mesh = 90161253205895, tex = "", size = { 1.58, 0.35, 1.18 }, at = { 0, 0.725, 0 } },
		},
		YardShelter1_Hay = {
			{ mesh = 132621504619700, tex = "", size = { 6.05, 1.89, 3.386 }, at = { 0.05, 0.945, -0.268 } },
		},
		YardShelter1_Roof = {
			{ mesh = 132211993505664, tex = "", size = { 7.7, 3.382, 6.219 }, at = { 0, 5.399, 0 } },
		},
		YardShelter1_Trim = {
			{ mesh = 116369355503273, tex = "", size = { 5.46, 1.92, 2.38 }, at = { 0.05, 0.945, 0.25 } },
		},
		YardShelter1_Wood = {
			{ mesh = 72424916451563, tex = "", size = { 6.82, 6.237, 4.22 }, at = { 0, 3.112, 0 } },
		},
		YardShelter2_Iron = {
			{ mesh = 101495910854610, tex = "", size = { 0.3, 0.4, 0.4 }, at = { 3.75, 1.1, -1 } },
		},
		YardShelter2_Roof = {
			{ mesh = 91710094130884, tex = "", size = { 7.6, 1.712, 5.459 }, at = { 0, 5.35, -0.1 } },
		},
		YardShelter2_Sack = {
			{ mesh = 112104903792786, tex = "", size = { 5.15, 3.195, 0.9 }, at = { -0.025, 1.597, 1.4 } },
		},
		YardShelter2_Trim = {
			{ mesh = 104794630886938, tex = "", size = { 7.74, 6.373, 5.496 }, at = { 0, 3.187, -0.1 } },
		},
		YardShelter2_Wood = {
			{ mesh = 116758855245528, tex = "", size = { 7.18, 5.596, 4.11 }, at = { 0.23, 2.798, 0.005 } },
		},
		YardShelter3_Brick = {
			{ mesh = 136368340469163, tex = "", size = { 7, 4.6, 4.4 }, at = { 0, 2.7, 0 } },
		},
		YardShelter3_Roof = {
			{ mesh = 124006734219184, tex = "", size = { 7.9, 2.089, 5.3 }, at = { 0, 6.065, 0 } },
		},
		YardShelter3_Sack = {
			{ mesh = 79913184987991, tex = "", size = { 2.08, 0.825, 0.68 }, at = { -1.3, 0.813, 1.35 } },
		},
		YardShelter3_Stone = {
			{ mesh = 87854824801611, tex = "", size = { 7.5, 7.21, 4.9 }, at = { 0, 3.605, 0 } },
		},
		YardShelter3_Wood = {
			{ mesh = 74677778230327, tex = "", size = { 3.15, 1.02, 0.9 }, at = { 0, 0.91, -1.85 } },
		},
		YardShelter4_Iron = {
			{ mesh = 134382711659117, tex = "", size = { 7.1, 5.4, 5.204 }, at = { 0, 2.7, -0.352 } },
		},
		YardShelter4_Roof = {
			{ mesh = 118484112385891, tex = "", size = { 7.356, 0.839, 5.618 }, at = { 0, 5.11, -0.1 } },
		},
		YardShelter4_Sack = {
			{ mesh = 96718618532474, tex = "", size = { 2.7, 1.1, 1 }, at = { -0.7, 0.55, 0.95 } },
		},
		YardShelter4_Stone = {
			{ mesh = 101323291277188, tex = "", size = { 6.1, 3.88, 0.1 }, at = { 0, 2.02, 1.9 } },
		},
		YardShelter4_Trim = {
			{ mesh = 130803999869830, tex = "", size = { 7.74, 5.6, 5.683 }, at = { 0, 2.8, -0.118 } },
		},
		-- the Garden's plants, pots, trellises, tools and shed, an era each (tools/blender/garden_interior.py, 2026-11-24)
		FruitTree1_Bark = {
			{ mesh = 73206424964486, tex = "", size = { 4.486, 9.769, 4.495 }, at = { 0.141, 4.885, 0.002 } },
		},
		FruitTree1_Fruit = {
			{ mesh = 77086834826577, tex = "", size = { 9.136, 10.529, 9.179 }, at = { 0.087, 5.581, -0.042 } },
		},
		FruitTree1_Leaf = {
			{ mesh = 136109058145125, tex = "", size = { 9.479, 6.75, 9.753 }, at = { 0.142, 9.447, 0.072 } },
		},
		FruitTree1_Leaf2 = {
			{ mesh = 86723399081290, tex = "", size = { 7.434, 5.811, 7.101 }, at = { 0.173, 9.301, 0.13 } },
		},
		FruitTree1_Straw = {
			{ mesh = 127895103397495, tex = "", size = { 1.487, 1.301, 1.414 }, at = { -1.716, 0.651, -2.002 } },
		},
		FruitTree1_Wood = {
			{ mesh = 137932578674369, tex = "", size = { 2.462, 8.322, 2.312 }, at = { 2.221, 4.146, -1.148 } },
		},
		FruitTree2_Bark = {
			{ mesh = 82869264414638, tex = "", size = { 6.208, 10.042, 4.044 }, at = { 1.084, 5.021, 0 } },
		},
		FruitTree2_Fruit = {
			{ mesh = 123796241715450, tex = "", size = { 8.19, 3.382, 8.033 }, at = { 0.018, 8.814, -0.115 } },
		},
		FruitTree2_Leaf = {
			{ mesh = 90976147409274, tex = "", size = { 8.585, 6.649, 9.069 }, at = { -0.034, 9.563, -0.049 } },
		},
		FruitTree2_Leaf2 = {
			{ mesh = 125543395098629, tex = "", size = { 6.866, 5.051, 7.295 }, at = { 0.022, 9.412, 0.319 } },
		},
		FruitTree2_Trim = {
			{ mesh = 85106338424335, tex = "", size = { 5.393, 6.985, 1.91 }, at = { 2.044, 3.471, -0.303 } },
		},
		FruitTree3_Bark = {
			{ mesh = 84523399318438, tex = "", size = { 4.563, 10.069, 4.48 }, at = { -0.062, 5.664, -0.163 } },
		},
		FruitTree3_Fruit = {
			{ mesh = 129735772884048, tex = "", size = { 9.108, 3.953, 9.071 }, at = { -0.02, 9.505, -0.075 } },
		},
		FruitTree3_Iron = {
			{ mesh = 135855178600050, tex = "", size = { 2.46, 3.432, 2.285 }, at = { 0, 2.345, 0 } },
		},
		FruitTree3_Leaf = {
			{ mesh = 93929053093990, tex = "", size = { 10.017, 6.462, 10.274 }, at = { 0.015, 10.313, -0.107 } },
		},
		FruitTree3_Leaf2 = {
			{ mesh = 106581992853357, tex = "", size = { 8.038, 5.629, 7.3 }, at = { -0.026, 10.067, 0.007 } },
		},
		FruitTree3_Soil = {
			{ mesh = 130925212920467, tex = "", size = { 6.292, 0.686, 6.292 }, at = { 0, 0.343, 0 } },
		},
		FruitTree3_Stone = {
			{ mesh = 133022057597642, tex = "", size = { 8.841, 0.801, 8.841 }, at = { 0, 0.4, 0 } },
		},
		FruitTree4_Bark = {
			{ mesh = 122280481002038, tex = "", size = { 3.807, 6.106, 3.825 }, at = { 0.002, 5.856, 0.001 } },
		},
		FruitTree4_Fruit = {
			{ mesh = 140179097080360, tex = "", size = { 7.923, 3.506, 7.901 }, at = { -0.033, 8.027, 0.08 } },
		},
		FruitTree4_Glass = {
			{ mesh = 102415625013336, tex = "", size = { 4.118, 3.375, 4.118 }, at = { 0, 2.889, 0 } },
		},
		FruitTree4_Glow = {
			{ mesh = 78197560071777, tex = "", size = { 0.155, 0.172, 0.163 }, at = { 1.438, 4.662, -0.858 } },
		},
		FruitTree4_Iron = {
			{ mesh = 106414088450943, tex = "", size = { 4.176, 4.29, 4.176 }, at = { 0, 2.145, 0 } },
		},
		FruitTree4_Leaf = {
			{ mesh = 83285776494574, tex = "", size = { 8.347, 5.719, 8.802 }, at = { 0.111, 8.64, 0.026 } },
		},
		FruitTree4_Leaf2 = {
			{ mesh = 135618017831191, tex = "", size = { 6.387, 4.772, 6.167 }, at = { -0.085, 8.478, 0.008 } },
		},
		FruitTree4_Soil = {
			{ mesh = 88342145209211, tex = "", size = { 3.775, 0.257, 3.775 }, at = { 0, 2.703, 0 } },
		},
		FruitTree4_Trim = {
			{ mesh = 135644637620002, tex = "", size = { 3.379, 1.041, 2.528 }, at = { 0.426, 2.511, 0 } },
		},
		FruitTree5_Bark = {
			{ mesh = 133351513623779, tex = "", size = { 0.297, 3.432, 0.343 }, at = { 0, 4.004, 0 } },
		},
		FruitTree5_Fruit = {
			{ mesh = 130334426972946, tex = "", size = { 6.453, 3.729, 6.305 }, at = { 0.009, 7.293, 0.109 } },
		},
		FruitTree5_Leaf = {
			{ mesh = 118867863801336, tex = "", size = { 7.487, 7.036, 7.472 }, at = { -0.061, 7.573, -0.007 } },
		},
		FruitTree5_Leaf2 = {
			{ mesh = 85728521961624, tex = "", size = { 6.277, 6.277, 6.277 }, at = { 0, 7.293, 0 } },
		},
		FruitTree5_Soil = {
			{ mesh = 114804757813782, tex = "", size = { 3.318, 0.114, 3.234 }, at = { 0, 2.288, 0 } },
		},
		FruitTree5_Stone = {
			{ mesh = 100115691598853, tex = "", size = { 4.004, 2.059, 3.904 }, at = { 0, 1.316, 0 } },
		},
		FruitTree5_Trim = {
			{ mesh = 111540612010273, tex = "", size = { 4.118, 2.431, 4.015 }, at = { 0, 1.215, 0 } },
		},
		PotGroup1_Bloom = {
			{ mesh = 128463202279628, tex = "", size = { 0.674, 0.193, 0.874 }, at = { -1.259, 2.118, 0.089 } },
		},
		PotGroup1_Leaf = {
			{ mesh = 110038489024169, tex = "", size = { 2.976, 0.824, 2.044 }, at = { -0.088, 1.599, -0.533 } },
		},
		PotGroup1_Leaf2 = {
			{ mesh = 121699745403445, tex = "", size = { 3.057, 0.983, 2.087 }, at = { -0.108, 1.443, -0.801 } },
		},
		PotGroup1_Pot = {
			{ mesh = 99625151805284, tex = "", size = { 3.982, 1.716, 2.596 }, at = { -0.08, 0.858, -0.314 } },
		},
		PotGroup1_Soil = {
			{ mesh = 115501624622262, tex = "", size = { 3.709, 0.762, 2.354 }, at = { -0.061, 1.198, -0.347 } },
		},
		PotGroup1_Straw = {
			{ mesh = 103974218633849, tex = "", size = { 0.316, 0.239, 0.542 }, at = { -1.254, 2.136, 0.111 } },
		},
		PotGroup2_Bloom = {
			{ mesh = 128463202279628, tex = "", size = { 0.674, 0.193, 0.874 }, at = { -1.259, 2.118, 0.089 } },
		},
		PotGroup2_Leaf = {
			{ mesh = 128542788722217, tex = "", size = { 3.031, 1.012, 1.857 }, at = { -0.13, 1.47, -0.311 } },
		},
		PotGroup2_Leaf2 = {
			{ mesh = 93823033026120, tex = "", size = { 3.009, 1.004, 1.691 }, at = { -0.116, 1.456, -0.53 } },
		},
		PotGroup2_Pot = {
			{ mesh = 138521761569805, tex = "", size = { 3.755, 1.441, 2.394 }, at = { -0.064, 0.721, -0.342 } },
		},
		PotGroup2_Soil = {
			{ mesh = 115501624622262, tex = "", size = { 3.709, 0.762, 2.354 }, at = { -0.061, 1.198, -0.347 } },
		},
		PotGroup2_Straw = {
			{ mesh = 103974218633849, tex = "", size = { 0.316, 0.239, 0.542 }, at = { -1.254, 2.136, 0.111 } },
		},
		PotGroup2_Trim = {
			{ mesh = 127034131021307, tex = "", size = { 3.982, 1.716, 2.596 }, at = { -0.08, 0.858, -0.314 } },
		},
		PotGroup3_Bloom = {
			{ mesh = 128463202279628, tex = "", size = { 0.674, 0.193, 0.874 }, at = { -1.259, 2.118, 0.089 } },
		},
		PotGroup3_Leaf = {
			{ mesh = 137530053638381, tex = "", size = { 3.035, 0.807, 2.168 }, at = { -0.1, 1.59, -0.471 } },
		},
		PotGroup3_Leaf2 = {
			{ mesh = 85277661673714, tex = "", size = { 3.013, 0.954, 2.035 }, at = { -0.135, 1.429, -0.828 } },
		},
		PotGroup3_Soil = {
			{ mesh = 115501624622262, tex = "", size = { 3.709, 0.762, 2.354 }, at = { -0.061, 1.198, -0.347 } },
		},
		PotGroup3_Stone = {
			{ mesh = 120607921074882, tex = "", size = { 3.982, 1.716, 2.596 }, at = { -0.08, 0.858, -0.314 } },
		},
		PotGroup3_Straw = {
			{ mesh = 103974218633849, tex = "", size = { 0.316, 0.239, 0.542 }, at = { -1.254, 2.136, 0.111 } },
		},
		PotGroup4_Bloom = {
			{ mesh = 128463202279628, tex = "", size = { 0.674, 0.193, 0.874 }, at = { -1.259, 2.118, 0.089 } },
		},
		PotGroup4_Glass = {
			{ mesh = 82886682401580, tex = "", size = { 3.982, 1.327, 2.596 }, at = { -0.08, 1.052, -0.314 } },
		},
		PotGroup4_Iron = {
			{ mesh = 119238316951434, tex = "", size = { 3.755, 1.441, 2.394 }, at = { -0.064, 0.721, -0.342 } },
		},
		PotGroup4_Leaf = {
			{ mesh = 130052088150932, tex = "", size = { 3.178, 1.031, 1.765 }, at = { -0.118, 1.479, -0.357 } },
		},
		PotGroup4_Leaf2 = {
			{ mesh = 87314647398369, tex = "", size = { 3.043, 1.035, 1.679 }, at = { -0.105, 1.472, -0.536 } },
		},
		PotGroup4_Soil = {
			{ mesh = 115501624622262, tex = "", size = { 3.709, 0.762, 2.354 }, at = { -0.061, 1.198, -0.347 } },
		},
		PotGroup4_Straw = {
			{ mesh = 103974218633849, tex = "", size = { 0.316, 0.239, 0.542 }, at = { -1.254, 2.136, 0.111 } },
		},
		PotGroup5_Bloom = {
			{ mesh = 128463202279628, tex = "", size = { 0.674, 0.193, 0.874 }, at = { -1.259, 2.118, 0.089 } },
		},
		PotGroup5_Leaf = {
			{ mesh = 99381536183884, tex = "", size = { 2.987, 0.82, 2.149 }, at = { -0.077, 1.597, -0.479 } },
		},
		PotGroup5_Leaf2 = {
			{ mesh = 118195154521172, tex = "", size = { 2.982, 0.908, 2.203 }, at = { -0.139, 1.406, -0.742 } },
		},
		PotGroup5_Soil = {
			{ mesh = 115501624622262, tex = "", size = { 3.709, 0.762, 2.354 }, at = { -0.061, 1.198, -0.347 } },
		},
		PotGroup5_Stone = {
			{ mesh = 119238316951434, tex = "", size = { 3.755, 1.441, 2.394 }, at = { -0.064, 0.721, -0.342 } },
		},
		PotGroup5_Straw = {
			{ mesh = 103974218633849, tex = "", size = { 0.316, 0.239, 0.542 }, at = { -1.254, 2.136, 0.111 } },
		},
		PotGroup5_Trim = {
			{ mesh = 129066005289478, tex = "", size = { 3.982, 1.716, 2.596 }, at = { -0.08, 0.858, -0.314 } },
		},
		BushPot1_Bark = {
			{ mesh = 129006409832941, tex = "", size = { 0.163, 0.686, 0.155 }, at = { 0, 2.088, -0.008 } },
		},
		BushPot1_Leaf = {
			{ mesh = 110621740639893, tex = "", size = { 3.159, 2.806, 3.075 }, at = { -0.027, 3.319, -0.009 } },
		},
		BushPot1_Leaf2 = {
			{ mesh = 104478842541595, tex = "", size = { 2.315, 2.315, 2.315 }, at = { 0, 3.146, 0 } },
		},
		BushPot1_Pot = {
			{ mesh = 140636419422623, tex = "", size = { 2.78, 2.002, 2.644 }, at = { 0, 1.001, 0 } },
		},
		BushPot1_Soil = {
			{ mesh = 95105520275632, tex = "", size = { 2.317, 0.16, 2.203 }, at = { 0, 1.762, 0 } },
		},
		BushPot2_Bark = {
			{ mesh = 129006409832941, tex = "", size = { 0.163, 0.686, 0.155 }, at = { 0, 2.088, -0.008 } },
		},
		BushPot2_Leaf = {
			{ mesh = 123795383227245, tex = "", size = { 3.206, 2.731, 3.091 }, at = { 0.032, 3.377, 0.093 } },
		},
		BushPot2_Leaf2 = {
			{ mesh = 104478842541595, tex = "", size = { 2.315, 2.315, 2.315 }, at = { 0, 3.146, 0 } },
		},
		BushPot2_Pot = {
			{ mesh = 132782997248886, tex = "", size = { 2.394, 1.682, 2.277 }, at = { 0, 0.841, 0 } },
		},
		BushPot2_Soil = {
			{ mesh = 95105520275632, tex = "", size = { 2.317, 0.16, 2.203 }, at = { 0, 1.762, 0 } },
		},
		BushPot2_Trim = {
			{ mesh = 131035234640386, tex = "", size = { 2.78, 2.002, 2.644 }, at = { 0, 1.001, 0 } },
		},
		BushPot3_Bark = {
			{ mesh = 129006409832941, tex = "", size = { 0.163, 0.686, 0.155 }, at = { 0, 2.088, -0.008 } },
		},
		BushPot3_Leaf = {
			{ mesh = 139100763137736, tex = "", size = { 3.154, 2.655, 2.974 }, at = { 0.048, 3.366, -0.012 } },
		},
		BushPot3_Leaf2 = {
			{ mesh = 104478842541595, tex = "", size = { 2.315, 2.315, 2.315 }, at = { 0, 3.146, 0 } },
		},
		BushPot3_Soil = {
			{ mesh = 95105520275632, tex = "", size = { 2.317, 0.16, 2.203 }, at = { 0, 1.762, 0 } },
		},
		BushPot3_Stone = {
			{ mesh = 125544159152421, tex = "", size = { 2.78, 2.002, 2.644 }, at = { 0, 1.001, 0 } },
		},
		BushPot4_Bark = {
			{ mesh = 129006409832941, tex = "", size = { 0.163, 0.686, 0.155 }, at = { 0, 2.088, -0.008 } },
		},
		BushPot4_Glass = {
			{ mesh = 117252105126686, tex = "", size = { 2.78, 1.201, 2.644 }, at = { 0, 1.401, 0 } },
		},
		BushPot4_Iron = {
			{ mesh = 72248590922681, tex = "", size = { 2.394, 1.682, 2.277 }, at = { 0, 0.841, 0 } },
		},
		BushPot4_Leaf = {
			{ mesh = 90768243864777, tex = "", size = { 3.103, 2.711, 2.96 }, at = { -0.08, 3.313, -0.015 } },
		},
		BushPot4_Leaf2 = {
			{ mesh = 104478842541595, tex = "", size = { 2.315, 2.315, 2.315 }, at = { 0, 3.146, 0 } },
		},
		BushPot4_Soil = {
			{ mesh = 95105520275632, tex = "", size = { 2.317, 0.16, 2.203 }, at = { 0, 1.762, 0 } },
		},
		BushPot5_Bark = {
			{ mesh = 129006409832941, tex = "", size = { 0.163, 0.686, 0.155 }, at = { 0, 2.088, -0.008 } },
		},
		BushPot5_Leaf = {
			{ mesh = 132361165995164, tex = "", size = { 3.257, 2.435, 3.172 }, at = { 0.143, 3.421, -0.083 } },
		},
		BushPot5_Leaf2 = {
			{ mesh = 95174136830458, tex = "", size = { 2.974, 2.402, 2.829 }, at = { 0, 3.432, 0 } },
		},
		BushPot5_Soil = {
			{ mesh = 95105520275632, tex = "", size = { 2.317, 0.16, 2.203 }, at = { 0, 1.762, 0 } },
		},
		BushPot5_Stone = {
			{ mesh = 72248590922681, tex = "", size = { 2.394, 1.682, 2.277 }, at = { 0, 0.841, 0 } },
		},
		BushPot5_Trim = {
			{ mesh = 98272799171890, tex = "", size = { 2.78, 2.002, 2.644 }, at = { 0, 1.001, 0 } },
		},
		VineTrellis1_Bark = {
			{ mesh = 137268187174737, tex = "", size = { 3.037, 6.023, 0.088 }, at = { 0.083, 4.141, -0.136 } },
		},
		VineTrellis1_Bloom = {
			{ mesh = 110565941367192, tex = "", size = { 2.661, 1.256, 0.174 }, at = { 0.055, 6.328, -0.186 } },
		},
		VineTrellis1_Leaf = {
			{ mesh = 125640865197059, tex = "", size = { 3.302, 5.721, 0.068 }, at = { 0.063, 4.48, -0.166 } },
		},
		VineTrellis1_Leaf2 = {
			{ mesh = 132294615216631, tex = "", size = { 3.614, 5.183, 0.068 }, at = { 0.076, 4.668, -0.166 } },
		},
		VineTrellis1_Soil = {
			{ mesh = 76817720648329, tex = "", size = { 3.203, 0.172, 0.915 }, at = { 0, 0.944, 0 } },
		},
		VineTrellis1_Wood = {
			{ mesh = 124418603860137, tex = "", size = { 3.432, 7.436, 1.144 }, at = { 0, 3.718, 0 } },
		},
		VineTrellis2_Bark = {
			{ mesh = 105924484885054, tex = "", size = { 3.037, 5.889, 0.074 }, at = { 0.083, 4.074, -0.129 } },
		},
		VineTrellis2_Bloom = {
			{ mesh = 87660141496072, tex = "", size = { 2.459, 3.259, 0.139 }, at = { 0.287, 4.685, -0.293 } },
		},
		VineTrellis2_Leaf = {
			{ mesh = 88536406309817, tex = "", size = { 3.304, 5.686, 0.068 }, at = { 0.127, 4.448, -0.166 } },
		},
		VineTrellis2_Leaf2 = {
			{ mesh = 138853031734633, tex = "", size = { 3.631, 5.13, 0.068 }, at = { 0.087, 4.702, -0.166 } },
		},
		VineTrellis2_Soil = {
			{ mesh = 76817720648329, tex = "", size = { 3.203, 0.172, 0.915 }, at = { 0, 0.944, 0 } },
		},
		VineTrellis2_Straw = {
			{ mesh = 124885675679697, tex = "", size = { 2.207, 3.004, 0.069 }, at = { 0.273, 4.685, -0.32 } },
		},
		VineTrellis2_Trim = {
			{ mesh = 80009124541061, tex = "", size = { 3.489, 0.286, 0.034 }, at = { 0, 0.858, -0.586 } },
		},
		VineTrellis2_Wood = {
			{ mesh = 76326228124589, tex = "", size = { 3.432, 7.436, 1.144 }, at = { 0, 3.718, 0 } },
		},
		VineTrellis3_Bark = {
			{ mesh = 105924484885054, tex = "", size = { 3.037, 5.889, 0.074 }, at = { 0.083, 4.074, -0.129 } },
		},
		VineTrellis3_Bloom = {
			{ mesh = 80670802832118, tex = "", size = { 2.904, 3.046, 0.109 }, at = { 0.291, 5.541, -0.2 } },
		},
		VineTrellis3_Iron = {
			{ mesh = 75634678774627, tex = "", size = { 2.946, 6.877, 0.644 }, at = { 0, 3.439, -0.281 } },
		},
		VineTrellis3_Leaf = {
			{ mesh = 103172584355357, tex = "", size = { 3.24, 5.662, 0.058 }, at = { 0.088, 4.463, -0.165 } },
		},
		VineTrellis3_Leaf2 = {
			{ mesh = 86497849258561, tex = "", size = { 3.557, 5.186, 0.093 }, at = { 0.093, 4.698, -0.182 } },
		},
		VineTrellis3_Soil = {
			{ mesh = 76817720648329, tex = "", size = { 3.203, 0.172, 0.915 }, at = { 0, 0.944, 0 } },
		},
		VineTrellis3_Stone = {
			{ mesh = 87576152560123, tex = "", size = { 3.432, 1.144, 1.144 }, at = { 0, 0.572, 0 } },
		},
		VineTrellis3_Wood = {
			{ mesh = 135898089338791, tex = "", size = { 3.289, 6.349, 0.2 }, at = { 0, 4.261, 0 } },
		},
		VineTrellis4_Bark = {
			{ mesh = 105924484885054, tex = "", size = { 3.037, 5.889, 0.074 }, at = { 0.083, 4.074, -0.129 } },
		},
		VineTrellis4_Bloom = {
			{ mesh = 97593067571233, tex = "", size = { 2.279, 4.351, 0.17 }, at = { 0.435, 5.143, -0.296 } },
		},
		VineTrellis4_Glass = {
			{ mesh = 86841149685909, tex = "", size = { 3.461, 0.229, 0.034 }, at = { 0, 0.572, -0.586 } },
		},
		VineTrellis4_Glow = {
			{ mesh = 96613263471142, tex = "", size = { 1.943, 4.005, 0.091 }, at = { 0.417, 5.142, -0.32 } },
		},
		VineTrellis4_Iron = {
			{ mesh = 81599869548288, tex = "", size = { 3.432, 7.436, 1.144 }, at = { 0, 3.718, 0 } },
		},
		VineTrellis4_Leaf = {
			{ mesh = 118740957380232, tex = "", size = { 3.222, 5.704, 0.068 }, at = { 0.066, 4.499, -0.166 } },
		},
		VineTrellis4_Leaf2 = {
			{ mesh = 123548428538302, tex = "", size = { 3.631, 5.251, 0.068 }, at = { 0.079, 4.714, -0.166 } },
		},
		VineTrellis4_Soil = {
			{ mesh = 76817720648329, tex = "", size = { 3.203, 0.172, 0.915 }, at = { 0, 0.944, 0 } },
		},
		VineTrellis5_Bark = {
			{ mesh = 73835695742402, tex = "", size = { 3.037, 5.889, 0.088 }, at = { 0.083, 4.074, -0.136 } },
		},
		VineTrellis5_Bloom = {
			{ mesh = 86005116102909, tex = "", size = { 2.661, 1.256, 0.174 }, at = { 0.055, 6.013, -0.186 } },
		},
		VineTrellis5_Leaf = {
			{ mesh = 86834091141451, tex = "", size = { 3.234, 5.718, 0.068 }, at = { 0.131, 4.491, -0.166 } },
		},
		VineTrellis5_Leaf2 = {
			{ mesh = 95935869225738, tex = "", size = { 3.67, 5.221, 0.068 }, at = { 0.099, 4.691, -0.166 } },
		},
		VineTrellis5_Soil = {
			{ mesh = 76817720648329, tex = "", size = { 3.203, 0.172, 0.915 }, at = { 0, 0.944, 0 } },
		},
		VineTrellis5_Stone = {
			{ mesh = 116133897057742, tex = "", size = { 3.432, 7.121, 1.144 }, at = { 0, 3.561, 0 } },
		},
		VineTrellis5_Trim = {
			{ mesh = 72249121494555, tex = "", size = { 3.546, 7.322, 0.772 }, at = { 0, 3.79, -0.229 } },
		},
		GrapeBunch_Bark = {
			{ mesh = 72878570450682, tex = "", size = { 0.188, 0.611, 0.063 }, at = { -0.063, 0.105, 0 } },
		},
		GrapeBunch_Fruit = {
			{ mesh = 102828846530615, tex = "", size = { 0.518, 1.144, 0.525 }, at = { 0.007, -0.744, 0 } },
		},
		GrapeBunch_Leaf = {
			{ mesh = 79022478988920, tex = "", size = { 0.941, 0.262, 0.057 }, at = { 0, 0.069, 0 } },
		},
		GrapeBunch_Leaf2 = {
			{ mesh = 79824617847042, tex = "", size = { 1.002, 0.398, 0.057 }, at = { 0, 0.091, 0 } },
		},
		PottingBench1_Iron = {
			{ mesh = 105508052158071, tex = "", size = { 0.229, 0.054, 0.772 }, at = { 2.717, 2.656, -0.443 } },
		},
		PottingBench1_Leaf = {
			{ mesh = 85711293414866, tex = "", size = { 2.59, 1.303, 0.901 }, at = { -1.216, 3.456, 0.086 } },
		},
		PottingBench1_Pot = {
			{ mesh = 130605430624643, tex = "", size = { 4.59, 1.316, 1.401 }, at = { -0.422, 3.232, 0.1 } },
		},
		PottingBench1_Sack = {
			{ mesh = 123714016751558, tex = "", size = { 1.284, 2.667, 1.309 }, at = { 1.786, 1.333, -0.082 } },
		},
		PottingBench1_Soil = {
			{ mesh = 91236849454059, tex = "", size = { 4.776, 2.431, 1.301 }, at = { -0.272, 2.703, 0.107 } },
		},
		PottingBench1_Wood = {
			{ mesh = 112626533053888, tex = "", size = { 6.864, 5.434, 1.995 }, at = { 0, 2.717, 0.011 } },
		},
		PottingBench2_Iron = {
			{ mesh = 105508052158071, tex = "", size = { 0.229, 0.054, 0.772 }, at = { 2.717, 2.656, -0.443 } },
		},
		PottingBench2_Leaf = {
			{ mesh = 85711293414866, tex = "", size = { 2.59, 1.303, 0.901 }, at = { -1.216, 3.456, 0.086 } },
		},
		PottingBench2_Pot = {
			{ mesh = 130605430624643, tex = "", size = { 4.59, 1.316, 1.401 }, at = { -0.422, 3.232, 0.1 } },
		},
		PottingBench2_Sack = {
			{ mesh = 123714016751558, tex = "", size = { 1.284, 2.667, 1.309 }, at = { 1.786, 1.333, -0.082 } },
		},
		PottingBench2_Soil = {
			{ mesh = 91236849454059, tex = "", size = { 4.776, 2.431, 1.301 }, at = { -0.272, 2.703, 0.107 } },
		},
		PottingBench2_Trim = {
			{ mesh = 132802650614554, tex = "", size = { 6.578, 1.373, 0.071 }, at = { 0, 4.29, 0.143 } },
		},
		PottingBench2_Wood = {
			{ mesh = 112626533053888, tex = "", size = { 6.864, 5.434, 1.995 }, at = { 0, 2.717, 0.011 } },
		},
		PottingBench3_Iron = {
			{ mesh = 131348918379604, tex = "", size = { 5.448, 2.47, 1.687 }, at = { 0.107, 3.566, 0.014 } },
		},
		PottingBench3_Leaf = {
			{ mesh = 85711293414866, tex = "", size = { 2.59, 1.303, 0.901 }, at = { -1.216, 3.456, 0.086 } },
		},
		PottingBench3_Pot = {
			{ mesh = 130605430624643, tex = "", size = { 4.59, 1.316, 1.401 }, at = { -0.422, 3.232, 0.1 } },
		},
		PottingBench3_Sack = {
			{ mesh = 123714016751558, tex = "", size = { 1.284, 2.667, 1.309 }, at = { 1.786, 1.333, -0.082 } },
		},
		PottingBench3_Soil = {
			{ mesh = 91236849454059, tex = "", size = { 4.776, 2.431, 1.301 }, at = { -0.272, 2.703, 0.107 } },
		},
		PottingBench3_Wood = {
			{ mesh = 112626533053888, tex = "", size = { 6.864, 5.434, 1.995 }, at = { 0, 2.717, 0.011 } },
		},
		PottingBench4_Glow = {
			{ mesh = 123154883706109, tex = "", size = { 6.006, 0.057, 0.114 }, at = { 0, 4.748, 0.458 } },
		},
		PottingBench4_Iron = {
			{ mesh = 114813716649353, tex = "", size = { 6.864, 5.434, 2.016 }, at = { 0, 2.717, 0.007 } },
		},
		PottingBench4_Leaf = {
			{ mesh = 85711293414866, tex = "", size = { 2.59, 1.303, 0.901 }, at = { -1.216, 3.456, 0.086 } },
		},
		PottingBench4_Pot = {
			{ mesh = 130605430624643, tex = "", size = { 4.59, 1.316, 1.401 }, at = { -0.422, 3.232, 0.1 } },
		},
		PottingBench4_Sack = {
			{ mesh = 123714016751558, tex = "", size = { 1.284, 2.667, 1.309 }, at = { 1.786, 1.333, -0.082 } },
		},
		PottingBench4_Soil = {
			{ mesh = 91236849454059, tex = "", size = { 4.776, 2.431, 1.301 }, at = { -0.272, 2.703, 0.107 } },
		},
		PottingBench4_Wood = {
			{ mesh = 109742251990924, tex = "", size = { 0.086, 0.086, 0.4 }, at = { 2.717, 2.66, 0.143 } },
		},
		PottingBench5_Iron = {
			{ mesh = 105508052158071, tex = "", size = { 0.229, 0.054, 0.772 }, at = { 2.717, 2.656, -0.443 } },
		},
		PottingBench5_Leaf = {
			{ mesh = 85711293414866, tex = "", size = { 2.59, 1.303, 0.901 }, at = { -1.216, 3.456, 0.086 } },
		},
		PottingBench5_Pot = {
			{ mesh = 130605430624643, tex = "", size = { 4.59, 1.316, 1.401 }, at = { -0.422, 3.232, 0.1 } },
		},
		PottingBench5_Sack = {
			{ mesh = 123714016751558, tex = "", size = { 1.284, 2.667, 1.309 }, at = { 1.786, 1.333, -0.082 } },
		},
		PottingBench5_Soil = {
			{ mesh = 91236849454059, tex = "", size = { 4.776, 2.431, 1.301 }, at = { -0.272, 2.703, 0.107 } },
		},
		PottingBench5_Stone = {
			{ mesh = 131572442696958, tex = "", size = { 6.864, 4.633, 2.016 }, at = { 0, 3.117, 0.007 } },
		},
		PottingBench5_Trim = {
			{ mesh = 114748543052477, tex = "", size = { 6.635, 5.434, 1.897 }, at = { 0, 2.717, 0.024 } },
		},
		PottingBench5_Wood = {
			{ mesh = 109742251990924, tex = "", size = { 0.086, 0.086, 0.4 }, at = { 2.717, 2.66, 0.143 } },
		},
		GardenTools1_Fruit = {
			{ mesh = 73483298920822, tex = "", size = { 0.573, 0.315, 0.583 }, at = { 1.194, 0.429, -0.286 } },
		},
		GardenTools1_Iron = {
			{ mesh = 88442661007687, tex = "", size = { 3.462, 2.073, 0.762 }, at = { -0.015, 1.037, -0.286 } },
		},
		GardenTools1_Straw = {
			{ mesh = 109940753360532, tex = "", size = { 1.258, 1.158, 1.197 }, at = { 1.144, 0.579, -0.286 } },
		},
		GardenTools1_Wood = {
			{ mesh = 137435289295408, tex = "", size = { 4.29, 5.608, 1.661 }, at = { 0, 2.788, -0.012 } },
		},
		GardenTools2_Fruit = {
			{ mesh = 73483298920822, tex = "", size = { 0.573, 0.315, 0.583 }, at = { 1.194, 0.429, -0.286 } },
		},
		GardenTools2_Iron = {
			{ mesh = 88442661007687, tex = "", size = { 3.462, 2.073, 0.762 }, at = { -0.015, 1.037, -0.286 } },
		},
		GardenTools2_Straw = {
			{ mesh = 109940753360532, tex = "", size = { 1.258, 1.158, 1.197 }, at = { 1.144, 0.579, -0.286 } },
		},
		GardenTools2_Trim = {
			{ mesh = 116604399002020, tex = "", size = { 4.29, 0.586, 0.243 }, at = { 0, 5.341, -0.021 } },
		},
		GardenTools2_Wood = {
			{ mesh = 125399169933141, tex = "", size = { 4.233, 5.72, 1.602 }, at = { 0, 2.86, 0 } },
		},
		GardenTools3_Fruit = {
			{ mesh = 73483298920822, tex = "", size = { 0.573, 0.315, 0.583 }, at = { 1.194, 0.429, -0.286 } },
		},
		GardenTools3_Iron = {
			{ mesh = 138128426784907, tex = "", size = { 3.462, 5.234, 0.762 }, at = { -0.015, 2.617, -0.286 } },
		},
		GardenTools3_Straw = {
			{ mesh = 109940753360532, tex = "", size = { 1.258, 1.158, 1.197 }, at = { 1.144, 0.579, -0.286 } },
		},
		GardenTools3_Wood = {
			{ mesh = 108968288505084, tex = "", size = { 4.29, 5.72, 1.602 }, at = { 0, 2.86, 0 } },
		},
		GardenTools4_Fruit = {
			{ mesh = 73483298920822, tex = "", size = { 0.573, 0.315, 0.583 }, at = { 1.194, 0.429, -0.286 } },
		},
		GardenTools4_Iron = {
			{ mesh = 113510990647922, tex = "", size = { 4.29, 5.72, 1.602 }, at = { 0, 2.86, 0 } },
		},
		GardenTools4_Straw = {
			{ mesh = 109940753360532, tex = "", size = { 1.258, 1.158, 1.197 }, at = { 1.144, 0.579, -0.286 } },
		},
		GardenTools4_Trim = {
			{ mesh = 119546182549831, tex = "", size = { 3.462, 5.505, 0.762 }, at = { -0.015, 2.753, -0.286 } },
		},
		GardenTools5_Fruit = {
			{ mesh = 73483298920822, tex = "", size = { 0.573, 0.315, 0.583 }, at = { 1.194, 0.429, -0.286 } },
		},
		GardenTools5_Stone = {
			{ mesh = 109019118658949, tex = "", size = { 4.633, 5.434, 0.629 }, at = { 0, 2.717, 0 } },
		},
		GardenTools5_Straw = {
			{ mesh = 109940753360532, tex = "", size = { 1.258, 1.158, 1.197 }, at = { 1.144, 0.579, -0.286 } },
		},
		GardenTools5_Trim = {
			{ mesh = 114496517431285, tex = "", size = { 4.301, 5.834, 0.796 }, at = { 0, 2.917, -0.269 } },
		},
		GardenShed1_Bark = {
			{ mesh = 79528603578405, tex = "", size = { 10.622, 6.035, 8.151 }, at = { 0, 3.632, -0.071 } },
		},
		GardenShed1_Iron = {
			{ mesh = 83879014440503, tex = "", size = { 3.351, 4.991, 0.865 }, at = { 3.043, 2.438, -4.998 } },
		},
		GardenShed1_Stone = {
			{ mesh = 83808482753194, tex = "", size = { 12.115, 0.4, 10.399 }, at = { -0, 0.2, -0 } },
		},
		GardenShed1_Straw = {
			{ mesh = 107266893268470, tex = "", size = { 12.82, 5.903, 10.296 }, at = { 0, 8.903, 0 } },
		},
		GardenShed1_Wood = {
			{ mesh = 99442380020611, tex = "", size = { 11.435, 11.368, 12.204 }, at = { -0.169, 5.756, -1.526 } },
		},
		VineCanopy_Leaf = {
			{ mesh = 115880895977415, tex = "", size = { 6.053, 0.725, 7.361 }, at = { 0.056, 0.693, -0.066 } },
		},
		VineCanopy_Leaf2 = {
			{ mesh = 73323277174396, tex = "", size = { 5.723, 0.773, 6.464 }, at = { 0.005, 0.694, 0.006 } },
		},
		VineCanopy_Wood = {
			{ mesh = 79475742037406, tex = "", size = { 5.213, 0.354, 6.883 }, at = { 0.023, 0.292, 0.001 } },
		},
		HerbRack_Bloom = {
			{ mesh = 102826972058854, tex = "", size = { 2.356, 0.936, 0.304 }, at = { 0.346, -0.55, -0.001 } },
		},
		HerbRack_Leaf = {
			{ mesh = 97504661381993, tex = "", size = { 2.98, 0.936, 0.311 }, at = { -0.035, -0.55, -0 } },
		},
		HerbRack_Straw = {
			{ mesh = 93945704171012, tex = "", size = { 3.043, 1.011, 0.299 }, at = { 0, -0.506, 0.01 } },
		},
		HerbRack_Wood = {
			{ mesh = 90685782224055, tex = "", size = { 3.638, 0.172, 0.129 }, at = { 0, 0, 0 } },
		},
		-- the Garden's water chutes, eras 3-5 (garden_interior.py; origin = tower wall foot, -Z runs out to the basin)
		WaterChute3_Iron = {
			{ mesh = 111835693796784, tex = "", size = { 3.861, 8.219, 7.532 }, at = { 0, 8.303, -3.766 } },
		},
		WaterChute3_Stone = {
			{ mesh = 108285831007303, tex = "", size = { 3.718, 9.152, 7.646 }, at = { 0, 4.591, -3.823 } },
		},
		WaterChute3_Water = {
			{ mesh = 81193897765115, tex = "", size = { 2.288, 9.364, 7.403 }, at = { 0, 7.227, -5.328 } },
		},
		WaterChute4_Brass = {
			{ mesh = 124450198842612, tex = "", size = { 3.947, 7.532, 7.639 }, at = { 0, 8.995, -4.02 } },
		},
		WaterChute4_Copper = {
			{ mesh = 129578065750504, tex = "", size = { 1.716, 1.716, 1.83 }, at = { 0, 11.697, -0.915 } },
		},
		WaterChute4_Iron = {
			{ mesh = 100546880588653, tex = "", size = { 3.947, 8.457, 6.807 }, at = { 0, 4.204, -3.36 } },
		},
		WaterChute4_Steel = {
			{ mesh = 96306717199231, tex = "", size = { 3.718, 5.215, 6.376 }, at = { 0, 6.626, -4.52 } },
		},
		WaterChute4_Water = {
			{ mesh = 81193897765115, tex = "", size = { 2.288, 9.364, 7.403 }, at = { 0, 7.227, -5.328 } },
		},
		WaterChute5_Gold = {
			{ mesh = 84144088084390, tex = "", size = { 3.947, 10.127, 7.757 }, at = { 0, 8.495, -3.878 } },
		},
		WaterChute5_Marble = {
			{ mesh = 103879249092745, tex = "", size = { 3.718, 13.413, 7.642 }, at = { 0, 6.707, -3.821 } },
		},
		WaterChute5_Water = {
			{ mesh = 81193897765115, tex = "", size = { 2.288, 9.364, 7.403 }, at = { 0, 7.227, -5.328 } },
		},
		-- The Breeding House's own things per era (tools/blender/breeding_interior.py): BreedNest, FeedStation, EggCare, SlimeBed, WarmLamp, WaterTrough, EggShelf, NurseryBed, BroodShelter, Incubator 1-5
		BreedNest1_Rope = {
			{ mesh = 79161213515992, tex = "", size = { 5.634, 0.615, 5.358 }, at = { 0, 1.308, 0 } },
		},
		BreedNest1_Straw = {
			{ mesh = 77351854627535, tex = "", size = { 5.548, 1.144, 5.548 }, at = { 0, 1.001, 0 } },
		},
		BreedNest1_Wood = {
			{ mesh = 110912261016719, tex = "", size = { 5.933, 1.741, 5.755 }, at = { 0, 0.87, -0.018 } },
		},
		BreedNest2_Cushion = {
			{ mesh = 78304391427174, tex = "", size = { 4.576, 0.887, 4.576 }, at = { 0, 1.187, 0 } },
		},
		BreedNest2_Paint = {
			{ mesh = 97342186528088, tex = "", size = { 5.72, 0.458, 5.72 }, at = { 0, 0.229, 0 } },
		},
		BreedNest2_Rope = {
			{ mesh = 75735528334516, tex = "", size = { 5.606, 0.172, 5.331 }, at = { 0, 1.144, 0 } },
		},
		BreedNest2_Straw = {
			{ mesh = 74353181980292, tex = "", size = { 5.548, 1.087, 5.548 }, at = { 0, 1.001, 0 } },
		},
		BreedNest2_Trim = {
			{ mesh = 87720961020826, tex = "", size = { 5.949, 0.286, 5.949 }, at = { 0, 0.257, 0 } },
		},
		BreedNest3_Iron = {
			{ mesh = 134663822492607, tex = "", size = { 6.086, 0.229, 6.086 }, at = { 0, 0.829, 0 } },
		},
		BreedNest3_Stone = {
			{ mesh = 119905951263688, tex = "", size = { 5.91, 1.573, 5.91 }, at = { 0, 0.786, 0 } },
		},
		BreedNest3_Straw = {
			{ mesh = 116069982080239, tex = "", size = { 4.519, 0.944, 4.519 }, at = { 0, 1.044, 0 } },
		},
		BreedNest4_Brass = {
			{ mesh = 100117647209183, tex = "", size = { 5.696, 0.992, 5.696 }, at = { 0, 1.063, 0 } },
		},
		BreedNest4_Goo = {
			{ mesh = 108316595601808, tex = "", size = { 5.691, 0.286, 5.413 }, at = { 0, 0.887, 0 } },
		},
		BreedNest4_Iron = {
			{ mesh = 76351958072374, tex = "", size = { 5.262, 0.372, 5.262 }, at = { 0, 0.186, 0 } },
		},
		BreedNest4_Steel = {
			{ mesh = 85382482243883, tex = "", size = { 5.606, 1.087, 5.606 }, at = { 0, 0.887, 0 } },
		},
		BreedNest5_Cushion = {
			{ mesh = 128659018791640, tex = "", size = { 4.576, 0.829, 4.576 }, at = { 0, 1.187, 0 } },
		},
		BreedNest5_Gold = {
			{ mesh = 72467486337042, tex = "", size = { 5.949, 1.63, 5.949 }, at = { 0, 0.844, 0 } },
		},
		BreedNest5_Marble = {
			{ mesh = 121450726419000, tex = "", size = { 5.72, 1.544, 5.72 }, at = { 0, 0.772, 0 } },
		},
		FeedStation1_Rope = {
			{ mesh = 126179532972214, tex = "", size = { 1.447, 1.467, 1.376 }, at = { -0.715, 2.341, 0 } },
		},
		FeedStation1_Straw = {
			{ mesh = 96607739941283, tex = "", size = { 3.05, 2.145, 1.144 }, at = { 0.238, 1.444, 0 } },
		},
		FeedStation1_Wood = {
			{ mesh = 105787430415822, tex = "", size = { 3.975, 2.488, 2.517 }, at = { 0.014, 1.244, 0 } },
		},
		FeedStation2_Hay = {
			{ mesh = 119536135051574, tex = "", size = { 3.146, 1.73, 1.306 }, at = { 0, 2.71, 0.167 } },
		},
		FeedStation2_Paint = {
			{ mesh = 76211256465137, tex = "", size = { 3.461, 3.502, 1.565 }, at = { 0, 1.751, 0.103 } },
		},
		FeedStation2_Trim = {
			{ mesh = 77379870536848, tex = "", size = { 3.546, 2.159, 1.58 }, at = { 0, 2.553, 0.111 } },
		},
		FeedStation3_Iron = {
			{ mesh = 109005781544786, tex = "", size = { 3.003, 3.146, 2.127 }, at = { 0, 1.573, 0.317 } },
		},
		FeedStation3_Stone = {
			{ mesh = 108284802671834, tex = "", size = { 3.432, 3.489, 2.055 }, at = { 0, 1.745, 0.313 } },
		},
		FeedStation3_Straw = {
			{ mesh = 103138547719783, tex = "", size = { 2.86, 0.572, 0.858 }, at = { 0, 0.629, 0 } },
		},
		FeedStation4_Brass = {
			{ mesh = 83260889120575, tex = "", size = { 2.989, 3.5, 2.557 }, at = { -0.007, 1.911, 0.343 } },
		},
		FeedStation4_Copper = {
			{ mesh = 111849740995396, tex = "", size = { 0.533, 0.926, 0.457 }, at = { 0.945, 1.607, 0.171 } },
		},
		FeedStation4_Glass = {
			{ mesh = 136256528241895, tex = "", size = { 0.572, 0.972, 0.086 }, at = { 0, 1.773, -0.143 } },
		},
		FeedStation4_Goo = {
			{ mesh = 106077152508637, tex = "", size = { 0.372, 0.744, 0.071 }, at = { 0, 1.773, -0.2 } },
		},
		FeedStation4_Iron = {
			{ mesh = 85194231159169, tex = "", size = { 2.86, 0.057, 0.686 }, at = { 0, 1.001, -0.229 } },
		},
		FeedStation4_Steel = {
			{ mesh = 78957198813241, tex = "", size = { 3.432, 2.431, 1.738 }, at = { 0, 1.215, 0.154 } },
		},
		FeedStation5_Gold = {
			{ mesh = 81181299759421, tex = "", size = { 3.661, 3.318, 3.569 }, at = { 0, 2.059, 0 } },
		},
		FeedStation5_Goo = {
			{ mesh = 120005444212520, tex = "", size = { 2.917, 2.208, 2.844 }, at = { 0, 2.133, 0 } },
		},
		FeedStation5_Marble = {
			{ mesh = 90441861584380, tex = "", size = { 3.546, 2.746, 3.457 }, at = { 0, 1.373, 0 } },
		},
		EggCare1_Egg = {
			{ mesh = 99897654409613, tex = "", size = { 1.131, 0.858, 1.158 }, at = { 0.027, 2.545, 0 } },
		},
		EggCare1_Rope = {
			{ mesh = 133566827845267, tex = "", size = { 2.219, 0.103, 2.111 }, at = { 0, 2.46, 0 } },
		},
		EggCare1_Straw = {
			{ mesh = 116465715106249, tex = "", size = { 2.231, 1.361, 2.122 }, at = { 0, 2.568, 0 } },
		},
		EggCare1_Wood = {
			{ mesh = 122984510859345, tex = "", size = { 2.048, 1.906, 1.585 }, at = { 0, 0.934, -0.007 } },
		},
		EggCare2_Egg = {
			{ mesh = 131437334604155, tex = "", size = { 1.947, 0.744, 1.288 }, at = { 0.027, 2.317, 0 } },
		},
		EggCare2_Hay = {
			{ mesh = 104608525268772, tex = "", size = { 2.345, 0.143, 1.544 }, at = { 0, 1.888, 0 } },
		},
		EggCare2_Paint = {
			{ mesh = 89062804098567, tex = "", size = { 2.574, 2.417, 1.73 }, at = { 0, 1.208, 0 } },
		},
		EggCare2_Trim = {
			{ mesh = 73800096744972, tex = "", size = { 2.688, 1.23, 1.802 }, at = { 0, 2.388, 0 } },
		},
		EggCare3_Egg = {
			{ mesh = 97582976219160, tex = "", size = { 1.318, 0.744, 1.688 }, at = { 0.027, 2.031, 0 } },
		},
		EggCare3_Iron = {
			{ mesh = 131726482691519, tex = "", size = { 2.503, 3.038, 4.261 }, at = { 0, 1.57, 0.815 } },
		},
		EggCare3_Straw = {
			{ mesh = 127096635692477, tex = "", size = { 1.659, 0.172, 2.688 }, at = { 0, 1.573, 0 } },
		},
		EggCare3_Wood = {
			{ mesh = 79602108690805, tex = "", size = { 1.859, 2.079, 3.287 }, at = { 0, 1.02, -0.213 } },
		},
		EggCare4_Brass = {
			{ mesh = 78096649541140, tex = "", size = { 2.043, 1.888, 1.047 }, at = { -0.214, 2.265, -0.312 } },
		},
		EggCare4_Egg = {
			{ mesh = 78464965668410, tex = "", size = { 2.062, 0.858, 0.544 }, at = { 0.085, 2.889, -0.286 } },
		},
		EggCare4_Glow = {
			{ mesh = 80757826281875, tex = "", size = { 0.515, 0.086, 0.029 }, at = { -0.429, 3.203, 0.443 } },
		},
		EggCare4_Goo = {
			{ mesh = 80430621279111, tex = "", size = { 1.716, 0.858, 0.034 }, at = { 0, 3.089, 0.463 } },
		},
		EggCare4_Iron = {
			{ mesh = 71375079620040, tex = "", size = { 2.774, 2.288, 1.63 }, at = { 0, 1.144, 0 } },
		},
		EggCare4_Steel = {
			{ mesh = 78488366805514, tex = "", size = { 2.86, 2.66, 1.716 }, at = { 0, 2.331, 0 } },
		},
		EggCare5_Cushion = {
			{ mesh = 95890143452048, tex = "", size = { 1.945, 0.286, 1.85 }, at = { 0, 2.031, 0 } },
		},
		EggCare5_Egg = {
			{ mesh = 124323898668625, tex = "", size = { 1.154, 0.669, 1.128 }, at = { 0.049, 2.394, 0.078 } },
		},
		EggCare5_Glass = {
			{ mesh = 92707364887988, tex = "", size = { 2.574, 1.373, 2.574 }, at = { 0, 2.574, 0 } },
		},
		EggCare5_Gold = {
			{ mesh = 137135376989665, tex = "", size = { 2.774, 3.489, 2.774 }, at = { 0, 1.702, 0 } },
		},
		EggCare5_Marble = {
			{ mesh = 116923252068526, tex = "", size = { 2.688, 0.315, 2.688 }, at = { 0, 1.73, 0 } },
		},
		SlimeBed1_Rope = {
			{ mesh = 94762831808302, tex = "", size = { 5.583, 1.664, 4.382 }, at = { 0, 1.118, 0 } },
		},
		SlimeBed1_Straw = {
			{ mesh = 116890764277807, tex = "", size = { 5.299, 1.888, 3.384 }, at = { 0, 0.944, -0.157 } },
		},
		SlimeBed1_Wood = {
			{ mesh = 117684753593065, tex = "", size = { 5.863, 0.911, 4.605 }, at = { 0, 0.531, 0 } },
		},
		SlimeBed2_Cushion = {
			{ mesh = 98628583403284, tex = "", size = { 5.262, 1.144, 3.832 }, at = { 0, 1.344, -0.057 } },
		},
		SlimeBed2_Paint = {
			{ mesh = 128966569360735, tex = "", size = { 5.72, 2.231, 4.29 }, at = { 0, 1.115, 0 } },
		},
		SlimeBed2_Trim = {
			{ mesh = 129934478954521, tex = "", size = { 5.72, 1.544, 4.354 }, at = { 0, 1.573, 0.054 } },
		},
		SlimeBed3_Cloth = {
			{ mesh = 88274858143913, tex = "", size = { 3.89, 0.257, 2.917 }, at = { 0, 1.559, 0 } },
		},
		SlimeBed3_Iron = {
			{ mesh = 129519733141434, tex = "", size = { 5.892, 0.314, 4.419 }, at = { 0, 1.587, 0 } },
		},
		SlimeBed3_Stone = {
			{ mesh = 72898492602720, tex = "", size = { 5.72, 1.83, 4.29 }, at = { 0, 0.915, 0 } },
		},
		SlimeBed4_Brass = {
			{ mesh = 87936469928238, tex = "", size = { 5.788, 1.129, 4.369 }, at = { 0, 1.277, -0.025 } },
		},
		SlimeBed4_Cushion = {
			{ mesh = 89543276974495, tex = "", size = { 5.32, 0.629, 3.89 }, at = { 0, 1.487, 0 } },
		},
		SlimeBed4_Goo = {
			{ mesh = 70518421993485, tex = "", size = { 5.806, 0.114, 4.376 }, at = { 0, 0.972, 0 } },
		},
		SlimeBed4_Iron = {
			{ mesh = 136179438564231, tex = "", size = { 5.491, 0.572, 4.061 }, at = { 0, 0.286, 0 } },
		},
		SlimeBed4_Steel = {
			{ mesh = 118497743601499, tex = "", size = { 5.72, 1.43, 4.29 }, at = { 0, 1.287, 0 } },
		},
		SlimeBed5_Cloud = {
			{ mesh = 122820904057847, tex = "", size = { 5.721, 1.23, 4.029 }, at = { -0.072, 1.416, -0.029 } },
		},
		SlimeBed5_Cushion = {
			{ mesh = 119495552770111, tex = "", size = { 3.764, 0.715, 2.576 }, at = { -0.099, 1.931, 0 } },
		},
		SlimeBed5_Gold = {
			{ mesh = 122650097560890, tex = "", size = { 2.443, 2.102, 2.203 }, at = { 0.008, 1.094, 0 } },
		},
		SlimeBed5_Marble = {
			{ mesh = 71305693952965, tex = "", size = { 2.174, 0.801, 2.067 }, at = { 0, 0.4, 0 } },
		},
		WarmLamp1_Glow = {
			{ mesh = 134140935941896, tex = "", size = { 0.372, 0.429, 0.322 }, at = { 1.43, 5.205, 0 } },
		},
		WarmLamp1_Iron = {
			{ mesh = 99555486199258, tex = "", size = { 0.686, 1.973, 0.594 }, at = { 1.43, 5.734, 0 } },
		},
		WarmLamp1_Rope = {
			{ mesh = 101618680957010, tex = "", size = { 0.069, 0.543, 0.069 }, at = { 1.43, 5.934, 0 } },
		},
		WarmLamp1_Wood = {
			{ mesh = 88798975166384, tex = "", size = { 2.728, 6.435, 2.288 }, at = { 0.22, 3.217, 0 } },
		},
		WarmLamp2_Glow = {
			{ mesh = 123517787078168, tex = "", size = { 0.372, 0.429, 0.322 }, at = { 1.287, 5.863, 0 } },
		},
		WarmLamp2_Paint = {
			{ mesh = 131832666699421, tex = "", size = { 3.386, 6.372, 2.285 }, at = { 0.492, 3.186, 0 } },
		},
		WarmLamp2_Trim = {
			{ mesh = 86445853460113, tex = "", size = { 3.403, 6.435, 2.339 }, at = { 0.472, 3.275, 0 } },
		},
		WarmLamp3_Glow = {
			{ mesh = 74172709445429, tex = "", size = { 0.572, 0.629, 0.057 }, at = { 0, 1.83, -1.035 } },
		},
		WarmLamp3_Iron = {
			{ mesh = 136293420710476, tex = "", size = { 2.288, 5.434, 2.288 }, at = { 0, 3.689, 0 } },
		},
		WarmLamp3_Stone = {
			{ mesh = 84835012294115, tex = "", size = { 2.288, 0.972, 2.288 }, at = { 0, 0.486, 0 } },
		},
		WarmLamp4_Brass = {
			{ mesh = 73948425062642, tex = "", size = { 2.059, 6.26, 2.748 }, at = { 0, 3.234, -0.471 } },
		},
		WarmLamp4_Copper = {
			{ mesh = 111085588714845, tex = "", size = { 0.147, 5.454, 0.366 }, at = { 0.252, 3.279, -0.143 } },
		},
		WarmLamp4_Glow = {
			{ mesh = 98782084814487, tex = "", size = { 0.561, 2.224, 0.517 }, at = { -0.12, 5.08, -0.796 } },
		},
		WarmLamp4_Goo = {
			{ mesh = 112592341618651, tex = "", size = { 0.944, 0.629, 0.034 }, at = { 0, 3.861, -0.529 } },
		},
		WarmLamp4_Steel = {
			{ mesh = 117852378581840, tex = "", size = { 2.288, 6.292, 2.176 }, at = { 0, 3.146, 0 } },
		},
		WarmLamp5_Glow = {
			{ mesh = 120879269009259, tex = "", size = { 0.858, 1.43, 0.743 }, at = { 0, 5.863, 0 } },
		},
		WarmLamp5_Gold = {
			{ mesh = 115260314696587, tex = "", size = { 2.431, 6.664, 2.312 }, at = { 0, 3.403, 0 } },
		},
		WarmLamp5_Marble = {
			{ mesh = 76101766804062, tex = "", size = { 2.288, 4.633, 2.176 }, at = { 0, 2.317, 0 } },
		},
		WaterTrough1_Rope = {
			{ mesh = 126194809108329, tex = "", size = { 4.782, 1.3, 1.78 }, at = { 0, 0.692, 0 } },
		},
		WaterTrough1_Water = {
			{ mesh = 104830980237922, tex = "", size = { 5.262, 0.444, 1.059 }, at = { 0, 0.743, 0 } },
		},
		WaterTrough1_Wood = {
			{ mesh = 82248582090908, tex = "", size = { 5.72, 1.344, 1.602 }, at = { 0, 0.672, 0 } },
		},
		WaterTrough2_Paint = {
			{ mesh = 84306207266870, tex = "", size = { 5.72, 1.716, 1.716 }, at = { 0, 0.858, 0 } },
		},
		WaterTrough2_Trim = {
			{ mesh = 88925151725664, tex = "", size = { 5.749, 1.716, 1.83 }, at = { 0, 0.858, 0 } },
		},
		WaterTrough2_Water = {
			{ mesh = 75295083360396, tex = "", size = { 5.32, 1.03, 1.201 }, at = { 0, 1.03, 0 } },
		},
		WaterTrough3_Iron = {
			{ mesh = 118175690371126, tex = "", size = { 3.604, 1.294, 1.899 }, at = { 0, 1.105, 0 } },
		},
		WaterTrough3_Stone = {
			{ mesh = 105562082616021, tex = "", size = { 5.72, 1.716, 1.716 }, at = { 0, 0.858, 0 } },
		},
		WaterTrough3_Water = {
			{ mesh = 97201455399905, tex = "", size = { 5.148, 0.801, 1.144 }, at = { 0, 0.858, 0 } },
		},
		WaterTrough4_Brass = {
			{ mesh = 84169524404256, tex = "", size = { 6.416, 0.858, 1.888 }, at = { 0.348, 1.287, 0 } },
		},
		WaterTrough4_Iron = {
			{ mesh = 85427527125917, tex = "", size = { 4.862, 0.415, 1.544 }, at = { 0, 0.207, 0 } },
		},
		WaterTrough4_Steel = {
			{ mesh = 82657397506758, tex = "", size = { 5.72, 1.258, 1.716 }, at = { 0, 1.03, 0 } },
		},
		WaterTrough4_Water = {
			{ mesh = 109983050516516, tex = "", size = { 5.434, 0.858, 1.144 }, at = { 0, 1.03, 0 } },
		},
		WaterTrough5_Gold = {
			{ mesh = 104142940594171, tex = "", size = { 6.412, 1.127, 1.888 }, at = { -0.203, 1.421, 0 } },
		},
		WaterTrough5_Marble = {
			{ mesh = 107684639682594, tex = "", size = { 5.72, 1.63, 1.716 }, at = { 0, 0.93, 0 } },
		},
		WaterTrough5_Water = {
			{ mesh = 122829123628944, tex = "", size = { 5.377, 0.858, 1.201 }, at = { 0, 1.001, 0 } },
		},
		EggShelf1_Egg = {
			{ mesh = 77630302929930, tex = "", size = { 5.665, 4.29, 0.544 }, at = { 0.027, 3.461, -0.057 } },
		},
		EggShelf1_Egg2 = {
			{ mesh = 138111089632663, tex = "", size = { 5.665, 4.29, 0.544 }, at = { 0.027, 3.461, -0.057 } },
		},
		EggShelf1_Rope = {
			{ mesh = 80053327245248, tex = "", size = { 8.494, 2.116, 0.043 }, at = { 0, 3.861, -0.729 } },
		},
		EggShelf1_Straw = {
			{ mesh = 136755903385172, tex = "", size = { 5.743, 3.718, 0.626 }, at = { 0.031, 3.132, -0.057 } },
		},
		EggShelf1_Wood = {
			{ mesh = 91381583320033, tex = "", size = { 8.866, 6.321, 1.602 }, at = { 0, 3.16, 0 } },
		},
		EggShelf2_Egg = {
			{ mesh = 77630302929930, tex = "", size = { 5.665, 4.29, 0.544 }, at = { 0.027, 3.461, -0.057 } },
		},
		EggShelf2_Egg2 = {
			{ mesh = 138111089632663, tex = "", size = { 5.665, 4.29, 0.544 }, at = { 0.027, 3.461, -0.057 } },
		},
		EggShelf2_Paint = {
			{ mesh = 108739419872416, tex = "", size = { 8.58, 6.292, 1.43 }, at = { 0, 3.146, 0 } },
		},
		EggShelf2_Straw = {
			{ mesh = 136755903385172, tex = "", size = { 5.743, 3.718, 0.626 }, at = { 0.031, 3.132, -0.057 } },
		},
		EggShelf2_Trim = {
			{ mesh = 113762446607377, tex = "", size = { 8.866, 6.364, 1.659 }, at = { 0, 3.182, 0 } },
		},
		EggShelf3_Egg = {
			{ mesh = 77630302929930, tex = "", size = { 5.665, 4.29, 0.544 }, at = { 0.027, 3.461, -0.057 } },
		},
		EggShelf3_Egg2 = {
			{ mesh = 138111089632663, tex = "", size = { 5.665, 4.29, 0.544 }, at = { 0.027, 3.461, -0.057 } },
		},
		EggShelf3_Iron = {
			{ mesh = 92831777514869, tex = "", size = { 8.637, 4.622, 1.119 }, at = { 0, 2.508, -0.187 } },
		},
		EggShelf3_Stone = {
			{ mesh = 96508457495828, tex = "", size = { 8.58, 6.349, 1.602 }, at = { 0, 3.175, 0 } },
		},
		EggShelf3_Straw = {
			{ mesh = 136755903385172, tex = "", size = { 5.743, 3.718, 0.626 }, at = { 0.031, 3.132, -0.057 } },
		},
		EggShelf4_Brass = {
			{ mesh = 133997270719943, tex = "", size = { 8.397, 5.257, 0.063 }, at = { -0.005, 3.146, -0.758 } },
		},
		EggShelf4_Egg = {
			{ mesh = 77630302929930, tex = "", size = { 5.665, 4.29, 0.544 }, at = { 0.027, 3.461, -0.057 } },
		},
		EggShelf4_Egg2 = {
			{ mesh = 138111089632663, tex = "", size = { 5.665, 4.29, 0.544 }, at = { 0.027, 3.461, -0.057 } },
		},
		EggShelf4_Goo = {
			{ mesh = 125286030512069, tex = "", size = { 7.436, 3.618, 0.114 }, at = { 0, 2.86, -0.429 } },
		},
		EggShelf4_Iron = {
			{ mesh = 92642263645190, tex = "", size = { 8.294, 6.006, 0.072 }, at = { 0, 3.146, 0.658 } },
		},
		EggShelf4_Steel = {
			{ mesh = 118720662034369, tex = "", size = { 8.58, 6.321, 1.487 }, at = { 0, 3.16, 0 } },
		},
		EggShelf4_Straw = {
			{ mesh = 136755903385172, tex = "", size = { 5.743, 3.718, 0.626 }, at = { 0.031, 3.132, -0.057 } },
		},
		EggShelf5_Egg = {
			{ mesh = 77630302929930, tex = "", size = { 5.665, 4.29, 0.544 }, at = { 0.027, 3.461, -0.057 } },
		},
		EggShelf5_Egg2 = {
			{ mesh = 138111089632663, tex = "", size = { 5.665, 4.29, 0.544 }, at = { 0.027, 3.461, -0.057 } },
		},
		EggShelf5_Glass = {
			{ mesh = 126942858774604, tex = "", size = { 7.951, 4.976, 0.023 }, at = { 0, 3.146, -0.738 } },
		},
		EggShelf5_Gold = {
			{ mesh = 125185129805650, tex = "", size = { 8.828, 6.02, 0.882 }, at = { 0, 3.539, -0.334 } },
		},
		EggShelf5_Marble = {
			{ mesh = 136635129926522, tex = "", size = { 8.58, 6.292, 1.487 }, at = { 0, 3.146, 0 } },
		},
		EggShelf5_Straw = {
			{ mesh = 136755903385172, tex = "", size = { 5.743, 3.718, 0.626 }, at = { 0.031, 3.132, -0.057 } },
		},
		NurseryBed1_Egg = {
			{ mesh = 95516169755684, tex = "", size = { 1.49, 0.744, 0.544 }, at = { 0.027, 1.23, 0 } },
		},
		NurseryBed1_Rope = {
			{ mesh = 109059310404415, tex = "", size = { 4.576, 1.43, 4.352 }, at = { 0, 0.715, 0 } },
		},
		NurseryBed1_Straw = {
			{ mesh = 84136566265988, tex = "", size = { 3.89, 1.144, 3.699 }, at = { 0, 0.858, 0 } },
		},
		NurseryBed2_Cushion = {
			{ mesh = 133709489521410, tex = "", size = { 4.004, 1.058, 4.004 }, at = { 0, 0.958, 0 } },
		},
		NurseryBed2_Egg = {
			{ mesh = 138316536952271, tex = "", size = { 1.49, 0.744, 0.544 }, at = { 0.027, 1.287, 0 } },
		},
		NurseryBed2_Paint = {
			{ mesh = 109058715577377, tex = "", size = { 4.576, 1.316, 4.576 }, at = { 0, 0.772, 0 } },
		},
		NurseryBed2_Trim = {
			{ mesh = 87845453400353, tex = "", size = { 4.519, 1.602, 4.519 }, at = { 0, 0.744, 0 } },
		},
		NurseryBed3_Egg = {
			{ mesh = 135094105436074, tex = "", size = { 1.49, 0.744, 0.544 }, at = { 0.027, 1.173, 0 } },
		},
		NurseryBed3_Stone = {
			{ mesh = 80100687467953, tex = "", size = { 4.69, 1.301, 4.69 }, at = { 0, 0.651, 0 } },
		},
		NurseryBed3_Straw = {
			{ mesh = 123609821714743, tex = "", size = { 3.775, 1.001, 3.59 }, at = { 0, 0.644, 0 } },
		},
		NurseryBed4_Brass = {
			{ mesh = 92728100173758, tex = "", size = { 4.543, 0.551, 4.347 }, at = { 0, 1.497, 0 } },
		},
		NurseryBed4_Egg = {
			{ mesh = 96854508184319, tex = "", size = { 1.49, 0.744, 0.544 }, at = { 0.027, 1.301, 0 } },
		},
		NurseryBed4_Goo = {
			{ mesh = 102467018346694, tex = "", size = { 2.688, 0.472, 2.688 }, at = { 0, 0.694, 0 } },
		},
		NurseryBed4_Iron = {
			{ mesh = 76690889149721, tex = "", size = { 2.346, 0.8, 2.346 }, at = { 0, 0.372, 0 } },
		},
		NurseryBed4_Steel = {
			{ mesh = 84873994163014, tex = "", size = { 4.462, 1.087, 4.462 }, at = { 0, 1.115, 0 } },
		},
		NurseryBed5_Cushion = {
			{ mesh = 110044574882100, tex = "", size = { 3.432, 0.715, 3.432 }, at = { 0, 1.215, 0 } },
		},
		NurseryBed5_Egg = {
			{ mesh = 132104892279651, tex = "", size = { 1.438, 0.669, 0.49 }, at = { 0.025, 1.364, 0 } },
		},
		NurseryBed5_Gold = {
			{ mesh = 127446242762947, tex = "", size = { 4.29, 1.716, 4.29 }, at = { 0, 0.858, 0 } },
		},
		NurseryBed5_Marble = {
			{ mesh = 119896262787217, tex = "", size = { 4.462, 1.087, 4.462 }, at = { 0, 1.058, 0 } },
		},
		BroodShelter1_Rope = {
			{ mesh = 127532531355383, tex = "", size = { 9.141, 3.819, 7.425 }, at = { 0, 8.579, 0 } },
		},
		BroodShelter1_Straw = {
			{ mesh = 101877772511339, tex = "", size = { 10.868, 3.661, 9.266 }, at = { 0, 8.694, 0 } },
		},
		BroodShelter1_Wood = {
			{ mesh = 108220704804183, tex = "", size = { 9.724, 9.531, 8.126 }, at = { 0, 4.764, 0 } },
		},
		BroodShelter2_Paint = {
			{ mesh = 98526092705007, tex = "", size = { 9.724, 7.35, 7.493 }, at = { 0, 3.675, 0 } },
		},
		BroodShelter2_Shingle = {
			{ mesh = 137604147442408, tex = "", size = { 10.01, 3.037, 8.58 }, at = { 0, 8.383, 0 } },
		},
		BroodShelter2_Trim = {
			{ mesh = 72107027426301, tex = "", size = { 10.41, 9.804, 7.55 }, at = { 0, 5.474, 0 } },
		},
		BroodShelter3_Iron = {
			{ mesh = 88684742268737, tex = "", size = { 9.724, 4.26, 8.008 }, at = { 0, 4.919, 0 } },
		},
		BroodShelter3_Stone = {
			{ mesh = 80142946000973, tex = "", size = { 10.296, 10.311, 8.294 }, at = { 0, 5.156, 0 } },
		},
		BroodShelter3_Tiles = {
			{ mesh = 127843878761692, tex = "", size = { 10.01, 3.037, 8.58 }, at = { 0, 8.383, 0 } },
		},
		BroodShelter3_Wood = {
			{ mesh = 127607708156725, tex = "", size = { 9.724, 0.572, 7.436 }, at = { 0, 6.978, 0 } },
		},
		BroodShelter4_Brass = {
			{ mesh = 78497598164586, tex = "", size = { 10.643, 10.096, 7.686 }, at = { 0, 5.334, 0 } },
		},
		BroodShelter4_Glass = {
			{ mesh = 88558932815327, tex = "", size = { 9.381, 3.06, 8.58 }, at = { 0, 8.623, 0 } },
		},
		BroodShelter4_Glow = {
			{ mesh = 111905343626478, tex = "", size = { 9.152, 0.086, 0.172 }, at = { 0, 9.581, 0 } },
		},
		BroodShelter4_Iron = {
			{ mesh = 85236865862701, tex = "", size = { 9.552, 0.286, 7.836 }, at = { 0, 0.143, 0 } },
		},
		BroodShelter4_Steel = {
			{ mesh = 103462023378147, tex = "", size = { 10.01, 10.039, 8.677 }, at = { 0, 5.019, 0 } },
		},
		BroodShelter5_Glass = {
			{ mesh = 88825970440215, tex = "", size = { 10.01, 3.06, 8.58 }, at = { 0, 8.509, 0 } },
		},
		BroodShelter5_Gold = {
			{ mesh = 82432417807156, tex = "", size = { 10.791, 9.81, 8.815 }, at = { 0, 5.534, 0.011 } },
		},
		BroodShelter5_Marble = {
			{ mesh = 80986139021949, tex = "", size = { 10.296, 7.436, 8.58 }, at = { 0, 3.718, 0 } },
		},
		Incubator1_Brass = {
			{ mesh = 103511758898569, tex = "", size = { 1.745, 4.29, 1.702 }, at = { 0.043, 3.289, -0.393 } },
		},
		Incubator1_Glass = {
			{ mesh = 104824796597478, tex = "", size = { 2.322, 1.602, 1.75 }, at = { 0, 3.661, 0 } },
		},
		Incubator1_Glow = {
			{ mesh = 116346975378261, tex = "", size = { 1.459, 4.133, 1.416 }, at = { 0.086, 3.31, -0.579 } },
		},
		Incubator1_Rope = {
			{ mesh = 92279155288640, tex = "", size = { 0.245, 4.794, 1.569 }, at = { 0.787, 2.678, 1.04 } },
		},
		Incubator1_Straw = {
			{ mesh = 129136541690702, tex = "", size = { 1.859, 0.186, 1.768 }, at = { 0, 2.781, 0 } },
		},
		Incubator1_Wood = {
			{ mesh = 103678234361133, tex = "", size = { 3.032, 5.034, 2.46 }, at = { 0, 2.517, 0 } },
		},
		Incubator2_Brass = {
			{ mesh = 76984086805541, tex = "", size = { 0.915, 2.35, 3.232 }, at = { -0.372, 1.461, 0.129 } },
		},
		Incubator2_Cushion = {
			{ mesh = 116879078159231, tex = "", size = { 1.716, 0.114, 1.632 }, at = { 0, 2.746, 0 } },
		},
		Incubator2_Glass = {
			{ mesh = 125959492810726, tex = "", size = { 2.059, 1.83, 1.958 }, at = { 0, 3.661, 0 } },
		},
		Incubator2_Glow = {
			{ mesh = 128679594750006, tex = "", size = { 1.459, 0.486, 0.057 }, at = { 0.086, 1.487, -1.516 } },
		},
		Incubator2_Paint = {
			{ mesh = 94660457728262, tex = "", size = { 2.86, 2.402, 2.86 }, at = { 0, 1.487, 0 } },
		},
		Incubator2_Trim = {
			{ mesh = 129567782713076, tex = "", size = { 3.032, 5.463, 3.032 }, at = { 0, 2.703, 0 } },
		},
		Incubator3_Copper = {
			{ mesh = 120959698911515, tex = "", size = { 2.86, 4.29, 2.86 }, at = { 0, 2.431, 0 } },
		},
		Incubator3_Glass = {
			{ mesh = 123286040799336, tex = "", size = { 2.059, 1.544, 1.958 }, at = { 0, 3.518, 0 } },
		},
		Incubator3_Glow = {
			{ mesh = 123968572245555, tex = "", size = { 1.459, 0.486, 0.057 }, at = { 0.086, 1.487, -1.544 } },
		},
		Incubator3_Iron = {
			{ mesh = 101134209681024, tex = "", size = { 3.152, 5.434, 3.06 }, at = { 0, 2.717, 0 } },
		},
		Incubator3_Straw = {
			{ mesh = 71742646418786, tex = "", size = { 1.716, 0.114, 1.632 }, at = { 0, 2.746, 0 } },
		},
		Incubator4_Brass = {
			{ mesh = 131777824000823, tex = "", size = { 1.087, 2.488, 2.033 }, at = { 0, 3.16, -0.499 } },
		},
		Incubator4_Cushion = {
			{ mesh = 116879078159231, tex = "", size = { 1.716, 0.114, 1.632 }, at = { 0, 2.746, 0 } },
		},
		Incubator4_Glass = {
			{ mesh = 83900690966680, tex = "", size = { 2.059, 1.687, 1.958 }, at = { 0, 3.589, 0 } },
		},
		Incubator4_Glow = {
			{ mesh = 95191395325717, tex = "", size = { 0.715, 4.681, 1.625 }, at = { 0, 3.194, -0.738 } },
		},
		Incubator4_Goo = {
			{ mesh = 92935231459202, tex = "", size = { 1.946, 3.49, 2.44 }, at = { 0.372, 2.918, -0.262 } },
		},
		Incubator4_Iron = {
			{ mesh = 94119648453033, tex = "", size = { 2.854, 4.404, 3.318 }, at = { 0, 2.202, 0.2 } },
		},
		Incubator4_Steel = {
			{ mesh = 130659313154665, tex = "", size = { 2.748, 5.148, 2.748 }, at = { 0, 2.86, 0 } },
		},
		Incubator5_Cushion = {
			{ mesh = 116879078159231, tex = "", size = { 1.716, 0.114, 1.632 }, at = { 0, 2.746, 0 } },
		},
		Incubator5_Glass = {
			{ mesh = 103994771240443, tex = "", size = { 2.059, 1.888, 1.958 }, at = { 0, 3.689, 0 } },
		},
		Incubator5_Glow = {
			{ mesh = 101175490988281, tex = "", size = { 1.459, 0.486, 0.057 }, at = { 0.086, 1.487, -1.487 } },
		},
		Incubator5_Gold = {
			{ mesh = 126344790232049, tex = "", size = { 3.032, 5.491, 3.217 }, at = { 0, 2.746, 0.136 } },
		},
		Incubator5_Marble = {
			{ mesh = 132010110749592, tex = "", size = { 2.86, 2.402, 2.72 }, at = { 0, 1.487, 0 } },
		},
	},
	-- how long a stage waits for the meshes before it leaves a library prop out (seconds)
	WaitSeconds = 15,
	-- the glass in the opened pane of each of the owner's windows (his notes, 2026-11-19: "có thể nhìn xuyên qua các ô
	-- kính, không cần giữ tông màu vàng nữa ... từ bên ngoài hay bên trong"): wherever one of them is placed its
	-- <name>_Glass (ConfigMeshyKit) lies in the opening, clear where the wall behind is opened (Architecture), dark where
	-- nothing can be seen through (a solid wall behind)
	WindowGlass = {
		Windows = {
			Window_Log = true,
			Window_Green = true,
			Window_StoneArch = true,
			Window_Iron = true,
			Window_Marble = true,
			Window_Square = true, -- (and the two plain ones in the era's timber: tools/blender/window_framed.py)
			Window_Round = true,
			-- (his five remade by us in timber, stone, iron, rope and gold: the same file)
			Window_Lashed = true,
			Window_Painted = true,
			Window_Arch = true,
			Window_Riveted = true,
			Window_Palace = true,
		},
		Clear = { Colour = { 200, 228, 245 }, Transparency = 0.5, Reflectance = 0.3 },
		Blind = { Colour = { 60, 80, 100 }, Transparency = 0.15, Reflectance = 0.4 },
	},
}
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

-- The Slime Dungeon (the owner, 2026-11-04): a private arena where the team fights monsters that come in waves; each wave
-- a set number of them, stronger from wave to wave and from dungeon level to dungeon level. The numbers are the original's
-- (docs/reference/02-battle.md §5 waves, §6 level ladder, §7 roster, §13 loot); the rules are shared/Dungeon.
Config.Dungeon = if script then require(script.Parent.ConfigDungeon) else require("./ConfigDungeon")
-- The monsters' specials (Config.Dungeon.Skills) join the skills Combat looks up, by their key.
for key, skill in Config.Dungeon.Skills do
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
		"charm-wood",
		"sword-iron",
		"helm-iron",
		"charm-iron",
		"sword-core",
		"helm-core",
		"charm-core",
		"sword-bramble",
		"helm-bramble",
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
			name = "Wooden Helm",
			slot = "head",
			tier = "wood",
			stats = { defence = 1 },
			icon = "rbxassetid://109171481258060",
		},
		["charm-wood"] = {
			name = "Twig Charm",
			slot = "tail",
			tier = "wood",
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
			stats = { defence = 2, hp = 10 },
			icon = "rbxassetid://115651104665931",
		},
		["charm-iron"] = {
			name = "Iron Charm",
			slot = "tail",
			tier = "iron",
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
			name = "Core Helm",
			slot = "head",
			tier = "core",
			stats = { defence = 3, hp = 30 },
			icon = "rbxassetid://76647945648082",
		},
		["charm-core"] = {
			name = "Core Charm",
			slot = "tail",
			tier = "core",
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
		["helm-bramble"] = {
			name = "Bramble Crown",
			slot = "head",
			tier = "bramble",
			stats = { attack = 2, defence = 4, hp = 40 },
			icon = "rbxassetid://93917438503786",
		},
		["charm-bramble"] = {
			name = "Bramble Charm",
			slot = "tail",
			tier = "bramble",
			stats = { defence = 2, speed = 3, hp = 30 },
			icon = "rbxassetid://131165304696818",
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

for family, pair in Config.Smithy.Pairs :: { [string]: any } do
	for _, tier in Config.Smithy.TierOrder do
		local id = family .. "-" .. tier
		-- (helm and charm stop at Mythic: they have no Legendary piece)
		if (Config.Smithy.Gear :: any)[id] then
			local cost = (Config.Smithy.Cost :: any)[tier]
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
	end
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
}
local FishOrder = { "fish", "blueFish", "trout", "salmon", "pufferfish", "goldenCarp" }
local VegOrder = { "carrot", "cabbage", "tomato", "corn", "pumpkin", "starfruit" }
local FoodRaw: { [string]: number } = {}
local FoodRawOrder: { string } = {}
for _, list in { FishOrder, VegOrder } do
	for _, id in list do
		FoodRaw[id] = (FoodKinds :: any)[id].fullness
		table.insert(FoodRawOrder, id)
	end
end

Config.Food = {
	Kinds = FoodKinds,
	FishOrder = FishOrder,
	VegOrder = VegOrder,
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
	},
	DishOrder = {
		"grilledFish",
		"veggieStew",
		"blueFishSkewer",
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
		"salmonPumpkinBisque",
		"goldenCarpFeast",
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
	-- (training 90 -> 180, the owner 2026-11-16: stats rose too fast; half the speed)
	CycleSeconds = { fishing = 60, garden = 240, kitchen = 120, training = 180 },
	CycleLevelFactor = 0.99,
	FishingYield = 1,
	SpeedBonusPerSpd = 0.05,
	SpeedBonusMax = 3,
	GardenPlotCount = 20,
	GardenMaxPlotCount = 60,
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
	-- bought pass is confirmed the same way before it is granted.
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
	-- The gold [VIP] chat tag and the small VIP badge (the Player attribute Vip, client/VipTag).
	VipTag = { Text = "[VIP]", Colour = "FFC83D" },
	Products = {
		-- ===== game passes =====
		{ key = "vip", name = "VIP", icon = "vip", price = 249, kind = "pass", id = 0, vip = true },
		{
			key = "luck2",
			name = "Lucky Clover",
			label = "Luck x2",
			icon = "potion_luck",
			price = 19,
			kind = "pass",
			id = 0,
			luck = 2,
		},
		{
			key = "luck4",
			name = "Lucky Horseshoe",
			label = "Luck x4",
			icon = "potion_luck",
			price = 59,
			kind = "pass",
			id = 0,
			luck = 4,
		},
		{
			key = "luck8",
			name = "Lucky Star",
			label = "Luck x8",
			icon = "potion_luck",
			price = 159,
			kind = "pass",
			id = 0,
			luck = 8,
		},
		{ key = "team5", name = "Extra Team", icon = "team_slot", price = 99, kind = "pass", id = 0, teams = 1 },
		{
			key = "team6",
			name = "Extra Team Plus",
			icon = "team_slot",
			price = 149,
			kind = "pass",
			id = 0,
			teams = 1,
			requires = "team5",
		},
		{ key = "ranch", name = "Bigger Ranch", icon = "ranch_slot", price = 79, kind = "pass", id = 0, slots = 50 },
		-- ===== developer products =====
		{
			key = "goldPouch",
			name = "Pouch of Gold",
			icon = "gold_pouch",
			price = 29,
			kind = "product",
			id = 0,
			gold = 2,
		},
		{ key = "goldSack", name = "Sack of Gold", icon = "gold_sack", price = 89, kind = "product", id = 0, gold = 7 },
		{
			key = "goldChest",
			name = "Chest of Gold",
			icon = "gold_chest",
			price = 199,
			kind = "product",
			id = 0,
			gold = 18,
		},
		{
			key = "goldVault",
			name = "Vault of Gold",
			icon = "gold_vault",
			price = 499,
			kind = "product",
			id = 0,
			gold = 50,
		},
		{ key = "spin1", name = "Lucky Spin", icon = "spin", price = 25, kind = "product", id = 0, spins = 1 },
		{ key = "spin5", name = "Spin Bundle", icon = "spin", price = 99, kind = "product", id = 0, spins = 5 },
		{ key = "spin12", name = "Spin Crate", icon = "spin", price = 199, kind = "product", id = 0, spins = 12 },
		{
			key = "luckPotion",
			name = "Luck Potion",
			icon = "potion_luck",
			price = 29,
			kind = "product",
			id = 0,
			potion = "luck",
			minutes = 30,
		},
		{
			key = "goldPotion",
			name = "Gold Potion",
			icon = "potion_gold",
			price = 29,
			kind = "product",
			id = 0,
			potion = "gold",
			minutes = 30,
		},
		{
			key = "hatchPotion",
			name = "Hatch Potion",
			icon = "potion_hatch",
			price = 19,
			kind = "product",
			id = 0,
			potion = "hatch",
			minutes = 30,
		},
		{
			key = "energyDrink",
			name = "Energy Drink",
			icon = "energy_drink",
			price = 19,
			kind = "product",
			id = 0,
			effect = "energy",
		},
		{
			key = "hatchAll",
			name = "Hatch All Now",
			icon = "hatch_now",
			price = 19,
			kind = "product",
			id = 0,
			effect = "hatchAll",
		},
		{
			key = "questReroll",
			name = "Quest Reroll",
			icon = "quest_reroll",
			price = 9,
			kind = "product",
			id = 0,
			effect = "reroll",
		},
		{
			key = "streakSaver",
			name = "Streak Saver",
			icon = "streak_saver",
			price = 19,
			kind = "product",
			id = 0,
			effect = "saver",
		},
		{
			key = "starterPack",
			name = "Starter Pack",
			icon = "starter_pack",
			price = 49,
			kind = "product",
			id = 0,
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
	SchemaVersion = 17,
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
		-- the dummy: its pieces within this far of the post (flat) and this far above its foot rock with it
		DummyRadius = 3,
		DummyFootClear = 0.5,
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
		{ coins = 1.5, spins = 2 },
		{ coins = 2, items = { material("monster_core", 1) } },
		{ coins = 3, luck = 60, spins = 3, items = { material("monster_core", 2) } },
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
		items = { material("monster_core", 2), material("boss_essence", 1) },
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
		{ minutes = 60, coins = 1.5, spins = 1 },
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
		{ id = "coinsSmall", name = "Coins", weight = 26, reward = { coins = 0.5 } },
		{ id = "coinsBig", name = "Big Coins", weight = 14, reward = { coins = 1.5 } },
		{ id = "food", name = "Food Basket", weight = 14, reward = { items = FoodBasket } },
		{ id = "luck", name = "Luck Potion", weight = 12, reward = { luck = 20 } },
		{ id = "ore", name = "Iron Ore", weight = 10, reward = { items = { material("ore", 5) } } },
		{ id = "fragment", name = "Core Fragments", weight = 9, reward = { items = { material("rare_part", 3) } } },
		{ id = "spin", name = "Free Spin", weight = 7, reward = { spins = 1 } },
		{ id = "core", name = "Monster Core", weight = 5, reward = { items = { material("monster_core", 1) } } },
		{
			id = "jackpot",
			name = "JACKPOT",
			weight = 3,
			reward = { coins = 5, luck = 60, items = { material("boss_essence", 1) } },
		},
	} :: { WheelSlice },
}

-- ===== The Index pays for finding (shared/Hatching, server/Rewards, client toast) =====
-- The first time a kind of slime is hatched on a farm it pays coins once, by how hard it is to find: a plain colour, a Dual,
-- a Material, a Secret. A camp-1 fight pays about 800 and a plain slime sells for 100 (Economy.SellBase), so a plain find is
-- a small thank-you and a Secret is a prize. Paid straight into the purse like a sale: the vault's ceiling does not hold it.
-- Kinds found before this paid nothing (they were never asked to).
Config.Index = {
	DiscoverCoins = { plain = 100, dual = 400, material = 800, secret = 2000 },
}

-- ===== The screen kit (src/client/Ui*.luau): the owner's art, palette, fonts and sizes =====
-- Every image is the owner's own art from reference/goo-lineage-web/assets, trimmed to its bounds only and uploaded
-- (art-pipeline). An id of 0 is a picture that does not exist yet: the client logs it once and shows a stand-in.
Config.Ui = if script then require(script.Parent.ConfigUi) else require("./ConfigUi")

-- Asynchronous Arena: a broad beginner ladder, with a small summit for established teams.
Config.Arena = if script then require(script.Parent.ConfigArena) else require("./ConfigArena")

return Config
