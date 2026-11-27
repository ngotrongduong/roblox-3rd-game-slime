-- CGHOW Lotus Bloom: CGHOW's "Flower FX in UE5 Niagara" (uQhhDxT4scI) rebuilt (2026-11-15,
-- docs/vfx/references/cghow/54-lotus-bloom.md). A real pink lotus: its bud rises out of the ground at the spot and
-- opens ring by ring, the outer petals first, into full bloom, the golden seed pod and its stamens showing in the
-- middle as it opens; golden pollen drifts up out of it, a few loose petals tumble away and pink sparkles twinkle round.
-- His flower is petal meshes laid in rings and opened by a material; here, as the owner asked (2026-11-15: one 3D
-- petal, put together into a bud and a whole lotus, then the bloom moved), it is ONE 3D petal (Models.lotus_petal:
-- ChatGPT's photoreal petal bent as a boat, tools/blender/lotus.py) cloned round three rings by the body's `bloom`, each
-- ring leaning out about its petals' feet over its own time; the pod is a second body that fades in as the flower opens
-- (its stamens would stick out of the bud). The rings are tools/blender/lotus.py's RINGS (it renders this flower).
local GOLD = { { 0, { 255, 245, 200 } }, { 1, { 255, 200, 90 } } }
local SIZE = 1.8
local LIFE = 3.4
local GROUND = { 0, -2.5, 0 }

return {
	id = "burst.cghow_lotus_bloom",
	name = "Lotus Bloom",
	kind = "burst",
	tier = "mid",
	host = "any",
	refHeight = 5,
	tags = { "cghow", "tutorial", "lotus", "flower", "bloom", "nature", "heal", "zen", "spring", "pink", "3d" },
	blend = "normal",
	palette = {},
	tintable = false,
	markers = { peak = 2.1 },
	bodies = {
		{
			-- the lotus: its bud rising out of the ground, then the outer ring opening first, the inner last
			model = "lotus_petal",
			at = GROUND,
			size = SIZE,
			life = LIFE,
			emerge = 0.35,
			transparency = { { 0, 1 }, { 0.03, 0 }, { 0.86, 0 }, { 1, 1 } },
			bloom = {
				{
					count = 5,
					radius = 0.14,
					lift = 0.06,
					size = 0.8,
					closed = -6,
					open = 46,
					roll = 16,
					start = 0.75,
					seconds = 1.2,
				},
				{
					count = 8,
					radius = 0.24,
					lift = 0.03,
					size = 0.92,
					closed = -3,
					open = 60,
					phase = 0.5,
					roll = 15,
					start = 0.6,
					seconds = 1.2,
				},
				{
					count = 10,
					radius = 0.34,
					size = 1,
					closed = 0,
					open = 74,
					phase = 0.25,
					roll = 14,
					start = 0.45,
					seconds = 1.2,
				},
			},
		},
		{
			-- the seed pod in its stamens, showing as the flower opens
			model = "lotus_pod",
			at = GROUND,
			size = SIZE,
			life = LIFE,
			transparency = { { 0, 1 }, { 0.24, 1 }, { 0.36, 0 }, { 0.86, 0 }, { 1, 1 } },
		},
	},
	pieces = {
		{
			-- a warm light opening in the flower's heart
			name = "heart",
			texture = "glow_soft",
			color = GOLD,
			at = "feet",
			offset = { 0, 1.5, 0 },
			count = 1,
			delay = 0.9,
			life = { 2.2, 2.2 },
			-- (faint: brighter, it reads as a pale bubble in front of the pod)
			size = { { 0, 0 }, { 0.3, 2.4 }, { 0.75, 2.1 }, { 1, 0 } },
			transparency = { { 0, 1 }, { 0.3, 0.75 }, { 0.75, 0.82 }, { 1, 1 } },
			lightEmission = 1,
			brightness = 1.2,
			zOffset = -1,
		},
		{
			-- golden pollen drifting up out of the open flower
			name = "pollen",
			texture = "glow_dot",
			color = GOLD,
			at = "feet",
			offset = { 0, 1.4, 0 },
			radius = 0.5,
			shape = "Disc",
			life = { 1.2, 2 },
			stream = { from = 1.1, to = 2.7, rate = { 12, 16 } },
			size = { { 0, 0 }, { 0.2, 0.16 }, { 0.8, 0.12 }, { 1, 0 } },
			transparency = { { 0, 0 }, { 0.7, 0.2 }, { 1, 1 } },
			speed = { 0.8, 1.6 },
			spread = { 25, 25 },
			direction = "Top",
			drag = 0.6,
			lightEmission = 1,
			brightness = 2,
		},
		{
			-- a few loose petals tumbling away, a random one each
			name = "petals",
			texture = "cg_lotus_petals",
			color = { { 0, { 255, 255, 255 } }, { 1, { 255, 255, 255 } } },
			at = "feet",
			offset = { 0, 1.6, 0 },
			radius = 1.6,
			shape = "Sphere",
			count = 6,
			delay = 1.4,
			life = { 1.8, 2.4 },
			size = { { 0, 0 }, { 0.1, 0.55 }, { 0.85, 0.5 }, { 1, 0 } },
			transparency = { { 0, 0 }, { 0.8, 0 }, { 1, 1 } },
			speed = { 1.5, 3 },
			spread = { 70, 70 },
			direction = "Top",
			drag = 1.2,
			accel = { 0, -1.5, 0 },
			rotation = { -180, 180 },
			rotSpeed = { -120, 120 },
			flipbook = { layout = "Grid2x2", mode = "Loop", fps = { 0, 0 }, random = true },
			lightEmission = 0,
			lightInfluence = 0.4,
			secondary = true,
		},
		{
			-- pink sparkles twinkling round
			name = "sparkles",
			texture = "spec_star",
			color = { { 0, { 255, 240, 250 } }, { 1, { 255, 130, 210 } } },
			at = "feet",
			offset = { 0, 2, 0 },
			radius = 2.6,
			shape = "Sphere",
			count = 22,
			delay = 1,
			life = { 0.6, 1.4 },
			size = { { 0, 0 }, { 0.3, 0.4 }, { 1, 0 } },
			transparency = { { 0, 0 }, { 1, 0.3 } },
			speed = { 0.5, 2 },
			spread = { 180, 180 },
			drag = 1,
			rotation = { -180, 180 },
			rotSpeed = { -90, 90 },
			lightEmission = 1,
			brightness = 3,
			secondary = true,
		},
	},
	source = {
		from = "CGHOW, Flower FX in UE5 Niagara (youtube.com/watch?v=uQhhDxT4scI), rebuilt 2026-11-15",
		art = "a 3D petal and seed pod built in Blender (tools/blender/lotus.py) on ChatGPT's photoreal drawings of a lotus petal and a lotus's middle; a ChatGPT petal atlas (cg_lotus_petals); a free Creator Store pack texture (spec_star)",
		licence = "ChatGPT output owned by the owner; the library's own meshes; Creator Store free assets (no scripts kept)",
	},
	notes = "A heal, a blessing, a zen stance or a garden's reward. A real flower: its petals and pod keep their own colours; the light, pollen and sparkles are light.",
}
