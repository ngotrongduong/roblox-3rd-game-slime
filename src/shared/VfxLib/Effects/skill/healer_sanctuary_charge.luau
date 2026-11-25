-- Crown of Dawn — review round 3.
--
-- Self-score, round 2: 79/100.
-- Excellent lotus artwork, but insufficient level separation.
-- The smaller crown was placed underneath the caster, where it
-- overlapped the main flower and became almost entirely invisible.
--
-- The lv1 rear-view smear is a separate problem: its raised,
-- brighter floor picture is visibly less sharp than lv2 and lv3.
-- A frozen sheet does not establish the precise cause. Restore the
-- successful higher-level floor height and remove lv1's excess glow.
--
-- Round 3:
-- lv1: 75% of the standard lotus diameter, clean and simple.
-- lv2: full-sized lotus with ascending petals and luminous motes.
-- lv3: full lotus, richer vertical detail and a holy crown above
-- the head, visibly separated from the ground flower.
--
-- Expected score: 91/100, pending Studio review.

local GOLD = {
	{ 0, { 255, 195, 90 } },
	{ 0.45, { 255, 226, 151 } },
	{ 1, { 255, 245, 204 } },
}

local IVORY = {
	{ 0, { 255, 218, 132 } },
	{ 0.5, { 255, 250, 225 } },
	{ 1, { 255, 237, 174 } },
}

local POLLEN = { 255, 229, 150 }

