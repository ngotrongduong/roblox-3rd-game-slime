--!strict
-- docs/WEAPONS.md §3.8: every weapon its own skills (slot 1 the family's shared Common one, the rest its own).
local Combat = require("../../src/shared/Combat")
local Config = require("../../src/shared/Config")
local Rng = require("../../src/shared/Rng")
local SkillInfo = require("../../src/shared/SkillInfo")

local BASIC: { [string]: string } = {
	sword = "dash_strike",
	shield = "taunt",
	bow = "piercing_shot",
	focus = "arcane_barrage",
	staff = "mend",
	kit = "acid_rain",
}
local LENGTH: { [string]: number } = { wood = 1, iron = 2, core = 3, bramble = 4, legend = 4 }

return function(T: any)
	local Skills: any = Config.Combat.Skills
	local Weapons: any = Config.Classes.Weapons

	T.test("every hand piece lists 1/2/3/4/4 skills by tier, slot 1 the family's shared one", function()
		local count = 0
		for id, piece: any in Config.Smithy.Gear :: any do
			if piece.slot == "hand" then
				count += 1
				T.eq(#piece.skills, LENGTH[piece.tier], id)
				T.eq(piece.skills[1], BASIC[piece.family], id .. " slot 1")
				T.eq(piece.skills, Weapons[piece.base or id], id .. " is its plain piece's list")
			end
		end
		T.eq(count, 54, "30 weapons and the 24 tempered twins of the non-wood ones")
	end)

	T.test("no skill of slots 2+ is on two weapons, and every key is a real row of a real behaviour", function()
		local owner: { [string]: string } = {}
		for id, list in Weapons do
			for index, key in list do
				local row = Config.Classes.Skills[key]
				T.ok(row ~= nil, key .. " has a row")
				if row.does then
					T.ok(
						Config.Classes.Skills[row.does] ~= nil and Config.Classes.Skills[row.does].does == nil,
						key .. " does"
					)
				end
				if index > 1 then
					T.eq(owner[key], nil, key .. " is on " .. id .. " and " .. tostring(owner[key]))
					owner[key] = id
					T.ok(row.does ~= nil, key .. " names its behaviour")
					T.ok(row.line ~= nil and row.name ~= nil, key .. " has its name and line")
				end
			end
		end
	end)

	T.test("a Mythic or Legendary list ends with an ultimate and no other slot is one", function()
		for id, list in Weapons do
			for index, key in list do
				T.eq(Skills[key].ultimate == true, #list == 4 and index == 4, id .. " " .. key)
			end
		end
	end)

	T.test("SkillInfo lists a weapon's own skills, then the trait of a Legendary, every {field} filled", function()
		for id, piece: any in Config.Smithy.Gear :: any do
			if piece.slot == "hand" then
				local info = SkillInfo.of(id)
				T.ok(info ~= nil, id)
				local entries = (info :: any).entries
				T.eq(#entries, #piece.skills + (if piece.tier == "legend" then 1 else 0), id)
				for index, key in piece.skills do
					T.eq(entries[index].name, Skills[key].name, id .. " " .. key)
					T.eq(
						string.find(entries[index].line, "{", 1, true),
						nil,
						id .. " " .. key .. ": " .. entries[index].line
					)
					T.ok(entries[index].line ~= "", id .. " " .. key .. " has a line")
				end
				if piece.tier == "legend" then
					T.eq(string.find(entries[#entries].line, "{", 1, true), nil, id .. " trait")
				end
			end
		end
	end)

	T.test("every own skill (slots 2+) has its own look: a main effect no other skill or behaviour plays", function()
		local looks: any = Config.Zombies.View.Skill.Looks
		local own: { [string]: boolean } = {}
		for _, list in Weapons do
			for index, key in list do
				if index > 1 then
					own[key] = true
				end
			end
		end
		local seen: { [string]: string } = {}
		for key, look in looks do
			if not own[key] and look.vfx then
				seen[look.vfx] = key
			end
		end
		local count = 0
		for key in own do
			count += 1
			local look = looks[key]
			local does = Config.Classes.Skills[key].does
			T.ok(look ~= nil and look ~= looks[does], key .. " has a look of its own, not its behaviour's")
			T.ok(look.vfx ~= nil, key .. " names its effect")
			T.eq(seen[look.vfx], nil, key .. ": " .. tostring(look.vfx) .. " is also " .. tostring(seen[look.vfx]))
			seen[look.vfx] = key
			T.ok(Config.Sound.Elements[key] ~= nil, key .. " has a sound")
		end
		T.eq(count, 54, "54 own skills")
	end)

	T.test("a Runeblade fires its own Rune Cleave and its slow lands", function()
		local function fighter(id: string, extra: { [string]: any }): any
			local out: any = { id = id, attack = 10, defence = 0, speed = 0, hp = 1e6, kind = "melee" }
			for key, value in extra do
				out[key] = value
			end
			return out
		end
		local fight = Combat.new(
			{ fighter("w", { class = "warrior", role = "warrior", tier = 3, skills = {} }) },
			{ fighter("a", {}), fighter("b", {}), fighter("c", {}) },
			Rng.new(5)
		)
		local DT = Config.Zombies.FightStepSeconds
		local w: any
		for _, u in fight.units do
			if u.id == "w" then
				w = u
			else
				u.aimed, u.cooldown = true, 1e9
			end
		end
		T.same(w.kit, { "dash_strike", "rune_cleave", "rune_sever" })
		for key in w.skillReady do
			w.skillReady[key] = 1e9
		end
		w.skillReady.rune_cleave = 0
		local cast, hits, slowed = false, 0, 0
		for _ = 1, math.floor(3 / DT + 0.5) do
			for _, event in Combat.step(fight, DT) do
				if event.kind == "cast" and event.skill == "rune_cleave" then
					cast = true
				elseif event.kind == "hit" and event.skill == "rune_cleave" then
					hits += 1
				elseif event.kind == "status" and event.status == "slowed" and event.skill == "rune_cleave" then
					slowed += 1
				end
			end
		end
		T.ok(cast, "it casts under its own key")
		T.eq(hits, 3, "an area of its own, three foes")
		T.eq(slowed, 3, "each struck foe is slowed")
	end)
end
