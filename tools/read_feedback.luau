--!strict
-- Reads the players' feedback (server/Feedback, docs/ANALYTICS.md) from the live game's Feedback store and returns it as
-- text, newest day first: run it in a Studio that has the published place open (Studio MCP execute_luau, Edit datamodel, or
-- `node tools/studio_mcp.js run tools/read_feedback.luau <studio_id> Edit`), with Game Settings > Security > "Enable Studio
-- Access to API Services" on. It only reads.
local DataStoreService = game:GetService("DataStoreService")

local DAYS = 14
local STORE = "Feedback1" -- Config.Feedback.StoreName

local store = DataStoreService:GetDataStore(STORE)
local now = os.time()
local lines: { string } = {}
local count, stars = 0, 0
local byStars: { number } = { 0, 0, 0, 0, 0 }
for back = 0, DAYS - 1 do
	local key = os.date("!%Y-%m-%d", now - back * 86400) :: string
	local ok, list = pcall(function(): any
		return store:GetAsync(key)
	end)
	if not ok then
		table.insert(lines, key .. ": could not read (" .. tostring(list) .. ")")
	elseif type(list) == "table" and #list > 0 then
		table.insert(lines, string.format("== %s: %d messages", key, #list))
		for _, e in list do
			count += 1
			stars += e.r or 0
			byStars[e.r or 1] += 1
			table.insert(
				lines,
				string.format(
					"%s  %d* %-9s %-7s v%s lvl %s %sh slimes %s%s  %s",
					os.date("!%H:%M", e.t or 0),
					e.r or 0,
					tostring(e.c),
					tostring(e.d),
					tostring(e.v),
					tostring(e.lvl),
					tostring(e.hrs),
					tostring(e.slimes),
					if e.tut then "" else " (in tutorial)",
					tostring(e.m or "")
				)
			)
		end
	end
end
local head = string.format(
	"%d messages in %d days, average %.2f stars (1*:%d 2*:%d 3*:%d 4*:%d 5*:%d)",
	count,
	DAYS,
	if count > 0 then stars / count else 0,
	byStars[1],
	byStars[2],
	byStars[3],
	byStars[4],
	byStars[5]
)
return head .. "\n" .. table.concat(lines, "\n")
