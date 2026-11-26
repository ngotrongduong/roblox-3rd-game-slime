-- The World Boss of the Heart: King Goo, the Prismatic Tyrant, and his court (docs/MONSTER-SYSTEM-V2.md "Heart Raid",
-- docs/BOSS-SKILLS-PLAN.md "World Boss"; the owner, 2026-11-26). Read as Config.Raid. Config.luau copies `Skills` into the
-- skills Combat looks up; `Monsters` are defs Dungeon.defOf finds beside the four maps' (a zone names one as its `guard`),
-- kept out of Config.Dungeon.Maps so no dungeon run, gate or save can ever pick them. Their looks are in Config.Dungeon.Looks.
-- First numbers; the owner tunes them by playing (tools/balance/zone_sim.luau fits the Heart's `power`).
return {
	-- At most this many court monsters (summons) stand beside the boss at once: a phase with `court = true` calls its
	-- monster only while fewer stand, and waits for a free place when the court is full.
	MaxCourt = 2,
	-- His entrance (seconds): as he comes in his crown's light rises and he roars (client/DungeonFight, the World Boss
	-- plate's `intro`); he strikes nothing and casts nothing until it ends.
	Intro = 2,
	-- A world boss still standing `after` seconds after it came is in a frenzy (instead of a region boss's Enrage): attack
	-- x `attack`, its specials' cooldowns x `cooldown`; the wind-ups stay as they were (`beat` 1: its blows no quicker).
	Frenzy = { after = 150, attack = 1.2, beat = 1, cooldown = 0.85 },
	-- A special's fields are those of Config.Dungeon.Skills (docs/WEAPONS.md §5e) with these more:
	--   at = "healthiest": the ground points at the foe with most health left (the Prism Ray);
	--   near, nearFactor: a ground that covers the whole field, but a foe within `near` studs of its middle takes only
	--     `nearFactor` of the blow, and slimes that can run in do (the Crown Nova: the way to live through it);
	--   needs: a special it may only take while a living monster of that def stands on its side (the Prismatic Ward, a
	--     shell that breaks at once when that monster falls).
	Skills = {
		-- King Goo's: the crown shines and the body rises, then drops; a prism of seven colours gathers in the crystal and
		-- fires through the slime with most health; he breathes in and a wave of goo spreads round him; the crown rises
		-- over his head and bursts on the whole field; shards of crystal fall one after another under the farthest slimes;
		-- a crystal shell wraps him.
		royal_slam = {
			kind = "area",
			name = "Royal Slam",
			shape = "cone",
			at = "target",
			angle = 100,
			length = 44,
			windup = 1.5,
			travel = 0.5,
			factor = 1.3,
			throw = 6,
			slow = 0.4,
			slowSeconds = 2,
			cooldown = 8,
		},
		prism_ray = {
			kind = "area",
			name = "Prism Ray",
			shape = "line",
			at = "healthiest",
			length = 90,
			width = 7,
			windup = 1.5,
			travel = 0.4,
			factor = 1.5,
			cooldown = 9,
		},
		goo_tide = {
			kind = "area",
			name = "Goo Tide",
			shape = "circle",
			at = "self",
			radius = 26,
			windup = 1.5,
			travel = 0.8,
			factor = 1.2,
			slow = 0.45,
			slowSeconds = 2,
			least = 2,
			cooldown = 11,
		},
		crown_nova = {
			kind = "area",
			name = "Crown Nova",
			shape = "circle",
			at = "self",
			-- (past every edge of the fight ground: it is the whole of it)
			radius = 100,
			-- (from his middle: his girth and 12 studs of safe ground round his skin, where a melee slime already stands)
			near = 21,
			nearFactor = 0.5,
			windup = 2,
			travel = 0.6,
			factor = 1.4,
			cooldown = 16,
		},
		crown_barrage = {
			kind = "area",
			name = "Crown Barrage",
			shape = "spots",
			at = "far",
			count = 4,
			radius = 5,
			stagger = 0.4,
			windup = 1.2,
			travel = 0.5,
			factor = 1.2,
			cooldown = 10,
		},
		prismatic_ward = {
			kind = "shell",
			name = "Prismatic Ward",
			share = 0.08,
			seconds = 6,
			needs = "ring_keeper",
			windup = 1,
			cooldown = 18,
		},
		-- The court's: the Royal Lancer drives its crystal lance down a lane it rushes along, the Gemstone Golem stamps a
		-- circle round itself that slows, the Ring Keeper (from range) sends its rings of shards under the three nearest.
		crystal_lance = {
			kind = "area",
			name = "Crystal Lance",
			shape = "line",
			at = "target",
			length = 30,
			width = 5,
			rush = 22,
			windup = 1.2,
			travel = 0.4,
			factor = 1.4,
			cooldown = 8,
		},
		facet_quake = {
			kind = "area",
			name = "Facet Quake",
			shape = "circle",
			at = "self",
			radius = 10,
			windup = 1.2,
			travel = 0.4,
			factor = 1.3,
			slow = 0.45,
			slowSeconds = 1.6,
			cooldown = 8,
		},
		shard_halo = {
			kind = "area",
			name = "Shard Halo",
			shape = "spots",
			at = "near",
			count = 3,
			radius = 3.5,
			stagger = 0.3,
			windup = 1.2,
			travel = 0.5,
			factor = 1.2,
			cooldown = 8,
		},
	},
	Monsters = {
		-- `stand`: where he stands (flat, studs from the fight's middle; the squad starts a little toward the player from
		-- the middle, so he stands behind it and never covers it): he never walks and his plain blow is a bolt that reaches
		-- the whole field. `phases` (Combat phaseStep): `teach` adds specials, `gap` the seconds between two of his
		-- specials from then on (Config.Dungeon.BossSkillGap before), `harder` his attack, `summon` + `court` the monster he
		-- calls once the court has room. `girth`: studs from his middle to his skin as he is drawn (his look's height x
		-- LookScale.Big = 24 studs tall, 7 times a slime): distances to him are measured to his skin, so the slimes stand
		-- and strike outside his body, never inside it.
		{
			id = "king_goo",
			skills = { "royal_slam", "prism_ray" },
			name = "King Goo",
			role = "worldboss",
			stand = { x = 0, z = -10 },
			girth = 9,
			phases = {
				{ at = 0.7, teach = { "goo_tide", "crown_nova" }, summon = "royal_lancer", court = true },
				{ at = 0.4, teach = { "crown_barrage", "prismatic_ward" }, summon = "ring_keeper", court = true },
				{ at = 0.15, harder = 1.15, gap = 2, summon = "gemstone_golem", court = true },
			},
			strength = 1,
			attack = 12,
			defence = 8,
			speed = 1.4,
			hp = 1000,
			kind = "ranged",
			drops = {},
		},
		-- (the court are summons: they drop nothing, Dungeon.summoned)
		{
			id = "royal_lancer",
			skills = { "crystal_lance" },
			name = "Royal Lancer",
			role = "raider",
			attack = 4,
			defence = 0,
			speed = 5,
			hp = 22,
			kind = "melee",
			drops = {},
		},
		{
			id = "gemstone_golem",
			skills = { "facet_quake" },
			name = "Gemstone Golem",
			role = "armoured",
			attack = 4,
			defence = 12,
			speed = 0.8,
			hp = 56,
			kind = "melee",
			drops = {},
		},
		{
			id = "ring_keeper",
			skills = { "shard_halo" },
			name = "Ring Keeper",
			role = "spitter",
			attack = 4,
			defence = 0,
			speed = 2.4,
			hp = 22,
			kind = "ranged",
			drops = {},
		},
	} :: { any },
}
