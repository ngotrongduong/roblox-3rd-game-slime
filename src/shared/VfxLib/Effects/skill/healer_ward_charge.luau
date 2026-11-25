-- Pearlglass Ward — review round 3.
--
-- Self-score, round 2: 84/100.
-- The large hollow pearlglass shape is successful. Preserve it.
-- The level progression is insufficient because the additional
-- horizontal layers overlap too closely and have similar silhouettes.
--
-- Round 3 hierarchy:
-- lv1: one standing pearlglass ring and one waist ring.
-- lv2: a separate upper pearlglass ring.
-- lv3: a further elevated crown, contracting inner rim and pearl glints.
-- Expected score: 90/100, pending Studio review.

local STAFF = { 0.6, 0.5, -1.4 }

local PEARL = {
	{ 0, { 89, 170, 239 } },
	{ 0.45, { 151, 215, 255 } },
	{ 1, { 193, 239, 255 } },
}

local ICE = {
	{ 0, { 111, 199, 237 } },
	{ 0.5, { 191, 239, 255 } },
	{ 1, { 146, 218, 245 } },
}

local function makePieces(level: number)
	local shield = ({ 6.4, 7.0, 7.5 })[level]
	local band = ({ 5.8, 6.5, 7.0 })[level]
	local seed = ({ 1.8, 2.0, 2.2 })[level]
	local turn = ({ 28, 36, 44 })[level]

	local pieces = {
		{
			name = "staff_seed",
			texture = "glow_soft",
			at = "body",
			offset = STAFF,
			color = { 131, 212, 255 },
			locked = true,
			count = 1,
			life = { 0.92, 0.92 },
			size = {
				{ 0, seed * 0.22 },
				{ 0.14, seed * 0.7 },
				{ 0.65, seed },
				{ 1, seed * 0.85 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.12, 0.25 },
				{ 0.55, 0.32 },
				{ 0.86, 0.2 },
				{ 1, 1 },
			},
			lightEmission = 1,
			brightness = 1.35,
		},
		{
			-- Preserve round 2's successful standing ring.
			name = "standing_pearl_ward",
			texture = "goo_ward_pearlglass",
			at = "body",
			offset = { 0, 0.2, 0 },
			color = PEARL,
			locked = true,
			count = 1,
			delay = 0.025,
			life = { 0.895, 0.895 },
			size = {
				{ 0, shield * 0.28 },
				{ 0.15, shield * 0.7 },
				{ 0.45, shield * 0.91 },
				{ 0.76, shield },
				{ 1, shield },
			},
			transparency = {
				{ 0, 1 },
				{ 0.14, 0.28 },
				{ 0.45, 0.12 },
				{ 0.78, 0.02 },
				{ 1, 1 },
			},
			rotation = { 20, 20 },
			rotSpeed = { turn, turn },
			lightEmission = 1,
			brightness = ({ 1.5, 1.65, 1.8 })[level],
		},
		{
			name = "circling_pearl_band",
			texture = "goo_ward_pearlglass",
			at = "body",
			offset = { 0, -0.85, 0 },
			color = ICE,
			flat = true,
			locked = true,
			count = 1,
			delay = 0.065,
			life = { 0.855, 0.855 },
			size = {
				{ 0, band * 0.45 },
				{ 0.25, band * 0.8 },
				{ 0.77, band },
				{ 1, band },
			},
			transparency = {
				{ 0, 1 },
				{ 0.12, 0.45 },
				{ 0.45, 0.25 },
				{ 0.78, 0.18 },
				{ 1, 1 },
			},
			rotation = { 75, 75 },
			rotSpeed = { -52, -52 },
			lightEmission = 1,
			brightness = ({ 1.25, 1.4, 1.55 })[level],
		},
	}

	if level >= 2 then
		local upper = if level == 2 then 5.5 else 6.0

		table.insert(pieces, {
			-- Clearly separated from the lower band.
			-- The opposite turn remains visible in motion.
			name = "upper_pearl_band",
			texture = "goo_ward_pearlglass",
			at = "body",
			offset = { 0, 1.85, 0 },
			color = { 162, 231, 255 },
			flat = true,
			locked = true,
			count = 1,
			delay = 0.15,
			life = { 0.77, 0.77 },
			size = {
				{ 0, upper * 0.35 },
				{ 0.35, upper * 0.85 },
				{ 0.72, upper },
				{ 1, upper * 0.95 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.18, 0.42 },
				{ 0.55, 0.16 },
				{ 0.76, 0.08 },
				{ 1, 1 },
			},
			rotation = { -25, -25 },
			rotSpeed = { 75, 75 },
			lightEmission = 1,
			brightness = 1.55,
		})

		table.insert(pieces, {
			name = "floating_pearls",
			texture = "bubble_gloss",
			at = "body",
			offset = { 0, 0.6, 0 },
			color = { 147, 214, 255 },
			radius = if level == 2 then 2.7 else 3.0,
			shape = "Sphere",
			shapeStyle = "Surface",
			direction = "Top",
			spread = { 25, 25 },
			locked = true,
			bursts = if level == 2 then { { 0.22, 2 }, { 0.49, 2 } } else { { 0.16, 2 }, { 0.35, 2 }, { 0.53, 2 } },
			life = { 0.38, 0.52 },
			speed = { 0.3, 0.7 },
			rotation = { -35, 35 },
			rotSpeed = { -20, 20 },
			size = {
				{ 0, 0.12 },
				{ 0.25, if level == 2 then 0.45 else 0.55 },
				{ 0.65, 0.4 },
				{ 1, 0.15 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.18, 0.25 },
				{ 0.65, 0.42 },
				{ 1, 1 },
			},
			lightEmission = 0.45,
			brightness = 1.15,
		})
	end

	if level == 3 then
		table.insert(pieces, {
			-- The final crown is genuinely ABOVE the head.
			-- Smaller than the shoulder band, so it does not merge
			-- with the other rings in the overhead view.
			name = "high_pearl_crown",
			texture = "goo_ward_pearlglass",
			at = "body",
			offset = { 0, 3.25, 0 },
			color = { 208, 249, 255 },
			flat = true,
			locked = true,
			count = 1,
			delay = 0.25,
			life = { 0.67, 0.67 },
			size = {
				{ 0, 1.2 },
				{ 0.3, 3.2 },
				{ 0.7, 4.3 },
				{ 1, 4.2 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.18, 0.38 },
				{ 0.55, 0.08 },
				{ 0.78, 0.06 },
				{ 1, 1 },
			},
			rotation = { 35, 35 },
			rotSpeed = { -85, -85 },
			lightEmission = 1,
			brightness = 1.8,
		})

		table.insert(pieces, {
			name = "inner_protection_rim",
			texture = "ring_crisp",
			at = "body",
			offset = { 0, 0.2, 0 },
			color = { 132, 216, 252 },
			locked = true,
			count = 1,
			delay = 0.26,
			life = { 0.66, 0.66 },
			size = {
				{ 0, 7.0 },
				{ 0.35, 6.2 },
				{ 0.68, 5.8 },
				{ 1, 5.8 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.18, 0.65 },
				{ 0.62, 0.4 },
				{ 0.8, 0.4 },
				{ 1, 1 },
			},
			lightEmission = 1,
			brightness = 1.1,
		})

		table.insert(pieces, {
			-- Visible specular twinkles around the glass perimeter.
			-- They are spatial accents, not tracked bubble riders.
			name = "glass_edge_glints",
			texture = "star_twinkle",
			at = "body",
			offset = { 0, 1.25, 0 },
			color = { 225, 250, 255 },
			radius = 3.0,
			height = 4.8,
			shape = "Sphere",
			shapeStyle = "Surface",
			locked = true,
			bursts = {
				{ 0.19, 3 },
				{ 0.34, 3 },
				{ 0.49, 3 },
				{ 0.62, 3 },
			},
			life = { 0.25, 0.38 },
			speed = { 0.08, 0.25 },
			rotation = { -40, 40 },
			size = {
				{ 0, 0 },
				{ 0.25, 0.68 },
				{ 0.55, 0.5 },
				{ 1, 0 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.25, 0.02 },
				{ 0.55, 0.25 },
				{ 1, 1 },
			},
			lightEmission = 1,
			brightness = 2.1,
		})
	end

	return pieces
