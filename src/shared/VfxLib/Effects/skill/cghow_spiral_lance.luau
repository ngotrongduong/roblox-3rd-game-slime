-- CGHOW Spiral Lance: CGHOW's "Spiral FX in UE5 Niagara" (tKtkvlXooJc) rebuilt (2026-11-15,
-- docs/vfx/references/cghow/55-spiral-lance.md). Beside the caster a lance of blue light draws itself up out of the
-- ground, point first: two ribbons of light winding round each other, tapering to a white-hot point, streaks of light
-- fanning back from the point, a thin white core down its middle, the spiral running toward the point so it reads as a
-- drill turning; sparkles flicker round it; then it darts point first on an arc into the target, where a cyan flare
-- bursts, a ring of light spreads and sparkles fly like a flower opening. His spiral is a cone mesh with a panning double-helix texture; here each layer is
-- a tapering Beam turned to the camera wearing a ChatGPT strip (the helix cropped to whole turns so it tiles), all
-- darting together (`strike`). Played at the target with opts.from = the caster's hands.
local CYAN = { { 0, { 235, 252, 255 } }, { 1, { 70, 200, 255 } } }
local DELAY = 0.1
local AIMING = 0.55
local FLIGHT = 0.22
local HIT = DELAY + AIMING + FLIGHT
-- (the lance, in the caster's frame: -z toward the target; its point at `to`)
-- (it stands up beside the caster, point to the sky, while it turns: a lance pointed ahead is seen end-on from the
-- gameplay camera behind the player, a dot (its first preview); out to the right so the body does not hide it)
local BACK = { 1.6, -0.8, -1.2 }
local POINT = { 1.6, 3.8, -1.2 }

local function layer(name, texture, colors, width, extra)
	local beam = {
		name = name,
		texture = texture,
		colors = colors,
		caster = true,
		from = BACK,
		to = POINT,
		width = width,
		delay = DELAY,
		life = AIMING + FLIGHT,
		transparency = { { 0, 0 }, { 1, 0 } },
		face = true,
		emerge = 0.3,
		strike = { at = AIMING, seconds = FLIGHT, bend = { 0, 2.5, 0 } },
	}
	for key, value in extra do
		beam[key] = value
	end
	return beam
end

return {
	id = "skill.cghow_spiral_lance",
	name = "Spiral Lance",
	kind = "skill",
	tier = "mid",
	host = "character",
	refHeight = 5,
	tags = { "cghow", "tutorial", "spiral", "lance", "drill", "spear", "projectile", "ranged", "skill", "blue", "cyan" },
	blend = "additive",
	palette = {},
	tintable = false,
	-- (its preview: the lance whole and turning, before it darts)
	markers = { fire = DELAY + AIMING, strike = HIT, peak = DELAY + 0.45 },
	pieces = {
		{
			-- a soft glow at the lance's back while it turns
			name = "glow",
			texture = "glow_soft",
			color = CYAN,
			caster = { 1.6, -0.6, -1.2 },
			count = 1,
			delay = DELAY,
			life = { AIMING + 0.05, AIMING + 0.05 },
			size = { { 0, 0.5 }, { 0.3, 3 }, { 0.9, 2.6 }, { 1, 0 } },
			transparency = { { 0, 0.4 }, { 0.3, 0.2 }, { 1, 0.6 } },
			lightEmission = 1,
			brightness = 2,
		},
		{
			-- sparkles flickering round it
			name = "sparkles",
			texture = "spec_star",
			color = CYAN,
			caster = { 1.6, 1.4, -1.2 },
			count = 18,
			delay = DELAY + 0.15,
			life = { 0.3, 0.55 },
			size = { { 0, 0 }, { 0.3, 0.35 }, { 1, 0 } },
			transparency = { { 0, 0 }, { 1, 0.3 } },
			speed = { 2, 4 },
			drag = 4,
			spread = { 180, 180 },
			rotation = { -180, 180 },
			rotSpeed = { -120, 120 },
			lightEmission = 1,
			brightness = 3,
			secondary = true,
		},
		{
			-- where it strikes: a cyan flare ...
			name = "flare",
			texture = "flare_burst",
			color = CYAN,
			at = "body",
			count = 1,
			delay = HIT,
			life = { 0.35, 0.35 },
			size = { { 0, 2 }, { 0.2, 6.5 }, { 1, 3.5 } },
			transparency = { { 0, 0 }, { 1, 1 } },
			rotation = { -180, 180 },
			lightEmission = 1,
			brightness = 3,
			zOffset = 2,
		},
		{
			-- ... a glow held a moment ...
			name = "hit",
			texture = "glow_soft",
			color = CYAN,
			at = "body",
			count = 1,
			delay = HIT,
			life = { 0.6, 0.6 },
			size = { { 0, 2 }, { 0.15, 4.5 }, { 1, 2 } },
			transparency = { { 0, 0.1 }, { 1, 1 } },
			lightEmission = 1,
			brightness = 1.8,
			zOffset = 1,
		},
		{
			-- ... a ring of light spreading ...
			name = "ring",
			texture = "ring_wave",
			color = CYAN,
			at = "body",
			count = 1,
			delay = HIT,
			life = { 0.4, 0.4 },
			size = { { 0, 1 }, { 1, 10 } },
			transparency = { { 0, 0 }, { 1, 1 } },
			lightEmission = 1,
			brightness = 2.5,
		},
		{
			-- ... and sparkles flying out like a flower opening
			name = "flower",
			texture = "spec_star",
			color = CYAN,
			at = "body",
			count = 30,
			delay = HIT,
			life = { 0.4, 0.8 },
			size = { { 0, 0.5 }, { 1, 0 } },
			transparency = { { 0, 0 }, { 1, 0.3 } },
			speed = { 6, 13 },
			spread = { 180, 180 },
			drag = 3,
			rotation = { -180, 180 },
			rotSpeed = { -180, 180 },
			lightEmission = 1,
			brightness = 3,
		},
	},
	beams = {
		-- the lance: two ribbons of light winding round each other, tapering to the point, running toward it ...
		-- (a positive TextureSpeed slides the picture toward `from`, lesson 294: toward the point is negative)
		layer(
			"helix",
			"cg_spiral_helix",
			{ { 235, 245, 255 }, { 255, 255, 255 } },
			{ 2.4, 0.35 },
			{ length = 2.2, speed = -3, glow = 2.2, zOffset = 0.5 }
		),
		-- ... a second, finer one crossing it, faster ...
		layer(
			"helix_fine",
			"cg_spiral_helix",
			{ { 200, 240, 255 }, { 230, 250, 255 } },
			{ 1.7, 0.25 },
			{ length = 1.6, speed = -4.5, glow = 1.6, zOffset = 0.3 }
		),
		-- ... streaks of light fanning back from the white-hot point ...
		layer(
			"streaks",
			"cg_light_streaks",
			{ { 220, 245, 255 }, { 255, 255, 255 } },
			{ 2.6, 1.4 },
			{ glow = 2, zOffset = 0.8 }
		),
		-- ... and a thin white core down its middle
		layer(
			"core",
			"band_white",
			{ { 230, 250, 255 }, { 255, 255, 255 } },
			{ 0.35, 0.12 },
			{ glow = 2.5, zOffset = 1 }
		),
	},
	light = {
		color = { 120, 210, 255 },
		range = 18,
		keys = { { 0, 0.5 }, { DELAY + 0.2, 2.5 }, { HIT - 0.05, 2.5 }, { HIT, 6 }, { HIT + 0.5, 0 } },
	},
	source = {
		from = "CGHOW, Spiral FX in UE5 Niagara (youtube.com/watch?v=tKtkvlXooJc), rebuilt 2026-11-15",
		art = "ChatGPT pictures drawn for the library (cg_spiral_helix, cg_light_streaks); free Creator Store pack textures (glow_soft, spec_star, flare_burst, ring_wave, band_white)",
		licence = "ChatGPT output owned by the owner; Creator Store free assets (no scripts kept)",
	},
	notes = "Play at the target with opts.from = the caster's hands: the lance turns before them until markers.fire, then darts into the target at markers.strike (deal the damage there).",
}
