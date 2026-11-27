-- CGHOW Icicle Slash: CGHOW's "Create a Chilling Icicles Slash VFX in Unreal Engine 4 (Ice Attack Tutorial)"
-- (GgHRkQLa1KE) rebuilt (2026-11-14, docs/vfx/references/cghow/10-icicle-slash.md). His caster swings and a line of
-- icicles bursts out of the floor ahead of her, one after another, the farthest last; each stands a moment, then
-- dissolves into falling shards; frost spreads on the floor under them, cold mist rolls along the line, sparks shoot
-- down it and sparkles twinkle over it. Here each cluster of icicles is one ChatGPT clip (it erupts, stands and
-- shatters by itself), six of them stepped along the line, their delays his emitter delays.
local ICE = { { 0, { 235, 250, 255 } }, { 1, { 150, 210, 255 } } }
local STEP = 0.07

local pieces = {
	{
		-- the frost spreading on the floor along the line
		name = "frost",
		texture = "floor_frost",
		color = ICE,
		at = "ground",
		offset = { 0, 0, -6 },
		flat = true,
		count = 1,
		life = { 1.6, 1.6 },
		size = { { 0, 3 }, { 0.2, 10 }, { 1, 10.5 } },
		transparency = { { 0, 0.5 }, { 0.6, 0.6 }, { 1, 1 } },
		rotation = { -10, 10 },
		lightEmission = 1,
		brightness = 1.4,
	},
}

-- (the clusters: ahead along -z, a little left and right of the line, larger as they go)
local CLUSTERS = {
	{ -0.3, -2.4, 2.4 },
	{ 0.4, -3.8, 2.9 },
	{ -0.4, -5.3, 3.3 },
	{ 0.3, -6.8, 3.7 },
	{ -0.2, -8.3, 4 },
	{ 0.2, -9.8, 3.6 },
}
for index, c in CLUSTERS do
	table.insert(pieces, {
		name = `icicles{index}`,
		texture = "cg_icicle_burst_flip",
		role = "keep",
		at = "ground",
		offset = { c[1], c[3] * 0.46, c[2] },
		count = 1,
		delay = (index - 1) * STEP,
		life = { 1.15, 1.15 },
		size = { { 0, c[3] }, { 1, c[3] } },
		transparency = { { 0, 0 }, { 0.85, 0 }, { 1, 1 } },
		speed = { 0.01, 0.01 },
		orientation = "FacingCameraWorldUp",
		flipbook = { layout = "Grid4x4", mode = "OneShot" },
		lightEmission = 0.2,
		lightInfluence = 0.3,
		brightness = 1.3,
	})
end

table.insert(pieces, {
	-- cold mist rolling along the line
	name = "mist",
	texture = "smoke_frost",
	role = "keep",
	at = "ground",
	offset = { 0, 0.6, -6 },
	box = { 1.5, 0.2, 8 },
	count = 10,
	delay = 0.05,
	life = { 1, 1.6 },
	size = { { 0, 1.6 }, { 1, 3.4 } },
	transparency = { { 0, 0.6 }, { 1, 1 } },
	speed = { 0.5, 1.5 },
	spread = { 60, 60 },
	direction = "Top",
	drag = 1.5,
	rotation = { -180, 180 },
	rotSpeed = { -30, 30 },
	lightEmission = 0.4,
	brightness = 1,
})
table.insert(pieces, {
	-- sparks shooting down the line: speed
	name = "sparks",
	texture = "needle_glow",
	color = ICE,
	at = "ground",
	offset = { 0, 0.8, -1.5 },
	count = 16,
	life = { 0.25, 0.45 },
	size = { { 0, 0.35 }, { 1, 0.15 } },
	rotation = { 90, 90 }, -- (the upright needle turned to point along its flight, lessons 112 and 323)
	squash = { { 0, 2.5 }, { 1, 2.5 } },
	transparency = { { 0, 0 }, { 1, 1 } },
	speed = { 26, 36 },
	spread = { 6, 6 },
	direction = "Front",
	orientation = "VelocityParallel",
	drag = 2,
	lightEmission = 1,
	brightness = 3,
})
table.insert(pieces, {
	-- sparkles twinkling over the icicles
	name = "sparkles",
	texture = "spec_star",
	color = { { 0, { 255, 255, 255 } }, { 1, { 190, 225, 255 } } },
	at = "ground",
	offset = { 0, 1.8, -6 },
	box = { 1.6, 1.4, 8 },
	count = 26,
	delay = 0.1,
	life = { 0.3, 0.8 },
	size = { { 0, 0 }, { 0.3, 0.5 }, { 1, 0 } },
	transparency = { { 0, 0 }, { 1, 0.2 } },
	speed = { 0.2, 1 },
	spread = { 180, 180 },
	rotation = { -180, 180 },
	lightEmission = 1,
	brightness = 3,
	secondary = true,
})

return {
	id = "skill.cghow_icicle_slash",
	name = "Icicle Slash",
	kind = "skill",
	tier = "heavy",
	host = "character",
	refHeight = 5,
	tags = { "cghow", "tutorial", "ice", "icicles", "frost", "slash", "line", "ahead", "blue", "shatter", "ground" },
	blend = "normal",
	palette = {},
	tintable = false,
	markers = { impact = 0, peak = 0.75 },
	pieces = pieces,
	light = { color = { 170, 220, 255 }, range = 14, keys = { { 0, 0 }, { 0.1, 3 }, { 0.8, 2 }, { 1.4, 0 } } },
	source = {
		from = "CGHOW, Create a Chilling Icicles Slash VFX in Unreal Engine 4 (youtube.com/watch?v=GgHRkQLa1KE), rebuilt 2026-11-14",
		art = "ChatGPT clip drawn for the library (cg_icicle_burst_flip); free Creator Store pack textures and the library's floor art (floor_frost, smoke_frost, needle_glow, spec_star)",
		licence = "ChatGPT output owned by the owner; Creator Store free assets (no scripts kept)",
	},
	notes = "Play at the caster's root CFrame on the swing: the icicles burst along the 10 studs ahead (-z), 0.07 s apart, the farthest last.",
}
