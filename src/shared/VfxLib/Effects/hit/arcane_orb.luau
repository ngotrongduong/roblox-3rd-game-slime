-- Astral Shatter, review round 4.
-- A filled violet burst, not a thin white star inside a ring.
-- Lv1: 2.5-stud violet pop and expanding shock ring.
-- Lv2: 3.2-stud burst with short flying stellar sparks.
-- Lv3: 4-stud burst, stronger shock ring, more sparks
-- and a small second wave of lingering arcane glints.
-- Played at the foe's skin, with local -Z along the orb's way.
local FULL = 0.65
local PEAK = 0.1
local SKIN = { 0, 0, 0.45 }

local VIOLET = {
	{ 0, { 100, 25, 230 } },
	{ 0.25, { 160, 65, 255 } },
	{ 0.45, { 175, 85, 255 } },
	{ 0.75, { 125, 40, 245 } },
	{ 1, { 75, 20, 190 } },
}

local HEART = {
	{ 0, { 200, 155, 255 } },
	{ 0.3, { 240, 215, 255 } },
	{ 0.65, { 175, 95, 255 } },
	{ 1, { 120, 45, 235 } },
}

local RING = {
	{ 0, { 150, 65, 255 } },
	{ 0.3, { 195, 125, 255 } },
	{ 0.65, { 145, 65, 250 } },
	{ 1, { 95, 30, 210 } },
}

local STARS = {
	{ 0, { 235, 210, 255 } },
	{ 0.35, { 195, 135, 255 } },
	{ 0.75, { 145, 70, 255 } },
	{ 1, { 105, 65, 225 } },
}

