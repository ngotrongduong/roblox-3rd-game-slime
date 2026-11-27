-- Stone Golem: a summoning skill (2026-11-09, the owner's "summoning ... hỗ trợ tấn công hoặc bảo vệ": "Thạch Nhân Hộ
-- Vệ"), a guardian called to protect. A circle of amber runes opens on the ground before the caster; a golem of rock
-- slabs bound by glowing amber rune cracks (the stock's 3D totem golem as a see-through hologram) rises out of the ground, rocks
-- and dust thrown up round it, and stands between the caster and the foes, twice their height. It plants itself:
-- dust rolls out, the ground cracks with amber light, and a ward of runes rings the caster; at lv3 a dome of amber
-- light closes over them and embers rise from the cracks. A few seconds later the golem crumbles back to rubble.
-- Played at the caster's own CFrame (it stands ahead of them, -z). Its level is the variant: lv1 the golem, lv2 the
-- ward and the cracks, lv3 (the default) the dome.
local AMBER = { { 0, { 255, 225, 150 } }, { 1, { 255, 150, 50 } } }
local DUST = { { 0, { 205, 185, 155 } }, { 1, { 140, 120, 95 } } }
local GROUND = -2.5 -- (the ground under the caster's root)
local AHEAD = -4 -- (where the golem stands)
local RISE = 0.1
local OUT = 0.6 -- (seconds it takes to come out of the ground)
local PLANT = 0.8
local END = 3.6 -- (it crumbles)

-- (the stock's own Totem Golem mesh, eight studs tall, worn as a HOLOGRAM: a ghost of amber light, the owner's note
-- 2026-11-14; it breaks up out of the ground as before, and fades as it crumbles)
local GOLEM = {
	model = "totem_golem",
	at = { 0, GROUND, AHEAD },
	delay = RISE,
	life = END - RISE,
	emerge = OUT,
	color = { 255, 170, 60 },
	transparency = { { 0, 1 }, { 0.1, 0.1 }, { 0.9, 0.15 }, { 1, 1 } },
}

local function pieces(n)
	local out = {
		{
			-- the circle of amber runes opening where the golem will rise
			name = "circle",
			texture = "rune_ring_outer",
			color = AMBER,
			at = "ground",
			offset = { 0, 0.1, AHEAD },
			flat = true,
			count = 1,
			life = { PLANT + 0.6, PLANT + 0.6 },
			size = { { 0, 1 }, { 0.2, 7 }, { 1, 7.5 } },
			transparency = { { 0, 1 }, { 0.2, 0.15 }, { 0.6, 0.3 }, { 1, 1 } },
			rotation = { 0, 0 },
			rotSpeed = { 40, 40 },
			lightEmission = 1,
			brightness = 1.6,
		},
		{
			-- rocks thrown up where it breaks out of the ground
			name = "rubble",
			texture = "rocks",
			color = { { 255, 255, 255 } },
			at = "ground",
			offset = { 0, 0.4, AHEAD },
			delay = RISE,
			count = 14,
			life = { 0.7, 1.1 },
			size = { { 0, 0.6 }, { 1, 0.4 } },
			speed = { 10, 18 },
			spread = { 45, 45 },
			direction = "Top",
			accel = { 0, -45, 0 },
			rotation = { -180, 180 },
			rotSpeed = { -300, 300 },
			lightEmission = 0,
			locked = false,
		},
		{
			-- ... dust boiling up round it as it rises
			name = "dust",
			texture = "dust_kick_flip",
			color = DUST,
			at = "ground",
			offset = { 0, 0.4, AHEAD },
			life = { 0.6, 0.9 },
			size = { { 0, 2 }, { 1, 4.5 } },
			transparency = { { 0, 0.3 }, { 1, 1 } },
			speed = { 3, 6 },
			spread = { 70, 70 },
			direction = "Top",
			drag = 3,
			rotation = { -30, 30 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 0,
			lightInfluence = 0,
			bursts = { { RISE, 5 }, { RISE + 0.3, 4 } },
		},
		{
			-- it plants itself: dust rolling out over the ground
			name = "slam",
			texture = "dust_ring",
			color = DUST,
			at = "ground",
			offset = { 0, 0.15, AHEAD + 1 },
			flat = true,
			count = 1,
			delay = PLANT,
			life = { 0.7, 0.7 },
			size = { { 0, 4 }, { 1, 15 } },
			transparency = { { 0, 0.2 }, { 1, 1 } },
			rotation = { -180, 180 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 0,
			lightInfluence = 0,
		},
		{
			-- it crumbles: its rocks falling apart ...
			name = "crumble",
			texture = "rocks",
			color = { { 255, 255, 255 } },
			at = "ground",
			offset = { 0, 4, AHEAD },
			count = 18,
			delay = END - 0.12,
			life = { 0.6, 0.9 },
			size = { { 0, 0.8 }, { 1, 0.5 } },
			speed = { 3, 8 },
			spread = { 180, 180 },
			accel = { 0, -45, 0 },
			rotation = { -180, 180 },
			rotSpeed = { -200, 200 },
			lightEmission = 0,
			locked = false,
		},
		{
			-- ... into a cloud of dust
			name = "fall",
			texture = "smoke_cloud_soft",
			color = DUST,
			at = "ground",
			offset = { 0, 2, AHEAD },
			count = 7,
			delay = END - 0.1,
			life = { 0.8, 1.2 },
			size = { { 0, 3 }, { 1, 6 } },
			transparency = { { 0, 0.4 }, { 1, 1 } },
			speed = { 1, 3 },
			spread = { 180, 40 },
			rotation = { -180, 180 },
			lightEmission = 0.3,
			brightness = 0.8,
			secondary = true,
		},
	}
	if n >= 2 then
		table.insert(out, {
			-- the ground cracking with amber light at its feet
			name = "cracks",
			texture = "crack_glow",
			color = AMBER,
			at = "ground",
			offset = { 0, 0.08, AHEAD + 0.5 },
			flat = true,
			count = 1,
			delay = PLANT,
			life = { END - PLANT, END - PLANT },
			size = { { 0, 3 }, { 0.08, 8 }, { 1, 8 } },
			transparency = { { 0, 0.1 }, { 0.85, 0.3 }, { 1, 1 } },
			rotation = { -180, 180 },
			lightEmission = 1,
			brightness = 1.5,
		})
		table.insert(out, {
			-- a ward of runes ringing the caster
			name = "ward",
			texture = "rune_ring_inner",
			color = AMBER,
			at = "ground",
			offset = { 0, 0.12, 0 },
			flat = true,
			count = 1,
			delay = PLANT,
			life = { END - PLANT, END - PLANT },
			size = { { 0, 3 }, { 0.08, 7 }, { 1, 7.4 } },
			transparency = { { 0, 1 }, { 0.08, 0.3 }, { 0.85, 0.45 }, { 1, 1 } },
			rotation = { 0, 0 },
			rotSpeed = { -25, -25 },
			lightEmission = 1,
			brightness = 1.5,
		})
	end
	if n == 3 then
		table.insert(out, {
			-- a dome of amber light closing over the caster
			name = "dome",
			texture = "bubble_sphere",
			color = AMBER,
			at = "waist",
			count = 1,
			delay = PLANT,
			life = { END - PLANT, END - PLANT },
			size = { { 0, 4 }, { 0.08, 8.5 }, { 1, 8.5 } },
			transparency = { { 0, 1 }, { 0.08, 0.65 }, { 0.85, 0.75 }, { 1, 1 } },
			lightEmission = 1,
			brightness = 1,
			zOffset = -1,
		})
		table.insert(out, {
			-- embers rising from the cracks
			name = "embers",
			texture = "spark_dot",
			color = AMBER,
			at = "ground",
			offset = { 0, 0.3, AHEAD + 0.5 },
			shape = "Disc",
			radius = 3,
			life = { 0.8, 1.3 },
			size = { { 0, 0.25 }, { 1, 0.05 } },
			speed = { 1.5, 3 },
			spread = { 15, 15 },
			direction = "Top",
			lightEmission = 1,
			brightness = 3,
			secondary = true,
			stream = { from = PLANT, to = END - 0.2, rate = { 14, 14 } },
		})
	end
	return out
end

local function level(n)
	return { pieces = pieces(n) }
end

local LV3 = level(3)

return {
	id = "skill.stone_golem",
	name = "Stone Golem",
	kind = "skill",
	tier = "heavy",
	host = "character",
	refHeight = 5,
	tags = { "summon", "summoning", "guardian", "golem", "stone", "earth", "runes", "protect", "shield", "skill" },
	blend = "additive",
	tintable = false,
	markers = { risen = RISE + OUT, guard = PLANT, crumble = END, peak = PLANT + 0.35 },
	bodies = { GOLEM },
	pieces = LV3.pieces,
	variants = { lv1 = level(1), lv2 = level(2), lv3 = {} },
	defaultVariant = "lv3",
	light = {
		color = { 255, 180, 90 },
		range = 14,
		keys = { { 0, 0 }, { PLANT, 2 }, { PLANT + 0.4, 1 }, { END, 1 }, { END + 0.3, 0 } },
	},
	source = {
		from = "the library (summoning skills, 2026-11-09)",
		art = "ChatGPT pictures drawn for the library (summon_golem, rune_ring_outer, rune_ring_inner); EffectCraft (dust_ring); free Creator Store pack textures (no scripts: rocks, dust_kick_flip, smoke_cloud_soft, crack_glow, bubble_sphere, spark_dot)",
		licence = "ChatGPT output owned by the owner; rendered for the owner's library; Creator Store free assets (no scripts kept)",
	},
	notes = "Play at the caster's CFrame: the golem stands 4 studs ahead of them from markers.risen (0.7 s); from markers.guard (0.8 s) to markers.crumble (3.6 s) block or soak what comes at the caster from the front (lv3: from every side, the dome). skill.summon_call is its wind-up.",
}
