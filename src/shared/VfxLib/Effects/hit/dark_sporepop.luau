-- Sporepop Spore Smack: a Slime Dungeon monster's blow on its target (Goo Lineage V2, 2026-11-22): a violet splat
-- and glossy teal spore bubbles. The `death` variant is its fall (played on its own body): a puff of the owner's spores,
-- more bubbles and a bubble ring on the ground.
local TEAL = { { 0, { 90, 215, 195 } }, { 1, { 50, 170, 160 } } }
local VIOLET = { { 0, { 190, 80, 235 } }, { 1, { 130, 40, 190 } } }

local function bubbles(count, speed)
	return {
		name = "bubbles",
		texture = "bubble_gloss",
		color = TEAL,
		count = count,
		life = { 0.4, 0.8 },
		size = { { 0, 0.3 }, { 0.4, 0.9 }, { 1, 0 } },
		transparency = { { 0, 0 }, { 1, 0 } },
		speed = speed,
		spread = { 180, 180 },
		direction = "Top",
		accel = { 0, 2, 0 },
		drag = 1.5,
		rotation = { 0, 359 },
		lightEmission = 0.3,
		zOffset = 3,
	}
end

return {
	id = "hit.dark_sporepop",
	name = "Sporepop Spore Smack",
	kind = "hit",
	tier = "mid",
	host = "any",
	refHeight = 4,
	tags = { "dungeon", "grove", "spore", "bubble", "slime", "melee", "bomber", "death" },
	blend = "normal",
	palette = {},
	tintable = false,
	pieces = {
		{
			name = "splat",
			texture = "impact_splat",
			color = VIOLET,
			count = 1,
			life = { 0.3, 0.3 },
			size = { { 0, 1.8 }, { 1, 3.5 } },
			transparency = { { 0, 0.6 }, { 0.12, 0.02 }, { 0.6, 0.15 }, { 1, 1 } },
			rotation = { 0, 359 },
			rotSpeed = { -60, 60 },
			zOffset = 2,
		},
		bubbles(5, { 5, 10 }),
	},
	variants = {
		death = {
			drop = { "bubbles" },
			extra = {
				bubbles(9, { 6, 12 }),
				{
					name = "spores",
					texture = "spore",
					role = "keep",
					count = 7,
					life = { 0.6, 1 },
					size = { { 0, 0.5 }, { 0.3, 0.9 }, { 1, 0 } },
					transparency = { { 0, 0 }, { 0.75, 0.15 }, { 1, 1 } },
					speed = { 3, 7 },
					spread = { 180, 180 },
					direction = "Top",
					accel = { 0, -2, 0 },
					drag = 1.2,
					rotation = { 0, 359 },
					rotSpeed = { -90, 90 },
					zOffset = 3,
				},
				{
					name = "ring",
					texture = "ring_bubble",
					color = { { 0, { 150, 240, 110 } }, { 1, { 90, 200, 150 } } },
					at = "ground",
					flat = true,
					count = 1,
					life = { 0.65, 0.65 },
					size = { { 0, 1.75 }, { 0.2, 4.9 }, { 0.5, 6.5 }, { 1, 7 } },
					transparency = { { 0, 0.05 }, { 0.5, 0.3 }, { 0.8, 0.66 }, { 1, 1 } },
					zOffset = 0.2,
				},
			},
		},
	},
	source = {
		from = "Goo Lineage V2 (2026-11-22): the Mushroom Grove's Sporepop, one design of its own",
		art = "the library's pictures (ASSETS.md families), owner art kept as drawn (spore)",
		licence = "the owner's own and free Creator Store pictures already in the library",
	},
}
