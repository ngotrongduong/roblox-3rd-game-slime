-- REVIEW ROUND 4
-- Timberbite.
--
-- Rebuild the impact around one clear primary flash.
-- Remove the travelling spectral ghost: its narrow silhouette
-- weakened lv3 rather than making it feel more powerful.
--
-- lv1: 1.5-stud flash, eight physical wood splinters.
-- lv2: 2.5-stud flash, fourteen splinters, expanding dust puffs.
-- lv3: 3.5-stud flash, twenty-four faster splinters,
--      dust puffs, dust ring and short white shock ring.
--
-- All three levels share the same physical arrow at contact.
-- Played at CFrame.lookAt(skin, skin + arrowDirection).
-- Local -Z points into the struck target.

local FULL = 0.52

local IVORY = {
	{ 0, { 255, 255, 245 } },
	{ 0.60, { 255, 240, 195 } },
	{ 1, { 255, 195, 105 } },
}
local DUST = {
	{ 0, { 215, 195, 160 } },
	{ 1, { 155, 135, 110 } },
}
local WHITE = {
	{ 0, { 255, 255, 255 } },
	{ 1, { 235, 245, 255 } },
}

local CONTACT = { 0, 0, 0.65 }

local function puncture(level)
	local size = ({ 1.5, 2.5, 3.5 })[level]

	return {
		name = "primary_impact_flash",
		texture = "star_flare",
		color = IVORY,
		at = "body",
		offset = CONTACT,
		orientation = "FacingCamera",
		count = 1,
		life = { 0.25, 0.25 },

		-- The previous flash had already shrunk substantially
		-- by the review marker. Keep this flash at its intended
		-- maximum size throughout the readable contact beat.
		size = {
			{ 0, size * 0.45 },
			{ 0.08, size * 0.92 },
			{ 0.20, size },
			{ 0.56, size },
			{ 0.75, size * 0.65 },
			{ 1, size * 0.08 },
		},
		transparency = {
			{ 0, 0.50 },
			{ 0.08, 0.02 },
			{ 0.40, 0.02 },
			{ 0.56, 0.10 },
			{ 0.78, 0.50 },
			{ 1, 1 },
		},
		rotation = { -20, 20 },
		rotSpeed = { -40, 40 },
		lightEmission = 1,
		brightness = ({ 2.1, 2.55, 3.0 })[level],

		-- Keep the flash readable at the surface even when
		-- neighbouring foes partly obscure the entry point.
		zOffset = 1.2,
	}
end

local function splinters(level)
	local size = ({ 0.85, 1.05, 1.20 })[level]
	local count = ({ 8, 14, 24 })[level]

	local slow = ({ 6.5, 9.0, 12.0 })[level]
	local fast = ({ 10.5, 14.0, 19.0 })[level]

	return {
		name = "physical_wood_splinters",
		texture = "goo_wood_splinters",
		role = "keep",
		at = "body",
		offset = CONTACT,
		count = count,
		delay = 0.005,
		life = if level == 3 then { 0.34, 0.44 } else { 0.28, 0.40 },

		size = {
			{ 0, size * 0.80 },
			{ 0.10, size },
			{ 0.58, size * 0.95 },
			{ 0.80, size * 0.70 },
			{ 1, size * 0.35 },
		},
		transparency = {
			{ 0, 0.10 },
			{ 0.08, 0 },
			{ 0.62, 0.04 },
			{ 0.82, 0.35 },
			{ 1, 1 },
		},

		-- Scatter outside the target, towards the archer and
		-- sideways. Never send the whole spray into the foe.
		direction = "Back",
		speed = { slow, fast },
		spread = if level == 3 then { 85, 85 } else { 70, 70 },

		accel = { 0, -14, 0 },
		drag = if level == 3 then 1.3 else 2.0,

		rotation = { -180, 180 },
		rotSpeed = { -300, 300 },

		flipbook = {
			layout = "Grid2x2",
			mode = "Random",
			fps = { 0, 0 },
			random = true,
		},

		lightEmission = 0,
		lightInfluence = 0,
		brightness = 1.2,
		zOffset = 0.45,
	}
end

local function dustPuffs(level)
	local size = if level == 2 then 2.4 else 2.7

	return {
		name = "physical_dust_puff",
		texture = "dust_kick_flip",
		color = DUST,
		at = "body",
		offset = { 0, 0, 0.70 },

		direction = "Back",
		speed = { 2.5, 4.5 },
		spread = { 75, 75 },
		accel = { 0, 1.5, 0 },
		drag = 3,

		life = { 0.32, 0.40 },

		size = {
			{ 0, size * 0.35 },
			{ 0.18, size * 0.72 },
			{ 0.48, size },
			{ 0.78, size * 0.96 },
			{ 1, size * 0.85 },
		},
		transparency = {
			{ 0, 0.75 },
			{ 0.12, 0.20 },
			{ 0.35, 0.24 },
			{ 0.70, 0.55 },
			{ 1, 1 },
		},

		rotation = { -180, 180 },
		rotSpeed = { -40, 40 },

		flipbook = {
			layout = "Grid4x4",
			mode = "OneShot",
		},

		lightEmission = 0,
		lightInfluence = 0,
		brightness = 1.1,
		zOffset = 0.45,

		bursts = if level == 2
			then {
				{ 0.025, 2 },
			}
			else {
				{ 0.020, 2 },
				{ 0.075, 1 },
			},
	}
