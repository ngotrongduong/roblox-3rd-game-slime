--!strict
-- Building blocks for the village's landmark buildings (village v2; the owner, 2026-11-16: taller, more detail,
-- better finished, built sensibly): walls, roofs, towers, silos, windows, clocks and banners made of plain parts
-- in the classic stud look. Everything is placed in a building's own frame (x across, y up from the ground, z
-- from the front, -z, to the back). A "face" is a frame standing on the outside of a wall: its -Z points out of
-- the wall, its X runs along it, its Y is up.
-- Solid pieces (walls, roofs, drums) collide; trim (beams, frames, cloth, ticks) does not and casts no shadow,
-- so a building costs a phone little more than its few big blocks.
-- Real surfaces (the owner, 2026-11-16: "paste textures so the building looks more real"): `skins` names the
-- material every colour of the building stands for (the wall colour is plaster, the beam colour is wood, the
-- roof colour is clay tiles), keyed by the colour's hex, so every helper below textures its parts without being
-- told. A colour with no skin keeps the stud look. `seeThrough` is how see-through every Glass part is.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local FaceArt = require(ReplicatedStorage.Shared.FaceArt)
local SlimeShape = require(ReplicatedStorage.Shared.SlimeShape)
local PondStages = require(script.Parent.PondStages)

local Architecture = {}