local function shatter(level)
	local flashSize = ({ 2.5, 3.2, 4.0 })[level]
	local ringSize = ({ 3.2, 4.1, 5.2 })[level]
	local coreSize = ({ 1.05, 1.35, 1.6 })[level]

	local out: { any } = {
		{
			-- Principal silhouette: a dense, round violet
			-- flash that opens rapidly and remains filled
			-- at the review peak.
			name = "violet_burst",
			texture = "glow_soft",
			color = VIOLET,
			at = "origin",
			offset = SKIN,
			count = 1,
			life = { 0.3, 0.3 },
			size = {
				{ 0, flashSize * 0.25 },
				{ 0.12, flashSize * 0.75 },
				{ 0.3, flashSize },
				{ 0.38, flashSize },
				{ 0.65, flashSize * 0.9 },
				{ 0.85, flashSize * 0.65 },
				{ 1, flashSize * 0.2 },
			},
			transparency = {
				{ 0, 0.45 },
				{ 0.12, 0.08 },
				{ 0.3, 0 },
				{ 0.38, 0 },
				{ 0.65, 0.25 },
				{ 0.85, 0.7 },
				{ 1, 1 },
			},
			speed = { 0, 0 },
			lightEmission = 1,
			brightness = ({ 2.0, 2.4, 2.8 })[level],
			zOffset = 1.6,
		},
		{
			-- The small hot heart sits inside the violet flash.
			-- It must not bleach the outer burst into white.
			name = "stellar_rupture",
			texture = "glow_soft",
			color = HEART,
			at = "origin",
			offset = SKIN,
			count = 1,
			life = { 0.24, 0.24 },
			size = {
				{ 0, coreSize * 0.25 },
				{ 0.18, coreSize * 0.85 },
				{ 0.38, coreSize },
				{ 0.48, coreSize },
				{ 0.75, coreSize * 0.5 },
				{ 1, 0.05 },
			},
			transparency = {
				{ 0, 0.4 },
				{ 0.18, 0.05 },
				{ 0.38, 0 },
				{ 0.48, 0.08 },
				{ 0.75, 0.5 },
				{ 1, 1 },
			},
			speed = { 0, 0 },
			lightEmission = 1,
			brightness = 1.65 + level * 0.15,
			zOffset = 1.8,
		},
		{
			-- A bright violet shock front opening outside
			-- the filled flash. At 0.10 seconds the ring
			-- is already larger than the flash itself.
			name = "expanding_ring",
			texture = "ring_crisp",
			color = RING,
			at = "origin",
			offset = SKIN,
			count = 1,
			delay = 0.005,
			life = { 0.34, 0.34 },
			size = {
				{ 0, ringSize * 0.25 },
				{ 0.12, ringSize * 0.55 },
				{ 0.28, ringSize * 0.88 },
				{ 0.5, ringSize },
				{ 1, ringSize * 1.08 },
			},
			transparency = {
				{ 0, 0.65 },
				{ 0.12, 0.08 },
				{ 0.28, 0 },
				{ 0.5, 0.12 },
				{ 0.8, 0.6 },
				{ 1, 1 },
			},
			speed = { 0, 0 },
			rotation = { -180, 180 },
			rotSpeed = { 75, 105 },
			lightEmission = 1,
			brightness = 1.9 + level * 0.2,
			zOffset = 1.7,
		},
	}

	if level >= 2 then
		local count = if level == 3 then 18 else 9
		local diameter = if level == 3 then 0.8 else 0.6

		table.insert(out, {
			-- Short, separate violet-white stars fly out
			-- of the filled burst and past its shock front.
			name = "stellar_fragments",
			texture = "star_fat",
			color = STARS,
			at = "origin",
			offset = { 0, 0, 0.65 },
			count = count,
			delay = 0.005,
			life = { 0.24, 0.38 },
			size = {
				{ 0, diameter * 0.65 },
				{ 0.15, diameter },
				{ 0.42, diameter * 0.85 },
				{ 0.75, diameter * 0.4 },
				{ 1, 0.03 },
			},
			transparency = {
				{ 0, 0.3 },
				{ 0.1, 0 },
				{ 0.45, 0.05 },
				{ 0.75, 0.4 },
				{ 1, 1 },
			},
			direction = "Back",
			speed = {
				if level == 3 then 13 else 11,
				if level == 3 then 20 else 16,
			},
			spread = { 115, 115 },
			drag = 2.3,
			rotation = { -180, 180 },
			rotSpeed = { -180, 180 },
			lightEmission = 1,
			brightness = if level == 3 then 2.6 else 2.2,
			zOffset = 1.25,
		})
	end

	if level == 3 then
		table.insert(out, {
			-- A delayed scattering of small stellar glints.
			-- Finer and quieter than the initial star shower;
			-- these survive after the violet pop disappears.
			name = "arcane_glints",
			texture = "star_flare_big",
			color = STARS,
			at = "origin",
			offset = { 0, 0, 0.65 },
			count = 5,
			delay = 0.045,
			life = { 0.35, 0.6 },
			size = {
				{ 0, 0.25 },
				{ 0.15, 0.65 },
				{ 0.4, 0.85 },
				{ 0.65, 0.5 },
				{ 0.8, 0.3 },
				{ 1, 0.02 },
			},
			transparency = {
				{ 0, 0.75 },
				{ 0.15, 0.25 },
				{ 0.4, 0.05 },
				{ 0.65, 0.3 },
				{ 0.8, 0.65 },
				{ 1, 1 },
			},
			direction = "Back",
			speed = { 6, 10 },
			spread = { 110, 110 },
			drag = 3.5,
			rotation = { -180, 180 },
			rotSpeed = { -110, 110 },
			lightEmission = 1,
			brightness = 2.0,
			zOffset = 1.0,
		})

		table.insert(out, {
			-- A faint secondary shock front travels through
			-- the first. No floor mark or dynamic light.
			name = "transverse_shock",
			texture = "ring_crisp",
			color = { 120, 65, 245 },
			at = "origin",
			offset = { 0, 0, 0.8 },
			count = 1,
			delay = 0.035,
			upright = true,
			life = { 0.3, 0.3 },
			size = {
				{ 0, 0.8 },
				{ 0.22, 2.5 },
				{ 0.5, 3.8 },
				{ 1, 4.4 },
			},
			transparency = {
				{ 0, 0.85 },
				{ 0.22, 0.25 },
				{ 0.5, 0.4 },
				{ 0.8, 0.7 },
				{ 1, 1 },
			},
			speed = { 0.01, 0.01 },
			rotation = { 0, 0 },
			rotSpeed = { -95, -95 },
			lightEmission = 1,
			brightness = 1.6,
			zOffset = 0.7,
		})
	end

	return out
end

return {
	id = "hit.arcane_orb",
	name = "Astral Shatter",
	kind = "hit",
	tier = "mid",
	host = "any",
	refHeight = 2.2,
	follow = false,
	tags = {
		"mage",
		"arcane",
		"violet",
		"stars",
		"orb",
		"impact",
		"ranged",
	},
	blend = "additive",
	tintable = false,
	markers = {
		impact = 0,
		peak = PEAK,
		full = FULL,
	},
	pieces = shatter(3),
	defaultVariant = "lv3",
	variants = {
		lv1 = {
			tier = "cheap",
			pieces = shatter(1),
		},
		lv2 = {
			tier = "mid",
			pieces = shatter(2),
		},
		lv3 = {},
	},
	source = {
		from = "Goo Lineage Mage VFX, review round 4",
		art = "Library glow_soft, ring_crisp, star_fat and star_flare_big",
		licence = "Existing library assets",
	},
	notes = "Filled violet flashes of 2.5/3.2/4 studs with expanding shock rings. Lv2 adds nine stellar fragments; lv3 adds eighteen fragments, five lingering glints and a secondary shock front. Peak is 0.10 s, when the filled flash is at maximum size. No dynamic lights or beams. Played once for each orb contact.",
}
