--!strict
-- What a piece of gear does in a fight, as the player reads it (client/UiSkillInfo; the owner, 2026-11-25: the skills
-- of each piece were nowhere to be seen). A weapon lists its own skills (Config.Smithy.Gear[id].skills, docs/WEAPONS.md
-- §3.8) and, if Legendary, its trait; a Head or a Charm its passive. Every number is read from Config
-- (Config.Classes.Skills, Traits, Passives), so the text never drifts from the rules. Short lines: what it does, never
-- how a number is worked out.
local Config = if script then require(script.Parent.Config) else require("./Config")

local SkillInfo = {}

export type Entry = {
	name: string,
	-- the rarity that unlocks it ("Common" .. "Legendary") and its colour
	rarity: string,
	colour: string,
	-- "Single", "Area", "Team", "Heal" or "Passive"
	tag: string,
	-- "Every 8s", "Ultimate: every 24s", "Always on", ...
	timing: string,
	-- "Power 132%" for a skill that strikes, "" otherwise
	power: string,
	line: string,
	owned: boolean,
}

export type Info = { name: string, rarity: string, colour: string, class: string?, entries: { Entry } }

-- What each shared skill and trait does (a weapon's own skill has its `line` in its Config row): `{key}` is that number of
-- its Config row (a share shows as a percent, a stun in seconds).
local LINES: { [string]: string } = {
	-- Guardian (shield)
	taunt = "Draws up to {count} foes onto itself for {seconds}s and takes {taken}% less damage.",
	shield_bash = "A heavy bash that stuns its foe for {stun}s.",
	shield_wall = "Shields {count} allies: {taken}% less damage for {seconds}s.",
	bulwark = "A spirit knight guards the whole team: {taken}% less damage and steady footing for {seconds}s.",
	last_stand = "Once a fight, a blow that would fell it leaves it standing on 1 health.",
	-- Warrior (sword)
	dash_strike = "Dashes into a far foe with a sudden cut.",
	area_slash = "A wide cleave through up to {cap} foes.",
	breaker_strike = "A crushing cross cut that ignores {ignore}% of armour.",
	whirlwind = "Spins in a storm of blades, cutting up to {cap} foes around it.",
	momentum = "Felling a foe readies its Dash Strike at once.",
	-- Ranger (bow)
	piercing_shot = "An arrow that flies through every foe in its line, ignoring {ignore}% of armour.",
	arrow_volley = "A fan of arrows at up to {cap} foes.",
	snare_arrow = "Pins a foe, slowing it {slow}% for {seconds}s.",
	arrow_rain = "Arrows rain down on up to {cap} foes.",
	hawkeye = "Every {every}th arrow flies on through the foes behind its target.",
	-- Mage (focus)
	arcane_barrage = "Arcane orbs burst on up to {cap} foes.",
	frost_burst = "Frost bursts on up to {cap} foes, slowing them {slow}% for {seconds}s.",
	arcane_lance = "A piercing ray that breaks shields {barrier}x harder.",
	meteor = "Calls a meteor down on up to {cap} foes.",
	echo = "Its Arcane Barrage strikes again a moment later at {share}% strength.",
	-- Healer (staff)
	mend = "Heals the most hurt ally under {threshold}% health.",
	healing_ring = "A ring of light heals up to {count} allies.",
	ward = "Shields a hurt ally with a barrier of up to {share}% of its health for {seconds}s.",
	sanctuary = "Holy ground heals up to {count} allies and steadies them for {seconds}s.",
	overflow = "Healing that would be wasted becomes a shield of up to {share}% health.",
	-- Alchemist (kit)
	acid_rain = "Acid rains on up to {cap} foes, melting {melt}% of their armour for {seconds}s.",
	squad_tonic = "The team deals {dealt}% more damage for {seconds}s.",
	cursed_flask = "Curses a foe: its healing drops {curse}% for {seconds}s.",
	catalyst_cloud = "A toxic cloud strikes up to {cap} foes and melts {melt}% of their armour for {seconds}s.",
	lingering_brew = "Its armour melts last {seconds}s longer.",
}

local TRAIT_NAMES: { [string]: string } = {
	last_stand = "Last Stand",
	momentum = "Momentum",
	hawkeye = "Hawkeye",
	echo = "Echo",
	overflow = "Overflow",
	lingering_brew = "Lingering Brew",
}

-- Skills that strike no foe (their numbers are not a blow's)
local NO_BLOW: { [string]: boolean } = { taunt = true, cursed_flask = true }
local TEAM: { [string]: boolean } =
	{ squad_tonic = true, shield_wall = true, bulwark = true, ward = true, taunt = true }
local HEAL: { [string]: boolean } = { mend = true, healing_ring = true, sanctuary = true }
local TIER_ORDER = { "wood", "iron", "core", "bramble", "legend" }

local function number(v: number, seconds: boolean?): string
	if v > 0 and v < 1 and not seconds then
		return tostring(math.floor(v * 100 + 0.5))
	end
	local rounded = math.floor(v * 100 + 0.5) / 100
	return if rounded == math.floor(rounded) then tostring(math.floor(rounded)) else tostring(rounded)
end

-- `text` with every {key} put in from `row` (an unknown key stays as it is, so a typo shows in a test).
function SkillInfo.fill(text: string, row: { [string]: any }): string
	return (
		string.gsub(text, "{(%w+)}", function(key: string): string
			local v = row[key]
			return if type(v) == "number" then number(v, key == "stun") else "{" .. key .. "}"
		end)
	)
end

local function rarityOf(tier: string): (string, string)
	local t: any = (Config.Smithy.Tiers :: any)[tier]
	return if t then t.rarity else tier, if t then t.colour else "#8f97a0"
end

-- (`tier`: the piece's tier number; a skill strikes at that tier's SkillPower. Power is against the slime's own plain
-- blow, as Combat's skillWeight. A weapon's own skill is read as the behaviour it `does`.)
local function skillEntry(key: string, index: number, tier: number): Entry
	local s: any = (Config.Classes.Skills :: any)[key]
	local does: string = s.does or key
	local rarity, colour = rarityOf(TIER_ORDER[index])
	local tag = if HEAL[does]
		then "Heal"
		elseif TEAM[does] then "Team"
		elseif s.kind == "splash" then "Area"
		else "Single"
	local power = ""
	if not NO_BLOW[does] and not HEAL[does] and not TEAM[does] then
		local powers: { number } = Config.Classes.SkillPower :: any
		local weight = powers[math.clamp(tier, 1, #powers)] * (s.power or 1)
		power = "Power " .. tostring(math.floor(weight * 100 + 0.5)) .. "%"
	end
	return {
		name = s.name,
		rarity = rarity,
		colour = colour,
		tag = tag,
		timing = if s.ultimate
			then "Ultimate: every " .. number(s.cooldown) .. "s"
			else "Every " .. number(s.cooldown) .. "s",
		power = power,
		line = SkillInfo.fill(s.line or LINES[key] or "", s),
		owned = true,
	}
end

-- The fight information of a gear id (a tempered twin reads as its piece), nil for an unknown id.
function SkillInfo.of(gearId: string): Info?
	local piece: any = (Config.Smithy.Gear :: any)[gearId]
	if not piece then
		return nil
	end
	local rarity, colour = rarityOf(piece.tier)
	local info: Info = { name = piece.name, rarity = rarity, colour = colour, class = nil, entries = {} }
	if piece.slot == "hand" and piece.family then
		local class: string = (Config.Classes.Families :: any)[piece.family]
		local tier: number = (Config.Classes.Tiers :: any)[piece.tier] or 1
		info.class = class
		for index, key in piece.skills do
			table.insert(info.entries, skillEntry(key, index, tier))
		end
		local trait: any = (Config.Classes.Traits :: any)[class]
		if trait and tier >= 5 then
			local r, c = rarityOf("legend")
			table.insert(info.entries, {
				name = TRAIT_NAMES[trait.key] or trait.key,
				rarity = r,
				colour = c,
				tag = "Passive",
				timing = "Always on",
				power = "",
				line = SkillInfo.fill(LINES[trait.key] or "", trait),
				owned = true,
			})
		end
	elseif piece.passive then
		local p: any = (Config.Classes.Passives :: any)[piece.passive]
		if p then
			table.insert(info.entries, {
				name = p.name,
				rarity = rarity,
				colour = colour,
				tag = "Passive",
				timing = "Always on",
				power = "",
				line = SkillInfo.fill(p.blurb, p),
				owned = true,
			})
		end
	end
	return info
end

return SkillInfo
