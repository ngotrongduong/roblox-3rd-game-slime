-- Bristlegoop Thorn Prick: a Slime Dungeon monster's blow on its target (Goo Lineage V2, 2026-11-22): an olive sap splat
-- and dark thorn flecks flung out of it. The `death` variant is its fall (played on its own body): a big sap splash, more
-- thorns, a brown crack on the ground.
local FOUR = { layout = "Grid4x4", mode = "OneShot" }
local SAP = { { 0, { 135, 155, 40 } }, { 1, { 80, 112, 30 } } }
local THORN = { { 0, { 105, 66, 38 } }, { 1, { 58, 36, 24 } } }

local function thorns(count, speed)
	return {
		name = "thorns",
		texture = "shard_flat",
		color = THORN,
		count = count,
		life = { 0.35, 0.6 },
		size = { { 0, 0.9 }, { 1, 0.3 } },
		transparency = { { 0, 0 }, { 0.7, 0.2 }, { 1, 1 } },
		speed = speed,
		spread = { 180, 180 },
		direction = "Top",
		accel = { 0, -30, 0 },
		drag = 1.5,
		rotation = { 0, 359 },
		rotSpeed = { -200, 200 },
		zOffset = 3,
	}
end

local function splat(size)
	return {
		name = "splat",
		texture = "splat_white_flip",
		color = SAP,
		count = 1,
		life = { 0.36, 0.36 },
		size = { { 0, size * 0.52 }, { 1, size } },
		transparency = { { 0, 0.6 }, { 0.12, 0.02 }, { 0.6, 0.15 }, { 1, 1 } },
		rotation = { 0, 359 },
		rotSpeed = { -60, 60 },
		flipbook = FOUR,
		zOffset = 2,
	}
end

return {
	id = "hit.green_bristle",
	name = "Bristlegoop Thorn Prick",
	kind = "hit",
	tier = "mid",
	host = "any",
	refHeight = 4,
	tags = { "dungeon", "meadow", "sap", "thorn", "slime", "melee", "splitter", "death" },
	blend = "normal",
	palette = {},
	tintable = false,
	pieces = { splat(3.4), thorns(6, { 7, 13 }) },
	variants = {
		death = {
			drop = { "splat", "thorns" },
			extra = {
				splat(5),
				thorns(10, { 8, 14 }),
				{
					name = "crack",
					texture = "crack_web",
					color = { { 0, { 95, 62, 36 } }, { 1, { 95, 62, 36 } } },
					at = "ground",
					flat = true,
					count = 1,
					life = { 0.8, 0.8 },
					size = { { 0, 1.5 }, { 0.2, 4.2 }, { 0.5, 5.58 }, { 1, 6 } },
					transparency = { { 0, 0.05 }, { 0.5, 0.3 }, { 0.8, 0.66 }, { 1, 1 } },
					zOffset = 0.2,
				},
			},
		},
	},
	source = {
		from = "Goo Lineage V2 (2026-11-22): the Meadow's Bristlegoop, one design of its own",
		art = "the library's pictures (ASSETS.md families)",
		licence = "the owner's own and free Creator Store pictures already in the library",
	},
}
