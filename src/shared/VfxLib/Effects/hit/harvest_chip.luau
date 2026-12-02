-- Harvest Chip: what one blow of the axe or the pickaxe throws off a harvest node in Goo Lineage V2 (the owner,
-- 2026-12-02: "khi vung cuốc sẽ tạo hiệu ứng va chạm"). Played by client/Harvest where the blade lands, once a beat for
-- as long as the prompt is held, so it is small and cheap: a spray of chips thrown out of the cut and falling back under
-- gravity, and one puff of the node's own dust. Tintable: the game hands the node's colour as `chip`, so a clay bank
-- throws red earth, a copper vein orange grit and a marble column white dust. Two variants, by what is being broken:
-- `wood` throws splinters and shavings, `stone` faceted grit.
local CHIPS = {
	name = "chips",
	at = "origin",
	direction = "Top",
	count = 9,
	life = { 0.35, 0.6 },
	size = { { 0, 0.26 }, { 0.6, 0.18 }, { 1, 0.08 } },
	transparency = { { 0, 0 }, { 0.75, 0.1 }, { 1, 1 } },
	speed = { 7, 14 },
	spread = { 55, 55 },
	accel = { 0, -42, 0 },
	drag = 2,
	rotation = { 0, 359 },
	rotSpeed = { -480, 480 },
	lightEmission = 0,
	-- (one chip a cell, a still frame picked at random: four shapes out of the one picture)
	flipbook = { fps = { 0, 0 }, layout = "Grid2x2", mode = "PingPong", random = true },
}

local function chips(texture: string)
	local piece = table.clone(CHIPS)
	piece.texture = texture
	piece.role = "chip"
	return piece
end

-- (the dust of the cut, drawn normal so it reads in day and at night)
local PUFF = {
	name = "puff",
	texture = "smoke_puffs_flip",
	role = "chip",
	at = "origin",
	direction = "Top",
	count = 1,
	life = { 0.4, 0.55 },
	size = { { 0, 0.5 }, { 1, 1.5 } },
	transparency = { { 0, 0.45 }, { 1, 1 } },
	speed = { 1, 2 },
	spread = { 35, 35 },
	rotation = { 0, 359 },
	lightEmission = 0,
	flipbook = { layout = "Grid4x4", mode = "OneShot" },
}

return {
	id = "hit.harvest_chip",
	name = "Harvest Chip",
	kind = "hit",
	tier = "cheap",
	host = "any",
	refHeight = 2,
	tags = { "harvest", "chop", "mine", "axe", "pickaxe", "chips", "splinters", "grit", "tintable", "goo_lineage" },
	blend = "normal",
	palette = { chip = { 196, 176, 150 } },
	tintable = true,
	defaultVariant = "stone",
	pieces = { chips("cg_grit_chunks"), PUFF },
	variants = {
		stone = { pieces = { chips("cg_grit_chunks"), PUFF } },
		wood = { pieces = { chips("goo_wood_splinters"), PUFF } },
	},
	source = {
		from = "the library, for Goo Lineage V2's build-material nodes (2026-12-02)",
		art = "the skill's ChatGPT art (cg_grit_chunks, goo_wood_splinters); free Creator Store pack texture (smoke_puffs_flip)",
		licence = "art drawn for this game; Creator Store free assets (no scripts kept)",
	},
	notes = "VfxLib.play(id, contactPosition, { variant = 'wood' | 'stone', palette = { chip = nodeColour } }) once a landed blow. About 0.6 s, 10 particles: it is played once a beat while a player holds a node's prompt.",
}
