-- Round 2: Amber Distillation.
-- Warm light envelops the shoulders; hot air rises around
-- the silhouette. The golden-orange floor ring establishes
-- the charge from every camera without resembling fire.

local HOT = {
	{ 0, { 255, 225, 150 } },
	{ 0.45, { 255, 140, 40 } },
	{ 1, { 235, 65, 20 } },
}

local HEAT = {
	{ 0, { 255, 230, 170 } },
	{ 0.55, { 255, 160, 65 } },
	{ 1, { 225, 85, 25 } },
}

local function pieces(level: number): { any }
	local glowSize = ({ 2.4, 3.2, 3.8 })[level]
	local ringSize = ({ 3.5, 4.3, 5.0 })[level]
	local curlSize = ({ 2.7, 3.2, 3.7 })[level]

	local out: { any } = {
		{
			name = "heated_reagent",
			texture = "glow_soft",
			color = HOT,
			at = "body",
			offset = { 0, 1.0, 0 },
			radius = ({ 1.1, 1.35, 1.55 })[level],
			height = 0.65,
			shape = "Cylinder",
			shapeStyle = "Surface",
			locked = true,
			life = { 0.35, 0.46 },
			size = {
				{ 0, glowSize * 0.45 },
				{ 0.45, glowSize },
				{ 1, glowSize * 0.7 },
			},
			transparency = {
				{ 0, 0.9 },
				{ 0.3, 0.48 },
				{ 0.65, 0.58 },
				{ 1, 1 },
			},
			speed = { 0.1, 0.3 },
			direction = "Top",
			lightEmission = 1,
			brightness = 1.4,
			count = 2,
			bursts = {
				{ 0.18, 2 },
				{ 0.35, if level == 1 then 2 else 3 },
				{ 0.48, if level == 3 then 3 else 2 },
			},
		},
		{
			name = "rising_heat",
			texture = "goo_heat_curl_flip",
			color = HEAT,
			at = "body",
			offset = { 0, 0.7, 0 },
			radius = ({ 1.35, 1.65, 1.9 })[level],
			height = 0.7,
			shape = "Cylinder",
			shapeStyle = "Surface",
			locked = true,
			orientation = "FacingCamera",
			direction = "Top",
			life = { 0.40, 0.55 },
			size = {
				{ 0, curlSize * 0.45 },
				{ 0.48, curlSize },
				{ 1, curlSize * 0.85 },
			},
			transparency = {
				{ 0, 0.45 },
				{ 0.25, 0.02 },
				{ 0.75, 0.15 },
				{ 1, 1 },
			},
			speed = { 2.4, 3.6 },
			spread = { 15, 15 },
			rotation = { -22, 22 },
			rotSpeed = { -25, 25 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 1,
			brightness = ({ 3.0, 3.5, 4.0 })[level],
			count = ({ 3, 4, 5 })[level],
			bursts = {
				{ 0.14, ({ 3, 4, 5 })[level] },
				{ 0.28, ({ 3, 4, 5 })[level] },
				{ 0.43, ({ 3, 4, 5 })[level] },
			},
		},
		{
			name = "warm_floor_ring",
			texture = "ring_fat_sharp",
			color = HOT,
			at = "ground",
			flat = true,
			locked = true,
			count = 1,
			life = { 0.84, 0.84 },
			size = {
				{ 0, ringSize * 0.45 },
				{ 0.25, ringSize * 0.8 },
				{ 0.72, ringSize },
				{ 1, ringSize * 1.04 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.18, 0.12 },
				{ 0.72, 0.06 },
				{ 1, 1 },
			},
			rotation = { 0, 0 },
			rotSpeed = { 35, 35 },
			flipbook = { layout = "Grid4x4", mode = "Loop", fps = { 12, 12 } },
			lightEmission = 1,
			brightness = ({ 1.4, 1.7, 2.1 })[level],
		},
	}

	if level >= 2 then
		table.insert(out, {
			name = "counter_current",
			texture = "goo_heat_curl_flip",
			color = {
				{ 0, { 255, 195, 100 } },
				{ 1, { 240, 85, 35 } },
			},
			at = "body",
			offset = { 0, 1.6, 0.2 },
			radius = 1.5,
			height = 0.5,
			shape = "Cylinder",
			shapeStyle = "Surface",
			locked = true,
			orientation = "FacingCamera",
			direction = "Top",
			life = { 0.4, 0.56 },
			size = {
				{ 0, 0.9 },
				{ 0.45, if level == 2 then 2.8 else 3.4 },
				{ 1, 2.2 },
			},
			transparency = { { 0, 0.7 }, { 0.3, 0.05 }, { 1, 1 } },
			speed = { 1.9, 3.0 },
			spread = { 20, 20 },
			rotation = { -35, -10 },
			rotSpeed = { 30, 60 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 1,
			brightness = 3.2,
			count = 3,
			delay = 0.09,
			bursts = { { 0.23, 3 }, { 0.38, 3 }, { 0.48, 3 } },
		})
	end

	if level == 3 then
		table.insert(out, {
			name = "rising_embers",
			texture = "ember_streak",
			color = HOT,
			at = "body",
			offset = { 0, 0.3, 0 },
			radius = 1.9,
			height = 1.6,
			shape = "Cylinder",
			shapeStyle = "Surface",
			locked = true,
			direction = "Top",
			orientation = "VelocityParallel",
			life = { 0.35, 0.48 },
			size = { { 0, 0.12 }, { 0.3, 0.48 }, { 1, 0.07 } },
			transparency = { { 0, 0.5 }, { 0.2, 0 }, { 1, 1 } },
			speed = { 3, 5 },
			spread = { 25, 25 },
			lightEmission = 1,
			brightness = 2.5,
			count = 5,
			delay = 0.13,
			bursts = { { 0.28, 5 }, { 0.43, 5 }, { 0.53, 5 } },
		})

		table.insert(out, {
			name = "distillation_flare",
			texture = "star_flare_big",
			color = {
				{ 0, { 255, 245, 205 } },
				{ 1, { 255, 135, 45 } },
			},
			at = "body",
			offset = { 0, 2.65, 0.35 },
			locked = true,
			count = 1,
			delay = 0.45,
			life = { 0.28, 0.28 },
			size = { { 0, 0.5 }, { 0.45, 2.4 }, { 1, 0.8 } },
			transparency = { { 0, 1 }, { 0.4, 0.12 }, { 1, 1 } },
			rotation = { 15, 15 },
			lightEmission = 1,
			brightness = 2.5,
		})
	end

	return out
end

return {
	id = "skill.alchemist_tonic_charge",
	name = "Alchemist Tonic Charge",
	kind = "skill",
	tier = "mid",
	host = "character",
	refHeight = 5,
	follow = true,
	tags = { "alchemist", "charge", "tonic", "amber", "heat" },
	blend = "normal+bloom",
	tintable = false,
	markers = { full = 0.7, peak = 0.58 },
	pieces = pieces(3),
	variants = {
		lv1 = { tier = "cheap", pieces = pieces(1) },
		lv2 = { tier = "mid", pieces = pieces(2) },
		lv3 = {},
	},
	defaultVariant = "lv3",
	source = {
		from = "Goo Lineage, goo-alchemist, 2026-11-25, review round 2",
		art = "ChatGPT goo_heat_curl_flip; library glow_soft, ring_fat_sharp, ember_streak, star_flare_big",
		licence = "owner's library assets",
	},
	notes = "Following charge. Warm shoulder glow, broad rising heat currents and 3.5/4.3/5-stud ground ring. No flames. Cancel over 0.12 s.",
}
