--!strict
-- The slime book: every slime of the player's own village as a card, with sort and filter, and a detail page.
-- Opened by the round edge button. Reads published attributes; asks the server through ctx.request.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local SoundKit = require(script.Parent.SoundKit)
local UiIndex = require(script.Parent.UiIndex)
local UiKit = require(script.Parent.UiKit)
local UiSlimeList = require(script.Parent.UiSlimeList)
local UiSlimeSheet = require(script.Parent.UiSlimeSheet)
local UiSlimes = require(script.Parent.UiSlimes)

local U = Config.Ui

export type Context = {
	own: () -> Folder?,
	request: (data: { [string]: any }, onSuccess: () -> ()) -> (),
}

local UiBook = {}
local ctx: Context? = nil
local filter = U.BookFilters[1]
-- "slimes" or "index"
local page = "slimes"
local detail: string? = nil
local view: UiSlimeList.List? = nil
local detailSheet: UiSlimeSheet.Sheet? = nil
local countLabel: TextLabel? = nil
local content: Frame? = nil
local header: Frame? = nil
-- where the slime page's Back leads when another screen opened it (UiBook.openSlime), instead of the book's list
local backTo: (() -> ())? = nil

local filterLabels: { [string]: string } = { all = "All", free = "Free", working = "Work", babies = "Baby" }

local function passes(slime: Configuration): boolean
	if filter == "free" then
		return UiSlimes.isFree(slime)
	elseif filter == "working" then
		return UiSlimes.job(slime) ~= nil
	elseif filter == "babies" then
		return UiSlimes.isBaby(slime)
	end
	return true
end

local function entries(): { UiSlimeList.Entry }
	local list: { UiSlimeList.Entry } = {}
	local own = if ctx then ctx.own() else nil
	for _, slime in UiSlimes.slimes(own) do
		if passes(slime) then
			table.insert(list, { slime = slime, mark = UiSlimeList.stateMark(slime) })
		end
	end
	return list
end

local function clearDetail()
	detail = nil
	detailSheet = nil
end

local render: () -> ()

local function drawDetail(id: string)
	local host, bar, context = content, header, ctx
	local own = if context then context.own() else nil
	local folder = if own then own:FindFirstChild("Slimes") else nil
	local slime = if folder then folder:FindFirstChild(id) else nil
	if not (host and bar and context and slime and slime:IsA("Configuration")) then
		clearDetail()
		render()
		return
	end
	UiSlimes.releaseAll()
	UiKit.clear(host)
	UiKit.clear(bar)
	view = nil
	-- the RPG character sheet: header, slime on its pedestal, gear slots, needs, stats, trait, Stop work
	detailSheet = UiSlimeSheet.new(host, bar, slime, context.request, function()
		local back = backTo
		if back then
			back()
			return
		end
		clearDetail()
		render()
	end)
end

render = function()
	local host, bar = content, header
	if not (host and bar and ctx) then
		return
	end
	if detail then
		drawDetail(detail)
		return
	end
	UiSlimes.releaseAll()
	UiIndex.release()
	UiKit.clear(host)
	UiKit.clear(bar)
	detailSheet = nil
	-- (the slime page may have shrunk the book to its own height)
	UiKit.setModalHeight(nil)
	-- The two pages of the book: the player's own slimes, and the Index of every kind there is.
	UiKit.segmented(
		bar,
		{
			{ id = "slimes", icon = "slimes" },
			{ id = "index", icon = "collection" },
		},
		page,
		function(id)
			page = id
			SoundKit.play("page")
			render()
		end,
		{ Name = "Pages", ItemWidth = U.Touch, Size = UDim2.fromOffset(U.Touch * 2 + U.Gap, U.Touch) }
	)
	countLabel = UiKit.label(bar, "", U.TextNormal, "Brown", {
		Position = UDim2.fromOffset(U.Touch * 2 + U.Gap * 3, 0),
		Size = UDim2.fromOffset(120, U.Touch),
		TextTruncate = Enum.TextTruncate.None,
	})
	if page == "index" then
		local own = ctx.own()
		local have, all = UiIndex.totals(own)
		local label = countLabel :: TextLabel
		label.Text = "Index " .. have .. "/" .. all
		UiIndex.draw(host, own)
		-- (the Index's intro is done once the player has looked at it)
		if own and own:GetAttribute("IndexSeen") == false then
			ctx.request({ action = "IndexSeen" }, function() end)
		end
		return
	end
	local filters = {}
	for _, id in U.BookFilters do
		table.insert(filters, { id = id, text = filterLabels[id] })
	end
	UiKit.segmented(host, filters, filter, function(id)
		filter = id
		if view then
			view.refresh()
		end
	end, { Name = "Filters" })
	local area = UiKit.make("Frame", {
		Name = "List",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, U.Touch + U.Gap),
		Size = UDim2.new(1, 0, 1, -U.Touch - U.Gap),
	}, host)
	local list = UiSlimeList.new(area, {
		entries = entries,
		onTap = function(slime)
			detail = slime.Name
			render()
		end,
	})
	view = list
	list.refresh()
	UiBook.refresh()
end

-- Called when a slime or the village changes: redraws in place.
function UiBook.refresh()
	if UiKit.modalId() ~= "book" then
		return
	end
	local own = if ctx then ctx.own() else nil
	if page == "index" then
		return
	end
	if countLabel and own then
		countLabel.Text = tostring(own:GetAttribute("Population") or 0)
			.. "/"
			.. tostring(own:GetAttribute("Limit") or 0)
	end
	if detail then
		local folder = if own then own:FindFirstChild("Slimes") else nil
		if not (folder and folder:FindFirstChild(detail)) then
			clearDetail()
			render()
		elseif detailSheet then
			detailSheet.refresh()
		end
	elseif view then
		view.refresh()
	end
end

function UiBook.isOpen(): boolean
	return UiKit.modalId() == "book"
end

-- Opens the book (or closes it when open); with `slimeId`, straight at that slime's page (and never closes).
function UiBook.open(context: Context, slimeId: string?)
	if UiBook.isOpen() and not slimeId then
		UiKit.closeModal()
		return
	end
	ctx = context
	detail = nil
	-- the Index's intro opens the book on the Index
	local own = context.own()
	if slimeId then
		page = "slimes"
	elseif own and own:GetAttribute("GuideId") == "index" then
		page = "index"
	end
	local modal = UiKit.openModal("book", {
		Width = U.BookWidth,
		Height = U.BookHeight,
		OnClose = function()
			UiSlimes.releaseAll()
			UiIndex.release()
			view, detailSheet, countLabel, content, header = nil, nil, nil, nil, nil
			detail, backTo = nil, nil
		end,
	})
	content, header = modal.content, modal.header
	SoundKit.play("book.open")
	-- (after the modal: closing an open book on the way clears `detail`)
	detail = slimeId
	render()
end

-- The book's context, given once at start, so another screen can open a slime's page (a team member's gear, the owner
-- 2026-11-16).
function UiBook.start(context: Context)
	ctx = context
end

-- With `onBack`, the page's Back runs it (a team's members sheet opens again, the owner 2026-11-28) instead of showing the
-- book's list.
function UiBook.openSlime(slimeId: string, onBack: (() -> ())?)
	if ctx then
		UiBook.open(ctx, slimeId)
		-- (after the modal: closing a book open on the way clears it)
		backTo = onBack
	end
end

return UiBook
