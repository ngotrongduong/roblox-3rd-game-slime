-- Chains of Judgement: the target is bound by heaven's chains and judged (skills wave 4, the owner's "Xiềng Xích Thần
-- Phạt"). Four gold rune portals open in the air round the target, each turned to it; out of each a chain of gold
-- shoots, point first, sagging as it comes, then is drawn tight with a snap. Loops of chain (ChatGPT) close round the
-- body, a seal of judgement (ChatGPT: a ring of chains round a sword and a scale) locks under the target as a gloom
-- rises, glints run over the bound body, then judgement falls: a starburst, gold shards and sparks fly out, and the
-- chains flare and fade. Its wind-up is skill.chains_charge on the caster.
local GOLD = { { 0, { 255, 245, 200 } }, { 0.5, { 255, 210, 120 } }, { 1, { 230, 150, 50 } } }
local GLINT = { { 0, { 255, 255, 235 } }, { 1, { 255, 215, 130 } } }
local OPEN = 0.25
-- (the chains come out one after another, are drawn tight together, judgement falls at JUDGE, all is gone by END)
local EMERGE = 0.3
local BIND = OPEN + 0.15 + EMERGE + 0.12
local JUDGE = 1.6
local END = 2.3
-- (the portals in the frame on the target's ground, -z away from the caster: two at the sides a little toward the
-- caster, two behind, all over head height so the target stays in sight)
local PORTALS = {
	{ 3.8, 4.4, 1.2 },
	{ -3.8, 4.4, 1.2 },
	{ 3, 3.6, -3.2 },
	{ -3, 3.6, -3.2 },
}
-- (where each chain takes hold of the body, the target's middle at about 2.5 over its feet)
local HOLDS = {
	{ 0.35, 3, 0.2 },
	{ -0.35, 3, 0.2 },
	{ 0.3, 2.2, -0.2 },
	{ -0.3, 2.2, -0.2 },
}

local function portal(index)
	return {
		-- a gold rune portal opening in the air, turned to the target
		name = `portal{index}`,
		texture = "rune_ring_ornate",
		color = GOLD,
		along = 1,
		offset = PORTALS[index],
		upright = "in",
		locked = true,
		count = 1,
		delay = (index - 1) * 0.05,
		life = { END - (index - 1) * 0.05, END - (index - 1) * 0.05 },
		size = { { 0, 0 }, { 0.1, 3.8 }, { 0.85, 3.5 }, { 1, 0 } },
		transparency = { { 0, 0.4 }, { 0.1, 0 }, { 0.85, 0.1 }, { 1, 1 } },
		rotation = { 0, 0 },
		rotSpeed = { 120, 120 },
		lightEmission = 1,
		brightness = 3,
	}
end

local function chain(index)
	local delay = OPEN + (index - 1) * 0.05
	return {
		-- a gold chain shooting out of the portal, sagging, then drawn tight with a snap
		name = `chain{index}`,
		texture = "chain",
		colors = { { 255, 240, 190 } },
		along = 1,
		from = PORTALS[index],
		to = HOLDS[index],
		bulge = { 0, -1.1, 0 },
		width = { 2.1, 2.1 },
		face = true,
		length = 2.4,
		delay = delay,
		life = END - delay,
		emerge = EMERGE,
		taut = { at = BIND - delay, seconds = 0.2 },
		transparency = { { 0, 0 }, { 0.75, 0 }, { 0.82, 0 }, { 1, 1 } },
		grow = { { 0, 1 }, { 0.72, 1 }, { 0.78, 1.6 }, { 1, 1 } },
		glow = 3,
	}
end

return {
	id = "skill.chains_judgement",
	name = "Chains of Judgement",
	kind = "skill",
	tier = "heavy",
	host = "character",
	refHeight = 5,
	tags = { "chain", "holy", "judgement", "bind", "stun", "skill", "gold", "ultimate" },
	blend = "additive",
	tintable = false,
	markers = { open = 0, bind = BIND + 0.2, impact = JUDGE, peak = BIND + 0.3 },
	beams = { chain(1), chain(2), chain(3), chain(4) },
	pieces = {
		portal(1),
		portal(2),
		portal(3),
		portal(4),
		{
			-- loops of chain closing round the bound body
			name = "wraps",
			texture = "chain_loop",
			color = GOLD,
			at = "body",
			box = { 0, 1.6, 0 },
			shape = "Box",
			flat = true,
			count = 3,
			delay = BIND,
			life = { JUDGE - BIND + 0.3, JUDGE - BIND + 0.3 },
			size = { { 0, 4.5 }, { 0.2, 2.4 }, { 0.75, 2.3 }, { 1, 3.5 } },
			transparency = { { 0, 0.6 }, { 0.2, 0 }, { 0.75, 0 }, { 1, 1 } },
			rotation = { -180, 180 },
			rotSpeed = { -60, 60 },
			lightEmission = 1,
			brightness = 1.8,
			zOffset = 1,
		},
		{
			-- the seal of judgement locking under the target
			name = "seal",
			texture = "floor_judgement",
			color = GOLD,
			at = "ground",
			flat = true,
			count = 1,
			delay = BIND - 0.2,
			life = { END - BIND + 0.2, END - BIND + 0.2 },
			size = { { 0, 12 }, { 0.15, 7.5 }, { 0.85, 7.5 }, { 1, 8.5 } },
			transparency = { { 0, 1 }, { 0.15, 0.35 }, { 0.85, 0.4 }, { 1, 1 } },
			rotation = { 0, 0 },
			rotSpeed = { -30, -30 },
			lightEmission = 1,
			brightness = 1,
			zOffset = 0.3,
		},
		{
			-- a gloom rising round the bound target
			name = "gloom",
			texture = "smoke_cloud_soft",
			color = { { 0, { 70, 45, 20 } }, { 1, { 25, 15, 10 } } },
			at = "ground",
			radius = 2.5,
			shape = "Disc",
			direction = "Top",
			life = { 0.8, 1.1 },
			size = { { 0, 2 }, { 1, 4 } },
			transparency = { { 0, 0.6 }, { 1, 1 } },
			speed = { 0.5, 1.5 },
			rotation = { -180, 180 },
			rotSpeed = { -30, 30 },
			lightEmission = 0,
			zOffset = -1,
			secondary = true,
			stream = { from = BIND - 0.1, to = JUDGE, rate = { 8, 8 } },
		},
		{
			-- glints running over the bound body
			name = "glints",
			texture = "star_twinkle",
			color = GLINT,
			at = "body",
			box = { 1.6, 3.4, 1.2 },
			shape = "Box",
			life = { 0.2, 0.3 },
			size = { { 0, 0 }, { 0.4, 1 }, { 1, 0 } },
			transparency = { { 0, 0 }, { 1, 0.2 } },
			speed = { 0.05, 0.05 },
			rotation = { -45, 45 },
			lightEmission = 1,
			brightness = 3,
			stream = { from = BIND, to = JUDGE + 0.1, rate = { 10, 16 } },
		},
		{
			-- judgement falls: a starburst on the body ...
			name = "flare",
			texture = "burst_star_c",
			color = GLINT,
			at = "body",
			count = 1,
			delay = JUDGE,
			life = { 0.3, 0.3 },
			size = { { 0, 3 }, { 0.3, 8 }, { 1, 9 } },
			transparency = { { 0, 0 }, { 0.4, 0.3 }, { 1, 1 } },
			rotation = { -20, 20 },
			lightEmission = 1,
			brightness = 1.6,
			zOffset = 1.5,
		},
		{
			-- ... gold shards flying out ...
			name = "shards",
			texture = "shards_glow",
			color = GOLD,
			at = "body",
			count = 16,
			delay = JUDGE,
			life = { 0.5, 0.7 },
			size = { { 0, 0.9 }, { 1, 0.3 } },
			transparency = { { 0, 0 }, { 0.7, 0.2 }, { 1, 1 } },
			speed = { 14, 22 },
			spread = { 180, 180 },
			drag = 4,
			rotation = { -180, 180 },
			rotSpeed = { -300, 300 },
			lightEmission = 1,
			brightness = 2.2,
		},
		{
			-- ... and sparks
			name = "sparks",
			texture = "fire_specks",
			color = GLINT,
			at = "body",
			count = 26,
			delay = JUDGE,
			orientation = "VelocityParallel",
			life = { 0.35, 0.55 },
			size = { { 0, 0.4 }, { 1, 0.1 } },
			transparency = { { 0, 0 }, { 1, 0.3 } },
			speed = { 18, 28 },
			spread = { 180, 180 },
			drag = 5,
			squash = { { 0, -1 }, { 1, -1 } },
			lightEmission = 1,
			brightness = 3,
		},
	},
	light = {
		color = { 255, 205, 120 },
		range = 20,
		keys = { { 0, 0 }, { OPEN, 2 }, { BIND, 2.5 }, { JUDGE, 3 }, { JUDGE + 0.05, 6 }, { END, 0 } },
	},
	source = {
		from = "the library (skills wave 4, 2026-11-08)",
		art = "ChatGPT pictures drawn for the library (chain_loop, floor_judgement); free Creator Store pack textures (no scripts: chain, rune_ring_ornate, smoke_cloud_soft, star_twinkle, burst_star_c, shards_glow, fire_specks)",
		licence = "ChatGPT output owned by the owner; Creator Store free assets (no scripts kept)",
	},
	notes = "Play at the target with opts.from = where the caster stands (the portals are placed round the target turned from the caster). The chains hold from about 0.9 s (markers.bind) and judgement falls at 1.6 s (markers.impact): a stun lasts between them. skill.chains_charge on the caster is its wind-up.",
}
