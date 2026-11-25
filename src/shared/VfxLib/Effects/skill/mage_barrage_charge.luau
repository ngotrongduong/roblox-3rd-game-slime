-- Arcane Constellation, final colour refinement.
-- Three/four/five violet satellites gather around the upper body.
-- Saturated violet artwork, soft violet halos and small hot centres.
-- Preserve the upper-body placement and established level progression.
--
-- Cheap tier: three satellite emitters, no separate halos.
-- Mid tier: each satellite receives its own soft violet halo.
-- The focus heart is omitted to make room for those halos.
-- Lv3 uses the heavy tier because five satellites, five halos,
-- a ground seal and rising motes require twelve emitters.
local FULL = 0.8
local PEAK = 0.7

local VIOLET = {
	{ 0, { 95, 25, 230 } },
	{ 0.25, { 135, 40, 255 } },
	{ 0.7, { 165, 65, 255 } },
	{ 1, { 105, 30, 235 } },
}

local HALO = {
	{ 0, { 95, 25, 225 } },
	{ 0.45, { 135, 40, 255 } },
	{ 0.8, { 150, 55, 255 } },
	{ 1, { 90, 25, 215 } },
}

local function constellation(level)
	local number = level + 2
	local radius = ({ 2.05, 2.25, 2.5 })[level]
	local diameter = ({ 1.15, 1.25, 1.35 })[level]

	local out: { any } = {}

	for i = 1, number do
		local angle = (i - 1) * math.pi * 2 / number
		local x = math.sin(angle) * radius
		local z = math.cos(angle) * radius
		local y = 2.25 + math.cos(angle * 2 + 0.3) * 0.28
		local offset = { x, y, z }
		local delay = (i - 1) * 0.012
		local turn = (110 + level * 25) * (if i % 2 == 0 then -1 else 1)

		table.insert(out, {
			name = "satellite_" .. i,
			texture = "goo_arcane_satellite",
			color = VIOLET,
			at = "body",
			offset = offset,
			count = 1,
			delay = delay,
			locked = true,
			life = { 0.94, 0.94 },
			size = {
				{ 0, diameter * 0.35 },
				{ 0.13, diameter * 0.9 },
				{ 0.4, diameter * 0.92 },
				{ 0.72, diameter },
				{ 0.88, diameter * 0.94 },
				{ 1, diameter * 0.3 },
			},
			transparency = {
				{ 0, 0.8 },
				{ 0.12, 0.12 },
				{ 0.42, 0.08 },
				{ 0.74, 0 },
				{ 0.88, 0.05 },
				{ 1, 1 },
			},
			speed = { 0, 0 },
			rotation = { i * 57, i * 57 },
			rotSpeed = { turn, turn },
			lightEmission = 1,
			brightness = ({ 1.65, 1.9, 2.2 })[level],
			zOffset = 0.8,
		})

		if level >= 2 then
			local haloSize = diameter * 1.55

			table.insert(out, {
				name = "satellite_halo_" .. i,
				texture = "glow_soft",
				color = HALO,
				at = "body",
				offset = offset,
				count = 1,
				delay = delay,
				locked = true,
				life = { 0.94, 0.94 },
				size = {
					{ 0, haloSize * 0.25 },
					{ 0.15, haloSize * 0.85 },
					{ 0.45, haloSize * 0.92 },
					{ 0.74, haloSize },
					{ 0.88, haloSize * 0.92 },
					{ 1, haloSize * 0.25 },
				},
				transparency = {
					{ 0, 1 },
					{ 0.15, 0.55 },
					{ 0.45, 0.45 },
					{ 0.74, if level == 3 then 0.2 else 0.32 },
					{ 0.88, 0.45 },
					{ 1, 1 },
				},
				speed = { 0, 0 },
				lightEmission = 1,
				brightness = if level == 3 then 2.0 else 1.6,
				zOffset = 0.5,
			})
		end
	end

	if level == 3 then
		table.insert(out, {
			name = "constellation_seal",
			texture = "rune_circle_violet",
			color = {
				{ 0, { 105, 65, 245 } },
				{ 0.7, { 185, 125, 255 } },
				{ 1, { 120, 65, 230 } },
			},
			ground = true,
			offset = { 0, 0.06, 0 },
			flat = true,
			locked = true,
			count = 1,
			life = { 0.94, 0.94 },
			size = {
				{ 0, 2.1 },
				{ 0.18, 5.81 },
				{ 0.7, 7 },
				{ 0.88, 7 },
				{ 1, 7.28 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.18, 0.4 },
				{ 0.72, 0.02 },
				{ 0.88, 0.25 },
				{ 1, 1 },
			},
			speed = { 0.01, 0.01 },
			rotation = { 0, 0 },
			rotSpeed = { -65, -65 },
			flipbook = {
				layout = "Grid4x4",
				mode = "Loop",
			},
			lightEmission = 1,
			brightness = 2.4,
		})

		table.insert(out, {
			name = "rising_starlight",
			texture = "glow_dot",
			color = {
				{ 0, { 105, 40, 245 } },
				{ 0.5, { 165, 90, 255 } },
				{ 1, { 220, 175, 255 } },
			},
			at = "feet",
			offset = { 0, 0.1, 0 },
			radius = 2.6,
			height = 0.2,
			shape = "Box",
			shapeStyle = "Volume",
			direction = "Top",
			locked = true,
			life = { 0.42, 0.6 },
			size = {
				{ 0, 0.12 },
				{ 0.22, 0.32 },
				{ 0.65, 0.25 },
				{ 1, 0.04 },
			},
			transparency = {
				{ 0, 0.8 },
				{ 0.18, 0.05 },
				{ 0.7, 0.15 },
				{ 1, 1 },
			},
			speed = { 4.5, 7 },
			spread = { 12, 12 },
			accel = { 0, 1.5, 0 },
			stream = {
				from = 0.03,
				to = 0.63,
				rate = { 40, 40 },
				burst = 4,
			},
			lightEmission = 1,
			brightness = 2.8,
			zOffset = 0.25,
		})
	end

	return out
end

return {
	id = "skill.mage_barrage_charge",
	name = "Arcane Constellation",
	kind = "skill",
	tier = "heavy",
	host = "character",
	refHeight = 5,
	follow = true,
	tags = {
		"mage",
		"arcane",
		"violet",
		"charge",
		"orb",
		"constellation",
	},
	blend = "additive",
	tintable = false,
	markers = {
		full = FULL,
		peak = PEAK,
	},
	pieces = constellation(3),
	defaultVariant = "lv3",
	variants = {
		lv1 = {
			tier = "cheap",
			pieces = constellation(1),
		},
		lv2 = {
			tier = "mid",
			pieces = constellation(2),
		},
		lv3 = {},
	},
	source = {
		from = "Goo Lineage Mage VFX, violet colour refinement",
		art = "goo_arcane_satellite; library glow_soft, rune_circle_violet and glow_dot",
		licence = "Owner's generated artwork and existing library assets",
	},
	notes = "Three/four/five saturated violet satellites around the upper body. Lower artwork brightness prevents additive white clipping. Lv2 adds individual violet halos. Lv3 adds the fifth satellite, brighter halos, ground seal and rising starlight. Cancel over 0.12 s on release.",
}
