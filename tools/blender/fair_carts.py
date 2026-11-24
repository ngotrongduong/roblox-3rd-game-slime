# The fair's five market carts, FairCart1..5, rebuilt to match the OLD 3D MODELS the owner loves (2026-11-24: "you have its
# 3D model, look at it and match every detail exactly"): art/models/village_props/cart/cart_{barrow,awning,roofed,glass,royal}.glb
# (the Meshy carts PropCartBarrow .. PropCartRoyal), and his picture of them (art/models/fair/blender/carts_owner_reference.webp).
# Every number below is MEASURED on the old mesh (tools/blender/fair_carts_vs.py prints its bounds and renders it; the
# pixel reads of its front / side views are noted per cart) and scaled so the cart stands at the fair's height (the barrow
# 1.2 m, the others 2.3 m). Two things are NOT copied, on the owner's word: the old shafts (broken or skewed: here two
# straight parallel arms under the frame, a cross bar near the front, rounded ends, wood on eras 1-3, iron and gold on 4,
# gold on 5), and the old goods: here the vegetable kit of tools/blender/fair_veg.py (each kind its own detailed model at
# real size), heaped in each cart's own bin and over its rim (the owner, 2026-11-24: never loose on a flat board).
# Metres; the body's front at y = 0, the shafts out to +y (Roblox -Z); called from tools/blender/village_fair.py.
import math

import fair_veg as FV

PI, TAU = math.pi, 2 * math.pi


def setup(V):
	rgb = V.rgb
	# colours read off the old carts' textures (their renders in daylight)
	V.PAL.update({
		# (round 2: lighter and yellower; in the daylight render the first values read red-brown beside the old textures)
		"CWood": rgb(214, 148, 88), "CWoodDark": rgb(160, 104, 62), "CGold": rgb(250, 204, 84), "CTeal": rgb(64, 172, 160),
		"CTealLight": rgb(96, 196, 184), "CIron": rgb(72, 76, 86), "CSteel": rgb(160, 164, 170), "CTile": rgb(234, 116, 72),
		"CGlass": rgb(150, 222, 218), "CIvy": rgb(96, 182, 56), "CCream": rgb(244, 232, 206), "CBlue": rgb(40, 76, 180),
		"CRope": rgb(226, 196, 140), "CRed": rgb(222, 66, 64), "CPlaque": rgb(236, 226, 206), "CLamp": rgb(255, 214, 120),
	})
	V.G.COL.update(V.PAL)
	V.GOODS.update({"CIvy", "CLamp"})
	FV.setup(V)


