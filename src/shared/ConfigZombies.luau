--!strict
-- Config.Zombies, in a file of its own: Studio refuses a script of 200000 characters or more, so Config's
-- biggest blocks live apart. Config.luau requires this file; the game reads it as Config.Zombies.

return {
	-- Teams a farm can ever have (docs/MONETIZATION.md §2): the village opens the first #TeamOpensAt of them, each Extra Team
	-- pass adds one on top (shared/Boosts.extraTeams), never above this.
	Teams = 6,
	-- The strongest slimes of this many teams (of TeamSize) set the zombies' level, so a team pass never changes the world.
	LevelTeams = 4,
	TeamSize = 4,
	-- A village never dies out: its last slimes come back by themselves when their time runs out.
	MinSlimes = 2,
	-- Food to revive: ceil(1 + level / this) items. The original's level / 5 barely rose (13 items at level 60); the owner
	-- (2026-11-27): a higher-level slime costs clearly more food to bring back. 3 at level 4, 11 at 20, 31 at 60.
	ReviveLevelsPerFood = 2,
	-- A beaten pack comes back RespawnSeconds later as a new roll of monsters at the same level.
	RespawnSeconds = 30,
	-- The packs of the whole server (src/server/ZombieFights.luau) look at their respawns this often, and each player's
	-- level (published as PlayerLevel, which colours the pack markers) is worked out this often.
	CampTickSeconds = 1,
	PlayerLevelSeconds = 2,
	-- How often the teams and the slimes' health shares are published to the clients.
	PublishSeconds = 0.25,
	-- The ground under a marching team (the march is published flat) is found by a ray from GroundProbeUp above the Vale's
	-- ground height down GroundProbeDown more: the big world's land stands up to a few hundred studs over the Vale.
	GroundProbeUp = 700,
	GroundProbeDown = 200,
	-- A pack's spot is found once, when the packs are made, by a ray straight down from this high over the plan point
	-- and this long (the world's ground is hills up to a few hundred studs over the plan's zero).
	PackProbeTop = 2000,
	PackProbeLength = 4000,
	-- A fight runs in steps of this many seconds (at most MaxStepsPerFrame in one frame), and is called a draw after
	-- FightMaxSeconds.
	FightStepSeconds = 0.1,
	MaxStepsPerFrame = 5,
	FightMaxSeconds = 300,
	-- The player must stand this close to a group to order an attack on it, to the team banner inside the village gate to
	-- set a team's line-up (the owner, 2026-11-03: both worked from very far), and to the Market to sell a slime.
	SendRangeStuds = 16,
	GateRangeStuds = 10,
	-- The team banner (the waving flag, Config.Flag): MusterAcross studs to the side of the gate's middle and MusterIn
	-- studs into the village, MusterHeight tall (Layout.plotMuster), its cloth flying away from the path.
	MusterAcross = 8,
	MusterIn = 10,
	MusterHeight = 10,
	-- Team n can be set and sent from village level TeamOpensAt[n] (the owner, 2026-11-03: more teams as the village
	-- grows, 4 at most); team 5 and 6 come from the Extra Team passes only.
	TeamOpensAt = { 1, 10, 20, 30 },
	-- The longest pack id a saved team may name as its target (ids look like "p12x9", WorldPacks.cells).
	TargetIdMaxLength = 16,
	ShopRangeStuds = 40,
	-- Most slimes one "SellMany" request may name (the shop ticks several slimes and sells them with one press; the server
	-- refuses a longer list outright, so one request cannot be made to loop over a huge table).
	SellManyMax = 12,
	-- A team marches from its muster spot (WorldPacks.musterSpot) to a spot MarchStandOffStuds short of its pack (towards
	-- the village), in MarchGait, and back the same way; the slowest member sets the pace.
	MarchStandOffStuds = 11,
	MarchGait = "walk",
	-- A camp fight is fought by places, as the Slime Dungeon's (the owner, 2026-11-13): nobody hops farther than this from
	-- the group's position.
	FieldRadius = 30,
	-- A team that won stays on the field this long to cheer before it marches home.
	CheerSeconds = 2.2,
	-- A wound heals this share of a slime's health a minute while it is home (2: a full heal in 30 s). The owner,
	-- 2026-11-04: new players waited more than they fought. At 0.5 a 4 minute repeat cycle held 23 s of fighting and
	-- about 64 s of healing (tools/balance/early_game_sim.luau).
	HealPerMinute = 2,
	-- Every slime that fought loses this much energy and fullness when the fight ends (the brain rests and feeds it).
	-- On repeat a team fights about 25 times an hour. Measured (tools/balance/kitchen_sim.luau, real VillageSim, 0.55
	-- productive): at 5 the fighters ate more than the pond and garden make and slimes went hungry at levels 1-30; at 3 level
	-- 20 still did; at 2 nobody is hungry at any level. Energy at 8 sent the team to sleep for 14 minutes every 10 fights,
	-- the largest wait of all (37% of the cycle); at 2 a team fights about 35 times, an hour or more, before it naps.
	FightEnergy = 2,
	FightFullness = 2,
	-- An exploring team (the owner, 2026-11-14) roams from pack to pack of the band it was given and comes home only when
	-- it is called back or every member has fallen. Its fights cost no energy or fullness, and its wounds heal while it
	-- walks to the next pack as they do at home. It walks at the slimes' own pace, a minute and more between packs: the
	-- owner wants slimes at their original speed everywhere (2026-11-15; only players were made faster). With no pack
	-- of its band waiting it looks again this often.
	ExploreLookSeconds = 1,
	-- HpShare on a slime's model is rounded to this step, so a healing wound does not rewrite it every frame.
	HpShareStep = 0.01,
	-- ===== The client (src/client/ZombieWorld, ZombieFight, ZombieLook, UiSquad) =====
	-- Zombies are drawn only within DrawDistance of the camera (and at most View.MaxDrawnZombies at once).
	DrawDistance = 250,
	-- One look a kind, on the shared slime body: colour, outline colour, Roblox material, face (an Expressions id) and
	-- body size (a rarer kind is bigger, so it is seen from afar). A stand-in until the owner's own zombie art exists.
	Looks = {
		-- (faces with no emote: a bubble over each of 48 zombies is noise)
		rotten = { outline = "#3f4a28", burst = "#9bb053", face = "dare", size = 1 },
		toxic = { outline = "#2c6600", burst = "#a4ff0a", face = "dare", size = 1.18 },
		plague = { outline = "#8a0f1f", burst = "#8f0024", face = "dare", size = 1.4 },
	},
	View = {
		-- How often the world checks which groups are near enough to draw, and how much farther one may go before it goes.
		CheckSeconds = 0.5,
		HideMargin = 1.15,
		MaxDrawnZombies = 32,
		-- Zombies first stand on a ring this wide round their group's position, and look at the village; then they roam.
		SpreadStuds = 4.5,
		GroundProbeUp = 8,
		GroundProbeDown = 40,
		-- The level marker: lift above the group's anchor, size in screen pixels, how far it shows. Its colour follows how
		-- much stronger the group is than the player: up to Easy levels above is green, from Hard levels above red.
		MarkerLift = 4,
		MarkerWidth = 110,
		MarkerHeight = 38,
		MarkerDistance = 160,
		AnchorLift = 2.5,
		Danger = { Easy = 1, Hard = 4 },
		DangerColours = { Easy = "#60e270", Fair = "#ffd23c", Hard = "#f45448" },
		-- The fight: where the squad stands (towards the village from its group), how it lunges, flinches and leaves.
		FighterFace = "dare",
		LungeFraction = 0.5,
		LungeSeconds = 0.28,
		LungeHop = 0.3,
		FlinchSide = 2,
		FlinchSquash = -1.5,
		DodgeStuds = 2.2,
		DodgeSeconds = 0.3,
		PopSquash = -3,
		PopHop = 0.35,
		DeathSquash = -3,
		DeathDelay = 0.14,
		FadeSeconds = 0.6,
		FadeWhiten = 0.5,
		-- Thin health bars over the fighters (pixels), and the floating numbers (pixels, seconds, studs).
		BarWidth = 64,
		BarHeight = 9,
		BarLift = 0.9,
		BarDistance = 120,
		-- A monster's bar with an edge (an elite or boss, Config.Dungeon.View.Tiers) and a Warded elite's shield while it stands:
		-- the edge's width, the shield's width and its colour.
		BarEdge = 2,
		BarShieldEdge = 3,
		BarShield = "#9fe3ff",
		NumberSeconds = 0.8,
		NumberRise = 4,
		HitTextSize = 24,
		CritTextSize = 36,
		RewardTextSize = 32,
		MaxNumbers = 20,
		-- (the damage a slime takes is always red, a crit on it a deeper red: the owner, 2026-11-25)
		NumberColours = { Foe = "#fffdf4", Ours = "#ff3b30", OursCrit = "#d4142a", Crit = "#ffb02e", Coins = "#ffd23c" },
		-- A damage number pops out of the one struck (the owner, 2026-11-25: "số sát thương sẽ nảy ra từ bên nhận"): it
		-- springs from Start to Peak times its size in PeakSeconds and settles to 1, flies Side studs to one side in an arc
		-- Up studs high, falls Down studs below its peak, and fades over its last FadeShare, in Seconds in all.
		NumberPop = {
			Seconds = 0.95,
			Up = 3,
			Down = 1.8,
			Side = 2.4,
			Start = 0.3,
			Peak = 1.45,
			PeakSeconds = 0.09,
			FadeShare = 0.4,
		},
		-- Coins thrown out of a zombie that falls (the owner's coin picture): at most MaxBursts showers alive at once.
		MaxBursts = 6,
		CoinBurst = 6,
		BurstSeconds = 1.6,
		-- The fight keeps its bodies and bars in step with the group's distance this often.
		SyncSeconds = 0.25,
		-- A blow (src/client/ZombieFight + FightFx): the wind-up when it is announced (squash, the toxic puffs up), the lunge
		-- that reaches the target's skin after ContactShare of LungeSeconds and holds there HitStopSeconds (the bodies
		-- freeze for a beat: the weight of the hit, no camera), the knock-back of the one hit.
		WindupSquash = -1.6,
		WindupPuff = 1.2,
		ContactShare = 0.35,
		HitStopSeconds = 0.08,
		KnockStuds = 1.4,
		KnockSeconds = 0.32,
		CritKnock = 1.7,
		-- the knock-back taken is divided by the body's size (Dungeon monsters' look size, 1 or more) to this power
		KnockWeight = 2,
		-- A blow that lands hard (a crit, or the heavy blow of a slime's or a zombie's skill): the bodies freeze this long
		-- and the one struck flashes white (HitFlash: how see-through the flash starts). A Dungeon monster's burst and pop
		-- have their own (Config.Dungeon.Fx).
		Hard = { HitStopSeconds = 0.13, HitFlash = 0.5 },
		-- A skill (Config.Combat.Skills): its name called out once over the one who strikes it (TextSize, Colour), a deeper
		-- wind-up (Windup times the usual). Goo Slam and Belly Bounce leap (Leap studs) and their blows land when they come
		-- down (CastSeconds), as do those of a skill that strikes everyone; Dash Strike's blows come MultiGap apart; acid
		-- falls from RainHeight. Looks: where the skill's art plays (on its target or the one who strikes it), its burst
		-- (Burst studs) with bits, its rings on the ground (Ring studs across, the second smaller), the drop that rains
		-- on each foe and the ring it leaves there.
		Skill = {
			TextSize = 30,
			Colour = "#ffe066",
			Windup = 1.8,
			Leap = 1.1,
			CastSeconds = 0.38,
			MultiGap = 0.09,
			RainHeight = 10,
			Burst = 5,
			Ring = 11,
			-- A slime's or a zombie's skill is felt before it lands (the owner, 2026-11-14: as rich as the monsters'
			-- bursts): its body glows its way's colour through the wind-up (down to GlowMost see-through) and flashes as
			-- it lets go.
			Power = {
				GlowMost = 0.5,
				Glow = {
					attack = "#ffb347",
					speed = "#7fe3ff",
					defence = "#ffe58a",
					hp = "#ff8fa8",
					rotten = "#9bbf4a",
					toxic = "#7dff5a",
					plague = "#b06cff",
					warrior = "#ffd9a0",
					guardian = "#8fc7ff",
					ranger = "#a8ff9a",
					mage = "#c79bff",
					healer = "#fff2a8",
					alchemist = "#8dff6a",
				},
				-- A weapon class's own charge from the VFX library, on the caster through the aim (let go softly as the
				-- skill fires). The Warrior's Dash Strike is drawn from its aim already.
				Charge = {
					guardian = "skill.guardian_charge",
					ranger = "skill.draw_aim",
					mage = "skill.arcane_charge",
					healer = "skill.blessing_charge",
					alchemist = "skill.alchemist_charge",
				},
			},
			-- (`lib`: a VFX library effect played where the skill bursts, on top of the owner's art, `libScale` times its
			-- size: Goo Slam's landing throws a ring of dust, Belly Bounce's a whirl of sparks)
			Looks = {
				attack = {
					leap = true,
					onTarget = true,
					burst = "burstShock",
					bits = "moteShock",
					ring = "groundCrack",
					ring2 = "ringShock",
					lib = "burst.cghow_dust_shockwave",
					libScale = 0.8,
				},
				hp = {
					leap = true,
					burst = "shockwave",
					bits = "moteShock",
					ring = "ring",
					lib = "burst.prism_pop",
					libScale = 1.2,
				},
				defence = { burst = "holyHit", bits = "sparkStar", ring = "ring" },
				toxic = { burst = "burstAcid", bits = "acidDrop", rain = "acidDrop", rainRing = "ringAcid" },
				plague = { burst = "burstArcane", bits = "spore", ring = "ringArcane" },
				-- Ember Lava's two bosses, each its own (Config.Combat.Skills): the Bull's stomp lands on the Bull's own feet with a
				-- shock and a cracked ground; the Golem's eruption throws bursts down on every slime and rings each one. (The owner's
				-- battle art has no fire in it: these stand in until ChatGPT draws the fire set.)
				lavastomp = {
					leap = true,
					burst = "shockwave",
					bits = "sparkStar",
					ring = "groundCrack",
					ring2 = "ring",
				},
				eruption = {
					burst = "shockwave",
					bits = "moteShock",
					ring = "groundCrack",
					rain = "burstShock",
					rainRing = "ringShock",
				},
				-- Frozen Ice's two bosses, each its own: the Mammoth's charge leaps onto its target with a holy-white burst and a
				-- double ring (a ram, never a stomp's cracked ground); the Yeti's blizzard bursts over the whole field and lets
				-- sparks fall on every slime, ringed by a cold arcane ring. (Stand-ins from the owner's battle art until ChatGPT
				-- draws the frost set.)
				tuskcharge = {
					leap = true,
					onTarget = true,
					burst = "holyHit",
					bits = "sparkStar",
					ring = "ringShock",
					ring2 = "ring",
				},
				blizzard = {
					burst = "holyHit",
					bits = "moteArcane",
					ring = "ringArcane",
					rain = "sparkStar",
					rainRing = "ring",
				},
				-- The weapon classes' signature skills (Config.Classes.Skills; the weapon's own move is SlimeWeapon's). Those
				-- the VFX library has a skill for play it (`vfx`, at the level of the caster's weapon tier, Levels): Dash
				-- Strike's Flash Step streaks along the dash from the aim (`aim`) and its cuts open on the foe as the blow
				-- lands; Piercing Shot's arrow flies from the bow through every foe it strikes to the farthest (`pierce`:
				-- its own hit there, a mark on the rest as it passes, each blow landing at its share of the flight, never
				-- before PierceEarliest of it, the arrow's own hit on the rest, `eachHit`); Mend's Blessing Light falls
				-- from the sky on the one mended. A blow lands on the effect's marker (`impact`); the library draws its
				-- own hit (`ownHit`, no mark of the class's). Taunt rings out from the shield with the owner's battle art
				-- and the library's Guardian Taunt (`lib`); Arcane Barrage fires one orb from the focus at every foe it
				-- strikes, each bursting in the library's Arcane Orb (`hitVfx`); Acid Rain drops a flask out of the sky
				-- on every foe it strikes (docs/weapons/SKILL-VFX.md §8).
				-- (every skill winds up in its own charge, `charge`, at its caster's weapon level: the library's set
				-- of 2026-11-25. Taunt's `markVfx` pops over every foe it pulls; Arcane Barrage's `fireVfx` is one
				-- orb thrown from the focus at each foe, landing on its `impact` marker; Acid Rain's `rainVfx` one
				-- flask falling from the sky on each foe, breaking in its own splash.)
				taunt = {
					burst = "shockwave",
					bits = "sparkStar",
					ring = "ringShock",
					markVfx = "hit.taunt_mark",
					lib = "skill.guardian_taunt",
					charge = "skill.guardian_taunt_charge",
				},
				dash_strike = {
					vfx = "skill.flash_step",
					aim = true,
					impact = "impact",
					ownHit = true,
					charge = "skill.warrior_dash_charge",
				},
				piercing_shot = {
					vfx = "skill.piercing_arrow",
					impact = "impact",
					ownHit = true,
					pierce = true,
					eachHit = "hit.arrow",
					charge = "skill.ranger_pierce_charge",
				},
				arcane_barrage = {
					fireVfx = "skill.mage_barrage",
					hitVfx = "hit.arcane_orb",
					ownHit = true,
					charge = "skill.mage_barrage_charge",
				},
				acid_rain = {
					burst = "burstAcid",
					bits = "acidDrop",
					rainVfx = "skill.alchemist_acid_rain",
					ownHit = true,
					charge = "skill.alchemist_acid_charge",
				},
				mend = { vfx = "skill.blessing_light", impact = "heal", charge = "skill.healer_mend_charge" },
				-- The Uncommon and Epic skills (docs/WEAPONS.md §3), each the library's own, drawn once from its "cast"
				-- event (`cast`, client/ZombieFight onCast) and landing every blow, heal and status on its marker
				-- (`impact`): "caster" at the caster facing its foe (a melee one lunges first and the effect opens as it
				-- arrives; a fan of arrows is stretched to the foe, `range` its own length in studs), "target" on the foe,
				-- thrown from the weapon, "middle" on the floor in the middle of everyone it strikes or heals, "each" on
				-- everyone its status comes to (riding them). `wide` times its size; `ref`: an effect made for a body that
				-- tall is sized to the foe it is thrown at; `charge`: its own wind-up in place of the class's; `hitVfx` on
				-- the foe as the blow lands (Breaker Strike breaks the armour).
				shield_bash = {
					vfx = "skill.guardian_bash",
					cast = "caster",
					impact = "impact",
					ownHit = true,
					charge = "skill.guardian_bash_charge",
				},
				area_slash = {
					vfx = "skill.great_cleave",
					cast = "caster",
					impact = "impact",
					ownHit = true,
					charge = "skill.warrior_cleave_charge",
				},
				-- (`eachHit`: a hit of its own on every foe it strikes, at the weapon's tier, where the skill's effect
				-- draws none; the owner, 2026-11-25: every skill has its charge, its cast and its hit)
				arrow_volley = {
					vfx = "skill.fan_shot",
					cast = "caster",
					impact = "impact",
					range = 16,
					eachHit = "hit.arrow",
					charge = "skill.ranger_volley_charge",
				},
				frost_burst = {
					vfx = "skill.mage_frost_burst",
					cast = "middle",
					impact = "burst",
					wide = 1.5,
					charge = "skill.frost_charge",
				},
				healing_ring = {
					vfx = "skill.renewal_rain",
					cast = "middle",
					impact = "heal",
					charge = "skill.renewal_charge",
				},
				squad_tonic = {
					vfx = "skill.alchemist_tonic",
					cast = "each",
					impact = "pop",
					charge = "skill.alchemist_tonic_charge",
				},
				shield_wall = {
					vfx = "skill.guardian_wall",
					cast = "caster",
					impact = "up",
					charge = "skill.guardian_wall_charge",
				},
				breaker_strike = {
					vfx = "skill.cross_cut",
					cast = "caster",
					impact = "impact",
					ownHit = true,
					charge = "skill.warrior_breaker_charge",
					hitVfx = "hit.shield_shatter",
				},
				snare_arrow = {
					vfx = "skill.arrow_ring",
					cast = "target",
					impact = "impact",
					ownHit = true,
					charge = "skill.ranger_snare_charge",
				},
				arcane_lance = {
					vfx = "skill.arcane_ray",
					cast = "target",
					impact = "fire",
					ownHit = true,
					charge = "skill.mage_lance_charge",
				},
				ward = {
					vfx = "skill.healer_ward",
					cast = "each",
					impact = "closed",
					charge = "skill.healer_ward_charge",
				},
				cursed_flask = {
					vfx = "skill.alchemist_cursed",
					cast = "target",
					impact = "impact",
					ref = 3,
					hitVfx = "hit.curse",
					charge = "skill.alchemist_curse_charge",
				},
				-- The Mythic ultimates (docs/WEAPONS.md §3.6), drawn the same way, each the grandest of its class.
				-- Bulwark: a seal draws itself under the Guardian (`lead`, riding it; the skill's own effect opens
				-- `leadSeconds` later) and the spirit knight rises over it, shield up. Whirlwind spins where the Warrior
				-- stands (`still`: no lunge) and its ring cut lands the blows. Arrow Rain marks the ground through the
				-- aim (`warn`, filled as the first arrow lands) and falls from the bow. Meteor's stars gather on the
				-- Mage, then it falls on the thickest of the foes. Sanctuary opens in the middle of everyone it heals.
				-- Catalyst Cloud's circle draws itself among the foes and the gas rises out of it.
				bulwark = {
					vfx = "skill.spirit_guardian",
					cast = "caster",
					impact = "guard",
					lead = "skill.guardian_bulwark",
					leadSeconds = 0.4,
					charge = "skill.guardian_bulwark_charge",
				},
				whirlwind = {
					vfx = "skill.whirlwind_slash",
					cast = "caster",
					impact = "impact",
					ownHit = true,
					still = true,
					charge = "skill.warrior_whirlwind_charge",
				},
				arrow_rain = {
					vfx = "skill.arrow_volley",
					cast = "target",
					impact = "impact",
					wide = 1.5,
					warn = "skill.ranger_rain_warning",
					eachHit = "hit.arrow",
					charge = "skill.ranger_rain_charge",
				},
				meteor = {
					vfx = "skill.meteor_fall",
					cast = "target",
					impact = "peak",
					wide = 1.5,
					ownHit = true,
					charge = "skill.mage_meteor_windup",
				},
				sanctuary = {
					vfx = "skill.healing_sanctuary",
					cast = "middle",
					impact = "heal",
					wide = 1.6,
					charge = "skill.healer_sanctuary_charge",
				},
				catalyst_cloud = {
					vfx = "skill.alchemist_catalyst",
					cast = "middle",
					impact = "cloud",
					wide = 1.5,
					charge = "skill.alchemist_catalyst_charge",
				},
				-- A weapon's own skills (Config.Classes.Weapons, slot 2 on; docs/WEAPONS.md §3.8), each its own library
				-- effect in its weapon's theme, cast the way its behaviour (`does`) is: the rarer the weapon, the grander.
				-- (The charge stays its behaviour's where the library has no wind-up of the theme.)
				-- Iron Sword: steel.
				iron_breaker = {
					vfx = "skill.blade_dance",
					cast = "caster",
					impact = "impact",
					ownHit = true,
					charge = "skill.warrior_breaker_charge",
					hitVfx = "hit.shield_shatter",
				},
				-- Runeblade: runes, the slow.
				rune_cleave = {
					vfx = "skill.cghow_ground_slash",
					cast = "caster",
					impact = "impact",
					charge = "skill.warrior_cleave_charge",
				},
				rune_sever = {
					vfx = "skill.spear_flurry",
					cast = "caster",
					impact = "impact",
					ownHit = true,
					charge = "skill.warrior_breaker_charge",
					hitVfx = "hit.shield_shatter",
				},
				-- Dawnbreaker: dawn light, the stun (Daybreak's golden chains bind the foe it cuts).
				daylight_arc = {
					vfx = "skill.wind_blade",
					cast = "caster",
					impact = "impact",
					ownHit = true,
					charge = "skill.warrior_cleave_charge",
				},
				daybreak = {
					vfx = "skill.chains_judgement",
					cast = "target",
					impact = "impact",
					charge = "skill.warrior_breaker_charge",
					hitVfx = "hit.shield_shatter",
				},
				dawn_tempest = {
					vfx = "skill.cghow_energy_burst",
					cast = "caster",
					impact = "impact",
					still = true,
					wide = 1.2,
					charge = "skill.warrior_whirlwind_charge",
				},
				-- Sunfire Blade: fire, the armour melt.
				flare_sweep = {
					vfx = "skill.cghow_lava_rocks",
					cast = "caster",
					impact = "impact",
					charge = "skill.warrior_cleave_charge",
				},
				sunsplitter = {
					vfx = "skill.phoenix_strike",
					cast = "caster",
					impact = "peak",
					charge = "skill.warrior_breaker_charge",
					hitVfx = "hit.shield_shatter",
				},
				solar_storm = {
					vfx = "burst.cghow_explosion",
					cast = "caster",
					impact = "peak",
					still = true,
					charge = "skill.warrior_whirlwind_charge",
				},
				-- The extra sets (docs/WEAPONS.md §4b). Iron Battle Axe: a leaping chop.
				splitting_chop = {
					vfx = "skill.leap_slam",
					cast = "target",
					impact = "impact",
					ownHit = true,
					charge = "skill.warrior_breaker_charge",
					hitVfx = "hit.shield_shatter",
				},
				-- Frostbite Axe: frost, the slow and the freeze.
				frost_cleave = {
					vfx = "skill.cghow_ice_spikes",
					cast = "target",
					impact = "impact",
					charge = "skill.frost_charge",
				},
				glacier_split = {
					vfx = "skill.ice_spear",
					cast = "target",
					impact = "impact",
					ownHit = true,
					charge = "skill.frost_charge",
				},
				-- Antler Bow: blasting bolts.
				hunters_volley = {
					vfx = "skill.explosive_bolt",
					cast = "target",
					impact = "impact",
					eachHit = "hit.arrow",
					charge = "skill.ranger_volley_charge",
				},
				-- Ember Bow: fire.
				blaze_volley = {
					vfx = "skill.cghow_fireball_ribbons",
					cast = "target",
					impact = "impact",
					eachHit = "hit.arrow",
					charge = "skill.ranger_volley_charge",
				},
				cinder_pin = {
					vfx = "skill.phoenix_flare",
					cast = "target",
					impact = "peak",
					ownHit = true,
					charge = "skill.ranger_snare_charge",
				},
				-- Sapphire Staff: crackling blue light.
				quartz_ward = {
					vfx = "skill.storm_ascend",
					cast = "each",
					impact = "peak",
					charge = "skill.healer_ward_charge",
				},
				-- Rose Crystal Staff: rosy hearts and crystal stillness.
				rose_ring = {
					vfx = "skill.cghow_heart_attack",
					cast = "middle",
					impact = "impact",
					charge = "skill.renewal_charge",
				},
				crystal_stasis = {
					vfx = "skill.time_stop",
					cast = "each",
					impact = "impact",
					charge = "skill.healer_ward_charge",
				},
				-- Iron Shield: an iron clang that stuns.
				iron_bash = {
					vfx = "skill.polar_lockstep_charge",
					cast = "caster",
					impact = "peak",
					charge = "skill.guardian_bash_charge",
				},
				-- Warden Shield: frost.
				frost_bash = {
					vfx = "skill.cghow_icicle_slash",
					cast = "caster",
					impact = "impact",
					charge = "skill.guardian_bash_charge",
				},
				warden_wall = {
					vfx = "skill.cghow_spell_orb",
					cast = "caster",
					impact = "burst",
					charge = "skill.guardian_wall_charge",
				},
				-- Aegis of Goo: sticky goo.
				sticky_slam = {
					vfx = "burst.cghow_ground_break",
					cast = "caster",
					impact = "impact",
					charge = "skill.guardian_bash_charge",
				},
				goo_wall = {
					vfx = "burst.cghow_spawn_fx",
					cast = "caster",
					impact = "flash",
					charge = "skill.guardian_wall_charge",
				},
				goo_fortress = {
					vfx = "skill.stone_golem",
					cast = "caster",
					impact = "guard",
					charge = "skill.guardian_bulwark_charge",
				},
				-- Royal Bastion: royal gold.
				crown_bash = {
					vfx = "burst.cghow_crack_rays",
					cast = "caster",
					impact = "peak",
					charge = "skill.guardian_bash_charge",
				},
				royal_guard = {
					vfx = "burst.cghow_energy_shield",
					cast = "caster",
					impact = "rise",
					charge = "skill.guardian_wall_charge",
				},
				bastion_of_kings = {
					vfx = "skill.cghow_power_attack",
					cast = "caster",
					impact = "impact",
					still = true,
					charge = "skill.guardian_bulwark_charge",
				},
				-- Iron Bow: iron bolts.
				iron_volley = {
					vfx = "skill.repeater_bolts",
					cast = "caster",
					impact = "impact",
					range = 16,
					eachHit = "hit.arrow",
					charge = "skill.ranger_volley_charge",
				},
				-- Windwhisper Bow: wind.
				whirling_volley = {
					vfx = "skill.heavy_bolt",
					cast = "caster",
					impact = "impact",
					range = 16,
					eachHit = "hit.arrow",
					charge = "skill.ranger_volley_charge",
				},
				whisper_snare = {
					vfx = "skill.cghow_spiral_lance",
					cast = "target",
					impact = "strike",
					ownHit = true,
					charge = "skill.ranger_snare_charge",
				},
				-- Starfall Bow: stars.
				shooting_stars = {
					vfx = "skill.cghow_rainbow_tails",
					cast = "target",
					impact = "peak",
					eachHit = "hit.arrow",
					charge = "skill.ranger_volley_charge",
				},
				star_pin = {
					vfx = "skill.cghow_magic_arrow",
					cast = "target",
					impact = "impact",
					ownHit = true,
					charge = "skill.ranger_snare_charge",
				},
				starfall = {
					vfx = "skill.cghow_lightning_strikes",
					cast = "target",
					impact = "impact",
					wide = 1.5,
					eachHit = "hit.arrow",
					charge = "skill.ranger_rain_charge",
				},
				-- Moonsong Bow: the moon.
				lunar_volley = {
					vfx = "skill.cghow_arcane_projectile",
					cast = "target",
					impact = "impact",
					eachHit = "hit.arrow",
					charge = "skill.ranger_volley_charge",
				},
				moon_snare = {
					vfx = "skill.abyss_tentacles",
					cast = "target",
					impact = "grab",
					ownHit = true,
					charge = "skill.ranger_snare_charge",
				},
				moonfall = {
					vfx = "skill.tempest_ultimate",
					cast = "target",
					impact = "strike",
					wide = 1.5,
					eachHit = "hit.arrow",
					charge = "skill.ranger_rain_charge",
				},
				-- Iron-bound Focus: a plain chill.
				chill_burst = {
					vfx = "skill.cghow_ice_energy",
					cast = "middle",
					impact = "impact",
					charge = "skill.frost_charge",
				},
				-- Prism Focus: prism light.
				prism_frost = {
					vfx = "skill.cghow_cube_dissolve",
					cast = "middle",
					impact = "peak",
					wide = 1.5,
					charge = "skill.frost_charge",
				},
				prism_lance = {
					vfx = "skill.cghow_laser",
					cast = "target",
					impact = "fire",
					ownHit = true,
					charge = "skill.mage_lance_charge",
				},
				-- Mythic Focus: the void.
				void_frost = {
					vfx = "skill.void_singularity",
					cast = "middle",
					impact = "strike",
					charge = "skill.frost_charge",
				},
				void_lance = {
					vfx = "skill.cghow_hand_beam",
					cast = "target",
					impact = "fire",
					ownHit = true,
					charge = "skill.mage_lance_charge",
				},
				comet = {
					vfx = "skill.cghow_meteor",
					cast = "target",
					impact = "impact",
					wide = 1.5,
					ownHit = true,
					charge = "skill.mage_meteor_windup",
				},
				-- Astral Scepter: stars and the astral.
				astral_frost = {
					vfx = "skill.cghow_energy_tendrils",
					cast = "middle",
					impact = "peak",
					wide = 1.5,
					charge = "skill.frost_charge",
				},
				astral_lance = {
					vfx = "skill.cghow_twisted_ribbon",
					cast = "target",
					impact = "impact",
					ownHit = true,
					charge = "skill.mage_lance_charge",
				},
				astral_meteor = {
					vfx = "skill.cghow_energy_ball",
					cast = "target",
					impact = "impact",
					wide = 1.6,
					ownHit = true,
					charge = "skill.mage_meteor_windup",
				},
				-- Iron-shod Staff: a ring of leaves.
				healing_circle = {
					vfx = "skill.healer_ring_windup",
					cast = "middle",
					impact = "bloom",
					charge = "skill.renewal_charge",
				},
				-- Enchanted Staff: the moon.
				moonlit_ring = {
					vfx = "skill.summon_call",
					cast = "middle",
					impact = "peak",
					charge = "skill.renewal_charge",
				},
				enchanted_ward = {
					vfx = "burst.ether_burst",
					cast = "each",
					impact = "peak",
					charge = "skill.healer_ward_charge",
				},
				-- Lifebloom Staff: flowers.
				petal_ring = {
					vfx = "burst.cghow_lotus_bloom",
					cast = "middle",
					impact = "peak",
					charge = "skill.renewal_charge",
				},
				petal_ward = {
					vfx = "skill.origami_charge",
					cast = "each",
					impact = "peak",
					charge = "skill.healer_ward_charge",
				},
				lifebloom_sanctuary = {
					vfx = "skill.sanctuary_charge",
					cast = "middle",
					impact = "peak",
					wide = 1.6,
					charge = "skill.healer_sanctuary_charge",
				},
				-- Everbloom Staff: the tree and the spring.
				spring_ring = {
					vfx = "burst.cghow_butterfly_burst",
					cast = "middle",
					impact = "peak",
					charge = "skill.renewal_charge",
				},
				bark_ward = {
					vfx = "skill.earth_charge",
					cast = "each",
					impact = "peak",
					charge = "skill.healer_ward_charge",
				},
				everbloom_grove = {
					vfx = "skill.earth_rupture",
					cast = "middle",
					impact = "impact",
					wide = 1.6,
					charge = "skill.healer_sanctuary_charge",
				},
				-- Iron Kit: steel.
				iron_tonic = {
					vfx = "skill.battle_focus",
					cast = "each",
					impact = "peak",
					charge = "skill.alchemist_tonic_charge",
				},
				-- Alchemist's Satchel: fizz and the hex.
				fizz_tonic = {
					vfx = "burst.cghow_bubbles",
					cast = "each",
					impact = "peak",
					charge = "skill.alchemist_tonic_charge",
				},
				hex_flask = {
					vfx = "skill.bat_swarm",
					cast = "target",
					impact = "impact",
					hitVfx = "hit.curse",
					charge = "skill.alchemist_curse_charge",
				},
				-- Philosopher's Kit: gold, transmutation.
				philosophers_draught = {
					vfx = "skill.chains_charge",
					cast = "each",
					impact = "peak",
					charge = "skill.alchemist_tonic_charge",
				},
				gilded_curse = {
					vfx = "skill.polar_lockstep",
					cast = "target",
					impact = "lock",
					hitVfx = "hit.curse",
					charge = "skill.alchemist_curse_charge",
				},
				transmutation = {
					vfx = "burst.cghow_disintegrate",
					cast = "middle",
					impact = "peak",
					wide = 1.5,
					charge = "skill.alchemist_catalyst_charge",
				},
				-- Grand Elixir Pack: the grandest brews.
				grand_tonic = {
					vfx = "skill.cghow_attack_charge",
					cast = "each",
					impact = "peak",
					charge = "skill.alchemist_tonic_charge",
				},
				grand_hex = {
					vfx = "skill.shadow_charge",
					cast = "target",
					impact = "peak",
					hitVfx = "hit.curse",
					charge = "skill.alchemist_curse_charge",
				},
				grand_catalyst = {
					vfx = "burst.cghow_anime_explosion",
					cast = "middle",
					impact = "peak",
					wide = 1.5,
					charge = "skill.alchemist_catalyst_charge",
				},
			},
			-- A Legendary weapon's trait going off (a "trait" event of Combat): its flourish on the slime, and its name.
			Traits = {
				last_stand = { vfx = "burst.last_stand", name = "Last Stand" },
				momentum = { vfx = "burst.momentum", name = "Momentum" },
				-- the Head's and the Charm's passives as they go off (Config.Classes.Passives), each the library's own
				-- (docs/weapons/SKILL-VFX.md §8.1), at the level of the wearer's weapon tier. `onFoe`: on the one it
				-- was set off against (Executioner's cut on the foe it finishes), `thrown` from the wearer (Spiked
				-- Guard's thorns fly at the attacker).
				-- (Bramble Ward's thorn shield is worn as its barrier's status, Status.Looks.warded: none here)
				hard_hat = { vfx = "burst.hard_hat", name = "Hard Hat" },
				second_wind = { vfx = "burst.second_wind", name = "Second Wind" },
				spiked_guard = { vfx = "hit.spiked_guard", name = "Spiked Guard", onFoe = true, thrown = true },
				-- Life Siphon's drops fly from the foe struck back into the slime as it heals (its "heal" event)
				life_siphon = { vfx = "hit.life_siphon", onHeal = true },
				executioner = { vfx = "hit.executioner", name = "Executioner", onFoe = true },
			},
			-- a fan of arrows is never stretched further than this many times its size
			FanMost = 1.6,
			PierceEarliest = 0.3,
			-- A library skill's level by the caster's weapon tier (a slime with no weapon in hand plays Common's), and how
			-- much bigger it is drawn: the higher the tier, the grander.
			Levels = { wood = "lv1", iron = "lv1", core = "lv2", bramble = "lv3", legend = "lv3" },
			TierScale = { wood = 1, iron = 1.05, core = 1.1, bramble = 1.2, legend = 1.35 },
			-- what a slime's weapon sends to the one it heals (client/ZombieFight onHeal)
			HealShot = "moteHeal",
		},
		-- A lasting effect shows on everyone it is on for as long as it lasts (the owner, 2026-11-13; a "status" event of
		-- Combat): the library effect worn (`vfx` and its `variant`, by the skill that put it on in `variants`; `graded`:
		-- its grade by the caster's weapon tier, Grades), drawn as if its wearer were at least `minHeight` studs tall so
		-- it reads from the fight's camera; put on as the blow that brought it lands (`atOnce`: as it is cast), taken off
		-- with a FadeSeconds fade when it ends or its wearer falls, and with `whileFrom` also when the one who put it on
		-- falls (a taunt). An effect the library does not have yet shows nothing (docs/weapons/SKILL-VFX.md §6).
		Status = {
			FadeSeconds = 0.3,
			Looks = {
				-- a Guardian's Taunt: every foe it pulls is angry at it; meanwhile its shields breathe on the Guardian
				taunted = { vfx = "buff.emote", variant = "angry", minHeight = 6, whileFrom = true, atOnce = true },
				shielded = { vfx = "buff.stat_set", variant = "defence", graded = true, minHeight = 4, atOnce = true },
				-- Acid Rain eats at the armour of every foe it strikes
				melted = { vfx = "buff.acid_melt" },
				-- a sting or a monster's special: its own kind of slow
				slowed = {
					vfx = "buff.slowed",
					variant = "sting",
					variants = {
						acid_splash = "acid",
						root_grasp = "roots",
						ice_slick = "frost",
						icicle_bite = "frost",
						crystal_burst = "frost",
						rime_stomp = "frost",
						frost_gasp = "frost",
						frost_gasp_long = "frost",
						sleet_crash = "frost",
						frost_gale = "frost",
						molten_fan = "ember",
						frost_burst = "frost",
						royal_slam = "goo",
						goo_tide = "goo",
						facet_quake = "goo",
						-- the weapons' own slowing skills (Classes.Weapons)
						rune_cleave = "roots",
						frost_bash = "frost",
						sticky_slam = "goo",
						whisper_snare = "sting",
						star_pin = "sting",
						moon_snare = "roots",
						chill_burst = "frost",
						prism_frost = "frost",
						void_frost = "goo",
						astral_frost = "frost",
						frost_cleave = "frost",
						cinder_pin = "ember",
					},
				},
				-- Squad Tonic: the swords of the attack buff rise from everyone it makes stronger
				empowered = { vfx = "buff.stat_set", variant = "attack", graded = true, minHeight = 4 },
				-- Shield Wall: the shields breathe on the team-mates it covers
				walled = { vfx = "buff.stat_set", variant = "defence", graded = true, minHeight = 4 },
				-- Ward (and a Legendary Healer's Overflow): the bubble stays round the slime while its barrier holds; a
				-- Bramble Ward's barrier is woven of thorns instead (`bySkill`: the effect by the skill that put it on;
				-- `levelled`: its level by the weapon tier of the one it is from, Skill.Levels)
				warded = { vfx = "buff.warded", bySkill = { bramble_ward = "buff.bramble_ward" }, levelled = true },
				-- the always-on Charms, worn the whole fight (Config.Classes.Passives)
				lucky_twig = { vfx = "aura.lucky_twig", levelled = true },
				swift_hands = { vfx = "aura.swift_hands", levelled = true },
				-- Bulwark: the shields breathe on the whole squad under the spirit knight
				bulwarked = { vfx = "buff.stat_set", variant = "defence", graded = true, minHeight = 4 },
				stunned = { vfx = "buff.emote", variant = "confused", minHeight = 6 },
				-- Jelly Guard and the monsters' walls, while they cover their team-mates
				guarded = { vfx = "buff.stat_set", variant = "defence", minHeight = 4, atOnce = true },
			},
			Grades = { wood = "common", iron = "uncommon", core = "rare", bramble = "epic", legend = "epic" },
		},
		-- A winning team cheers (Config.Zombies.CheerSeconds): this many hops each, CheerGap apart, the next slime a bit
		-- later than the last.
		CheerHops = 3,
		CheerGap = 0.55,
		CheerStagger = 0.15,
		CheerHop = 0.55,
		-- A slime that falls twists (a kick into its turn spring) under rising stars (studs).
		FallTurn = 3,
		StarSize = 0.9,
		-- (VFX library effects with the stars: a slime that falls goes in a puff of smoke, one that cheers in glitter)
		FallVfx = "burst.smoke_poof",
		CheerVfx = "burst.reward_glitter",
		CheerVfxScale = 0.6,
		-- Health just lost stays white this long on a bar, then drains.
		BarLagSeconds = 0.25,
		BarDrainSeconds = 0.35,
		-- Fighters move about the field on their own (src/client/ZombieFight): after each blow each takes its place against
		-- its target, on its own side at its own angle (Spread, degrees either side), Stand body widths beyond touching
		-- (Gap studs between skins). A fast slime circles to a new flank each time; a guard steps in front of its most
		-- hurt team-mate; a toxic zombie keeps its distance and backs off when one comes closer than TooClose; one that
		-- cannot reach (Reach studs of gap) dashes in. Moves run at Speed studs/s within Min/MaxSeconds; a move as short as
		-- DashSeconds leaves after-images. A winning team gets back in line RegroupSeconds before it marches home.
		Moves = {
			Gap = 0.6,
			Speed = 24,
			MinSeconds = 0.18,
			MaxSeconds = 0.45,
			MinStuds = 0.6,
			DashSeconds = 0.26,
			Hop = 0.35,
			Reach = 5,
			TooClose = 3,
			RegroupSeconds = 0.45,
			-- rounds of stepping off other fighters when a place is chosen
			Passes = 4,
			Stand = {
				attack = 0.6,
				defence = 0.5,
				speed = 1.6,
				hp = 0.8,
				rotten = 0.7,
				toxic = 2.6,
				plague = 0.6,
				lavastomp = 0.8,
				eruption = 0.8,
				tuskcharge = 0.7,
				blizzard = 1,
			},
			Spread = {
				attack = 35,
				defence = 20,
				speed = 85,
				hp = 30,
				rotten = 55,
				toxic = 40,
				plague = 30,
				lavastomp = 30,
				eruption = 30,
				tuskcharge = 25,
				blizzard = 35,
			},
		},
		Fx = {
			-- The owner's own battle art from the original game (reference/goo-lineage-web/assets/battlefx-*.png), uploaded
			-- 2026-11-03, never recoloured.
			Textures = {
				burstShock = 133346055977942,
				moteShock = 138447116339479,
				slashArc = 95547681540742,
				sparkStar = 106004463491821,
				holyHit = 123273947779821,
				shockwave = 94188471939456,
				ring = 91239577409299,
				ringShock = 113076278171097,
				groundCrack = 77360860823212,
				biteMarks = 114773166164920,
				clawMarks = 103284846741774,
				gooBlob = 82520552927313,
				acidSplat = 108936202345260,
				acidDrop = 135178961338375,
				ringAcid = 117408949400540,
				burstAcid = 76291902623074,
				spore = 76735351216148,
				burstArcane = 75506448951291,
				ringArcane = 70489654789239,
				moteArcane = 118302010408844,
				healCross = 110992077814805,
				-- the weapon classes' shots and marks (uploaded 2026-11-12, the same owner's art)
				arrow = 82413238923480,
				magicOrb = 105805604631830,
				flask = 71171803781285,
				lightBolt = 71287933984411,
				pierceHit = 89533625695233,
				magicHit = 139805158816337,
				moteHeal = 96459906984856,
				burstHeal = 82104024519535,
				ringHeal = 136978294933550,
			},
			-- How a blow looks, by the attacker: a slime by its role (Config.Combat.Roles), a zombie by its kind. Every one
			-- its own art (the owner: never one effect recoloured). mark = the picture at the point of the hit (studs);
			-- bits = what flies off it; slash = the mark lies across the line of the blow (along = along it); shot = spat
			-- or shot from afar instead of a lunge; death / ring = a zombie's burst and the ring on the ground where it falls.
			Styles = {
				attack = { mark = "burstShock", bits = "moteShock", size = 3.4 },
				defence = { mark = "holyHit", bits = "sparkStar", size = 3 },
				speed = { mark = "slashArc", bits = "sparkStar", size = 3.6, slash = true },
				hp = { mark = "shockwave", bits = "moteShock", size = 3.8 },
				rotten = { mark = "biteMarks", size = 3, death = "burstShock", ring = "ringShock" },
				toxic = {
					mark = "acidSplat",
					bits = "acidDrop",
					shot = "gooBlob",
					size = 3,
					death = "burstAcid",
					ring = "ringAcid",
				},
				plague = { mark = "clawMarks", bits = "spore", size = 3.8, death = "burstArcane", ring = "ringArcane" },
				-- the plain blows of Ember Lava's mini-boss and boss: a cracking stamp and a heaving shock
				lavastomp = {
					mark = "groundCrack",
					bits = "sparkStar",
					size = 4.4,
					death = "burstShock",
					ring = "ringShock",
				},
				eruption = {
					mark = "shockwave",
					bits = "moteShock",
					size = 4.8,
					death = "burstShock",
					ring = "groundCrack",
				},
				-- Frozen Ice's: the Mammoth's gouging tusks and the Yeti's freezing, spinning blows
				tuskcharge = {
					mark = "biteMarks",
					bits = "sparkStar",
					size = 4.6,
					death = "burstArcane",
					ring = "ringShock",
				},
				blizzard = {
					mark = "burstArcane",
					bits = "moteArcane",
					size = 4.8,
					death = "burstAcid",
					ring = "ringArcane",
				},
				-- The six weapon classes (Config.Classes, a squad slime fights by its weapon), as the original marks a blow
				-- by the attacker's weapon: the sword's slash, the shield's impact, the bow's arrow and pierce (lying along
				-- the shot), the focus's orb and magic hit, the staff's bolt of light and holy hit, the kit's flask and acid
				-- splash. Ranged marks at half size (the owner's veto: they piled up).
				warrior = { mark = "slashArc", bits = "moteShock", size = 3.6, slash = true },
				guardian = { mark = "burstShock", bits = "sparkStar", size = 3 },
				ranger = { mark = "pierceHit", bits = "sparkStar", size = 2.4, shot = "arrow", along = true },
				mage = { mark = "magicHit", bits = "moteArcane", size = 1.9, shot = "magicOrb" },
				healer = { mark = "holyHit", bits = "moteHeal", size = 1.7, shot = "lightBolt" },
				alchemist = { mark = "acidSplat", bits = "acidDrop", size = 1.9, shot = "flask" },
			},
			MarkSeconds = 0.34,
			MarkSwell = 1.35,
			CritScale = 1.35,
			CritSparks = 7,
			-- A weapon class's crit bursts in a VFX library effect of its own over its mark (`scale` times its size, and
			-- bigger the higher the weapon's tier, Skill.TierScale): crossed blades, a comic punch, a gust along the arrow,
			-- a nova of shards, a holy flare, a flask going off.
			CritLooks = {
				warrior = { vfx = "hit.blade_cross", scale = 1.5 },
				guardian = { vfx = "hit.comic_punch", scale = 1.5 },
				ranger = { vfx = "hit.side_gust", scale = 1.2 },
				mage = { vfx = "hit.shard_nova", scale = 1.3 },
				healer = { vfx = "hit.holy", variant = "crit", scale = 1.5 },
				alchemist = { vfx = "burst.stylized_blast", scale = 0.5 },
			},
			Bits = 5,
			-- A spit flies this long, this big (studs).
			ShotSeconds = 0.24,
			ShotSize = 1.8,
			ShotArc = 2.5,
			-- Goo knocked out of the one hit: glossy drops of its own body (count, studs, studs/s, seconds); more when it falls.
			Goo = { count = 5, size = 0.38, speedMin = 9, speedMax = 16, up = 11, gravity = 55, life = 0.6 },
			DeathGoo = 12,
			-- A fall: the burst over the body, the ring on the ground (studs, seconds).
			DeathBurst = 6,
			DeathRing = 9,
			RingSeconds = 0.65,
			-- A dodge leaves this many fading copies of the body along the side-step.
			AfterImages = 3,
			AfterImageSeconds = 0.32,
			AfterImageTransparency = 0.55,
			-- Stars over a slime that falls, and over a cheering one.
			Stars = 5,
			-- At most this many marks, goo drops and after-image copies alive at once (cheap phones).
			MaxMarks = 14,
			MaxGoo = 48,
			MaxImages = 12,
		},
		Coin = { size = 1.1, life = 1.1, speedMin = 14, speedMax = 22, gravity = 32 },
		-- The dead chip: when its time turns red (seconds left); the shop confirm window.
		ReviveWarnSeconds = 60,
		ConfirmSeconds = 3,
		SheetRefreshSeconds = 0.5,
		-- ===== Zombies that live: they roam round their group, never farther than RoamStuds from its position =====
		RoamStuds = 12,
		Roam = {
			-- How often the roaming looks at the drawn zombies, how many may walk at once, and how many may start something
			-- new in one look (so they never all act together).
			TickSeconds = 0.25,
			MaxMovers = 10,
			MaxPerTick = 3,
			-- A zombie that has nothing to do waits this long (seconds, random between), then picks something by chance:
			-- walk to a new spot, show a feeling, talk to a neighbour; otherwise it hops on the spot.
			PauseMin = 1.5,
			PauseMax = 6,
			MoveChance = 0.55,
			EmoteChance = 0.15,
			ChatChance = 0.12,
			HopHeight = 0.3,
			-- The way it goes: gait name and weight. A speed factor of 1 is the starter slime's (Gaits.factor).
			Gaits = { { name = "stroll", weight = 5 }, { name = "walk", weight = 3 }, { name = "bouncy", weight = 2 } },
			SpeedFactor = 1,
			MinGoalStuds = 3,
			-- A feeling shows this long, then the face goes back to the kind's own. The feelings are Expressions ids with a
			-- short pop-up icon; a chat is the first, a beat later the neighbour's answer.
			EmoteSeconds = 2.2,
			Emotions = { "happy", "curious", "wink", "surprise", "angry", "laughing", "bored", "sulking" },
			ChatAsk = { "curious", "happy", "wink" },
			ChatAnswer = { "happy", "laughing", "surprise", "angry" },
			ChatReplySeconds = 0.9,
			ChatRangeStuds = 9,
		},
		-- ===== The teams (UiTeams, ZombieMarch) =====
		-- The gate sheet and the attack sheet: heights, the slot and the small portrait sizes, the card height.
		TeamsSheetHeight = 500,
		AttackSheetHeight = 360,
		SlotSize = 52,
		CardPortrait = 24,
		CardHeight = 60,
		-- The notice when a team is home (right edge, above the book button): size, seconds, how many show at once.
		NoticeWidth = 150,
		NoticeHeight = 58,
		NoticeSeconds = 4.5,
		NoticeMax = 3,
		-- The team chips at the left edge: lift of the column above the middle and the thin progress bar.
		ChipLift = 34,
		ChipBarHeight = 4,
		-- A team's state as one of the owner's pictures, and why a repeating team waits (picture and a short word).
		StateIcons = {
			home = "slimes",
			going = "speed",
			fighting = "attack_order",
			returning = "back",
			dungeon = "dungeon",
		},
		WaitingIcons = { health = "hp", hungry = "food", tired = "energy", group = "skull" },
		WaitingText = { health = "Healing", hungry = "Hungry", tired = "Tired", group = "Group busy" },
		-- The fight plan under the slots (docs/WEAPONS.md 6): a pill under each member with its row (a tap moves it to the
		-- next row) and one button with the team's tactic (a tap takes the next one). Their height, words and pictures.
		PlanHeight = 28,
		RowText = { front = "Front", middle = "Mid", back = "Back" },
		RowStyle = { front = "danger", middle = "primary", back = "good" },
		TacticText = { balanced = "Balanced", focus = "Focus Fire", protect = "Protect" },
		TacticIcons = { balanced = "tacticBalanced", focus = "tacticFocus", protect = "tacticProtect" },
		-- ===== The march: real slime bodies hop along the published leg, spread side by side =====
		-- Bodies are built within DrawDistance of the camera and checked this often. A long leg is cut into pieces of
		-- SegmentHops hops, each measured against the ground again (the slime's own ground ray only looks a little way).
		MarchCheckSeconds = 0.25,
		-- Other players' teams are drawn too, nearest first, up to this many bodies at once besides the player's own.
		MaxOtherBodies = 12,
		SegmentHops = 3,
		FormationSpacing = 4.2,
		FormationStagger = 1.4,
	},
}
