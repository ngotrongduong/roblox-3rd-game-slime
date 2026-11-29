--!strict
-- Each class's weapons carry their own skills (`Weapons` at the end, docs/WEAPONS.md §3.8): slot 1 is the family's shared
-- Common skill, the rest are the weapon's own, a copy of a behaviour's row with a twist.
local Classes = {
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
			taken = 0.2,
		},
		warrior = {
			beat = 1,
			factor = 1.05,
			magic = false,
			reach = 6,
			pull = 1,
		},
		ranger = {
			beat = 1,
			factor = 1.05,
			magic = false,
			reach = 24,
			pull = 1,
		},
		mage = {
			beat = 1,
			factor = 0.9,
			magic = true,
			reach = 24,
			pull = 1,
		},
		healer = {
			beat = 1.15,
			factor = 0.65,
			magic = true,
			reach = 22.5,
			pull = 1,
		},
		alchemist = {
			beat = 1,
			factor = 0.9,
			magic = true,
			reach = 21,
			pull = 1,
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

-- A weapon's own skill (docs/WEAPONS.md §3.8): a copy of the row of the behaviour it `does` (how a fight uses it), with
-- its name, its text (`line`, `{field}` filled from the row by shared/SkillInfo) and its twist laid on top.
local Skills: { [string]: any } = Classes.Skills
local function own(key: string, does: string, twist: { [string]: any })
	local row = table.clone(Skills[does])
	row.does = does
	for field, value in twist do
		row[field] = value
	end
	Skills[key] = row
end

own("iron_breaker", "breaker_strike", {
	name = "Iron Breaker",
	line = "An iron-hard cross cut that ignores {ignore}% of armour.",
})
own("rune_cleave", "area_slash", {
	name = "Rune Cleave",
	slow = 0.2,
	seconds = 2,
	line = "A rune-lit cleave through up to {cap} foes, slowing each {slow}% for {seconds}s.",
})
own("rune_sever", "breaker_strike", {
	name = "Rune Sever",
	ignore = 0.25,
	line = "A rune cut that ignores {ignore}% of armour.",
})
own("daylight_arc", "area_slash", {
	name = "Daylight Arc",
	cap = 4,
	line = "A sweeping arc of dawn light through up to {cap} foes.",
})
own("daybreak", "breaker_strike", {
	name = "Daybreak",
	stun = 0.5,
	line = "A blinding cut that ignores {ignore}% of armour and stuns for {stun}s.",
})
own("dawn_tempest", "whirlwind", {
	name = "Dawn Tempest",
	line = "A tempest of light spins around it, cutting up to {cap} foes.",
})
own("flare_sweep", "area_slash", {
	name = "Flare Sweep",
	melt = 0.2,
	seconds = 4,
	line = "A fiery sweep over up to {cap} foes, melting {melt}% of their armour for {seconds}s.",
})
own("sunsplitter", "breaker_strike", {
	name = "Sunsplitter",
	ignore = 0.3,
	line = "A blazing cut that ignores {ignore}% of armour.",
})
own("solar_storm", "whirlwind", {
	name = "Solar Storm",
	melt = 0.25,
	seconds = 4,
	line = "A storm of flame around it: up to {cap} foes, {melt}% of their armour melted for {seconds}s.",
})
own("iron_bash", "shield_bash", {
	name = "Iron Bash",
	line = "A heavy iron bash that stuns its foe for {stun}s.",
})
own("warden_wall", "shield_wall", {
	name = "Warden Wall",
	line = "Shields {count} allies: {taken}% less damage for {seconds}s.",
})
own("frost_bash", "shield_bash", {
	name = "Frost Bash",
	slow = 0.2,
	seconds = 2,
	line = "A frosted bash: stuns for {stun}s and slows its foe {slow}% for {seconds}s.",
})
own("goo_wall", "shield_wall", {
	name = "Goo Wall",
	count = 3,
	line = "A wall of goo shields {count} allies: {taken}% less damage for {seconds}s.",
})
own("sticky_slam", "shield_bash", {
	name = "Sticky Slam",
	slow = 0.25,
	seconds = 2,
	line = "A sticky slam: stuns for {stun}s and slows its foe {slow}% for {seconds}s.",
})
own("goo_fortress", "bulwark", {
	name = "Goo Fortress",
	line = "A fortress of goo guards the whole team: {taken}% less damage and steady footing for {seconds}s.",
})
own("crown_bash", "shield_bash", {
	name = "Crown Bash",
	stun = 0.6,
	line = "A crowning bash that stuns its foe for {stun}s.",
})
own("royal_guard", "shield_wall", {
	name = "Royal Guard",
	taken = 0.18,
	line = "The royal guard shields {count} allies: {taken}% less damage for {seconds}s.",
})
own("bastion_of_kings", "bulwark", {
	name = "Bastion of Kings",
	taken = 0.2,
	line = "A bastion of kings guards the whole team: {taken}% less damage and steady footing for {seconds}s.",
})
own("iron_volley", "arrow_volley", {
	name = "Iron Volley",
	line = "A fan of iron-tipped arrows at up to {cap} foes.",
})
own("whirling_volley", "arrow_volley", {
	name = "Whirling Volley",
	radius = 10,
	line = "A whirl of arrows over a wide ground, up to {cap} foes.",
})
own("whisper_snare", "snare_arrow", {
	name = "Whisper Snare",
	line = "A whispering arrow that pins a foe, slowing it {slow}% for {seconds}s.",
})
own("shooting_stars", "arrow_volley", {
	name = "Shooting Stars",
	line = "Shooting stars streak down on up to {cap} foes.",
})
own("star_pin", "snare_arrow", {
	name = "Star Pin",
	stun = 0.3,
	line = "A star-bright arrow that stuns for {stun}s and slows its foe {slow}% for {seconds}s.",
})
own("starfall", "arrow_rain", {
	name = "Starfall",
	line = "Stars fall from the sky on up to {cap} foes.",
})
own("lunar_volley", "arrow_volley", {
	name = "Lunar Volley",
	line = "A fan of moonlit arrows at up to {cap} foes.",
})
own("moon_snare", "snare_arrow", {
	name = "Moon Snare",
	slow = 0.3,
	line = "A moonlit arrow that pins a foe, slowing it {slow}% for {seconds}s.",
})
own("moonfall", "arrow_rain", {
	name = "Moonfall",
	radius = 10,
	line = "Moonlight rains over a wide ground, on up to {cap} foes.",
})
own("chill_burst", "frost_burst", {
	name = "Chill Burst",
	line = "A chill bursts on up to {cap} foes, slowing them {slow}% for {seconds}s.",
})
own("prism_frost", "frost_burst", {
	name = "Prism Frost",
	line = "Prismatic frost bursts on up to {cap} foes, slowing them {slow}% for {seconds}s.",
})
own("prism_lance", "arcane_lance", {
	name = "Prism Lance",
	line = "A beam of split light that breaks shields {barrier}x harder.",
})
own("void_frost", "frost_burst", {
	name = "Void Frost",
	slow = 0.3,
	line = "Void frost bursts on up to {cap} foes, slowing them {slow}% for {seconds}s.",
})
own("void_lance", "arcane_lance", {
	name = "Void Lance",
	ignore = 0.2,
	line = "A void lance that ignores {ignore}% of armour and breaks shields {barrier}x harder.",
})
own("comet", "meteor", {
	name = "Comet",
	line = "Calls a comet down on up to {cap} foes.",
})
own("astral_frost", "frost_burst", {
	name = "Astral Frost",
	line = "Starry frost bursts on up to {cap} foes, slowing them {slow}% for {seconds}s.",
})
own("astral_lance", "arcane_lance", {
	name = "Astral Lance",
	stun = 0.3,
	line = "A starlit lance that stuns for {stun}s and breaks shields {barrier}x harder.",
})
own("astral_meteor", "meteor", {
	name = "Astral Meteor",
	radius = 10,
	line = "A wide meteor falls on up to {cap} foes.",
})
own("healing_circle", "healing_ring", {
	name = "Healing Circle",
	line = "A circle of light heals up to {count} allies.",
})
own("moonlit_ring", "healing_ring", {
	name = "Moonlit Ring",
	count = 5,
	line = "A moonlit ring heals up to {count} allies.",
})
own("enchanted_ward", "ward", {
	name = "Enchanted Ward",
	line = "Shields a hurt ally with an enchanted barrier of up to {share}% of its health for {seconds}s.",
})
own("petal_ring", "healing_ring", {
	name = "Petal Ring",
	line = "A ring of petals heals up to {count} allies.",
})
own("petal_ward", "ward", {
	name = "Petal Ward",
	line = "Petals shield a hurt ally with a barrier of up to {share}% of its health for {seconds}s.",
})
own("lifebloom_sanctuary", "sanctuary", {
	name = "Lifebloom Sanctuary",
	line = "Blooming ground heals up to {count} allies and steadies them for {seconds}s.",
})
own("spring_ring", "healing_ring", {
	name = "Spring Ring",
	line = "A ring of spring growth heals up to {count} allies.",
})
own("bark_ward", "ward", {
	name = "Bark Ward",
	share = 0.25,
	line = "A bark shield on a hurt ally: a barrier of up to {share}% of its health for {seconds}s.",
})
own("everbloom_grove", "sanctuary", {
	name = "Everbloom Grove",
	count = 5,
	line = "A living grove heals up to {count} allies and steadies them for {seconds}s.",
})
own("iron_tonic", "squad_tonic", {
	name = "Iron Tonic",
	line = "The team deals {dealt}% more damage for {seconds}s.",
})
own("fizz_tonic", "squad_tonic", {
	name = "Fizz Tonic",
	line = "A fizzing tonic: the team deals {dealt}% more damage for {seconds}s.",
})
own("hex_flask", "cursed_flask", {
	name = "Hex Flask",
	line = "Hexes a foe: its healing drops {curse}% for {seconds}s.",
})
own("philosophers_draught", "squad_tonic", {
	name = "Philosopher's Draught",
	line = "A golden draught: the team deals {dealt}% more damage for {seconds}s.",
})
own("gilded_curse", "cursed_flask", {
	name = "Gilded Curse",
	curse = 0.4,
	line = "A gilded curse: its foe's healing drops {curse}% for {seconds}s.",
})
own("transmutation", "catalyst_cloud", {
	name = "Transmutation",
	line = "A golden cloud strikes up to {cap} foes and melts {melt}% of their armour for {seconds}s.",
})
own("grand_tonic", "squad_tonic", {
	name = "Grand Tonic",
	dealt = 0.22,
	line = "A grand tonic: the team deals {dealt}% more damage for {seconds}s.",
})
own("grand_hex", "cursed_flask", {
	name = "Grand Hex",
	line = "A grand hex: its foe's healing drops {curse}% for {seconds}s.",
})
own("grand_catalyst", "catalyst_cloud", {
	name = "Grand Catalyst",
	radius = 11,
	line = "A vast cloud strikes up to {cap} foes and melts {melt}% of their armour for {seconds}s.",
})

-- The extra sets (docs/WEAPONS.md §4b). Stone, iron and frost axe.
own("splitting_chop", "breaker_strike", {
	name = "Splitting Chop",
	ignore = 0.25,
	line = "A leaping chop that splits {ignore}% of armour.",
})
own("frost_cleave", "area_slash", {
	name = "Frost Cleave",
	slow = 0.25,
	seconds = 2,
	line = "A frozen cleave through up to {cap} foes, slowing each {slow}% for {seconds}s.",
})
own("glacier_split", "breaker_strike", {
	name = "Glacier Split",
	stun = 0.4,
	line = "An icy blow that ignores {ignore}% of armour and freezes its foe for {stun}s.",
})
-- Antler and Ember bows: fire.
own("hunters_volley", "arrow_volley", {
	name = "Hunter's Volley",
	line = "A burst of blasting bolts at up to {cap} foes.",
})
own("blaze_volley", "arrow_volley", {
	name = "Blaze Volley",
	radius = 10,
	line = "A rain of fireballs over a wide ground, up to {cap} foes.",
})
own("cinder_pin", "snare_arrow", {
	name = "Cinder Pin",
	stun = 0.3,
	line = "A firebird arrow that stuns for {stun}s and slows its foe {slow}% for {seconds}s.",
})
-- Sapphire and Rose Crystal staves: crystal light.
own("quartz_ward", "ward", {
	name = "Quartz Ward",
	line = "Shields a hurt ally with a crackling barrier of up to {share}% of its health for {seconds}s.",
})
own("rose_ring", "healing_ring", {
	name = "Rose Ring",
	count = 5,
	line = "Rosy hearts heal up to {count} allies.",
})
own("crystal_stasis", "ward", {
	name = "Crystal Stasis",
	share = 0.25,
	line = "Holds a hurt ally in crystal: a barrier of up to {share}% of its health for {seconds}s.",
})

-- Each hand piece's skills in slot order (Config.Smithy.Gear[id].skills, a tempered "+" twin reads its plain piece's):
-- Common 1, Uncommon 2, Epic 3, Mythic 4 (the last its ultimate), Legendary 4 and its trait. Slot 1 is the family's shared
-- Common skill, so the Traits that name it hold for every weapon.
Classes.Weapons = {
	["sword-wood"] = { "dash_strike" },
	["sword-iron"] = { "dash_strike", "iron_breaker" },
	["sword-core"] = { "dash_strike", "rune_cleave", "rune_sever" },
	["sword-bramble"] = { "dash_strike", "daylight_arc", "daybreak", "dawn_tempest" },
	["sword-legend"] = { "dash_strike", "flare_sweep", "sunsplitter", "solar_storm" },
	["shield-wood"] = { "taunt" },
	["shield-iron"] = { "taunt", "iron_bash" },
	["shield-core"] = { "taunt", "frost_bash", "warden_wall" },
	["shield-bramble"] = { "taunt", "sticky_slam", "goo_wall", "goo_fortress" },
	["shield-legend"] = { "taunt", "crown_bash", "royal_guard", "bastion_of_kings" },
	["bow-wood"] = { "piercing_shot" },
	["bow-iron"] = { "piercing_shot", "iron_volley" },
	["bow-core"] = { "piercing_shot", "whirling_volley", "whisper_snare" },
	["bow-bramble"] = { "piercing_shot", "shooting_stars", "star_pin", "starfall" },
	["bow-legend"] = { "piercing_shot", "lunar_volley", "moon_snare", "moonfall" },
	["focus-wood"] = { "arcane_barrage" },
	["focus-iron"] = { "arcane_barrage", "chill_burst" },
	["focus-core"] = { "arcane_barrage", "prism_frost", "prism_lance" },
	["focus-bramble"] = { "arcane_barrage", "void_frost", "void_lance", "comet" },
	["focus-legend"] = { "arcane_barrage", "astral_frost", "astral_lance", "astral_meteor" },
	["staff-wood"] = { "mend" },
	["staff-iron"] = { "mend", "healing_circle" },
	["staff-core"] = { "mend", "moonlit_ring", "enchanted_ward" },
	["staff-bramble"] = { "mend", "petal_ring", "petal_ward", "lifebloom_sanctuary" },
	["staff-legend"] = { "mend", "spring_ring", "bark_ward", "everbloom_grove" },
	["kit-wood"] = { "acid_rain" },
	["kit-iron"] = { "acid_rain", "iron_tonic" },
	["kit-core"] = { "acid_rain", "fizz_tonic", "hex_flask" },
	["kit-bramble"] = { "acid_rain", "philosophers_draught", "gilded_curse", "transmutation" },
	["kit-legend"] = { "acid_rain", "grand_tonic", "grand_hex", "grand_catalyst" },
	["axe-wood"] = { "dash_strike" },
	["axe-iron"] = { "dash_strike", "splitting_chop" },
	["axe-core"] = { "dash_strike", "frost_cleave", "glacier_split" },
	["ember-wood"] = { "piercing_shot" },
	["ember-iron"] = { "piercing_shot", "hunters_volley" },
	["ember-core"] = { "piercing_shot", "blaze_volley", "cinder_pin" },
	["crystal-wood"] = { "mend" },
	["crystal-iron"] = { "mend", "quartz_ward" },
	["crystal-core"] = { "mend", "rose_ring", "crystal_stasis" },
}

return Classes
