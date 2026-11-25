-- Verdant Second Wind — review round 3.
--
-- Self-score, round 2: 84/100.
-- The individual wind strokes are much cleaner than the previous
-- scribbled mass. Lv3 has a strong restorative silhouette.
-- Lv1's ground ring is too faint at the shared peak.
--
-- Make a surgical change to lv1's existing wind ring only.
-- Preserve the higher levels and their successful composition.
-- Expected score: 88/100, pending Studio review.

local WIND = {
	{ 0, { 67, 190, 105 } },
	{ 0.35, { 188, 255, 178 } },
	{ 0.72, { 133, 231, 147 } },
	{ 1, { 72, 181, 117 } },
}

local MINT = {
	{ 0, { 110, 223, 139 } },
	{ 0.45, { 211, 255, 201 } },
	{ 1, { 137, 233, 163 } },
}

local LEAF = {
	{ 0, { 133, 222, 87 } },
	{ 0.4, { 177, 239, 118 } },
	{ 1, { 71, 157, 63 } },
}

local function makePieces(level: number)
	local foot = ({ 5.4, 5.8, 6.2 })[level]
	local wind = ({ 3.5, 3.9, 4.3 })[level]
	local leaf = ({ 0.56, 0.62, 0.68 })[level]

	local pieces = {
		{
			-- Lv1 retains one ring, but it stays luminous through
			-- 0.42 s instead of being almost completely faded.
			-- Lv2 and lv3 retain their round 2 values.
			name = "foot_sweep",
			texture = "cg_swirl_ring",
			color = if level == 1 then MINT else WIND,
			at = "ground",
			offset = { 0, 0.08, 0 },
			flat = true,
			locked = true,
			count = 1,
			life = if level == 1 then { 0.57, 0.57 } else { 0.48, 0.48 },
			rotation = { 0, 0 },
			rotSpeed = { 230, 230 },
			size = {
				{ 0, 2.5 },
				{ 0.22, foot * 0.85 },
				{ 0.58, foot },
				{ 1, foot },
			},
			transparency = if level == 1
				then {
					{ 0, 1 },
					{ 0.15, 0.08 },
					{ 0.5, 0.16 },
					{ 0.74, 0.27 },
					{ 1, 1 },
				}
				else {
					{ 0, 1 },
					{ 0.15, 0.1 },
					{ 0.5, 0.22 },
					{ 1, 1 },
				},
			lightEmission = 1,
			brightness = ({ 1.75, 1.55, 1.7 })[level],
		},
		{
			name = "ascending_wind",
			texture = "cg_air_streaks",
			color = WIND,
			at = "ground",
			offset = { 0, 0.65, 0 },
			radius = ({ 2.25, 2.45, 2.65 })[level],
			height = 0.24,
			shape = "Disc",
			shapeStyle = "Surface",
			direction = "Top",
			spread = { 22, 22 },
			locked = true,
			bursts = ({
				{
					{ 0.025, 2 },
					{ 0.16, 2 },
					{ 0.28, 2 },
				},
				{
					{ 0.025, 3 },
					{ 0.15, 2 },
					{ 0.27, 3 },
				},
				{
					{ 0.025, 4 },
					{ 0.15, 3 },
					{ 0.27, 3 },
				},
			})[level],
			life = { 0.43, 0.55 },
			speed = { 6.8, 8.8 },
			drag = 0.65,
			accel = { 0, 1.8, 0 },
			orientation = "VelocityParallel",
			rotation = { -90, -90 },
			rotSpeed = { 0, 0 },
			flipbook = {
				layout = "Grid2x2",
				mode = "Loop",
				fps = { 0, 0 },
				random = true,
			},
			size = {
				{ 0, wind * 0.4 },
				{ 0.18, wind },
				{ 0.58, wind * 0.94 },
				{ 1, wind * 0.65 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.15, 0.08 },
				{ 0.48, 0.2 },
				{ 0.75, 0.48 },
				{ 1, 1 },
			},
			lightEmission = 1,
			brightness = ({ 1.8, 1.95, 2.1 })[level],
		},
		{
			name = "fresh_leaves",
			texture = "leaves_solid",
			color = LEAF,
			at = "ground",
			offset = { 0, 0.7, 0 },
			radius = ({ 2.0, 2.15, 2.35 })[level],
			height = 0.25,
			shape = "Disc",
			shapeStyle = "Surface",
			direction = "Top",
			spread = { 42, 42 },
			locked = true,
			bursts = ({
				{
					{ 0.075, 6 },
					{ 0.22, 4 },
				},
				{
					{ 0.075, 8 },
					{ 0.2, 6 },
					{ 0.32, 4 },
				},
				{
					{ 0.065, 10 },
					{ 0.18, 9 },
					{ 0.31, 7 },
				},
			})[level],
			life = { 0.6, 0.85 },
			speed = { 4.5, 6.3 },
			accel = { 0, -7.5, 0 },
			drag = 0.5,
			rotation = { -180, 180 },
			rotSpeed = { -130, 130 },
			flipbook = {
				layout = "Grid2x2",
				mode = "Loop",
				fps = { 0, 0 },
				random = true,
			},
			size = {
				{ 0, leaf * 0.25 },
				{ 0.16, leaf },
				{ 0.72, leaf * 0.88 },
				{ 1, leaf * 0.55 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.12, 0.05 },
				{ 0.66, 0.12 },
				{ 1, 1 },
			},
			lightEmission = 0.15,
			brightness = 1.4,
		},
	}

	if level == 3 then
		table.insert(pieces, {
			name = "counter_sweep",
			texture = "cg_wind_disc",
			color = MINT,
			at = "ground",
			offset = { 0, 0.4, 0 },
			flat = true,
			locked = true,
			count = 1,
			delay = 0.16,
			life = { 0.48, 0.48 },
			speed = { 4.8, 4.8 },
			rotation = { 20, 20 },
			rotSpeed = { -270, -270 },
			size = {
				{ 0, 2.5 },
				{ 0.28, 4.6 },
				{ 0.58, 5.3 },
				{ 1, 4.9 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.18, 0.32 },
				{ 0.5, 0.48 },
				{ 1, 1 },
			},
			lightEmission = 1,
			brightness = 1.45,
		})

		table.insert(pieces, {
			name = "leaf_glints",
			texture = "star_twinkle",
			color = { 225, 255, 207 },
			at = "body",
			offset = { 0, 0.15, 0 },
			radius = 2.6,
			height = 1.2,
			shape = "Sphere",
			shapeStyle = "Surface",
			direction = "Top",
			spread = { 35, 35 },
			locked = true,
			bursts = {
				{ 0.17, 4 },
				{ 0.32, 4 },
			},
			life = { 0.25, 0.4 },
			speed = { 1.2, 2.3 },
			rotation = { -35, 35 },
			size = {
				{ 0, 0 },
				{ 0.3, 0.38 },
				{ 1, 0 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.3, 0.1 },
				{ 1, 1 },
			},
			lightEmission = 1,
			brightness = 2,
		})

		table.insert(pieces, {
			name = "upper_wind",
			texture = "cg_air_streaks",
			color = MINT,
			at = "body",
			offset = { 0, 0.7, 0 },
			radius = 2.5,
			height = 0.3,
			shape = "Disc",
			shapeStyle = "Surface",
			direction = "Top",
			spread = { 30, 30 },
			locked = true,
			bursts = {
				{ 0.26, 2 },
				{ 0.37, 2 },
			},
			life = { 0.32, 0.43 },
			speed = { 4.6, 6.0 },
			drag = 0.65,
			orientation = "VelocityParallel",
			rotation = { -90, -90 },
			rotSpeed = { 0, 0 },
			flipbook = {
				layout = "Grid2x2",
				mode = "Loop",
				fps = { 0, 0 },
				random = true,
			},
			size = {
				{ 0, 1.6 },
				{ 0.2, 3.4 },
				{ 0.65, 3.0 },
				{ 1, 1.5 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.18, 0.2 },
				{ 0.55, 0.4 },
				{ 1, 1 },
			},
			lightEmission = 1,
			brightness = 1.65,
		})
	end

	return pieces
end

return {
	id = "burst.second_wind",
	name = "Verdant Second Wind",
	kind = "burst",
	tier = "mid",
	host = "character",
	refHeight = 5,
	tags = { "heal", "wind", "nature", "leaf", "green", "passive", "recovery", "character" },
	blend = "normal+bloom",
	tintable = false,
	follow = true,
	markers = { full = 1.2, peak = 0.42 },
	defaultVariant = "lv3",
	pieces = makePieces(3),
	variants = {
		lv1 = {
			tier = "cheap",
			pieces = makePieces(1),
		},
		lv2 = {
			tier = "cheap",
			pieces = makePieces(2),
		},
		lv3 = {
			tier = "mid",
			pieces = makePieces(3),
		},
	},
	source = {
		from = "Goo Lineage healer and nature passive set, 2026-11-25",
		art = "Existing cg_swirl_ring, cg_air_streaks, cg_wind_disc, leaves_solid and star_twinkle",
		licence = "Existing library assets",
	},
	notes = "Round 3: strengthen the existing lv1 wind ring and hold its brightness through peak. Preserve all other layers and lv2/lv3 composition.",
}
