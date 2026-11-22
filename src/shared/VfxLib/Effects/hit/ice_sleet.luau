-- Sleetgrip Sleet Shard: a Slime Dungeon monster's blow on its target (its shot flies from opts.from first; Goo Lineage V2,
-- 2026-11-22): a sleet shard spinning in, a deep blue splat and frost flecks. The `death` variant is its fall (played on
-- its own body): shards and snow crystals thrown up and a cracked ring on the ground. Deep blues, never near-white: the
-- Ice map's floor is near-white.
local BLUE = { { 0, { 110, 185, 255 } }, { 1, { 55, 125, 235 } } }

local function shards(count, speed)
	return {
		name = "shards",
		texture = "shard_crystal",
		color = BLUE,
		count = count,
		life = { 0.4, 0.7 },
		size = { { 0, 1 }, { 1, 0.4 } },
		transparency = { { 0, 0 }, { 0.7, 0.2 }, { 1, 1 } },
		speed = speed,
		spread = { 180, 180 },
		direction = "Top",
		accel = { 0, -10, 0 },
		drag = 1.5,
		rotation = { 0, 359 },
		rotSpeed = { -180, 180 },
		zOffset = 3,
	}
end

return {
	id = "hit.ice_sleet",
	name = "Sleetgrip Sleet Shard",
	kind = "hit",
	tier = "mid",
	host = "any",
	refHeight = 4,
	tags = { "dungeon", "ice", "sleet", "shard", "ranged", "projectile", "binder", "bright_map", "death" },
	blend = "normal",
	palette = {},
	tintable = false,
	projectile = {
		name = "shot",
		texture = "shard_crystal",
		color = { { 0, { 70, 140, 240 } }, { 1, { 70, 140, 240 } } },
		size = { { 0, 1.5 }, { 1, 1.5 } },
		transparency = { { 0, 0 }, { 0.85, 0 }, { 1, 1 } },
		rotSpeed = { 360, 360 },
		zOffset = 2,
		seconds = 0.32,
		arc = 1.5,
	},
	pieces = {
		{
			name = "splat",
			texture = "impact_pale",
			color = { { 0, { 55, 115, 235 } }, { 1, { 40, 95, 215 } } },
			count = 1,
			life = { 0.3, 0.3 },
			size = { { 0, 2 }, { 1, 3.8 } },
			transparency = { { 0, 0.6 }, { 0.12, 0.02 }, { 0.6, 0.15 }, { 1, 1 } },
			rotation = { 0, 359 },
			rotSpeed = { -60, 60 },
			zOffset = 2,
		},
		shards(5, { 6, 11 }),
	},
	variants = {
		death = {
			drop = { "shards" },
			extra = {
				shards(10, { 8, 14 }),
				{
					name = "flakes",
					texture = "snow_crystals_flip",
					color = { { 0, { 100, 170, 255 } }, { 1, { 100, 170, 255 } } },
					count = 6,
					life = { 0.6, 1 },
					size = { { 0, 0.6 }, { 1, 0.3 } },
					transparency = { { 0, 0 }, { 0.75, 0.15 }, { 1, 1 } },
					speed = { 3, 7 },
					spread = { 180, 180 },
					direction = "Top",
					accel = { 0, -3, 0 },
					drag = 1.2,
					rotation = { 0, 359 },
					rotSpeed = { -90, 90 },
					flipbook = { layout = "Grid4x4", mode = "Loop", fps = { 1, 2 }, random = true },
					zOffset = 3,
				},
				{
					name = "ring",
					texture = "ring_cracked",
					color = { { 0, { 35, 100, 225 } }, { 1, { 35, 100, 225 } } },
					at = "ground",
					flat = true,
					count = 1,
					life = { 0.65, 0.65 },
					size = { { 0, 1.75 }, { 0.2, 5.6 }, { 0.5, 7.4 }, { 1, 8 } },
					transparency = { { 0, 0.05 }, { 0.5, 0.3 }, { 0.8, 0.66 }, { 1, 1 } },
					zOffset = 0.2,
				},
			},
		},
	},
	source = {
		from = "Goo Lineage V2 (2026-11-22): the Frozen Ice's Sleetgrip, one design of its own",
		art = "the library's pictures (ASSETS.md families)",
		licence = "the owner's own and free Creator Store pictures already in the library",
	},
}
