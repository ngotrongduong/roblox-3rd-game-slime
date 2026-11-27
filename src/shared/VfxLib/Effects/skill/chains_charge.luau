-- Chains Charge: the wind-up of skill.chains_judgement (skills wave 4, the owner's "Xiềng Xích Thần Phạt"). A loop of
-- gold chain (ChatGPT) spins before each of the caster's hands like a bracelet of light, a gold rune ring turns under
-- their feet, gold motes are drawn in and glints flash round the hands, a warm glow growing between them. It follows
-- its host and holds about 1.1 s: a game plays it on the cast and cancels it softly (VfxLib.cancel) as the chains are
-- thrown.
local GOLD = { { 0, { 255, 245, 200 } }, { 0.5, { 255, 210, 120 } }, { 1, { 230, 150, 50 } } }
local GLINT = { { 0, { 255, 255, 235 } }, { 1, { 255, 215, 130 } } }
-- (the hands held out to the sides, so the loops are seen past the body from a camera behind)
local RIGHT = { 2, 0.6, -0.4 }
local LEFT = { -2, 0.6, -0.4 }

local function bracelet(name, offset, turn)
	return {
		-- a loop of gold chain spinning before the hand
		name = name,
		texture = "chain_loop",
		color = GOLD,
		at = "body",
		offset = offset,
		upright = true,
		locked = true,
		count = 1,
		delay = 0.1,
		life = { 1.2, 1.2 },
		size = { { 0, 0 }, { 0.3, 2.2 }, { 1, 2.4 } },
		transparency = { { 0, 0.6 }, { 0.3, 0.05 }, { 1, 0 } },
		rotation = { 0, 0 },
		rotSpeed = { turn, turn },
		lightEmission = 1,
		brightness = 2,
		zOffset = 1,
	}
end

return {
	id = "skill.chains_charge",
	name = "Chains Charge",
	kind = "skill",
	tier = "mid",
	host = "character",
	refHeight = 5,
	tags = { "chain", "holy", "judgement", "bind", "charge", "power_up", "gold", "character" },
	blend = "additive",
	tintable = false,
	follow = true,
	markers = { full = 1.1, peak = 1 },
	pieces = {
		bracelet("right", RIGHT, 220),
		bracelet("left", LEFT, -220),
		{
			-- a gold rune ring turning under the feet
			name = "ring",
			texture = "rune_ring_ornate",
			color = GOLD,
			at = "ground",
			flat = true,
			count = 1,
			life = { 1.3, 1.3 },
			size = { { 0, 2 }, { 0.4, 5.5 }, { 1, 6 } },
			transparency = { { 0, 1 }, { 0.3, 0.3 }, { 1, 0.25 } },
			rotation = { 0, 0 },
			rotSpeed = { 60, 60 },
			lightEmission = 1,
			brightness = 1.6,
			zOffset = 0.3,
		},
		{
			-- a warm glow growing between the hands
			name = "glow",
			texture = "glow_soft",
			color = GOLD,
			at = "body",
			offset = { 0, 0.4, -1 },
			locked = true,
			count = 1,
			life = { 1.3, 1.3 },
			size = { { 0, 0.5 }, { 0.8, 3.2 }, { 1, 3.5 } },
			transparency = { { 0, 0.9 }, { 0.8, 0.35 }, { 1, 0.3 } },
			lightEmission = 1,
			brightness = 1.5,
		},
		{
			-- gold motes drawn in
			name = "motes",
			texture = "glow_dot",
			color = GLINT,
			at = "body",
			offset = { 0, 0.4, -1 },
			shape = "Sphere",
			shapeStyle = "Surface",
			shapeInOut = "Inward",
			radius = 3,
			life = { 0.4, 0.5 },
			size = { { 0, 0.1 }, { 0.5, 0.3 }, { 1, 0.1 } },
			transparency = { { 0, 0.4 }, { 0.3, 0 }, { 1, 0.1 } },
			speed = { 6, 7 },
			lightEmission = 1,
			brightness = 3,
			stream = { from = 0.2, to = 1.1, rate = { 12, 30 }, ease = "in" },
		},
		{
			-- glints flashing round the hands
			name = "glints",
			texture = "star_twinkle",
			color = GLINT,
			at = "body",
			offset = { 0, 0.6, -0.4 },
			box = { 4.6, 1, 0.6 },
			shape = "Box",
			life = { 0.2, 0.3 },
			size = { { 0, 0 }, { 0.4, 0.9 }, { 1, 0 } },
			transparency = { { 0, 0 }, { 1, 0.2 } },
			speed = { 0.05, 0.05 },
			rotation = { -45, 45 },
			lightEmission = 1,
			brightness = 3,
			secondary = true,
			stream = { from = 0.3, to = 1.1, rate = { 6, 16 } },
		},
	},
	light = { color = { 255, 210, 130 }, range = 12, keys = { { 0, 0 }, { 1, 2.4 }, { 1.4, 0 } } },
	source = {
		from = "the library (skills wave 4, 2026-11-08)",
		art = "ChatGPT picture drawn for the library (chain_loop); free Creator Store pack textures (no scripts: rune_ring_ornate, glow_soft, glow_dot, star_twinkle)",
		licence = "ChatGPT output owned by the owner; Creator Store free assets (no scripts kept)",
	},
	notes = "The caster's wind-up for skill.chains_judgement: play it on the cast, cancel it as the chains are thrown or on an interruption.",
}
