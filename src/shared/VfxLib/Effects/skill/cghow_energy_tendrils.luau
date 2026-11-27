-- CGHOW Energy Tendrils: CGHOW's "Ribbon & Mesh Trail in Unreal Engine 5.4 Niagara" (uxqVcSrzCXA) rebuilt
-- (2026-11-15, docs/vfx/references/cghow/52-energy-tendrils.md). A knot of power bursts in the air: a hot orange-white
-- flash, and ten tendrils of purple lightning lash out of it all round, each a white-violet core with jagged arcs off
-- both sides, crackling and flowing outward, then thinning away; orange sparks fly, violet motes drift and a crack of
-- purple light glows on the floor under it. His tendrils are ribbons following particles flung out of a point, wearing
-- a panning energy texture; here each is a Beam from the middle out, wearing a ChatGPT strip of a core line with
-- lightning off both sides, thrown anew every few frames. Played at the spot (follow = false).
local VIOLET = { { 255, 235, 255 }, { 165, 70, 255 } }
local HOT = { { 0, { 255, 250, 225 } }, { 0.4, { 255, 190, 80 } }, { 1, { 255, 110, 30 } } }
local PURPLE = { { 0, { 245, 220, 255 } }, { 1, { 160, 70, 255 } } }
local LIFE = 1.2

-- the ten tendrils: round the middle, each its own reach and height
local REACH = { 7, 6.2, 7.6, 6.5, 7.2, 6, 7.8, 6.6, 7, 6.3 }
local RISE = { 0.8, -1.2, 2, -0.4, 1.4, -1.6, 0.4, 2.4, -0.9, 1 }
local tendrils = {}
for i = 1, 10 do
	local angle = (i - 1) / 10 * math.pi * 2 + 0.2
	tendrils[i] = {
		name = `tendril_{i}`,
		texture = "cg_energy_tendrils",
		colors = VIOLET,
		from = { 0, 0, 0 },
		to = { math.cos(angle) * REACH[i], RISE[i], math.sin(angle) * REACH[i] },
		width = { 1.3, 0.45 },
		delay = (i % 4) * 0.04,
		life = LIFE,
		-- (a jittering bolt cannot `emerge`: it lashes out by its width instead)
		grow = { { 0, 0 }, { 0.06, 1.3 }, { 0.3, 1 }, { 0.8, 0.8 }, { 1, 0.2 } },
		transparency = { { 0, 0 }, { 0.75, 0.1 }, { 1, 1 } },
		edge = { 0, 0.5 },
		length = 3.5,
		-- (a positive TextureSpeed slides the picture toward `from`, lesson 294: outward is negative)
		speed = -5,
		jitter = 0.6,
		flicker = 0.08,
		face = true,
		glow = 2.5,
	}
end

return {
	id = "skill.cghow_energy_tendrils",
	name = "Energy Tendrils",
	kind = "skill",
	tier = "heavy",
	host = "any",
	refHeight = 5,
	tags = {
		"cghow",
		"tutorial",
		"energy",
		"tendrils",
		"lightning",
		"portal",
		"burst",
		"nova",
		"magic",
		"purple",
		"violet",
	},
	blend = "additive",
	palette = {},
	tintable = false,
	markers = { peak = 0.15, ending = LIFE },
	pieces = {
		{
			-- the hot orange-white flash the tendrils lash out of ...
			name = "core",
			texture = "flare_burst",
			color = HOT,
			at = "body",
			count = 1,
			life = { 0.4, 0.4 },
			size = { { 0, 1.5 }, { 0.2, 6 }, { 1, 3 } },
			transparency = { { 0, 0 }, { 1, 1 } },
			rotation = { -180, 180 },
			lightEmission = 1,
			brightness = 3,
			zOffset = 2,
		},
		{
			-- ... a violet glow held at the middle while they crackle
			name = "heart",
			texture = "glow_soft",
			color = PURPLE,
			at = "body",
			count = 1,
			life = { LIFE, LIFE },
			size = { { 0, 1 }, { 0.08, 4.5 }, { 0.7, 3.6 }, { 1, 0 } },
			transparency = { { 0, 0.1 }, { 0.7, 0.3 }, { 1, 1 } },
			lightEmission = 1,
			brightness = 2,
			zOffset = 1,
		},
		{
			-- ... a ring of light thrown out with them
			name = "ring",
			texture = "ring_wave",
			color = PURPLE,
			at = "body",
			count = 1,
			life = { 0.45, 0.45 },
			size = { { 0, 1 }, { 1, 13 } },
			transparency = { { 0, 0.1 }, { 1, 1 } },
			lightEmission = 1,
			brightness = 2,
		},
		{
			-- orange sparks flying ...
			name = "sparks",
			texture = "ember_streak",
			color = HOT,
			at = "body",
			orientation = "VelocityParallel",
			count = 40,
			life = { 0.4, 0.8 },
			size = { { 0, 0.5 }, { 1, 0.1 } },
			transparency = { { 0, 0 }, { 0.7, 0.2 }, { 1, 1 } },
			speed = { 14, 26 },
			spread = { 180, 180 },
			drag = 3,
			accel = { 0, -6, 0 },
			lightEmission = 1,
			brightness = 3,
		},
		{
			-- ... violet motes drifting after
			name = "motes",
			texture = "glow_dot",
			color = PURPLE,
			at = "body",
			radius = 3,
			shape = "Sphere",
			count = 30,
			delay = 0.15,
			life = { 0.8, 1.5 },
			size = { { 0, 0.25 }, { 1, 0 } },
			transparency = { { 0, 0 }, { 1, 0.3 } },
			speed = { 1, 3 },
			spread = { 180, 180 },
			drag = 1.5,
			accel = { 0, 1, 0 },
			lightEmission = 1,
			brightness = 3,
			secondary = true,
		},
		{
			-- ... and a crack of purple light glowing on the floor under it
			name = "crack",
			texture = "cg_ground_crack",
			color = PURPLE,
			at = "ground",
			flat = true,
			count = 1,
			life = { LIFE + 0.4, LIFE + 0.4 },
			size = { { 0, 3 }, { 0.08, 8 }, { 1, 8.5 } },
			transparency = { { 0, 0.1 }, { 0.7, 0.2 }, { 1, 1 } },
			speed = { 0.01, 0.01 },
			rotation = { -180, 180 },
			lightEmission = 1,
			brightness = 2,
			secondary = true,
		},
	},
	beams = tendrils,
	light = {
		color = { 190, 120, 255 },
		range = 20,
		keys = { { 0, 6 }, { 0.2, 4 }, { LIFE - 0.3, 2 }, { LIFE + 0.2, 0 } },
	},
	source = {
		from = "CGHOW, Ribbon & Mesh Trail in Unreal Engine 5.4 Niagara (youtube.com/watch?v=uxqVcSrzCXA), rebuilt 2026-11-15",
		art = "a ChatGPT picture drawn for the library (cg_energy_tendrils, cg_ground_crack); free Creator Store pack textures (flare_burst, glow_soft, ring_wave, ember_streak, glow_dot)",
		licence = "ChatGPT output owned by the owner; Creator Store free assets (no scripts kept)",
	},
	notes = "Play at the spot: a nova, a portal tearing open, an area blast of dark power. The tendrils keep their own violet.",
}
