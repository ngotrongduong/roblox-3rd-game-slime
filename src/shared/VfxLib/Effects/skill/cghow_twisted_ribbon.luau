-- CGHOW Twisted Ribbon: CGHOW's "Twisted Ribbon" (UE4.27 Niagara, RvTQup0Jxf4) rebuilt (2026-11-16,
-- docs/vfx/references/cghow/58-twisted-ribbon.md). A glowing yellow sphere swells at the caster's hand; out of it a
-- ribbon of magenta light shoots to the target, twisting about its own line, fat in the middle and thin at both ends,
-- straight; the twists roll along it toward the target while it holds; a hot yellow core runs inside it, a dark
-- copy lies under it so it reads on a bright sky, and a second yellow sphere glows where it ends. His ribbon is a Niagara
-- ribbon twisted by its execution index, eroded by panned noise; here each layer is two Beams on the path from the
-- caster to the target, the hand to the middle widening and the middle to the target narrowing (a Beam's width runs
-- straight from end to end), wearing a ChatGPT strip of a ribbon twisting over itself (cg_twist_ribbon), flowing.
-- Played at the target with opts.from = the hand.
local FIRE = 0.35 -- (the hand's sphere swells, then the ribbon shoots out)
-- (both halves come out along their own lines at once: a half born 0.12 s after the other flowed its picture out of
-- step and cut a twist at the join, the flow being counted from each beam's own start)
local OUT = 0.16
local ARRIVE = FIRE + OUT
local END = 1.75 -- (it narrows to a thread and is gone)
-- (heights over the ground of the path, studs at refHeight: the hand, the target's middle, the middle on the straight
-- line between them: bowed up 0.5, the two camera-facing halves met at an angle and cut a fat twist at the join)
local HAND = 3
local AIM = 2.5
local MID = (HAND + AIM) / 2
local GOLD = { { 0, { 255, 250, 215 } }, { 1, { 255, 195, 80 } } }

-- keys over a beam's own life from moments of the cast, so both halves narrow and fade together
local function over(delay, life, moments)
	local keys = {}
	for index, moment in moments do
		keys[index] = { (moment[1] - delay) / life, moment[2] }
	end
	keys[1][1] = 0
	keys[#keys][1] = 1
	return keys
end

-- one layer: the hand to the middle (its width growing from `ends` to `middle`, its colour from `edge` to `heart`),
-- then the middle to the target, mirrored. Each half wears the picture stretched once over it: the strip's two half
-- turns are pinched at both ends, so the halves join at a pinch whatever the distance (a `length` would leave a seam
-- at the widest point, its twist cut part way).
local beams = {}
local function layer(name, texture, edge, heart, ends, middle, glow, zOffset, speed)
	for side = 1, 2 do
		local out = side == 1
		local delay = FIRE
		local life = END - delay
		local fromY = if out then HAND else MID
		local toY = if out then MID else AIM
		table.insert(beams, {
			name = name .. (if out then "_out" else "_in"),
			texture = texture,
			colors = if out then { edge, heart } else { heart, edge },
			along = if out then { 0, 0.5 } else { 0.5, 1 },
			from = { 0, fromY, 0 },
			to = { 0, toY, 0 },
			width = if out then { ends, middle } else { middle, ends },
			delay = delay,
			life = life,
			emerge = OUT,
			-- (the width ramps in over a tenth of a second, swells a little while it holds, then thins to a thread)
			grow = over(delay, life, {
				{ delay, 0.35 },
				{ delay + 0.1, 1 },
				{ END - 0.75, 1.1 },
				{ END - 0.22, 1 },
				{ END - 0.06, 0.15 },
				{ END, 0 },
			}),
			transparency = over(delay, life, { { delay, 0 }, { END - 0.1, 0 }, { END, 1 } }),
			-- (a positive TextureSpeed slides the picture toward `from`, lessons 294 and 354: toward the target is
			-- negative; in pictures a second, one picture a half)
			speed = speed,
			face = true,
			glow = glow,
			zOffset = zOffset,
		})
	end
end
-- the dark copy under it, wider, drawn normal: the ribbon reads on a bright sky (his black ribbon, lesson 308)
layer("shadow_ray", "cg_smoke_ribbon", { 16, 6, 22 }, { 24, 8, 32 }, 0.45, 3, 0, -0.6, -1.2)
-- the twisted ribbon of magenta light, violet at its thin ends, hot magenta at its fat middle
layer("ribbon", "cg_twist_ribbon", { 175, 70, 255 }, { 255, 65, 200 }, 0.2, 2.2, 1.8, 0.4, -1.2)
-- the hot yellow core inside it
layer("core", "band_white", { 255, 215, 110 }, { 255, 250, 215 }, 0.05, 0.3, 2.2, 1, nil)

local function sphere(name, along, height, delay, life)
	return {
		-- a glowing yellow sphere at one end ...
		name = name,
		texture = "glow_soft",
		color = GOLD,
		along = along,
		offset = { 0, height, 0 },
		count = 1,
		delay = delay,
		life = { life, life },
		size = { { 0, 0.3 }, { 0.15, 2.2 }, { 0.85, 1.9 }, { 1, 0 } },
		transparency = { { 0, 0.5 }, { 0.15, 0.05 }, { 0.85, 0.15 }, { 1, 1 } },
		lightEmission = 1,
		brightness = 2.5,
		zOffset = 1.2,
	}
end

local function star(name, along, height, delay, life, turn)
	return {
		-- ... a small star of light turning on it
		name = name,
		texture = "star_flare_big",
		color = GOLD,
		along = along,
		offset = { 0, height, 0 },
		count = 1,
		delay = delay,
		life = { life, life },
		size = { { 0, 0.6 }, { 0.1, 2.2 }, { 0.85, 1.6 }, { 1, 0 } },
		transparency = { { 0, 0.2 }, { 0.1, 0 }, { 0.85, 0.15 }, { 1, 1 } },
		rotation = { -180, 180 },
		rotSpeed = { turn, turn },
		lightEmission = 1,
		brightness = 2,
		zOffset = 1.6,
	}
end

return {
	id = "skill.cghow_twisted_ribbon",
	name = "Twisted Ribbon",
	kind = "skill",
	tier = "heavy",
	host = "character",
	refHeight = 5,
	tags = {
		"cghow",
		"tutorial",
		"twisted",
		"ribbon",
		"beam",
		"ray",
		"ranged",
		"skill",
		"magic",
		"magenta",
		"yellow",
	},
	blend = "additive",
	palette = {},
	tintable = false,
	markers = { fire = FIRE, impact = ARRIVE, peak = ARRIVE + 0.35, ending = END },
	pieces = {
		-- (the hand's sphere swells from the cast; the target's lights as the ribbon reaches it)
		sphere("hand_orb", 0, HAND, 0, END + 0.15),
		star("hand_star", 0, HAND, FIRE - 0.05, END - FIRE + 0.2, 70),
		sphere("target_orb", 1, AIM, ARRIVE - 0.03, END - ARRIVE + 0.18),
		star("target_star", 1, AIM, ARRIVE - 0.03, END - ARRIVE + 0.18, -70),
		{
			-- a flash where the ribbon first reaches the target
			name = "arrive",
			texture = "flare_burst",
			color = { { 0, { 255, 245, 210 } }, { 1, { 255, 90, 210 } } },
			along = 1,
			offset = { 0, AIM, 0 },
			count = 1,
			delay = ARRIVE,
			life = { 0.3, 0.3 },
			size = { { 0, 1.5 }, { 1, 5.5 } },
			transparency = { { 0, 0 }, { 1, 1 } },
			rotation = { -180, 180 },
			lightEmission = 1,
			brightness = 3,
			zOffset = 2,
		},
	},
	beams = beams,
	light = {
		color = { 255, 120, 225 },
		range = 18,
		keys = { { 0, 0 }, { ARRIVE, 0.4 }, { ARRIVE + 0.05, 2.8 }, { END - 0.2, 2.2 }, { END + 0.3, 0 } },
	},
	source = {
		from = "CGHOW, Twisted Ribbon, UE4.27 Niagara (youtube.com/watch?v=RvTQup0Jxf4), rebuilt 2026-11-16",
		art = "ChatGPT pictures drawn for the library (cg_twist_ribbon, cg_smoke_ribbon); free Creator Store pack textures (band_white, glow_soft, star_flare_big, flare_burst)",
		licence = "ChatGPT output owned by the owner; Creator Store free assets (no scripts kept)",
	},
	notes = "Play at the target with opts.from = the caster's hand: the hand's sphere swells for markers.fire seconds, the ribbon reaches the target at markers.impact and holds to markers.ending (a game may deal damage a few times a second in between). The ribbon lies on the path from the caster to the target, 3 studs over the target's ground at the hand and 2.5 at the target, so it fits any distance. skill.arcane_charge on the caster suits it as a wind-up.",
}
