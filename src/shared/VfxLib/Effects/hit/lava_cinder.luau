-- Cindergob Ember Crack: a Slime Dungeon monster's blow on its target (Goo Lineage V2, 2026-11-22): an orange fire pop
-- and cinders flung out of it. The `death` variant is its fall (played on its own body): a fire curl, a cloud of black ash
-- and a ring of fire on the ground.
local FOUR = { layout = "Grid4x4", mode = "OneShot" }
local MAGMA = { { 0, { 255, 205, 80 } }, { 1, { 255, 100, 20 } } }

local function cinders(count, speed)
	return {
		name = "cinders",
		texture = "embers_fly",
		color = MAGMA,
		count = count,
		life = { 0.4, 0.7 },
		size = { { 0, 0.5 }, { 1, 0 } },
		transparency = { { 0, 0 }, { 1, 0.3 } },
		speed = speed,
		spread = { 180, 180 },
		direction = "Top",
		accel = { 0, -6, 0 },
		drag = 1.5,
		rotation = { 0, 359 },
		-- (dark-backed: worn fully added, or its grey square shows on a bright map)
		lightEmission = 1,
		brightness = 3,
		zOffset = 3,
	}
end

return {
	id = "hit.lava_cinder",
	name = "Cindergob Ember Crack",
	kind = "hit",
	tier = "mid",
	host = "any",
	refHeight = 4,
	tags = { "dungeon", "lava", "fire", "cinder", "slime", "melee", "bomber", "death" },
	blend = "normal",
	palette = {},
	tintable = false,
	pieces = {
		{
			name = "pop",
			texture = "hit_pop_b_flip",
			color = { { 0, { 255, 190, 80 } }, { 1, { 255, 120, 30 } } },
			count = 1,
			life = { 0.3, 0.3 },
			size = { { 0, 1.8 }, { 1, 3.6 } },
			transparency = { { 0, 0.6 }, { 0.12, 0.02 }, { 0.6, 0.15 }, { 1, 1 } },
			rotation = { 0, 359 },
			flipbook = FOUR,
			lightEmission = 0.5,
			zOffset = 2,
		},
		cinders(6, { 6, 12 }),
	},
	variants = {
		death = {
			drop = { "cinders" },
			extra = {
				cinders(10, { 7, 13 }),
				{
					name = "curl",
					texture = "fire_curl_flip",
					count = 1,
					life = { 0.6, 0.6 },
					size = { { 0, 2.8 }, { 1, 5.4 } },
					transparency = { { 0, 0.6 }, { 0.12, 0.02 }, { 0.6, 0.15 }, { 1, 1 } },
					rotation = { 0, 359 },
					flipbook = FOUR,
					lightEmission = 0.3,
					zOffset = 2,
				},
				{
					name = "ash",
					texture = "ash_cloud",
					color = { { 0, { 70, 62, 66 } }, { 1, { 70, 62, 66 } } },
					count = 2,
					life = { 0.6, 0.9 },
					size = { { 0, 1.8 }, { 1, 4.68 } },
					transparency = { { 0, 0.4 }, { 0.2, 0.15 }, { 1, 1 } },
					speed = { 2, 5 },
					spread = { 180, 180 },
					direction = "Top",
					accel = { 0, 1.5, 0 },
					drag = 2,
					rotation = { 0, 359 },
					rotSpeed = { -40, 40 },
					zOffset = 0,
				},
				{
					name = "ring",
					texture = "ring_fringed",
					color = { { 0, { 255, 140, 40 } }, { 1, { 255, 90, 20 } } },
					at = "ground",
					flat = true,
					count = 1,
					life = { 0.65, 0.65 },
					size = { { 0, 2 }, { 0.2, 5.6 }, { 0.5, 7.44 }, { 1, 8 } },
					transparency = { { 0, 0.05 }, { 0.5, 0.3 }, { 0.8, 0.66 }, { 1, 1 } },
					zOffset = 0.2,
				},
			},
		},
	},
	source = {
		from = "Goo Lineage V2 (2026-11-22): the Ember Lava's Cindergob, one design of its own",
		art = "the library's pictures (ASSETS.md families)",
		licence = "the owner's own and free Creator Store pictures already in the library",
	},
}
