--!strict
-- The Market's boards, drawn on a SurfaceGui on the part named Config.Market.ScreenName. Three boards share this code:
-- Top Slimes on workspace.Map.Market.<Config.Market.BoardModel> (the scene artist's model; rows from
-- ReplicatedStorage.<Config.Leaderboard.Folder>, "player<TAB>slime<TAB>level") and the two highscore boards
-- (Config.Highscores.Boards; rows "player<TAB>score"), drawn side by side on the back of that model. Nothing here blocks: a model may not exist yet or may stream in later, so a slow loop looks for
-- each screen, and the rows are only redrawn when the server changed them. Big letters, high contrast: read from across the square.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Board = require(ReplicatedStorage.Shared.Leaderboard)
local Scores = require(ReplicatedStorage.Shared.Highscores)

local L = Config.Leaderboard
local M = Config.Market
local U = Config.Ui
local FONT = (Enum.Font :: any)[U.Font] :: Enum.Font

-- One text column of a row: where it starts and how wide (shares of the row), its side, its colour.
type Col = { x: number, width: number, align: Enum.TextXAlignment, tint: string }
type Row = { frame: Frame, rank: TextLabel, cells: { TextLabel } }
type Drawn = { gui: SurfaceGui, rows: { Row }, empty: TextLabel }
type Spec = {
	gui: string,
	folder: string,
	title: string,
	empty: string,
	cols: { Col },
	-- the cells of a published line, or nil when it is not one
	decode: (text: any) -> { string }?,
	screen: () -> BasePart?,
}

local LEFT, RIGHT = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right

local function colour(name: string): Color3
	return Color3.fromHex((U.Colours :: any)[name])
end

-- The size in studs of the face of a part that the board is drawn on.
local function faceSize(part: BasePart, face: Enum.NormalId): Vector2
	if face == Enum.NormalId.Left or face == Enum.NormalId.Right then
		return Vector2.new(part.Size.Z, part.Size.Y)
	elseif face == Enum.NormalId.Top or face == Enum.NormalId.Bottom then
		return Vector2.new(part.Size.X, part.Size.Z)
	end
	return Vector2.new(part.Size.X, part.Size.Y)
end

local function text(parent: Instance, name: string, x: number, width: number, align: Enum.TextXAlignment, tint: string)
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.Position = UDim2.fromScale(x, 0)
	label.Size = UDim2.fromScale(width, 1)
	label.Font = FONT
	label.TextScaled = true
	label.TextColor3 = colour(tint)
	label.TextXAlignment = align
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.Text = ""
	label.Parent = parent
	return label
end

local function findScreenIn(board: Instance?): BasePart?
	local screen = if board then board:FindFirstChild(M.ScreenName, true) else nil
	return if screen and screen:IsA("BasePart") then screen else nil
end

local function findBoard(): Model?
	local map = workspace:FindFirstChild("Map")
	local market = if map then map:FindFirstChild(M.Model) else nil
	local board = if market then market:FindFirstChild(M.BoardModel) else nil
	return if board and board:IsA("Model") then board else nil
end