local GLASS = Config.LibraryKit.WindowGlass
local GLAZED: { [string]: boolean } = GLASS.Windows :: any
local function rgb(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

function Architecture.new(m: Instance, frame: CFrame, skins: { [string]: Enum.Material }?, seeThrough: number?)
	local b = {}

	-- A landmark whose seen body is one Blender model (the owner, 2026-11-17: every building rebuilt in Blender,
	-- its great door open, the hall walked into) still builds its shell of parts, for what a model cannot be. Of
	-- the parts named here the solid ones stay, a little smaller, inside the model: they are the collision and
	-- what stops the camera at a wall. The trim is made but never put in the place.
	local ghost: { [string]: boolean }? = nil
	function b.ghost(names: { [string]: boolean }?)
		ghost = names
	end

	-- THE OWNER'S WINDOWS SEEN THROUGH (his notes, 2026-11-19: "có thể nhìn xuyên qua các ô kính ... từ bên ngoài hay
	-- bên trong"): each one's pane is an opening with clear glass in it, through the model's wall behind it (cut in
	-- Blender by the attributes left on the glass: tools/map/window_openings.luau, tools/blender/landmark_bodies.py).
	-- `b.finish()`, once the landmark is built, cuts every thin wall of parts behind a window (the ghosts, the game's own)
	-- round its opening; a window on the face of a deep mass of parts (a dormer's, a turret's) keeps a dark glass.
	type Hole = { face: CFrame, x: number, y: number, hx: number, hy: number, glass: BasePart }
	local holes: { Hole } = {}
	local ghosts: { [BasePart]: boolean } = {}
	local REACH = 2.5 -- (how deep behind a window a wall may end and still be its wall)

	-- where the part `g` starts and ends behind the window `h`, if it lies square across its opening, and whether it
	-- covers the opening's middle
	local function across(g: BasePart, h: Hole): (number?, number?, boolean)
		local rel = h.face:ToObjectSpace(g.CFrame)
		local s = g.Size / 2
		local function reach(axis: Vector3): number
			return math.abs(rel.XVector:Dot(axis)) * s.X
				+ math.abs(rel.YVector:Dot(axis)) * s.Y
				+ math.abs(rel.ZVector:Dot(axis)) * s.Z
		end
		local ex, ey, ez = reach(Vector3.xAxis), reach(Vector3.yAxis), reach(Vector3.zAxis)
		local square = math.max(math.abs(rel.XVector.Z), math.abs(rel.YVector.Z), math.abs(rel.ZVector.Z)) > 0.99
		local p = rel.Position
		if
			square
			and p.Z - ez > -0.15
			and math.abs(p.X - h.x) < ex + h.hx - 0.05
			and math.abs(p.Y - h.y) < ey + h.hy - 0.05
		then
			return p.Z - ez, p.Z + ez, math.abs(p.X - h.x) < ex and math.abs(p.Y - h.y) < ey
		end
		return nil, nil, false
	end

	-- the wall `g` cut round the opening of `h`: the boxes left and right of it, under and over it, which it returns (a
	-- ghost wedge, a gable's, is only made unseen: it keeps its collision)
	local function cut(g: BasePart, h: Hole): { BasePart }
		local left: { BasePart } = {}
		local block = g:IsA("Part") and (g :: Part).Shape == Enum.PartType.Block
		if not block then
			g.Transparency = 1
			return left
		end
		local rel = h.face:ToObjectSpace(g.CFrame)
		local s = g.Size / 2
		local function reach(axis: Vector3): number
			return math.abs(rel.XVector:Dot(axis)) * s.X
				+ math.abs(rel.YVector:Dot(axis)) * s.Y
				+ math.abs(rel.ZVector:Dot(axis)) * s.Z
		end
		local p = rel.Position
		local x0, x1, y0, y1 =
			p.X - reach(Vector3.xAxis),
			p.X + reach(Vector3.xAxis),
			p.Y - reach(Vector3.yAxis),
			p.Y + reach(Vector3.yAxis)
		local ez = reach(Vector3.zAxis)
		local hx0, hx1 = math.max(h.x - h.hx, x0), math.min(h.x + h.hx, x1)
		local hy0, hy1 = math.max(h.y - h.hy, y0), math.min(h.y + h.hy, y1)
		for _, r in { { x0, hx0, y0, y1 }, { hx1, x1, y0, y1 }, { hx0, hx1, y0, hy0 }, { hx0, hx1, hy1, y1 } } do
			if r[2] - r[1] > 0.05 and r[4] - r[3] > 0.05 then
				local q = g:Clone()
				q.Size = Vector3.new(r[2] - r[1], r[4] - r[3], ez * 2)
				q.CFrame = h.face * CFrame.new((r[1] + r[2]) / 2, (r[3] + r[4]) / 2, p.Z)
				q.Parent = g.Parent
				ghosts[q] = true
				table.insert(left, q)
			end
		end
		g:Destroy()
		return left
	end

	-- every window opened, once the whole landmark stands (its walls come before and after its windows): the ghost walls
	-- behind it cut round it and its glass clear, unless it sits on the face of a part the game built (it stays dark)
	function b.finish()
		local parts: { BasePart } = {}
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") and not d:IsA("MeshPart") then
				table.insert(parts, d)
			end
		end
		for _, h in holes do
			local behind, shut = {}, false
			for _, p in parts do
				local near, far, whole = across(p, h)
				-- (a wall the window is on: thin, a ghost or the game's own block or a ghost wedge; anything else that
				-- shows over the opening's middle, a dormer's or a turret's whole mass, shuts it; one that only reaches
				-- its edge, a loft's floor, a crate, is seen through the glass as it is: the Granary's era-5 wing)
				if near and far and near < 0.6 and p.Parent then
					local block = p:IsA("Part") and (p :: Part).Shape == Enum.PartType.Block
					if far < REACH and (block or ghosts[p]) then
						table.insert(behind, p)
					elseif not ghosts[p] and p.Transparency < 0.3 and whole then
						shut = true
					end
				end
			end
			local g = h.glass
			local look = if shut then GLASS.Blind else GLASS.Clear
			g.Color = rgb(look.Colour)
			g.Transparency = look.Transparency
			g.Reflectance = look.Reflectance
			if not shut then
				g:SetAttribute("Open", true)
				-- (the clear pane stands in the hole as its wall: a sill 2 studs over a floor is a step, and the Garden's
				-- era-3 player walked out through one, 2026-11-22; the camera still looks through its half-clear glass)
				g.CanCollide = true
				for _, p in behind do
					for _, q in cut(p, h) do
						table.insert(parts, q)
					end
				end
			end
		end
		holes = {}
	end

	local function make(
		class: string,
		name: string,
		size: Vector3,
		cf: CFrame,
		colour: Color3,
		material: Enum.Material?,
		solid: boolean
	): BasePart
		local p = (Instance.new :: any)(class) :: BasePart
		p.Name = name
		p.Size = size
		p.CFrame = cf
		p.Color = colour
		p.Anchored = true
		local skin = material or (skins and skins[colour:ToHex()])
		if skin then
			p.Material = skin
			if skin == Enum.Material.Glass and seeThrough then
				p.Transparency = seeThrough
			end
		else
			PondStages.studLook(p, nil)
		end
		p.CastShadow = solid and size.Magnitude > 4
		if not solid then
			p.CanCollide = false
			p.CanTouch = false
			p.CanQuery = false
		end
		if ghost and ghost[name] then
			if not solid then
				return p
			end
			p.Size =
				Vector3.new(math.max(size.X - 0.12, 0.05), math.max(size.Y - 0.12, 0.05), math.max(size.Z - 0.12, 0.05))
			p.CastShadow = false
			p.Parent = m
			ghosts[p] = true
			return p
		end
		p.Parent = m
		return p
	end

	function b.at(x: number, y: number, z: number): CFrame
		return frame * CFrame.new(x, y, z)
	end

	-- A face at (x, y, z) on a wall; `out` is the way out of the wall in the building's frame.
	function b.face(x: number, y: number, z: number, out: Vector3): CFrame
		local p = frame * CFrame.new(x, y, z)
		return CFrame.lookAt(p.Position, p.Position + frame:VectorToWorldSpace(out))
	end

	function b.box(
		name: string,
		sx: number,
		sy: number,
		sz: number,
		cf: CFrame,
		colour: Color3,
		material: Enum.Material?
	)
		return make("Part", name, Vector3.new(sx, sy, sz), cf, colour, material, true)
	end

	function b.trim(
		name: string,
		sx: number,
		sy: number,
		sz: number,
		cf: CFrame,
		colour: Color3,
		material: Enum.Material?
	)
		return make("Part", name, Vector3.new(sx, sy, sz), cf, colour, material, false)
	end

	-- A wedge: low at its -Z, high at its +Z.
	function b.wedge(
		name: string,
		sx: number,
		sy: number,
		sz: number,
		cf: CFrame,
		colour: Color3,
		material: Enum.Material?
	)
		return make("WedgePart", name, Vector3.new(sx, sy, sz), cf, colour, material, true)
	end

	-- An upright cylinder, its middle at `cf`.
	function b.cyl(
		name: string,
		radius: number,
		height: number,
		cf: CFrame,
		colour: Color3,
		material: Enum.Material?,
		solid: boolean?
	)
		local p = make(
			"Part",
			name,
			Vector3.new(height, radius * 2, radius * 2),
			cf * CFrame.Angles(0, 0, math.pi / 2),
			colour,
			material,
			solid ~= false
		) :: Part
		p.Shape = Enum.PartType.Cylinder
		return p
	end

	-- A round plate lying on a face (a clock's dial, the head of an arched window), `thick` deep.
	function b.disc(name: string, radius: number, thick: number, face: CFrame, colour: Color3, material: Enum.Material?)
		local p = make(
			"Part",
			name,
			Vector3.new(thick, radius * 2, radius * 2),
			face * CFrame.Angles(0, math.pi / 2, 0),
			colour,
			material,
			false
		) :: Part
		p.Shape = Enum.PartType.Cylinder
		return p
	end

	function b.ball(name: string, radius: number, cf: CFrame, colour: Color3, material: Enum.Material?)
		local p = make("Part", name, Vector3.one * radius * 2, cf, colour, material, false) :: Part
		p.Shape = Enum.PartType.Ball
		return p
	end

	-- A round bar from `p1` to `p2` (points in the building's frame): poles, pipes, crane arms.
	function b.rod(name: string, radius: number, p1: Vector3, p2: Vector3, colour: Color3, material: Enum.Material?)
		local a, c = frame:PointToWorldSpace(p1), frame:PointToWorldSpace(p2)
		local up = if math.abs((c - a).Unit.Y) > 0.99 then Vector3.xAxis else Vector3.yAxis
		local p = make(
			"Part",
			name,
			Vector3.new((c - a).Magnitude, radius * 2, radius * 2),
			CFrame.lookAt((a + c) / 2, c, up) * CFrame.Angles(0, math.pi / 2, 0),
			colour,
			material,
			false
		) :: Part
		p.Shape = Enum.PartType.Cylinder
		return p
	end

	-- A square bar `w` wide and `t` thick from `p1` to `p2`: braces, sloping boards.
	function b.beam(
		name: string,
		w: number,
		t: number,
		p1: Vector3,
		p2: Vector3,
		colour: Color3,
		material: Enum.Material?
	)
		local a, c = frame:PointToWorldSpace(p1), frame:PointToWorldSpace(p2)
		local up = if math.abs((c - a).Unit.Y) > 0.99 then Vector3.xAxis else Vector3.yAxis
		return make(
			"Part",
			name,
			Vector3.new(w, t, (c - a).Magnitude),
			CFrame.lookAt((a + c) / 2, c, up),
			colour,
			material,
			false
		)
	end

	-- A gable roof over a rectangle `len` long (the ridge, along `cf`'s X) and `span` across, `cf` at the middle
	-- of the walls' top. It rises `rise` over the walls and hangs `over` past them all round; the two gable ends
	-- are filled in `gableColour`. The roof is two slabs `thick` deep, their top on the roof's line, so the gable
	-- walls stand back under a real overhang (a solid roof hid them and everything on them). `only` (-1 or 1)
	-- fills and boards that end alone: the other runs into a wall. Returns the ridge's height over `cf`.
	function b.gable(
		cf: CFrame,
		len: number,
		span: number,
		rise: number,
		over: number,
		colour: Color3,
		gableColour: Color3,
		boardColour: Color3,
		material: Enum.Material?,
		thick: number?,
		only: number?
	): number
		local half = span / 2
		local pitch = rise / half
		local depth, height = half + over, pitch * (half + over)
		local base = -pitch * over -- the eave hangs below the walls' top
		local angle = math.atan2(height, depth)
		local slope = math.sqrt(depth ^ 2 + height ^ 2)
		local t = thick or math.clamp(span * 0.035, 0.25, 0.6)
		local drop = t / math.cos(angle) -- how far the slab's underside hangs below the roof's line
		local ends: { number } = if only then { only } else { -1, 1 }
		for _, s in { -1, 1 } do
			local turn = if s < 0 then CFrame.identity else CFrame.Angles(0, math.pi, 0)
			-- (the slab's own Y is the roof's outward normal)
			local lie = cf * CFrame.new(0, base + height / 2, s * depth / 2) * CFrame.Angles(s * angle, 0, 0)
			b.trim("Roof", len + over * 2, t, slope, lie * CFrame.new(0, -t / 2, 0), colour, material).CastShadow = true
			for _, e in ends do
				b.wedge(
					"Gable",
					0.5,
					rise - drop,
					half - drop / pitch,
					cf * CFrame.new(e * (len / 2 - 0.25), (rise - drop) / 2, s * (half - drop / pitch) / 2) * turn,
					gableColour
				)
				-- a barge board along the slope at each end
				b.trim(
					"BargeBoard",
					0.25,
					t + 0.3,
					slope,
					lie * CFrame.new(e * (len / 2 + over + 0.05), -t / 2, 0),
					boardColour
				)
			end
		end
		b.trim(
			"Ridge",
			len + over * 2 + 0.4,
			0.5,
			math.max(0.8, t * 2 * math.sin(angle) + 0.3),
			cf * CFrame.new(0, rise + 0.1, 0),
			boardColour
		)
		return rise
	end

	-- A pyramid roof over a rectangle `w` by `d`, `cf` at the middle of its foot (four corner wedges; a tall
	-- `rise` makes a spire).
	function b.pyramid(cf: CFrame, w: number, d: number, rise: number, colour: Color3, material: Enum.Material?)
		-- a corner wedge's top stands over its (+X, -Z) corner
		local quads = { { 0, -1, 1 }, { 1, 1, 1 }, { 2, 1, -1 }, { 3, -1, -1 } }
		for _, q in quads do
			local odd = q[1] % 2 == 1
			make(
				"CornerWedgePart",
				"Spire",
				Vector3.new(if odd then d / 2 else w / 2, rise, if odd then w / 2 else d / 2),
				cf * CFrame.new(q[2] * w / 4, rise / 2, q[3] * d / 4) * CFrame.Angles(0, q[1] * math.pi / 2, 0),
				colour,
				material,
				true
			)
		end
	end

	-- A mesh piece of the library kit (`src`: one MeshPart, the model's pivot where the piece is held) with that pivot
	-- at `cf`, stretched by `scale` and painted `colour`. It wears its colour's skin like a part; nothing collides with it.
	function b.mesh(src: Model, cf: CFrame, scale: Vector3, colour: Color3, material: Enum.Material?): BasePart?
		local source = src:FindFirstChildWhichIsA("BasePart")
		if not source then
			return nil
		end
		local p = source:Clone()
		p.Size = source.Size * scale
		-- (the kit's own turn stays: LibraryKit turns an uploaded file's mesh back to its front)
		p.CFrame = cf * CFrame.new(source.Position * scale) * source.CFrame.Rotation
		p.Color = colour
		p.Material = material or (skins and skins[colour:ToHex()]) or Enum.Material.SmoothPlastic
		if p.Material == Enum.Material.Glass and seeThrough then
			p.Transparency = seeThrough
		end
		p.CastShadow = p.Size.Magnitude > 4
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.Parent = m
		-- (the owner's windows: their glass, a prop of its own beside them in the kit, lies in the opening, made clear by
		-- `b.finish()`: see THE OWNER'S WINDOWS SEEN THROUGH)
		local glazed = if GLAZED[src.Name] and src.Parent then src.Parent:FindFirstChild(src.Name .. "_Glass") else nil
		if glazed and glazed:IsA("Model") then
			local g = b.mesh(glazed, cf, scale, rgb(GLASS.Blind.Colour), Enum.Material.Glass)
			if g then
				g.Transparency = GLASS.Blind.Transparency
				g.Reflectance = GLASS.Blind.Reflectance
				g.CastShadow = false
				g:SetAttribute("Window", src.Name)
				g:SetAttribute("Place", frame:ToObjectSpace(cf))
				g:SetAttribute("Scale", scale)
				local at = cf:PointToObjectSpace(g.Position)
				table.insert(
					holes,
					{ face = cf, x = at.X, y = at.Y, hx = g.Size.X / 2 + 0.05, hy = g.Size.Y / 2 + 0.05, glass = g }
				)
			end
		end
		return p
	end

	-- A cone roof of `steps` rings, each smaller, `cf` at the middle of its foot; a ball on its tip.
	function b.cone(cf: CFrame, radius: number, rise: number, steps: number, colour: Color3, tip: Color3?)
		local h = rise / steps
		for i = 1, steps do
			b.cyl("Cone", radius * (1 - (i - 1) / steps), h, cf * CFrame.new(0, (i - 0.5) * h, 0), colour, nil, i == 1)
		end
		if tip then
			b.ball("Finial", math.max(0.3, radius * 0.14), cf * CFrame.new(0, rise + radius * 0.08, 0), tip)
		end
	end

	-- Timber framing on a wall `len` long and `h` high, the face at its middle: rails at the foot and the top,
	-- posts about every 3 studs, a brace in each end bay.
	function b.timber(face: CFrame, len: number, h: number, colour: Color3)
		local T, OUT = 0.4, -0.1
		for _, y in { -h / 2 + T / 2, h / 2 - T / 2 } do
			b.trim("Rail", len, T, 0.3, face * CFrame.new(0, y, OUT), colour)
		end
		local bays = math.max(1, math.round(len / 3.2))
		local step = (len - T) / bays
		for i = 0, bays do
			b.trim("Post", T, h, 0.3, face * CFrame.new(-len / 2 + T / 2 + i * step, 0, OUT), colour)
		end
		if bays >= 2 and h >= 3 then
			local run = math.sqrt(step ^ 2 + h ^ 2)
			for _, s in { -1, 1 } do
				b.trim(
					"Brace",
					T * 0.8,
					run - 0.6,
					0.24,
					face
						* CFrame.new(s * (len / 2 - T / 2 - step / 2), 0, OUT)
						* CFrame.Angles(0, 0, s * math.atan2(step, h)),
					colour
				)
			end
		end
	end

	-- A window, the face at its middle: a frame with depth, glazing bars, a sill; shutters, a round head and a
	-- flower box when asked.
	function b.window(
		face: CFrame,
		w: number,
		h: number,
		frameColour: Color3,
		glass: Color3,
		opts: { shutters: Color3?, arch: boolean?, flowers: boolean?, glow: boolean?, through: number? }?
	)
		local o: { shutters: Color3?, arch: boolean?, flowers: boolean?, glow: boolean?, through: number? } = opts or {}
		local glassMat = if o.glow then Enum.Material.Neon else nil
		-- (on a hollow building the pane goes `through` the wall and shows inside too)
		local deep = if o.through then o.through + 0.1 else 0
		-- (proud of a wall's timber, which stands 0.25 out)
		b.trim("WindowFrame", w + 0.5, h + 0.5, 0.3, face * CFrame.new(0, 0, -0.2), frameColour)
		b.trim("WindowGlass", w, h, 0.36 + deep, face * CFrame.new(0, 0, -0.21 + deep / 2), glass, glassMat)
		b.trim("WindowBar", 0.14, h, 0.42, face * CFrame.new(0, 0, -0.21), frameColour)
		b.trim("WindowBar", w, 0.14, 0.42, face * CFrame.new(0, 0, -0.21), frameColour)
		b.trim("WindowSill", w + 0.9, 0.25, 0.6, face * CFrame.new(0, -h / 2 - 0.3, -0.3), frameColour)
		if o.arch then
			b.disc("WindowHead", w / 2 + 0.25, 0.3, face * CFrame.new(0, h / 2, -0.2), frameColour)
			b.disc("WindowHeadGlass", w / 2, 0.36, face * CFrame.new(0, h / 2, -0.21), glass, glassMat)
		end
		if o.shutters then
			for _, s in { -1, 1 } do
				b.trim(
					"Shutter",
					w * 0.42,
					h + 0.2,
					0.16,
					face * CFrame.new(s * (w / 2 + 0.3 + w * 0.21), 0, -0.22),
					o.shutters
				)
			end
		end
		if o.flowers then
			b.trim(
				"FlowerBox",
				w + 0.7,
				0.5,
				0.7,
				face * CFrame.new(0, -h / 2 - 0.65, -0.4),
				Color3.fromRGB(128, 84, 50)
			)
			b.trim(
				"FlowerLeaves",
				w + 0.5,
				0.3,
				0.55,
				face * CFrame.new(0, -h / 2 - 0.32, -0.4),
				Color3.fromRGB(86, 160, 70)
			)
			local blooms = { Color3.fromRGB(255, 120, 150), Color3.fromRGB(255, 214, 80), Color3.fromRGB(240, 90, 80) }
			for i, c in blooms do
				b.ball("Flower", 0.24, face * CFrame.new((i - 2) * (w / 3 + 0.1), -h / 2 - 0.12, -0.45), c)
			end
		end
	end

	-- A clock, the face at its middle: a rim, a dial, twelve ticks (no numerals: the owner's rule on text), two
	-- hands at ten past ten.
	function b.clock(face: CFrame, r: number, rim: Color3, dial: Color3, hands: Color3)
		b.disc("ClockRim", r * 1.18, 0.4, face * CFrame.new(0, 0, -0.1), rim)
		b.disc("ClockDial", r, 0.5, face * CFrame.new(0, 0, -0.12), dial)
		for k = 0, 11 do
			local big = k % 3 == 0
			b.trim(
				"ClockTick",
				r * (if big then 0.1 else 0.06),
				r * (if big then 0.22 else 0.13),
				0.1,
				face * CFrame.Angles(0, 0, k * math.pi / 6) * CFrame.new(0, r * 0.8, -0.38),
				hands
			)
		end
		b.trim(
			"ClockHand",
			r * 0.13,
			r * 0.5,
			0.08,
			face * CFrame.Angles(0, 0, math.rad(60)) * CFrame.new(0, r * 0.25, -0.43),
			hands
		)
		b.trim(
			"ClockHand",
			r * 0.09,
			r * 0.74,
			0.08,
			face * CFrame.Angles(0, 0, math.rad(-60)) * CFrame.new(0, r * 0.37, -0.45),
			hands
		)
		b.ball("ClockHub", r * 0.1, face * CFrame.new(0, 0, -0.45), rim)
	end

	-- A hanging banner, the face at the middle of its rod: cloth with a pointed foot, a border and a round badge.
	function b.banner(face: CFrame, w: number, h: number, cloth: Color3, gold: Color3)
		b.trim("BannerRod", w + 0.5, 0.22, 0.22, face * CFrame.new(0, 0, -0.25), gold)
		b.trim("Banner", w, h, 0.1, face * CFrame.new(0, -h / 2, -0.35), cloth, Enum.Material.Fabric)
		local side = w / math.sqrt(2)
		b.trim(
			"BannerPoint",
			side,
			side,
			0.1,
			face * CFrame.new(0, -h, -0.35) * CFrame.Angles(0, 0, math.pi / 4),
			cloth,
			Enum.Material.Fabric
		)
		b.trim("BannerBand", w, 0.2, 0.12, face * CFrame.new(0, -0.35, -0.37), gold)
		b.disc("BannerBadge", w * 0.28, 0.1, face * CFrame.new(0, -h * 0.55, -0.39), gold)
	end

	-- A flag on a pole standing at `foot` (a point in the building's frame), flying toward +x.
	function b.flag(foot: Vector3, height: number, cloth: Color3, pole: Color3)
		b.rod("FlagPole", 0.12, foot, foot + Vector3.new(0, height, 0), pole)
		b.ball("FlagKnob", 0.22, b.at(foot.X, foot.Y + height + 0.15, foot.Z), pole)
		-- (smooth, not Fabric: Fabric's dark weave turns a flag navy-black against the sky)
		b.trim(
			"Flag",
			1.7,
			1,
			0.08,
			b.at(foot.X + 0.95, foot.Y + height - 0.6, foot.Z),
			cloth,
			Enum.Material.SmoothPlastic
		)
	end

	-- A wall lantern on a bracket, the face where the bracket meets the wall; `lit` gives it a real light (keep
	-- those few).
	function b.lantern(face: CFrame, glow: Color3, iron: Color3, lit: boolean?)
		b.trim("LampBracket", 0.15, 0.15, 0.8, face * CFrame.new(0, 0.6, -0.4), iron)
		b.trim("LampCap", 0.85, 0.2, 0.85, face * CFrame.new(0, 0.55, -0.8), iron)
		local lamp = b.trim("Lantern", 0.6, 0.8, 0.6, face * CFrame.new(0, 0.05, -0.8), glow, Enum.Material.Neon)
		if lit then
			local light = Instance.new("PointLight")
			light.Color = glow
			light.Range = 14
			light.Brightness = 0.45
			light.Parent = lamp
		end
	end

	-- A striped awning sloping out from a wall, the face at the middle of its top edge.
	function b.awning(face: CFrame, w: number, depth: number, c1: Color3, c2: Color3)
		local stripes = math.max(3, math.round(w / 1.2))
		local sw = w / stripes
		local tilt = CFrame.Angles(math.rad(-22), 0, 0)
		for i = 1, stripes do
			local c = if i % 2 == 1 then c1 else c2
			local x = -w / 2 + (i - 0.5) * sw
			b.trim(
				"Awning",
				sw,
				0.16,
				depth,
				face * CFrame.new(x, 0, 0) * tilt * CFrame.new(0, 0, -depth / 2),
				c,
				Enum.Material.Fabric
			)
			b.trim(
				"AwningEdge",
				sw,
				0.5,
				0.1,
				face * CFrame.new(x, 0, 0) * tilt * CFrame.new(0, -0.3, -depth),
				c,
				Enum.Material.Fabric
			)
		end
	end

	-- A round store silo standing at (x, z) from `y0`: a foot, a drum with hoops, and a cap ("cone", "dome" or
	-- "flat"; anything else leaves it open for the caller's own cap). With `goo` the drum is glass with glowing goo
	-- inside (slime tech).
	function b.silo(
		x: number,
		y0: number,
		z: number,
		r: number,
		h: number,
		drum: Color3,
		hoop: Color3,
		cap: string,
		capColour: Color3,
		goo: Color3?
	)
		b.cyl("SiloFoot", r + 0.4, 0.8, b.at(x, y0 + 0.4, z), hoop)
		if goo then
			local glass = b.cyl("SiloGlass", r, h, b.at(x, y0 + 0.8 + h / 2, z), drum, Enum.Material.Glass)
			glass.Transparency = 0.65
			-- (the body takes the game's light and reads round; only its surface glows: a whole drum of Neon was one
			-- flat green shape that drowned the hall)
			b.cyl("SiloGoo", r - 0.35, h * 0.72 - 0.3, b.at(x, y0 + 0.8 + h * 0.36 - 0.15, z), goo, nil, false)
			b.cyl("SiloGooTop", r - 0.35, 0.3, b.at(x, y0 + 0.8 + h * 0.72 - 0.15, z), goo, Enum.Material.Neon, false)
		else
			b.cyl("SiloDrum", r, h, b.at(x, y0 + 0.8 + h / 2, z), drum)
		end
		for _, t in { 0.04, 0.5, 0.96 } do
			b.cyl("SiloHoop", r + 0.14, 0.4, b.at(x, y0 + 0.8 + h * t, z), hoop, nil, false)
		end
		local top = b.at(x, y0 + 0.8 + h, z)
		if cap == "cone" then
			b.cyl("SiloEave", r + 0.6, 0.3, top * CFrame.new(0, 0.15, 0), capColour, nil, false)
			b.cone(top * CFrame.new(0, 0.3, 0), r + 0.5, r * 1.3, 5, capColour, hoop)
		elseif cap == "dome" then
			b.cyl("SiloEave", r + 0.3, 0.4, top * CFrame.new(0, 0.2, 0), hoop, nil, false)
			b.ball("SiloDome", r, top * CFrame.new(0, 0.3, 0), capColour)
			b.ball("Finial", r * 0.16, top * CFrame.new(0, r + 0.4, 0), hoop)
		elseif cap == "flat" then
			b.cyl("SiloLid", r + 0.3, 0.5, top * CFrame.new(0, 0.25, 0), capColour, nil, false)
		end
	end

	-- A statue of a slime: the game's own body (ClientKit.SlimeBody, in the living slimes' glossy skin, tinted
	-- `colour`) with the owner's own face pictures standing on its skin, as SlimeFace does for the living ones. `cf`
	-- at its foot, looking along -Z; `r` is half its width. Returns its height (the tip is thin: a crown or a hat
	-- sits at 0.8 of it).
	function b.slime(cf: CFrame, r: number, colour: Color3, material: Enum.Material?): number
		local kit = ReplicatedStorage:FindFirstChild("ClientKit")
		local source = if kit then kit:FindFirstChild("SlimeBody") else nil
		if not (kit and source and source:IsA("MeshPart")) then
			warn(Config.LogPrefix, "missing ClientKit/SlimeBody: a statue is left out")
			return r * 1.9
		end
		local s = 2 * r / source.Size.X -- studs for one body height
		-- (a skinned body is scaled as a model, bones and all, as SlimeLook does: its Size alone squashes it)
		local statue = Instance.new("Model")
		statue.Name = "SlimeStatue"
		local body = source:Clone()
		body.Name = "SlimeBody"
		body.PivotOffset = CFrame.new()
		body.CFrame = CFrame.new(0, Config.Slime.MeshCentre, 0)
		body.Anchored = true
		body.CanCollide = false
		body.CanTouch = false
		body.CanQuery = false
		body.CastShadow = false
		body.Color = colour
		body.Material = material or Enum.Material.Metal
		local looks = kit:FindFirstChild("Looks")
		-- (the living slimes' fine glossy skin, tinted: their Mirror look showed the dark horizon across a statue
		-- this big and hid its mouth)
		local fine = if looks and not material then looks:FindFirstChild("PlainFine") else nil
		if fine and fine:IsA("SurfaceAppearance") then
			local look = fine:Clone()
			look.Color = body.Color
			look.Parent = body
		end
		body.Parent = statue
		statue.WorldPivot = CFrame.new()
		statue:ScaleTo(s)
		statue:PivotTo(cf)
		statue.Parent = m
		for _, key in { "normal_eyeL", "normal_eyeR", "normal_mouth" } do
			local sp = (FaceArt.Sprites :: any)[key]
			local x, y, z = SlimeShape.frontPoint(sp.cx, sp.cy)
			local rad = SlimeShape.radius(y)
			local slope = (SlimeShape.radius(y + 0.02) - SlimeShape.radius(y - 0.02)) / 0.04
			local n = Vector3.new(x / rad, -slope, z / rad).Unit
			local p = cf * (Vector3.new(x, y, z) * s + n * (0.012 * s - 0.025))
			local plate = Instance.new("Part")
			plate.Name = "SlimeStatueFace"
			plate.Size = Vector3.new(sp.w * s, sp.h * s, 0.05)
			plate.CFrame = CFrame.lookAt(p, p + cf:VectorToWorldSpace(n), cf.UpVector)
			plate.Transparency = 1
			plate.Anchored = true
			plate.CanCollide = false
			plate.CanTouch = false
			plate.CanQuery = false
			plate.CastShadow = false
			local picture = Instance.new("Decal")
			picture.Face = Enum.NormalId.Front
			picture.Texture = "rbxassetid://" .. tostring(sp.id)
			picture.Parent = plate
			plate.Parent = m
		end
		return s * Config.Slime.MeshHeight
	end

	return b
end

-- How many times a landmark's house grows at `era` (Config.Village.HouseScale, one a era); without an era the
-- largest, the lot its fence and yard are laid round.
function Architecture.houseScale(name: string, era: number?): number
	local ks = Config.Village.HouseScale[name]
	return if era then ks[era] else math.max(table.unpack(ks))
end

-- The owner's second scale-up (2026-11-17, docs/VILLAGE_SCALE.md §6): a landmark's house is built at its drawn size
-- and then grown Architecture.houseScale(name, era) times round (pivotX, 0, pivotZ) of the area's frame. The house is
-- every new child of `m` (one not in `had`) that stands at or behind splitZ; what stands before it keeps its size.
-- The children go back into `m` afterwards: an area's model stays flat (pieces are found by name).
-- `back` then moves the grown house that many studs behind where it is drawn (the Boathouse, onto the grown pond's
-- back shore).
function Architecture.grow(
	m: Instance,
	had: { Instance },
	frame: CFrame,
	name: string,
	era: number,
	splitZ: number,
	pivotX: number,
	pivotZ: number,
	back: number?
)
	local k = Architecture.houseScale(name, era)
	if k == 1 and not back then
		return
	end
	local old = {}
	for _, c in had do
		old[c] = true
	end
	local house = Instance.new("Model")
	local moved = {}
	for _, c in m:GetChildren() do
		if not old[c] and c:IsA("PVInstance") and frame:PointToObjectSpace(c:GetPivot().Position).Z >= splitZ then
			c.Parent = house
			table.insert(moved, c)
		end
	end
	house.WorldPivot = frame * CFrame.new(pivotX, 0, pivotZ)
	house:ScaleTo(k)
	if back then
		house:PivotTo(frame * CFrame.new(pivotX, 0, pivotZ + back))
	end
	for _, c in moved do
		c.Parent = m
	end
	house:Destroy()
end

-- What `m` got since it had `count` children joins `had`, so Architecture.grow leaves it alone: a fence stands round
-- the grown house at its own size. (GetChildren keeps the order the children were parented in.)
function Architecture.keep(m: Instance, count: number, had: { Instance })
	local kids = m:GetChildren()
	for i = count + 1, #kids do
		table.insert(had, kids[i])
	end
end

-- A point of the drawn house (the area's frame) where Architecture.grow puts it at `era` (none: the largest era).
function Architecture.grown(
	name: string,
	pivotX: number,
	pivotZ: number,
	x: number,
	z: number,
	era: number?
): (number, number)
	local k = Architecture.houseScale(name, era)
	return pivotX + (x - pivotX) * k, pivotZ + (z - pivotZ) * k
end

-- The ground a grown house takes (x0, x1, z0, z1), from the box of the drawn one: the part at or behind splitZ grows,
-- the yard before it stays.
function Architecture.grownBox(
	name: string,
	splitZ: number,
	pivotX: number,
	pivotZ: number,
	x0: number,
	x1: number,
	z0: number,
	z1: number,
	era: number?
): (number, number, number, number)
	local gx0, gz0 = Architecture.grown(name, pivotX, pivotZ, x0, math.max(z0, splitZ), era)
	local gx1, gz1 = Architecture.grown(name, pivotX, pivotZ, x1, z1, era)
	return math.min(x0, gx0), math.max(x1, gx1), math.min(z0, gz0), gz1
end

return Architecture