# ---------------------------------------------------------------- chunky parts
def board(V, m, x0, x1, y0, y1, z0, z1, ch=0.02):
	V.G.cbox(m, ((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), (x1 - x0, y1 - y0, z1 - z0), min(ch, (x1 - x0) * 0.4, (y1 - y0) * 0.4, (z1 - z0) * 0.4))


def wheel(V, t, rim, spoke, hub, c, r, w=0.09, n=8, bolts=None, cap=None):
	# a chunky wheel, its axle along x: a thick rounded rim, a fat hub with a cap, n spokes, bolts round the rim
	G, M = V.G, V.M
	a, b, h = M(), M(), M()
	G.lathe(a, [(r - 0.085, -w * 0.42), (r - 0.025, -w / 2), (r, -w * 0.3), (r, w * 0.3), (r - 0.025, w / 2), (r - 0.085, w * 0.42)], 20, loop=True)
	G.lathe(h, [(0.0, -w * 1.0), (0.06, -w * 0.95), (0.085, -w * 0.6), (0.095, 0.0), (0.085, w * 0.6), (0.06, w * 0.95), (0.0, w * 1.0)], 10)
	for k in range(n):
		q = TAU * k / n
		G.bar(b, (0.07 * math.cos(q), 0.07 * math.sin(q), 0), ((r - 0.06) * math.cos(q), (r - 0.06) * math.sin(q), 0), 0.045, 0.04)
	f = lambda p: (c[0] + p[2], c[1] + p[0], c[2] + p[1])
	V.put(t[rim], a, f)
	V.put(t[spoke], b, f)
	V.put(t[hub], h, f)
	s = 1 if c[0] > 0 else -1
	if cap:
		G.stud(t[cap], (c[0] + s * w * 1.0, c[1], c[2]), (s, 0, 0), 0.05)
	if bolts:
		for k in range(n):
			q = TAU * (k + 0.5) / n
			G.stud(t[bolts], (c[0] + s * w * 0.5, c[1] + (r - 0.045) * math.cos(q), c[2] + (r - 0.045) * math.sin(q)), (s, 0, 0), 0.018)


def rivet(V, t, col, p, axis, r=0.022):
	V.G.stud(t[col], p, axis, r)


def shafts(V, t, col, tip, z_root, reach, gap=0.36, th=0.065):
	# the owner's shafts: two straight parallel arms from under the frame (y -0.35) out to `reach`, sloping gently down,
	# a cross bar near the front, rounded ends of `tip`
	for sx in (-1, 1):
		x = sx * gap / 2
		a, b = (x, -0.35, z_root), (x, reach, z_root - 0.12)
		V.G.bar(t[col], a, b, th, th)
		V.ell(t[tip], (x, reach + 0.01, z_root - 0.12), th * 0.75, th * 0.75, th * 0.75, 8, 4)
	yb = reach - 0.12
	zb = z_root - 0.12 * (yb + 0.35) / (reach + 0.35)
	board(V, t[col], -gap / 2, gap / 2, yb - th / 2, yb + th / 2, zb - th / 2, zb + th / 2, 0.015)


def frame_box(V, t, L, W, z0, z1, frame, panel, rows=2, posts=0.09):
	# the cart's box as the old ones: a frame of thick rails and corner posts, panels of boards set back inside it
	h = (z1 - z0) / rows
	for k in range(rows):
		za, zb = z0 + k * h + 0.01, z0 + (k + 1) * h - 0.01
		for sx in (-1, 1):
			board(V, t[panel], sx * W / 2 - 0.025, sx * W / 2 + 0.01 * sx + 0.015, -L + 0.05, -0.05, za, zb, 0.012)
		for y in (-0.03, -L + 0.03):
			board(V, t[panel], -W / 2 + 0.05, W / 2 - 0.05, y - 0.025, y + 0.025, za, zb, 0.012)
	board(V, t[panel], -W / 2, W / 2, -L, 0, z0 - 0.04, z0 + 0.02, 0.012)
	for z in (z0, z1):  # (the rails: proud of the panels, at the foot and the top)
		for sx in (-1, 1):
			board(V, t[frame], sx * W / 2 - 0.04, sx * W / 2 + 0.04, -L - 0.03, 0.03, z - 0.04, z + 0.04, 0.02)
		for y in (0.0, -L):
			board(V, t[frame], -W / 2 - 0.03, W / 2 + 0.03, y - 0.04, y + 0.04, z - 0.04, z + 0.04, 0.02)
	for sx in (-1, 1):
		for y in (0.0, -L):
			board(V, t[frame], sx * W / 2 - posts / 2, sx * W / 2 + posts / 2, y - posts / 2, y + posts / 2, z0 - 0.07, z1 + 0.05, 0.025)


def axle(V, t, col, W, wy, wr, wx):
	board(V, t[col], -wx, wx, wy - 0.04, wy + 0.04, wr - 0.04, wr + 0.04, 0.015)


def goods(V, t, L, W, z1, H, items, seed, inset=0.05, depth=0.12):
	# the load in the cart's bin: a leafy mound from `depth` below the rim (its edge hidden inside the walls) up H, the goods
	# heaped on it and over the rim
	FV.load(V, t, (-W / 2 + inset, W / 2 - inset, -L + inset, -inset, z1 - depth), H, items, seed)


# ---------------------------------------------------------------- the carts (measured on the old GLBs; scale = fair height / GLB height)
def barrow(V, t):
	# cart_barrow.glb: 0.958 x 0.566 x 0.714 GLB units, x 1.68 = 1.61 m long (shafts in), 0.95 wide, 1.2 high. Front view
	# (0.0042 m a px): a box tray 1.05 long from 0.44 to 0.92 m, three boards a side, its sides leaning out toward the top,
	# corner posts with grey bolts at their feet and heads; one big wheel each side, 0.67 m across with ten spokes and a grey
	# hub, under the tray's back half; carrots, leafy greens, cabbages and green peppers heaped over the rim
	L, W, z0, z1 = 1.05, 0.62, 0.44, 0.9
	FL = 0.18  # (the tray's flare: its top 18 % wider than its floor, 8 % longer)
	tmp = V.T()
	frame_box(V, tmp, L, W, z0, z1, "CWood", "CWood", 3, 0.08)
	for sx in (-1, 1):
		for y in (0.0, -L):
			for z in (z0 + 0.03, z1 - 0.03):
				rivet(V, tmp, "CSteel", (sx * (W / 2 + 0.045), y, z), (sx, 0, 0), 0.022)
				rivet(V, tmp, "CSteel", (sx * W / 2, y + (0.045 if y == 0 else -0.045), z), (0, 1 if y == 0 else -1, 0), 0.022)

	def flare(p):
		k = max(0.0, min(1.1, (p[2] - z0) / (z1 - z0)))
		return (p[0] * (1 + FL * k), -L / 2 + (p[1] + L / 2) * (1 + 0.08 * k), p[2])

	for col, m in tmp.items():
		V.put(t[col], m, flare)
	wr, wy = 0.335, -0.5
	axle(V, t, "CWoodDark", W / 2 + 0.07, wy, wr, W / 2 + 0.1)
	for sx in (-1, 1):
		wheel(V, t, "CWood", "CWood", "CWood", (sx * (W / 2 + 0.12), wy, wr), wr, 0.08, 10, None, "CSteel")
		post = (sx * (W / 2 - 0.06), wy - 0.05)
		board(V, t["CWoodDark"], post[0] - 0.035, post[0] + 0.035, wy - 0.06, wy + 0.06, wr, z0 - 0.02, 0.012)
	shafts(V, t, "CWood", "CWood", z0 - 0.02, 0.62, 0.42, 0.06)
	# (zones: kind, across u0..u1, front w0 .. back w1, full pieces on top)
	goods(V, t, L * 1.06, W * (1 + FL * 0.9), z1, 0.1, [
		("cabbage", -1, 0, 0, 0.5, 2), ("carrot", 0, 1, 0, 0.5, 2), ("pepper_green", -1, 0, 0.5, 1, 2), ("lettuce", 0, 1, 0.5, 1, 1)],
		11, 0.06, 0.08)


def awning(V, t):
	# cart_awning.glb: 0.836 x 0.561 x 0.953, x 2.41. Front view (0.0064 m a px): the body 1.5 long from 0.64 to 1.11 m, a
	# wood frame round teal panels with a cream label ribbon; four posts at 0.1 and 1.4 from the front with a diagonal brace
	# each side; a gabled red and cream awning along the cart, eaves 1.68, ridge 2.3, 1.53 long, 1.08 wide, five stripes
	# and five scallops a side, a wood ridge beam; one wheel each side 0.76 m across, eight spokes, a grey hub, 0.89 back
	L, W, z0, z1 = 1.5, 0.86, 0.64, 1.11
	frame_box(V, t, L, W, z0, z1, "CWood", "CTeal", 2, 0.09)
	for sx in (-1, 1):
		x = sx * (W / 2 + 0.03)
		# the cream label ribbon with forked ends on the teal panel
		G = V.G
		ya, yb, zc = -L * 0.7, -L * 0.3, (z0 + z1) / 2
		pts = [(ya, zc - 0.05), (yb, zc - 0.05), (yb + 0.05, zc - 0.08), (yb + 0.03, zc), (yb + 0.05, zc + 0.08), (yb, zc + 0.05),
			(ya, zc + 0.05), (ya - 0.05, zc + 0.08), (ya - 0.03, zc), (ya - 0.05, zc - 0.08)]
		G.prism(t["CPlaque"], pts, 0, 0.025)
		m = t["CPlaque"]
		for i in range(len(m.v) - 2 * len(pts), len(m.v)):
			p = m.v[i]
			m.v[i] = (x + sx * p[1], p[0], p[2])
		for y in (0.0, -L):
			for z in (z0 + 0.0, z1):
				rivet(V, t, "CSteel", (x + sx * 0.02, y + (-0.05 if y == 0 else 0.05), z), (sx, 0, 0), 0.02)
	wr, wy = 0.38, -0.89
	axle(V, t, "CWoodDark", W / 2, wy, wr, W / 2 + 0.08)
	for sx in (-1, 1):
		wheel(V, t, "CWood", "CWood", "CWood", (sx * (W / 2 + 0.1), wy, wr), wr, 0.09, 8, None, "CSteel")
	shafts(V, t, "CWood", "CWood", z0 - 0.06, 0.62, 0.4, 0.065)
	ze, zr, hw = 1.68, 2.3, 0.56
	for sx in (-1, 1):
		for y in (-0.1, -1.4):
			board(V, t["CWood"], sx * 0.4 - 0.045, sx * 0.4 + 0.045, y - 0.045, y + 0.045, z1, ze + 0.06, 0.02)
		board(V, t["CWood"], sx * 0.4 - 0.04, sx * 0.4 + 0.04, -1.45, -0.05, ze - 0.06, ze + 0.02, 0.015)
	for y in (-0.1, -1.4):
		board(V, t["CWood"], -0.44, 0.44, y - 0.04, y + 0.04, ze - 0.06, ze + 0.02, 0.015)
		V.G.bar(t["CWood"], (-0.36, y, z1 + 0.08), (0.36, y, ze - 0.08), 0.045, 0.045)  # (the old cart's diagonal brace, on its ends)
		V.G.bar(t["CWood"], (0, y, zr - 0.04), (0, y, ze), 0.06, 0.06)  # (the king post under the ridge)
	# the awning: five stripes along a slope, red cream red cream red, a scallop under each on the eave
	y0, y1 = 0.02, -1.51
	cols = ["CRed", "CCream"]
	for s in (-1, 1):
		n = 5
		for k in range(n):
			ya = y0 + (y1 - y0) * k / n
			yb = y0 + (y1 - y0) * (k + 1) / n
			yc = (ya + yb) / 2
			V.G.bar(t[cols[k % 2]], (0, yc, zr), (s * hw, yc, ze), abs(yb - ya) + 0.002, 0.05)
		tmp = V.T()
		V.scallops(tmp, cols, y1, y0, 0, 0, 5, 0.16, 0.045)
		for c, m in tmp.items():
			V.put(t[c], m, lambda p, s=s: (s * (hw + 0.01), p[0], ze + 0.03 + p[2]))
	board(V, t["CWood"], -0.06, 0.06, y1 - 0.06, y0 + 0.06, zr - 0.02, zr + 0.06, 0.02)
	# the old awning cart's load, read off its views: a pumpkin at the front, a cabbage beside it, tomatoes and leafy greens
	# at the back, more greens and peppers tucked in
	goods(V, t, L, W, z1, 0.18, [
		("pumpkin", -1, 0, 0, 0.4, 1), ("cabbage", 0, 1, 0, 0.4, 1), ("tomato", -1, 0.2, 0.4, 0.7, 4), ("pepper_red", 0.2, 1, 0.4, 0.7, 2),
		("lettuce", -1, 1, 0.7, 1, 2)], 22)


def roofed(V, t):
	# cart_roofed.glb: 0.872 x 0.592 x 0.954, x 2.41. Front view (0.0065 m a px): the body 1.46 long from 0.59 to 1.14 m,
	# wood boards, grey iron corner blocks, a gold-framed panel with a cream lotus; thick gold posts at 0.07 and 1.34 from
	# the front with arched brackets under the beams; a gabled roof of light orange-red clay tiles, eaves 1.75, ridge 2.27,
	# 1.6 long, five tiles along and two rows a slope, gold barge boards and finial knobs; a lantern on the front post; a
	# box of daisies by the front; one gold wheel each side 0.81 m across with a fat gold hub, 0.83 back
	G = V.G
	L, W, z0, z1 = 1.46, 0.86, 0.59, 1.14
	frame_box(V, t, L, W, z0, z1, "CGold", "CWood", 3, 0.09)
	for sx in (-1, 1):
		for y in (0.0, -L):  # (the grey iron corner blocks, riveted)
			board(V, t["CIron"], sx * W / 2 - 0.06, sx * W / 2 + 0.06, y - 0.06, y + 0.06, z0 + 0.06, z1 - 0.06, 0.02)
			for z in (z0 + 0.13, z1 - 0.13):
				rivet(V, t, "CSteel", (sx * (W / 2 + 0.06), y, z), (sx, 0, 0), 0.018)
		x = sx * (W / 2 + 0.03)
		board(V, t["CGold"], x - 0.02, x + 0.02, -L * 0.65, -L * 0.35, z0 + 0.1, z1 - 0.12, 0.012)
		board(V, t["CWood"], x - 0.012 + sx * 0.015, x + 0.012 + sx * 0.015, -L * 0.62, -L * 0.38, z0 + 0.13, z1 - 0.15, 0.01)
		xe, zc = x + sx * 0.035, (z0 + z1) / 2 - 0.01
		for dy, ang in ((0.0, 0.0), (-0.045, 0.7), (0.045, -0.7), (-0.075, 1.2), (0.075, -1.2)):
			c = (xe, -L / 2 + dy * 0.9, zc + 0.02 - abs(dy) * 0.3)
			V.ell(t["CCream"], c, 0.012, 0.022, 0.05 if dy == 0 else 0.04, 6, 3)
	wr, wy = 0.405, -0.83
	axle(V, t, "CWoodDark", W / 2, wy, wr, W / 2 + 0.08)
	for sx in (-1, 1):
		wheel(V, t, "CGold", "CGold", "CGold", (sx * (W / 2 + 0.11), wy, wr), wr, 0.1, 8, None, "CGold")
	shafts(V, t, "CGold", "CGold", z0 - 0.06, 0.68, 0.4, 0.07)
	ze, zr, hw = 1.75, 2.27, 0.58
	for sx in (-1, 1):
		for y, sy in ((-0.07, -1), (-1.34, 1)):
			board(V, t["CGold"], sx * 0.39 - 0.055, sx * 0.39 + 0.055, y - 0.055, y + 0.055, z1, ze + 0.05, 0.025)
			# the arched bracket under the long beam
			pts = [(sx * 0.39, y + (-sy) * (0.05 + 0.25 * (1 - math.cos(PI / 2 * k / 5))), ze - 0.3 * math.sin(PI / 2 * (1 - k / 5)) - 0.03) for k in range(6)]
			for p, q in zip(pts, pts[1:]):
				G.bar(t["CGold"], p, q, 0.05, 0.05)
		board(V, t["CGold"], sx * 0.39 - 0.05, sx * 0.39 + 0.05, -1.42, 0.01, ze - 0.05, ze + 0.04, 0.02)
	for y in (-0.07, -1.34):
		board(V, t["CGold"], -0.45, 0.45, y - 0.05, y + 0.05, ze - 0.05, ze + 0.04, 0.02)
		pts = [(0.39 - 0.78 * k / 6, y, ze - 0.06 - 0.1 * math.sin(PI * k / 6)) for k in range(7)]
		for p, q in zip(pts, pts[1:]):
			G.bar(t["CGold"], p, q, 0.04, 0.04)
	# the roof: two rows of five fat rounded tiles a slope, gold barge boards and knobs
	y0, y1 = 0.07, -1.53
	for s in (-1, 1):
		for row in range(2):
			f0, f1 = row * 0.48, row * 0.48 + 0.58
			for k in range(5):
				yc = y0 + (y1 - y0) * (k + 0.5) / 5
				w = abs(y1 - y0) / 5 - 0.02
				a = (s * hw * f0, yc, zr + (ze - zr) * f0 + 0.04 * (1 - row))
				b = (s * hw * min(f1, 1.04), yc, zr + (ze - zr) * min(f1, 1.04) + 0.04 * (1 - row))
				G.bar(t["CTile"], a, b, w, 0.06)
				V.ell(t["CTile"], (b[0], yc, b[2] - 0.005), 0.035, w / 2, 0.04, 6, 2)
		for y in (y0 + 0.03, y1 - 0.03):
			G.bar(t["CGold"], (0, y, zr + 0.06), (s * (hw + 0.04), y, ze - 0.02), 0.07, 0.1)
	board(V, t["CGold"], -0.05, 0.05, y1 - 0.06, y0 + 0.06, zr + 0.02, zr + 0.1, 0.02)
	for y in (y0 + 0.05, y1 - 0.05):
		V.ell(t["CGold"], (0, y, zr + 0.14), 0.06, 0.06, 0.07, 8, 4)
	# the lantern on the front post, the near side
	G.bar(t["CIron"], (-0.44, -0.07, 1.62), (-0.6, -0.07, 1.62), 0.025, 0.025)
	V.lantern(t, (-0.6, -0.07, 1.26), 1.3, "CIron")
	# the daisy box on the front
	board(V, t["CWood"], -0.3, 0.3, 0.02, 0.16, z1 - 0.14, z1 - 0.04, 0.012)
	for k in range(5):
		FV.put(V, t, "daisy", (-0.24 + k * 0.12, 0.09, z1 - 0.02 + 0.02 * (k % 2)), k, 1.4)
	V.ell(t["VLeaf"], (0, 0.09, z1 - 0.05), 0.29, 0.07, 0.05, 10, 3)
	# the old roofed cart's load: tomatoes at the front, cabbages in the middle, a pumpkin at the back
	goods(V, t, L, W, z1, 0.18, [
		("tomato", -1, 0.3, 0, 0.35, 5), ("pepper_green", 0.3, 1, 0, 0.35, 2), ("cabbage", -1, 1, 0.35, 0.65, 2),
		("pumpkin", -1, 0.2, 0.65, 1, 1), ("lettuce", 0.2, 1, 0.65, 1, 1)], 33)


def crest(V, t, y, sy, cz):
	# the gold half-wheel crest on an end hoop, facing out (sy = +1 the front, -1 the back)
	G = V.G
	G.arch_band(t["CGold"], 0, cz, 0.16, 0.22, y + sy * 0.04, y + sy * 0.08, 0.0, PI, 8) if sy > 0 else \
		G.arch_band(t["CGold"], 0, cz, 0.16, 0.22, y - 0.08, y - 0.04, 0.0, PI, 8)
	for k in range(5):
		a = PI * k / 4
		G.bar(t["CGold"], (0.03 * math.cos(a), y + sy * 0.06, cz + 0.03 * math.sin(a)), (0.17 * math.cos(a), y + sy * 0.06, cz + 0.17 * math.sin(a)), 0.03, 0.03)
	board(V, t["CGold"], -0.25, 0.25, min(y + sy * 0.04, y + sy * 0.08), max(y + sy * 0.04, y + sy * 0.08), cz - 0.03, cz, 0.008)
	V.ell(t["CGold"], (0, y + sy * 0.07, cz), 0.05, 0.03, 0.05, 8, 3)


def glass(V, t):
	# cart_glass.glb: 0.649 x 0.932 x 0.955 (its long axis is GLB y), x 2.41. Side view (0.0068 m a px): the body 1.49 long
	# from 0.5 to 0.98 m, light teal panels with an X lattice in a dark iron frame with gold rivets, a wooden top rail; iron
	# corner posts to 1.62; a glass barrel vault along the cart from 1.62 to 2.16 on iron hoops (the ends and two between)
	# and a rail each side; open sides; the back end glazed below the vault, three by three light panes, under an arched
	# iron frame; the gold half-wheel crest on both ends; ivy of big leaves over the back end, down its posts, along the
	# vault; a lantern on the front post; one wheel each side 0.74 m across, iron rim, wood-brown spokes, gold hub, 0.95 back
	G = V.G
	L, W, z0, z1 = 1.49, 0.96, 0.5, 0.98
	frame_box(V, t, L, W, z0, z1, "CIron", "CTealLight", 1, 0.09)
	for sx in (-1, 1):
		x = sx * (W / 2 + 0.03)
		board(V, t["CWood"], sx * W / 2 - 0.05, sx * W / 2 + 0.05, -L - 0.02, 0.02, z1 + 0.03, z1 + 0.07, 0.015)
		for ya, yb in ((-0.05, -L / 2), (-L / 2, -L + 0.05)):
			G.bar(t["CIron"], (x, ya, z0 + 0.04), (x, yb, z1 - 0.04), 0.035, 0.03)
			G.bar(t["CIron"], (x, ya, z1 - 0.04), (x, yb, z0 + 0.04), 0.035, 0.03)
		for y in (-0.0, -L / 2, -L):
			for z in (z0, z1):
				rivet(V, t, "CGold", (x + sx * 0.015, y, z), (sx, 0, 0), 0.02)
	for y in (0.0, -L):
		board(V, t["CWood"], -W / 2 - 0.05, W / 2 + 0.05, y - 0.05, y + 0.05, z1 + 0.03, z1 + 0.07, 0.015)
	wr, wy = 0.37, -0.95
	axle(V, t, "CIron", W / 2, wy, wr, W / 2 + 0.08)
	for sx in (-1, 1):
		wheel(V, t, "CIron", "CWoodDark", "CGold", (sx * (W / 2 + 0.11), wy, wr), wr, 0.1, 8, "CGold", "CGold")
	shafts(V, t, "CIron", "CGold", z0 - 0.06, 0.62, 0.42, 0.065)
	zs, zt = 1.62, 2.16
	R = W / 2 + 0.02
	kz = (zt - zs) / R
	for sx in (-1, 1):
		for y in (-0.04, -L + 0.04):
			board(V, t["CIron"], sx * R - 0.045, sx * R + 0.045, y - 0.045, y + 0.045, z1, zs + 0.03, 0.015)
			for z in (z1 + 0.15, zs - 0.08):
				rivet(V, t, "CGold", (sx * (R + 0.045), y, z), (sx, 0, 0), 0.018)
		board(V, t["CWood"], sx * R - 0.04, sx * R + 0.04, -L, 0.0, zs - 0.03, zs + 0.04, 0.015)
	tmp = V.M()
	V.vault(tmp, -L + 0.02, -0.02, 0.0, zs, R - 0.01, 0.0, PI, 12, kz, 0.025)
	V.put(t["CGlass"], tmp, lambda p: (p[1], p[0], p[2]))
	arc = [(R * math.cos(PI * k / 8), zs + kz * R * math.sin(PI * k / 8)) for k in range(9)]
	for y in (0.0, -L * 0.36, -L * 0.68, -L):
		for (xa, za), (xb, zb) in zip(arc, arc[1:]):
			G.bar(t["CIron"], (xa, y, za), (xb, y, zb), 0.06 if y in (0.0, -L) else 0.045, 0.07)
	for sx in (-1, 1):
		G.bar(t["CIron"], (sx * R * 0.7, -L, zs + kz * R * 0.72), (sx * R * 0.7, 0, zs + kz * R * 0.72), 0.035, 0.035)
	# the back end: three by three light panes in an iron grid, a gold-riveted arch over it
	yb = -L - 0.005
	board(V, t["CGlass"], -R + 0.05, R - 0.05, yb - 0.012, yb + 0.012, z1 + 0.07, zs, 0.004)
	G.prism(t["CGlass"], [(xa, za) for xa, za in arc], yb - 0.012, yb + 0.012)
	for u in (-R + 0.05, -R / 3 + 0.02, R / 3 - 0.02, R - 0.05):  # (plain boxes: the grid's joints need no chamfer)
		G.box(t["CIron"], (u, yb - 0.02, (z1 + 0.07 + zs) / 2), (0.05, 0.04, zs - z1 - 0.07))
	for z in (z1 + 0.09, z1 + 0.27, z1 + 0.45, zs - 0.02):
		G.box(t["CIron"], (0, yb - 0.02, z), (2 * R - 0.1, 0.04, 0.04))
	crest(V, t, yb, -1, zs + 0.05)
	crest(V, t, 0.03, 1, zs + 0.05)
	# ivy: big heart leaves over the back end's arch, down its posts, along the vault's top (cheap flat leaves, three a spot)
	import random
	rnd = random.Random(7)
	path = [(R * 1.05 * math.cos(PI * k / 10), -L + 0.05, zs + kz * R * 1.05 * math.sin(PI * k / 10)) for k in range(11)]
	path += [(R + 0.05, -L + 0.05, zs - 0.1 * k) for k in range(1, 7)] + [(-R - 0.05, -L + 0.05, zs - 0.11 * k) for k in range(1, 6)]
	path += [(0.15 * math.sin(k), -L + 0.15 * k, zt + 0.03) for k in range(1, 6)]
	for p in path:
		for j in range(3):
			a = rnd.uniform(0, TAU)
			c = (p[0] + 0.06 * math.cos(a), p[1] + 0.06 * math.sin(a), p[2] + rnd.uniform(-0.04, 0.04))
			V.ell(t["CIvy"], c, 0.13, 0.11, 0.03, 6, 2)
	for a, b in zip(path[:10], path[1:11]):
		G.bar(t["VStem"], a, b, 0.015, 0.015)
	G.bar(t["CIron"], (-R, -0.04, 1.45), (-R - 0.16, -0.04, 1.45), 0.025, 0.025)
	V.lantern(t, (-R - 0.16, -0.04, 1.08), 1.3, "CIron")
	goods(V, t, L, W, z1, 0.18, [
		("pumpkin", -1, 0, 0, 0.4, 1), ("tomato", 0, 1, 0, 0.4, 2), ("cabbage", -1, 1, 0.4, 0.7, 2), ("carrot", -1, 0, 0.7, 1, 2),
		("lettuce", 0, 1, 0.7, 1, 1)], 44)


def urn(V, t, col, c, s=1.0):
	# a gold urn finial with a spike
	x, y, z = c
	V.G.lat(t[col], [(0.0, z), (0.05 * s, z), (0.04 * s, z + 0.03 * s), (0.06 * s, z + 0.08 * s), (0.035 * s, z + 0.13 * s),
		(0.045 * s, z + 0.15 * s), (0.0, z + 0.27 * s)], 8, x, y)


def crown(V, t, col, c, s=1.0):
	x, y, z = c
	V.G.lat(t[col], [(0.0, z), (0.07 * s, z), (0.08 * s, z + 0.06 * s), (0.0, z + 0.06 * s)], 10, x, y)
	for k in range(6):
		a = TAU * k / 6
		px, py = x + 0.068 * s * math.cos(a), y + 0.068 * s * math.sin(a)
		V.G.bar(t[col], (px, py, z + 0.05 * s), (px, py, z + 0.12 * s), 0.028 * s, 0.028 * s)
		V.ell(t[col], (px, py, z + 0.13 * s), 0.02 * s, 0.02 * s, 0.02 * s, 4, 2)
	V.G.lat(t[col], [(0.04 * s, z + 0.06 * s), (0.05 * s, z + 0.1 * s), (0.0, z + 0.2 * s)], 8, x, y)


def royal(V, t):
	# cart_royal.glb: 0.794 x 0.565 x 0.952, x 2.42. Front view (0.0062 m a px): the body 1.25 long from 0.28 to 0.75 m,
	# cream panels in gold trim, a big carved gold crown in a laurel on the side; an open cream bin with a gold top rail on
	# the body holding the goods; four cream pillars with gold bands to 1.31; a cream frieze to 1.65 with gold crowns, a
	# blue scalloped valance edged in gold under it; a blue dome with gold stripes from 1.62 to 1.93 and a gold crown to
	# 2.21; gold spike finials on the four corners to 1.9; a blue pennant with a gold crown hanging at the back; one blue
	# wheel each side 0.66 m across, gold spokes, rim and hub, 0.84 back
	G = V.G
	L, W, z0, z1 = 1.25, 0.8, 0.32, 0.75
	frame_box(V, t, L, W, z0, z1, "CGold", "CCream", 1, 0.09)
	# the bin on the body: cream walls 0.22 m high inside the corner posts, a gold rail round their top
	zb = z1 + 0.22
	for sx in (-1, 1):
		board(V, t["CCream"], sx * (W / 2 - 0.06) - 0.025, sx * (W / 2 - 0.06) + 0.025, -L + 0.06, -0.06, z1, zb, 0.01)
		board(V, t["CGold"], sx * (W / 2 - 0.06) - 0.04, sx * (W / 2 - 0.06) + 0.04, -L + 0.04, -0.04, zb - 0.01, zb + 0.03, 0.012)
	for y in (-0.06, -L + 0.06):
		board(V, t["CCream"], -W / 2 + 0.06, W / 2 - 0.06, y - 0.025, y + 0.025, z1, zb, 0.01)
		board(V, t["CGold"], -W / 2 + 0.04, W / 2 - 0.04, y - 0.04, y + 0.04, zb - 0.01, zb + 0.03, 0.012)
	for sx in (-1, 1):
		x = sx * (W / 2 + 0.03)
		zc = (z0 + z1) / 2
		# the carved crown in a laurel: a gold frame, the crown, two big laurel sprays of seven leaves
		xe = x + sx * 0.02
		for yy in (-L / 2 - 0.3, -L / 2 + 0.3):
			G.box(t["CGold"], (xe, yy, (z0 + z1) / 2), (0.024, 0.03, z1 - z0 - 0.1))
		for zz in (z0 + 0.05, z1 - 0.05):
			G.box(t["CGold"], (xe, -L / 2, zz), (0.024, 0.63, 0.03))
		tmp = V.T()
		crown(V, tmp, "CGold", (0, 0, 0), 1.0)
		V.put(t["CGold"], tmp["CGold"], lambda p, xe=xe, zc=zc, sx=sx: (xe + sx * 0.01 + p[1] * 0.35, -L / 2 + p[0], zc - 0.06 + p[2]))
		for side in (-1, 1):
			for k in range(7):
				a = PI * (0.95 - 0.11 * k)
				c = (xe, -L / 2 + side * 0.16 * math.cos(a) * -1, zc + 0.02 + 0.13 * math.sin(a) - 0.1)
				V.ell(t["CGold"], c, 0.012, 0.045, 0.02, 6, 2)
	wr, wy = 0.33, -0.84
	axle(V, t, "CGold", W / 2, wy, wr, W / 2 + 0.08)
	for sx in (-1, 1):
		c = (sx * (W / 2 + 0.1), wy, wr)
		wheel(V, t, "CBlue", "CGold", "CGold", c, wr, 0.09, 8, None, "CGold")
		tmp = V.M()
		G.lathe(tmp, [(wr - 0.09, -0.05), (wr - 0.075, -0.05), (wr - 0.075, 0.05), (wr - 0.09, 0.05)], 12, loop=True)
		V.put(t["CGold"], tmp, lambda p, c=c: (c[0] + p[2], c[1] + p[0], c[2] + p[1]))
	shafts(V, t, "CGold", "CGold", z0 + 0.02, 0.6, 0.36, 0.06)
	# pillars, frieze, valance
	zp, zf = 1.42, 1.6  # (round 2: the old frieze is a thin band, the dome the big part)
	for sx in (-1, 1):
		for y in (-0.06, -L + 0.06):
			x = sx * (W / 2 - 0.04)
			G.lat(t["CGold"], [(0.075, zb + 0.03), (0.075, zb + 0.08), (0.06, zb + 0.1)], 8, x, y, cap_bottom=True)
			G.lat(t["CCream"], [(0.06, zb + 0.1), (0.055, zp - 0.04)], 8, x, y)
			G.lat(t["CGold"], [(0.06, zp - 0.12), (0.065, zp - 0.1), (0.06, zp - 0.08)], 8, x, y)
			G.lat(t["CGold"], [(0.06, zp - 0.04), (0.08, zp)], 8, x, y, cap_top=True)
			G.lat(t["CCream"], [(0.07, z1), (0.07, zb + 0.03)], 8, x, y)
	for sx in (-1, 1):
		board(V, t["CCream"], sx * (W / 2 - 0.04) - 0.05, sx * (W / 2 - 0.04) + 0.05, -L - 0.02, 0.02, zp, zf, 0.02)
		board(V, t["CGold"], sx * (W / 2 + 0.01) - 0.015, sx * (W / 2 + 0.01) + 0.015, -L - 0.02, 0.02, zf - 0.04, zf, 0.008)
		board(V, t["CGold"], sx * (W / 2 + 0.01) - 0.015, sx * (W / 2 + 0.01) + 0.015, -L - 0.02, 0.02, zp, zp + 0.03, 0.008)
		V.side_scallops(t, ["CBlue"], sx * (W / 2 + 0.02), -L - 0.02, 0.02, zp + 0.005, zp + 0.005, 5, 0.12, 0.03)
	for y in (0.02, -L - 0.02):
		board(V, t["CCream"], -W / 2 - 0.01, W / 2 + 0.01, y - 0.05, y + 0.05, zp, zf, 0.02)
		board(V, t["CGold"], -W / 2 - 0.01, W / 2 + 0.01, y - 0.06, y + 0.06, zf - 0.04, zf, 0.008)
		V.scallops(t, ["CBlue"], -W / 2, W / 2, y + (0.012 if y > 0 else -0.012), zp + 0.005, 3, 0.12, 0.03)
		crown(V, t, "CGold", (0, y + (0.05 if y > 0 else -0.05), (zp + zf) / 2 - 0.05), 0.6)
	# the dome: eight blue gores and eight gold stripes, an onion bulge, the crown on top
	ax, ay, hz = W / 2 + 0.04, L / 2 + 0.0, 0.46
	prof = [(1.0, 0.0), (1.06, 0.18), (1.02, 0.38), (0.85, 0.6), (0.55, 0.82), (0.2, 0.97), (0.0, 1.0)]
	tmp = V.M()
	G.lathe(tmp, prof, 16, cap_bottom=True)
	V.put(t["CBlue"], tmp, lambda p: (p[0] * ax, -L / 2 + p[1] * ay, zf + p[2] * hz))
	for k in range(8):
		a = TAU * k / 8
		pts = [(1.015 * r * ax * math.cos(a), -L / 2 + 1.015 * r * ay * math.sin(a), zf + z * hz) for r, z in prof[:-1:2] + prof[-2:-1]]
		for p, q in zip(pts, pts[1:]):
			G.bar(t["CGold"], p, q, 0.055, 0.025)
	crown(V, t, "CGold", (0, -L / 2, zf + hz - 0.02), 1.05)
	for sx in (-1, 1):
		for y in (0.0, -L):
			urn(V, t, "CGold", (sx * (W / 2 - 0.02), y, zf), 1.0)
	# the pennant at the back
	G.prism(t["CBlue"], [(-0.1, zf - 0.02), (0.1, zf - 0.02), (0.1, zp - 0.12), (0.0, zp - 0.06), (-0.1, zp - 0.12)], -L - 0.08, -L - 0.065)
	crown(V, t, "CGold", (0, -L - 0.09, zp + 0.08), 0.35)
	# the old royal cart's load, in its bin and over the rim: apples and tomatoes, peppers, a pumpkin, cabbages, greens
	goods(V, t, L, W, zb, 0.16, [
		("apple", -1, 0, 0, 0.4, 3), ("pepper_green", 0, 1, 0, 0.4, 2), ("pepper_red", -1, 0, 0.4, 0.7, 2), ("tomato", 0, 1, 0.4, 0.7, 3),
		("cabbage", -1, 0, 0.7, 1, 1), ("pumpkin", 0, 1, 0.7, 1, 1)], 55, 0.1, 0.2)


def cart(V, era):
	setup(V)
	t = V.T()
	(barrow, awning, roofed, glass, royal)[era - 1](V, t)
	return t


def veg_kit_pieces(V):
	# the kit laid out in a row with a 10 cm bar before each, for veg_kit.png
	setup(V)
	return FV.kit_row(V)
