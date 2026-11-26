--!strict
-- Each class learns Common, Uncommon, Epic and Mythic skills as its weapon tier rises.
return {
	Families = {
		sword = "warrior",
		shield = "guardian",
		bow = "ranger",
		focus = "mage",
		staff = "healer",
		kit = "alchemist",
	},
	Tiers = { wood = 1, iron = 2, core = 3, bramble = 4, legend = 5 },
	-- Team sheet: row offsets are measured away from the monsters' side at fight entry.
	Rows = {
		Order = { "front", "middle", "back" },
		Depth = 5,
		Brawler = "front",
		Default = {
			guardian = "front",
			warrior = "front",
			ranger = "middle",
			mage = "middle",
			healer = "back",
			alchemist = "back",
		},
	},
	Tactics = { Order = { "balanced", "focus", "protect" }, protect = { danger = 1.5 } },
	Kinds = {
		-- (`taken`: the Guardian always takes that share less, behind its shield; its Taunt raises it while it lasts)
		-- (the ranged reaches are 1.5 times the first ones, the owner, 2026-11-13: 16, 16, 15, 14)
		guardian = {
			beat = 1.1,
			factor = 0.8,
			magic = false,
			reach = 6,
			pull = 3,
			skills = { "taunt", "shield_bash", "shield_wall", "bulwark" },
			taken = 0.2,
		},
		warrior = {
			beat = 1,
			factor = 1.05,
			magic = false,
			reach = 6,
			pull = 1,
			skills = { "dash_strike", "area_slash", "breaker_strike", "whirlwind" },
		},
		ranger = {
			beat = 1,
			factor = 1.05,
			magic = false,
			reach = 24,
			pull = 1,
			skills = { "piercing_shot", "arrow_volley", "snare_arrow", "arrow_rain" },
		},
		mage = {
			beat = 1,
			factor = 0.9,
			magic = true,
			reach = 24,
			pull = 1,
			skills = { "arcane_barrage", "frost_burst", "arcane_lance", "meteor" },
		},
		healer = {
			beat = 1.15,
			factor = 0.65,
			magic = true,
			reach = 22.5,
			pull = 1,
			skills = { "mend", "healing_ring", "ward", "sanctuary" },
		},
		alchemist = {
			beat = 1,
			factor = 0.9,
			magic = true,
			reach = 21,
			pull = 1,
			skills = { "acid_rain", "squad_tonic", "cursed_flask", "catalyst_cloud" },
		},
	},
	-- An attack skill weighs this many of its class's plain blows, by the weapon's tier (the owner, 2026-11-13: Common
	-- 1.1, Uncommon 1.2, ...), on every foe it strikes, so a better weapon's skill counts at every level; its own effect
	-- (the dash, the armour it ignores or melts) comes on top. A single-target skill strikes its target only (Piercing
	-- Shot: every foe on its arrow's flight); an area skill every foe within its `radius` of the target (a quick fight with
	-- no places, the tools' and tests': `cap` foes).
	SkillPower = { 1.1, 1.2, 1.3, 1.4, 1.5 },
	-- 'every' keeps the shared skill catalogue compatible with its older consumers; classes use seconds instead.
	Skills = {
		taunt = {
			name = "Taunt",
			kind = "single",
			every = 1,
			cooldown = 8,
			range = 18,
			count = 3,
			seconds = 4,
			taken = 0.35,
			minimum = 2,
		},
		dash_strike = {
			name = "Dash Strike",
			kind = "single",
			every = 1,
			cooldown = 6,
			minStuds = 7,
			maxStuds = 18,
			seconds = 0.2,
		},
		-- (its arrow flies `length` studs from the bow, through its target, and strikes every foe within `width` of its
		-- flight: the owner, 2026-11-13)
		piercing_shot = {
			name = "Piercing Shot",
			kind = "single",
			every = 1,
			cooldown = 6,
			ignore = 0.25,
			length = 36,
			width = 2.5,
		},
		arcane_barrage = { name = "Arcane Barrage", kind = "splash", every = 1, cooldown = 6, radius = 7, cap = 3 },
		-- (a heal, not an attack: `factor` heals, SkillPower leaves it alone)
		mend = { name = "Mend", kind = "single", every = 1, cooldown = 8, factor = 4, threshold = 0.6, range = 22.5 },
		acid_rain = {
			name = "Acid Rain",
			kind = "splash",
			every = 1,
			cooldown = 8,
			radius = 8,
			cap = 3,
			melt = 0.2,
			seconds = 4,
		},
		-- Uncommon skills; a weapon's tier unlocks them alongside its Common skill.
		shield_bash = { name = "Shield Bash", kind = "single", every = 1, cooldown = 11, power = 1.2, stun = 0.5 },
		area_slash = {
			name = "Area Slash",
			kind = "splash",
			every = 1,
			cooldown = 8,
			radius = 7,
			cap = 3,
			power = 0.85,
			minimum = 2,
		},
		arrow_volley = {
			name = "Arrow Volley",
			kind = "splash",
			every = 1,
			cooldown = 12,
			radius = 9,
			cap = 5,
			power = 0.7,
			minimum = 2,
		},
		frost_burst = {
			name = "Frost Burst",
			kind = "splash",
			every = 1,
			cooldown = 13,
			radius = 8,
			cap = 4,
			power = 0.7,
			minimum = 2,
			slow = 0.25,
			seconds = 2.5,
		},
		healing_ring = {
			name = "Healing Ring",
			kind = "heal",
			every = 1,
			cooldown = 16,
			factor = 0.7,
			count = 4,
			radius = 11,
			range = 22.5,
			minimum = 2,
		},
		squad_tonic = {
			name = "Squad Tonic",
			kind = "team",
			every = 1,
			cooldown = 18,
			dealt = 0.2,
			seconds = 4,
			minimum = 2,
		},
		-- Epic skills: one effect or one focused strike, independently cooled down.
		shield_wall = {
			name = "Shield Wall",
			kind = "team",
			every = 1,
			cooldown = 17,
			count = 2,
			range = 16,
			taken = 0.15,
			seconds = 3.5,
			minimum = 2,
			soloMinimum = 1,
		},
		breaker_strike = {
			name = "Breaker Strike",
			kind = "single",
			every = 1,
			cooldown = 12,
			power = 1.1,
			ignore = 0.2,
		},
		snare_arrow = {
			name = "Snare Arrow",
			kind = "single",
			every = 1,
			cooldown = 13,
			power = 0.7,
			slow = 0.25,
			seconds = 2.5,
			bossSeconds = 1.5,
		},
		arcane_lance = { name = "Arcane Lance", kind = "single", every = 1, cooldown = 12, power = 1.3, barrier = 1.35 },
		ward = {
			name = "Ward",
			kind = "team",
			every = 1,
			cooldown = 14,
			factor = 2.5,
			share = 0.2,
			seconds = 5,
			range = 15,
			below = 0.8,
		},
		cursed_flask = { name = "Cursed Flask", kind = "single", every = 1, cooldown = 12, curse = 0.35, seconds = 5 },
		-- Fourth skills are ready twelve seconds after entry, then cool down independently from the other skills.
		bulwark = {
			name = "Bulwark",
			kind = "team",
			ultimate = true,
			first = 12,
			cooldown = 24,
			every = 1,
			taken = 0.18,
			steady = 0.25,
			seconds = 4,
			minimum = 2,
			soloMinimum = 1,
			status = "bulwarked",
		},
		whirlwind = {
			name = "Whirlwind",
			kind = "splash",
			ultimate = true,
			first = 12,
			cooldown = 24,
			every = 1,
			windup = 0.8,
			radius = 9,
			cap = 4,
			power = 1.15,
			minimum = 2,
		},
		arrow_rain = {
			name = "Arrow Rain",
			kind = "splash",
			ultimate = true,
			first = 12,
			cooldown = 24,
			every = 1,
			windup = 1.2,
			radius = 9,
			cap = 5,
			power = 1,
			minimum = 2,
			group = true,
		},
		meteor = {
			name = "Meteor",
			kind = "splash",
			ultimate = true,
			first = 12,
			cooldown = 24,
			every = 1,
			windup = 1.5,
			radius = 9,
			cap = 4,
			power = 1.25,
			minimum = 2,
			group = true,
		},
		sanctuary = {
			name = "Sanctuary",
			kind = "heal",
			ultimate = true,
			first = 12,
			cooldown = 24,
			every = 1,
			factor = 1.1,
			count = 4,
			range = 22.5,
			steady = 0.25,
			seconds = 3,
			minimum = 2,
			below = 0.6,
			dire = 0.35,
			status = "sanctified",
		},
		catalyst_cloud = {
			name = "Catalyst Cloud",
			kind = "splash",
			ultimate = true,
			first = 12,
			cooldown = 24,
			every = 1,
			radius = 10,
			cap = 4,
			power = 0.8,
			minimum = 2,
			melt = 0.25,
			seconds = 4,
			group = true,
		},
	},
	-- Magic bypasses part of armour. A heal of factor 1 gives back what the healer's own blow would take off a slime as
	-- strong as itself (Combat.healAmount).
	MagicDefence = 0.65,
	PlainHeal = 0.9,
	HealThreshold = 0.9,
	-- In the Arena heals weaken as a fight drags on (docs/WEAPONS.md §7): { seconds, share }, straight between the points.
	HealFade = { { 30, 1 }, { 45, 0.8 }, { 60, 0.6 }, { 75, 0.4 } },
	-- Stagger the first signatures rather than opening the fight with all six at once.
	OpeningShare = 0.5,
	UltimateGap = 1.5,
	StunWindow = 10,
	StunSteps = { 1, 0.5, 0.25, 0 },
	MiniStunCap = 0.3,
	MiniStunFree = 6,
	SpecialGap = 8,
	TakenCap = 0.4,
	SlowCap = 0.35,
	SlowCapBoss = 0.15,
	-- Effects on a unit, the strongest of a kind only (never added up), each capped here: a new kind is one line.
	--   melt: DEF lost; taken: damage blocked; dealt: bonus damage; curse: healing suppressed.
	Effects = { melt = 0.75, taken = 0.4, dealt = 0.25, curse = 0.5, steady = 0.5 },
	-- Passive Legendary traits; all tunable values live here, even when the effect makes no separate event.
	Traits = {
		guardian = { key = "last_stand", uses = 1, left = 1, taunt = "taunt" },
		warrior = { key = "momentum", reset = "dash_strike" },
		ranger = { key = "hawkeye", every = 4, share = 0.55, flight = "piercing_shot" },
		mage = { key = "echo", skill = "arcane_barrage", delay = 0.6, share = 0.5 },
		healer = { key = "overflow", share = 0.1, seconds = 4 },
		alchemist = { key = "lingering_brew", seconds = 2 },
	},
	-- The Head's and the Charm's passives (the owner, 2026-11-25: they gave bare stats only; Config.Smithy.Gear's
	-- `passive`). A Head keeps its slime standing, a Charm sharpens how it fights. Each that goes off sends a "trait"
	-- event (client: Config.Zombies.View.Skill.Traits, its flourish and its name); the always-on ones send a "status" as their wearer joins, worn `shownSeconds`. `blurb`
	-- is what the player reads (client/UiSkillInfo), `{name}` filled from the numbers here.
	Passives = {
		-- Helms
		hard_hat = {
			name = "Hard Hat",
			slot = "head",
			taken = 0.5,
			blurb = "The first blow of each fight hurts {taken}% less.",
		},
		second_wind = {
			name = "Second Wind",
			slot = "head",
			below = 0.3,
			heal = 0.15,
			blurb = "Once a fight, falling under {below}% health heals {heal}% of it back.",
		},
		spiked_guard = {
			name = "Spiked Guard",
			slot = "head",
			share = 0.12,
			blurb = "Melee foes that strike it take {share}% of the blow back.",
		},
		bramble_ward = {
			name = "Bramble Ward",
			slot = "head",
			every = 10,
			share = 0.08,
			seconds = 4,
			blurb = "Every {every}s a thorn shield blocks {share}% of its health for {seconds}s.",
		},
		-- Charms
		lucky_twig = {
			name = "Lucky Twig",
			slot = "tail",
			crit = 0.06,
			-- (its aura is worn this long from the fight's start: longer than any fight)
			shownSeconds = 3600,
			blurb = "+{crit}% chance to land a critical blow.",
		},
		swift_hands = {
			name = "Swift Hands",
			slot = "tail",
			cooldown = 0.1,
			shownSeconds = 3600,
			blurb = "Its weapon skills come back {cooldown}% sooner.",
		},
		life_siphon = {
			name = "Life Siphon",
			slot = "tail",
			share = 0.08,
			blurb = "Heals {share}% of the damage it deals.",
		},
		executioner = {
			name = "Executioner",
			slot = "tail",
			below = 0.3,
			dealt = 0.3,
			blurb = "Deals {dealt}% more to foes under {below}% health.",
		},
	},
	TauntFree = 2,
	-- A lone foe of these kinds going for a team-mate is worth a taunt by itself (a raider hunting the back row).
	TauntAlone = { hunter = true },
	-- The team-mates a Guardian peels foes off first: the ones that cannot take a beating.
	Squishy = { ranger = true, mage = true, healer = true, alchemist = true },
	HopStuds = 7,
	HopSeconds = 0.25,
	HopCooldown = { ranger = 6, mage = 9 },
	-- (a hop tries its full length first, then shorter ones, to land on a free spot)
	HopTries = { 1, 0.75, 0.5 },
	DangerStuds = 7,
	InterceptShare = 0.7,
	InterceptCooldown = 8,
	InterceptStuds = 9,
	-- Where each class stands and when it falls back (the class brains, step 1, the owner 2026-11-26; docs/WEAPONS.md §5b).
	Stand = {
		-- These classes take their place behind their shield (the nearest Guardian, else the nearest front-row mate of a
		-- class not listed here), on the line from their target through it: the Far ones at their reach less Margin,
		-- the others BehindStuds behind the shield (never past their reach less Margin).
		Behind = { ranger = true, mage = true, healer = true, alchemist = true },
		Far = { ranger = true, mage = true },
		BehindStuds = 6,
		Margin = 1,
		-- (a Guardian with squishy team-mates stands on their side of its target, between the two)
		-- A fighter within HoldStuds of its place (and its target in reach) keeps still: small steps do not drag it about.
		HoldStuds = 2.5,
		-- A foe that strikes from within MeleeReach is a melee one.
		MeleeReach = 8,
		-- A Ranger steps back from a melee foe after it within KiteStuds, KiteStep studs a look, while its target stays in
		-- reach.
		KiteStuds = 11,
		KiteStep = 3,
		-- A Healer or Alchemist with a melee foe after it within RunStuds runs to its shield, RunBehind studs past it.
		RunStuds = 9,
		RunBehind = 3,
		-- A Ranger's or Mage's hop leans toward its shield by this much (1: as much as straight away from the foe).
		HopLean = 0.6,
		-- Falling back: a classed slime (not a Guardian or a Healer) under `below` of its health, with a living Healer on
		-- its side, goes to stand `besideStuds` from the Healer, on its far side from the nearest foe, until it is healed
		-- past `back`. It still strikes whatever comes into its reach.
		Retreat = { below = 0.3, back = 0.55, besideStuds = 4 },
		-- Marked ground (step 3, docs/WEAPONS.md §5d): a classed slime other than a Guardian steps DodgeMargin studs out of
		-- a foe's telegraphed special (one with a `windup`) about to land on it, when it can get out before the blow lands,
		-- and waits there until it has; never out of a blow aimed at itself (it is struck wherever it goes).
		DodgeMargin = 1.5,
		-- Not too sharp (the owner, 2026-11-26: "giảm độ thông minh trong việc né đòn của slime xuống một chút"): it sees
		-- a mark DodgeReact seconds after it is laid, and an area special's part only DodgeChance of the time.
		DodgeReact = 0.5,
		DodgeChance = 0.7,
	},
	-- Whom each class strikes (the class brains, step 2, the owner 2026-11-26; docs/WEAPONS.md §5c). Positional fights only.
	-- A foe's score: 1, less `Near` for each stud it stands past the striker's reach, plus by class each weight times:
	--   low     the share of its health gone (0 to 1)
	--   hunts   1 when it is after a squishy team-mate (Config.Classes.Squishy)
	--   me      1 when it is after the striker itself
	--   heals   1 when it heals its own side (a monster healer, a Healer slime)
	--   ranged  1 when it strikes from past Stand.MeleeReach
	--   armour  its DEF / (DEF + ArmourK)
	--   crowd   each other foe within CrowdStuds of it
	--   hurt    1 when it is after a team-mate under HurtBelow of its health (step 3: help the one in trouble)
	--   mobbed  1 when it is after a team-mate that MobCount or more foes are after (step 3)
	-- and a Warrior loses LeashCost for each stud the foe stands past Leash from its team's middle.
	-- Each class looks again every Rethink seconds (not while it winds up a blow) and takes a new target only when it
	-- scores Switch (a share) more than the one it has, so it does not hop between foes.
	Aim = {
		Near = 0.05,
		ArmourK = 20,
		CrowdStuds = 8,
		Leash = 14,
		LeashCost = 0.15,
		Rethink = 1,
		Switch = 0.25,
		HurtBelow = 0.5,
		MobCount = 2,
		Weights = {
			guardian = { hunts = 3, low = 0.3, mobbed = 1.5, hurt = 1 },
			warrior = { low = 1.5, heals = 1, ranged = 0.5, hunts = 1, mobbed = 0.5 },
			ranger = { low = 1, ranged = 1, hunts = 1.5, me = 1, heals = 1, hurt = 1 },
			mage = { crowd = 0.6, low = 0.5, hunts = 1, me = 1, hurt = 0.5 },
			healer = { me = 1, hunts = 0.5, low = 0.5 },
			alchemist = { armour = 1, heals = 1, crowd = 0.4, low = 0.5, me = 1, hunts = 0.5, hurt = 0.5 },
		},
	},
}