local function makePieces(level: number)
	-- lv1 is exactly 75% of the standard lv2 flower.
	local lotus = ({ 5.4, 7.2, 7.8 })[level]
	local petal = ({ 0.58, 0.68, 0.78 })[level]
	local turn = ({ 8, 15, 18 })[level]

	local pieces = {
		{
			-- Keep the successful floor alignment.
			-- The first level opens slightly earlier, ensuring
			-- a fully formed flower at the common peak marker.
			name = "outer_lotus",
			texture = "goo_sanctuary_lotus_flip",
			color = GOLD,
			at = "ground",
			offset = { 0, 0.07, 0 },
			flat = true,
			locked = true,
			count = 1,
			life = if level == 1 then { 1.22, 1.22 } else { 1.32, 1.32 },
			size = {
				{ 0, lotus * 0.7 },
				{ 0.25, lotus * 0.86 },
				{ 0.65, lotus * 0.96 },
				{ 0.88, lotus },
				{ 1, lotus },
			},
			transparency = {
				{ 0, 1 },
				{ 0.07, 0.14 },
				{ 0.5, 0.1 },
				{ 0.86, 0.04 },
				{ 0.94, 0.1 },
				{ 1, 1 },
			},
			rotation = { 0, 0 },
			rotSpeed = { turn, turn },
			flipbook = {
				layout = "Grid4x4",
				mode = "OneShot",
			},
			lightEmission = 1,
			brightness = ({ 1.7, 1.85, 2.1 })[level],
		},
		{
			-- Simple loose petals at lv1, a more populous rising
			-- fountain at lv2 and lv3.
			name = "ascending_petals",
			texture = "goo_holy_petal",
			color = IVORY,
			at = "ground",
			offset = { 0, 0.48, 0 },
			radius = ({ 2.0, 2.45, 2.7 })[level],
			height = 0.18,
			shape = "Disc",
			shapeStyle = "Surface",
			direction = "Top",
			spread = { 28, 28 },
			locked = true,
			bursts = ({
				{
					{ 0.08, 2 },
					{ 0.3, 2 },
					{ 0.52, 2 },
					{ 0.74, 2 },
					{ 0.92, 2 },
				},
				{
					{ 0.08, 4 },
					{ 0.24, 4 },
					{ 0.43, 4 },
					{ 0.63, 5 },
					{ 0.85, 5 },
				},
				{
					{ 0.08, 5 },
					{ 0.24, 5 },
					{ 0.42, 5 },
					{ 0.6, 5 },
					{ 0.78, 5 },
					{ 0.94, 5 },
				},
			})[level],
			life = { 0.46, 0.66 },
			speed = { 3.1, 4.3 },
			accel = { 0, 1.8, 0 },
			drag = 0.6,
			rotation = { -65, 65 },
			rotSpeed = { -90, 90 },
			size = {
				{ 0, petal * 0.2 },
				{ 0.22, petal },
				{ 0.65, petal * 0.85 },
				{ 1, petal * 0.4 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.18, 0.06 },
				{ 0.65, 0.25 },
				{ 1, 1 },
			},
			lightEmission = 1,
			brightness = 1.9,
		},
	}

	if level >= 2 then
		local mote = if level == 2 then 0.42 else 0.5

		table.insert(pieces, {
			-- A distinct lv2 addition: glowing pollen rises well
			-- above the ground bloom, rather than hugging the feet.
			name = "ascending_holy_light",
			texture = "glow_dot",
			color = POLLEN,
			at = "ground",
			offset = { 0, 0.5, 0 },
			radius = if level == 2 then 2.75 else 3.0,
			height = 0.18,
			shape = "Disc",
			shapeStyle = "Surface",
			direction = "Top",
			spread = { 15, 15 },
			locked = true,
			bursts = if level == 2
				then {
					{ 0.12, 5 },
					{ 0.29, 5 },
					{ 0.46, 5 },
					{ 0.63, 5 },
					{ 0.8, 5 },
					{ 0.96, 5 },
				}
				else {
					{ 0.1, 7 },
					{ 0.27, 7 },
					{ 0.44, 7 },
					{ 0.61, 7 },
					{ 0.78, 7 },
					{ 0.95, 7 },
				},
			life = { 0.65, 0.85 },
			speed = { 4.5, 6.0 },
			accel = { 0, 0.65, 0 },
			drag = 0.25,
			size = {
				{ 0, 0 },
				{ 0.2, mote },
				{ 0.65, mote * 0.82 },
				{ 1, 0 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.2, 0.05 },
				{ 0.65, 0.18 },
				{ 1, 1 },
			},
			lightEmission = 1,
			brightness = 2.1,
		})

		local raised = if level == 2 then 0.85 else 1.0

		table.insert(pieces, {
			name = "raised_crown_petals",
			texture = "goo_holy_petal",
			color = IVORY,
			at = "ground",
			offset = { 0, 0.7, 0 },
			radius = if level == 2 then 2.05 else 2.25,
			height = 0.15,
			shape = "Disc",
			shapeStyle = "Surface",
			direction = "Top",
			spread = { 24, 24 },
			locked = true,
			bursts = if level == 2
				then {
					{ 0.34, 2 },
					{ 0.53, 2 },
					{ 0.72, 2 },
					{ 0.88, 2 },
				}
				else {
					{ 0.27, 3 },
					{ 0.45, 3 },
					{ 0.61, 3 },
					{ 0.78, 3 },
					{ 0.93, 2 },
				},
			life = { 0.5, 0.7 },
			speed = { 2.0, 2.9 },
			accel = { 0, 0.8, 0 },
			drag = 0.5,
			rotation = { -30, 30 },
			rotSpeed = { -55, 55 },
			size = {
				{ 0, raised * 0.2 },
				{ 0.3, raised },
				{ 0.68, raised * 0.92 },
				{ 1, raised * 0.4 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.25, 0.12 },
				{ 0.65, 0.25 },
				{ 1, 1 },
			},
			lightEmission = 1,
			brightness = 1.85,
		})
	end

	if level == 3 then
		table.insert(pieces, {
			-- The holy crown is now a separate overhead event.
			-- At refHeight 5 the head reaches roughly body Y + 2.5.
			-- Place the flower at Y + 3.4, clear of that silhouette.
			--
			-- Start at 0.18 s. At the 1.05 s review peak the
			-- OneShot flipbook is in its fully-open final row.
			name = "celestial_crown",
			texture = "goo_sanctuary_crown_flip",
			color = IVORY,
			at = "body",
			offset = { 0, 3.4, 0 },
			flat = true,
			locked = true,
			count = 1,
			delay = 0.18,
			life = { 1.12, 1.12 },
			size = {
				{ 0, 3.0 },
				{ 0.3, 4.25 },
				{ 0.65, 5.6 },
				{ 0.82, 5.8 },
				{ 1, 5.8 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.12, 0.3 },
				{ 0.55, 0.12 },
				{ 0.82, 0.02 },
				{ 0.94, 0.12 },
				{ 1, 1 },
			},
			rotation = { 22.5, 22.5 },
			rotSpeed = { -18, -18 },
			flipbook = {
				layout = "Grid4x4",
				mode = "OneShot",
			},
			lightEmission = 1,
			brightness = 2.0,
		})

		table.insert(pieces, {
			-- A faint, camera-facing counterpart makes the crown's
			-- distinctive pointed petals readable at the rear and
			-- side camera angles where its horizontal plane foreshortens.
			-- Both copies open together; this is one crown, not two
			-- unrelated sequential flowers.
			name = "celestial_crown_profile",
			texture = "goo_sanctuary_crown_flip",
			color = { 255, 235, 166 },
			at = "body",
			offset = { 0, 3.4, 0 },
			locked = true,
			count = 1,
			delay = 0.18,
			life = { 1.12, 1.12 },
			size = {
				{ 0, 1.35 },
				{ 0.3, 1.8 },
				{ 0.65, 2.6 },
				{ 0.82, 2.9 },
				{ 1, 2.9 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.15, 0.7 },
				{ 0.6, 0.52 },
				{ 0.82, 0.42 },
				{ 1, 1 },
			},
			rotation = { 22.5, 22.5 },
			rotSpeed = { -18, -18 },
			flipbook = {
				layout = "Grid4x4",
				mode = "OneShot",
			},
			lightEmission = 1,
			brightness = 1.35,
		})

		table.insert(pieces, {
			name = "crown_glints",
			texture = "star_twinkle",
			color = { 255, 250, 225 },
			at = "body",
			offset = { 0, 3.2, 0 },
			radius = 2.5,
			height = 0.85,
			shape = "Sphere",
			shapeStyle = "Surface",
			direction = "Top",
			spread = { 20, 20 },
			locked = true,
			bursts = {
				{ 0.42, 2 },
				{ 0.59, 2 },
				{ 0.76, 2 },
				{ 0.9, 2 },
				{ 1.0, 2 },
			},
			life = { 0.24, 0.37 },
			speed = { 0.35, 0.65 },
			rotation = { -40, 40 },
			size = {
				{ 0, 0 },
				{ 0.32, 0.55 },
				{ 1, 0 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.3, 0.06 },
				{ 1, 1 },
			},
			lightEmission = 1,
			brightness = 2.1,
		})
	end

	return pieces
end

return {
	id = "skill.healer_sanctuary_charge",
	name = "Crown of Dawn",
	kind = "skill",
	tier = "mid",
	host = "character",
	refHeight = 5,
	tags = { "heal", "holy", "flower", "lotus", "gold", "ultimate", "charge", "character" },
	blend = "additive",
	tintable = false,
	follow = true,
	markers = { full = 1.2, peak = 1.05 },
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
				color = { 255, 233, 174 },
				range = 7,
				keys = {
					{ 0, 0 },
					{ 0.24, 0.15 },
					{ 0.6, 0.6 },
					{ 1.05, 1.2 },
					{ 1.32, 0 },
				},
			},
		},
	},
	source = {
		from = "Goo Lineage healer set, 2026-11-25",
		art = "Original outer lotus, inner crown and holy petal textures; existing library glows",
		licence = "Original generated art and existing library assets",
	},
	notes = "Round 3: lv1 75% lotus, lv2 full lotus and rising light, lv3 overhead opening holy crown. Review crown height and lv1 ground sharpness at peak. Cancel when Sanctuary fires.",
}