local function run(spec: Spec)
	local folder: Folder? = nil
	local drawn: Drawn? = nil
	-- (nil, not "": an empty board's signature is "", and it must still be drawn once to show its Empty line)
	local lastSignature: string? = nil
	local queued = false

	-- The empty board on the screen: a title and L.Rows blank lines.
	local function build(screen: BasePart): Drawn
		local gui = Instance.new("SurfaceGui")
		gui.Name = spec.gui
		gui.Face = (Enum.NormalId :: any)[L.Face] :: Enum.NormalId
		gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		gui.CanvasSize = faceSize(screen, gui.Face) * L.PixelsPerStud
		gui.LightInfluence = 0
		gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

		local back = Instance.new("Frame")
		back.Name = "Back"
		back.Size = UDim2.fromScale(1, 1)
		back.BackgroundColor3 = colour("Parchment")
		back.BorderSizePixel = 0
		back.Parent = gui

		local title = text(back, "Title", 0.04, 0.92, Enum.TextXAlignment.Center, "Wood")
		title.Size = UDim2.fromScale(0.92, L.TitleShare * 0.8)
		title.Position = UDim2.fromScale(0.04, L.TitleShare * 0.1)
		title.Text = spec.title

		local top = L.TitleShare
		local height = (1 - top - 0.03) / L.Rows
		local rows: { Row } = {}
		for index = 1, L.Rows do
			local frame = Instance.new("Frame")
			frame.Name = "Row" .. index
			frame.Position = UDim2.fromScale(0.03, top + (index - 1) * height)
			frame.Size = UDim2.fromScale(0.94, height * 0.92)
			frame.BackgroundColor3 = colour(if index % 2 == 1 then "CardDeep" else "Card")
			frame.BorderSizePixel = 0
			frame.Visible = false
			frame.Parent = back
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0.2, 0)
			corner.Parent = frame
			local rank =
				text(frame, "Rank", 0.02, 0.1, Enum.TextXAlignment.Center, if index == 1 then "Gold" else "Brown")
			local labels = { rank }
			local cells: { TextLabel } = {}
			for number, col in spec.cols do
				cells[number] = text(frame, "Cell" .. number, col.x, col.width, col.align, col.tint)
				table.insert(labels, cells[number])
			end
			-- (the letters grow to fill the row, up to a limit)
			for _, label in labels do
				local limit = Instance.new("UITextSizeConstraint")
				limit.MinTextSize = L.TextMin
				limit.MaxTextSize = L.TextMax
				limit.Parent = label
			end
			table.insert(rows, { frame = frame, rank = rank, cells = cells })
		end
		local empty = text(back, "Empty", 0.04, 0.92, Enum.TextXAlignment.Center, "BrownSoft")
		empty.Position = UDim2.fromScale(0.04, top + height)
		empty.Size = UDim2.fromScale(0.92, height)
		empty.Text = spec.empty
		empty.Visible = false

		gui.Parent = screen
		return { gui = gui, rows = rows, empty = empty }
	end

	-- Puts the server's rows on the screen, if they changed.
	local function draw()
		queued = false
		local target, source = drawn, folder
		if not target or not source then
			return
		end
		local published = source:GetAttribute("Count")
		local count = if type(published) == "number" then math.clamp(published, 0, L.Rows) else 0
		local lines: { string } = {}
		for index = 1, count do
			local row = source:GetAttribute("Row" .. index)
			table.insert(lines, if type(row) == "string" then row else "")
		end
		local signature = table.concat(lines, "\n")
		if signature == lastSignature and target.gui.Parent then
			return
		end
		lastSignature = signature
		for index, row in target.rows do
			local cells = spec.decode(lines[index])
			row.frame.Visible = cells ~= nil
			if cells then
				row.rank.Text = tostring(index)
				for number, label in row.cells do
					label.Text = cells[number] or ""
				end
			end
		end
		target.empty.Visible = count == 0
	end

	local function schedule()
		if not queued then
			queued = true
			task.defer(draw)
		end
	end

	-- The published rows: the server makes the folder at start; a client that is early waits for it.
	task.spawn(function()
		local found = ReplicatedStorage:WaitForChild(spec.folder, 30)
		if found and found:IsA("Folder") then
			folder = found
			found.AttributeChanged:Connect(schedule)
			schedule()
		else
			warn(Config.LogPrefix, "leaderboard: the server has not published ReplicatedStorage." .. spec.folder)
		end
	end)

	-- The screen: looked for slowly until it exists, and again if it leaves (a streamed-out model).
	task.spawn(function()
		local warned = false
		while true do
			local current = drawn
			if current and not current.gui:IsDescendantOf(workspace) then
				current.gui:Destroy()
				drawn = nil
				lastSignature = nil
			end
			if not drawn then
				local screen = spec.screen()
				if screen then
					drawn = build(screen)
					warned = false
					print(Config.LogPrefix, "leaderboard:", spec.folder, "screen found, drawing the board")
					schedule()
				elseif not warned then
					warned = true
					warn(Config.LogPrefix, "leaderboard: waiting for the screen of", spec.folder)
				end
			end
			task.wait(L.ScreenLookSeconds)
		end
	end)
end

run({
	gui = "LeaderboardGui",
	folder = L.Folder,
	title = L.Title,
	empty = L.Empty,
	cols = {
		{ x = 0.14, width = 0.34, align = LEFT, tint = "Brown" },
		{ x = 0.5, width = 0.32, align = LEFT, tint = "BrownSoft" },
		{ x = 0.84, width = 0.14, align = RIGHT, tint = "Brown" },
	},
	decode = function(line: any): { string }?
		local player, slime, level = Board.decodeRow(line)
		if player and slime and level then
			return { player, slime, tostring(level) }
		end
		return nil
	end,
	screen = function()
		return findScreenIn(findBoard())
	end,
})

-- The highscore boards are drawn on the back of the Top Slimes board, each on half of its plain Backing (a copy of the
-- whole model beside it was cut short by streaming and stood on the stalls, 2026-12-01): a thin screen part made here,
-- Across studs along the Backing's width, its Front facing out of the Backing's back face.
local H = Config.Highscores
local screens: { [string]: BasePart } = {}
for _, entry in H.Boards do
	run({
		gui = "HighscoreGui",
		folder = entry.Folder,
		title = entry.Title,
		empty = Config.Highscores.Empty,
		cols = {
			{ x = 0.14, width = 0.54, align = LEFT, tint = "Brown" },
			{ x = 0.68, width = 0.3, align = RIGHT, tint = "Brown" },
		},
		decode = function(line: any): { string }?
			local player, score = Scores.decodeRow(line)
			if player and score then
				return { player, tostring(score) }
			end
			return nil
		end,
		screen = function()
			local current = screens[entry.Folder]
			if current and current:IsDescendantOf(workspace) then
				return current
			end
			local board = findBoard()
			local backing = if board then board:FindFirstChild(H.Backing) else nil
			if not (board and backing and backing:IsA("BasePart")) then
				return nil
			end
			local part = Instance.new("Part")
			part.Name = entry.Folder
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.CastShadow = false
			part.Transparency = 1
			part.Size = Vector3.new(H.ScreenWidth, H.ScreenHeight, H.ScreenDepth)
			part.CFrame = backing.CFrame
				* CFrame.new(entry.Across, 0, (backing.Size.Z + H.ScreenDepth) / 2 + H.ScreenGap)
				* CFrame.Angles(0, math.pi, 0)
			part.Parent = board
			screens[entry.Folder] = part
			return part
		end,
	})
end
