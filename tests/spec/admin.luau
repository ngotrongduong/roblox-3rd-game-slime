--!strict
-- The owner's admin panel: the gate, gifts that pay once, a gifted pass that a Roblox check cannot take away, Fast Hatch, the
-- two highscore numbers and the save round trip.
local AdminGift = require("../../src/shared/AdminGift")
local AdminStore = require("../../src/server/AdminStore")
local Boosts = require("../../src/shared/Boosts")
local Breeding = require("../../src/shared/Breeding")
local Config = require("../../src/shared/Config")
local Events = require("../../src/shared/Events")
local Fake = require("../lib/FakeDataStore")
local FarmSave = require("../../src/shared/FarmSave")
local FarmState = require("../../src/shared/FarmState")
local Highscores = require("../../src/shared/Highscores")
local ProfileLogic = require("../../src/shared/ProfileLogic")
local Products = require("../../src/shared/Products")

local NOW = 1_800_000_000
local OWNER = Config.Admin.UserIds[1]

local function anyMaterial(): string
	for id, item in Config.Dungeon.Materials :: any do
		if item.kind == "material" then
			return id
		end
	end
	error("no material in Config")
end

local function farm(): any
	return FarmState.newFarm(NOW)
end

local function queue(): any
	local backing = Fake.newBacking()
	return AdminStore.new({
		gifts = Fake.new(backing),
		events = Fake.new(Fake.newBacking()),
		log = function() end,
	})
end

