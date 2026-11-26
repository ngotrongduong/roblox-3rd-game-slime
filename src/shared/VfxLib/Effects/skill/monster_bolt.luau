-- Monster Bolt: what a dungeon boss shoots straight at a spot for the travel time of a bolted special (Goo Lineage V2,
-- step 4, 2026-11-26), one variant each, each its own thing in the air. Played at the spot with opts.from = the boss's
-- mouth; it flies straight (no arc) in about 0.6 s, and where it lands skill.monster_special of the same variant bursts
-- (played by the game at the spot), so nothing here lands: the only other piece is the flash it leaves the mouth with.
-- Numbers are studs on a 5-stud box (the game scales them by the boss's size). The lobbed kind is skill.monster_lob.
local FOUR = { layout = "Grid4x4", mode = "OneShot" }
local FLIGHT = 0.6

local variants = {
	-- shard_halo (the Ring Keeper, 2026-11-27): a gold ring spinning as it flies straight, crystal shards shed round it, a
	-- gold glint flash at its mouth as it leaves (deep royal blue and gold: the Ice map's floor is pale)
	shard_halo = {
		projectile = {
			name = "ring",
			-- (soft-edged, the owner 2026-11-27: ring_crisp's hard line went)
			texture = "ring_bright",
			color = { 240, 175, 40 },
			size = { { 0, 1.8 }, { 1, 2 } },
			transparency = { { 0, 0 }, { 0.9, 0 }, { 1, 1 } },
			rotSpeed = { 300, 360 },
			lightEmission = 0.3,
			zOffset = 2,
			seconds = FLIGHT,
			arc = 0,
			riders = {
				{
					name = "shards",
					texture = "shard_crystal",
					color = { { 60, 105, 240 }, { 35, 70, 200 } },
					life = { 0.25, 0.4 },
					size = { { 0, 0.8 }, { 1, 0.2 } },
					transparency = { { 0, 0 }, { 1, 0.3 } },
					speed = { 0.5, 1.5 },
					spread = { 180, 180 },
					rotation = { 0, 359 },
					lightEmission = 0.1,
					stream = { from = 0, to = FLIGHT, rate = { 20, 20 } },
				},
			},
		},
		pieces = {
			{
				name = "flash",
				texture = "star_glint_small",
				color = { 255, 205, 70 },
				caster = { 0, 0, 0 },
				cast = true,
				count = 1,
				life = { 0.25, 0.25 },
				size = { { 0, 1 }, { 0.3, 2.4 }, { 1, 2.6 } },
				transparency = { { 0, 0.2 }, { 0.3, 0.1 }, { 1, 1 } },
				lightEmission = 0.8,
				zOffset = 1,
			},
		},
	},
	-- gloom_flare (Duskglob): the owner's violet star burst flying straight and spinning, a violet streak behind it,
	-- violet sparks and wisps of violet fire shed along the way; a violet flash at its mouth as it leaves
	gloom_flare = {
		projectile = {
			name = "bolt",
			texture = "burstArcane",
			role = "keep",
			size = { { 0, 1.6 }, { 1, 1.9 } },
			transparency = { { 0, 0 }, { 0.9, 0 }, { 1, 1 } },
			rotSpeed = { 360, 420 },
			lightEmission = 1,
			zOffset = 2,
			seconds = FLIGHT,
			arc = 0,
			trail = {
				texture = "streak_mist",
				colors = { { 210, 150, 255 }, { 110, 45, 180 } },
				width = 0.6,
				life = 0.22,
				glow = 1,
			},
			riders = {
				{
					name = "sparks",
					texture = "dot_round",
					color = { { 220, 170, 255 }, { 160, 90, 240 } },
					life = { 0.2, 0.35 },
					size = { { 0, 0.4 }, { 1, 0.05 } },
					transparency = { { 0, 0 }, { 1, 0.4 } },
					speed = { 0.5, 1.5 },
					spread = { 180, 180 },
					lightEmission = 1,
					stream = { from = 0, to = FLIGHT, rate = { 30, 30 } },
				},
				{
					name = "wisps",
					texture = "fire_black_flip",
					role = "keep",
					color = { { 0, { 170, 90, 255 } }, { 1, { 90, 45, 135 } } },
					life = { 0.25, 0.3 },
					size = { { 0, 1.2 }, { 1, 0.6 } },
					transparency = { { 0, 0.5 }, { 0.2, 0.1 }, { 1, 1 } },
					speed = { 0.2, 0.6 },
					spread = { 180, 180 },
					rotation = { 0, 359 },
					flipbook = FOUR,
					lightEmission = 0.6,
					stream = { from = 0, to = FLIGHT, rate = { 10, 10 } },
				},
			},
		},
		pieces = {
			{
				name = "flash",
				texture = "glow_soft",
				color = { 200, 130, 255 },
				caster = { 0, 0, 0 },
				cast = true,
				count = 1,
				life = { 0.25, 0.25 },
				size = { { 0, 1 }, { 0.3, 2.6 }, { 1, 2.8 } },
				transparency = { { 0, 0.2 }, { 0.3, 0.1 }, { 1, 1 } },
				lightEmission = 1,
				zOffset = 1,
			},
		},
	},
}

return {
	id = "skill.monster_bolt",
	name = "Monster Bolt",
	kind = "skill",
	tier = "mid",
	host = "any",
	refHeight = 5,
	tags = { "dungeon", "monster", "boss", "projectile", "bolt", "ranged", "per_creature", "violet", "shadow" },
	blend = "normal",
	palette = {},
	tintable = false,
	markers = { impact = FLIGHT, peak = FLIGHT * 0.5 },
	projectile = variants.gloom_flare.projectile,
	pieces = variants.gloom_flare.pieces,
	variants = variants,
	defaultVariant = "gloom_flare",
	source = {
		from = "Goo Lineage V2 (2026-11-26): the Mushroom Grove's bolted boss special (Duskglob)",
		art = "the library's pictures (ASSETS.md families), owner art kept as drawn (burstArcane)",
		licence = "the owner's own and free Creator Store pictures already in the library",
	},
	notes = 'VfxLib.play("skill.monster_bolt", spotPosition, { from = mouthPosition, scale = bossScale, variant = key }): flies straight in about 0.6 s (markers.impact); play skill.monster_special of the same variant at the spot then. Without opts.from only the mouth flash plays. Variants: gloom_flare (a violet star bolt).',
}
