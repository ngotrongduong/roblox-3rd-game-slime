--!strict
-- The admin panel's two DataStores behind plain calls (injected, so the Lune tests drive them with tests/lib/FakeDataStore and
-- Studio plays with `memory`): the gift queue (key = the target's UserId; a gift waits there until it is applied and saved) and
-- the events the owner started (one key, { rainbow, fastHatch } end times, which every server reads, so a server that starts
-- later joins in and a lost message heals). Every call is in a pcall and logs a line starting [GooLineage]; a failed call
-- changes nothing.
local Config = if script
	then require(game:GetService("ReplicatedStorage").Shared.Config)
	else (require :: any)("../shared/Config")

-- A queued gift: its id, the gift (shared/AdminGift.Gift), who sent it and when (server seconds).
export type Entry = { id: string, gift: any, from: string, at: number }

export type StoreLike = {
	GetAsync: (self: any, key: string) -> any,
	UpdateAsync: (self: any, key: string, transform: (any, any) -> ...any) -> ...any,
}
export type Deps = { gifts: StoreLike, events: StoreLike, log: ((message: string) -> ())? }
export type Store = {
	-- Adds a gift to the player's queue: (true) or (false, why) - "FULL" or the DataStore's error.
	push: (userId: number, entry: Entry) -> (boolean, string?),
	-- The player's queued gifts, oldest first; nil and why when the store did not answer.
	list: (userId: number) -> ({ Entry }?, string?),
	-- Takes one gift out (after it was applied and saved). A gift that is not there is already gone: true.
	remove: (userId: number, id: string) -> (boolean, string?),
	-- The events record, or nil and why.
	readEvents: () -> (any, string?),
	-- Sets one event's end time (0 stops it) and returns the whole record.
	setEvent: (kind: string, untilTime: number) -> (any, string?),
}

local EVENT_KEY = "events"

local AdminStore = {}

local function key(userId: number): string
	return "g" .. tostring(userId)
end

function AdminStore.new(deps: Deps): Store
	local log: (message: string) -> () = deps.log or print
	local store = {} :: Store

	local function say(message: string)
		log(Config.LogPrefix .. " " .. message)
	end

	function store.push(userId: number, entry: Entry): (boolean, string?)
		local full = false
		local ok, err = pcall(function()
			deps.gifts:UpdateAsync(key(userId), function(old: any): ...any
				full = false
				local queue: { Entry } = if type(old) == "table" then old else {}
				for _, queued in queue do
					if queued.id == entry.id then
						return nil
					end
				end
				if #queue >= Config.Admin.QueueMax then
					full = true
					return nil
				end
				table.insert(queue, entry)
				return queue
			end)
		end)
		if not ok then
			say("admin: could not queue a gift for " .. tostring(userId) .. ": " .. tostring(err))
			return false, tostring(err)
		end
		return not full, if full then "FULL" else nil
	end

	function store.list(userId: number): ({ Entry }?, string?)
		local ok, queue = pcall(function(): any
			return deps.gifts:GetAsync(key(userId))
		end)
		if not ok then
			say("admin: could not read the gifts of " .. tostring(userId) .. ": " .. tostring(queue))
			return nil, tostring(queue)
		end
		return if type(queue) == "table" then queue else {}, nil
	end

	function store.remove(userId: number, id: string): (boolean, string?)
		local ok, err = pcall(function()
			deps.gifts:UpdateAsync(key(userId), function(old: any): ...any
				if type(old) ~= "table" then
					return nil
				end
				local kept: { Entry } = {}
				for _, queued in old do
					if queued.id ~= id then
						table.insert(kept, queued)
					end
				end
				if #kept == #old then
					return nil
				end
				return kept
			end)
		end)
		if not ok then
			say("admin: could not clear gift " .. id .. " of " .. tostring(userId) .. ": " .. tostring(err))
			return false, tostring(err)
		end
		return true, nil
	end

	function store.readEvents(): (any, string?)
		local ok, record = pcall(function(): any
			return deps.events:GetAsync(EVENT_KEY)
		end)
		if not ok then
			say("admin: could not read the events: " .. tostring(record))
			return nil, tostring(record)
		end
		return if type(record) == "table" then record else {}, nil
	end

	function store.setEvent(kind: string, untilTime: number): (any, string?)
		local result: any = nil
		local ok, err = pcall(function()
			result = deps.events:UpdateAsync(EVENT_KEY, function(old: any): ...any
				local record: { [string]: any } = if type(old) == "table" then old else {}
				record[kind] = untilTime
				return record
			end)
		end)
		if not ok then
			say("admin: could not save the event " .. kind .. ": " .. tostring(err))
			return nil, tostring(err)
		end
		return result, nil
	end

	return store
end

-- Kept in memory, for Studio and for a live server whose DataStores cannot be opened: the same calls, nothing saved.
function AdminStore.memory(): StoreLike
	local values: { [string]: any } = {}
	local function copy(value: any): any
		if type(value) ~= "table" then
			return value
		end
		local out = {}
		for k, v in value do
			out[k] = copy(v)
		end
		return out
	end
	return {
		GetAsync = function(_self: any, k: string): any
			return copy(values[k])
		end,
		UpdateAsync = function(_self: any, k: string, transform: (any, any) -> ...any): ...any
			local new = transform(copy(values[k]), nil)
			if new ~= nil then
				values[k] = copy(new)
			end
			return copy(new)
		end,
	}
end

return AdminStore
