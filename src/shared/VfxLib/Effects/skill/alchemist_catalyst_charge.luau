-- Round 3: The Impossible Distillery.
-- Preserve the accepted reagent paths and bottle composition.
-- Restore the rich luminous gold seal, avoiding the desaturated
-- white-grey appearance of Round 2.
-- lv2: smaller, quieter amber-gold seal.
-- lv3: larger, hotter gold seal with a luminous core.

local COLOURS = {
	{ 155, 255, 100 },
	{ 255, 175, 65 },
	{ 195, 125, 255 },
	{ 100, 225, 255 },
	{ 255, 125, 150 },
}

local function pieces(level: number): { any }
	local number = level + 2
	local radius = ({ 2.45, 2.75, 3.0 })[level]
	local side = ({ 1.35, 1.50, 1.65 })[level]
	local out: { any } = {}
	local directions = { "Back", "Left", "Front", "Right" }

	for i = 1, number do
		local phase = (i - 1) / number
		local angle = phase * 2 * math.pi
		local x = math.cos(angle)
		local z = math.sin(angle)
		local tangent = math.floor(phase * 4 + 0.5) % 4 + 1
		local start = (i - 1) * 0.035
		local speed = ({ 2.2, 2.8, 3.3 })[level]
		local inward = speed * speed / radius
		local height = 0.5 + (if i % 2 == 0 then 0.42 else 0)

		table.insert(out, {
			name = "reagent_" .. i,
			texture = "flask_flip",
			color = COLOURS[i],
			at = "body",
			offset = { radius * x, height, radius * z },
			orientation = "FacingCamera",
			locked = true,
			direction = directions[tangent],
			life = { 0.76, 0.76 },
			size = {
				{ 0, side * 0.35 },
				{ 0.22, side * 0.9 },
				{ 0.52, side },
				{ 0.84, side * 0.9 },
				{ 1, side * 0.65 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.17, 0.05 },
				{ 0.55, 0.05 },
				{ 0.82, 0.25 },
				{ 1, 1 },
			},
			speed = { speed, speed },
			accel = { -x * inward, 0.9, -z * inward },
			rotation = if i % 2 == 0 then { -12, -8 } else { 8, 12 },
			rotSpeed = if i % 2 == 0 then { 15, 20 } else { -20, -15 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 0.35,
			brightness = ({ 1.2, 1.4, 1.55 })[level],
			zOffset = 0.2,
			count = 1,
			delay = start,
			bursts = { { 0.54 + start, 1 } },
		})
	end

	if level >= 2 then
		table.insert(out, {
			name = "reagent_motes",
			texture = "glow_dot",
			color = {
				{ 0, { 255, 240, 180 } },
				{ 0.5, { 175, 255, 215 } },
				{ 1, { 165, 125, 255 } },
			},
			at = "body",
			offset = { 0, 0.5, 0 },
			radius = radius,
			height = 0.5,
			shape = "Sphere",
			shapeStyle = "Surface",
			direction = "Top",
			locked = true,
			life = { 0.35, 0.48 },
			size = {
				{ 0, 0.08 },
				{ 0.25, if level == 2 then 0.3 else 0.32 },
				{ 1, 0.03 },
			},
			transparency = {
				{ 0, 0.65 },
				{ 0.25, 0.05 },
				{ 1, 1 },
			},
			speed = { 1.1, 2 },
			spread = { 35, 35 },
			lightEmission = 1,
			brightness = 1.8,
			count = if level == 2 then 5 else 6,
			delay = 0.12,
			bursts = if level == 2
				then { { 0.32, 5 }, { 0.57, 5 }, { 0.80, 5 } }
				else { { 0.30, 6 }, { 0.48, 6 }, { 0.66, 6 }, { 0.84, 6 } },
		})

		table.insert(out, {
			name = "departure_glints",
			texture = "sparkle_cross_flip",
			color = { 255, 230, 155 },
			at = "body",
			offset = { 0.6, 0.65, -1.4 },
			locked = true,
			direction = "Top",
			life = { 0.28, 0.4 },
			size = {
				{ 0, 0.12 },
				{ 0.35, if level == 2 then 0.45 else 0.55 },
				{ 1, 0.06 },
			},
			transparency = {
				{ 0, 0.5 },
				{ 0.2, 0 },
				{ 1, 1 },
			},
			speed = { 1.2, 2.8 },
			spread = { 100, 100 },
			rotation = { -180, 180 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 1,
			brightness = 2,
			count = 4,
			delay = 0.08,
			bursts = if level == 2 then { { 0.45, 4 } } else { { 0.32, 4 }, { 0.70, 4 } },
		})

		local sealSize = if level == 2 then 5.1 else 6.8

		table.insert(out, {
			name = "catalyst_seal",
			texture = "alchemy_flip",
			-- Saturated gold throughout the particle's life.
			-- At the peak the seal must still be golden, not
			-- interpolating toward the near-white Round 2 colour.
			color = if level == 2
				then {
					{ 0, { 255, 160, 35 } },
					{ 0.35, { 255, 205, 85 } },
					{ 0.75, { 255, 190, 55 } },
					{ 1, { 235, 120, 20 } },
				}
				else {
					{ 0, { 255, 170, 35 } },
					{ 0.35, { 255, 225, 125 } },
					{ 0.75, { 255, 205, 75 } },
					{ 1, { 255, 145, 25 } },
				},
			at = "ground",
			flat = true,
			locked = true,
			count = 1,
			delay = 0.06,
			life = { 1.35, 1.35 },
			size = {
				{ 0, sealSize * 0.52 },
				{ 0.35, sealSize * 0.85 },
				{ 0.75, sealSize },
				{ 1, sealSize * 0.96 },
			},
			transparency = {
				{ 0, 1 },
				{ 0.25, if level == 2 then 0.48 else 0.18 },
				{ 0.70, if level == 2 then 0.35 else 0.05 },
				{ 1, 1 },
			},
			rotation = { 0, 0 },
			rotSpeed = { 32, 32 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 1,
			lightInfluence = 0,
			-- Full self-emission, but avoid excessive brightness
			-- bleaching the warm tint into white chalk.
			brightness = if level == 2 then 1.3 else 1.75,
			secondary = true,
		})
	end

	return out
end

return {
	id = "skill.alchemist_catalyst_charge",
	name = "Alchemist Catalyst Charge",
	kind = "skill",
	tier = "mid",
	host = "character",
	refHeight = 5,
	follow = true,
	tags = { "alchemist", "charge", "catalyst", "flasks", "ultimate" },
	blend = "normal+bloom",
	tintable = false,
	markers = { full = 1.2, peak = 1.02 },
	pieces = pieces(3),
	variants = {
		lv1 = { tier = "cheap", pieces = pieces(1) },
		lv2 = { tier = "mid", pieces = pieces(2) },
		lv3 = {},
	},
	defaultVariant = "lv3",
	source = {
		from = "Goo Lineage, goo-alchemist, 2026-11-25, review round 3",
		art = "library flask_flip, glow_dot, sparkle_cross_flip, alchemy_flip",
		licence = "owner's library assets",
	},
	notes = "Preserved three/four/five reagent paths. lv2 has a smaller, fainter gold seal; lv3 has a richer luminous gold seal. Full lightEmission with restrained brightness preserves gold saturation.",
}
