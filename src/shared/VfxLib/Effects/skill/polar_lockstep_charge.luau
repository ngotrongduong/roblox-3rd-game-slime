-- Wave 6 A, review 3: two magnetic poles assemble beside the caster without blocking him.
-- The charge stays at shoulder height, on the far side of the caster from the camera.
local WHITE = { { 255, 255, 255 } }
local MINT = { { 0, { 227, 255, 246 } }, { 1, { 62, 218, 190 } } }
local PAIR = { 0, 0.72, -0.85 }

local function ready(name, side, angle)
	return {
		name = name,
		texture = "polar_rail",
		color = WHITE,
		at = "body",
		offset = { side * 1.85, 0.76, -0.25 },
		count = 1,
		delay = 0.48,
		life = { 0.9, 0.9 },
		size = { { 0, 0.9 }, { 0.36, 1.9 }, { 0.76, 2.6 }, { 1, 2.65 } },
		transparency = { { 0, 1 }, { 0.14, 0.23 }, { 0.42, 0.1 }, { 0.83, 0.08 }, { 1, 1 } },
		rotation = { angle, angle },
		rotSpeed = { -angle * 0.8, -angle * 0.8 },
		locked = true,
		lightEmission = 0,
		brightness = 1,
	}
end

local function flecks(name, delay, n, side, radius, size)
	return {
		name = name,
		texture = "polar_splinters",
		color = WHITE,
		at = "body",
		offset = { side * 2.35, 0.78, -0.2 },
		radius = radius,
		height = 0.68,
		shape = "Sphere",
		shapeStyle = "Volume",
		count = n,
		delay = delay,
		life = { 0.46, 0.56 },
		size = { { 0, size * 0.6 }, { 0.36, size }, { 1, size * 0.18 } },
		transparency = { { 0, 1 }, { 0.18, 0.09 }, { 0.7, 0.26 }, { 1, 1 } },
		flipbook = { layout = "Grid2x2", mode = "Loop", fps = { 0, 0 }, random = true },
		direction = if side < 0 then "Right" else "Left",
		speed = { 0.7, 1.25 },
		spread = { 25, 25 },
		rotation = { -180, 180 },
		rotSpeed = { -85, 85 },
		locked = true,
		brightness = 1,
		secondary = true,
	}
end

return {
	id = "skill.polar_lockstep_charge",
	name = "Polar Lockstep Charge",
	kind = "skill",
	tier = "mid",
	host = "character",
	refHeight = 5,
	tags = { "magnetism", "steel", "copper", "mechanical", "charge", "ranged" },
	blend = "normal",
	tintable = false,
	follow = true,
	duration = 1.42,
	markers = { full = 1.06, peak = 1.12 },
	defaultVariant = "lv3",
	pieces = {
		{
			name = "shoulder_pair",
			texture = "polar_charge_flip",
			color = WHITE,
			at = "body",
			offset = PAIR,
			-- Kept small and on the target-facing side of the caster, not close to the camera.
			locked = true,
			count = 1,
			life = { 1.14, 1.14 },
			size = { { 0, 2.55 }, { 0.33, 3.75 }, { 0.72, 4.35 }, { 1, 4.35 } },
			transparency = { { 0, 1 }, { 0.12, 0.13 }, { 0.67, 0.09 }, { 0.83, 0.65 }, { 1, 1 } },
			flipbook = { layout = "Grid4x4", mode = "OneShot", fps = { 16, 16 } },
			brightness = 1,
		},
		ready("left_ready_pole", -1, 32),
		ready("right_ready_pole", 1, -32),
		{
			name = "magnetic_gap",
			texture = "glow_soft",
			color = MINT,
			at = "body",
			offset = { 0, 0.72, -0.65 },
			locked = true,
			count = 1,
			delay = 0.28,
			life = { 1, 1 },
			size = { { 0, 0.35 }, { 0.43, 1.35 }, { 0.8, 1.65 }, { 1, 1.0 } },
			transparency = { { 0, 1 }, { 0.29, 0.82 }, { 0.7, 0.61 }, { 1, 1 } },
			lightEmission = 1,
			brightness = 0.8,
		},
		flecks("left_iron_alignment", 0.48, 4, -1, 0.72, 0.5),
	},
	light = {
		color = { 88, 223, 195 },
		range = 9,
		keys = { { 0, 0 }, { 0.45, 0.65 }, { 1.08, 1.45 }, { 1.39, 0 } },
	},
	variants = {
		lv1 = {
			tier = "mid",
			drop = { "magnetic_gap", "left_iron_alignment" },
		},
		lv2 = {
			tier = "mid",
			drop = { "left_iron_alignment" },
		},
		lv3 = {
			tier = "mid",
		},
		lv4 = {
			tier = "mid",
			extra = {
				flecks("right_iron_alignment", 0.73, 4, 1, 0.84, 0.59),
			},
		},
		lv5 = {
			tier = "mid",
			extra = {
				flecks("right_iron_alignment", 0.73, 4, 1, 0.84, 0.59),
				{
					name = "charge_lock_seam",
					texture = "polar_flux_seam",
					color = MINT,
					at = "body",
					offset = { 0, 0.72, -0.45 },
					locked = true,
					count = 1,
					delay = 0.93,
					life = { 0.41, 0.41 },
					size = { { 0, 0.9 }, { 0.35, 2.4 }, { 1, 2.35 } },
					transparency = { { 0, 1 }, { 0.24, 0.33 }, { 0.63, 0.28 }, { 1, 1 } },
					lightEmission = 1,
					brightness = 0.86,
				},
			},
		},
	},
	source = {
		from = "VfxLib fight skills wave 6 set A, review 3 (2026-11-23)",
		art = "ChatGPT: polar_charge_flip, polar_rail, polar_splinters, polar_flux_seam; library: glow_soft",
		licence = "Owner-directed original artwork plus existing library asset",
	},
	notes = "Two small pole silhouettes form at shoulder height, followed by two separate rotating steel rails at x +/-1.85, never in front of the camera. The centre stays open. Charge is cancellable at 1.2 seconds.",
}
