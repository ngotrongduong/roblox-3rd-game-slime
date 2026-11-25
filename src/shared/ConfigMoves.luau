--!strict
-- Config.Moves, in a file of its own (Config's split rule): the fight move library drawn by client/ZombieFight through
-- shared/FightMoves (the owner, 2026-11-25: fights full of agile motion, not slimes standing and trading blows).
-- A move is keys over its normalised time 0..1, each the body's offset in the fighter's own frame in BODY HEIGHTS
-- (f forward, s to its right, u up) and its turn in TURNS (p pitch: + tips the top backward, so a back-flip is +1;
-- r roll: + tips the top to its left; y yaw), eased into the key ("out" slows into it: rising to a top; "in" speeds into
-- it: falling; else smooth). k is a squash kick given as the key is passed (- squashes, + stretches), dust a puff of
-- dust on the ground there. Missing values are 0; the first key is at 0 and the last at 1, at rest (whole turns are
-- rest). A move with `hit` is an attack: it starts at its blow's announcement and reaches `hit` as the blow lands; the
-- rest last `seconds`. Moves are layered on the lunge, knock-back or step the fight already draws.
return {
	-- a move cut short by another fades into it this long (no snap)
	BlendSeconds = 0.1,
	-- a move that waits for its start lets the last pose settle this share of the way each frame
	SettleShare = 0.25,
	-- a monster this big (its look size against a plain one) or bigger moves heavily: its lists in Picks are `heavy`, its
	-- arcs are HeavyUp as high and its timed moves HeavySlow as long
	HeavySize = 1.8,
	HeavyUp = 0.45,
	HeavySlow = 1.35,
	-- a skill whose wind-up is this long or longer charges as an ultimate (leaps high, hangs, slams)
	UltimateWindup = 0.9,
	-- an attack move is never shorter or longer than these (a long wind-up waits at rest before it starts)
	MinSeconds = 0.35,
	MaxSeconds = 2.4,
	-- after its blow a fighter the server walks hops on its toes this long after the blow came back
	WaitDelay = 0.35,
	-- the dust a landing throws (an effect the fight already uses), as big as this times the fighter's height / 5
	Dust = "burst.cghow_dust_shockwave",
	DustScale = 0.6,
	-- A rigged monster's bone clips (shared/MonsterClip) played with a move, each at its share `at` of the move. The
	-- root move carries the travel and the turn, the clip the body; attacks keep their Attack clip and blows their Hit,
	-- tumbles only land (the root already lays the body down; Knockdown on top would turn it twice). Slimes have none.
	Clips = {
		leapSlam = { { clip = "Leap", at = 0 }, { clip = "Land", at = 0.55 } },
		heavySlam = { { clip = "Leap", at = 0 }, { clip = "Land", at = 0.6 } },
		heavyCharge = { { clip = "Land", at = 0.55 } },
		crouchTremble = { { clip = "Charge", at = 0 } },
		floatTurn = { { clip = "Charge", at = 0 } },
		gather = { { clip = "Charge", at = 0 } },
		leapHang = { { clip = "Leap", at = 0 }, { clip = "Land", at = 0.98 } },
		thrust = { { clip = "Cast", at = 0 } },
		slamCast = { { clip = "Cast", at = 0 }, { clip = "Land", at = 0.45 } },
		raise = { { clip = "Cast", at = 0 } },
		healBloom = { { clip = "Cast", at = 0 } },
		sideRoll = { { clip = "Dodge", at = 0 } },
		backFlip = { { clip = "Dodge", at = 0 } },
		duck = { { clip = "Dodge", at = 0 } },
		hopOver = { { clip = "Leap", at = 0 }, { clip = "Land", at = 0.9 } },
		shuffle = { { clip = "Dodge", at = 0 } },
		stagger = { { clip = "Stagger", at = 0 } },
		knockdown = { { clip = "Knockdown", at = 0 }, { clip = "GetUp", at = 0.5 } },
		tumble = { { clip = "Land", at = 0.4 } },
		tumbleTwice = { { clip = "Land", at = 0.42 } },
		cheerFlip = { { clip = "Roar", at = 0 } },
		cheerSpin = { { clip = "Roar", at = 0 } },
		cheerTwirl = { { clip = "Roar", at = 0 } },
	},

	Library = {
		-- ===== Melee attacks =====
		lungeCut = {
			hit = 0.45,
			keys = {
				{ t = 0 },
				{ t = 0.3, f = -0.15, p = 0.04, k = -1.2 },
				{ t = 0.45, f = 0.3, u = 0.12, p = -0.06, ease = "out" },
				{ t = 0.7, f = 0.1 },
				{ t = 1 },
			},
		},
		leapSlam = {
			hit = 0.55,
			keys = {
				{ t = 0 },
				{ t = 0.22, u = -0.1, k = -1.6 },
				{ t = 0.42, f = 0.2, u = 1.2, p = 0.06, ease = "out", k = 1.5 },
				{ t = 0.55, f = 0.3, p = -0.08, ease = "in", k = -2.5, dust = true },
				{ t = 0.75, f = 0.1, u = 0.1 },
				{ t = 1 },
			},
		},
		spinCut = {
			hit = 0.55,
			keys = {
				{ t = 0 },
				{ t = 0.2, u = -0.05, k = -1 },
				{ t = 0.55, f = 0.3, u = 0.2, y = 1, ease = "out" },
				{ t = 0.75, f = 0.1, y = 1 },
				{ t = 1, y = 1 },
			},
		},
		dashThrough = {
			hit = 0.45,
			keys = {
				{ t = 0 },
				{ t = 0.25, f = -0.2, p = 0.05, k = -1.4 },
				{ t = 0.45, f = 0.8, p = -0.1, ease = "lin" },
				{ t = 0.62, f = 1.7, y = 0.5, ease = "out" },
				{ t = 0.8, f = 1.4, y = 0.5 },
				{ t = 1, y = 1, k = -1 },
			},
		},
		risingCut = {
			hit = 0.42,
			keys = {
				{ t = 0 },
				{ t = 0.25, u = -0.08, k = -1.4 },
				{ t = 0.42, f = 0.25 },
				{ t = 0.62, f = 0.15, u = 0.9, p = 0.12, ease = "out", k = 1.5 },
				{ t = 0.85, ease = "in", k = -1.5 },
				{ t = 1 },
			},
		},
		doubleHop = {
			hit = 0.62,
			keys = {
				{ t = 0 },
				{ t = 0.18, f = 0.15, u = 0.5, ease = "out" },
				{ t = 0.32, f = 0.2, ease = "in", k = -1.2 },
				{ t = 0.5, f = 0.35, u = 0.6, p = -0.06, ease = "out" },
				{ t = 0.62, f = 0.35, p = -0.08, ease = "in", k = -2 },
				{ t = 1 },
			},
		},
		shieldBash = {
			hit = 0.45,
			keys = {
				{ t = 0 },
				{ t = 0.3, f = -0.25, p = 0.06, k = -1.2 },
				{ t = 0.45, f = 0.4, p = -0.1, ease = "out", k = 1 },
				{ t = 0.7, f = 0.15 },
				{ t = 1 },
			},
		},
		-- ===== Ranged and magic attacks (`hit` is the moment the shot leaves) =====
		backStepShot = {
			hit = 0.5,
			keys = {
				{ t = 0 },
				{ t = 0.35, f = -0.6, u = 0.3, ease = "out" },
				{ t = 0.5, f = -0.7, p = 0.06, ease = "in", k = -1 },
				{ t = 1 },
			},
		},
		strafeShot = {
			hit = 0.5,
			keys = {
				{ t = 0 },
				{ t = 0.3, s = 0.5, u = 0.35, r = -0.03, ease = "out" },
				{ t = 0.5, s = 0.9, p = 0.05, ease = "in", k = -1 },
				{ t = 1 },
			},
		},
		jumpShot = {
			hit = 0.5,
			keys = {
				{ t = 0 },
				{ t = 0.15, u = -0.08, k = -1.4 },
				{ t = 0.45, u = 1.1, ease = "out", k = 1.2 },
				{ t = 0.55, u = 1.1, p = 0.06 },
				{ t = 0.8, ease = "in", k = -1.6 },
				{ t = 1 },
			},
		},
		kneelShot = {
			hit = 0.5,
			keys = {
				{ t = 0 },
				{ t = 0.35, u = -0.12, p = -0.04, k = -1.5 },
				{ t = 0.5, u = -0.1, p = 0.06 },
				{ t = 1 },
			},
		},
		spinCast = {
			hit = 0.55,
			keys = {
				{ t = 0 },
				{ t = 0.5, u = 0.4, y = 1, ease = "out" },
				{ t = 0.6, u = 0.35, y = 1, p = 0.05 },
				{ t = 1, y = 1, ease = "in", k = -1 },
			},
		},
		-- ===== Heavy attacks (big monsters, bosses: no flips, ground shaking) =====
		heavySlam = {
			hit = 0.6,
			keys = {
				{ t = 0 },
				{ t = 0.4, u = 0.5, p = 0.07, ease = "out" },
				{ t = 0.6, f = 0.15, p = -0.08, ease = "in", k = -2.5, dust = true },
				{ t = 1 },
			},
		},
		heavyCharge = {
			hit = 0.55,
			keys = {
				{ t = 0 },
				{ t = 0.35, f = -0.25, p = 0.05, k = -1.2 },
				{ t = 0.55, f = 0.5, p = -0.08, ease = "in", dust = true },
				{ t = 0.75, f = 0.3 },
				{ t = 1 },
			},
		},
		heavyShot = {
			hit = 0.5,
			keys = {
				{ t = 0 },
				{ t = 0.4, p = 0.06, u = 0.1, ease = "out" },
				{ t = 0.5, p = -0.05, ease = "in", k = -1.5 },
				{ t = 1 },
			},
		},
		-- ===== The charge of a skill (lasts its wind-up) =====
		crouchTremble = {
			keys = {
				{ t = 0 },
				{ t = 0.2, u = -0.1, k = -1.5 },
				{ t = 0.35, u = -0.1, r = 0.02 },
				{ t = 0.5, u = -0.1, r = -0.02 },
				{ t = 0.65, u = -0.1, r = 0.02 },
				{ t = 0.8, u = -0.1, r = -0.02 },
				{ t = 1, k = 1.5 },
			},
		},
		floatTurn = {
			keys = {
				{ t = 0 },
				{ t = 0.8, u = 0.6, y = 0.75, ease = "out" },
				{ t = 1, y = 1, ease = "in", k = -1.5 },
			},
		},
		gather = {
			keys = {
				{ t = 0 },
				{ t = 0.5, u = -0.15, p = -0.04, k = -2 },
				{ t = 0.9, u = 0.12, p = 0.05, k = 2 },
				{ t = 1 },
			},
		},
		-- an ultimate: leaps high, hangs in the air, slams down as it goes off
		leapHang = {
			keys = {
				{ t = 0 },
				{ t = 0.25, u = -0.12, k = -2 },
				{ t = 0.55, u = 2.2, p = 0.05, ease = "out", k = 1.5 },
				{ t = 0.85, u = 2.35, p = -0.03 },
				{ t = 1, ease = "in", k = -3, dust = true },
			},
		},
		-- ===== The cast of a skill, by its kind =====
		thrust = {
			seconds = 0.45,
			keys = {
				{ t = 0 },
				{ t = 0.25, f = 0.35, p = -0.08, ease = "out", k = 1 },
				{ t = 1 },
			},
		},
		slamCast = {
			seconds = 0.55,
			keys = {
				{ t = 0 },
				{ t = 0.3, u = 0.5, ease = "out" },
				{ t = 0.45, ease = "in", k = -2.2, dust = true },
				{ t = 1 },
			},
		},
		raise = {
			seconds = 0.5,
			keys = {
				{ t = 0 },
				{ t = 0.35, u = 0.3, p = 0.06, ease = "out", k = 1.5 },
				{ t = 1, ease = "in" },
			},
		},
		healBloom = {
			seconds = 0.6,
			keys = {
				{ t = 0 },
				{ t = 0.45, u = 0.35, y = 1, ease = "out", k = 1.2 },
				{ t = 1, y = 1, ease = "in", k = -1 },
			},
		},
		-- ===== Dodges (layered on the side-step the fight draws) =====
		sideRoll = {
			seconds = 0.45,
			keys = {
				{ t = 0 },
				{ t = 0.5, u = 0.3, r = -0.5, ease = "out" },
				{ t = 1, r = -1, ease = "in", k = -1.2 },
			},
		},
		backFlip = {
			seconds = 0.55,
			keys = {
				{ t = 0 },
				{ t = 0.1, u = -0.05, k = -1.2 },
				{ t = 0.5, f = -0.6, u = 1.1, p = 0.5, ease = "out" },
				{ t = 0.85, f = -0.4, p = 1, ease = "in", k = -1.5 },
				{ t = 1, p = 1 },
			},
		},
		duck = {
			seconds = 0.4,
			keys = {
				{ t = 0 },
				{ t = 0.3, u = -0.15, k = -3 },
				{ t = 0.7, u = -0.12 },
				{ t = 1, k = 1.5 },
			},
		},
		hopOver = {
			seconds = 0.55,
			keys = {
				{ t = 0 },
				{ t = 0.5, f = 0.2, u = 1.3, p = -0.5, ease = "out" },
				{ t = 0.9, p = -1, ease = "in", k = -1.5 },
				{ t = 1, p = -1 },
			},
		},
		shuffle = {
			seconds = 0.45,
			keys = {
				{ t = 0 },
				{ t = 0.4, r = -0.04, u = 0.08, ease = "out" },
				{ t = 1, ease = "in", k = -1 },
			},
		},
		-- ===== Being hit =====
		flinch = {
			seconds = 0.35,
			keys = {
				{ t = 0 },
				{ t = 0.2, f = -0.1, p = 0.08, ease = "out" },
				{ t = 1 },
			},
		},
		leanSlide = {
			seconds = 0.5,
			keys = {
				{ t = 0 },
				{ t = 0.25, f = -0.35, p = 0.12, r = 0.04, ease = "out" },
				{ t = 1 },
			},
		},
		stagger = {
			seconds = 0.5,
			keys = {
				{ t = 0 },
				{ t = 0.3, p = 0.05, r = 0.02, ease = "out" },
				{ t = 1, k = -1 },
			},
		},
		-- thrown back in an arc, tumbling backward, a bounce, a moment on its back, then up again
		-- a rigged monster's knock-back: the root only slides it back with a hop and its bones fall on their back (the
		-- Knockdown clip), lie, and get up (GetUp), instead of the whole body turning over (Clips above)
		knockdown = {
			seconds = 2,
			keys = {
				{ t = 0 },
				{ t = 0.15, f = -0.6, u = 0.35, ease = "out" },
				{ t = 0.3, f = -1, ease = "in", k = -1.5, dust = true },
				{ t = 0.6, f = -1 },
				{ t = 0.9, f = -0.3 },
				{ t = 1 },
			},
		},
		tumble = {
			seconds = 1.3,
			keys = {
				{ t = 0 },
				{ t = 0.22, f = -0.8, u = 0.9, p = 0.5, ease = "out" },
				{ t = 0.4, f = -1.3, p = 1, ease = "in", k = -2, dust = true },
				{ t = 0.5, f = -1.5, u = 0.35, p = 1.15, ease = "out" },
				{ t = 0.6, f = -1.6, p = 1.25, ease = "in", k = -1.5 },
				{ t = 0.82, f = -1.6, p = 1.25 },
				{ t = 0.92, f = -0.8, u = 0.4, p = 1.05, ease = "out" },
				{ t = 1, p = 1, ease = "in", k = -1 },
			},
		},
		tumbleTwice = {
			seconds = 1.5,
			keys = {
				{ t = 0 },
				{ t = 0.25, f = -1, u = 1.2, p = 0.9, ease = "out" },
				{ t = 0.42, f = -1.5, p = 2, ease = "in", k = -2, dust = true },
				{ t = 0.52, f = -1.7, u = 0.3, p = 2.15, ease = "out" },
				{ t = 0.62, f = -1.8, p = 2.25, ease = "in", k = -1.5 },
				{ t = 0.84, f = -1.8, p = 2.25 },
				{ t = 0.93, f = -0.9, u = 0.4, p = 2.05, ease = "out" },
				{ t = 1, p = 2, ease = "in", k = -1 },
			},
		},
		-- ===== Moving round the field (layered on the hop to the new place) =====
		dashIn = {
			keys = {
				{ t = 0 },
				{ t = 0.2, p = -0.08, u = 0.1 },
				{ t = 0.8, p = -0.08, u = 0.1 },
				{ t = 1, k = -1.2 },
			},
		},
		flankHop = {
			keys = {
				{ t = 0 },
				{ t = 0.25, u = 0.5, r = -0.04, ease = "out" },
				{ t = 0.5, ease = "in", k = -1 },
				{ t = 0.75, u = 0.5, r = -0.04, ease = "out" },
				{ t = 1, ease = "in", k = -1 },
			},
		},
		retreatHop = {
			keys = {
				{ t = 0 },
				{ t = 0.4, u = 0.6, p = 0.08, ease = "out" },
				{ t = 0.85, ease = "in", k = -1.2 },
				{ t = 1 },
			},
		},
		-- on its toes while its next blow comes: a hop out to the side and back
		readyHop = {
			seconds = 0.7,
			keys = {
				{ t = 0 },
				{ t = 0.25, s = 0.35, u = 0.35, ease = "out" },
				{ t = 0.5, s = 0.5, ease = "in", k = -1 },
				{ t = 0.75, s = 0.2, u = 0.3, ease = "out" },
				{ t = 1, ease = "in", k = -1 },
			},
		},
		-- ===== Victory =====
		cheerFlip = {
			seconds = 0.8,
			keys = {
				{ t = 0 },
				{ t = 0.12, u = -0.08, k = -1.5 },
				{ t = 0.5, u = 1.4, p = -0.5, ease = "out", k = 1.5 },
				{ t = 0.88, p = -1, ease = "in", k = -2 },
				{ t = 1, p = -1 },
			},
		},
		cheerSpin = {
			seconds = 0.75,
			keys = {
				{ t = 0 },
				{ t = 0.12, u = -0.08, k = -1.5 },
				{ t = 0.5, u = 1.2, y = 0.5, ease = "out" },
				{ t = 0.88, y = 1, ease = "in", k = -2 },
				{ t = 1, y = 1 },
			},
		},
		cheerTwirl = {
			seconds = 0.8,
			keys = {
				{ t = 0 },
				{ t = 0.5, u = 1.1, r = -0.5, ease = "out" },
				{ t = 0.88, r = -1, ease = "in", k = -2 },
				{ t = 1, r = -1 },
			},
		},
	},

	-- Which moves a fighter picks from (never the same one twice running): attacks by the weapon it holds (a slime
	-- without one, or a monster: melee or shot by its way), the rest light or heavy by its weight.
	Picks = {
		attack = {
			sword = { "lungeCut", "leapSlam", "spinCut", "dashThrough", "risingCut", "doubleHop" },
			shield = { "shieldBash", "lungeCut", "leapSlam", "doubleHop" },
			bow = { "backStepShot", "strafeShot", "jumpShot", "kneelShot" },
			focus = { "spinCast", "strafeShot", "jumpShot", "kneelShot" },
			staff = { "spinCast", "kneelShot", "backStepShot" },
			kit = { "jumpShot", "backStepShot", "strafeShot", "kneelShot" },
			melee = { "lungeCut", "leapSlam", "spinCut", "dashThrough", "risingCut", "doubleHop" },
			shot = { "backStepShot", "strafeShot", "jumpShot", "kneelShot" },
			heavy = { "heavySlam", "heavyCharge", "lungeCut" },
			heavyShot = { "heavyShot", "kneelShot" },
		},
		charge = { light = { "crouchTremble", "floatTurn", "gather" }, heavy = { "crouchTremble", "gather" } },
		ultimate = { light = { "leapHang" }, heavy = { "leapHang" } },
		cast = {
			single = { "thrust" },
			all = { "slamCast" },
			team = { "raise" },
			heal = { "healBloom" },
		},
		dodge = { light = { "sideRoll", "backFlip", "duck", "hopOver" }, heavy = { "shuffle", "duck" } },
		hit = { light = { "flinch", "leanSlide" }, heavy = { "stagger" } },
		-- (`rigged`: a light monster with bone clips falls and gets up by its bones)
		knock = { light = { "tumble", "tumbleTwice" }, heavy = { "stagger" }, rigged = { "knockdown" } },
		cheer = { light = { "cheerFlip", "cheerSpin", "cheerTwirl" }, heavy = { "cheerSpin" } },
	},
}
