-- CGHOW Lava Rocks: CGHOW's "Lava Rocks" (ylr5fNvuywY) rebuilt (2026-11-15,
-- docs/vfx/references/cghow/44-lava-rocks.md). The caster slams the ground: a crack of glowing lava runs along the floor
-- from their feet to the target and clusters of lava crystals burst up out of it one after another, each a little
-- bigger, glowing white-yellow, cooling red and crumbling into embers; the last and biggest erupts under the target,
-- sparks shooting up, gobs of lava thrown out and a glow pooled on the floor. His spikes are meshes with an eroding
-- lava material; here they are a ChatGPT clip of a cluster of lava crystals bursting up and crumbling
-- (cg_lava_spike_flip), one copy at each spot of the crack, and the crack a ChatGPT strip on a flat beam
-- (cg_lava_crack). Played at the target with opts.from = the caster.
local LAVA = { { 0, { 255, 230, 150 } }, { 0.5, { 255, 130, 40 } }, { 1, { 200, 50, 20 } } }
local WHITE = { { 0, { 255, 255, 255 } }, { 1, { 255, 255, 255 } } }
local FIRST = 0.12 -- (the first cluster bursts)
local STEP = 0.1
local BURST = 1.1 -- (a cluster's life: the clip plays once)

-- the row: where along the way each cluster bursts, how big, a little off the line each side
local ROW = {
	{ along = 0.22, size = 2.6, side = 0.5 },
	{ along = 0.38, size = 3, side = -0.6 },
	{ along = 0.54, size = 3.5, side = 0.4 },
	{ along = 0.7, size = 4, side = -0.5 },
	{ along = 0.85, size = 4.6, side = 0.3 },
}
local LAST = FIRST + #ROW * STEP -- (the big one under the target)

local function cluster(name, along, size, side, delay)
	return {
		name = name,
		texture = "cg_lava_spike_flip",
		color = WHITE,
		along = along,
		-- (the clip's foot on the ground: its picture is centred)
		offset = { side, size * 0.4, 0 },
		count = 1,
		delay = delay,
		life = { BURST, BURST },
		size = { { 0, size }, { 1, size } },
		transparency = { { 0, 0 }, { 1, 0 } },
		speed = { 0.01, 0.01 },
		rotation = { 0, 0 },
		flipbook = { layout = "Grid4x4", mode = "OneShot" },
		lightEmission = 0.6,
		brightness = 1.5,
		zOffset = 1,
	}
end

local pieces = {
	{
		-- the slam: a ring of lava light rolling out from the caster's feet ...
		name = "slam",
		texture = "ring_rays",
		color = LAVA,
		along = 0,
		flat = true,
		count = 1,
		life = { 0.4, 0.4 },
		size = { { 0, 2 }, { 1, 9 } },
		transparency = { { 0, 0.1 }, { 0.6, 0.5 }, { 1, 1 } },
		lightEmission = 1,
		brightness = 2,
	},
	{
		-- ... and embers jumping off the hands' blow
		name = "slam_embers",
		texture = "ember_streak",
		color = LAVA,
		along = 0,
		orientation = "VelocityParallel",
		count = 16,
		life = { 0.3, 0.6 },
		size = { { 0, 0.5 }, { 1, 0.1 } },
		transparency = { { 0, 0 }, { 1, 1 } },
		speed = { 8, 14 },
		spread = { 50, 50 },
		direction = "Top",
		accel = { 0, -20, 0 },
		lightEmission = 1,
		brightness = 3,
	},
}
for i, spot in ROW do
	local delay = FIRST + (i - 1) * STEP
	table.insert(pieces, cluster("cluster" .. i, spot.along, spot.size, spot.side, delay))
end
-- the last and biggest under the target (12 emitters: a skill's cap)
table.insert(pieces, cluster("great", 1, 6.5, 0, LAST))
for _, piece in
	{
		{
			-- ... a flash as it erupts ...
			name = "flash",
			texture = "flare_burst",
			color = LAVA,
			at = "body",
			count = 1,
			delay = LAST,
			life = { 0.3, 0.3 },
			size = { { 0, 3 }, { 1, 9 } },
			transparency = { { 0, 0.1 }, { 1, 1 } },
			rotation = { -180, 180 },
			lightEmission = 1,
			brightness = 2,
			zOffset = 2,
		},
		{
			-- ... sparks shooting up ...
			name = "sparks",
			texture = "ember_streak",
			color = LAVA,
			at = "feet",
			orientation = "VelocityParallel",
			count = 30,
			delay = LAST + 0.03,
			life = { 0.5, 1 },
			size = { { 0, 0.6 }, { 1, 0.1 } },
			transparency = { { 0, 0 }, { 1, 1 } },
			speed = { 14, 26 },
			spread = { 35, 35 },
			direction = "Top",
			drag = 1.5,
			accel = { 0, -25, 0 },
			lightEmission = 1,
			brightness = 3,
		},
		{
			-- ... gobs of lava thrown out ...
			name = "gobs",
			texture = "cg_lava_blob_flip",
			color = WHITE,
			at = "feet",
			count = 7,
			delay = LAST + 0.05,
			life = { 0.7, 1.1 },
			size = { { 0, 0.8 }, { 1, 0.7 } },
			transparency = { { 0, 0 }, { 1, 0 } },
			speed = { 9, 15 },
			spread = { 45, 45 },
			direction = "Top",
			accel = { 0, -35, 0 },
			rotation = { -180, 180 },
			rotSpeed = { -200, 200 },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 0.5,
			brightness = 1.5,
		},
		{
			-- ... and a glow pooled on the floor round it
			name = "pool",
			texture = "glow_soft",
			color = LAVA,
			at = "ground",
			flat = true,
			count = 1,
			delay = LAST,
			life = { 1.3, 1.3 },
			size = { { 0, 3 }, { 0.15, 10 }, { 1, 9 } },
			transparency = { { 0, 0.5 }, { 0.2, 0.4 }, { 1, 1 } },
			speed = { 0.01, 0.01 },
			lightEmission = 1,
			brightness = 1,
		},
	}
do
	table.insert(pieces, piece)
end

return {
	id = "skill.cghow_lava_rocks",
	name = "Lava Rocks",
	kind = "skill",
	tier = "heavy",
	host = "character",
	refHeight = 5,
	tags = { "cghow", "tutorial", "lava", "rocks", "crystals", "spikes", "line", "ground", "fire", "orange" },
	blend = "additive",
	palette = {},
	tintable = false,
	markers = { slam = 0, impact = LAST, peak = LAST + 0.2 },
	pieces = pieces,
	beams = {
		{
			-- the crack of lava running along the floor from the caster's feet to the target
			name = "crack",
			texture = "cg_lava_crack",
			colors = { { 255, 255, 255 }, { 255, 230, 200 } },
			along = { 0.05, 1 },
			from = { 0, 0.06, 0 },
			to = { 0, 0.06, 0 },
			flat = true,
			width = { 1.2, 2.2 },
			delay = 0.04,
			life = LAST + BURST + 0.3,
			transparency = { { 0, 0 }, { 0.8, 0.1 }, { 1, 1 } },
			glow = 2,
			emerge = LAST - 0.05,
		},
	},
	light = {
		color = { 255, 130, 50 },
		range = 20,
		keys = {
			{ 0, 0 },
			{ 0.03, 3 },
			{ LAST, 2 },
			{ LAST + 0.05, 6 },
			{ LAST + 0.8, 1.5 },
			{ LAST + BURST + 0.3, 0 },
		},
	},
	source = {
		from = "CGHOW, Lava Rocks (youtube.com/watch?v=ylr5fNvuywY), rebuilt 2026-11-15",
		art = "ChatGPT pictures drawn for the library (cg_lava_spike_flip, cg_lava_crack, cg_lava_blob_flip); free Creator Store pack textures (ring_rays, ember_streak, glow_dot, flare_burst, glow_soft)",
		licence = "ChatGPT output owned by the owner; Creator Store free assets (no scripts kept)",
	},
	notes = "Play at the target with opts.from = the caster: the crack runs on the target's ground from under the caster, the clusters burst one after another and the big one erupts under the target at markers.impact.",
}
