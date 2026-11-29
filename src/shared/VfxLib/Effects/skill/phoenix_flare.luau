-- Phoenix Flare: the fire skill of wave 1 (docs/vfx/plans/2026-11-08-skills-wave-1.md). A phoenix of flame (ChatGPT,
-- seen from behind, wings up) is thrown from the caster's hand (opts.from) and FLIES to the target on an arc, shedding
-- the packs' "beautiful fire" and embers, a fire ribbon behind it. Where it lands (markers.peak, the flight's 0.55 s):
-- a white-hot flash and the packs' fireball blooming to smoke (redrawn sharp), a flower of flame opening flat on
-- the ground, flame tongues thrown outward, a column of licking flames, a fountain of embers, a ring of fire rolling
-- out, the fireball's last frames its smoke (the pictures chosen from ASSETS.md). One tone: orange-gold with a white-hot
-- core. Its wind-up is skill.phoenix_charge on the caster, cancelled softly at the throw.
local FIRE = { { 0, { 255, 235, 170 } }, { 0.35, { 255, 150, 45 } }, { 1, { 210, 55, 20 } } }
local EMBER = { { 0, { 255, 245, 200 } }, { 0.5, { 255, 170, 60 } }, { 1, { 230, 80, 25 } } }
local CORE = { { 0, { 255, 250, 225 } }, { 1, { 255, 170, 70 } } }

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
	id = "skill.phoenix_flare",
	name = "Phoenix Flare",
	kind = "skill",
	tier = "heavy",
	host = "character",
	refHeight = 5,
	tags = { "fire", "phoenix", "projectile", "ranged", "skill", "orange", "gold" },
	blend = "additive",
	tintable = false,
	markers = { peak = 0.8 },
	projectile = {
		-- (VelocityParallel lays the picture's WIDTH along the flight: turned a quarter, the bird's head leads, from
		-- behind, the side and above; the owner saw it fly sideways)
		texture = "skill_firebird",
		rotation = { -90, -90 },
		color = { { 255, 255, 255 } },
		size = { { 0, 3 }, { 0.15, 5 }, { 1, 5.2 } },
		transparency = { { 0, 0.4 }, { 0.12, 0 }, { 1, 0 } },
		lightEmission = 1,
		brightness = 1.6,
		zOffset = 1,
		seconds = 0.55,
		arc = 2.5,
		riders = {
			{
				-- the throw: a flash of fire at the hand
				name = "launch",
				texture = "fire_burst",
				color = CORE,
				count = 2,
				life = { 0.25, 0.3 },
				size = { { 0, 1.5 }, { 1, 3 } },
				transparency = { { 0, 0 }, { 0.6, 0.2 }, { 1, 1 } },
				speed = { 0.5, 1 },
				spread = { 180, 180 },
				rotation = { -180, 180 },
				flipbook = { layout = "Grid4x4", mode = "OneShot" },
				lightEmission = 0.6,
				brightness = 3,
			},
			{
				-- flames shed behind the bird: left in the air as it flies on, curling up a little (the packs' "beautiful
				-- fire", in its own colours)
				name = "shed",
				texture = "fire_beautiful_flip",
				color = { { 255, 255, 255 } },
				orientation = "FacingCameraWorldUp",
				life = { 0.35, 0.5 },
				size = { { 0, 2.6 }, { 0.4, 2.2 }, { 1, 0.8 } },
				transparency = { { 0, 0.15 }, { 0.7, 0.35 }, { 1, 1 } },
				speed = { 0.5, 2 },
				spread = { 180, 180 },
				drag = 3,
				accel = { 0, 3, 0 },
				rotation = { -20, 20 },
				flipbook = { layout = "Grid8x8", mode = "OneShot" },
				-- (half added: fully added, flames burn white on a bright sky, lesson 60)
				lightEmission = 0.5,
				brightness = 1.6,
				stream = { from = 0, to = 0.55, rate = { 60, 60 } },
			},
			{
				-- embers thrown off the wings, stretched along their flight
				name = "embers",
				texture = "fire_specks",
				color = EMBER,
				orientation = "VelocityParallel",
				life = { 0.35, 0.65 },
				size = { { 0, 0.4 }, { 1, 0 } },
				transparency = { { 0, 0 }, { 1, 0.3 } },
				speed = { 3, 8 },
				spread = { 180, 180 },
				drag = 2.5,
				accel = { 0, 2, 0 },
				squash = { { 0, -1 }, { 1, -0.6 } },
				lightEmission = 1,
				brightness = 4,
				secondary = true,
				stream = { from = 0, to = 0.55, rate = { 45, 45 } },
			},
		},
		trail = {
			texture = "streak_mist",
			colors = { { 255, 225, 140 }, { 255, 110, 30 } },
			width = 1.8,
			life = 0.28,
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
			size = { { 0, 3 }, { 1, 6 } },
			transparency = { { 0, 0 }, { 0.5, 0.3 }, { 1, 1 } },
			rotation = { -180, 180 },
			lightEmission = 1,
			brightness = 1.5,
			zOffset = 2,
		},
		{
			-- the flower of flame opening flat round the target's feet, turning a little as it fades
			name = "flower",
			texture = "fire_flower",
			color = { { 255, 255, 255 } },
			at = "ground",
			flat = true,
			count = 1,
			life = { 1, 1 },
			size = { { 0, 1 }, { 0.22, 13 }, { 1, 14.5 } },
			transparency = { { 0, 0.3 }, { 0.15, 0 }, { 0.55, 0.25 }, { 1, 1 } },
			rotation = { -180, 180 },
			rotSpeed = { 50, 70 },
			lightEmission = 1,
			brightness = 1.3,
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
			-- a column of fire rising out of the flower (the beautiful fire's licking flames)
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
			count = 44,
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
		{
			-- a ring of fire rolling out over the ground (the blast's front)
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
	},
	light = { color = { 255, 160, 70 }, range = 22, keys = { { 0, 0 }, { 0.03, 7 }, { 0.7, 2 }, { 1.5, 0 } } },
	source = {
		from = "the library (skills wave 1, 2026-11-08)",
		art = "ChatGPT pictures drawn for the library (skill_firebird, fire_flower; explosion_sharp_1-4, the packs' explosion_real_flip redrawn sharp from its own sheet; ring_fat_sharp, the packs' ring_fat_flip redrawn); free Creator Store pack textures (no scripts: fire_beautiful_flip, flame_beautiful_flip)",
		licence = "ChatGPT output owned by the owner; Creator Store free assets (no scripts kept)",
	},
	notes = "Play at the target with opts.from = the caster's hand; skill.phoenix_charge on the caster is its wind-up.",
}
-- (after the flash)
for k, piece in explosion() do
	table.insert(effect.pieces, 1 + k, piece)
end
return effect
