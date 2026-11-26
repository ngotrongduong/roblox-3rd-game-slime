-- Ring Keeper Blow: the Ring Keeper's blow on its target (Goo Lineage V2's court of King Goo, its game id ring_keeper: a
-- ranged keeper that circles rings of crystal shards, so its blow is a small shard ring flying to the target first); the
-- `death` variant is its fall (played on its own body), the `skill` variant its Shard Halo's heavier blow. 2026-11-27.
-- Deep royal blue and gold, never near-white (the Ice map's floor is pale).
-- The blow: a gold ring of shards flying in; where it lands the ring snaps shut: a gold ring, blue shard flecks.
-- The fall: its rings come apart: shards flung out, a gold ring spreading on the ground.
-- The skill blow: a second ring of shards snapping shut round the target.
local SHARDS = { { 245, 185, 50 }, { 65, 105, 240 }, { 40, 75, 210 } }

return {
	id = "hit.ring_keeper",
	name = "Ring Keeper Blow",
	kind = "hit",
	tier = "mid",
	host = "any",
	refHeight = 4,
	tags = { "dungeon", "royal", "ring", "shard", "court", "ranged", "projectile", "death", "skill" },
	blend = "normal",
	palette = {},
	tintable = false,
	-- (soft-edged rings only, the owner 2026-11-27: ring_crisp's hard line went)
	projectile = {
		name = "ring",
		texture = "ring_bright",
		color = { 240, 175, 40 },
		size = { { 0, 1.6 }, { 1, 1.8 } },
		transparency = { { 0, 0 }, { 0.85, 0 }, { 1, 1 } },
		rotSpeed = { 300, 360 },
		lightEmission = 0.3,
		zOffset = 2,
		seconds = 0.32,
		arc = 1.5,
	},
	pieces = {
		{
			name = "snap",
			texture = "ring_bright",
			color = { 245, 185, 50 },
			count = 1,
			life = { 0.28, 0.28 },
			size = { { 0, 5 }, { 0.6, 1.8 }, { 1, 1.2 } },
			transparency = { { 0, 0.2 }, { 0.6, 0 }, { 1, 1 } },
			lightEmission = 0.3,
			zOffset = 2,
		},
		{
			name = "flecks",
			texture = "shard_crystal",
			color = SHARDS,
			count = 4,
			delay = 0.12,
			life = { 0.35, 0.5 },
			size = { { 0, 0.9 }, { 1, 0.3 } },
			transparency = { { 0, 0 }, { 0.8, 0.1 }, { 1, 1 } },
			speed = { 5, 9 },
			spread = { 180, 180 },
			accel = { 0, -16, 0 },
			rotation = { 0, 359 },
			rotSpeed = { -200, 200 },
			lightEmission = 0.1,
			zOffset = 2,
		},
	},
	variants = {
		death = {
			drop = { "snap" },
			extra = {
				{
					name = "pieces",
					texture = "shard_crystal",
					color = SHARDS,
					count = 9,
					life = { 0.6, 0.9 },
					size = { { 0, 1.3 }, { 1, 0.4 } },
					transparency = { { 0, 0 }, { 0.8, 0.1 }, { 1, 1 } },
					speed = { 8, 14 },
					spread = { 180, 70 },
					direction = "Top",
					accel = { 0, -22, 0 },
					rotation = { 0, 359 },
					rotSpeed = { -240, 240 },
					lightEmission = 0.1,
					zOffset = 3,
				},
				{
					name = "ring",
					texture = "ring_bright",
					color = { 240, 175, 40 },
					at = "ground",
					flat = true,
					count = 1,
					life = { 0.9, 0.9 },
					size = { { 0, 1.5 }, { 0.3, 6 }, { 1, 7 } },
					transparency = { { 0, 0 }, { 0.6, 0.25 }, { 1, 1 } },
					lightEmission = 0.25,
					zOffset = 0.2,
				},
			},
		},
		skill = {
			extra = {
				{
					name = "halo",
					texture = "ring_shatter_flip",
					color = { 70, 115, 245 },
					count = 1,
					life = { 0.3, 0.3 },
					size = { { 0, 2.5 }, { 1, 4.5 } },
					transparency = { { 0, 0 }, { 0.6, 0.15 }, { 1, 1 } },
					rotation = { 0, 359 },
					flipbook = { layout = "Grid4x4", mode = "OneShot" },
					lightEmission = 0.1,
					zOffset = 2.5,
				},
			},
		},
	},
	source = {
		from = "the library (the Heart's World Boss court, 2026-11-27): Goo Lineage V2's Ring Keeper, one design of its own",
		art = "the library's pictures (ASSETS.md families)",
		licence = "free Creator Store pictures already in the library",
	},
}
