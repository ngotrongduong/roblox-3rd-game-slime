-- Sunpetal Mend — review round 4.
--
-- ROUND 3 SELF-SCORES:
-- Mend: 77/100
-- Ward: 88/100 — accepted, unchanged.
-- Sanctuary: 87/100 — accepted, unchanged.
-- Second Wind: 86/100 — accepted, unchanged.
-- Lucky Twig: 86/100 — accepted, unchanged.
--
-- Mend's colour and softness are now appropriate for healing.
-- Its principal failure is still rear-camera occlusion: the staff
-- hides the sun behind the caster's body.
--
-- ROUND 4:
-- Move the miniature healing sun above the head.
-- Use a gentle swelling and relaxing size curve.
-- Replace the scattered tiny dots with larger, readable petals
-- rising around the body's circumference.
-- Lv2 introduces a soft green-gold ring beneath the feet.
-- Lv3 adds finer rising light, richer petals and a local light.
--
-- Expected score: 89/100, pending Studio review.

local SUN = {
	{ 0, { 255, 226, 153 } },
	{ 0.38, { 255, 244, 192 } },
	{ 0.72, { 255, 249, 218 } },
	{ 1, { 236, 245, 190 } },
}

local LIFE = {
	{ 0, { 147, 218, 105 } },
	{ 0.3, { 188, 239, 133 } },
	{ 0.58, { 235, 255, 182 } },
	{ 0.8, { 255, 239, 178 } },
	{ 1, { 189, 233, 146 } },
}

local RING = {
	{ 0, { 157, 220, 109 } },
	{ 0.4, { 211, 244, 156 } },
	{ 0.75, { 240, 248, 177 } },
	{ 1, { 194, 231, 140 } },
}

