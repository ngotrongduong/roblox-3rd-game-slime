--!strict
-- The owner's gifts (the admin panel, server/Admin), pure. A gift is one table of optional fields:
--   coins, spins, luck / gold / hatch (potion minutes), mutation / stat (egg potions held), materials ({ [id]: count }), pass (a key
--   of Config.Robux.Products, kind "pass").
-- `check` makes a request into a gift or says why not; `apply` pays it into a farm inside PlayerData.update, once: the farm keeps the
-- ids of the gifts applied (robux.adminGifts), so a gift that arrives twice (the message and the join) pays once.
local Boosts = if script then require(script.Parent.Boosts) else require("./Boosts")
local Config = if script then require(script.Parent.Config) else require("./Config")
local FarmState = if script then require(script.Parent.FarmState) else require("./FarmState")
local Products = if script then require(script.Parent.Products) else require("./Products")
local Rewards = if script then require(script.Parent.Rewards) else require("./Rewards")

type Farm = typeof(FarmState.newFarm(0))

-- What a gift looks like on the wire and in the queue (plain numbers and strings: a DataStore keeps it as it is).
export type Gift = {
	coins: number?,
	spins: number?,
	luck: number?,
	gold: number?,
	hatch: number?,
	mutation: number?,
	stat: number?,
	materials: { [string]: number }?,
	pass: string?,
}

local A = Config.Admin
local AdminGift = {}

-- Whether this account is the owner's (Config.Admin.UserIds): the one gate every admin call passes on the server.
function AdminGift.isAdmin(userId: any): boolean
	return type(userId) == "number" and table.find(A.UserIds, userId) ~= nil
end

-- The numeric fields, each with the most one gift may hold (Config.Admin.Max).
local LIMITS: { { field: string, max: number } } = {
	{ field = "coins", max = A.Max.coins },
	{ field = "spins", max = A.Max.spins },
	{ field = "luck", max = A.Max.minutes },
	{ field = "gold", max = A.Max.minutes },
	{ field = "hatch", max = A.Max.minutes },
	{ field = "mutation", max = A.Max.potions },
	{ field = "stat", max = A.Max.potions },
}

-- A request as a gift: (gift) or (nil, reason). Reasons: "BAD_GIFT" (not a table, or a field of the wrong kind), "TOO_MUCH",
-- "BAD_MATERIAL", "BAD_PASS", "EMPTY". Whole numbers only; zero fields are left out.
function AdminGift.check(spec: any): (Gift?, string?)
	if type(spec) ~= "table" then
		return nil, "BAD_GIFT"
	end
	local gift: { [string]: any } = {}
	for _, limit in LIMITS do
		local value = spec[limit.field]
		if value ~= nil then
			if type(value) ~= "number" or value ~= value or value < 0 then
				return nil, "BAD_GIFT"
			end
			local whole = math.floor(value)
			if whole > limit.max then
				return nil, "TOO_MUCH"
			elseif whole > 0 then
				gift[limit.field] = whole
			end
		end
	end
	if spec.materials ~= nil then
		if type(spec.materials) ~= "table" then
			return nil, "BAD_GIFT"
		end
		local materials: { [string]: number } = {}
		for id, count in spec.materials do
			local known = if type(id) == "string" then (Config.Dungeon.Materials :: any)[id] else nil
			if not (known and known.kind == "material") then
				return nil, "BAD_MATERIAL"
			elseif type(count) ~= "number" or count ~= count or count < 0 then
				return nil, "BAD_GIFT"
			elseif math.floor(count) > A.Max.material then
				return nil, "TOO_MUCH"
			elseif math.floor(count) > 0 then
				materials[id] = math.floor(count)
			end
		end
		if next(materials) ~= nil then
			gift.materials = materials
		end
	end
	if spec.pass ~= nil then
		local product = if type(spec.pass) == "string" then Products.get(spec.pass) else nil
		if not product or product.kind ~= "pass" then
			return nil, "BAD_PASS"
		end
		gift.pass = spec.pass
	end
	if next(gift) == nil then
		return nil, "EMPTY"
	end
	return gift :: any, nil
end