return function(T: any)
	T.test("the gate: only the owner's account passes, the others and odd values do not", function()
		T.eq(OWNER, 2366260872)
		T.ok(AdminGift.isAdmin(OWNER))
		T.ok(not AdminGift.isAdmin(OWNER + 1))
		T.ok(not AdminGift.isAdmin(0))
		T.ok(not AdminGift.isAdmin("2366260872"))
		T.ok(not AdminGift.isAdmin(nil))
	end)

	T.test(
		"a gift is checked: wrong kinds, too much, an unknown material or pass and an empty gift are refused",
		function()
			T.same({ AdminGift.check("coins") }, { nil, "BAD_GIFT" })
			T.same({ AdminGift.check({ coins = -5 }) }, { nil, "BAD_GIFT" })
			T.same({ AdminGift.check({ coins = "9" }) }, { nil, "BAD_GIFT" })
			T.same({ AdminGift.check({ coins = Config.Admin.Max.coins + 1 }) }, { nil, "TOO_MUCH" })
			T.same({ AdminGift.check({ materials = { nonsense = 3 } }) }, { nil, "BAD_MATERIAL" })
			T.same({ AdminGift.check({ pass = "goldPouch" }) }, { nil, "BAD_PASS" })
			T.same({ AdminGift.check({ coins = 0 }) }, { nil, "EMPTY" })
			local gift =
				AdminGift.check({ coins = 10.9, vip = true, pass = "vip", materials = { [anyMaterial()] = 2 } }) :: any
			T.eq(gift.coins, 10)
			T.eq(gift.pass, "vip")
			T.eq(gift.vip, nil, "unknown fields are dropped")
		end
	)

	T.test("a gift pays coins, spins, potions and materials, and the same id never pays twice", function()
		local f = farm()
		local material = anyMaterial()
		local gift: any = AdminGift.check({
			coins = 500,
			spins = 3,
			luck = 10,
			gold = 5,
			mutation = 2,
			stat = 1,
			materials = { [material] = 4 },
		})
		local coins = f.coins
		local ok = AdminGift.apply(f, "g-1", gift, NOW)
		T.ok(ok)
		T.eq(f.coins, coins + 500, "coins are the owner's own, never multiplied")
		T.eq(f.rewards.wheel.bank, 3)
		T.eq(Boosts.left(f, "luck", NOW), 600)
		T.eq(Boosts.left(f, "gold", NOW), 300)
		T.eq(f.potions.mutation, 2)
		T.eq(f.potions.stat, 1)
		T.eq(f.materials[material], 4)
		-- the message and the join both bring it
		T.same({ AdminGift.apply(f, "g-1", gift, NOW) }, { false, "DUPLICATE" })
		T.eq(f.coins, coins + 500)
		T.eq(f.materials[material], 4)
		T.ok(AdminGift.apply(f, "g-2", gift, NOW), "another id is another gift")
		T.eq(f.coins, coins + 1000)
	end)

	T.test("the queue: delivered twice, applied once, and only removed after it was applied", function()
		local q = queue()
		local entry = { id = "g-1", gift = { coins = 50 }, from = "Owner", at = NOW }
		T.ok(q.push(7, entry))
		T.ok(q.push(7, entry), "the same id is not queued twice")
		local list = q.list(7) :: any
		T.eq(#list, 1)
		local f = farm()
		local before = f.coins
		-- applied by the message, then again by the join before the removal reached the store
		for _ = 1, 2 do
			for _, queued in q.list(7) :: any do
				AdminGift.apply(f, queued.id, queued.gift, NOW)
			end
		end
		T.eq(f.coins, before + 50)
		T.ok(q.remove(7, "g-1"))
		T.eq(#(q.list(7) :: any), 0)
		T.ok(q.remove(7, "g-1"), "a gift already gone is fine")
		for index = 1, Config.Admin.QueueMax do
			q.push(8, { id = "x" .. index, gift = { coins = 1 }, from = "Owner", at = NOW })
		end
		T.same({ q.push(8, { id = "overflow", gift = { coins = 1 }, from = "Owner", at = NOW }) }, { false, "FULL" })
	end)

	T.test("the queue survives a store that fails: nothing is lost, nothing is applied", function()
		local backing = Fake.newBacking()
		local server = Fake.new(backing)
		local q = AdminStore.new({ gifts = server, events = Fake.new(Fake.newBacking()), log = function() end })
		q.push(9, { id = "g-1", gift = { coins = 5 }, from = "Owner", at = NOW })
		server.failNext(1)
		T.eq((q.list(9)), nil)
		T.eq(#(q.list(9) :: any), 1)
		server.failNext(1)
		T.eq((q.remove(9, "g-1")), false)
		T.eq(#(q.list(9) :: any), 1, "a failed removal leaves the gift queued")
	end)

	T.test("a gifted pass works everywhere, survives the join-time refresh and is apart from a bought one", function()
		local f = farm()
		local gift: any = AdminGift.check({ pass = "vip" })
		T.ok(AdminGift.apply(f, "g-1", gift, NOW))
		T.ok(Boosts.isVip(f))
		T.eq(f.robux.passes.vip, nil, "a gift is not a Roblox pass")
		T.eq(f.robux.gifted.vip, true)
		T.eq(Boosts.hatchFactor(f, NOW), Config.Robux.HatchFactorVip)
		T.same({ Products.canBuy(f, "vip", NOW, false) }, { false, "OWNED" })
		-- the join check says "Roblox: not owned"
		Products.setPass(f, "vip", false, NOW)
		T.ok(Boosts.isVip(f), "the gift stays")
		T.eq(f.robux.gifted.vip, true)
		-- a real purchase later sits in passes; a refresh that says "not owned" then removes only that
		T.ok(Products.setPass(f, "vip", true, NOW))
		T.eq(f.robux.passes.vip, true)
		Products.setPass(f, "vip", false, NOW)
		T.eq(f.robux.passes.vip, nil)
		T.ok(Boosts.isVip(f))
		-- a Perm Luck gift counts like the bought one
		T.ok(AdminGift.apply(f, "g-2", AdminGift.check({ pass = "luck4" }) :: any, NOW))
		T.eq(Boosts.permLuck(f), 4)
		T.ok(not Products.giftPass(f, "luck4", NOW), "gifting the same pass again changes nothing")
		T.ok(not Products.giftPass(f, "goldSack", NOW), "only passes can be gifted")
	end)

	T.test("Fast Hatch halves the incubation time while it runs, with a control without it", function()
		local f = farm()
		Events.forceFastHatch(0)
		local plain = Breeding.incubationSeconds(4, 1, false, Boosts.hatchFactor(f, NOW))
		T.eq(plain, Config.Breeding.IncubationSeconds)
		Events.forceFastHatch(NOW + 600)
		local fast = Breeding.incubationSeconds(4, 1, false, Boosts.hatchFactor(f, NOW))
		T.eq(fast, plain / Config.Events.FastHatch.Factor)
		T.ok(fast < plain)
		-- it ends at its time, and the record of the store starts and stops it
		T.eq(Boosts.hatchFactor(f, NOW + 600), 1)
		Events.applyAdmin({ fastHatch = 0 })
		T.ok(not Events.fastHatch(NOW))
		Events.applyAdmin({ fastHatch = NOW + 60, rainbow = NOW + 120 })
		T.ok(Events.fastHatch(NOW))
		T.ok(Events.rainbow(NOW + 100))
		Events.applyAdmin({})
		T.ok(Events.fastHatch(NOW), "a record without the field leaves the event alone")
		Events.applyAdmin({ fastHatch = 0, rainbow = 0 })
		T.ok(not Events.fastHatch(NOW))
		T.ok(not select(1, Events.rainbow(NOW + 100)))
	end)

	T.test("the events record: starting, stopping and reading it back", function()
		local backing = Fake.newBacking()
		local q =
			AdminStore.new({ gifts = Fake.new(Fake.newBacking()), events = Fake.new(backing), log = function() end })
		T.same(q.readEvents(), {})
		q.setEvent("fastHatch", NOW + 60)
		local record = q.setEvent("rainbow", NOW + 120) :: any
		T.same(record, { fastHatch = NOW + 60, rainbow = NOW + 120 })
		T.same(q.setEvent("fastHatch", 0), { fastHatch = 0, rainbow = NOW + 120 })
		T.same(q.readEvents(), { fastHatch = 0, rainbow = NOW + 120 })
	end)

	T.test(
		"the highscore numbers: slimes hatched (starters out) and mutations found (dual and secret kinds)",
		function()
			local f = farm()
			T.eq(Highscores.hatched(f), 0, "a new farm: only the starter slimes, which nobody hatched")
			T.eq(Highscores.mutations(f), 0)
			f.discoveries.base[Config.Farm.StarterColour] =
				{ firstDiscoveredAt = NOW, hatchCount = Config.Farm.StarterCount + 5 }
			f.discoveries.dual.duo1 = { firstDiscoveredAt = NOW, hatchCount = 3 }
			f.discoveries.dual.duo2 = { firstDiscoveredAt = NOW, hatchCount = 1 }
			f.discoveries.secret.sec1 = { firstDiscoveredAt = NOW, hatchCount = 2 }
			f.discoveries.material.mat1 = { firstDiscoveredAt = NOW, hatchCount = 4 }
			T.eq(Highscores.hatched(f), 5 + 3 + 1 + 2 + 4, "every kind's hatches, minus the starters")
			T.eq(
				Highscores.mutations(f),
				3,
				"two dual and one secret kind; base colours and materials are not mutations"
			)
			T.eq(Highscores.score(f, "hatched"), 15)
			T.eq(Highscores.score(f, "mutations"), 3)
		end
	)

	T.test("highscores merge and rank: one row a player, the better score, ties by id, a row travels", function()
		local rows = Highscores.merge(
			{ { userId = 1, player = "A", score = 10 }, { userId = 2, player = "B", score = 30 } },
			{
				{ userId = 1, player = "A2", score = 12 },
				{ userId = 2, player = "B", score = 5 },
				{ userId = 3, player = "C", score = 12 },
				{ userId = 4, player = "D", score = 0 },
			},
			3
		)
		T.eq(#rows, 3)
		T.eq(rows[1].userId, 2)
		T.eq(rows[1].score, 30, "the stored score is not lost to a lower live one")
		T.eq(rows[2].userId, 1, "a tie goes to the smaller id")
		T.eq(rows[2].player, "A2")
		T.eq(rows[3].userId, 3)
		T.same({ Highscores.decodeRow(Highscores.encodeRow(rows[1])) }, { "B", 30 })
		T.same({ Highscores.decodeRow("nope") }, { nil, nil })
		T.ok(Highscores.writeDue(0, nil, 3, NOW, false))
		T.ok(not Highscores.writeDue(3, nil, 3, NOW, false))
		T.ok(not Highscores.writeDue(1, NOW - 5, 3, NOW, false))
		T.ok(Highscores.writeDue(1, NOW - 5, 3, NOW, true))
		T.eq(#Config.Highscores.Boards, 2)
		T.eq(Config.Highscores.Boards[1].Title, "Most Slimes Hatched")
		T.eq(Config.Highscores.Boards[2].Title, "Most Mutations Found")
	end)

	T.test("the save keeps the applied gift ids and the gifted passes, and repairs bad ones", function()
		local f = farm()
		AdminGift.apply(f, "g-1", AdminGift.check({ pass = "vault", coins = 1 }) :: any, NOW)
		local env = { schemaVersion = Config.Save.SchemaVersion, savedAt = NOW, data = f }
		local loaded = ProfileLogic.prepareLoad(env, FarmSave.hooks(), NOW + 1)
		T.ok(loaded.ok)
		T.same(loaded.data.robux.adminGifts, { "g-1" })
		T.eq(loaded.data.robux.gifted.vault, true)
		T.eq(loaded.data.robux.passes.vault, nil)
		T.same(
			{ AdminGift.apply(loaded.data, "g-1", AdminGift.check({ coins = 1 }) :: any, NOW) },
			{ false, "DUPLICATE" }
		)
		-- a save from before the panel loads with none of either
		local old: any = FarmState.repair(farm(), NOW)
		old.robux.gifted, old.robux.adminGifts = nil, nil
		local migrated: any = FarmState.repair(old, NOW)
		T.same(migrated.robux.gifted, {})
		T.same(migrated.robux.adminGifts, {})
		-- bad entries are mended: only pass keys, only strings, only the newest ids
		old.robux.gifted = { vip = true, goldSack = true, nonsense = true, team5 = "yes" }
		old.robux.adminGifts = { "a", 5, "b", {} }
		local mended: any = FarmState.repair(old, NOW)
		T.same(mended.robux.gifted, { vip = true })
		T.same(mended.robux.adminGifts, { "a", "b" })
		local many: { string } = {}
		for i = 1, Config.Admin.GiftIdsKept + 10 do
			many[i] = "id" .. i
		end
		old.robux.adminGifts = many
		local cut: any = FarmState.repair(old, NOW)
		T.eq(#cut.robux.adminGifts, Config.Admin.GiftIdsKept)
		T.eq(cut.robux.adminGifts[#cut.robux.adminGifts], "id" .. (Config.Admin.GiftIdsKept + 10), "the newest stay")
		-- applying more than the kept number keeps the list bounded
		local g = farm()
		for i = 1, Config.Admin.GiftIdsKept + 5 do
			AdminGift.apply(g, "n" .. i, AdminGift.check({ coins = 1 }) :: any, NOW)
		end
		T.eq(#g.robux.adminGifts, Config.Admin.GiftIdsKept)
	end)
end