local function makePieces(level: number)
	local sun = ({ 1.2, 1.5, 1.8 })[level]
	local heart = ({ 2.0, 2.5, 3.0 })[level]
	local petal = ({ 0.78, 0.88, 0.98 })[level]
	local radius = ({ 1.8, 2.0, 2.2 })[level]

	local pieces = {
		{
			-- Soft penumbra behind the miniature sun.
			-- The centre is 0.85 studs above the top of the
			-- 5-stud reference caster, visible from behind.
			name = "overhead_healing_glow",
			texture = "glow_soft",
			at = "body",
			offset = { 0, 3.35, 0 },
			color = SUN,
			locked = true,
			count = 1,
			life = { 0.84, 0.84 },
			size = {
				{ 0, heart * 0.3 },
				{ 0.18, heart * 0.72 },
				{ 0.36, heart * 0.86 },
				{ 0.48, heart * 0.78 },
				{ 0.74, heart },
				{ 0.88, heart * 0.92 },
				{ 1, heart * 0.8 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.15, 0.48 },
				{ 0.36, 0.35 },
				{ 0.48, 0.45 },
				{ 0.74, 0.25 },
				{ 0.88, 0.35 },
				{ 1, 1 },
			},
			lightEmission = 1,
			brightness = ({ 1.2, 1.35, 1.5 })[level],
		},
		{
			-- A small living sun over the caster's head.
			-- Its luminous heart now matters more than the rays.
			-- Slow rotation and breathing avoid a fireball look.
			name = "gentle_overhead_sun",
			texture = "goo_mend_sun",
			at = "body",
			offset = { 0, 3.35, 0 },
			color = SUN,
			locked = true,
			count = 1,
			life = { 0.84, 0.84 },
			size = {
				{ 0, sun * 0.35 },
				{ 0.18, sun * 0.76 },
				{ 0.36, sun * 0.9 },
				{ 0.48, sun * 0.83 },
				{ 0.74, sun },
				{ 0.88, sun * 0.92 },
				{ 1, sun * 0.82 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.15, 0.35 },
				{ 0.36, 0.28 },
				{ 0.48, 0.38 },
				{ 0.74, 0.16 },
				{ 0.88, 0.3 },
				{ 1, 1 },
			},
			rotation = { 0, 0 },
			rotSpeed = { 18, 18 },
			lightEmission = 1,
			brightness = ({ 1.05, 1.15, 1.25 })[level],
			zOffset = 0.1,
		},
		{
			-- Petals rise from the circumference rather than from
			-- the occluded staff position.
			--
			-- Disc surface emission, staggered births, slight
			-- outward variation and slow rotation suggest an
			-- ascending spiral without using forbidden spin/ride
			-- fields on a following one-shot.
			--
			-- These are independently moving petals, not a
			-- mathematically constrained helical trajectory.
			name = "ascending_life_petals",
			texture = "goo_holy_petal",
			at = "ground",
			offset = { 0, 0.65, 0 },
			color = LIFE,
			radius = radius,
			height = 0.18,
			shape = "Disc",
			shapeStyle = "Surface",
			direction = "Top",
			spread = { 24, 24 },
			locked = true,
			bursts = ({
				{
					{ 0.02, 5 },
					{ 0.14, 4 },
					{ 0.27, 4 },
					{ 0.4, 3 },
					{ 0.52, 2 },
				},
				{
					{ 0.02, 6 },
					{ 0.14, 5 },
					{ 0.27, 5 },
					{ 0.4, 5 },
					{ 0.52, 3 },
				},
				{
					{ 0.02, 7 },
					{ 0.14, 7 },
					{ 0.27, 7 },
					{ 0.4, 6 },
					{ 0.52, 5 },
				},
			})[level],
			life = { 0.58, 0.76 },
			speed = { 3.6, 5.2 },
			accel = { 0, 0.65, 0 },
			drag = 0.25,
			rotation = { -35, 35 },
			rotSpeed = { 28, 48 },
			size = {
				{ 0, petal * 0.22 },
				{ 0.18, petal * 0.8 },
				{ 0.36, petal },
				{ 0.65, petal * 0.9 },
				{ 0.82, petal * 0.65 },
				{ 1, 0 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.16, 0.2 },
				{ 0.36, 0.08 },
				{ 0.65, 0.18 },
				{ 0.82, 0.45 },
				{ 1, 1 },
			},
			lightEmission = 1,
			brightness = ({ 1.3, 1.45, 1.6 })[level],
			zOffset = 0.15,
		},
	}

	if level >= 2 then
		local across = if level == 2 then 4.8 else 5.5
		local mote = if level == 2 then 0.48 else 0.58

		table.insert(pieces, {
			-- A gentle restorative ring beneath the feet.
			-- Open centre and soft edges, not a hard magic seal
			-- or another fire-like swirling corona.
			name = "restorative_foot_ring",
			texture = "ring_halo",
			at = "ground",
			offset = { 0, 0.08, 0 },
			color = RING,
			flat = true,
			locked = true,
			count = 1,
			delay = 0.045,
			life = { 0.795, 0.795 },
			size = {
				{ 0, across * 0.38 },
				{ 0.2, across * 0.75 },
				{ 0.48, across * 0.9 },
				{ 0.76, across },
				{ 0.9, across * 0.96 },
				{ 1, across },
			},
			transparency = {
				{ 0, 1 },
				{ 0.18, 0.55 },
				{ 0.48, 0.36 },
				{ 0.76, if level == 2 then 0.24 else 0.12 },
				{ 0.9, 0.4 },
				{ 1, 1 },
			},
			lightEmission = 1,
			brightness = if level == 2 then 1.3 else 1.7,
		})

		table.insert(pieces, {
			-- A broad soft pool supports the thin ring.
			-- Retains round 3's successful green-gold floor light.
			name = "restorative_ground_glow",
			texture = "glow_soft",
			at = "ground",
			offset = { 0, 0.12, 0 },
			color = { 202, 240, 145 },
			flat = true,
			locked = true,
			count = 1,
			delay = 0.045,
			life = { 0.795, 0.795 },
			size = {
				{ 0, across * 0.4 },
				{ 0.3, across * 0.8 },
				{ 0.76, across },
				{ 1, across },
			},
			transparency = {
				{ 0, 1 },
				{ 0.18, 0.74 },
				{ 0.5, 0.56 },
				{ 0.76, if level == 2 then 0.48 else 0.36 },
				{ 1, 1 },
			},
			lightEmission = 1,
			brightness = if level == 2 then 0.95 else 1.2,
		})

		table.insert(pieces, {
			-- A secondary class of soft rising lights.
			-- The smaller lights begin higher than the petals,
			-- giving the healing charge continuous vertical depth.
			name = "ascending_life_motes",
			texture = "glow_dot",
			at = "body",
			offset = { 0, 0.1, 0 },
			color = LIFE,
			radius = radius + 0.15,
			height = 2.5,
			shape = "Sphere",
			shapeStyle = "Surface",
			direction = "Top",
			spread = { 16, 16 },
			locked = true,
			bursts = if level == 2
				then {
					{ 0.08, 4 },
					{ 0.22, 4 },
					{ 0.36, 4 },
					{ 0.5, 4 },
				}
				else {
					{ 0.06, 5 },
					{ 0.18, 5 },
					{ 0.3, 5 },
					{ 0.42, 5 },
					{ 0.54, 4 },
				},
			life = { 0.42, 0.6 },
			speed = { 1.3, 2.3 },
			accel = { 0, 0.6, 0 },
			drag = 0.3,
			size = {
				{ 0, 0 },
				{ 0.22, mote },
				{ 0.55, mote * 0.9 },
				{ 1, 0 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.2, 0.12 },
				{ 0.55, 0.2 },
				{ 0.82, 0.5 },
				{ 1, 1 },
			},
			lightEmission = 1,
			brightness = if level == 2 then 1.6 else 1.8,
		})
	end

	if level == 3 then
		table.insert(pieces, {
			-- Fine ivory-gold twinkles gather in the upper airspace,
			-- visually connecting the rising petals to the sun.
			-- Keep them small and infrequent: no explosive flash.
			name = "sun_blessing_glints",
			texture = "star_twinkle",
			at = "body",
			offset = { 0, 2.65, 0 },
			color = { 255, 244, 186 },
			radius = 1.6,
			height = 1.3,
			shape = "Sphere",
			shapeStyle = "Surface",
			direction = "Top",
			spread = { 18, 18 },
			locked = true,
			bursts = {
				{ 0.17, 2 },
				{ 0.31, 2 },
				{ 0.45, 2 },
				{ 0.54, 2 },
			},
			life = { 0.25, 0.36 },
			speed = { 0.45, 0.85 },
			rotation = { -30, 30 },
			rotSpeed = { -20, 20 },
			size = {
				{ 0, 0 },
				{ 0.28, 0.55 },
				{ 0.52, 0.4 },
				{ 1, 0 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.28, 0.08 },
				{ 0.52, 0.25 },
				{ 1, 1 },
			},
			lightEmission = 1,
			brightness = 1.85,
		})
	end

	return pieces
end

return {
	id = "skill.healer_mend_charge",
	name = "Sunpetal Mend",
	kind = "skill",
	tier = "mid",
	host = "character",
	refHeight = 5,
	tags = {
		"heal",
		"holy",
		"sun",
		"petal",
		"gold",
		"green",
		"charge",
		"support",
		"character",
	},
	blend = "additive",
	tintable = false,
	follow = true,
	markers = {
		full = 0.7,
		peak = 0.6,
	},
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
				color = { 220, 246, 171 },
				range = 6,
				keys = {
					{ 0, 0 },
					{ 0.12, 0.2 },
					{ 0.32, 0.55 },
					{ 0.6, 0.9 },
					{ 0.84, 0 },
				},
			},
		},
	},
	source = {
		from = "Goo Lineage healer set, 2026-11-25",
		art = "Original healing sun and holy petal; existing library glow, halo and glint textures",
		licence = "Original generated art and existing library assets",
	},
	notes = "Round 4: visible overhead healing sun, gently ascending green-gold petals and soft restorative foot ring. Cancel with a 0.12-second fade when Mend fires.",
}
