-- CGHOW Crack Rays: CGHOW's "Crack Rays" (bm_Tv_MyNhE) rebuilt (2026-11-15,
-- docs/vfx/references/cghow/47-crack-rays.md). The ground splits open and light pours up out of it: branching
-- cracks run over the floor, their jagged walls glowing bright pink at the foot and fading to nothing a stud or two
-- up, a second set in mint turned across the first; a pink glow fills the floor, a flash, pink and mint sparks rise
-- out of the cracks and dust kicks up. His cracks are a mesh of crack walls with a panning gradient; here they are the
-- library's own seeded branching cracks made in Blender (tools/blender/crack_rays.py), PAINTED with ChatGPT tiles of
-- rays of uneven height (cg_rays_pink_paint, cg_rays_mint_paint) made clear: only the rays show (lesson 338).
local PINK = { { 0, { 255, 220, 240 } }, { 1, { 255, 90, 190 } } }
local MINT = { { 0, { 220, 255, 240 } }, { 1, { 80, 240, 190 } } }
local STAND = 1.5 -- (how long the cracks glow)

return {
	id = "burst.cghow_crack_rays",
	name = "Crack Rays",
	kind = "burst",
	tier = "heavy",
	host = "character",
	refHeight = 5,
	tags = { "cghow", "tutorial", "crack", "rays", "ground", "fissure", "light", "slam", "pink", "mint" },
	blend = "additive",
	palette = {},
	tintable = false,
	markers = { peak = 0.2 },
	bodies = {
		{
			-- the pink cracks with their walls of light
			model = "crack_rays_pink",
			at = { 0, -2.5, 0 }, -- (its feet on the ground under the root)
			size = 1.9,
			delay = 0,
			life = STAND,
			emerge = 0.15,
			transparency = { { 0, 0.2 }, { 0.7, 0.3 }, { 1, 1 } },
		},
		{
			-- ... the mint set turned across them
			model = "crack_rays_mint",
			at = { 0.6, -2.5, -0.4 },
			turn = 35,
			size = 1.5,
			delay = 0.06,
			life = STAND - 0.1,
			emerge = 0.15,
			transparency = { { 0, 0.2 }, { 0.7, 0.3 }, { 1, 1 } },
		},
	},
	pieces = {
		{
			-- a pink glow filling the floor
			name = "glow",
			texture = "glow_soft",
			color = PINK,
			at = "ground",
			flat = true,
			count = 1,
			life = { STAND, STAND },
			size = { { 0, 3 }, { 0.12, 10 }, { 1, 9 } },
			transparency = { { 0, 0.5 }, { 0.15, 0.45 }, { 0.8, 0.6 }, { 1, 1 } },
			speed = { 0.01, 0.01 },
			lightEmission = 1,
			brightness = 1,
		},
		{
			-- a flash as the ground splits
			name = "flash",
			texture = "flare_burst",
			color = PINK,
			at = "feet",
			count = 1,
			life = { 0.25, 0.25 },
			size = { { 0, 3 }, { 1, 8 } },
			transparency = { { 0, 0.1 }, { 1, 1 } },
			rotation = { -180, 180 },
			lightEmission = 1,
			brightness = 2,
			zOffset = 1,
		},
		{
			-- pink sparks rising out of the cracks
			name = "sparks_pink",
			texture = "glow_dot",
			color = PINK,
			at = "ground",
			radius = 4,
			shape = "Disc",
			direction = "Top",
			count = 26,
			life = { 0.6, 1.2 },
			size = { { 0, 0.3 }, { 1, 0 } },
			transparency = { { 0, 0 }, { 1, 0.3 } },
			speed = { 3, 7 },
			spread = { 12, 12 },
			drag = 1,
			lightEmission = 1,
			brightness = 3,
		},
		{
			-- ... and mint ones
			name = "sparks_mint",
			texture = "glow_dot",
			color = MINT,
			at = "ground",
			radius = 3.4,
			shape = "Disc",
			direction = "Top",
			count = 18,
			delay = 0.06,
			life = { 0.6, 1.2 },
			size = { { 0, 0.28 }, { 1, 0 } },
			transparency = { { 0, 0 }, { 1, 0.3 } },
			speed = { 3, 7 },
			spread = { 12, 12 },
			drag = 1,
			lightEmission = 1,
			brightness = 3,
		},
		{
			-- dust kicked up as it breaks
			name = "dust",
			texture = "dust_cloud",
			color = { { 0, { 200, 170, 190 } }, { 1, { 120, 105, 120 } } },
			at = "feet",
			count = 8,
			life = { 0.8, 1.2 },
			size = { { 0, 2 }, { 1, 4.5 } },
			transparency = { { 0, 0.5 }, { 1, 1 } },
			speed = { 5, 9 },
			spread = { 0, 180 },
			direction = "Front",
			drag = 3,
			rotation = { -180, 180 },
			rotSpeed = { -30, 30 },
			lightEmission = 0,
			lightInfluence = 0.6,
			secondary = true,
		},
	},
	light = {
		color = { 255, 110, 200 },
		range = 18,
		keys = { { 0, 0 }, { 0.05, 5 }, { 0.4, 2 }, { STAND, 0 } },
	},
	source = {
		from = "CGHOW, Crack Rays (youtube.com/watch?v=bm_Tv_MyNhE), rebuilt 2026-11-15",
		art = "the library's Blender cracks (tools/blender/crack_rays.py); ChatGPT pictures drawn for the library (cg_rays_pink_paint, cg_rays_mint_paint); free Creator Store pack textures (glow_soft, flare_burst, glow_dot, dust_cloud)",
		licence = "ChatGPT output owned by the owner; Creator Store free assets (no scripts kept)",
	},
	notes = "Play where something slams the ground (a landing, a ground pound, a boss's stomp): the cracks open in a moment and glow a second and a half. They are real 3D walls of light, so they read from every side.",
}
