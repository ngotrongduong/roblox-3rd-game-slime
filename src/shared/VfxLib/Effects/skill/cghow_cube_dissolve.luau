-- CGHOW Cube Dissolve: CGHOW's "Dissolve into Cubes" (rSD3qtC_N8w, UE4 Niagara) rebuilt (2026-11-16,
-- docs/vfx/references/cghow/57-cube-dissolve.md). His head breaks into glowing cubes in a sweep from left to right: a
-- band of grid lines glows on it at the sweep's front, and behind the front a grid of small cubes with glowing edges
-- hangs where the head was, each one pulsing. His erosion of the body's own material is the game's: it hides the body
-- by markers.gone. Here a ChatGPT picture of an upright band of glowing grid squares (cg_grid_band) crosses the body
-- along its own x, left to right seen from behind; the cubes are a ChatGPT clip of one glowing wire cube tumbling and
-- pulsing (cg_cube_flip), each starting on a frame of its own. An emitter of a one-shot cannot move, so the sweep is
-- SLICED: the body's box is cut in four slices along x, each its own piece with a narrow box and an x offset, shedding
-- cubes only while the front crosses it (the arms' slices only as high as the arms). Cyan sparks stream off the half
-- the front is crossing, the floor glows faintly cyan under it, the body is outlined cyan as it goes (`highlight`, on
-- the instances the game names) and a last pop of cubes is thrown out as it is gone. It follows the body (`follow`):
-- the sweep runs along the body's own x whatever way it faces.
local CUBE = { { 0, { 235, 255, 255 } }, { 0.35, { 120, 235, 255 } }, { 1, { 40, 170, 255 } } }
local SPARK = { { 0, { 230, 255, 255 } }, { 0.4, { 110, 230, 255 } }, { 1, { 30, 150, 255 } } }
local SWEEP = 1.6 -- (seconds the front takes across the body, left to right)
local WIDTH = 3.2 -- (studs it crosses, from the body's left side to its right)
local FROM = -WIDTH / 2 -- (where it starts, studs along the body's x)
local SLICE = SWEEP / 4 -- (seconds the front takes over one of the four slices)
-- (the cube clip loops, each cube on its own frame and pace, so they pulse out of step: his sine of its own period)
local TUMBLE = { layout = "Grid4x4", mode = "Loop", fps = { 14, 22 }, random = true }

-- One slice of the body's box (1: the left one), shedding cubes from the moment the front reaches it until a little
-- after it has passed; the arms' slices (1 and 4) only as high as the arms, the middle ones the whole height.
local function slice(index, rate)
	local arm = index == 1 or index == 4
	local enter = SLICE * (index - 1)
	return {
		name = "dissolve_slice_" .. index,
		texture = "cg_cube_flip",
		color = CUBE,
		at = "body",
		box = { 0.2, if arm then 0.48 else 0.95, 0.5 },
		offset = { FROM + (index - 0.5) * WIDTH / 4, if arm then 0.3 else 0, 0 },
		locked = false,
		life = { 0.6, 1.1 },
		-- (0.38 at most read as dust behind the front, not as cubes)
		size = { { 0, 0.18 }, { 0.15, 0.5, 0.08 }, { 1, 0.34, 0.06 } },
		-- (an envelope: some cubes brighter than others, his one in ten twenty times as bright)
		transparency = { { 0, 0.6 }, { 0.12, 0.2, 0.18 }, { 0.7, 0.3, 0.2 }, { 1, 1 } },
		speed = { 0.3, 1 },
		spread = { 70, 70 },
		direction = "Top",
		accel = { 0, 0.8, 0 },
		drag = 1.5,
		rotation = { -180, 180 },
		rotSpeed = { -40, 40 },
		flipbook = TUMBLE,
		lightEmission = 1,
		brightness = 2.5,
		stream = { from = enter, to = enter + SLICE + 0.25, rate = { rate, rate / 4 } },
	}
end

-- Cyan sparks streaming off one half of the body while the front crosses it.
local function sparks(name, x, from, to)
	return {
		name = name,
		texture = "ember_streak",
		color = SPARK,
		at = "body",
		box = { 0.4, 0.85, 0.5 },
		offset = { x, 0, 0 },
		orientation = "VelocityParallel",
		locked = false,
		life = { 0.3, 0.6 },
		size = { { 0, 0.32 }, { 1, 0.06 } },
		transparency = { { 0, 0 }, { 0.7, 0.2 }, { 1, 1 } },
		speed = { 3, 7 },
		spread = { 75, 75 },
		direction = "Top",
		accel = { 0, 2, 0 },
		drag = 1,
		lightEmission = 1,
		brightness = 3,
		secondary = true,
		stream = { from = from, to = to, rate = { 30, 20 } },
	}
end

return {
	id = "skill.cghow_cube_dissolve",
	name = "Cube Dissolve",
	kind = "skill",
	tier = "heavy",
	host = "character",
	refHeight = 5,
	tags = { "cghow", "tutorial", "dissolve", "cubes", "voxel", "digital", "grid", "death", "despawn", "cyan" },
	blend = "additive",
	palette = { grid = { 70, 215, 255 }, rim = { 215, 250, 255 } },
	tintable = false,
	follow = true,
	markers = { gone = SWEEP, peak = 0.9 },
	highlight = {
		fill = "grid",
		outline = "rim",
		fillTransparency = 0.5,
		outlineTransparency = 0.1,
		seconds = SWEEP + 0.3,
		max = 4,
	},
	pieces = {
		{
			-- the grid front: an upright band of glowing grid squares on the body, crossing it left to right
			name = "dissolve_front",
			texture = "cg_grid_band",
			color = { { 0, { 170, 250, 255 } }, { 1, { 70, 215, 255 } } },
			at = "body",
			offset = { FROM, 0, 0 },
			orientation = "FacingCamera",
			locked = false,
			count = 1,
			delay = 0,
			life = { SWEEP, SWEEP },
			-- (6 studs covered the whole body, so the front read as standing still: a narrower band crosses it)
			size = { { 0, 4.1 }, { 0.15, 4.4 }, { 1, 4.4 } },
			transparency = { { 0, 1 }, { 0.08, 0.05 }, { 0.88, 0.1 }, { 1, 1 } },
			speed = { WIDTH / SWEEP, WIDTH / SWEEP },
			direction = "Right",
			lightEmission = 1,
			brightness = 2,
			zOffset = 0.8,
		},
		-- the cubes, slice by slice behind the front (the middle slices, over the whole height, shed the most)
		slice(1, 40),
		slice(2, 64),
		slice(3, 64),
		slice(4, 40),
		sparks("sparks_left", FROM / 2, 0.05, SWEEP / 2 + 0.15),
		sparks("sparks_right", -FROM / 2, SWEEP / 2 - 0.05, SWEEP),
		{
			-- a faint cyan glow on the floor under the body
			name = "floor_glow",
			texture = "glow_soft",
			color = { { 0, { 120, 235, 255 } }, { 1, { 40, 160, 255 } } },
			at = "ground",
			flat = true,
			count = 1,
			life = { SWEEP + 0.6, SWEEP + 0.6 },
			size = { { 0, 3 }, { 0.2, 5.5 }, { 1, 5 } },
			transparency = { { 0, 0.9 }, { 0.15, 0.62 }, { 0.75, 0.68 }, { 1, 1 } },
			speed = { 0.01, 0.01 },
			lightEmission = 1,
			brightness = 1,
			secondary = true,
		},
		{
			-- the last cubes thrown out as the body is gone
			name = "dissolve_pop",
			texture = "cg_cube_flip",
			color = CUBE,
			at = "body",
			box = { 0.5, 0.85, 0.4 },
			locked = false,
			count = 28,
			delay = SWEEP - 0.05,
			life = { 0.5, 0.9 },
			size = { { 0, 0.42, 0.06 }, { 1, 0.16 } },
			transparency = { { 0, 0 }, { 0.6, 0.15, 0.12 }, { 1, 1 } },
			speed = { 2.5, 6 },
			spread = { 180, 180 },
			accel = { 0, 1, 0 },
			drag = 2.5,
			rotation = { -180, 180 },
			rotSpeed = { -90, 90 },
			flipbook = TUMBLE,
			lightEmission = 1,
			brightness = 3,
		},
	},
	-- (under 2.5 through the sweep, lesson 175: the cubes are the light)
	light = {
		color = { 90, 220, 255 },
		range = 12,
		keys = { { 0, 0 }, { 0.2, 1.8 }, { SWEEP, 2.2 }, { SWEEP + 0.1, 2.5 }, { SWEEP + 0.7, 0 } },
	},
	source = {
		from = "CGHOW, Dissolve into Cubes (youtube.com/watch?v=rSD3qtC_N8w), rebuilt 2026-11-16",
		art = "ChatGPT pictures drawn for the library (cg_grid_band, cg_cube_flip); free Creator Store pack textures (ember_streak, glow_soft)",
		licence = "ChatGPT output owned by the owner; Creator Store free assets (no scripts kept)",
	},
	notes = "Play on a body that leaves as cubes (a defeated enemy, a player teleported out, a hologram switched off), with opts.adornees = the body's model for the cyan outline. It follows the body (the sweep runs along its own x, left to right seen from behind): hide the body at markers.gone and keep it, hidden, until the effect is over (the effect's parts are welded to it).",
}
