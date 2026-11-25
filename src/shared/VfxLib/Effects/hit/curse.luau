-- Round 3: Fractured Vitality.
-- Preserve the successful overhead heart and contracting ring.
-- Replace the nearly invisible shadow cloud with readable,
-- luminous lavender-violet smoke.
-- lv3 adds a separate soft heart halo and falling dark drips.
-- Stay within the hit kind's five emitters and forty particles.

local VIOLET = {
	{ 0, { 235, 195, 255 } },
	{ 0.38, { 200, 115, 255 } },
	{ 0.75, { 165, 65, 240 } },
	{ 1, { 110, 40, 180 } },
}

local SMOKE = {
	{ 0, { 225, 165, 255 } },
	{ 0.35, { 190, 105, 250 } },
	{ 0.7, { 150, 65, 220 } },
	{ 1, { 95, 35, 150 } },
}

local function pieces(level: number): { any }
	local heartSize = ({ 1.7, 1.85, 2.2 })[level]
	local ringSize = ({ 3.1, 3.6, 4.1 })[level]
	local heartLift = if level == 3 then 1.2 else 1.0

	local out: { any } = {
		{
			-- The accepted warning silhouette.
			-- lv3 is now slightly larger, with additional
			-- clearance above the foe to match its new size.
			name = "fractured_heart",
			texture = "goo_broken_heart_flip",
			color = VIOLET,
			at = "head",
			offset = { 0, heartLift, 0 },
			locked = true,
			orientation = "FacingCamera",
			count = 1,
			life = { 0.90, 0.90 },
			size = {
				{ 0, heartSize * 0.65 },
				{ 0.18, heartSize },
				{ 0.65, heartSize },
				{ 1, heartSize * 0.85 },
			},
			transparency = {
				{ 0, 0.35 },
				{ 0.12, 0 },
				{ 0.7, 0 },
				{ 0.86, 0.25 },
				{ 1, 1 },
			},
			direction = "Top",
			speed = { 0.1, 0.1 },
			rotation = { 0, 0 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 1,
			brightness = ({ 3.0, 3.3, 3.6 })[level],
			zOffset = 0.45,
		},
		{
			-- Preserve the successful ground ring.
			name = "constriction",
			texture = "ring_fat_sharp",
			color = {
				{ 0, { 180, 95, 255 } },
				{ 0.4, { 145, 55, 240 } },
				{ 1, { 95, 25, 155 } },
			},
			at = "ground",
			offset = { 0, 0.04, 0 },
			flat = true,
			locked = true,
			count = 1,
			life = { 0.7, 0.7 },
			size = {
				{ 0, ringSize },
				{ 0.35, ringSize * 0.94 },
				{ 0.75, ringSize * 0.8 },
				{ 1, ringSize * 0.6 },
			},
			transparency = {
				{ 0, 0.75 },
				{ 0.15, if level == 1 then 0.18 else 0.06 },
				{ 0.55, 0.12 },
				{ 1, 1 },
			},
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 1,
			brightness = ({ 1.8, 2.1, 2.8 })[level],
			rotation = { 0, 0 },
			rotSpeed = { -45, -45 },
		},
	}

	if level >= 2 then
		local radius = if level == 2 then 1.4 else 1.55
		local smokeSize = if level == 2 then 1.65 else 1.95
		local smokeCount = if level == 2 then 6 else 8

		table.insert(out, {
			-- One consolidated luminous smoke layer.
			-- The previous two dark smoke emitters are
			-- replaced with this brighter outer cylinder.
			-- This frees a slot for the lv3 heart halo.
			name = "wrapping_shadow",
			texture = "cg_smoke_wisp_flip",
			color = SMOKE,
			at = "body",
			offset = { 0, -0.35, 0 },
			radius = radius,
			height = 1.65,
			shape = "Cylinder",
			shapeStyle = "Surface",
			locked = true,
			direction = "Top",
			orientation = "FacingCamera",
			life = { 0.48, 0.62 },
			size = {
				{ 0, smokeSize * 0.55 },
				{ 0.25, smokeSize },
				{ 0.6, smokeSize * 0.95 },
				{ 1, smokeSize * 0.65 },
			},
			transparency = {
				{ 0, 0.45 },
				{ 0.15, 0.04 },
				{ 0.55, 0.12 },
				{ 0.8, 0.4 },
				{ 1, 1 },
			},
			speed = { 1.4, 2.5 },
			spread = { 32, 32 },
			rotation = { -65, 65 },
			rotSpeed = { -120, -55 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 0.85,
			lightInfluence = 0,
			brightness = if level == 2 then 1.65 else 1.95,
			count = smokeCount,
			bursts = {
				{ 0.12, smokeCount },
				{ 0.25, if level == 2 then 4 else 6 },
			},
		})
	end

	if level == 3 then
		table.insert(out, {
			-- A quiet violet aura behind the broken heart.
			-- Its low opacity preserves the dark crack and
			-- keeps the icon recognizable as a broken heart.
			name = "heart_halo",
			texture = "glow_soft",
			color = {
				{ 0, { 175, 75, 255 } },
				{ 0.4, { 155, 55, 240 } },
				{ 1, { 95, 25, 180 } },
			},
			at = "head",
			offset = { 0, heartLift, 0 },
			locked = true,
			orientation = "FacingCamera",
			count = 1,
			delay = 0.02,
			life = { 0.88, 0.88 },
			size = {
				{ 0, 0.8 },
				{ 0.18, 2.7 },
				{ 0.45, 2.9 },
				{ 0.75, 2.45 },
				{ 1, 1.4 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.18, 0.58 },
				{ 0.45, 0.55 },
				{ 0.75, 0.72 },
				{ 1, 1 },
			},
			direction = "Top",
			speed = { 0.1, 0.1 },
			lightEmission = 1,
			lightInfluence = 0,
			brightness = 1.25,
			zOffset = -0.15,
		})

		table.insert(out, {
			-- Heavy dark-violet droplets fall down the
			-- outside of the foe. A lighter purple edge
			-- keeps them visible against the dark floor.
			-- Unlike the rising smoke, these are narrow,
			-- downward-moving liquid curse streaks.
			name = "falling_curse_threads",
			texture = "droplet_gloss",
			color = {
				{ 0, { 150, 65, 215 } },
				{ 0.25, { 110, 40, 175 } },
				{ 0.65, { 80, 25, 130 } },
				{ 1, { 45, 15, 75 } },
			},
			at = "body",
			offset = { 0, 0.95, 0 },
			radius = 1.5,
			height = 0.5,
			shape = "Cylinder",
			shapeStyle = "Surface",
			locked = false,
			direction = "Bottom",
			orientation = "VelocityParallel",
			life = { 0.32, 0.45 },
			size = {
				{ 0, 0.48 },
				{ 0.2, 0.8 },
				{ 0.65, 0.7 },
				{ 1, 0.22 },
			},
			transparency = {
				{ 0, 0.3 },
				{ 0.12, 0.02 },
				{ 0.7, 0.12 },
				{ 1, 1 },
			},
			speed = { 2.8, 4.0 },
			spread = { 12, 12 },
			accel = { 0, -9, 0 },
			rotation = { -8, 8 },
			lightEmission = 0.35,
			lightInfluence = 0,
			brightness = 1.4,
			count = 5,
			delay = 0.06,
			bursts = {
				{ 0.19, 5 },
				{ 0.34, 5 },
			},
		})
	end

	return out
end

return {
	id = "hit.curse",
	name = "Curse Mark",
	kind = "hit",
	tier = "mid",
	host = "character",
	refHeight = 3,
	follow = true,
	tags = { "alchemist", "curse", "hit", "violet", "smoke", "broken_heart" },
	blend = "normal+bloom",
	tintable = false,
	markers = { full = 1.05, peak = 0.30 },
	pieces = pieces(3),
	variants = {
		lv1 = { tier = "cheap", pieces = pieces(1) },
		lv2 = { tier = "mid", pieces = pieces(2) },
		lv3 = {},
	},
	defaultVariant = "lv3",
	source = {
		from = "Goo Lineage, goo-alchemist, 2026-11-25, review round 3",
		art = "ChatGPT goo_broken_heart_flip; library ring_fat_sharp, cg_smoke_wisp_flip, glow_soft and droplet_gloss",
		licence = "owner's library assets",
	},
	notes = "Play FOLLOW on foeModel. lv1 heart and ring preserved; lv2 luminous violet smoke surrounds the body; lv3 denser smoke, larger heart, soft violet halo and falling dark-violet droplets. Five emitters and forty particles at lv3. No spin, ride or dynamic light.",
}
