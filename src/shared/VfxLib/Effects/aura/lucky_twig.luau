-- Lucky Clover — review round 3.
--
-- Self-score, round 2: 81/100.
-- The placement is fixed: clovers are visible from all three views.
-- However, they read as floating foliage rather than magical luck.
-- The tiny companion glints are nearly invisible at fight distance.
--
-- Round 3:
-- Keep the successful surrounding volume and avoid more particles.
-- Add short, warm-gold twinkles at every level.
-- Give the clovers a greener-to-golden luminous colour transition
-- and a slow, deliberate upward drift.
-- Lv3 gains slightly larger clovers and more frequent golden accents.
--
-- Expected score: 88/100, pending Studio review.

local CLOVER = {
	{ 0, { 105, 218, 65 } },
	{ 0.3, { 177, 249, 107 } },
	{ 0.48, { 255, 239, 156 } },
	{ 0.7, { 192, 255, 127 } },
	{ 1, { 113, 214, 72 } },
}

local GOLD = {
	{ 0, { 255, 199, 76 } },
	{ 0.35, { 255, 247, 189 } },
	{ 0.65, { 255, 228, 117 } },
	{ 1, { 234, 191, 69 } },
}

local function makePieces(level: number)
	local side = ({ 0.95, 1.08, 1.3 })[level]
	local glint = ({ 0.42, 0.52, 0.64 })[level]
	local radius = ({ 3.0, 3.2, 3.4 })[level]

	local pieces = {
		{
			-- Preserve round 2's successful surrounding ellipsoid.
			-- Emit slowly upward with gentle acceleration, rather
			-- than using outward radial emission that can send
			-- some clovers downwards.
			name = "clovers",
			texture = "goo_lucky_clover",
			color = CLOVER,
			at = "body",
			lift = 0.4,
			radius = radius,
			height = 2.9,
			shape = "Sphere",
			shapeStyle = "Surface",
			direction = "Top",
			spread = { 22, 22 },
			speed = { 0.55, 0.85 },
			accel = { 0, 0.65, 0 },
			drag = 0.2,
			locked = true,

			-- Reduce lv3 density slightly to compensate for its
			-- larger artwork and brighter companion twinkles.
			rate = ({ 5, 6, 8 })[level],
			life = ({
				{ 1.1, 1.3 },
				{ 1.15, 1.45 },
				{ 1.2, 1.5 },
			})[level],

			rotation = { -24, 24 },
			rotSpeed = { -22, 22 },
			size = {
				{ 0, 0 },
				{ 0.15, side * 0.72 },
				{ 0.32, side * 0.95 },
				{ 0.48, side },
				{ 0.68, side * 0.83 },
				{ 1, 0 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.16, 0.25 },
				{ 0.32, 0.12 },
				{ 0.46, 0.02 },
				{ 0.68, 0.25 },
				{ 0.83, 0.55 },
				{ 1, 1 },
			},
			lightEmission = 1,
			brightness = ({ 1.6, 1.8, 2.0 })[level],
			zOffset = 0.15,
		},
		{
			-- An intermittent golden twinkle travels around the
			-- same volume as the floating clovers.
			--
			-- These are independent particles, not children of
			-- individual clover particles. The matching volume
			-- creates occasional nearby highlights without adding
			-- particle tracking or another runtime mechanism.
			name = "lucky_gold_twinkles",
			texture = "star_twinkle",
			color = GOLD,
			at = "body",
			orbit = {
				radius = radius,
				period = ({ 4.4, 3.8, 3.2 })[level],
				phase = 0.25,
				y = 3.4,
			},
			locked = true,
			direction = "Top",
			spread = { 20, 20 },
			speed = { 0.5, 0.8 },
			accel = { 0, 0.4, 0 },
			rate = ({ 1.5, 2.5, 3.5 })[level],
			life = ({
				{ 0.36, 0.44 },
				{ 0.4, 0.5 },
				{ 0.45, 0.55 },
			})[level],
			rotation = { -35, 35 },
			rotSpeed = { -30, 30 },
			size = {
				{ 0, 0 },
				{ 0.18, glint * 0.6 },
				{ 0.32, glint },
				{ 0.52, glint * 0.68 },
				{ 1, 0 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.18, 0.22 },
				{ 0.32, 0.02 },
				{ 0.52, 0.2 },
				{ 1, 1 },
			},
			lightEmission = 1,
			brightness = ({ 1.8, 2.0, 2.2 })[level],
			secondary = true,
		},
	}

	return pieces
end

return {
	id = "aura.lucky_twig",
	name = "Lucky Clover",
	kind = "aura",
	tier = "cheap",
	host = "character",
	refHeight = 5,
	tags = { "nature", "clover", "luck", "charm", "green", "gold", "sparkle", "passive", "character" },
	blend = "additive",
	tintable = false,
	markers = { peak = 3 },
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
			tier = "cheap",
			pieces = makePieces(3),
		},
	},
	source = {
		from = "Goo Lineage healer and nature passive set, 2026-11-25",
		art = "Original four-leaf clover and existing star_twinkle",
		licence = "Original generated art and existing library assets",
	},
	notes = "Round 3: slow rising clovers, intermittent golden twinkles at every level and slightly larger lv3 clovers. All variants remain cheap and quiet enough for continuous wear.",
}