-- Whether this gift id was already applied to the farm.
function AdminGift.applied(farm: Farm, id: string): boolean
	return table.find(farm.robux.adminGifts, id) ~= nil
end

local function potion(kind: string, count: number): any
	return { coins = 0, luck = 0, spins = 0, items = { { kind = "potion", id = kind, count = count } } }
end

-- Pays the gift into the farm and remembers its id. (true, what it gave, for the log) or (false, "DUPLICATE"). Call it inside
-- PlayerData.update. Coins are the owner's own, never multiplied by a boost; potion minutes are added to what is left.
function AdminGift.apply(farm: Farm, id: string, gift: Gift, now: number): (boolean, string)
	if AdminGift.applied(farm, id) then
		return false, "DUPLICATE"
	end
	-- (the id first: a pay that fails half way is then never paid a second time)
	table.insert(farm.robux.adminGifts, id)
	while #farm.robux.adminGifts > A.GiftIdsKept do
		table.remove(farm.robux.adminGifts, 1)
	end
	local given: { string } = {}
	if gift.coins then
		farm.coins += gift.coins
		table.insert(given, gift.coins .. " coins")
	end
	if gift.spins then
		Rewards.pay(farm, { coins = 0, luck = 0, spins = gift.spins, items = {} }, now)
		table.insert(given, gift.spins .. " spins")
	end
	if gift.luck then
		Boosts.addPotion(farm, "luck", gift.luck * 60, now)
		table.insert(given, gift.luck .. " luck minutes")
	end
	if gift.gold then
		Boosts.addPotion(farm, "gold", gift.gold * 60, now)
		table.insert(given, gift.gold .. " gold minutes")
	end
	if gift.hatch then
		local running = Boosts.active(farm, "hatch", now)
		Boosts.addPotion(farm, "hatch", gift.hatch * 60, now)
		if not running then
			Products.speedUpEggs(farm, now, Config.Robux.HatchFactorPotion)
		end
		table.insert(given, gift.hatch .. " hatch minutes")
	end
	if gift.mutation then
		Rewards.pay(farm, potion("mutation", gift.mutation), now)
		table.insert(given, gift.mutation .. " mutation potions")
	end
	if gift.stat then
		Rewards.pay(farm, potion("stat", gift.stat), now)
		table.insert(given, gift.stat .. " stat potions")
	end
	if gift.materials then
		local items: { { kind: string, id: string, count: number } } = {}
		for materialId, count in gift.materials do
			table.insert(items, { kind = "material", id = materialId, count = count })
			table.insert(given, count .. " " .. materialId)
		end
		Rewards.pay(farm, { coins = 0, luck = 0, spins = 0, items = items }, now)
	end
	if gift.pass then
		Products.giftPass(farm, gift.pass, now)
		table.insert(given, "pass " .. gift.pass)
	end
	return true, table.concat(given, ", ")
end

-- The pictures of a gift for the client: { { kind, id, count } } with kind "coins" | "spins" | "luck" | "gold" | "hatch" (count =
-- minutes) | "potion" (id mutation or stat) | "material" | "pass" (id = the key). Sorted so the same gift reads the same.
function AdminGift.parts(gift: Gift): { { kind: string, id: string?, count: number } }
	local parts: { { kind: string, id: string?, count: number } } = {}
	for _, kind in { "coins", "spins", "luck", "gold", "hatch" } do
		local count = (gift :: any)[kind]
		if count then
			table.insert(parts, { kind = kind, id = nil, count = count })
		end
	end
	for _, kind in { "mutation", "stat" } do
		local count = (gift :: any)[kind]
		if count then
			table.insert(parts, { kind = "potion", id = kind, count = count })
		end
	end
	if gift.materials then
		local ids: { string } = {}
		for materialId in gift.materials do
			table.insert(ids, materialId)
		end
		table.sort(ids)
		for _, materialId in ids do
			table.insert(parts, { kind = "material", id = materialId, count = (gift.materials :: any)[materialId] })
		end
	end
	if gift.pass then
		table.insert(parts, { kind = "pass", id = gift.pass, count = 1 })
	end
	return parts
end

return AdminGift
