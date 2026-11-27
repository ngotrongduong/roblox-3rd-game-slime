-- Phoenix Strike: a ranged fire skill (the owner: "the firebird we made can be a ranged attack: it flies STRAIGHT
-- ahead with its fire tail and fire wings, explodes when it hits the target, and leaves a wall of fire along its
-- path"). The phoenix of flame (ChatGPT, seen from behind, wings up) is shot from the caster's hand (opts.from) in a
-- straight line to the target, big, flames streaming off its wings and a wide fire ribbon for its tail. Behind it a
-- WALL of fire rises along the whole path: tall flames left standing where it passed, burning for a second and a half
-- with embers drifting up off them. At the target (the flight's 0.7 s): a white-hot flash, the packs' fireball blooming to smoke (redrawn sharp),
-- a ring of fire and a ring of rays rolling out, flame tongues, a column of flames, a fountain of embers, smoke. One
-- tone: orange-gold with a white-hot core. Its wind-up is skill.phoenix_charge on the caster.
local FIRE = { { 0, { 255, 235, 170 } }, { 0.35, { 255, 150, 45 } }, { 1, { 210, 55, 20 } } }
local EMBER = { { 0, { 255, 245, 200 } }, { 0.5, { 255, 170, 60 } }, { 1, { 230, 80, 25 } } }
local CORE = { { 0, { 255, 250, 225 } }, { 1, { 255, 170, 70 } } }
local FLIGHT = 0.7

-- the explosion: the packs' fireball (explosion_real_flip) redrawn sharp from its own sheet, its 16 frames over four
-- 2 x 2 sheets played one after another (each STAGE seconds), one growing ball from 7 to 13 studs as before
local STAGE = 0.18
local function explosion()
	local out: { any } = {}
	for k = 1, 4 do
		local from, to = 7 + (k - 1) * 1.5, 7 + k * 1.5
		table.insert(out, {
			name = "burst" .. k,
			texture = "explosion_sharp_" .. k,
			color = { { 255, 255, 255 } },
			at = "body",
			count = 1,
			delay = (k - 1) * STAGE,
			life = { STAGE, STAGE },
			size = { { 0, from }, { 1, to } },
			transparency = if k < 4 then { { 0, 0 }, { 1, 0 } } else { { 0, 0.1 }, { 1, 0.6 } },
			flipbook = { layout = "Grid2x2", mode = "OneShot" },
			lightEmission = 0.35,
			brightness = 1.3,
			zOffset = 1,
		})
	end
	return out
end

local effect = {
	id = "skill.phoenix_strike",
	name = "Phoenix Strike",
	kind = "skill",
	tier = "heavy",
	host = "character",
	refHeight = 5,
	tags = { "fire", "phoenix", "projectile", "ranged", "line", "wall", "skill", "orange", "gold" },
	blend = "additive",
	tintable = false,
	markers = { peak = FLIGHT + 0.12 },
	projectile = {
		-- (VelocityParallel lays the picture's WIDTH along the flight: turned a quarter, the bird's head leads, from
		-- behind, the side and above; the owner saw it fly sideways)
		texture = "skill_firebird",
		rotation = { -90, -90 },
		color = { { 255, 255, 255 } },
		size = { { 0, 3.5 }, { 0.1, 6.5 }, { 1, 7 } },
		transparency = { { 0, 0.4 }, { 0.08, 0 }, { 1, 0 } },
		lightEmission = 1,
		brightness = 1.6,
		zOffset = 2,
		seconds = FLIGHT,
		arc = 0,
		riders = {
			{
				-- the fire wings: flames streaming off the bird, left curling in the air behind it
				name = "wings",
				texture = "fire_beautiful_flip",
				color = { { 255, 255, 255 } },
				orientation = "FacingCameraWorldUp",
				life = { 0.35, 0.5 },
				size = { { 0, 3.2 }, { 0.4, 2.6 }, { 1, 0.8 } },
				transparency = { { 0, 0.1 }, { 0.7, 0.35 }, { 1, 1 } },
				speed = { 1.5, 4 },
				spread = { 180, 180 },
				drag = 3,
				accel = { 0, 3, 0 },
				rotation = { -20, 20 },
				flipbook = { layout = "Grid8x8", mode = "OneShot" },
				lightEmission = 0.5,
				brightness = 1.6,
				stream = { from = 0, to = FLIGHT, rate = { 70, 70 } },
			},
			{
				-- the wall of fire: tall flames left standing along the path, burning a while (born at the bird's height,
				-- tall enough to stand on the ground)
				name = "wall",
				texture = "flame_beautiful_flip",
				color = { { 255, 255, 255 } },
				orientation = "FacingCameraWorldUp",
				life = { 1.3, 1.8 },
				size = { { 0, 1.5 }, { 0.12, 6 }, { 0.75, 5.5 }, { 1, 2 } },
				transparency = { { 0, 0.5 }, { 0.12, 0.1 }, { 0.75, 0.3 }, { 1, 1 } },
				-- (a little sideways drift so the wall has some thickness even seen down its length)
				speed = { 0.6, 1.8 },
				spread = { 180, 180 },
				drag = 2,
				accel = { 0, 0.6, 0 },
				rotation = { -8, 8 },
				flipbook = { layout = "Grid8x8", mode = "Loop" },
				lightEmission = 0.5,
				brightness = 1.7,
				zOffset = -1,
				stream = { from = 0.06, to = FLIGHT, rate = { 45, 45 } },
			},
			{
				-- embers drifting up off the wall
				name = "embers",
				texture = "fire_specks",
				color = EMBER,
				orientation = "VelocityParallel",
				life = { 0.9, 1.5 },
				size = { { 0, 0.4 }, { 1, 0 } },
				transparency = { { 0, 0 }, { 1, 0.3 } },
				speed = { 2, 5 },
				spread = { 60, 60 },
				direction = "Top",
				drag = 1,
				accel = { 0, 4, 0 },
				squash = { { 0, -1 }, { 1, -0.6 } },
				lightEmission = 1,
				brightness = 4,
				secondary = true,
				stream = { from = 0, to = FLIGHT, rate = { 50, 50 } },
			},
		},
		-- (its tail: a wide ribbon of fire)
		trail = {
			texture = "streak_mist",
			colors = { { 255, 230, 150 }, { 255, 100, 30 } },
			width = 2.6,
			life = 0.35,
			glow = 2,
		},
	},
	pieces = {
		{
			-- the hit: a white-hot flash ...
			name = "flare",
			texture = "burst_star_c",
			color = CORE,
			at = "body",
			count = 1,
			life = { 0.2, 0.2 },
			size = { { 0, 3 }, { 1, 7 } },
			transparency = { { 0, 0 }, { 0.5, 0.3 }, { 1, 1 } },
			rotation = { -180, 180 },
			lightEmission = 1,
			brightness = 1.5,
			zOffset = 2,
		},
		{
			-- ... a ring of fire rolling out over the ground
			name = "blast",
			texture = "ring_fat_sharp",
			color = { { 0, { 255, 220, 140 } }, { 1, { 255, 100, 30 } } },
			at = "ground",
			flat = true,
			count = 1,
			life = { 0.55, 0.55 },
			size = { { 0, 2 }, { 1, 15 } },
			transparency = { { 0, 0 }, { 0.6, 0.35 }, { 1, 1 } },
			flipbook = { layout = "Grid4x4", mode = "OneShot" },
			lightEmission = 1,
			brightness = 2.2,
		},
		{
			-- ... a ring of rays racing ahead of it
			name = "ring",
			texture = "ring_rays",
			color = CORE,
			at = "ground",
			flat = true,
			count = 1,
			life = { 0.5, 0.5 },
			size = { { 0, 3 }, { 1, 20 } },
			transparency = { { 0, 0.05 }, { 0.6, 0.5 }, { 1, 1 } },
			lightEmission = 1,
			brightness = 2.2,
		},
		{
			-- flame tongues thrown outward along the ground
			name = "tongues",
			texture = "fire_tongues",
			color = FIRE,
			at = "feet",
			count = 20,
			life = { 0.45, 0.6 },
			size = { { 0, 0.8 }, { 0.3, 3.2 }, { 1, 0.8 } },
			transparency = { { 0, 0 }, { 0.7, 0.2 }, { 1, 1 } },
			speed = { 14, 22 },
			spread = { 0, 360 },
			direction = "Front",
			drag = 3,
			rotation = { -360, 360 },
			flipbook = { layout = "Grid4x4", mode = "OneShot", random = true },
			lightEmission = 0.5,
			brightness = 2.5,
		},
		{
			-- a column of licking flames rising where it hit
			name = "column",
			texture = "flame_beautiful_flip",
			color = { { 255, 255, 255 } },
			at = "feet",
			box = { 0.5, 0, 0.5 },
			orientation = "FacingCameraWorldUp",
			direction = "Top",
			count = 10,
			life = { 0.5, 0.7 },
			size = { { 0, 3 }, { 0.4, 4.8 }, { 1, 2 } },
			transparency = { { 0, 0.1 }, { 0.7, 0.35 }, { 1, 1 } },
			speed = { 8, 14 },
			spread = { 12, 12 },
			drag = 2,
			rotation = { -12, 12 },
			flipbook = { layout = "Grid8x8", mode = "OneShot" },
			lightEmission = 0.5,
			brightness = 1.8,
		},
		{
			-- a fountain of embers: up, then falling
			name = "fountain",
			texture = "fire_specks",
			color = EMBER,
			at = "body",
			orientation = "VelocityParallel",
			count = 40,
			life = { 0.6, 1.1 },
			size = { { 0, 0.55 }, { 1, 0 } },
			transparency = { { 0, 0 }, { 1, 0.3 } },
			speed = { 14, 26 },
			spread = { 45, 45 },
			direction = "Top",
			drag = 2,
			accel = { 0, -18, 0 },
			squash = { { 0, -1 }, { 1, -0.5 } },
			lightEmission = 1,
			brightness = 4,
		},
	},
	light = { color = { 255, 160, 70 }, range = 22, keys = { { 0, 0 }, { 0.03, 7 }, { 0.7, 2 }, { 1.5, 0 } } },
	source = {
		from = "the library (the owner's ranged phoenix, 2026-11-08)",
		art = "ChatGPT pictures drawn for the library (skill_firebird; explosion_sharp_1-4, the packs' explosion_real_flip redrawn sharp from its own sheet; ring_fat_sharp, the packs' ring_fat_flip redrawn); free Creator Store pack textures (no scripts: fire_beautiful_flip, flame_beautiful_flip, ring_rays, fire_tongues, fire_specks)",
		licence = "ChatGPT output owned by the owner; Creator Store free assets (no scripts kept)",
	},
	notes = "Play at the target with opts.from = the caster's hand: the bird flies straight there (0.7 s, markers.impact) and the wall of fire burns along the line for about 1.5 s more (a game may deal burn damage on that line). skill.phoenix_charge on the caster is its wind-up.",
}
-- (after the flash)
for k, piece in explosion() do
	table.insert(effect.pieces, 1 + k, piece)
end
return effect