end

local function dustRing()
	return {
		name = "expanding_dust_ring",
		texture = "dust_ring",
		color = DUST,
		at = "body",
		offset = { 0, 0, 0.75 },
		orientation = "FacingCamera",

		count = 1,
		delay = 0.025,
		life = { 0.38, 0.38 },

		direction = "Back",
		speed = { 1.0, 1.5 },
		spread = { 5, 5 },
		drag = 3,

		-- A separate, slower secondary silhouette.
		-- At peak, the dust is already opening around the flash.
		size = {
			{ 0, 1.4 },
			{ 0.18, 2.8 },
			{ 0.40, 3.8 },
			{ 0.72, 4.4 },
			{ 1, 4.4 },
		},
		transparency = {
			{ 0, 0.75 },
			{ 0.12, 0.18 },
			{ 0.40, 0.22 },
			{ 0.72, 0.55 },
			{ 1, 1 },
		},

		rotation = { 0, 359 },
		rotSpeed = { -30, 30 },

		flipbook = {
			layout = "Grid4x4",
			mode = "OneShot",
		},

		lightEmission = 0,
		lightInfluence = 0,
		brightness = 1.15,
		zOffset = 0.55,
	}
end

local function skinShock()
	return {
		name = "white_skin_shock_ring",
		texture = "ring_crisp",
		color = WHITE,
		at = "body",

		-- The shock ring is perpendicular to the incoming
		-- arrow and just outside the target's skin.
		offset = { 0, 0, 0.52 },
		upright = true,

		count = 1,
		delay = 0.02,
		life = { 0.20, 0.20 },
		speed = { 0.01, 0.01 },

		size = {
			{ 0, 0.80 },
			{ 0.12, 1.90 },
			{ 0.35, 3.35 },
			{ 0.55, 4.00 },
			{ 1, 4.00 },
		},
		transparency = {
			{ 0, 0.65 },
			{ 0.12, 0.06 },
			{ 0.40, 0.12 },
			{ 0.60, 0.22 },
			{ 0.80, 0.60 },
			{ 1, 1 },
		},

		rotation = { 0, 180 },
		rotSpeed = { -25, 25 },
		lightEmission = 1,
		brightness = 2.2,
		zOffset = 0.8,
	}
end

local function pieces(level)
	local out: { any } = {
		puncture(level),
		splinters(level),
	}

	if level >= 2 then
		table.insert(out, dustPuffs(level))
	end

	if level == 3 then
		table.insert(out, dustRing())
		table.insert(out, skinShock())
	end

	return out
end

local function beams(level)
	local width = ({ 0.65, 0.75, 0.85 })[level]

	return {
		{
			name = "seated_physical_arrow",
			texture = "arrow_steel",
			role = "keep",

			-- Same physical point of entry as the previous round.
			-- Do not add a second travelling spectral arrow.
			from = { 0, 0, 2.30 },
			to = { 0, 0, -0.25 },
			width = { width, width },

			life = 0.46,
			face = true,
			glow = 0,
			segments = 4,

			grow = {
				{ 0, 0.35 },
				{ 0.08, 1 },
				{ 0.17, 0.88 },
				{ 0.27, 0.98 },
				{ 0.42, 0.94 },
				{ 1, 0.94 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.06, 0 },
				{ 0.55, 0.02 },
				{ 0.76, 0.18 },
				{ 1, 1 },
			},
		},
	}
end

return {
	id = "hit.arrow",
	name = "Arrow Impact",
	kind = "hit",
	tier = "mid",
	host = "any",
	refHeight = 2.2,
	tags = {
		"ranger",
		"bow",
		"arrow",
		"physical",
		"wood",
		"dust",
		"hit",
	},
	blend = "normal+bloom",
	tintable = false,

	-- At 0.13 the primary flash is still at maximum size,
	-- the splinters are separating and lv3's shock ring is
	-- fully expanded. All levels share the same review time.
	markers = { full = FULL, peak = 0.13 },

	pieces = pieces(3),
	beams = beams(3),

	variants = {
		lv1 = {
			tier = "cheap",
			pieces = pieces(1),
			beams = beams(1),
		},
		lv2 = {
			tier = "mid",
			pieces = pieces(2),
			beams = beams(2),
		},
		lv3 = {},
	},

	defaultVariant = "lv3",

	source = {
		from = "Goo Lineage Ranger impacts, 2026-11-25; review round 4",
		art = "Original goo_wood_splinters; existing arrow_steel, star_flare, dust_kick_flip, dust_ring and ring_crisp textures",
		licence = "Original artwork for the owner's library; existing VfxLib assets",
	},

	notes = "Round 4: remove the spectral ghost and competing glints. Establish unmistakable 1.5/2.5/3.5-stud primary flashes, held at maximum size through the review marker. Escalate wood count and travel distance, introduce dust at lv2, and add the dust ring and white skin shock at lv3. No dynamic lights.",
}
