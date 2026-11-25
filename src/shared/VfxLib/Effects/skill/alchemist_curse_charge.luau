-- Round 2: Nightshade Spirit.
-- The curse winds around the caster, rising from a dark
-- violet floor ring. Higher levels form distinct overhead
-- apparitions. The caster's body no longer hides the effect.

local VIOLET = {
	{ 0, { 225, 185, 255 } },
	{ 0.45, { 165, 75, 245 } },
	{ 1, { 95, 35, 175 } },
}

local DARK = {
	{ 0, { 115, 65, 155 } },
	{ 0.5, { 65, 30, 95 } },
	{ 1, { 28, 15, 45 } },
}

local function pieces(level: number): { any }
	local radius = ({ 1.45, 1.7, 1.95 })[level]
	local ringSize = ({ 3.5, 4.2, 5 })[level]
	local smokeSize = ({ 1.65, 1.95, 2.2 })[level]

	local out: { any } = {
		{
			name = "curse_floor_ring",
			texture = "ring_fat_sharp",
			color = {
				{ 0, { 145, 65, 230 } },
				{ 1, { 70, 25, 135 } },
			},
			at = "ground",
			flat = true,
			locked = true,
			count = 1,
			life = { 0.95, 0.95 },
			size = {
				{ 0, ringSize * 0.65 },
				{ 0.28, ringSize },
				{ 0.72, ringSize * 0.9 },
				{ 1, ringSize * 0.65 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.2, 0.1 },
				{ 0.7, 0.06 },
				{ 1, 1 },
			},
			rotation = { 0, 0 },
			rotSpeed = { -40, -40 },
			flipbook = { layout = "Grid4x4", mode = "Loop", fps = { 12, 12 } },
			lightEmission = 1,
			brightness = ({ 1.6, 1.85, 2.2 })[level],
		},
		{
			name = "dark_threads",
			texture = "cg_shadow_swirl_flip",
			color = DARK,
			at = "body",
			offset = { 0, -0.6, 0 },
			radius = radius,
			height = 2.2,
			shape = "Cylinder",
			shapeStyle = "Surface",
			locked = true,
			direction = "Top",
			orientation = "FacingCamera",
			life = { 0.48, 0.62 },
			size = {
				{ 0, smokeSize * 0.4 },
				{ 0.45, smokeSize },
				{ 0.8, smokeSize * 0.9 },
				{ 1, smokeSize * 0.55 },
			},
			transparency = {
				{ 0, 0.65 },
				{ 0.2, 0.06 },
				{ 0.7, 0.16 },
				{ 1, 1 },
			},
			speed = { 1.6, 2.7 },
			spread = { 25, 25 },
			rotation = { -180, 180 },
			rotSpeed = { 70, 130 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 0,
			lightInfluence = 0,
			count = ({ 4, 5, 6 })[level],
			bursts = {
				{ 0.15, ({ 4, 5, 6 })[level] },
				{ 0.31, ({ 4, 5, 6 })[level] },
				{ 0.48, ({ 4, 5, 6 })[level] },
			},
		},
		{
			name = "violet_tendrils",
			texture = "cg_smoke_wisp_flip",
			color = VIOLET,
			at = "body",
			offset = { 0, -0.3, 0 },
			radius = radius + 0.1,
			height = 1.8,
			shape = "Cylinder",
			shapeStyle = "Surface",
			locked = true,
			direction = "Top",
			orientation = "FacingCamera",
			life = { 0.42, 0.6 },
			size = {
				{ 0, 0.6 },
				{ 0.4, smokeSize * 0.95 },
				{ 1, smokeSize * 0.6 },
			},
			transparency = { { 0, 0.75 }, { 0.24, 0.12 }, { 0.7, 0.25 }, { 1, 1 } },
			speed = { 2.3, 3.6 },
			spread = { 25, 25 },
			rotation = { -60, 60 },
			rotSpeed = { -100, -50 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 0.35,
			brightness = 1.6,
			count = ({ 3, 4, 5 })[level],
			delay = 0.04,
			bursts = {
				{ 0.18, ({ 3, 4, 5 })[level] },
				{ 0.33, ({ 3, 4, 5 })[level] },
				{ 0.49, ({ 3, 4, 5 })[level] },
			},
		},
	}

	if level >= 2 then
		table.insert(out, {
			name = "curse_omen",
			texture = "goo_broken_heart_flip",
			color = VIOLET,
			at = "body",
			offset = {
				if level == 2 then 0 else -1.15,
				3.4,
				0.15,
			},
			locked = true,
			orientation = "FacingCamera",
			count = 1,
			delay = 0.25,
			life = { 0.86, 0.86 },
			size = {
				{ 0, 0.75 },
				{ 0.35, if level == 2 then 2.0 else 1.8 },
				{ 1, 1.7 },
			},
			transparency = {
				{ 0, 0.55 },
				{ 0.25, 0.02 },
				{ 0.75, 0.1 },
				{ 1, 1 },
			},
			speed = { 0.15, 0.15 },
			direction = "Top",
			rotation = { 0, 0 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 1,
			brightness = 2.5,
			zOffset = 0.35,
		})
	end

	if level == 3 then
		table.insert(out, {
			name = "spirit_skull",
			texture = "cg_ghost_skull",
			color = VIOLET,
			at = "body",
			offset = { 1.0, 3.05, 0.15 },
			locked = true,
			orientation = "FacingCamera",
			direction = "Top",
			count = 1,
			delay = 0.27,
			life = { 0.78, 0.78 },
			size = {
				{ 0, 0.75 },
				{ 0.45, 2.3 },
				{ 0.75, 2.3 },
				{ 1, 1.6 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.22, 0.08 },
				{ 0.65, 0.05 },
				{ 1, 1 },
			},
			speed = { 0.55, 0.55 },
			rotation = { -8, 8 },
			lightEmission = 1,
			brightness = 2.2,
			zOffset = 0.3,
		})

		table.insert(out, {
			name = "spirit_fragments",
			texture = "star_twinkle",
			color = VIOLET,
			at = "body",
			offset = { 0, 2.5, 0 },
			radius = 1.7,
			height = 0.45,
			shape = "Cylinder",
			shapeStyle = "Surface",
			locked = true,
			direction = "Top",
			life = { 0.25, 0.4 },
			size = { { 0, 0.15 }, { 0.3, 0.4 }, { 1, 0.05 } },
			transparency = { { 0, 0.55 }, { 0.2, 0.05 }, { 1, 1 } },
			speed = { 1, 2 },
			spread = { 65, 65 },
			rotation = { -180, 180 },
			lightEmission = 1,
			brightness = 1.9,
			count = 4,
			delay = 0.24,
			bursts = { { 0.38, 4 }, { 0.52, 4 } },
		})
	end

	return out
end

return {
	id = "skill.alchemist_curse_charge",
	name = "Alchemist Curse Charge",
	kind = "skill",
	tier = "mid",
	host = "character",
	refHeight = 5,
	follow = true,
	tags = { "alchemist", "charge", "curse", "violet", "skull", "smoke" },
	blend = "normal+bloom",
	tintable = false,
	markers = { full = 0.8, peak = 0.65 },
	pieces = pieces(3),
	variants = {
		lv1 = { tier = "cheap", pieces = pieces(1) },
		lv2 = { tier = "mid", pieces = pieces(2) },
		lv3 = {},
	},
	defaultVariant = "lv3",
	source = {
		from = "Goo Lineage, goo-alchemist, 2026-11-25, review round 2",
		art = "library ring_fat_sharp, cg_shadow_swirl_flip, cg_smoke_wisp_flip, cg_ghost_skull, star_twinkle; ChatGPT goo_broken_heart_flip",
		licence = "owner's library assets",
	},
	notes = "Following charge. Dark threads and luminous violet tendrils surround the body. lv2 forms a broken heart overhead; lv3 adds a separate skull. No spin or ride. Cancel over 0.12 s.",
}
