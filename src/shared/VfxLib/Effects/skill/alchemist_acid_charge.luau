-- Round 2: Boiling Verdigris.
-- The flask starts a chemical reaction that spreads around the
-- caster. A wet acid puddle grows underfoot while foam, bubbles
-- and falling liquid remain visible from the fight camera.

local GREEN = {
	{ 0, { 225, 255, 165 } },
	{ 0.45, { 155, 245, 75 } },
	{ 1, { 70, 165, 35 } },
}

local function pieces(level: number): { any }
	local diameter = ({ 3, 4, 5 })[level]
	local radius = ({ 1.45, 1.75, 2 })[level]
	local foamSize = ({ 1.45, 1.7, 1.95 })[level]
	local bubbleSize = ({ 0.50, 0.60, 0.72 })[level]

	local out: { any } = {
		{
			name = "growing_puddle",
			texture = "goo_acid_puddle",
			role = "keep",
			at = "ground",
			flat = true,
			locked = true,
			count = 1,
			life = { 0.94, 0.94 },
			size = {
				{ 0, diameter * 0.24 },
				{ 0.18, diameter * 0.65 },
				{ 0.65, diameter },
				{ 1, diameter * 1.03 },
			},
			transparency = {
				{ 0, 0.8 },
				{ 0.16, 0.12 },
				{ 0.75, 0.04 },
				{ 1, 1 },
			},
			rotation = { 20, 20 },
			lightEmission = 0,
		},
		{
			-- Foam is deliberately born outside the body,
			-- including the rear half facing the fight camera.
			name = "boiling_foam",
			texture = "acid_fizz_flip",
			color = GREEN,
			at = "body",
			offset = { 0, -0.7, 0 },
			radius = radius,
			height = 1.6,
			shape = "Cylinder",
			shapeStyle = "Surface",
			locked = true,
			direction = "Top",
			orientation = "FacingCamera",
			life = { 0.4, 0.55 },
			size = {
				{ 0, foamSize * 0.35 },
				{ 0.35, foamSize },
				{ 0.75, foamSize * 0.95 },
				{ 1, foamSize * 0.45 },
			},
			transparency = {
				{ 0, 0.6 },
				{ 0.18, 0.05 },
				{ 0.65, 0.12 },
				{ 1, 1 },
			},
			speed = { 2.2, 3.8 },
			spread = { 25, 25 },
			accel = { 0, 1.5, 0 },
			rotation = { -25, 25 },
			rotSpeed = { -35, 35 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 0.25,
			brightness = ({ 1.3, 1.45, 1.6 })[level],
			count = ({ 4, 5, 6 })[level],
			bursts = {
				{ 0.14, ({ 3, 4, 5 })[level] },
				{ 0.29, ({ 3, 4, 5 })[level] },
				{ 0.44, ({ 4, 5, 6 })[level] },
			},
		},
		{
			name = "overflow",
			texture = "acidDrop",
			role = "keep",
			at = "body",
			offset = { 0, 0.2, 0 },
			radius = radius,
			height = 0.65,
			shape = "Cylinder",
			shapeStyle = "Surface",
			locked = false,
			direction = "Bottom",
			orientation = "VelocityParallel",
			life = { 0.35, 0.48 },
			size = {
				{ 0, 0.3 },
				{ 0.2, ({ 0.45, 0.52, 0.6 })[level] },
				{ 1, 0.18 },
			},
			transparency = { { 0, 0.1 }, { 0.75, 0.1 }, { 1, 1 } },
			speed = { 2.5, 4 },
			spread = { 20, 20 },
			accel = { 0, -18, 0 },
			lightEmission = 0,
			count = ({ 3, 4, 5 })[level],
			delay = 0.08,
			bursts = {
				{ 0.23, ({ 3, 4, 5 })[level] },
				{ 0.38, ({ 3, 4, 5 })[level] },
				{ 0.52, ({ 3, 4, 5 })[level] },
			},
		},
	}

	if level >= 2 then
		table.insert(out, {
			name = "glossy_bubbles",
			texture = "bubble_gloss",
			color = GREEN,
			at = "body",
			offset = { 0, -0.7, 0 },
			radius = radius,
			height = 1.25,
			shape = "Cylinder",
			shapeStyle = "Surface",
			locked = true,
			direction = "Top",
			life = { 0.32, 0.5 },
			size = {
				{ 0, bubbleSize * 0.35 },
				{ 0.5, bubbleSize },
				{ 0.8, bubbleSize * 0.9 },
				{ 1, bubbleSize * 0.6 },
			},
			transparency = { { 0, 0.5 }, { 0.25, 0.05 }, { 0.8, 0.1 }, { 1, 1 } },
			speed = { 2, 4 },
			spread = { 30, 30 },
			lightEmission = 0.3,
			brightness = 1.5,
			count = if level == 2 then 5 else 7,
			bursts = {
				{ 0.16, if level == 2 then 5 else 7 },
				{ 0.32, if level == 2 then 5 else 7 },
				{ 0.48, if level == 2 then 5 else 7 },
			},
		})

		table.insert(out, {
			name = "wet_splashes",
			texture = "acidSplat",
			role = "keep",
			at = "ground",
			offset = { 0, 0.06, 0 },
			radius = radius * 0.8,
			height = 0.1,
			shape = "Disc",
			flat = true,
			locked = true,
			life = { 0.25, 0.35 },
			size = {
				{ 0, 0.3 },
				{ 0.2, if level == 2 then 1.25 else 1.5 },
				{ 1, 0.75 },
			},
			transparency = { { 0, 0.3 }, { 0.2, 0.05 }, { 1, 1 } },
			rotation = { -180, 180 },
			lightEmission = 0,
			count = 2,
			delay = 0.28,
			bursts = {
				{ 0.42, 2 },
				{ 0.56, if level == 2 then 2 else 3 },
			},
		})
	end

	if level == 3 then
		table.insert(out, {
			name = "hissing_curls",
			texture = "goo_heat_curl_flip",
			color = {
				{ 0, { 220, 255, 170 } },
				{ 1, { 100, 215, 65 } },
			},
			at = "body",
			offset = { 0, 0.1, 0 },
			radius = 1.9,
			height = 1.0,
			shape = "Cylinder",
			shapeStyle = "Surface",
			locked = true,
			direction = "Top",
			orientation = "FacingCamera",
			life = { 0.38, 0.52 },
			size = { { 0, 0.65 }, { 0.45, 2.5 }, { 1, 2.0 } },
			transparency = { { 0, 0.7 }, { 0.3, 0.08 }, { 0.75, 0.3 }, { 1, 1 } },
			speed = { 1.8, 3.0 },
			spread = { 20, 20 },
			rotation = { -25, 25 },
			rotSpeed = { -30, 30 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 1,
			brightness = 3,
			count = 3,
			delay = 0.10,
			bursts = { { 0.25, 3 }, { 0.43, 3 } },
		})
	end

	return out
end

return {
	id = "skill.alchemist_acid_charge",
	name = "Alchemist Acid Charge",
	kind = "skill",
	tier = "mid",
	host = "character",
	refHeight = 5,
	follow = true,
	tags = { "alchemist", "charge", "acid", "foam", "green", "bubbles" },
	blend = "normal+bloom",
	tintable = false,
	markers = { full = 0.75, peak = 0.62 },
	pieces = pieces(3),
	variants = {
		lv1 = { tier = "cheap", pieces = pieces(1) },
		lv2 = { tier = "mid", pieces = pieces(2) },
		lv3 = {},
	},
	defaultVariant = "lv3",
	source = {
		from = "Goo Lineage, goo-alchemist, 2026-11-25, review round 2",
		art = "library acid_fizz_flip, bubble_gloss; owner's acidDrop and acidSplat; ChatGPT goo_acid_puddle and goo_heat_curl_flip",
		licence = "owner's art and library assets",
	},
	notes = "Following charge. Puddle diameter 3/4/5 studs. Foam surrounds the caster rather than hiding at the hand. Cancel over 0.12 s on release.",
}
