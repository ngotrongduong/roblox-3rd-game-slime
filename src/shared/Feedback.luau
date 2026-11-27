--!strict
-- The players' own words about the game, for the owner to tune it by (docs/ANALYTICS.md): a star rating, a topic and a
-- short line, sent from the feedback card (client/UiFeedback) to server/Feedback. These are the rules: what a message may
-- hold, how often, when the card opens by itself, and the record that is kept (no name, no user id).
local Config = if script then require(script.Parent.Config) else require("./Config")
local FarmState = if script then require(script.Parent.FarmState) else require("./FarmState")

type Farm = typeof(FarmState.newFarm(0))

export type Message = { rating: number, topic: string, text: string, device: string }

local Feedback = {}

-- The devices a client may name (UserInputService tells it; only a label for the owner's reading).
Feedback.Devices = { "Phone", "Tablet", "PC", "Console" }

-- The player's message checked: (message, nil) or (nil, reason). `lastAt` is when they last sent one.
function Feedback.check(data: any, lastAt: number?, now: number): (Message?, string?)
	if type(data) ~= "table" then
		return nil, "BAD_REQUEST"
	end
	local rating = data.rating
	if type(rating) ~= "number" or rating ~= math.floor(rating) or rating < 1 or rating > 5 then
		return nil, "BAD_RATING"
	end
	local topic = data.topic
	if topic ~= nil and (type(topic) ~= "string" or not table.find(Config.Feedback.Topics, topic)) then
		return nil, "BAD_TOPIC"
	end
	local text = data.text
	if text == nil then
		text = ""
	end
	if type(text) ~= "string" then
		return nil, "BAD_TEXT"
	end
	local length = utf8.len(text)
	if length == nil or length > Config.Feedback.MaxChars then
		return nil, "BAD_TEXT"
	end
	local device = data.device
	if device ~= nil and (type(device) ~= "string" or not table.find(Feedback.Devices, device)) then
		return nil, "BAD_REQUEST"
	end
	if lastAt and now - lastAt < Config.Feedback.CooldownSeconds then
		return nil, "COOLDOWN"
	end
	return {
		rating = rating,
		topic = if topic then topic else "None",
		text = string.match(text, "^%s*(.-)%s*$") or "",
		device = if device then device else "Unknown",
	},
		nil
end

-- The record kept in the store: the message (its text already filtered by Roblox) and where the player stands in the game.
function Feedback.entry(message: Message, text: string, farm: Farm, now: number, version: number): { [string]: any }
	return {
		t = now,
		r = message.rating,
		c = message.topic,
		m = text,
		d = message.device,
		v = version,
		lvl = FarmState.villageLevel(farm.areas),
		hrs = math.floor(farm.lifetime.secsPlayed / 360) / 10,
		slimes = #farm.slimes,
		tut = farm.tutorialDone ~= false,
	}
end

-- Whether the card should open by itself now: once, after AskAfterSeconds of play with the tutorial done, never after the
-- player has sent a message.
function Feedback.due(farm: Farm): boolean
	return farm.tutorialDone ~= false
		and farm.feedbackAsked ~= true
		and farm.feedbackAt == nil
		and farm.lifetime.secsPlayed >= Config.Feedback.AskAfterSeconds
end

-- The day's key in the store (UTC).
function Feedback.dayKey(now: number): string
	return os.date("!%Y-%m-%d", now) :: string
end

return Feedback
