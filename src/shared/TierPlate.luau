--!strict
-- What a monster's tier looks like on its name plate (docs/MONSTER-SYSTEM-V2.md §2, §4): the style of the tier, the shape sign
-- over the plate and the plate's text with an elite's affix word. Pure: client/DungeonFight draws it, the numbers are
-- Config.Dungeon.View.Tiers / Affixes / Sign*.
local Config = if script then require(script.Parent.Config) else require("./Config")

local V = Config.Dungeon.View

export type Style = {
	plate: string,
	accent: string,
	sign: string,
	bar: number,
	sections: number,
	top: boolean?,
	title: string?,
	intro: number?,
}
-- One point of a sign: `dx` pixels from the plate's middle, `cy` pixels from the top of the whole tag (the middle of a square
-- turned 45 degrees), `side` the square's side.
export type Sign = { dx: number, cy: number, side: number }

local HALF = math.sqrt(0.5)
local BIG = 1.3

local TierPlate = {}

-- A tier name the server sent: an unknown or missing one is a regular.
function TierPlate.style(tier: any): Style
	local tiers: { [string]: Style } = V.Tiers :: any
	return if type(tier) == "string" and tiers[tier] then tiers[tier] else tiers.regular
end

-- The points of `kind`'s sign over a plate `width` wide and the height they need over it. Spikes and crowns stand on the plate's
-- top edge (the lower half of each square hides behind the plate), a diamond sits whole on it, a floating crown hovers.
function TierPlate.signs(kind: string, width: number): ({ Sign }, number)
	local a, gap = V.SignSide, V.SignGap
	local half, big = a * HALF, a * BIG
	local bigHalf = big * HALF
	if kind == "spikes" then
		local out = width / 2 - a
		return { { dx = -out, cy = half, side = a }, { dx = out, cy = half, side = a } }, half
	elseif kind == "diamond" then
		return { { dx = 0, cy = half, side = a } }, half * 2
	elseif kind == "crown" then
		local step = a * 1.5
		return {
			{ dx = -step, cy = bigHalf, side = a },
			{ dx = 0, cy = bigHalf, side = big },
			{ dx = step, cy = bigHalf, side = a },
		},
			bigHalf
	elseif kind == "floating" then
		local step = a * 1.5
		return {
			{ dx = -step, cy = bigHalf, side = a },
			{ dx = 0, cy = bigHalf, side = big },
			{ dx = step, cy = bigHalf, side = a },
		},
			bigHalf * 2 + gap
	end
	return {}, 0
end

-- The plate's text as rich text and as plain text (to measure): "Lv 12  Name", an elite's affix word before the name in its colour,
-- struck through once its Warded shield is broken.
function TierPlate.text(level: number, name: string, affix: any, shielded: boolean): (string, string)
	local entry = if type(affix) == "string" then (V.Affixes :: any)[affix] else nil
	if not entry then
		local plain = "Lv " .. level .. "  " .. name
		return plain, plain
	end
	local word: string = entry.word
	local shown = if affix == "warded" and not shielded then "<s>" .. word .. "</s>" else word
	return "Lv " .. level .. "  " .. '<font color="' .. entry.colour .. '">' .. shown .. "</font> " .. name,
		"Lv " .. level .. "  " .. word .. " " .. name
end

return TierPlate
