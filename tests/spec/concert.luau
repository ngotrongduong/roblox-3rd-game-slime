-- The bandstand's concert: its clock, its acts and faces, and who the brain sends (one performer, a capped crowd, only
-- free slimes, only while a show runs).
local Brain = require("../../src/shared/Brain")
local Concert = require("../../src/shared/Concert")
local Config = require("../../src/shared/Config")
local FarmKit = require("../lib/FarmKit")
local Rng = require("../../src/shared/Rng")

local C = Config.Concert
local CYCLE = 833 * C.CycleSeconds -- a show starts here (Offset 0)
local SHOW = CYCLE + 10
local OFF = CYCLE + C.ShowSeconds + 100

local function spots()
	local s: { [string]: any } = { stage = { x = 0, z = 0 } }
	for k = 1, #C.Crowd do
		s["crowd:" .. k] = { x = k, z = 5 }
	end
	return s
end

return function(T)
	T.test("the show's clock runs ShowSeconds once a cycle, and a forced show starts at once", function()
		local on, into, endsAt = Concert.clock(SHOW)
		T.ok(on)
		T.eq(into, 10)
		T.eq(endsAt, CYCLE + C.ShowSeconds)
		T.ok(not (Concert.clock(OFF)))
		Concert.force(OFF)
		local forced, _, forcedEnd = Concert.clock(OFF + 1)
		T.ok(forced)
		T.eq(forcedEnd, OFF + C.ShowSeconds)
		Concert.force(-math.huge)
		T.ok(not (Concert.clock(OFF + 1)))
	end)
	T.test("the acts run intro, every act in turn, finale, bow", function()
		T.eq((Concert.moment(0)), "intro")
		local phrase = C.PhraseBeats * Concert.beatSeconds()
		for i, act in C.Acts do
			T.eq((Concert.moment(C.IntroSeconds + (i - 1) * phrase + 0.1)), act)
		end
		T.eq((Concert.moment(C.ShowSeconds - C.BowSeconds - 1)), "finale")
		local act, beat, share = Concert.moment(C.ShowSeconds - 0.25)
		T.eq(act, "bow")
		T.eq(beat, math.floor((C.BowSeconds - 0.25) / Concert.beatSeconds()))
		T.ok(share >= 0 and share < 1)
	end)
	T.test("every act has a face for the performer and the crowd", function()
		local t = 0
		while t < C.ShowSeconds do
			T.ok(type(Concert.face(0, t)) == "string")
			for slot = 1, #C.Crowd do
				T.ok(type(Concert.face(slot, t)) == "string")
			end
			t += 0.5
		end
	end)
	T.test("a free slime takes the stage while a show runs, held to its end", function()
		local farm = FarmKit.farm(SHOW)
		local action = Brain.choose(farm, "slime-1", { nearby = {}, spots = spots() } :: any, SHOW, Rng.new(1))
		T.eq(action.kind, "perform")
		T.eq(action.spot, "stage")
		T.eq((action :: any).hold, CYCLE + C.ShowSeconds)
	end)
	T.test("one performer only; the crowd fills its places and no more", function()
		local farm = FarmKit.farm(SHOW)
		local reserved: { [string]: string } = { stage = "other" }
		for k = 1, #C.Crowd do
			local ctx = { nearby = {}, spots = spots(), reserved = reserved }
			local action = Brain.choose(farm, "slime-1", ctx :: any, SHOW, Rng.new(k))
			T.eq(action.kind, "cheer")
			T.eq(action.spot, "crowd:" .. k)
			reserved[action.spot] = "slime-" .. (k + 10)
		end
		local full = Brain.choose(
			farm,
			"slime-1",
			{ nearby = {}, spots = spots(), reserved = reserved } :: any,
			SHOW,
			Rng.new(1)
		)
		T.ok(full.kind ~= "cheer" and full.kind ~= "perform")
	end)
	T.test("no concert off the show, past its last call, or without a stage", function()
		local farm = FarmKit.farm(SHOW)
		local off = Brain.choose(farm, "slime-1", { nearby = {}, spots = spots() } :: any, OFF, Rng.new(1))
		T.ok(off.kind ~= "perform" and off.kind ~= "cheer")
		local late = CYCLE + C.ShowSeconds - C.LastCallSeconds + 1
		local tooLate = Brain.choose(farm, "slime-1", { nearby = {}, spots = spots() } :: any, late, Rng.new(1))
		T.ok(tooLate.kind ~= "perform" and tooLate.kind ~= "cheer")
		local noStage = Brain.choose(farm, "slime-1", { nearby = {} } :: any, SHOW, Rng.new(1))
		T.ok(noStage.kind ~= "perform" and noStage.kind ~= "cheer")
	end)
	T.test("a working slime keeps working through the show", function()
		local farm = FarmKit.farm(SHOW)
		farm.work.training.slots[1].worker = "slime-1"
		local action = Brain.choose(farm, "slime-1", { nearby = {}, spots = spots() } :: any, SHOW, Rng.new(1))
		T.eq(action.kind, "work")
	end)
	T.test("a performer and a cheer slime reserve their own place", function()
		T.eq(Brain.reservationKeys({ kind = "perform", spot = "stage" } :: any)[1], "stage")
		T.eq(Brain.reservationKeys({ kind = "cheer", spot = "crowd:3" } :: any)[1], "crowd:3")
	end)
end
