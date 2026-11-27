-- Abyss Tentacles: a summoning skill (2026-11-09, the owner's "summoning, triệu tập quái vật các loại": "Xúc Tu Vực
-- Sâu"), a horror from below called to seize a foe. A circle of the void opens under the foe, dark dust boiling off
-- it and violet motes rising; then giant tentacles (ChatGPT: purple-black, glowing violet suckers) burst out of the
-- ground round the foe one after another, tip first, rocks thrown up where each breaks out, and lean in over them into
-- a cage. They squeeze: a violet pop and a crack of light on the ground; the foe is held. Then they sink back into the
-- dark. Played at the foe with opts.from = the caster. Its level is the variant: lv1 3 tentacles, lv2 5, lv3 (the
-- default) 7.
local VIOLET = { { 0, { 235, 200, 255 } }, { 1, { 160, 80, 255 } } }
local DARK = { { 0, { 70, 50, 90 } }, { 1, { 35, 25, 50 } } }
local FIRST = 0.3 -- (the first tentacle breaks out)
local STEP = 0.07
local OUT = 0.3 -- (seconds each takes to come out)
local SQUEEZE = 1.0
local END = 2.6 -- (they have sunk)
local RADIUS = 3
local LEVELS = { lv1 = 3, lv2 = 5, lv3 = 7 }
local HEIGHTS = { 6.5, 5.6, 6.1, 5.3, 6.8, 5.8, 6.3 }

local function tentacles(count)
	local out: { any } = {}
	for i = 1, count do
		-- (round the foe, the first one on the far side so it shows over them from the player's camera)
		local angle = math.rad(90 + (i - 1) * 360 / count)
		local x, z = math.cos(angle), -math.sin(angle)
		local h = HEIGHTS[i]
		local delay = FIRST + (i - 1) * STEP
		table.insert(out, {
			name = "tentacle" .. i,
			texture = "summon_tentacle",
			colors = { { 255, 255, 255 }, { 255, 255, 255 } },
			along = 1,
			-- (from its base in the ground on the ring to its tip leaning in over the foe: the picture is stored that way;
			-- straight, as an emerging beam must be: the picture's own S-curve makes it a living thing)
			from = { x * RADIUS, -0.6, z * RADIUS },
			to = { x * 0.5, h, z * 0.5 },
			width = { 1.9, 1.3 },
			delay = delay,
			life = END - delay,
			transparency = { { 0, 0 }, { 0.85, 0 }, { 1, 1 } },
			-- (they sink: thinner as they go)
			grow = { { 0, 1 }, { 0.85, 1 }, { 1, 0.5 } },
			face = true,
			glow = 0,
			zOffset = 1,
			emerge = OUT,
			rise = "spray",
		})
	end
	return out
end

local function pieces()
	return {
		{
			-- the circle of the void opening under the foe
			name = "void",
			texture = "floor_void",
			color = VIOLET,
			at = "ground",
			offset = { 0, 0.1, 0 },
			flat = true,
			count = 1,
			life = { END, END },
			size = { { 0, 1 }, { 0.1, 9 }, { 1, 9.5 } },
			transparency = { { 0, 1 }, { 0.1, 0.2 }, { 0.85, 0.35 }, { 1, 1 } },
			rotation = { 0, 0 },
			rotSpeed = { -45, -45 },
			lightEmission = 1,
			brightness = 1.4,
		},
		{
			-- dark dust boiling off it
			name = "murk",
			texture = "dust_cloud_dark",
			color = DARK,
			at = "feet",
			box = { 1.4, 0.1, 1.4 },
			life = { 0.7, 1 },
			size = { { 0, 2 }, { 1, 4 } },
			transparency = { { 0, 0.4 }, { 1, 1 } },
			speed = { 1, 2.5 },
			spread = { 30, 30 },
			direction = "Top",
			rotation = { -180, 180 },
			rotSpeed = { -30, 30 },
			lightEmission = 0,
			zOffset = -1,
			secondary = true,
			stream = { from = 0, to = END - 0.6, rate = { 8, 8 } },
		},
		{
			-- violet motes rising out of the dark
			name = "motes",
			texture = "spark_dot",
			color = VIOLET,
			at = "feet",
			shape = "Disc",
			radius = 3.5,
			life = { 0.7, 1.1 },
			size = { { 0, 0.3 }, { 1, 0.05 } },
			speed = { 2, 4 },
			spread = { 10, 10 },
			direction = "Top",
			lightEmission = 1,
			brightness = 3,
			stream = { from = 0, to = END - 0.4, rate = { 16, 16 } },
		},
		{
			-- rocks thrown up where each tentacle breaks out
			name = "spray",
			texture = "rocks",
			color = { { 255, 255, 255 } },
			onLand = true,
			count = 6,
			life = { 0.5, 0.8 },
			size = { { 0, 0.45 }, { 1, 0.3 } },
			speed = { 9, 15 },
			spread = { 40, 40 },
			direction = "Top",
			accel = { 0, -45, 0 },
			rotation = { -180, 180 },
			rotSpeed = { -300, 300 },
			lightEmission = 0,
			locked = false,
		},
		{
			-- the squeeze: a violet pop on the foe ...
			name = "squeeze",
			texture = "impact_burst",
			color = VIOLET,
			at = "body",
			count = 1,
			delay = SQUEEZE,
			life = { 0.3, 0.3 },
			size = { { 0, 3 }, { 1, 7 } },
			speed = { 0.01, 0.01 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 1,
			brightness = 1.6,
			zOffset = 3,
		},
		{
			-- ... and a crack of violet light on the ground
			name = "crack",
			texture = "crack_glow",
			color = VIOLET,
			at = "ground",
			offset = { 0, 0.12, 0 },
			flat = true,
			count = 1,
			delay = SQUEEZE,
			life = { 1, 1 },
			size = { { 0, 3 }, { 0.15, 7 }, { 1, 7 } },
			transparency = { { 0, 0 }, { 0.6, 0.3 }, { 1, 1 } },
			rotation = { -180, 180 },
			lightEmission = 1,
			brightness = 1.8,
		},
		{
			-- they sink back into the dark
			name = "sink",
			texture = "dust_cloud_dark",
			color = DARK,
			at = "feet",
			box = { 1.6, 0.1, 1.6 },
			count = 8,
			delay = END - 0.35,
			life = { 0.6, 0.9 },
			size = { { 0, 2.5 }, { 1, 4.5 } },
			transparency = { { 0, 0.3 }, { 1, 1 } },
			speed = { 2, 4 },
			spread = { 60, 60 },
			direction = "Top",
			rotation = { -180, 180 },
			lightEmission = 0,
		},
	}
end

local variants = {}
for name, count in LEVELS do
	variants[name] = {
		beams = tentacles(count),
		markers = {
			grab = FIRST + (count - 1) * STEP + OUT,
			squeeze = SQUEEZE,
			free = END - 0.3,
			peak = SQUEEZE + 0.1,
		},
	}
end

return {
	id = "skill.abyss_tentacles",
	name = "Abyss Tentacles",
	kind = "skill",
	tier = "heavy",
	host = "character",
	refHeight = 5,
	tags = { "summon", "summoning", "horror", "tentacles", "void", "dark", "violet", "bind", "root", "single", "skill" },
	blend = "additive",
	tintable = false,
	markers = variants.lv3.markers,
	beams = variants.lv3.beams,
	pieces = pieces(),
	variants = { lv1 = variants.lv1, lv2 = variants.lv2, lv3 = {} },
	defaultVariant = "lv3",
	light = {
		color = { 180, 110, 255 },
		range = 14,
		keys = { { 0, 0 }, { 0.3, 1 }, { SQUEEZE, 2.2 }, { SQUEEZE + 0.4, 1 }, { END, 0 } },
	},
	source = {
		from = "the library (summoning skills, 2026-11-09)",
		art = "ChatGPT pictures drawn for the library (summon_tentacle, floor_void); EffectCraft (impact_burst); free Creator Store pack textures (no scripts: dust_cloud_dark, spark_dot, rocks, crack_glow)",
		licence = "ChatGPT output owned by the owner; rendered for the owner's library; Creator Store free assets (no scripts kept)",
	},
	notes = "Play at the foe with opts.from = the caster: the tentacles break out from 0.3 s and close over the foe by markers.grab; hold the foe (root or stun) from markers.squeeze (1.0 s, a hit) to markers.free (2.3 s). Levels: lv1 3 tentacles, lv2 5, lv3 (default) 7. skill.summon_call is its wind-up.",
}