end

return {
	id = "skill.healer_ward_charge",
	name = "Pearlglass Ward",
	kind = "skill",
	tier = "mid",
	host = "character",
	refHeight = 5,
	tags = { "heal", "ward", "bubble", "glass", "blue", "charge", "support", "character" },
	blend = "normal+bloom",
	tintable = false,
	follow = true,
	markers = { full = 0.8, peak = 0.7 },
	defaultVariant = "lv3",
	pieces = makePieces(3),
	variants = {
		lv1 = {
			tier = "cheap",
			pieces = makePieces(1),
		},
		lv2 = {
			tier = "mid",
			pieces = makePieces(2),
		},
		lv3 = {
			tier = "mid",
			pieces = makePieces(3),
			light = {
				color = { 146, 211, 255 },
				range = 6,
				keys = {
					{ 0, 0 },
					{ 0.2, 0.15 },
					{ 0.7, 0.7 },
					{ 0.92, 0 },
				},
			},
		},
	},
	source = {
		from = "Goo Lineage healer set, 2026-11-25",
		art = "Original pearlglass pattern and existing library bubble, ring, glow and star textures",
		licence = "Original generated art and existing library assets",
	},
	notes = "Round 3: preserve the main pearlglass ward; lv2 gains a separated shoulder band, lv3 an elevated counterturning crown and brighter pearl glints. Cancel when Ward fires.",
}
