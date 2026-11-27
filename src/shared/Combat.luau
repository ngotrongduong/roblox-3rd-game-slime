--!strict
-- A fight between two sides, pure and seeded: the original's formulas (docs/reference/02-battle.md §8). Every fight of the
-- game (the Slime Dungeon, the camps, the Arena) runs in the positional mode (Combat.new's `moves`, the owner, 2026-11-13:
-- one equipment system, the same fight everywhere), where fighters walk into reach before they aim; without it (the
-- tools' and tests' quick fights) a hit lands when its cooldown ends, wherever the fighters are.
-- A slime with a weapon fights by its class (docs/WEAPONS.md, Config.Classes): its own beat, reach, plain blow and
-- skills on independent cooldowns in seconds; a slime without one is a Brawler and fights by its role, as before.
local Config = if script then require(script.Parent.Config) else require("./Config")
local Rng = if script then require(script.Parent.Rng) else require("./Rng")
local Classes = if script then require(script.Parent.Classes) else require("./Classes")

type Rng = typeof(Rng.new(0))
-- A boss's area special (kind "area", docs/WEAPONS.md §5e) is fixed on the ground as its charge begins: one part (a spot
-- each for "spots"), each at (x, z) facing (dx, dz); `on` the foe a spot was put under (struck alone in a fight with no
-- places). Its sizes are its skill's (`key`).
export type Part = { x: number, z: number, dx: number, dz: number, on: string?, beside: boolean? }
export type Zone = { key: string, shape: string, parts: { Part } }
export type Unit = {
	id: string,
	side: string,
	attack: number,
	defence: number,
	speed: number,
	hp: number,
	maxHp: number,
	cooldown: number,
	target: Unit?,
	-- the coming blow has been announced (an "aim" event, WindupSeconds or its special's `windup` before it lands)
	aimed: boolean,
	-- how it fights: a slime's role (Combat.role) or class, a zombie's kind
	role: string,
	class: string?,
	tier: number?,
	row: string,
	-- a monster's rank in the dungeon (`boss`, `miniboss`, ...): bosses shrug off stuns, mini-bosses mostly
	rank: string,
	-- blows struck so far (every Skills[role].every-th is its skill), and whether the coming one is
	blows: number,
	skillNext: boolean,
	-- its specials (keys of Config.Combat.Skills) taken in turn, how many have been struck, the key of the coming one,
	-- and how many times a healer has mended (a mend special comes on its heal turns, not its blows)
	skills: { string },
	-- a classed unit's weapon skills in slot order (Config.Smithy.Gear[id].skills): slot 1 the shared Common skill, the
	-- last of a 4-long list its ultimate; empty for a Brawler or a monster
	kit: { string },
	specials: number,
	skillKey: string,
	mends: number,
	-- when its last wind-up special began, and whether one came too early and waits for the next blow (SpecialGap)
	specialAt: number,
	owed: boolean,
	-- a monster whose specials carry a `cooldown` picks them by the fight (chosenKey); the ground its coming area special
	-- has fixed, while it winds up
	picks: boolean,
	zone: Zone?,
	-- a guard covers its team-mates until this many seconds into the fight, its defence times guardMul meanwhile
	guardUntil: number,
	guardMul: number,
	-- stung slow: until this many seconds into the fight its beat runs at (1 - slowBy) speed
	slowUntil: number,
	slowBy: number,
	-- the moments the stuns that counted landed (StunWindow), and when a mini-boss may be stunned again
	stuns: { number },
	stunFree: number,
	-- effects by kind (Config.Classes.Effects), the strongest only, each until its end
	effects: { [string]: { value: number, untilAt: number } },
	-- taunted: it must go for `tauntBy` until tauntUntil; it cannot be taunted again before tauntFree
	tauntBy: Unit?,
	tauntUntil: number,
	tauntFree: number,
	-- a class skill's next ready second, keyed by skill (separate clocks even for one class)
	skillReady: { [string]: number },
	-- a timed barrier absorbs damage before health; its remaining value never stacks with a new one
	barrier: number,
	barrierUntil: number,
	-- Legendary counters and a delayed Arcane Barrage echo (the original foes, not a fresh area)
	lastStandUsed: number,
	momentumAt: number,
	plainArrows: number,
	echo: { at: number, key: string, targets: { Unit }, weight: number }?,
	stunnedUntil: number,
	hopReady: number,
	interceptReady: number,
	-- falling back to its Healer, low on health (Config.Classes.Stand.Retreat)
	retreating: boolean,
	-- when a classed fighter next looks again at whom to strike (Config.Classes.Aim)
	rethinkAt: number,
	-- positional mode only (Fight.moves): where it stands (flat, studs from the arena's middle), the place round its
	-- target it walks to (its angle round the target, and whose), whether it was walking last step, and when its
	-- walk was last sent
	x: number,
	z: number,
	slotAngle: number,
	slotOf: string,
	walking: boolean,
	sentAt: number,
	-- monster system V2 (Config.Dungeon): a walking pace and a beat that an elite's Swift or a bomber's rush change; a
	-- Warded elite's shield (`ward` its full size, `wardBack` the quiet seconds it takes to come back, `hurtAt` the last blow
	-- it took); a Volatile elite's burst on death; a splitter's passive (`splitKey` its skill, "" when it has none or has
	-- used it, `splitAt` when its wind-up ends, 0 outside one); a split copy
	moveMul: number,
	beatMul: number,
	ward: number,
	wardBack: number,
	hurtAt: number,
	boom: { radius: number, factor: number }?,
	splitKey: string,
	splitAt: number,
	copy: boolean,
	-- a boss's phases by health (its def's `phases`, Config.Dungeon.Phases), how many it has passed, when it joined and
	-- whether it is enraged (Config.Dungeon.Enrage)
	phases: { any },
	phase: number,
	joinedAt: number,
	enraged: boolean,
	-- a world boss (Config.Raid: King Goo; it counts as a boss for stuns and slows, is in a frenzy instead of enraged and
	-- takes its court with it as it falls), its def, whether it stands still (`stand`: it never walks and its blow reaches
	-- the whole field), the seconds between two of its specials once a phase set them (nil: BossSkillGap), its specials'
	-- cooldown factor (a frenzy's), the def it needs alive for its shell (the shell breaks when that one falls), the def a
	-- phase wants to call while the court is full, and whether its court has already fallen with it
	world: boolean,
	defId: string,
	still: boolean,
	-- how far its skin is from its middle when it is far bigger than a fighter (its def's `girth`, studs; 0 for all the
	-- others): distances to it are measured to its skin, so its foes stand and strike outside its body
	girth: number,
	skillGap: number?,
	cdMul: number,
	shellNeeds: string?,
	calling: string?,
	courtGone: boolean,
	-- worn Head/Charm passives (keys of Config.Classes.Passives) and when each last went off (hard_hat, second_wind: once;
	-- executioner: its 1 s event throttle; bramble_ward: when the next shield is due)
	passives: { [string]: boolean },
	passiveAt: { [string]: number },
}
-- `open`: more foes are still to come (the dungeon's queue), so the fight does not end when the foes in it are down; a
-- squad wiped out ends it all the same. `radius`: in the positional mode, how far from the middle anyone may hop.
-- `fade`: heals weaken as the fight drags on (the Arena's, Config.Classes.HealFade).
export type Fight = {
	units: { Unit },
	rng: Rng,
	seconds: number,
	winner: string?,
	open: boolean?,
	fair: boolean?,
	moves: boolean?,
	radius: number?,
	fade: boolean?,
	-- The last ultimate announcement on each side, independent of the other side.
	ultimateAt: { [string]: number },
	-- Tactics only change free target selection; the foe side remains Balanced.
	tactics: { [string]: string },
	-- the binders' puddles standing now
	puddles: { { owner: Unit, x: number, z: number, untilAt: number, key: string } },
	-- area specials let go and still on their way: each part lands `at` seconds into the fight
	strikes: { { owner: Unit, key: string, part: Part, at: number } },
	-- the pools an area special with `linger` left where it landed: they bite every `tick` seconds until `untilAt`
	pools: { { owner: Unit, key: string, part: Part, untilAt: number, nextAt: number } },
}
-- `skill` is the way of fighting whose skill struck (a key of Config.Combat.Skills); a new `cast` event starts each
-- Uncommon, Epic or Mythic skill; `amount` on a hit is health damage, and `absorbed` is barrier damage.
-- `n` the blow's number in a
-- several-blow skill; `splash` a blow that struck beside the target; `guard` the guard that took a blow aimed elsewhere;
-- `ranged` a blow from a fighter that keeps its distance; `slow` a sting that slowed its target; `melt` a blow that
-- melted its target's armour. A "heal" event carries the health given back in `amount`. A "move" event (positional mode
-- only) says a fighter walks: it stands at (x, z) and goes to (tx, tz), which it reaches in `seconds`; `dash` a Warrior's
-- rush, `hop` a Ranger's or Mage's jump away. A "taunt" event: `from` taunted `to`. A "status" event: a lasting effect
-- (`status`: taunted, shielded, melted, slowed, stunned, guarded) is on `to` for `seconds` from now, put on by `from`
-- with `skill`; sent each time it is put on or renewed, so the client can show it as long as it lasts.
export type Event = {
	kind: string,
	from: string?,
	to: string,
	amount: number?,
	absorbed: number?,
	crit: boolean?,
	skill: string?,
	n: number?,
	splash: boolean?,
	guard: string?,
	ranged: boolean?,
	slow: boolean?,
	melt: boolean?,
	x: number?,
	z: number?,
	tx: number?,
	tz: number?,
	seconds: number?,
	dash: boolean?,
	hop: boolean?,
	-- a "move" a boss's special makes: a foe thrown or tossed in an arc this many studs high, or a charge (0)
	arc: number?,
	status: string?,
	trait: string?,
	echo: boolean?,
	-- "burst" (a bomber's or a Volatile elite's) and "puddle": where it is (x, z), `radius` wide, and for a puddle `seconds`
	-- long; a "split" lists its `copies` { id, x, z, hp }
	radius: number?,
	copies: { { id: string, x: number, z: number, hp: number } }?,
	-- an area special's fixed ground: on its "aim" (the charge) and its "release" (`seconds` its flight)
	zone: Zone?,
	-- a boss's "phase": the one it passed and the def it calls, or `enraged`
	phase: number?,
	summon: string?,
	enraged: boolean?,
	-- a world boss's "phase": `frenzy` (it is enraged by Config.Raid.Frenzy), `called` (this one only calls its `summon`,
	-- the phase itself was announced before: nothing to show but the monster); a "status" of `warded` that ends with
	-- `broken` says its shell broke because the monster it needed fell
	frenzy: boolean?,
	called: boolean?,
	broken: boolean?,
}
-- `maxHp` is the full health when the fighter starts wounded (hp below it); left out, hp is the full health.
-- `role` is a slime's way of fighting (Combat.role), `kind` a zombie's kind; either sets whom it goes for.
export type Fighter = {
	id: string,
	attack: number,
	defence: number,
	speed: number,
	hp: number,
	maxHp: number?,
	role: string?,
	class: string?,
	tier: number?,
	kind: string?,
	row: string?,
	-- its specials (keys of Config.Combat.Skills), taken in turn; left out, { role } when the role has a skill
	skills: { string }?,
	-- where it starts in the positional mode (flat, from the arena's middle)
	x: number?,
	z: number?,
	-- a monster's elite affix (Config.Dungeon.Elite) and whether it is a split copy
	affix: string?,
	copy: boolean?,
	-- the passives of the Head and Charm it wears (Gear.passives)
	passives: { string }?,
}

-- How a blow counts its target's armour: `magic` at MagicDefence, `ignore` a share of it not at all.
type How = { magic: boolean?, ignore: number? }

local Combat = {}

-- How fast a fighter walks, in studs a second, from its SPD (Config.Dungeon.Move); a monster (`foe`) FoeGain times that.
function Combat.walkSpeed(speed: number, foe: boolean?): number
	local m = Config.Dungeon.Move
	return math.min(m.MaxStuds, m.BaseStuds + m.PerSpeed * math.max(0, speed)) * (if foe then m.FoeGain else 1)
end

-- `magic` counts the defence at Config.Classes.MagicDefence (magic slips past part of armour).
function Combat.damage(raw: number, defence: number, magic: boolean?): number
	local c = Config.Combat
	if magic then
		defence *= Config.Classes.MagicDefence
	end
	local reduction = math.min(c.DefenceCap, defence / (defence + c.DefenceK))
	-- (not rounded as in the original: at the low stats here, rounding made one level up double the damage)
	return math.max(c.MinDamage, raw * c.DamageScale * (1 - reduction))
end

-- A class heal: `factor` times what the healer's own blow would take off a slime as strong as itself (its attack at the
-- damage weight, through armour the size of its attack), so heals keep pace with blows at every level.
function Combat.healAmount(attack: number, factor: number): number
	return Combat.damage(attack, attack) * factor
end

function Combat.cooldown(speed: number): number
	local c = Config.Combat
	return math.max(c.MinCooldown, 1 / (1 + math.max(0, speed) * c.CooldownPerSpeed))
end

-- How a slime fights, from its strongest stat (hp counted per level, as Stats.level does); a tie is settled by the
-- slime's seed, so even starters with equal stats fight in different ways.
function Combat.role(fighter: Fighter, seed: number): string
	local values = {
		attack = fighter.attack,
		defence = fighter.defence,
		speed = fighter.speed,
		hp = (fighter.maxHp or fighter.hp) / Config.Stats.HpPerLevel,
	}
	local best = -math.huge
	local tied: { string } = {}
	for _, key in Config.Combat.Roles do
		local value = values[key]
		if value > best + 1e-9 then
			best = value
			tied = { key }
		elseif math.abs(value - best) <= 1e-9 then
			table.insert(tied, key)
		end
	end
	return tied[math.floor(math.abs(seed)) % #tied + 1]
end

-- The class numbers of a unit (Config.Classes.Kinds), nil for a Brawler or a monster.
local function kindOf(u: Unit): any
	return if u.class then (Config.Classes.Kinds :: any)[u.class] else nil
end

-- Passive traits belong only to Legendary weapons, never to a lower-tier class or monster.
local function traitOf(u: Unit): any
	return if u.class and (u.tier or 1) >= 5 then (Config.Classes.Traits :: any)[u.class] else nil
end

-- (each fighter opens at its own moment: a team that strikes all at once reads as one body, not four slimes)
local function unit(fighter: Fighter, side: string, rng: Rng, joinedAt: number?): Unit
	local c = Config.Combat
	local role = fighter.role or fighter.kind or ""
	-- (each counts its blows from its own start, so fighters of one kind do not strike their skills all together)
	local given: { string } = fighter.skills or {}
	if not fighter.skills and (c.Skills :: any)[role] then
		given = { role }
	end
	-- (a splitter's skill is a passive: it is not taken in turn, Combat.step divides the unit when its health is low)
	local list: { string } = {}
	local splitKey = ""
	for _, key in given do
		local passive = (c.Skills :: any)[key]
		if passive and passive.kind == "split" then
			splitKey = key
		else
			table.insert(list, key)
		end
	end
	local s = (c.Skills :: any)[list[1] or ""]
	local elite = if fighter.affix then (Config.Dungeon.Elite :: any)[fighter.affix] else nil
	local maxHp = fighter.maxHp or fighter.hp
	local ward = if elite and elite.shield then maxHp * elite.shield else 0
	-- (a special picked by the fight, by its cooldown, has no `every`)
	local start = if s and s.every then math.floor(rng:next() * s.every) else 0
	local isMend = s ~= nil and s.kind == "mend"
	local passives: { [string]: boolean } = {}
	local worn: { string } = fighter.passives or {}
	for _, key in worn do
		passives[key] = true
	end
	-- (a class skill's first use comes part of its cooldown in, so a fight does not open with six skills at once)
	local kind = if fighter.class then (Config.Classes.Kinds :: any)[fighter.class] else nil
	local ready: { [string]: number } = {}
	-- (a world boss holds still through his entrance, Config.Raid.Intro: no blow and no special before it ends)
	local hold = if (fighter :: any).defRole == "worldboss" then Config.Raid.Intro else 0
	-- (a monster's specials with a `cooldown` are picked by the fight, each first ready part of its cooldown in)
	local picks = false
	if not kind then
		for _, key in list do
			local special = (c.Skills :: any)[key]
			if special and special.cooldown then
				picks = true
				ready[key] = (joinedAt or 0) + hold + c.OpeningCooldown + special.cooldown * Config.Classes.OpeningShare
			end
		end
	end
	-- (its weapon's skills: one gear a class and tier, so the pair names them; a tempered twin wears its plain piece's)
	local weapon = if kind then Classes.handOf(fighter.class, fighter.tier or 1) else nil
	-- (a `kit` on the fighter replaces the list, read loosely like `defRole`: the rules tests' own kits)
	local kit: { string } = (fighter :: any).kit or (if weapon then (Config.Smithy.Gear :: any)[weapon].skills else {})
	if kind then
		for _, key in kit do
			local skill = (c.Skills :: any)[key]
			ready[key] = if skill.ultimate
				then (joinedAt or 0) + skill.first
				else c.OpeningCooldown + skill.cooldown * Config.Classes.OpeningShare
		end
	end
	return {
		id = fighter.id,
		side = side,
		attack = fighter.attack,
		defence = fighter.defence,
		speed = fighter.speed,
		hp = fighter.hp,
		maxHp = fighter.maxHp or fighter.hp,
		cooldown = hold + c.OpeningCooldown + rng:next() * c.OpeningSpread,
		aimed = false,
		role = role,
		class = fighter.class,
		tier = fighter.tier,
		row = if fighter.row and table.find(Config.Classes.Rows.Order, fighter.row)
			then fighter.row
			else (if fighter.class then (Config.Classes.Rows.Default :: any)[fighter.class] else nil)
				or Config.Classes.Rows.Brawler,
		-- (a dungeon monster's `defRole`, Dungeon.monster; read loosely so the fighter types elsewhere need not carry it)
		rank = if (fighter :: any).defRole == "worldboss" then "boss" else (fighter :: any).defRole or "",
		blows = if isMend then 0 else start,
		skillNext = false,
		skills = list,
		kit = kit,
		specials = 0,
		skillKey = "",
		mends = if isMend then start else 0,
		specialAt = -math.huge,
		owed = false,
		picks = picks,
		zone = nil,
		guardUntil = 0,
		guardMul = 1,
		slowUntil = 0,
		slowBy = 0,
		stuns = {},
		stunFree = 0,
		effects = {},
		tauntBy = nil,
		tauntUntil = 0,
		tauntFree = 0,
		skillReady = ready,
		-- (a Warded elite starts behind its shield; it has no end of its own)
		barrier = ward,
		barrierUntil = if ward > 0 then math.huge else 0,
		lastStandUsed = 0,
		momentumAt = -math.huge,
		plainArrows = 0,
		echo = nil,
		stunnedUntil = 0,
		hopReady = 0,
		interceptReady = 0,
		retreating = false,
		rethinkAt = 0,
		x = fighter.x or 0,
		z = fighter.z or 0,
		slotAngle = 0,
		slotOf = "",
		walking = false,
		sentAt = 0,
		moveMul = (if elite and elite.move then elite.move else 1) * (if s and s.kind == "bomb" then s.rush else 1),
		beatMul = if elite and elite.attackSpeed then elite.attackSpeed else 1,
		ward = ward,
		wardBack = if elite and elite.back then elite.back else 0,
		hurtAt = -math.huge,
		boom = if elite and elite.radius then { radius = elite.radius, factor = elite.factor } else nil,
		splitKey = splitKey,
		splitAt = 0,
		copy = fighter.copy == true,
		phases = (fighter :: any).phases or {},
		phase = 0,
		joinedAt = joinedAt or 0,
		enraged = false,
		world = (fighter :: any).defRole == "worldboss",
		defId = (fighter :: any).defId or "",
		still = (fighter :: any).stand ~= nil,
		girth = (fighter :: any).girth or 0,
		skillGap = nil,
		cdMul = 1,
		shellNeeds = nil,
		calling = nil,
		courtGone = false,
		passives = passives,
		passiveAt = {
			bramble_ward = if passives.bramble_ward
				then (joinedAt or 0) + Config.Classes.Passives.bramble_ward.every
				else nil,
			-- (the always-on Charms are shown once, as the wearer joins: quietStep)
			shown = if passives.lucky_twig or passives.swift_hands then joinedAt or 0 else nil,
		} :: { [string]: number },
	}
end

-- `moves` turns on the positional mode (every fight of the game): each fighter has a place and walks toward its target at
-- Combat.walkSpeed until it is in reach (Config.Dungeon.Move), and neither aims nor strikes before. Off, a blow lands when
-- its cooldown ends, wherever the fighters are. `radius` bounds the hops of the positional mode.
function Combat.new(
	squad: { Fighter },
	foes: { Fighter },
	rng: Rng,
	opts: {
		fair: boolean?,
		moves: boolean?,
		radius: number?,
		fade: boolean?,
		tactics: { [string]: string }?,
	}?
): Fight
	local units: { Unit } = {}
	for _, fighter in squad do
		table.insert(units, unit(fighter, "squad", rng))
	end
	for _, fighter in foes do
		table.insert(units, unit(fighter, "foe", rng))
	end
	return {
		units = units,
		rng = rng,
		seconds = 0,
		fair = if opts then opts.fair else nil,
		moves = if opts then opts.moves else nil,
		radius = if opts then opts.radius else nil,
		fade = if opts then opts.fade else nil,
		ultimateAt = { squad = -math.huge, foe = -math.huge },
		tactics = {
			squad = if opts
					and opts.tactics
					and opts.tactics.squad
					and table.find(Config.Classes.Tactics.Order, opts.tactics.squad)
				then opts.tactics.squad
				else "balanced",
			foe = "balanced",
		},
		puddles = {},
		strikes = {},
		pools = {},
	}
end

-- A fighter joins a fight that is going on (the dungeon's next monster): it opens at its own moment, as at the start.
-- A fight that has a winner is over; nobody joins it.
function Combat.add(fight: Fight, fighter: Fighter, side: string): Unit?
	if fight.winner then
		return nil
	end
	local joined = unit(fighter, side, fight.rng, fight.seconds)
	table.insert(fight.units, joined)
	return joined
end

-- (skin to skin: a big body's `girth` is taken off)
local function distance(a: Unit, b: Unit): number
	return math.max(0, math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2) - a.girth - b.girth)
end

-- Whether `b` is within `studs` of `a`: always outside the positional mode, where nobody has a place.
local function within(fight: Fight, a: Unit, b: Unit, studs: number): boolean
	return not fight.moves or (a.x - b.x) ^ 2 + (a.z - b.z) ^ 2 <= (studs + a.girth + b.girth) ^ 2
end

-- ===== Effects and stuns (docs/WEAPONS.md §2) =====

-- The share an effect of this kind has on the unit now (its cap at most), 0 when it has none.
local function effectOf(fight: Fight, u: Unit, kind: string): number
	local e = u.effects[kind]
	if e and e.untilAt > fight.seconds then
		return math.min(e.value, (Config.Classes.Effects :: any)[kind])
	end
	return 0
end

-- A lasting effect shows on the one it is on: the "status" event (Event) that says so, when there are events to send.
local function status(events: { Event }?, from: Unit?, u: Unit, name: string, seconds: number, key: string?)
	if events and seconds > 0 then
		local by = if from then from.id else nil
		table.insert(events, { kind = "status", from = by, to = u.id, status = name, seconds = seconds, skill = key })
	end
end

-- (the strongest only: a weaker one while a stronger lasts does nothing; as strong or stronger renews it) True when it
-- was put on.
local function addEffect(fight: Fight, u: Unit, kind: string, value: number, seconds: number): boolean
	local e = u.effects[kind]
	if e and e.untilAt > fight.seconds and e.value > value then
		return false
	end
	u.effects[kind] = { value = value, untilAt = fight.seconds + seconds }
	return true
end

-- All barriers use the same strongest-only rule, including Overflow and Ward.
local function giveBarrier(
	fight: Fight,
	from: Unit,
	mate: Unit,
	amount: number,
	seconds: number,
	events: { Event },
	key: string
)
	if amount > 0 and (mate.barrierUntil <= fight.seconds or amount >= mate.barrier) then
		mate.barrier, mate.barrierUntil = amount, fight.seconds + seconds
		status(events, from, mate, "warded", seconds, key)
	end
end

-- All health damage, including redirected blows, must pass through this one Legendary last-stand check.
local function takeHealth(_fight: Fight, u: Unit, amount: number): boolean
	local trait = traitOf(u)
	if trait and trait.key == "last_stand" and u.lastStandUsed < trait.uses and amount >= u.hp and u.hp > 0 then
		u.hp = trait.left
		u.lastStandUsed += 1
		return true
	end
	u.hp = math.max(0, u.hp - amount)
	return false
end

-- The Taunt action is declared after its target selector, but Last Stand can trigger inside blow().
local afterLastStand: ((Fight, Unit, { Event }) -> ())? = nil
local hawkeyeFollowup: ((Fight, Unit, Unit, number, { Event }) -> ())? = nil
-- A burst of `radius` studs at (cx, cz): every living foe of `from` inside takes `factor` times its attack (a bomber's, a
-- Volatile elite's). Defined after blow, which a Volatile death calls it from.
local explode: (Fight, Unit, number, number, number, number, string, { Event }) -> () = nil :: any

-- Class slows share one cap and never replace a stronger live slow; monster stings still use their original rules.
local function classSlow(
	fight: Fight,
	u: Unit,
	share: number,
	seconds: number,
	events: { Event },
	from: Unit,
	key: string
): boolean
	local K = Config.Classes
	local capped = math.min(share, if u.rank == "boss" then K.SlowCapBoss else K.SlowCap)
	if u.slowUntil > fight.seconds and u.slowBy > capped then
		return false
	end
	u.slowUntil, u.slowBy = fight.seconds + seconds, capped
	status(events, from, u, "slowed", seconds, key)
	return true
end

-- Every stun that knocks a unit off its beat goes through here: within StunWindow the 1st counts full, the next ones by
-- StunSteps, then none until older ones age out. A boss is never stunned; a mini-boss MiniStunCap at most, then free.
-- With `events`, a stun that counted says so ("stunned", as long as it holds the unit off its beat).
function Combat.stun(fight: Fight, u: Unit, seconds: number, events: { Event }?, from: Unit?, key: string?)
	local K = Config.Classes
	if seconds <= 0 or u.rank == "boss" then
		return
	end
	if u.rank == "miniboss" then
		if fight.seconds < u.stunFree then
			return
		end
		local effective = math.min(seconds, K.MiniStunCap) * (1 - effectOf(fight, u, "steady"))
		u.cooldown += effective
		u.stunnedUntil = math.max(u.stunnedUntil, fight.seconds + effective)
		u.stunFree = fight.seconds + K.MiniStunFree
		status(events, from, u, "stunned", effective, key)
		return
	end
	local kept: { number } = {}
	for _, at in u.stuns do
		if fight.seconds - at < K.StunWindow then
			table.insert(kept, at)
		end
	end
	local share = K.StunSteps[#kept + 1] or 0
	if share > 0 then
		local effective = seconds * share * (1 - effectOf(fight, u, "steady"))
		u.cooldown += effective
		u.stunnedUntil = math.max(u.stunnedUntil, fight.seconds + effective)
		table.insert(kept, fight.seconds)
		status(events, from, u, "stunned", effective, key)
	end
	u.stuns = kept
end

-- ===== Whom it goes for =====

local function pullOf(u: Unit): number
	local kind = kindOf(u)
	return (Config.Combat.Pull :: any)[u.role] or (if kind then kind.pull else nil) or 1
end

-- Focus followers ask the leader through targetOf, which is defined after pick; the leader itself never recurses.
local targetOf: (Fight, Unit) -> Unit?

-- The first live Warrior leads, else the first Guardian, else highest attack (first in team order wins ties).
local function leaderOf(fight: Fight, side: string): Unit?
	local warrior: Unit? = nil
	local guardian: Unit? = nil
	local strongest: Unit? = nil
	for _, mate in fight.units do
		if mate.side == side and mate.hp > 0 then
			if not strongest or mate.attack > strongest.attack then
				strongest = mate
			end
			if not warrior and mate.class == "warrior" then
				warrior = mate
			elseif not guardian and mate.class == "guardian" then
				guardian = mate
			end
		end
	end
	return warrior or guardian or strongest
end

-- A threatening foe has committed to someone currently in a middle or back row.
local function backlineThreat(fight: Fight, fighter: Unit): Unit?
	if fight.tactics[fighter.side] ~= "protect" then
		return nil
	end
	if fighter.class ~= "warrior" and fighter.class ~= "guardian" then
		return nil
	end
	local nearest: Unit? = nil
	local best = math.huge
	for _, foe in fight.units do
		local prey = foe.target
		if
			foe.side ~= fighter.side
			and foe.hp > 0
			and prey
			and prey.hp > 0
			and prey.side == fighter.side
			and (prey.row == "middle" or prey.row == "back")
		then
			local d = if fight.moves then distance(fighter, foe) else 0
			if d < best then
				nearest, best = foe, d
			end
		end
	end
	return nearest
end

-- How near a fighter must be its target to strike (defined with the walking, below).
local reachOf: (Unit) -> number

-- How much a classed fighter wants to strike this foe (Config.Classes.Aim): the higher, the better.
local function aimScore(fight: Fight, u: Unit, foe: Unit): number
	local A = Config.Classes.Aim
	local w = (A.Weights :: any)[u.class or ""] or {}
	local score = 1 - A.Near * math.max(0, distance(u, foe) - reachOf(u))
	if w.low then
		score += w.low * (1 - foe.hp / math.max(foe.maxHp, 1e-6))
	end
	local prey = foe.target
	if prey and prey.hp > 0 and prey.side == u.side then
		if w.hunts and prey.class and (Config.Classes.Squishy :: any)[prey.class] then
			score += w.hunts
		end
		if w.me and prey == u then
			score += w.me
		end
		-- (help for a team-mate; a fighter under attack itself has `me`)
		if w.hurt and prey ~= u and prey.hp < prey.maxHp * A.HurtBelow then
			score += w.hurt
		end
		if w.mobbed and prey ~= u then
			local on = 0
			for _, other in fight.units do
				if other.side == foe.side and other.hp > 0 and other.target == prey then
					on += 1
				end
			end
			if on >= A.MobCount then
				score += w.mobbed
			end
		end
	end
	if w.heals and ((Config.Combat.Heals :: any)[foe.role] or foe.class == "healer") then
		score += w.heals
	end
	if w.ranged and reachOf(foe) > Config.Classes.Stand.MeleeReach then
		score += w.ranged
	end
	if w.armour then
		score += w.armour * foe.defence / (foe.defence + A.ArmourK)
	end
	if w.crowd then
		for _, other in fight.units do
			if
				other ~= foe
				and other.side == foe.side
				and other.hp > 0
				and (other.x - foe.x) ^ 2 + (other.z - foe.z) ^ 2 <= A.CrowdStuds * A.CrowdStuds
			then
				score += w.crowd
			end
		end
	end
	if u.class == "warrior" then
		local cx, cz, n = 0, 0, 0
		for _, mate in fight.units do
			if mate.side == u.side and mate.hp > 0 then
				cx += mate.x
				cz += mate.z
				n += 1
			end
		end
		local far = math.sqrt((foe.x - cx / n) ^ 2 + (foe.z - cz / n) ^ 2)
		score -= A.LeashCost * math.max(0, far - A.Leash)
	end
	return score
end

-- The living foe a classed fighter scores highest, or nil.
local function bestFoe(fight: Fight, u: Unit): Unit?
	local best: Unit? = nil
	local top = -math.huge
	for _, foe in fight.units do
		if foe.side ~= u.side and foe.hp > 0 then
			local score = aimScore(fight, u, foe)
			if score > top then
				best, top = foe, score
			end
		end
	end
	return best
end

-- Whom a fighter goes for, by its way of fighting (Config.Combat.Aims): the one with the least health left, the one that
-- hits hardest, or anyone, though a guard draws more of the blows (Config.Combat.Pull). A Guardian goes first for the
-- nearest foe that is after a squishy team-mate.
local function pick(fight: Fight, attacker: Unit): Unit?
	local c = Config.Combat
	local alive: { Unit } = {}
	for _, other in fight.units do
		if other.side ~= attacker.side and other.hp > 0 then
			table.insert(alive, other)
		end
	end
	if #alive == 0 then
		return nil
	end
	local threatened = backlineThreat(fight, attacker)
	if threatened then
		return threatened
	end
	if attacker.class == "guardian" then
		local best: Unit? = nil
		local bestD = math.huge
		for _, other in alive do
			local prey = other.target
			if prey and prey.side == attacker.side and prey.hp > 0 and prey.class then
				if (Config.Classes.Squishy :: any)[prey.class] then
					local d = if fight.moves then distance(attacker, other) else 0
					if d < bestD then
						best, bestD = other, d
					end
				end
			end
		end
		if best then
			return best
		end
	end
	if fight.tactics[attacker.side] == "focus" then
		local leader = leaderOf(fight, attacker.side)
		if leader and leader ~= attacker then
			local goal = targetOf(fight, leader)
			if goal and goal.hp > 0 then
				return goal
			end
		end
	end
	-- (a classed fighter, where places count, goes for the foe its class scores highest: Config.Classes.Aim)
	if attacker.class and fight.moves then
		local best = bestFoe(fight, attacker)
		if best then
			return best
		end
	end
	local aim = (c.Aims :: any)[attacker.role]
	if aim == "weakest" or aim == "strongest" then
		local best = alive[1]
		for _, other in alive do
			if (aim == "weakest" and other.hp < best.hp) or (aim == "strongest" and other.attack > best.attack) then
				best = other
			end
		end
		return best
	end
	local total = 0
	for _, other in alive do
		total += pullOf(other)
	end
	local roll = fight.rng:next() * total
	for _, other in alive do
		roll -= pullOf(other)
		if roll <= 0 then
			return other
		end
	end
	return alive[#alive]
end

-- Its target now: a taunted one goes for its taunter; one freed from a taunt cannot be taunted again for TauntFree and
-- picks again by its own rule; any other keeps its target until it falls.
targetOf = function(fight: Fight, a: Unit): Unit?
	local by = a.tauntBy
	if by then
		if by.hp > 0 and a.tauntUntil > fight.seconds then
			a.target = by
			return by
		end
		a.tauntBy = nil
		a.tauntFree = fight.seconds + Config.Classes.TauntFree
		a.target = pick(fight, a)
		return a.target
	end
	local urgent = backlineThreat(fight, a)
	if urgent then
		a.target = urgent
		return urgent
	end
	local target = a.target
	if not target or target.hp <= 0 then
		target = pick(fight, a)
		a.target = target
	elseif a.class and fight.moves and not a.aimed and fight.seconds >= a.rethinkAt then
		-- (a classed fighter looks again now and then, and changes only for a clearly better foe: Config.Classes.Aim)
		local A = Config.Classes.Aim
		a.rethinkAt = fight.seconds + A.Rethink
		local better = pick(fight, a)
		local now = aimScore(fight, a, target)
		if
			better
			and better ~= target
			and aimScore(fight, a, better) > now + A.Switch * math.max(math.abs(now), 1) + 1e-9
		then
			target = better
			a.target = target
		end
	end
	return target
end

-- A guard of the target's side that covers it now (not the target itself; in the positional mode only one standing
-- near it), or nil.
local function guardOf(fight: Fight, target: Unit): Unit?
	for _, other in fight.units do
		if
			other ~= target
			and other.side == target.side
			and other.hp > 0
			and other.guardUntil > fight.seconds
			and within(fight, target, other, Config.Dungeon.Move.GuardStuds)
		then
			return other
		end
	end
	return nil
end

-- A Guardian of the target's side whose Intercept is ready and stands near it (not the target itself), or nil.
local function interceptorOf(fight: Fight, target: Unit): Unit?
	local K = Config.Classes
	for _, other in fight.units do
		if
			other ~= target
			and other.class == "guardian"
			and other.side == target.side
			and other.hp > 0
			and other.interceptReady <= fight.seconds
			and within(fight, target, other, K.InterceptStuds)
		then
			return other
		end
	end
	return nil
end

-- ===== Blows =====

-- One blow of `attacker` at `target`, `factor` times its usual weight: a guard may take it, a Guardian intercept it, the
-- target may dodge a plain one, a slime's plain one may crit. `extra` goes into the events (the skill, the blow's number,
-- a splash); a blow without it is plain. `how` says how it counts armour.
local function blow(
	fight: Fight,
	attacker: Unit,
	target: Unit,
	factor: number,
	events: { Event },
	extra: { [string]: any }?,
	special: any?,
	how: How?
)
	local c = Config.Combat
	local K = Config.Classes
	local P = K.Passives
	local plain = extra == nil
	local trait = traitOf(attacker)
	local arrow = plain and trait ~= nil and trait.key == "hawkeye"
	if arrow then
		attacker.plainArrows += 1
	end
	local followup = arrow and attacker.plainArrows % trait.every == 0
	local guard = guardOf(fight, target)
	local struck = guard or target
	-- (only a direct blow is intercepted, once: a plain one or the first of a single-target skill, never an area)
	local direct = plain
		or (
			extra ~= nil
			and not extra.splash
			and special ~= nil
			and (special.kind == "single" or special.kind == "multi")
			and (extra.n == nil or extra.n == 1)
		)
	local catcher = if not guard and direct then interceptorOf(fight, target) else nil
	local ranged = (c.Ranged :: any)[attacker.role]
	local kind = kindOf(attacker)
	if kind and kind.reach > Config.Dungeon.Move.MeleeStuds then
		ranged = true
	end
	local function event(name: string, to: Unit, guardId: string?): Event
		local out: any = { kind = name, from = attacker.id, to = to.id, guard = guardId }
		if extra then
			for key, value in extra do
				out[key] = value
			end
		end
		if ranged then
			out.ranged = true
		end
		return out
	end
	if plain and fight.rng:next() < math.min(c.DodgeCap, struck.speed * c.DodgePerSpeed) then
		table.insert(events, event("dodge", struck, if guard then guard.id else nil))
		if followup and hawkeyeFollowup then
			hawkeyeFollowup(fight, attacker, target, factor, events)
		end
		return
	end
	local function hurt(u: Unit): number
		local defence = u.defence
			* (if u == guard then u.guardMul else 1)
			* (1 - effectOf(fight, u, "melt"))
			* (1 - (if how and how.ignore then how.ignore else 0))
		-- (a class that always takes less, the Guardian behind its shield, counts as an effect of that kind that never ends)
		local own = kindOf(u)
		local taken = math.max(
			effectOf(fight, u, "taken"),
			math.min(if own and own.taken then own.taken else 0, Config.Classes.Effects.taken)
		)
		return Combat.damage(attacker.attack, defence, how and how.magic)
			* factor
			* (1 - taken)
			* (1 + effectOf(fight, attacker, "dealt"))
	end
	local crit = plain
		and (attacker.side == "squad" or fight.fair == true)
		-- (Lucky Twig adds on top of the capped chance, so the cap does not eat it)
		and fight.rng:next()
			< math.min(c.CritCap, c.CritBase + attacker.speed * c.CritPerSpeed) + (if attacker.passives.lucky_twig
				then P.lucky_twig.crit
				else 0)
	-- who takes how much: the struck alone, or the target its share and the intercepting Guardian the rest
	local parts: { { u: Unit, share: number, guard: string? } } =
		{ { u = struck, share = 1, guard = if guard then guard.id else nil } }
	if catcher then
		catcher.interceptReady = fight.seconds + K.InterceptCooldown
		parts = {
			{ u = target, share = 1 - K.InterceptShare },
			{ u = catcher, share = K.InterceptShare, guard = catcher.id },
		}
	end
	for index, part in parts do
		local u = part.u
		local amount = hurt(u) * part.share * (if crit then c.CritFactor else 1)
		-- Head and Charm passives that change this blow; their "trait" events follow the hit
		local passed: { Event } = {}
		if attacker.passives.executioner and u.hp < u.maxHp * P.executioner.below then
			amount *= 1 + P.executioner.dealt
			if fight.seconds - (attacker.passiveAt[u.id] or -math.huge) >= 1 then
				attacker.passiveAt[u.id] = fight.seconds
				table.insert(passed, { kind = "trait", from = attacker.id, to = u.id, trait = "executioner" })
			end
		end
		if u.passives.hard_hat and not u.passiveAt.hard_hat then
			u.passiveAt.hard_hat = fight.seconds
			amount *= 1 - P.hard_hat.taken
			table.insert(passed, { kind = "trait", from = u.id, to = u.id, trait = "hard_hat" })
		end
		u.hurtAt = fight.seconds
		-- (an expired barrier cannot block the next blow; the hit shows health damage separately from absorption)
		local absorbed = 0
		if u.barrierUntil > fight.seconds and u.barrier > 0 then
			absorbed = math.min(amount, u.barrier)
			u.barrier -= absorbed
		end
		local fell = u.hp > 0 and amount - absorbed >= u.hp
		local hpBefore = u.hp
		local survived = takeHealth(fight, u, amount - absorbed)
		local hit = event("hit", u, part.guard)
		hit.amount, hit.crit = amount - absorbed, crit
		if absorbed > 0 then
			hit.absorbed = absorbed
		end
		local endedWard = absorbed > 0 and u.barrier <= 0 and u.barrierUntil > fight.seconds
		-- (the riders land on the one aimed at, not on a Guardian that caught part of it)
		if index == 1 then
			-- (only a plain blow stings: a skill has its own weight)
			local sting = if plain then (c.Stings :: any)[attacker.role] else nil
			-- (its lasting riders go out after the hit that brought them)
			local riders: { Event } = {}
			if sting and u.hp > 0 then
				u.slowUntil = fight.seconds + sting.seconds
				u.slowBy = sting.slow
				hit.slow = true
				status(riders, attacker, u, "slowed", sting.seconds, nil)
			end
			if special and u.hp > 0 then
				local key = if extra then extra.skill else nil
				-- (a special's own riders: "all" knocks its foes off the beat itself; a several-blow one only on its first blow)
				if special.stun and special.kind ~= "all" and (extra == nil or extra.n == nil or extra.n == 1) then
					Combat.stun(fight, u, special.stun, riders, attacker, key)
				end
				if special.slow then
					if attacker.class then
						local seconds = if u.rank == "boss"
							then special.bossSeconds or special.seconds
							else special.seconds
						hit.slow = classSlow(fight, u, special.slow, seconds, riders, attacker, key)
					else
						u.slowUntil = fight.seconds + special.slowSeconds
						u.slowBy = special.slow
						hit.slow = true
						status(riders, attacker, u, "slowed", special.slowSeconds, key)
					end
				end
			end
			table.insert(events, hit)
			if endedWard then
				table.insert(events, { kind = "status", to = u.id, status = "warded", seconds = 0 })
			end
			for _, rider in riders do
				table.insert(events, rider)
			end
		else
			table.insert(events, hit)
			if endedWard then
				table.insert(events, { kind = "status", to = u.id, status = "warded", seconds = 0 })
			end
		end
		-- the passives the blow set off: Life Siphon heals the attacker, Spiked Guard strikes back at a plain melee blow, Second
		-- Wind heals the wearer once when it first falls low
		local health = math.max(0, hpBefore - u.hp)
		if attacker.passives.life_siphon and attacker.hp > 0 and health > 0 then
			local back = math.min(attacker.maxHp - attacker.hp, health * P.life_siphon.share)
			if back > 0 then
				attacker.hp += back
				table.insert(passed, {
					kind = "heal",
					from = attacker.id,
					to = attacker.id,
					amount = back,
					skill = "life_siphon",
				})
			end
		end
		if u.passives.spiked_guard and plain and not ranged and attacker.hp > 0 and health > 0 then
			local thorns = health * P.spiked_guard.share
			local gone = attacker.hp > 0 and thorns >= attacker.hp
			takeHealth(fight, attacker, thorns)
			table.insert(passed, { kind = "trait", from = u.id, to = attacker.id, trait = "spiked_guard" })
			table.insert(
				passed,
				{ kind = "hit", from = u.id, to = attacker.id, amount = thorns, skill = "spiked_guard" }
			)
			if gone and attacker.hp <= 0 then
				table.insert(passed, { kind = "fallen", from = u.id, to = attacker.id })
			end
		end
		if
			u.passives.second_wind
			and not u.passiveAt.second_wind
			and u.hp > 0
			and u.hp < u.maxHp * P.second_wind.below
		then
			u.passiveAt.second_wind = fight.seconds
			local back = math.min(u.maxHp - u.hp, u.maxHp * P.second_wind.heal)
			u.hp += back
			table.insert(passed, { kind = "trait", from = u.id, to = u.id, trait = "second_wind" })
			table.insert(passed, { kind = "heal", from = u.id, to = u.id, amount = back, skill = "second_wind" })
		end
		for _, item in passed do
			table.insert(events, item)
		end
		if survived and afterLastStand then
			afterLastStand(fight, u, events)
		end
		if u.hp <= 0 then
			table.insert(events, event("fallen", u))
			-- (a Volatile elite bursts as it falls, once)
			local boom = u.boom
			if boom then
				u.boom = nil
				explode(fight, u, u.x, u.z, boom.radius, boom.factor, "volatile_burst", events)
			end
			if fell and trait and trait.key == "momentum" and attacker.momentumAt < fight.seconds then
				attacker.momentumAt = fight.seconds
				attacker.skillReady[trait.reset] = fight.seconds
				local gained: Event = { kind = "trait", from = attacker.id, to = u.id, trait = "momentum" }
				table.insert(events, gained)
			end
		end
	end
	if followup and hawkeyeFollowup then
		hawkeyeFollowup(fight, attacker, target, factor, events)
	end
end

-- The living fighters of the other side.
local function foesOf(fight: Fight, attacker: Unit): { Unit }
	local out: { Unit } = {}
	for _, other in fight.units do
		if other.side ~= attacker.side and other.hp > 0 then
			table.insert(out, other)
		end
	end
	return out
end

explode = function(fight, from, cx, cz, radius, factor, key, events)
	table.insert(events, { kind = "burst", from = from.id, to = from.id, x = cx, z = cz, radius = radius, skill = key })
	for _, other in foesOf(fight, from) do
		if not fight.moves or (other.x - cx) ^ 2 + (other.z - cz) ^ 2 <= radius * radius then
			blow(fight, from, other, factor, events, { skill = key, splash = true })
		end
	end
end

-- A Hawkeye follow-up is a second arrow on the flight *behind* the original target, never another crit or dodge.
-- Its shape comes from Piercing Shot so there is only one definition of an arrow's line.
hawkeyeFollowup = function(fight: Fight, attacker: Unit, target: Unit, weight: number, events: { Event })
	local trait = traitOf(attacker)
	local flight = (Config.Combat.Skills :: any)[trait.flight]
	local chosen: Unit? = nil
	local nearest = math.huge
	local d = distance(attacker, target)
	for _, foe in foesOf(fight, attacker) do
		if foe ~= target then
			if not fight.moves then
				chosen = foe
				break
			elseif d > 0 then
				local dx, dz = (target.x - attacker.x) / d, (target.z - attacker.z) / d
				local ox, oz = foe.x - attacker.x, foe.z - attacker.z
				local along = ox * dx + oz * dz
				if along > d and along <= flight.length and math.abs(ox * dz - oz * dx) <= flight.width then
					if along < nearest then
						chosen, nearest = foe, along
					end
				end
			end
		end
	end
	if chosen then
		blow(fight, attacker, chosen, weight * trait.share, events, { trait = trait.key, splash = true }, nil, {
			magic = kindOf(attacker).magic,
		})
	end
end

-- Nobody else (but the target) stands within MinApart of this place.
local function free(fight: Fight, mover: Unit, target: Unit?, x: number, z: number): boolean
	for _, other in fight.units do
		if other ~= mover and other ~= target and other.hp > 0 then
			local apart = Config.Dungeon.Move.MinApart + other.girth
			if (other.x - x) ^ 2 + (other.z - z) ^ 2 < apart * apart then
				return false
			end
		end
	end
	return true
end

-- A place kept inside the fight's radius, when it has one.
local function keepIn(fight: Fight, x: number, z: number): (number, number)
	local radius = fight.radius
	if radius then
		local r = math.sqrt(x * x + z * z)
		if r > radius then
			return x * radius / r, z * radius / r
		end
	end
	return x, z
end

-- A foe a boss's special throws (`throw`, `toss`, Config.Dungeon.Throw) flies to (x, z), kept on the field, in an arc
-- `lift` studs high that lands `seconds` later (a "move" event with its `arc`); it stays put when that place is taken.
local function throwTo(
	fight: Fight,
	owner: Unit,
	foe: Unit,
	x: number,
	z: number,
	seconds: number,
	lift: number,
	events: { Event }
)
	if not fight.moves or foe.hp <= 0 then
		return
	end
	x, z = keepIn(fight, x, z)
	if not free(fight, foe, nil, x, z) then
		return
	end
	table.insert(events, {
		kind = "move",
		from = foe.id,
		to = owner.id,
		x = foe.x,
		z = foe.z,
		tx = x,
		tz = z,
		seconds = seconds,
		arc = lift,
	})
	foe.x, foe.z = x, z
	foe.walking, foe.sentAt = false, -math.huge
end

-- ===== Bosses' area specials (kind "area", docs/WEAPONS.md §5e) =====

-- Whether (x, z) lies on one part of area special `s`'s ground, with `margin` studs more all round.
local function inPart(s: any, part: Part, x: number, z: number, margin: number): boolean
	local ox, oz = x - part.x, z - part.z
	if s.shape == "circle" or s.shape == "spots" or s.shape == "ring" then
		local d = math.sqrt(ox * ox + oz * oz)
		-- (a slime well inside `near` is not afraid of a ground that spares the close: it has nothing to leave)
		if s.near and margin > 0 and d < s.near - margin then
			return false
		end
		return d < s.radius + margin and (s.shape ~= "ring" or d > s.inner - margin)
	end
	local along = ox * part.dx + oz * part.dz
	if along < -margin or along > s.length + margin then
		return false
	end
	local across = math.abs(ox * part.dz - oz * part.dx)
	local half = if s.shape == "line" then s.width / 2 else math.max(0, along) * math.tan(math.rad(s.angle / 2))
	return across < half + margin
end

-- The nearest way off one part, `margin` studs past its edge: straight out of a circle, out of a ring or into its
-- middle, whichever is nearer, and sideways off a cone or a line.
local function exitOf(s: any, part: Part, x: number, z: number, margin: number): (number, number)
	local ox, oz = x - part.x, z - part.z
	if s.shape == "circle" or s.shape == "spots" or s.shape == "ring" then
		local d = math.sqrt(ox * ox + oz * oz)
		if d < 1e-6 then
			ox, oz, d = part.dx, part.dz, 1
		end
		local to = s.radius + margin
		if s.shape == "ring" and d - s.inner < s.radius - d then
			to = math.max(0, s.inner - margin)
		end
		if s.near then
			-- (the way off a whole-field ground that spares the close is in toward its middle)
			to = math.max(0, s.near - margin)
		end
		return part.x + ox / d * to, part.z + oz / d * to
	end
	local along = ox * part.dx + oz * part.dz
	local side = if ox * part.dz - oz * part.dx >= 0 then 1 else -1
	local half = if s.shape == "line" then s.width / 2 else math.max(0, along) * math.tan(math.rad(s.angle / 2))
	local out = (half + margin) * side
	return part.x + part.dx * along + part.dz * out, part.z + part.dz * along - part.dx * out
end

-- The foe an area special points at: its target, the farthest foe ("far"), the one with most foes round it ("dense") or the
-- one with most health left ("healthiest").
local function anchorOf(fight: Fight, u: Unit, target: Unit, s: any): Unit
	local best, bestScore = target, -math.huge
	if s.at ~= "far" and s.at ~= "dense" and s.at ~= "healthiest" then
		return target
	end
	local foes = foesOf(fight, u)
	for _, foe in foes do
		local score = 0
		if s.at == "far" then
			score = distance(u, foe)
		elseif s.at == "healthiest" then
			score = foe.hp
		else
			for _, other in foes do
				if other ~= foe and within(fight, foe, other, s.radius or 4) then
					score += 1
				end
			end
		end
		if score > bestScore then
			best, bestScore = foe, score
		end
	end
	return best
end

-- The ground an area special covers, fixed now: round the caster ("self") or the foe it points at, a cone or a line
-- from the caster toward that foe, or a spot under each of up to `count` foes (the farthest first for "far").
local function zoneOf(fight: Fight, u: Unit, target: Unit, key: string): Zone
	local s = (Config.Combat.Skills :: any)[key]
	local anchor = anchorOf(fight, u, target, s)
	local dx, dz = anchor.x - u.x, anchor.z - u.z
	local d = math.sqrt(dx * dx + dz * dz)
	if d < 1e-6 then
		dx, dz = 1, 0
	else
		dx, dz = dx / d, dz / d
	end
	if s.back then
		-- (a cone or a line behind the caster, away from the foe it faces)
		dx, dz = -dx, -dz
	end
	local parts: { Part } = {}
	if s.lanes then
		-- (`lanes` lines side by side, `gap` studs between their middles, the middle one through its aim)
		for index = 1, s.lanes do
			local off = (index - (s.lanes + 1) / 2) * s.gap
			table.insert(parts, { x = u.x + dz * off, z = u.z - dx * off, dx = dx, dz = dz, beside = off ~= 0 })
		end
	elseif s.shape == "spots" then
		local foes = foesOf(fight, u)
		table.sort(foes, function(a, b)
			if s.at == "far" then
				return distance(u, a) > distance(u, b)
			end
			return distance(u, a) < distance(u, b)
		end)
		for index = 1, math.min(s.count, #foes) do
			table.insert(parts, { x = foes[index].x, z = foes[index].z, dx = dx, dz = dz, on = foes[index].id })
		end
	elseif s.shape == "cone" or s.shape == "line" or s.at == "self" then
		table.insert(parts, { x = u.x, z = u.z, dx = dx, dz = dz })
	else
		table.insert(parts, { x = anchor.x, z = anchor.z, dx = dx, dz = dz })
	end
	return { key = key, shape = s.shape, parts = parts }
end

-- Whether `foe` stands on one part of the ground (always outside the positional mode, but for a spot put under another
-- and for the side lanes, so a foe is struck once).
local function onPart(fight: Fight, s: any, part: Part, foe: Unit): boolean
	if not fight.moves then
		return not part.beside and (part.on == nil or part.on == foe.id)
	end
	return inPart(s, part, foe.x, foe.z, 0)
end

-- How many foes of `u` stand on the zone's ground now.
local function zoneCount(fight: Fight, u: Unit, zone: Zone): number
	local s = (Config.Combat.Skills :: any)[zone.key]
	local count = 0
	for _, foe in foesOf(fight, u) do
		for _, part in zone.parts do
			if onPart(fight, s, part, foe) then
				count += 1
				break
			end
		end
	end
	return count
end

-- One part of an area special lands: every foe of its caster standing there now is struck, the one farthest along it at
-- `tip` when it has one (the end of a charge), and each still standing is thrown `throw` studs off its ground.
local function strike(fight: Fight, owner: Unit, key: string, part: Part, events: { Event })
	local s = (Config.Combat.Skills :: any)[key]
	local hit: { Unit } = {}
	local tip: Unit? = nil
	local farthest = -math.huge
	for _, foe in foesOf(fight, owner) do
		if onPart(fight, s, part, foe) then
			table.insert(hit, foe)
			local along = (foe.x - part.x) * part.dx + (foe.z - part.z) * part.dz
			if s.tip and along > farthest then
				tip, farthest = foe, along
			end
		end
	end
	for _, foe in hit do
		local weight = if foe == tip then s.tip else s.factor
		if s.near and fight.moves and (foe.x - part.x) ^ 2 + (foe.z - part.z) ^ 2 < s.near * s.near then
			weight *= s.nearFactor
		end
		blow(fight, owner, foe, weight, events, { skill = key }, s)
		if s.throw then
			local x, z = exitOf(s, part, foe.x, foe.z, s.throw)
			throwTo(fight, owner, foe, x, z, Config.Dungeon.Throw.Seconds, Config.Dungeon.Throw.Lift, events)
		end
	end
	if s.linger then
		-- (it stays where it landed `linger` seconds: whoever stands in it is bitten `pool` every `tick`)
		table.insert(fight.pools, {
			owner = owner,
			key = key,
			part = part,
			untilAt = fight.seconds + s.linger,
			nextAt = fight.seconds + s.tick,
		})
	end
end

-- The pools left behind bite whoever of the other side stands in them, every `tick` until they dry up.
local function poolStep(fight: Fight, events: { Event })
	local kept: { { owner: Unit, key: string, part: Part, untilAt: number, nextAt: number } } = {}
	for _, pool in fight.pools do
		local s = (Config.Combat.Skills :: any)[pool.key]
		while pool.nextAt <= math.min(fight.seconds, pool.untilAt) + 1e-6 do
			pool.nextAt += s.tick
			for _, foe in foesOf(fight, pool.owner) do
				if onPart(fight, s, pool.part, foe) then
					blow(fight, pool.owner, foe, s.pool, events, { skill = pool.key, pool = true })
				end
			end
		end
		if pool.untilAt > fight.seconds then
			table.insert(kept, pool)
		end
	end
	fight.pools = kept
end

-- Whether a monster of def `defId` stands (alive) on `u`'s side.
local function livingDef(fight: Fight, u: Unit, defId: string): boolean
	for _, other in fight.units do
		if other.side == u.side and other.hp > 0 and other.defId == defId then
			return true
		end
	end
	return false
end

-- The special a monster that picks by the fight strikes next (its target `u.target`), or nil for a plain blow: the
-- first of its list that is ready, BossSkillGap after its last began, and, for an area, whose ground fixed now would
-- catch at least `least` (1) foes.
local function chosenKey(fight: Fight, u: Unit): string?
	local target = u.target
	if
		not target
		or target.hp <= 0
		or fight.seconds - u.specialAt < (u.skillGap or Config.Dungeon.BossSkillGap) - 1e-6
	then
		return nil
	end
	for _, key in u.skills do
		local s = (Config.Combat.Skills :: any)[key]
		if
			s
			and s.cooldown
			and (u.skillReady[key] or math.huge) <= fight.seconds + 1e-6
			and (not s.needs or livingDef(fight, u, s.needs))
		then
			if s.kind ~= "area" or zoneCount(fight, u, zoneOf(fight, u, target, key)) >= (s.least or 1) then
				return key
			end
		end
	end
	return nil
end

-- An area special lets go as its charge ends: a "release" (its ground and `seconds` of flight), then each part lands
-- `travel` (and `stagger` a spot) later, at once when that is now.
local function letGo(fight: Fight, attacker: Unit, target: Unit, key: string, events: { Event })
	local s = (Config.Combat.Skills :: any)[key]
	local zone = attacker.zone
	attacker.zone = nil
	if not zone then
		return
	end
	local travel = s.travel or 0
	table.insert(
		events,
		{ kind = "release", from = attacker.id, to = target.id, skill = key, seconds = travel, zone = zone }
	)
	if s.rush and fight.moves then
		-- (a charge: the caster itself rushes `rush` studs along its ground in the flight, arriving as it lands)
		local part = zone.parts[1]
		local x, z = keepIn(fight, part.x + part.dx * s.rush, part.z + part.dz * s.rush)
		table.insert(events, {
			kind = "move",
			from = attacker.id,
			to = target.id,
			x = attacker.x,
			z = attacker.z,
			tx = x,
			tz = z,
			seconds = travel,
			dash = true,
			arc = 0,
		})
		attacker.x, attacker.z = x, z
		attacker.walking, attacker.sentAt = false, -math.huge
	end
	for index, part in zone.parts do
		local at = fight.seconds + travel + (index - 1) * (s.stagger or 0)
		if at <= fight.seconds + 1e-6 then
			strike(fight, attacker, key, part, events)
		else
			table.insert(fight.strikes, { owner = attacker, key = key, part = part, at = at })
		end
	end
end

-- The area specials on their way land when their time comes.
local function strikeStep(fight: Fight, events: { Event })
	local kept: { { owner: Unit, key: string, part: Part, at: number } } = {}
	for _, each in fight.strikes do
		if each.at <= fight.seconds + 1e-6 then
			strike(fight, each.owner, each.key, each.part, events)
		else
			table.insert(kept, each)
		end
	end
	fight.strikes = kept
end

-- The fighter's skill (Config.Combat.Skills, by its way of fighting) instead of a plain blow.
local function skill(fight: Fight, attacker: Unit, target: Unit, events: { Event })
	local key = attacker.skillKey
	local s = (Config.Combat.Skills :: any)[key]
	if s.kind == "mend" then
		-- (its wounded were mended or fell during the wind-up: a plain blow, and the mend still to come)
		blow(fight, attacker, target, 1, events)
		return
	end
	attacker.specials += 1
	local extra = { skill = key }
	if s.kind == "area" then
		letGo(fight, attacker, target, key, events)
	elseif s.kind == "shell" then
		-- (it wraps itself in a shell of `share` of its health for `seconds`: struck off before its health; the client
		-- draws it as it draws a guard, its release on the caster)
		table.insert(events, { kind = "guard", from = attacker.id, to = attacker.id, skill = key })
		giveBarrier(fight, attacker, attacker, attacker.maxHp * s.share, s.seconds, events, key)
		attacker.shellNeeds = s.needs
	elseif s.kind == "bomb" then
		-- (it bursts round its target and is spent: a "fallen" of its own, so it drops as any monster that falls)
		explode(fight, attacker, target.x, target.z, s.radius, s.factor, key, events)
		attacker.hp = 0
		table.insert(events, { kind = "fallen", from = attacker.id, to = attacker.id, skill = key })
	elseif s.kind == "puddle" then
		local B = Config.Dungeon.Binder
		local standing = 0
		for _, puddle in fight.puddles do
			if puddle.owner == attacker and puddle.untilAt > fight.seconds then
				standing += 1
			end
		end
		if standing < B.maxPuddles then
			table.insert(fight.puddles, {
				owner = attacker,
				x = target.x,
				z = target.z,
				untilAt = fight.seconds + B.seconds,
				key = key,
			})
			table.insert(events, {
				kind = "puddle",
				from = attacker.id,
				to = target.id,
				x = target.x,
				z = target.z,
				radius = B.radius,
				seconds = B.seconds,
				skill = key,
			})
		end
		blow(fight, attacker, target, s.factor, events, extra, s)
	elseif s.kind == "splash" then
		blow(fight, attacker, target, s.factor, events, extra, s)
		-- (beside it: in the positional mode only foes near the target)
		local others: { Unit } = {}
		for _, other in foesOf(fight, attacker) do
			if other ~= target and within(fight, target, other, Config.Dungeon.Move.SplashStuds) then
				table.insert(others, other)
			end
		end
		for index = 1, math.min(s.spread, #others) do
			local other = others[index]
			if other.hp > 0 then
				blow(fight, attacker, other, s.splash, events, { skill = key, splash = true }, s)
			end
		end
	elseif s.kind == "multi" then
		for n = 1, s.hits do
			if target.hp > 0 then
				blow(fight, attacker, target, s.factor, events, { skill = key, n = n }, s)
			end
		end
	elseif s.kind == "guard" then
		attacker.guardUntil = fight.seconds + s.seconds
		attacker.guardMul = s.defence
		table.insert(events, { kind = "guard", from = attacker.id, to = attacker.id, skill = key })
		status(events, attacker, attacker, "guarded", s.seconds, key)
		blow(fight, attacker, target, s.factor, events, extra, s)
	elseif s.kind == "all" then
		for _, foe in foesOf(fight, attacker) do
			-- (a guard may already have fallen taking an earlier foe's blow; in the positional mode it reaches only foes near)
			if foe.hp <= 0 or not within(fight, attacker, foe, Config.Dungeon.Move.AreaStuds) then
				continue
			end
			blow(fight, attacker, foe, s.factor, events, extra, s)
			-- (knocked off its beat)
			if foe.hp > 0 then
				Combat.stun(fight, foe, s.stun or 0, events, attacker, key)
			end
		end
	else
		local before = target.hp
		blow(fight, attacker, target, s.factor, events, extra, s)
		if s.drain and attacker.hp > 0 then
			-- (it draws `drain` of the health it took back into itself)
			local back = math.min(attacker.maxHp - attacker.hp, math.max(before - target.hp, 0) * s.drain)
			if back > 0 then
				attacker.hp += back
				table.insert(
					events,
					{ kind = "heal", from = attacker.id, to = attacker.id, amount = back, skill = key }
				)
			end
		end
		if s.toss then
			-- (tossed over the caster: it lands `toss` studs behind it)
			local dx, dz = target.x - attacker.x, target.z - attacker.z
			local d = math.max(math.sqrt(dx * dx + dz * dz), 1e-6)
			local T = Config.Dungeon.Throw
			local x, z = attacker.x - dx / d * s.toss, attacker.z - dz / d * s.toss
			throwTo(fight, attacker, target, x, z, T.TossSeconds, T.TossLift, events)
		end
	end
end

-- The key of the special that comes next for the fighter (its list taken in turn), or nil when it has none.
local function nextKey(fighter: Unit): string?
	local count = #fighter.skills
	if count == 0 then
		return nil
	end
	return fighter.skills[fighter.specials % count + 1]
end

-- How many seconds before its next blow a fighter announces it: WindupSeconds, or the `windup` of the special that blow
-- will be (a boss's, so its charge plays whole). A mend is decided on its heal turn and keeps the usual. A wind-up special
-- whose announcement would come sooner than SpecialGap after the last one began stays a plain blow's lead.
local function leadOf(fight: Fight, fighter: Unit): number
	local c = Config.Combat
	if fighter.picks then
		-- (a monster that picks by the fight announces the special it would pick now, its whole charge ahead)
		local chosen = chosenKey(fight, fighter)
		local picked = if chosen then (c.Skills :: any)[chosen] else nil
		return if picked and picked.windup then picked.windup else c.WindupSeconds
	end
	local key = nextKey(fighter)
	local s = if key then (c.Skills :: any)[key] else nil
	if s and s.windup and s.kind ~= "mend" then
		local first = (c.Skills :: any)[fighter.skills[1]]
		local announced = fight.seconds + math.max(0, fighter.cooldown - s.windup)
		if
			((fighter.blows + 1) % first.every == 0 or fighter.owed)
			and announced - fighter.specialAt >= Config.Classes.SpecialGap - 1e-6
		then
			return s.windup
		end
	end
	return c.WindupSeconds
end

-- The key of the "mend" special a healer's `count`-th mending is (every `every`-th mending), or nil.
local function mendSpecial(healer: Unit, count: number): string?
	local key = nextKey(healer)
	local s = if key then (Config.Combat.Skills :: any)[key] else nil
	if s and s.kind == "mend" and count % s.every == 0 then
		return key
	end
	return nil
end

-- A monster healer's turn (Config.Combat.Heals): the most wounded living team-mate gets back a share of its attack
-- instead of a blow. False, and nothing done, when it is no healer or nobody is hurt. Every `every`-th mending of a healer
-- with a "mend" special heals every wounded living team-mate by `share` times its attack each. (A Healer slime is a class
-- and heals by its own rule.)
local function heal(fight: Fight, healer: Unit, events: { Event }): boolean
	local h = (Config.Combat.Heals :: any)[healer.role]
	if not h or healer.class then
		return false
	end
	local worst: Unit? = nil
	local worstShare = 1
	local wounded: { Unit } = {}
	for _, other in fight.units do
		if other ~= healer and other.side == healer.side and other.hp > 0 and other.hp < other.maxHp then
			table.insert(wounded, other)
			local share = other.hp / other.maxHp
			if share < worstShare then
				worst, worstShare = other, share
			end
		end
	end
	if not worst then
		return false
	end
	healer.mends += 1
	local key = mendSpecial(healer, healer.mends)
	if key then
		local s = (Config.Combat.Skills :: any)[key]
		healer.specials += 1
		for _, other in wounded do
			local given = math.min(
				other.maxHp - other.hp,
				healer.attack * s.share * Config.Combat.HealScale * (1 - effectOf(fight, other, "curse"))
			)
			other.hp += given
			table.insert(events, { kind = "heal", from = healer.id, to = other.id, amount = given, skill = key })
		end
		healer.cooldown += h.extraCooldown
		return true
	end
	local amount = math.min(
		worst.maxHp - worst.hp,
		healer.attack * h.share * Config.Combat.HealScale * (1 - effectOf(fight, worst, "curse"))
	)
	worst.hp += amount
	healer.cooldown += h.extraCooldown
	table.insert(events, { kind = "heal", from = healer.id, to = worst.id, amount = amount })
	return true
end

-- ===== The classes (docs/WEAPONS.md §3, Common skills) =====

-- The living team-mate (not itself) within `studs` with the smallest health share below `below`, or nil.
local function lowestMate(fight: Fight, u: Unit, studs: number, below: number): Unit?
	local best: Unit? = nil
	local bestShare = below
	for _, other in fight.units do
		if other ~= u and other.side == u.side and other.hp > 0 and within(fight, u, other, studs) then
			local share = other.hp / other.maxHp
			if share < bestShare then
				best, bestShare = other, share
			end
		end
	end
	return best
end

-- The share of a heal that still lands now: 1, or in a fight that fades heals the HealFade curve (straight between its
-- points, its first share before them and its last after).
local function healShare(fight: Fight): number
	local curve = Config.Classes.HealFade
	if not fight.fade then
		return 1
	end
	local t = fight.seconds
	if t <= curve[1][1] then
		return curve[1][2]
	end
	for index = 2, #curve do
		local a, b = curve[index - 1], curve[index]
		if t <= b[1] then
			return a[2] + (b[2] - a[2]) * (t - a[1]) / (b[1] - a[1])
		end
	end
	return curve[#curve][2]
end

local function classHeal(fight: Fight, healer: Unit, mate: Unit, factor: number, events: { Event }, key: string?)
	local raw = Combat.healAmount(healer.attack, factor) * healShare(fight) * (1 - effectOf(fight, mate, "curse"))
	local amount = math.min(mate.maxHp - mate.hp, raw)
	mate.hp += amount
	table.insert(events, { kind = "heal", from = healer.id, to = mate.id, amount = amount, skill = key })
	local trait = traitOf(healer)
	if key == nil and trait and trait.key == "overflow" then
		local barrier = math.min(raw - amount, mate.maxHp * trait.share)
		giveBarrier(fight, healer, mate, barrier, trait.seconds, events, trait.key)
	end
end

-- The foes a Guardian's Taunt would take now (within its range, going for a team-mate, free to be taunted), nearest
-- first, and whether that is worth a taunt.
local function tauntable(fight: Fight, g: Unit): ({ Unit }, boolean)
	local s = (Config.Combat.Skills :: any).taunt
	local out: { Unit } = {}
	local alone = false
	for _, foe in foesOf(fight, g) do
		local prey = foe.target
		if
			prey
			and prey ~= g
			and prey.side == g.side
			and prey.hp > 0
			and foe.tauntBy == nil
			and foe.tauntFree <= fight.seconds
			and within(fight, g, foe, s.range)
		then
			table.insert(out, foe)
			if (Config.Classes.TauntAlone :: any)[foe.role] then
				alone = true
			end
		end
	end
	if fight.moves then
		table.sort(out, function(a, b)
			return distance(g, a) < distance(g, b)
		end)
	end
	return out, alone or #out >= s.minimum
end

-- A Guardian's ordinary Taunt and Last Stand use exactly the same taunt, protection and status events.
local function applyTaunt(fight: Fight, g: Unit, events: { Event }, key: string)
	local s = (Config.Combat.Skills :: any)[key]
	local enemies = tauntable(fight, g)
	for index = 1, math.min(s.count, #enemies) do
		local enemy = enemies[index]
		enemy.tauntBy, enemy.tauntUntil, enemy.target = g, fight.seconds + s.seconds, g
		table.insert(events, { kind = "taunt", from = g.id, to = enemy.id, skill = key, seconds = s.seconds })
		status(events, g, enemy, "taunted", s.seconds, key)
	end
	if addEffect(fight, g, "taken", s.taken, s.seconds) then
		status(events, g, g, "shielded", s.seconds, key)
	end
end

afterLastStand = function(fight: Fight, g: Unit, events: { Event })
	local trait = traitOf(g)
	table.insert(events, { kind = "trait", from = g.id, to = g.id, trait = trait.key })
	local enemies = tauntable(fight, g)
	if #enemies > 0 then
		applyTaunt(fight, g, events, trait.taunt)
	end
end

-- The foe with the most other foes within `radius` of it (ties to the higher DEF) among those it can strike now.
local function densest(fight: Fight, u: Unit, radius: number, canHit: (Unit) -> boolean): Unit?
	local foes = foesOf(fight, u)
	local best: Unit? = nil
	local bestCount = -1
	for _, foe in foes do
		if canHit(foe) then
			local count = 0
			for _, other in foes do
				if other ~= foe and within(fight, foe, other, radius) then
					count += 1
				end
			end
			if count > bestCount or (count == bestCount and best and foe.defence > best.defence) then
				best, bestCount = foe, count
			end
		end
	end
	return best
end

-- What a class's attack skill weighs against a plain blow: its plain factor times SkillPower at its weapon's tier.
local function skillWeight(u: Unit, s: any): number
	local power = Config.Classes.SkillPower
	return kindOf(u).factor * power[math.clamp(u.tier or 1, 1, #power)] * (s.power or 1)
end

-- An area skill: the target and every other foe within `radius` of it (nearest first; a fight with no places strikes
-- `cap` foes in all), each at `weight`; `melt` on every one it strikes when the skill has one.
local function area(
	fight: Fight,
	u: Unit,
	target: Unit,
	key: string,
	weight: number,
	events: { Event },
	how: How
): { Unit }
	local s = (Config.Combat.Skills :: any)[key]
	local others: { Unit } = {}
	for _, other in foesOf(fight, u) do
		if other ~= target and within(fight, target, other, s.radius) then
			table.insert(others, other)
		end
	end
	if fight.moves then
		table.sort(others, function(a, b)
			return distance(target, a) < distance(target, b)
		end)
	end
	local struck = { target }
	blow(fight, u, target, weight, events, { skill = key, melt = if s.melt then true else nil }, s, how)
	for index, other in others do
		if not fight.moves and index >= s.cap then
			break
		end
		table.insert(struck, other)
		blow(
			fight,
			u,
			other,
			weight,
			events,
			{ skill = key, splash = true, melt = if s.melt then true else nil },
			s,
			how
		)
	end
	if s.melt then
		local trait = traitOf(u)
		local seconds = s.seconds + (if trait and trait.key == "lingering_brew" then trait.seconds else 0)
		for _, each in struck do
			if each.hp > 0 and addEffect(fight, each, "melt", s.melt, seconds) then
				status(events, u, each, "melted", seconds, key)
			end
		end
	end
	return struck
end

-- Piercing Shot: the arrow flies from the bow through its target and on to `length` studs from the bow, and strikes
-- every foe within `width` of its flight, nearest the bow first, each at `weight` (the owner, 2026-11-13). A fight with no
-- places strikes its target only.
local function pierce(fight: Fight, u: Unit, target: Unit, key: string, weight: number, events: { Event })
	local s = (Config.Combat.Skills :: any)[key]
	local struck = { target }
	local along: { [Unit]: number } = { [target] = distance(u, target) }
	local d = along[target]
	if fight.moves and d > 1e-6 then
		local dx, dz = (target.x - u.x) / d, (target.z - u.z) / d
		for _, other in foesOf(fight, u) do
			if other ~= target then
				local ox, oz = other.x - u.x, other.z - u.z
				local t = ox * dx + oz * dz
				if t > 0 and t <= s.length and math.abs(ox * dz - oz * dx) <= s.width then
					table.insert(struck, other)
					along[other] = t
				end
			end
		end
		table.sort(struck, function(a, b)
			return along[a] < along[b]
		end)
	end
	for _, each in struck do
		local extra = { skill = key, splash = if each ~= target then true else nil }
		blow(fight, u, each, weight, events, extra, s, { ignore = s.ignore })
	end
end

-- These five skills act on a team or curse a foe; their caster need not walk into attack range to use them.
local function noReachNeeded(key: string): boolean
	local s = (Config.Combat.Skills :: any)[key]
	if s and s.ultimate and (s.kind == "team" or s.kind == "heal") then
		return true
	end
	local does = s.does or key
	return does == "healing_ring"
		or does == "squad_tonic"
		or does == "shield_wall"
		or does == "ward"
		or does == "cursed_flask"
end

-- Count the foes an area would touch. In the tools' non-positional quick fights, only its cap are struck.
local function areaCount(fight: Fight, u: Unit, target: Unit, s: any): number
	local count = 1
	for _, other in foesOf(fight, u) do
		if other ~= target and within(fight, target, other, s.radius) then
			count += 1
		end
	end
	return if fight.moves then count else math.min(count, s.cap)
end

-- The Ring centres on the most hurt reachable team member (the caster may be that member), then heals the most
-- hurt wounded members near the centre. At least two must be below the normal heal threshold before it is worth it.
local function ringMates(fight: Fight, u: Unit, s: any): { Unit }
	local centre: Unit? = nil
	local share = 1
	for _, other in fight.units do
		if other.side == u.side and other.hp > 0 and other.hp < other.maxHp and within(fight, u, other, s.range) then
			local current = other.hp / other.maxHp
			if current < share then
				centre, share = other, current
			end
		end
	end
	if not centre then
		return {}
	end
	local mates: { Unit } = {}
	local needy = 0
	for _, other in fight.units do
		if
			other.side == u.side
			and other.hp > 0
			and other.hp < other.maxHp
			and within(fight, centre, other, s.radius)
		then
			table.insert(mates, other)
			if other.hp / other.maxHp < Config.Classes.HealThreshold then
				needy += 1
			end
		end
	end
	if needy < s.minimum then
		return {}
	end
	table.sort(mates, function(a, b)
		local first, second = a.hp / a.maxHp, b.hp / b.maxHp
		return if first == second then a.id < b.id else first < second
	end)
	return mates
end

-- A team buff is worthwhile only when at least two living members can attack a living foe now, including the caster.
local function attackersReady(fight: Fight, u: Unit): number
	local count = 0
	local foes = foesOf(fight, u)
	for _, mate in fight.units do
		if mate.side == u.side and mate.hp > 0 then
			local kind = kindOf(mate)
			local m = Config.Dungeon.Move
			local reach = if kind
				then kind.reach
				elseif (Config.Combat.Ranged :: any)[mate.role] then m.RangedStuds
				else m.MeleeStuds
			for _, enemy in foes do
				if not fight.moves or distance(mate, enemy) <= reach + m.BlowSlack then
					count += 1
					break
				end
			end
		end
	end
	return count
end

-- Find threatened team-mates in range, weakest health share first; the Guardian cannot wall itself and a Ward cannot
-- protect its caster. A foe must already be going for that team-mate.
local function threatenedMates(fight: Fight, u: Unit, range: number, below: number): ({ Unit }, number)
	local mates: { Unit } = {}
	local living = 0
	for _, mate in fight.units do
		if mate ~= u and mate.side == u.side and mate.hp > 0 then
			living += 1
			if mate.hp / mate.maxHp < below and within(fight, u, mate, range) then
				for _, enemy in foesOf(fight, u) do
					if enemy.target == mate then
						table.insert(mates, mate)
						break
					end
				end
			end
		end
	end
	table.sort(mates, function(a, b)
		local first, second = a.hp / a.maxHp, b.hp / b.maxHp
		return if first == second then a.id < b.id else first < second
	end)
	return mates, living
end

-- Sanctuary checks its own nearby wounded allies, including its caster, in lowest-health order.
local function sanctuaryMates(fight: Fight, u: Unit, s: any): ({ Unit }, boolean)
	local mates: { Unit } = {}
	for _, mate in fight.units do
		if mate.side == u.side and mate.hp > 0 and mate.hp < mate.maxHp and within(fight, u, mate, s.range) then
			table.insert(mates, mate)
		end
	end
	table.sort(mates, function(a, b)
		local left, right = a.hp / a.maxHp, b.hp / b.maxHp
		return if left == right then a.id < b.id else left < right
	end)
	local needed = 0
	local dire = false
	for index = 1, math.min(s.count, #mates) do
		local share = mates[index].hp / mates[index].maxHp
		if share < s.below then
			needed += 1
		end
		if share < s.dire then
			dire = true
		end
	end
	return mates, needed >= s.minimum or dire
end

-- A side shares one ultimate announcement clock; the opposite side has an independent clock.
local function ultimateAllowed(fight: Fight, u: Unit, s: any): boolean
	return not s.ultimate or fight.seconds - (fight.ultimateAt[u.side] or -math.huge) >= Config.Classes.UltimateGap
end

-- Snare a reachable melee pursuer first; the foe already aimed at is the fallback.
local function snareTarget(fight: Fight, u: Unit, target: Unit, canHit: (Unit) -> boolean): Unit?
	local nearest: Unit? = nil
	local best = math.huge
	for _, enemy in foesOf(fight, u) do
		local enemyKind = kindOf(enemy)
		local melee = if enemyKind
			then enemyKind.reach <= Config.Dungeon.Move.MeleeStuds
			else not (Config.Combat.Ranged :: any)[enemy.role]
		if melee and enemy.target == u and canHit(enemy) then
			local d = if fight.moves then distance(u, enemy) else 0
			if d < best then
				nearest, best = enemy, d
			end
		end
	end
	return nearest or (if canHit(target) then target else nil)
end

-- An enemy healer makes a curse useful. The lowest-health uncursed foe is the preferred target, even when beyond the
-- Alchemist's normal reach (this is a debuff rather than a flask damage blow).
local function curseTarget(fight: Fight, u: Unit): Unit?
	local enemies = foesOf(fight, u)
	local healer = false
	for _, enemy in enemies do
		if enemy.class == "healer" or (Config.Combat.Heals :: any)[enemy.role] then
			healer = true
			break
		end
	end
	if not healer then
		return nil
	end
	local best: Unit? = nil
	local share = math.huge
	for _, enemy in enemies do
		if effectOf(fight, enemy, "curse") == 0 then
			local current = enemy.hp / enemy.maxHp
			if current < share then
				best, share = enemy, current
			end
		end
	end
	return best
end

-- Decide both whether a skill is worth its cooldown and which foe (if any) it should turn toward. Re-run this at
-- impact so a group that scattered or a team already healed does not waste the cooldown.
local function classWorth(fight: Fight, u: Unit, target: Unit, key: string, canHit: (Unit) -> boolean): (boolean, Unit?)
	local s = (Config.Combat.Skills :: any)[key]
	-- (a weapon's own skill is used as the behaviour it `does`)
	local does = s.does or key
	if s.ultimate then
		if s.kind == "team" and s.taken and s.steady then
			local threatened = 0
			local living = 0
			local enemies = foesOf(fight, u)
			for _, mate in fight.units do
				if mate.side == u.side and mate.hp > 0 then
					living += 1
					for _, enemy in enemies do
						if enemy.target == mate then
							threatened += 1
							break
						end
					end
				end
			end
			return threatened >= (if living == 1 then s.soloMinimum else s.minimum), nil
		elseif s.kind == "heal" and s.steady then
			local _, worth = sanctuaryMates(fight, u, s)
			return worth, nil
		else
			local chosen = if s.group
				then densest(fight, u, s.radius, canHit)
				else (if canHit(target) then target else nil)
			if not chosen then
				return false, nil
			end
			local enough = areaCount(fight, u, chosen, s) >= s.minimum
			return enough or chosen.rank == "boss" or chosen.rank == "miniboss", chosen
		end
	end
	if does == "taunt" then
		local _, worth = tauntable(fight, u)
		return worth, nil
	elseif does == "mend" then
		return lowestMate(fight, u, s.range, s.threshold) ~= nil, nil
	elseif does == "dash_strike" then
		return not fight.moves and canHit(target), nil
	elseif does == "healing_ring" then
		return #ringMates(fight, u, s) > 0, nil
	elseif does == "squad_tonic" then
		return attackersReady(fight, u) >= s.minimum, nil
	elseif does == "shield_wall" then
		local mates, living = threatenedMates(fight, u, s.range, 1)
		return #mates >= (if living == 1 then s.soloMinimum else s.minimum), nil
	elseif does == "ward" then
		local mates = threatenedMates(fight, u, s.range, s.below)
		return mates[1] ~= nil, nil
	elseif does == "cursed_flask" then
		local chosen = curseTarget(fight, u)
		return chosen ~= nil, chosen
	elseif does == "snare_arrow" then
		local chosen = snareTarget(fight, u, target, canHit)
		return chosen ~= nil, chosen
	elseif does == "acid_rain" then
		return canHit(target), densest(fight, u, s.radius, canHit) or target
	elseif does == "arrow_volley" or does == "frost_burst" then
		local chosen = densest(fight, u, s.radius, canHit)
		return chosen ~= nil and areaCount(fight, u, chosen :: Unit, s) >= s.minimum, chosen
	elseif does == "area_slash" then
		return canHit(target) and areaCount(fight, u, target, s) >= s.minimum, nil
	end
	return canHit(target), nil
end

-- A classed unit's ultimate: the last skill of its weapon's kit when that is one (a Mythic or Legendary weapon's).
local function ultimateOf(u: Unit): string?
	local key = u.kit[#u.kit]
	local s = if key then (Config.Combat.Skills :: any)[key] else nil
	return if s and s.ultimate then key else nil
end

-- A class wind-up is only considered when the ultimate can actually be announced now. Its normal beat can be
-- shorter than its wind-up; the aim resets the pending blow to the whole wind-up duration.
local function ultimateLead(fight: Fight, u: Unit): number
	local kind = kindOf(u)
	local key = ultimateOf(u)
	if not kind or not key then
		return 0
	end
	local s = (Config.Combat.Skills :: any)[key]
	if not s.windup or (u.skillReady[key] or math.huge) > fight.seconds then
		return 0
	end
	if not ultimateAllowed(fight, u, s) then
		return 0
	end
	local target = targetOf(fight, u)
	if not target then
		return 0
	end
	local worth = classWorth(fight, u, target, key, function(foe: Unit): boolean
		return not fight.moves or distance(u, foe) <= kind.reach + Config.Dungeon.Move.BlowSlack
	end)
	return if worth then s.windup else 0
end

-- A ready support skill can replace an attack even when its foe is too far away for the plain blow. Common skills
-- retain their old reach and aim timing, preserving tier-one fights.
local function supportReady(fight: Fight, u: Unit, target: Unit): boolean
	for index = #u.kit, 2, -1 do
		local key = u.kit[index]
		if
			noReachNeeded(key)
			and (u.skillReady[key] or math.huge) <= fight.seconds
			and ultimateAllowed(fight, u, (Config.Combat.Skills :: any)[key])
		then
			local worth = classWorth(fight, u, target, key, function(_foe: Unit): boolean
				return false
			end)
			if worth then
				return true
			end
		end
	end
	return false
end

-- A class attempts its highest unlocked, ready and worthwhile skill first; each one has its own clock.
local function classAim(fight: Fight, u: Unit, target: Unit, canHit: (Unit) -> boolean): string?
	for index = #u.kit, 1, -1 do
		local key = u.kit[index]
		local s = (Config.Combat.Skills :: any)[key]
		if (u.skillReady[key] or math.huge) <= fight.seconds and ultimateAllowed(fight, u, s) then
			local worth, chosen = classWorth(fight, u, target, key, canHit)
			if worth then
				if chosen then
					u.target = chosen
				end
				if s.ultimate then
					fight.ultimateAt[u.side] = fight.seconds
				end
				return key
			end
		end
	end
	return nil
end

-- A classed unit's blow: its selected skill or plain action. The five non-damaging skills each issue cast before
-- their first status or heal; Common skills keep their earlier event sequence.
local function classAct(fight: Fight, u: Unit, target: Unit, events: { Event })
	local K = Config.Classes
	local kind = kindOf(u)
	if u.skillNext then
		local key = u.skillKey
		local s = (Config.Combat.Skills :: any)[key]
		local does = s.does or key
		-- Do not retarget or re-evaluate Common skills on impact: their previous event stream must stay identical.
		local worth, chosen = true, nil :: Unit?
		if key ~= u.kit[1] then
			worth, chosen = classWorth(fight, u, target, key, function(foe: Unit): boolean
				return not fight.moves or distance(u, foe) <= kind.reach + Config.Dungeon.Move.BlowSlack
			end)
		end
		-- A support cast can aim from across the field, but its failed cast cannot turn into a ranged plain hit.
		if
			not worth
			and noReachNeeded(key)
			and fight.moves
			and distance(u, target) > kind.reach + Config.Dungeon.Move.BlowSlack
		then
			return
		end
		if worth then
			target = chosen or target
			if chosen then
				u.target = chosen
			end
			-- (Swift Hands: every skill, ultimates too, comes back sooner)
			local swift = if u.passives.swift_hands then 1 - Config.Classes.Passives.swift_hands.cooldown else 1
			u.skillReady[key] = fight.seconds + s.cooldown * swift
			if key ~= u.kit[1] then
				table.insert(events, {
					kind = "cast",
					from = u.id,
					to = if noReachNeeded(key) and does ~= "cursed_flask" then u.id else target.id,
					skill = key,
				})
			end
			if does == "taunt" then
				applyTaunt(fight, u, events, key)
				return
			elseif does == "mend" then
				local mate = lowestMate(fight, u, s.range, 1)
				if mate then
					classHeal(fight, u, mate, s.factor, events, key)
					return
				end
			elseif s.ultimate and s.kind == "team" and s.taken and s.steady then
				for _, mate in fight.units do
					if mate.side == u.side and mate.hp > 0 then
						addEffect(fight, mate, "taken", s.taken, s.seconds)
						addEffect(fight, mate, "steady", s.steady, s.seconds)
						status(events, u, mate, s.status, s.seconds, key)
					end
				end
				return
			elseif s.ultimate and s.kind == "heal" and s.steady then
				local mates = sanctuaryMates(fight, u, s)
				for index = 1, math.min(s.count, #mates) do
					local mate = mates[index]
					classHeal(fight, u, mate, s.factor, events, key)
					if addEffect(fight, mate, "steady", s.steady, s.seconds) then
						status(events, u, mate, s.status, s.seconds, key)
					end
				end
				return
			elseif does == "healing_ring" then
				local mates = ringMates(fight, u, s)
				for index = 1, math.min(s.count, #mates) do
					classHeal(fight, u, mates[index], s.factor, events, key)
				end
				return
			elseif does == "squad_tonic" then
				for _, mate in fight.units do
					if mate.side == u.side and mate.hp > 0 and addEffect(fight, mate, "dealt", s.dealt, s.seconds) then
						status(events, u, mate, "empowered", s.seconds, key)
					end
				end
				return
			elseif does == "shield_wall" then
				local mates = threatenedMates(fight, u, s.range, 1)
				for index = 1, math.min(s.count, #mates) do
					local mate = mates[index]
					if addEffect(fight, mate, "taken", s.taken, s.seconds) then
						status(events, u, mate, "walled", s.seconds, key)
					end
				end
				return
			elseif does == "ward" then
				local mates = threatenedMates(fight, u, s.range, s.below)
				local mate = mates[1]
				if mate then
					local amount =
						math.min(Combat.healAmount(u.attack, s.factor) * healShare(fight), mate.maxHp * s.share)
					giveBarrier(fight, u, mate, amount, s.seconds, events, key)
				end
				return
			elseif does == "cursed_flask" then
				if addEffect(fight, target, "curse", s.curse, s.seconds) then
					status(events, u, target, "cursed", s.seconds, key)
				end
				return
			elseif does == "dash_strike" then
				blow(fight, u, target, skillWeight(u, s), events, { skill = key }, s)
				return
			elseif does == "piercing_shot" then
				pierce(fight, u, target, key, skillWeight(u, s), events)
				return
			elseif s.kind == "single" then
				local weight = skillWeight(u, s)
				if s.barrier and target.barrierUntil > fight.seconds and target.barrier > 0 then
					weight *= s.barrier
				end
				blow(fight, u, target, weight, events, { skill = key }, s, { magic = kind.magic, ignore = s.ignore })
				return
			else
				local weight = skillWeight(u, s)
				local targets = area(fight, u, target, key, weight, events, { magic = kind.magic })
				local trait = traitOf(u)
				if trait and trait.key == "echo" and key == trait.skill then
					u.echo = {
						at = fight.seconds + trait.delay,
						key = key,
						targets = targets,
						weight = weight * trait.share,
					}
				end
				return
			end
		end
	end
	if u.class == "healer" then
		local mate = lowestMate(fight, u, kind.reach, K.HealThreshold)
		if mate then
			classHeal(fight, u, mate, K.PlainHeal, events)
			return
		end
	end
	blow(fight, u, target, kind.factor, events, nil, nil, { magic = kind.magic })
end

-- ===== Walking (the positional mode) =====

-- How near a fighter must be its target to strike: a classed one by its class, a ranged one keeps its distance.
reachOf = function(attacker: Unit): number
	local m = Config.Dungeon.Move
	local kind = kindOf(attacker)
	if kind then
		return kind.reach
	end
	-- (a world boss never walks: its bolt reaches the whole field)
	if attacker.still then
		return math.huge
	end
	return if (Config.Combat.Ranged :: any)[attacker.role] then m.RangedStuds else m.MeleeStuds
end

-- Whether a blow may be aimed at or land on `target` now: always outside the positional mode.
local function canStrike(fight: Fight, attacker: Unit, target: Unit): boolean
	return not fight.moves or distance(attacker, target) <= reachOf(attacker) + Config.Dungeon.Move.BlowSlack
end

-- How fast a fighter walks now, in studs a second (a stung one slowly).
local function walkRate(fight: Fight, u: Unit): number
	-- (monsters walk faster; in a fair fight, the Arena's, both sides are slimes and walk alike)
	local speed = Combat.walkSpeed(u.speed, u.side ~= "squad" and not fight.fair)
		* (if u.slowUntil > fight.seconds then 1 - u.slowBy else 1)
		* u.moveMul
	return math.max(speed, 1e-3)
end

-- One step of a walk toward (x, z), at the fighter's own speed (a stung one slowly), facing `toward`. Given `reach`, it
-- stops part way where `toward` comes within it, and says whether it is in reach now. A "move" event goes out when it
-- sets off, or every SyncSeconds of a long walk.
local function stepTo(
	fight: Fight,
	u: Unit,
	toward: Unit,
	x: number,
	z: number,
	dt: number,
	events: { Event },
	reach: number?
): boolean
	local speed = walkRate(fight, u)
	local gx, gz = x - u.x, z - u.z
	local left = math.sqrt(gx * gx + gz * gz)
	local travel = math.min(speed * dt, left)
	if left > 1e-6 then
		u.x += gx / left * travel
		u.z += gz / left * travel
	end
	local remaining = left - travel
	-- (in reach part way along the walk: it stops there)
	local near = reach ~= nil
		and distance(u, toward) <= reach + 1e-4
		and (remaining <= 1e-3 or free(fight, u, toward, u.x, u.z))
	if near then
		remaining = 0
	end
	if remaining > 0.05 and (not u.walking or fight.seconds - u.sentAt >= Config.Dungeon.Move.SyncSeconds) then
		u.sentAt = fight.seconds
		table.insert(events, {
			kind = "move",
			from = u.id,
			to = toward.id,
			x = u.x,
			z = u.z,
			tx = x,
			tz = z,
			seconds = remaining / speed,
		})
	end
	u.walking = remaining > 0.05
	return near
end

-- A fighter with a target out of its reach walks toward the place it has picked round it, at its own speed (a stung one
-- slowly), and stops where it is in reach. True when it is in reach now. A "move" event goes out when it sets off, changes
-- its mind, or every SyncSeconds of a long walk.
local function walk(fight: Fight, attacker: Unit, target: Unit, dt: number, events: { Event }): boolean
	local m = Config.Dungeon.Move
	local reach = reachOf(attacker)
	-- (its places round the target are `span` from the target's middle: outside a big one's body)
	local span = reach + target.girth
	local dx, dz = attacker.x - target.x, attacker.z - target.z
	local d = math.sqrt(dx * dx + dz * dz)
	-- (in reach: it stops, unless it is still on its way and has come within MinApart of somebody)
	if d <= span + 1e-4 and (not attacker.walking or free(fight, attacker, target, attacker.x, attacker.z)) then
		attacker.walking = false
		return true
	end
	local picked = attacker.slotOf == target.id
	local slotX, slotZ = 0, 0
	if picked then
		slotX = target.x + math.cos(attacker.slotAngle) * span
		slotZ = target.z + math.sin(attacker.slotAngle) * span
	end
	if not picked or not free(fight, attacker, target, slotX, slotZ) then
		local bearing = if d > 1e-6 then math.atan2(dz, dx) else 0
		local chosen = bearing
		for _, degrees in m.SlotAngles do
			local angle = bearing + math.rad(degrees)
			if free(fight, attacker, target, target.x + math.cos(angle) * span, target.z + math.sin(angle) * span) then
				chosen = angle
				break
			end
		end
		if not picked or chosen ~= attacker.slotAngle then
			attacker.sentAt = -math.huge
		end
		attacker.slotAngle, attacker.slotOf = chosen, target.id
		slotX = target.x + math.cos(chosen) * span
		slotZ = target.z + math.sin(chosen) * span
	end
	return stepTo(fight, attacker, target, slotX, slotZ, dt, events, reach)
end

-- A Warrior whose Dash Strike is ready and whose target stands 7-18 studs away rushes to its reach instead of walking,
-- and its coming blow is the Dash Strike. True when it dashed.
local function dash(fight: Fight, u: Unit, target: Unit, events: { Event }): boolean
	local s = (Config.Combat.Skills :: any).dash_strike
	if u.class ~= "warrior" or (u.skillReady.dash_strike or math.huge) > fight.seconds then
		return false
	end
	local d = distance(u, target)
	if d < s.minStuds or d > s.maxStuds then
		return false
	end
	-- A ready Mythic Whirlwind takes precedence at the edge of melee range. Lower tiers keep their old dash.
	local kind = kindOf(u)
	local key = ultimateOf(u)
	if kind and key then
		local ultimate = (Config.Combat.Skills :: any)[key]
		if (u.skillReady[key] or math.huge) <= fight.seconds and ultimateAllowed(fight, u, ultimate) then
			local worth = classWorth(fight, u, target, key, function(foe: Unit): boolean
				return not fight.moves or distance(u, foe) <= kind.reach + Config.Dungeon.Move.BlowSlack
			end)
			if worth then
				return false
			end
		end
	end
	local span = reachOf(u) + target.girth
	local bearing = math.atan2(u.z - target.z, u.x - target.x)
	local tx, tz = target.x + math.cos(bearing) * span, target.z + math.sin(bearing) * span
	table.insert(events, {
		kind = "move",
		from = u.id,
		to = target.id,
		x = u.x,
		z = u.z,
		tx = tx,
		tz = tz,
		seconds = s.seconds,
		dash = true,
	})
	u.x, u.z = tx, tz
	u.walking, u.slotAngle, u.slotOf = false, bearing, target.id
	u.aimed, u.skillNext, u.skillKey = true, true, "dash_strike"
	u.cooldown = math.max(u.cooldown, s.seconds)
	table.insert(events, { kind = "aim", from = u.id, to = target.id, skill = "dash_strike" })
	return true
end

-- ===== Where each class stands (Config.Classes.Stand) =====

-- The team-mate a back-liner stands behind: the nearest living Guardian, else the nearest living front-row mate whose
-- class does not stand behind; nil when there is none.
local function shieldOf(fight: Fight, u: Unit): Unit?
	local S = Config.Classes.Stand
	local guardian: Unit? = nil
	local front: Unit? = nil
	local gd, fd = math.huge, math.huge
	for _, mate in fight.units do
		if mate ~= u and mate.side == u.side and mate.hp > 0 then
			local d = distance(u, mate)
			if mate.class == "guardian" then
				if d < gd then
					guardian, gd = mate, d
				end
			elseif mate.row == "front" and not (mate.class and (S.Behind :: any)[mate.class]) and d < fd then
				front, fd = mate, d
			end
		end
	end
	return guardian or front
end

-- The nearest living melee foe that is after `u` within `studs` (further for a back-liner under Protect Backline), or nil.
local function chaserOf(fight: Fight, u: Unit, studs: number): Unit?
	local S = Config.Classes.Stand
	if fight.tactics[u.side] == "protect" and (u.row == "middle" or u.row == "back") then
		studs *= Config.Classes.Tactics.protect.danger
	end
	local best: Unit? = nil
	local bestD = studs
	for _, foe in foesOf(fight, u) do
		if foe.target == u and reachOf(foe) <= S.MeleeReach then
			local d = distance(u, foe)
			if d <= bestD then
				best, bestD = foe, d
			end
		end
	end
	return best
end

-- The first free place `ring` from the target, from `bearing` round it (Config.Dungeon.Move.SlotAngles), or nil.
local function placeRound(fight: Fight, u: Unit, target: Unit, ring: number, bearing: number): (number?, number?)
	-- (`ring` is from the target's skin)
	ring += target.girth
	for _, degrees in Config.Dungeon.Move.SlotAngles do
		local angle = bearing + math.rad(degrees)
		local x, z = keepIn(fight, target.x + math.cos(angle) * ring, target.z + math.sin(angle) * ring)
		if free(fight, u, target, x, z) then
			return x, z
		end
	end
	return nil, nil
end

-- Its place by its class, or nil to walk to its target as any fighter does: a Guardian on its squishy team-mates' side of
-- its target, between the two; a back-liner on the line from its target through its shield.
local function placeOf(fight: Fight, u: Unit, target: Unit): (number?, number?)
	local S = Config.Classes.Stand
	local reach = reachOf(u)
	if u.class == "guardian" then
		local cx, cz, n = 0, 0, 0
		for _, mate in fight.units do
			if mate.side == u.side and mate.hp > 0 and mate.class and (Config.Classes.Squishy :: any)[mate.class] then
				cx += mate.x
				cz += mate.z
				n += 1
			end
		end
		if n == 0 then
			return nil, nil
		end
		return placeRound(fight, u, target, reach - S.Margin, math.atan2(cz / n - target.z, cx / n - target.x))
	end
	if not (u.class and (S.Behind :: any)[u.class]) then
		return nil, nil
	end
	local shield = shieldOf(fight, u)
	if not shield then
		return nil, nil
	end
	local dx, dz = shield.x - target.x, shield.z - target.z
	local d = math.sqrt(dx * dx + dz * dz)
	local ring = reach - S.Margin
	if not (S.Far :: any)[u.class] then
		ring = math.min(ring, d - target.girth + S.BehindStuds)
	end
	local bearing = if d > 1e-6 then math.atan2(dz, dx) else math.atan2(u.z - target.z, u.x - target.x)
	return placeRound(fight, u, target, ring, bearing)
end

-- The Healer a classed slime falls back to now (Config.Classes.Stand.Retreat), or nil: it starts under `below` of its
-- health and stops past `back`. A Guardian holds its line and a Healer has nobody to fall back to.
local function havenOf(fight: Fight, u: Unit): Unit?
	local R = Config.Classes.Stand.Retreat
	if not u.class or u.class == "guardian" or u.class == "healer" then
		return nil
	end
	local share = u.hp / u.maxHp
	if u.retreating and share >= R.back then
		u.retreating = false
	elseif not u.retreating and share < R.below then
		u.retreating = true
	end
	if not u.retreating then
		return nil
	end
	local best: Unit? = nil
	local bestD = math.huge
	for _, mate in fight.units do
		if mate ~= u and mate.side == u.side and mate.hp > 0 and mate.class == "healer" then
			local d = distance(u, mate)
			if d < bestD then
				best, bestD = mate, d
			end
		end
	end
	return best
end

-- The marked ground `u` stands on or just beside (within Config.Classes.Stand.DodgeMargin of its edge, so it does not
-- walk back in) and can leave in time: where it walks to get off, and whether it is still on it (false: it waits just
-- beside it). The ground: a foe's telegraphed special (one with a `windup`) about to land round its target (a splash or
-- a bomb; not when `u` is that target: it is struck wherever it goes) or round itself (an "all"), or an area special's
-- fixed ground, charging or on its way (its target too may step off it). Nil when there is none. (A binder's puddle only
-- slows: not worth leaving the fight for.)
-- It is not sharp-witted (the owner, 2026-11-26: the slimes dodged too well): it sees a mark only DodgeReact seconds
-- after it was laid, and an area special's part at all only DodgeChance of the time (rolled once a slime a part).
local function markedOf(fight: Fight, u: Unit): (number?, number?, boolean?)
	local S = Config.Classes.Stand
	local margin = S.DodgeMargin
	local rate = walkRate(fight, u)
	local function off(s: any, part: Part, left: number, laid: number, fixed: boolean?): (number?, number?, boolean?)
		if laid >= S.DodgeReact - 1e-6 and inPart(s, part, u.x, u.z, margin) then
			if fixed then
				local held: any = part
				local seen = held.seen or {}
				held.seen = seen
				if seen[u] == nil then
					seen[u] = fight.rng:next() < S.DodgeChance
				end
				if not seen[u] then
					return nil, nil, nil
				end
			end
			local ex, ez = exitOf(s, part, u.x, u.z, margin)
			local on = inPart(s, part, u.x, u.z, 0)
			-- (just off it, it waits there to the end, never walking back in at the last moment)
			if not on or math.sqrt((ex - u.x) ^ 2 + (ez - u.z) ^ 2) <= rate * math.max(left, 0) then
				return ex, ez, on
			end
		end
		return nil, nil, nil
	end
	for _, each in fight.strikes do
		if each.owner.side ~= u.side then
			-- (on its way: its charge is over, long enough to be seen)
			local ex, ez, on =
				off((Config.Combat.Skills :: any)[each.key], each.part, each.at - fight.seconds, math.huge, true)
			if ex then
				return ex, ez, on
			end
		end
	end
	for _, pool in fight.pools do
		if pool.owner.side ~= u.side then
			-- (a pool left behind: it walks out of it, if it noticed it, and need not wait beside it)
			local ex, ez, on =
				off((Config.Combat.Skills :: any)[pool.key], pool.part, pool.untilAt - fight.seconds, math.huge, true)
			if ex and on then
				return ex, ez, on
			end
		end
	end
	for _, foe in fight.units do
		local s = if foe.side ~= u.side
				and foe.hp > 0
				and foe.aimed
				and foe.skillNext
			then (Config.Combat.Skills :: any)[foe.skillKey]
			else nil
		if s and s.windup then
			local left = math.max(foe.cooldown, 0)
			local laid = if foe.picks then fight.seconds - foe.specialAt else s.windup - left
			local zone = foe.zone
			if s.kind == "area" and zone then
				for index, part in zone.parts do
					local ex, ez, on = off(s, part, left + (s.travel or 0) + (index - 1) * (s.stagger or 0), laid, true)
					if ex then
						return ex, ez, on
					end
				end
			else
				local prey = foe.target
				local part: Part? = nil
				local r = 0
				if s.kind == "all" then
					part, r = { x = foe.x, z = foe.z, dx = 1, dz = 0 }, Config.Dungeon.Move.AreaStuds
				elseif prey and prey ~= u and (s.kind == "splash" or s.kind == "bomb") then
					part, r = { x = prey.x, z = prey.z, dx = 1, dz = 0 }, s.radius or Config.Dungeon.Move.SplashStuds
				end
				if part then
					local ex, ez, on = off({ shape = "circle", radius = r }, part, left, laid)
					if ex then
						return ex, ez, on
					end
				end
			end
		end
	end
	return nil, nil, nil
end

-- How a classed fighter moves this step by its class, before it would walk to its target as any fighter does: falling
-- back to its Healer, a Ranger stepping back from a melee foe, a Healer or Alchemist running to its shield, or taking
-- its place. True or false: it moved by its class and its target is (not) in reach; nil: it walks as any fighter does.
local function stand(fight: Fight, u: Unit, target: Unit, dt: number, events: { Event }): boolean?
	local S = Config.Classes.Stand
	local reach = reachOf(u)
	-- (off marked ground first; a Guardian holds its line)
	if u.class ~= "guardian" then
		local ex, ez, on = markedOf(fight, u)
		if ex and ez then
			if not on then
				-- (already off it: it waits at the edge until the blow has landed)
				u.walking = false
			else
				local x, z = keepIn(fight, ex, ez)
				stepTo(fight, u, target, x, z, dt, events)
			end
			return distance(u, target) <= reach + 1e-4
		end
	end
	local haven = havenOf(fight, u)
	if haven then
		local foes = foesOf(fight, u)
		-- (it still strikes whatever comes into its reach)
		if not u.tauntBy and distance(u, target) > reach + 1e-4 then
			for _, foe in foes do
				if distance(u, foe) <= reach then
					u.target, target = foe, foe
					break
				end
			end
		end
		local nearest: Unit? = nil
		local nearD = math.huge
		for _, foe in foes do
			local d = distance(haven, foe)
			if d < nearD then
				nearest, nearD = foe, d
			end
		end
		local ax, az = 0, 0
		if nearest and nearD > 1e-6 then
			ax, az = (haven.x - nearest.x) / nearD, (haven.z - nearest.z) / nearD
		end
		local beside = S.Retreat.besideStuds
		local x, z = keepIn(fight, haven.x + ax * beside, haven.z + az * beside)
		if (u.x - x) ^ 2 + (u.z - z) ^ 2 > S.HoldStuds * S.HoldStuds then
			stepTo(fight, u, target, x, z, dt, events)
		else
			u.walking = false
		end
		return distance(u, target) <= reach + 1e-4
	end
	if u.class == "ranger" then
		local chaser = chaserOf(fight, u, S.KiteStuds)
		if chaser then
			local dx, dz = u.x - chaser.x, u.z - chaser.z
			local d = math.sqrt(dx * dx + dz * dz)
			if d > 1e-6 then
				local x, z = keepIn(fight, u.x + dx / d * S.KiteStep, u.z + dz / d * S.KiteStep)
				if
					(x - u.x) ^ 2 + (z - u.z) ^ 2 > 1
					and (x - target.x) ^ 2 + (z - target.z) ^ 2 <= (reach + target.girth) ^ 2
					and free(fight, u, nil, x, z)
				then
					stepTo(fight, u, chaser, x, z, dt, events)
					return distance(u, target) <= reach + 1e-4
				end
			end
		end
	elseif u.class == "healer" or u.class == "alchemist" then
		local chaser = chaserOf(fight, u, S.RunStuds)
		local shield = if chaser then shieldOf(fight, u) else nil
		if chaser and shield then
			local dx, dz = shield.x - chaser.x, shield.z - chaser.z
			local d = math.sqrt(dx * dx + dz * dz)
			if d > 1e-6 then
				local x, z = keepIn(fight, shield.x + dx / d * S.RunBehind, shield.z + dz / d * S.RunBehind)
				if (x - u.x) ^ 2 + (z - u.z) ^ 2 > S.HoldStuds * S.HoldStuds then
					stepTo(fight, u, chaser, x, z, dt, events)
					return distance(u, target) <= reach + 1e-4
				end
			end
		end
	end
	local x, z = placeOf(fight, u, target)
	if not x or not z then
		return nil
	end
	local inReach = distance(u, target) <= reach + 1e-4
	if inReach and (u.x - x) ^ 2 + (u.z - z) ^ 2 <= S.HoldStuds * S.HoldStuds then
		u.walking = false
		return true
	end
	stepTo(fight, u, target, x, z, dt, events)
	return distance(u, target) <= reach + 1e-4
end

-- A Ranger's or Mage's Hop: a living foe going for it within DangerStuds, and its hop ready, it jumps up to HopStuds
-- straight away from that foe to a free spot inside the fight's radius. Its beat runs on.
local function hop(fight: Fight, u: Unit, events: { Event })
	local K = Config.Classes
	local every = if u.class then (K.HopCooldown :: any)[u.class] else nil
	if not every or u.hopReady > fight.seconds then
		return
	end
	local danger: Unit? = nil
	local nearest = K.DangerStuds
	if fight.tactics[u.side] == "protect" and (u.row == "middle" or u.row == "back") then
		nearest *= Config.Classes.Tactics.protect.danger
	end
	for _, foe in foesOf(fight, u) do
		local d = distance(u, foe)
		if foe.target == u and d <= nearest then
			danger, nearest = foe, d
		end
	end
	if not danger then
		return
	end
	local dx, dz = u.x - danger.x, u.z - danger.z
	local length = math.sqrt(dx * dx + dz * dz)
	if length < 1e-6 then
		dx, dz, length = 1, 0, 1
	end
	dx, dz = dx / length, dz / length
	-- (it leans toward its shield, so the foe after it runs into the Guardian)
	local shield = shieldOf(fight, u)
	if shield then
		local sx, sz = shield.x - u.x, shield.z - u.z
		local apart = math.sqrt(sx * sx + sz * sz)
		if apart > Config.Dungeon.Move.MinApart then
			local lean = K.Stand.HopLean
			dx, dz = dx + sx / apart * lean, dz + sz / apart * lean
			local l = math.sqrt(dx * dx + dz * dz)
			if l > 1e-6 then
				dx, dz = dx / l, dz / l
			end
		end
	end
	for _, share in K.HopTries do
		local x, z = u.x + dx * K.HopStuds * share, u.z + dz * K.HopStuds * share
		local radius = fight.radius
		if radius then
			local r = math.sqrt(x * x + z * z)
			if r > radius then
				x, z = x * radius / r, z * radius / r
			end
		end
		if (x - u.x) ^ 2 + (z - u.z) ^ 2 > 1 and free(fight, u, nil, x, z) then
			table.insert(events, {
				kind = "move",
				from = u.id,
				to = danger.id,
				x = u.x,
				z = u.z,
				tx = x,
				tz = z,
				seconds = K.HopSeconds,
				hop = true,
			})
			u.x, u.z = x, z
			u.walking, u.sentAt = false, -math.huge
			u.hopReady = fight.seconds + every
			return
		end
	end
end

-- ===== The monsters' new ways (Config.Dungeon, docs/MONSTER-SYSTEM-V2.md) =====

-- The "warded" status of a shield that has no end of its own: the client shows it until a "warded" status of 0 says it broke.
local WARD_SHOWN = 3600

-- Whether a splitter of this side may divide now: its copies would not take the side past MaxAlive (the splitter itself goes).
local function splitRoom(fight: Fight, u: Unit): boolean
	local living = 0
	for _, other in fight.units do
		if other.side == u.side and other.hp > 0 then
			living += 1
		end
	end
	return living - 1 + Config.Dungeon.Split.copies <= Config.Dungeon.MaxAlive
end

-- The splitter is replaced by its copies (never splitting, each Split.hp of its max HP). It is not "fallen": it did not die,
-- the "split" event says what stands in its place.
local function divide(fight: Fight, u: Unit, events: { Event })
	local S = Config.Dungeon.Split
	local key = u.splitKey
	u.hp, u.splitKey, u.splitAt = 0, "", 0
	local copies: { { id: string, x: number, z: number, hp: number } } = {}
	for index = 1, S.copies do
		local fighter: any = {
			id = u.id .. "c" .. index,
			attack = u.attack,
			defence = u.defence,
			speed = u.speed,
			hp = u.maxHp * S.hp,
			role = u.role,
			skills = {},
			defRole = u.rank,
			copy = true,
			x = u.x + (index - (S.copies + 1) / 2) * 2 * S.apart,
			z = u.z,
		}
		local joined = unit(fighter, u.side, fight.rng, fight.seconds)
		table.insert(fight.units, joined)
		table.insert(copies, { id = joined.id, x = joined.x, z = joined.z, hp = joined.hp })
	end
	table.insert(events, { kind = "split", from = u.id, to = u.id, skill = key, copies = copies })
end

-- A splitter at Split.at of its health announces its division (an "aim" at itself, `seconds` long), stands still through it
-- and divides, unless enough damage kills it first or the cap has no room: then it just keeps fighting, for good.
local function splitStep(fight: Fight, events: { Event })
	for index = 1, #fight.units do
		local u = fight.units[index]
		if u.hp <= 0 or u.splitKey == "" then
			continue
		end
		if u.splitAt == 0 then
			if u.hp <= u.maxHp * Config.Dungeon.Split.at then
				if splitRoom(fight, u) then
					local windup = (Config.Combat.Skills :: any)[u.splitKey].windup
					u.splitAt = fight.seconds + windup
					table.insert(events, { kind = "aim", from = u.id, to = u.id, skill = u.splitKey, seconds = windup })
				else
					u.splitKey = ""
				end
			end
		elseif fight.seconds >= u.splitAt - 1e-6 then
			if splitRoom(fight, u) then
				divide(fight, u, events)
			else
				u.splitAt, u.splitKey = 0, ""
			end
		end
	end
end

-- Whether a world boss's court has room for one more: fewer than Config.Raid.MaxCourt of its side's summons stand.
local function courtRoom(fight: Fight, u: Unit): boolean
	local standing = 0
	for _, other in fight.units do
		if other.copy and other.side == u.side and other.hp > 0 then
			standing += 1
		end
	end
	return standing < Config.Raid.MaxCourt
end

-- A boss passes each of its phases as its health falls to the phase's `at` (Config.Dungeon.Phases): it may strike harder
-- (`harder` times its attack), trade a special for a stronger one (`swap`, the new one ready when the old one would be)
-- and call a monster (`summon`, a def id: the caller adds it, Dungeon.summoned). A region boss still standing Enrage.after
-- seconds after it joined is enraged: harder and quicker. Each says so in a "phase" event.
local function phaseStep(fight: Fight, events: { Event })
	for _, u in fight.units do
		if u.hp <= 0 then
			if u.world and not u.courtGone then
				-- (a world boss falls: its court falls with it)
				u.courtGone = true
				for _, other in fight.units do
					if other.copy and other.side == u.side and other.hp > 0 then
						other.hp = 0
						table.insert(events, { kind = "fallen", from = u.id, to = other.id })
					end
				end
			end
			continue
		end
		local E: any = if u.world then Config.Raid.Frenzy else Config.Dungeon.Enrage
		local next = u.phases[u.phase + 1]
		if next and u.hp <= u.maxHp * next.at then
			u.phase += 1
			u.attack *= next.harder or 1
			u.skillGap = next.gap or u.skillGap
			for old, new in next.swap or {} do
				local index = table.find(u.skills, old)
				if index then
					u.skills[index] = new
					u.skillReady[new] = u.skillReady[old]
				end
			end
			-- (new specials, each ready part of its cooldown in, as at the opening)
			for _, key in next.teach or {} do
				table.insert(u.skills, key)
				u.skillReady[key] = fight.seconds
					+ (Config.Combat.Skills :: any)[key].cooldown * Config.Classes.OpeningShare * u.cdMul
			end
			-- (a monster of a `court` phase is called below, once the court has room)
			if next.court then
				u.calling = next.summon
			end
			table.insert(events, {
				kind = "phase",
				from = u.id,
				to = u.id,
				phase = u.phase,
				summon = if next.court then nil else next.summon,
			})
		end
		if u.calling and courtRoom(fight, u) then
			table.insert(
				events,
				{ kind = "phase", from = u.id, to = u.id, phase = u.phase, summon = u.calling, called = true }
			)
			u.calling = nil
		end
		if u.rank == "boss" and not u.enraged and fight.seconds - u.joinedAt >= E.after then
			u.enraged = true
			u.attack *= E.attack
			u.beatMul *= E.beat
			u.cdMul *= E.cooldown or 1
			table.insert(
				events,
				{ kind = "phase", from = u.id, to = u.id, enraged = true, frenzy = if u.world then true else nil }
			)
		end
		-- (its shell breaks at once when the monster it needed falls)
		if
			u.shellNeeds
			and u.barrier > 0
			and u.barrierUntil > fight.seconds
			and not livingDef(fight, u, u.shellNeeds)
		then
			u.barrier, u.shellNeeds = 0, nil
			table.insert(events, { kind = "status", to = u.id, status = "warded", seconds = 0, broken = true })
		end
	end
end

-- A Warded elite's shield comes back whole after `back` seconds without taking a blow.
local function wardStep(fight: Fight, events: { Event })
	for _, u in fight.units do
		if u.ward > 0 and u.hp > 0 and u.barrier < u.ward and fight.seconds - u.hurtAt >= u.wardBack then
			u.barrier, u.barrierUntil = u.ward, math.huge
			status(events, nil, u, "warded", WARD_SHOWN, nil)
		end
	end
end

-- Bramble Ward: every `every` seconds of fight time its wearer gets a thorn barrier (giveBarrier keeps the larger ward).
local function brambleStep(fight: Fight, events: { Event })
	local P = Config.Classes.Passives.bramble_ward
	for _, u in fight.units do
		if u.passives.bramble_ward and u.hp > 0 and fight.seconds >= u.passiveAt.bramble_ward - 1e-6 then
			u.passiveAt.bramble_ward += P.every
			giveBarrier(fight, u, u, u.maxHp * P.share, P.seconds, events, "bramble_ward")
			table.insert(events, { kind = "trait", from = u.id, to = u.id, trait = "bramble_ward" })
		end
	end
end

-- Lucky Twig and Swift Hands never go off: as their wearer joins, a "status" that lasts the fight shows them on it (the
-- client wears their aura, taken off as the wearer falls).
local function quietStep(fight: Fight, events: { Event })
	for _, u in fight.units do
		local at = u.passiveAt.shown
		if at and u.hp > 0 and fight.seconds >= at - 1e-6 then
			u.passiveAt.shown = math.huge
			for _, key in { "lucky_twig", "swift_hands" } do
				if u.passives[key] then
					status(events, u, u, key, Config.Classes.Passives[key].shownSeconds, key)
				end
			end
		end
	end
end

-- A binder's puddles: until they run out, every foe of the binder standing inside runs at (1 - slow) speed (a stronger slow
-- it already has is left), the slow lingering a moment once it steps out. A "slowed" status goes out when it begins.
local function puddleStep(fight: Fight, events: { Event })
	local B = Config.Dungeon.Binder
	local kept: { { owner: Unit, x: number, z: number, untilAt: number, key: string } } = {}
	for _, puddle in fight.puddles do
		if puddle.untilAt <= fight.seconds then
			continue
		end
		table.insert(kept, puddle)
		for _, u in fight.units do
			local inside = not fight.moves or (u.x - puddle.x) ^ 2 + (u.z - puddle.z) ^ 2 <= B.radius * B.radius
			if u.side ~= puddle.owner.side and u.hp > 0 and inside then
				if not (u.slowUntil > fight.seconds and u.slowBy > B.slow) then
					local fresh = u.slowUntil - fight.seconds < B.linger / 2
					u.slowUntil, u.slowBy = fight.seconds + B.linger, B.slow
					if fresh then
						status(events, puddle.owner, u, "slowed", B.linger, puddle.key)
					end
				end
			end
		end
	end
	fight.puddles = kept
end

-- Moves the fight on by one step and returns what happened in it. Nothing changes once there is a winner.
function Combat.step(fight: Fight, dt: number): { Event }
	local events: { Event } = {}
	if fight.winner then
		return events
	end
	local c = Config.Combat
	fight.seconds += dt
	splitStep(fight, events)
	phaseStep(fight, events)
	wardStep(fight, events)
	brambleStep(fight, events)
	quietStep(fight, events)
	puddleStep(fight, events)
	strikeStep(fight, events)
	poolStep(fight, events)
	for _, attacker in fight.units do
		-- (a splitter stands still through its wind-up)
		if attacker.hp > 0 and attacker.splitAt == 0 then
			-- Echo uses neither a fresh aim nor a beat; stun at its scheduled moment cancels it.
			local echo = attacker.echo
			if echo and fight.seconds + 1e-6 >= echo.at then
				attacker.echo = nil
				if attacker.stunnedUntil <= echo.at then
					local special = (Config.Combat.Skills :: any)[echo.key]
					for index, enemy in echo.targets do
						if enemy.hp > 0 then
							blow(fight, attacker, enemy, echo.weight, events, {
								skill = echo.key,
								echo = true,
								splash = if index > 1 then true else nil,
							}, special, { magic = kindOf(attacker).magic })
						end
					end
				end
			end
			if attacker.barrierUntil <= fight.seconds then
				attacker.barrier = 0
			end
			local kind = kindOf(attacker)
			local aimed = if kind and attacker.aimed then (Config.Combat.Skills :: any)[attacker.skillKey] else nil
			if fight.moves and kind and not (aimed and aimed.ultimate and aimed.windup) then
				hop(fight, attacker, events)
			end
			-- (positional mode: a fighter that has announced its blow stands still; any other walks toward its target, and
			-- until it is in reach its beat stops short of the announcement)
			local inReach = true
			if fight.moves and not attacker.aimed then
				local target = targetOf(fight, attacker)
				if target then
					if kind and supportReady(fight, attacker, target) then
						inReach = true
					else
						-- (a classed fighter first moves by its class: Config.Classes.Stand)
						local placed = if kind then stand(fight, attacker, target, dt, events) else nil
						inReach = if placed ~= nil
							then placed
							else dash(fight, attacker, target, events) or walk(fight, attacker, target, dt, events)
					end
				else
					attacker.walking = false
				end
			end
			local before = attacker.cooldown
			local lead = leadOf(fight, attacker)
			if kind and not attacker.aimed then
				lead = math.max(lead, ultimateLead(fight, attacker))
			end
			-- (a stung fighter's beat runs slow)
			attacker.cooldown -= dt * (if attacker.slowUntil > fight.seconds then 1 - attacker.slowBy else 1)
			if not inReach then
				attacker.cooldown = math.max(attacker.cooldown, math.min(before, lead + 0.001))
			end
			-- the blow is announced a moment before it lands, so the client can show the wind-up (and the skill's name)
			if not attacker.aimed and attacker.cooldown <= lead then
				local target = targetOf(fight, attacker)
				if
					target
					and not canStrike(fight, attacker, target)
					and not (kind and supportReady(fight, attacker, target))
				then
					-- (positional mode: a target picked just now is out of reach; it walks there first)
					attacker.cooldown = lead + 0.001
				elseif target then
					attacker.aimed = true
					local key = nextKey(attacker)
					local s = if key then (c.Skills :: any)[key] else nil
					if kind then
						local own = classAim(fight, attacker, target, function(foe: Unit): boolean
							return canStrike(fight, attacker, foe)
						end)
						target = attacker.target or target
						attacker.skillNext = own ~= nil
						key = own
						if own then
							local selected = (c.Skills :: any)[own]
							if selected.ultimate and selected.windup then
								-- An ultimate keeps its whole telegraph even if its plain beat was almost finished.
								attacker.cooldown = math.max(attacker.cooldown, selected.windup)
							end
						end
					elseif attacker.picks then
						-- (a special picked by the fight: its cooldown starts now and an area fixes its ground)
						attacker.target, attacker.zone = target, nil
						key = chosenKey(fight, attacker)
						attacker.skillNext = key ~= nil
						local picked = if key then (c.Skills :: any)[key] else nil
						if key and picked then
							attacker.specialAt = fight.seconds
							attacker.skillReady[key] = fight.seconds + picked.cooldown * attacker.cdMul
							attacker.cooldown = math.max(attacker.cooldown, picked.windup or 0)
							attacker.zone = if picked.kind == "area" then zoneOf(fight, attacker, target, key) else nil
						end
					elseif s and s.kind == "mend" then
						-- (a mend special is announced on the heal turn; a healer with nobody wounded strikes a plain blow)
						attacker.skillNext = false
						if mendSpecial(attacker, attacker.mends + 1) then
							for _, other in fight.units do
								if
									other ~= attacker
									and other.side == attacker.side
									and other.hp > 0
									and other.hp < other.maxHp
								then
									attacker.skillNext = true
									break
								end
							end
						end
					else
						local first = (c.Skills :: any)[attacker.skills[1]]
						local turn = s ~= nil and ((attacker.blows + 1) % first.every == 0 or attacker.owed)
						if turn and s.windup then
							-- (a wind-up special only when its full charge was announced, SpecialGap after the last began;
							-- too early, this blow is plain and the special waits for the next)
							if lead < s.windup - 1e-6 then
								attacker.owed, turn = true, false
							else
								attacker.owed, attacker.specialAt = false, fight.seconds
								-- (the gap opened part way through a beat: the blow waits so its charge still plays whole)
								if before < s.windup then
									attacker.cooldown = s.windup
								end
							end
						end
						attacker.skillNext = turn
					end
					attacker.skillKey = key or ""
					table.insert(events, {
						kind = "aim",
						from = attacker.id,
						to = (target :: Unit).id,
						skill = if attacker.skillNext then key else nil,
						zone = if attacker.skillNext then attacker.zone else nil,
					})
				end
			end
			if attacker.cooldown <= 0 then
				attacker.aimed = false
				-- (a little off the beat each time, so fighters of the same speed drift apart; a class has its own beat)
				attacker.cooldown += Combat.cooldown(attacker.speed) * (if kind then kind.beat else 1) / attacker.beatMul * (1 + (fight.rng:next() * 2 - 1) * c.CooldownJitter)
				if heal(fight, attacker, events) then
					attacker.skillNext = false
					continue
				end
				local target = targetOf(fight, attacker)
				if not target and fight.open then
					-- (no foe in the arena yet: it waits for the next one and opens at its own moment, as at the start)
					attacker.cooldown = c.OpeningCooldown + fight.rng:next() * c.OpeningSpread
				end
				if
					target
					and not canStrike(fight, attacker, target)
					and not (kind and attacker.skillNext and noReachNeeded(attacker.skillKey))
					-- (an area special's ground is fixed: it comes down there wherever its target went)
					and not (attacker.skillNext and attacker.zone)
				then
					-- (positional mode: its target fell or went out of reach during the wind-up; it walks to it and aims again)
					attacker.cooldown = leadOf(fight, attacker) + 0.001
					attacker.skillNext = false
				elseif target then
					attacker.blows += 1
					if kind then
						classAct(fight, attacker, target, events)
					elseif attacker.skillNext then
						skill(fight, attacker, target, events)
					else
						blow(fight, attacker, target, 1, events)
					end
					attacker.skillNext = false
					-- (a special with a wind-up longer than the beat waits for it: it lands its `windup` after this blow)
					attacker.cooldown = math.max(attacker.cooldown, leadOf(fight, attacker))
				end
			end
		end
	end
	local squad, foes = 0, 0
	for _, each in fight.units do
		if each.hp > 0 then
			if each.side == "squad" then
				squad += 1
			else
				foes += 1
			end
		end
	end
	if squad == 0 or (foes == 0 and not fight.open) then
		fight.winner = if squad > 0 then "squad" else "foe"
	end
	return events
end

return Combat
