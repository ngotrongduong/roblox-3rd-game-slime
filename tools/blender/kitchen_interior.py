# The Kitchen's interior furniture, one of each an era (the owner, 2026-11-24: "Thiết kế lại nội thất nhà bếp cho từng
# thời kỳ ... Nếu cần thêm đồ gì thì tự tạo mới trong blender"): the cooks' hobs (KitchenHob2-5: the first cook has the
# area's own stove in the eras 1-3), the prep tables (KitchenTable1-5) and the wall shelves (KitchenShelf1-5). The layout
# that wears them is KitchenStages.luau. Built through granary_pieces.build (one object a material slot, the game paints
# it), 1 Blender unit = 1 stud, Z up, the front on +Y (the game's -Z), every foot's middle at the origin.
# Run: tools/blender/kitchen_interior.ps1. Out: art/models/granary/blender/.
import math
import sys

sys.path.insert(0, "C:/Roblox 3rd game/tools/blender")
import granary_pieces as G  # noqa: E402
from granary_pieces import M, cbox, box, lat, ball, bar, tube, arch_band, arch_slab  # noqa: E402

PI = math.pi
for k, v in {"Body": (0.8, 0.5, 0.35), "Top": (0.7, 0.6, 0.5), "Trim": (0.9, 0.68, 0.2), "Glow": (1.0, 0.55, 0.2),
		"Pot": (0.89, 0.52, 0.31), "Board": (0.85, 0.7, 0.5), "Food": (0.95, 0.5, 0.15), "Leaf": (0.4, 0.7, 0.3),
		"Jar": (0.75, 0.45, 0.3), "Plates": (0.97, 0.97, 0.95)}.items():
	G.COL.setdefault(k, v)


def ring(m, x, y, z, r0, r1, h, sides=12):
	# a flat ring (a burner's trivet, a pot's rim) lying on z
	lat(m, [(r0, z), (r1, z), (r1, z + h), (r0, z + h)], sides, x, y, loop=True)


def pot(m, x, y, z, r, h, sides=12):
	# an open pot standing on z: a rounded belly, a rolled rim, its inside
	lat(m, [(0.0, z), (r * 0.8, z), (r, z + h * 0.25), (r, z + h * 0.85), (r * 1.08, z + h), (r * 0.95, z + h),
		(r * 0.92, z + h * 0.9), (0.0, z + h * 0.9)], sides, x, y)


def disc(m, x, y, z, r, h, sides=12):
	lat(m, [(0.0, z), (r, z), (r, z + h), (0.0, z + h)], sides, x, y)


def board(bo, food, leaf, iron, x, y, z):
	# a chopping board with a knife, two carrots and a cabbage on it
	cbox(bo, (x, y, z + 0.06), (1.5, 0.95, 0.12), 0.03)
	cbox(iron, (x + 0.35, y - 0.25, z + 0.14), (0.7, 0.12, 0.04), 0.015)
	cbox(bo, (x - 0.15, y - 0.25, z + 0.15), (0.35, 0.1, 0.07), 0.02)
	for k, dy in enumerate((0.1, 0.28)):
		rng = G.lathe(food, [(0.0, 0.0), (0.09, 0.05), (0.07, 0.45), (0.0, 0.55)], 6)
		G.xform(food, rng, lambda q, dy=dy, k=k: (x - 0.45 + q[2] * 0.95 - k * 0.1, y + dy + q[1], z + 0.22 + q[0]))
	ball(leaf, (x + 0.35, y + 0.2, z + 0.4), 0.3, 8, 5)


# ---------------------------------------------------------------- the cooks' hobs: 3.4 wide, 2.6 deep, the top at 3.0
W, D, H = 3.4, 2.6, 3.0


def hob(era):
	body, top, iron, trim, glow, potm, food = M(), M(), M(), M(), M(), M(), M()
	fy = D / 2
	if era == 5:
		# a gold plinth under the marble body
		cbox(trim, (0, 0, 0.15), (W + 0.1, D + 0.1, 0.3), 0.05)
		cbox(body, (0, 0, 0.3 + (H - 0.6) / 2), (W, D, H - 0.6), 0.08)
	else:
		cbox(body, (0, 0, (H - 0.3) / 2), (W, D, H - 0.3), 0.08)
	cbox(top, (0, 0, H - 0.15), (W + 0.16, D + 0.16, 0.3), 0.05)
	if era >= 4:
		# a splash panel at the back with the controls
		cbox(top, (0, -D / 2 + 0.12, H + 0.45), (W, 0.24, 0.9), 0.05)
	burners = [(-0.8, -0.05), (0.8, -0.05)] if era <= 3 else [(-0.8, -0.55), (0.8, -0.55), (-0.8, 0.5), (0.8, 0.5)]
	r = 0.62 if era <= 3 else 0.45
	for bx, by in burners:
		ring(iron if era <= 4 else trim, bx, by, H, r - 0.14, r, 0.08)
		disc(glow, bx, by, H - 0.01, r - 0.16, 0.05)
		for a in range(4):
			c, s = math.cos(a * PI / 2 + PI / 4), math.sin(a * PI / 2 + PI / 4)
			bar(iron, (bx + c * 0.08, by + s * 0.08, H + 0.1), (bx + c * (r - 0.05), by + s * (r - 0.05), H + 0.1), 0.06, 0.06)
	if era == 2:
		# the fire's arch in the brick front, an iron band round it
		arch_slab(glow, 0, 0.35, 1.05, 0.62, fy - 0.03, fy + 0.02)
		arch_band(iron, 0, 1.05, 0.62, 0.8, fy, fy + 0.1, n=10)
		for sx in (-1, 1):
			box(iron, (sx * 0.71, fy + 0.05, 0.7), (0.18, 0.1, 0.7))
		cbox(iron, (0, fy + 0.05, 0.3), (1.6, 0.12, 0.12), 0.03)
	elif era == 3:
		# an iron oven door with a brass handle, a glowing ash slot, a brass rail along the front
		cbox(iron, (0, fy + 0.04, 1.35), (2.0, 0.1, 1.3), 0.04)
		for sx in (-1, 1):
			G.stud(iron, (sx * 0.85, fy + 0.09, 1.9), (0, 1, 0), 0.07)
			G.stud(iron, (sx * 0.85, fy + 0.09, 0.8), (0, 1, 0), 0.07)
		bar(trim, (-0.6, fy + 0.22, 1.75), (0.6, fy + 0.22, 1.75), 0.08, 0.08)
		cbox(glow, (0, fy + 0.03, 0.42), (1.3, 0.06, 0.2), 0.02)
		cbox(iron, (0, fy + 0.05, 0.42), (1.5, 0.08, 0.04), 0.01)
		tube(trim, [(-1.6, H - 0.4), (1.6, H - 0.4)], fy + 0.3, 0.06, 6)
		for sx in (-1.45, 1.45):
			bar(trim, (sx, fy, H - 0.4), (sx, fy + 0.3, H - 0.4), 0.08, 0.08)
	elif era == 4:
		# a glass-fronted oven, copper knobs, a steel handle
		cbox(iron, (0, fy + 0.03, 1.2), (2.6, 0.08, 1.6), 0.04)
		cbox(glow, (0, fy + 0.06, 1.15), (2.0, 0.04, 1.0), 0.03)
		bar(body, (-1.0, fy + 0.25, 2.15), (1.0, fy + 0.25, 2.15), 0.09, 0.09)
		for sx in (-1.0, 1.0):
			bar(body, (sx, fy, 2.15), (sx, fy + 0.25, 2.15), 0.08, 0.08)
		for k in range(4):
			rng = G.lathe(trim, [(0.13, 0.0), (0.13, 0.12), (0.09, 0.18), (0.0, 0.18)], 8)
			G.xform(trim, rng, lambda q, k=k: (-1.2 + k * 0.8 + q[0], fy + 0.02 + q[2], H - 0.48 + q[1]))
		cbox(glow, (0, -D / 2 + 0.25, H + 0.65), (2.4, 0.04, 0.2), 0.02)
	else:
		# two royal enamel doors in gold frames, gold handles and knobs, a gold band and rail
		for sx in (-1, 1):
			cbox(trim, (sx * 0.82, fy + 0.03, 1.4), (1.45, 0.08, 1.75), 0.04)
			cbox(potm, (sx * 0.82, fy + 0.07, 1.4), (1.2, 0.06, 1.5), 0.04)
			bar(trim, (sx * 0.3, fy + 0.18, 1.0), (sx * 0.3, fy + 0.18, 1.8), 0.07, 0.07)
		for k in range(4):
			rng = G.lathe(trim, [(0.12, 0.0), (0.12, 0.1), (0.08, 0.17), (0.0, 0.17)], 8)
			G.xform(trim, rng, lambda q, k=k: (-1.2 + k * 0.8 + q[0], fy + 0.02 + q[2], H - 0.48 + q[1]))
		cbox(trim, (0, 0, H - 0.34), (W + 0.04, D + 0.04, 0.1), 0.02)
		tube(trim, [(-1.6, H - 0.15), (1.6, H - 0.15)], fy + 0.32, 0.06, 6)
		for sx in (-1.45, 1.45):
			bar(trim, (sx, fy + 0.05, H - 0.15), (sx, fy + 0.32, H - 0.15), 0.07, 0.07)
	# a pot of soup on the first burner (the capital's gold; its enamel slot holds the doors)
	bx, by = burners[0]
	pr = 0.5 if era <= 3 else 0.38
	pot(trim if era == 5 else potm, bx, by, H + 0.16, pr, 0.7)
	disc(food, bx, by, H + 0.16 + 0.55, pr * 0.85, 0.04)
	for s in (-1, 1):
		bar(iron, (bx + s * pr, by, H + 0.7), (bx + s * (pr + 0.2), by, H + 0.7), 0.08, 0.08)
	n = "KitchenHob%d_" % era
	o = (0, 0, 0)
	out = [(n + "Body", body, o, "Body", 30), (n + "Top", top, o, "Top", 30), (n + "Iron", iron, o, "Iron", 40),
		(n + "Glow", glow, o, "Glow", 30), (n + "Pot", potm, o, "Pot", 45), (n + "Food", food, o, "Food", 30),
		(n + "Trim", trim, o, "Trim", 40)]
	return [p for p in out if p[1].f]


# ---------------------------------------------------------------- the prep tables: 5 long, 2.4 deep, the top at 3.0
TW, TD, TH = 5.0, 2.4, 3.0


def table(era):
	top, body, trim, bo, food, leaf, iron = M(), M(), M(), M(), M(), M(), M()
	if era == 1:
		# three rough planks on two trestles and a stretcher
		for k in range(3):
			cbox(top, (0, -0.8 + k * 0.8, TH - 0.1), (TW, 0.76, 0.2), 0.05)
		for sx in (-1.9, 1.9):
			for s in (-1, 1):
				bar(body, (sx, s * 0.75, 0.0), (sx, 0, TH - 0.35), 0.25, 0.25)
			cbox(body, (sx, 0, TH - 0.3), (0.3, TD - 0.2, 0.2), 0.04)
		bar(body, (-1.9, 0, 1.0), (1.9, 0, 1.0), 0.2, 0.2)
	elif era == 2:
		# a painted table: turned legs, an apron with two drawers, a scrubbed top, a low shelf
		cbox(top, (0, 0, TH - 0.1), (TW, TD, 0.2), 0.05)
		cbox(body, (0, 0, TH - 0.45), (TW - 0.4, TD - 0.4, 0.5), 0.04)
		for sx in (-1, 1):
			for sy in (-1, 1):
				lat(body, [(0.16, 0.0), (0.12, 0.3), (0.18, 0.8), (0.12, 1.3), (0.14, TH - 0.7), (0.2, TH - 0.2), (0.0, TH - 0.2)], 8,
					sx * (TW / 2 - 0.35), sy * (TD / 2 - 0.35))
			cbox(trim, (sx * 1.1, TD / 2 - 0.18, TH - 0.45), (1.6, 0.06, 0.36), 0.03)
			ball(iron, (sx * 1.1, TD / 2 - 0.12, TH - 0.45), 0.07, 6, 4)
		cbox(body, (0, 0, 0.5), (TW - 0.7, TD - 0.7, 0.12), 0.03)
	elif era == 3:
		# a butcher's block: a thick end-grain top on four square legs, baskets of produce under it, a rail of tools
		cbox(top, (0, 0, TH - 0.3), (TW, TD, 0.6), 0.08)
		for sx in (-1, 1):
			for sy in (-1, 1):
				cbox(body, (sx * (TW / 2 - 0.35), sy * (TD / 2 - 0.35), (TH - 0.6) / 2), (0.45, 0.45, TH - 0.6), 0.06)
		cbox(body, (0, 0, 0.55), (TW - 0.5, TD - 0.5, 0.15), 0.04)
		for sx in (-1.2, 1.2):
			cbox(bo, (sx, 0, 0.95), (1.6, 1.3, 0.65), 0.08)
		for k in range(4):
			ball(food, (-1.6 + k * 0.35, (k % 2) * 0.3 - 0.15, 1.35), 0.17, 6, 4)
		bar(iron, (TW / 2 + 0.05, -0.8, TH - 0.85), (TW / 2 + 0.05, 0.8, TH - 0.85), 0.07, 0.07)
		for k, dy in enumerate((-0.5, 0.0, 0.5)):
			bar(iron, (TW / 2 + 0.08, dy, TH - 0.85), (TW / 2 + 0.08, dy, TH - 1.6 - k * 0.1), 0.05, 0.05)
			disc(iron, TW / 2 + 0.08, dy, TH - 1.75 - k * 0.1, 0.16, 0.08)
	elif era == 4:
		# a steel island: a steel top with a copper edge, an open shelf of copper bowls, adjustable feet
		cbox(top, (0, 0, TH - 0.08), (TW, TD, 0.16), 0.03)
		cbox(trim, (0, 0, TH - 0.22), (TW + 0.04, TD + 0.04, 0.12), 0.02)
		cbox(body, (0, 0, TH - 0.55), (TW - 0.2, TD - 0.2, 0.55), 0.04)
		for sx in (-1, 1):
			for sy in (-1, 1):
				cbox(body, (sx * (TW / 2 - 0.2), sy * (TD / 2 - 0.2), (TH - 0.3) / 2), (0.2, 0.2, TH - 0.3), 0.03)
				disc(iron, sx * (TW / 2 - 0.2), sy * (TD / 2 - 0.2), 0.0, 0.17, 0.12)
		cbox(body, (0, 0, 0.6), (TW - 0.4, TD - 0.4, 0.08), 0.02)
		for k in range(3):
			pot(trim, -1.4 + k * 1.4, 0.0, 0.64, 0.35, 0.35)
		cbox(iron, (0, TD / 2 - 0.08, TH - 0.55), (TW - 0.8, 0.05, 0.3), 0.02)
	else:
		# a marble island on a gold plinth, gold-framed panels on its long sides
		cbox(top, (0, 0, TH - 0.12), (TW + 0.1, TD + 0.1, 0.24), 0.05)
		cbox(trim, (0, 0, TH - 0.28), (TW, TD, 0.1), 0.02)
		cbox(body, (0, 0, 0.3 + (TH - 0.6) / 2), (TW - 0.2, TD - 0.2, TH - 0.6), 0.06)
		cbox(trim, (0, 0, 0.15), (TW, TD, 0.3), 0.05)
		for sx in (-1.55, 0, 1.55):
			for sy in (-1, 1):
				cbox(trim, (sx, sy * (TD / 2 - 0.08), 1.45), (1.3, 0.06, 1.7), 0.03)
				cbox(body, (sx, sy * (TD / 2 - 0.05), 1.45), (1.1, 0.06, 1.5), 0.03)
	board(bo, food, leaf, iron, 0.9, 0.1, TH)
	if era >= 2:
		# a mixing bowl at the other end
		pot(trim if era >= 4 else body, -1.4, 0.2, TH, 0.45, 0.4)
	n = "KitchenTable%d_" % era
	o = (0, 0, 0)
	out = [(n + "Top", top, o, "Top", 30), (n + "Body", body, o, "Body", 35), (n + "Trim", trim, o, "Trim", 40),
		(n + "Board", bo, o, "Board", 30), (n + "Food", food, o, "Food", 50), (n + "Leaf", leaf, o, "Leaf", 60),
		(n + "Iron", iron, o, "Iron", 40)]
	return [p for p in out if p[1].f]


# ---------------------------------------------------------------- the wall shelves: 4 wide, 1.1 deep, its back on -Y
SW, SD = 4.0, 1.1


def jar(m, x, y, z, r, h, sides=8):
	lat(m, [(0.0, z), (r, z), (r * 1.1, z + h * 0.5), (r, z + h * 0.85), (r * 0.6, z + h * 0.9), (r * 0.65, z + h),
		(0.0, z + h)], sides, x, y)


def plate(m, x, y, z):
	# a plate standing on its edge, its face to the front
	rng = G.lathe(m, [(0.0, 0.0), (0.36, 0.0), (0.4, 0.05), (0.0, 0.05)], 12)
	G.xform(m, rng, lambda q: (x + q[0], y + q[2], z + q[1]))


def shelf(era):
	body, top, trim, jars, food, plates, glow = M(), M(), M(), M(), M(), M(), M()
	by = -SD / 2
	if era == 1:
		# two planks on peg brackets fixed to two battens, clay jars, a basket of bread
		for z in (2.2, 3.9):
			cbox(top, (0, 0, z), (SW, SD - 0.2, 0.16), 0.04)
			for sx in (-1.5, 1.5):
				bar(body, (sx, by + 0.12, z - 0.8), (sx, by + 0.8, z - 0.08), 0.15, 0.15)
		for sx in (-1.5, 1.5):
			cbox(body, (sx, by + 0.06, 2.5), (0.2, 0.12, 4.2), 0.03)
		for x, h in ((-1.3, 0.8), (-0.4, 0.6), (0.5, 0.9)):
			jar(jars, x, 0.0, 2.28, 0.28, h)
		for k, x in enumerate((-1.2, 0.2, 1.3)):
			jar(jars, x, 0.0, 3.98, 0.24 + 0.04 * k, 0.6)
		cbox(trim, (1.4, 0.0, 2.55), (0.9, 0.7, 0.5), 0.08)
		for k in range(2):
			ball(food, (1.2 + k * 0.4, 0.0, 2.85), 0.22, 6, 4)
	elif era == 2:
		# a painted dresser: a cupboard with two doors, a scrubbed worktop, a plate rack above with plates on edge
		cbox(body, (0, 0, 1.3), (SW, SD, 2.6), 0.06)
		cbox(top, (0, 0.05, 2.68), (SW + 0.2, SD + 0.15, 0.16), 0.04)
		for sx in (-1, 1):
			cbox(trim, (sx * 0.95, SD / 2 + 0.02, 1.3), (1.6, 0.06, 2.0), 0.04)
			ball(trim, (sx * 0.3, SD / 2 + 0.1, 1.45), 0.08, 6, 4)
			cbox(body, (sx * (SW / 2 - 0.1), by + 0.3, 4.1), (0.2, 0.6, 2.7), 0.04)
		cbox(body, (0, by + 0.05, 4.1), (SW, 0.1, 2.7), 0.03)
		for z in (3.45, 4.65):
			cbox(top, (0, by + 0.3, z), (SW - 0.3, 0.55, 0.1), 0.02)
			bar(body, (-SW / 2 + 0.2, by + 0.52, z + 0.25), (SW / 2 - 0.2, by + 0.52, z + 0.25), 0.05, 0.05)
			for k in range(5):
				plate(plates, -1.5 + k * 0.75, by + 0.27, z + 0.47)
		cbox(body, (0, by + 0.3, 5.5), (SW + 0.2, 0.7, 0.14), 0.04)
		for k in range(3):
			jar(jars, -1.0 + k * 1.0, 0.1, 2.76, 0.2, 0.4)
	elif era == 3:
		# tall timber shelves: four posts, four boards; stoneware jars, cheese wheels, loaves
		for sx in (-1, 1):
			for sy in (-1, 1):
				cbox(body, (sx * (SW / 2 - 0.1), sy * (SD / 2 - 0.1), 2.8), (0.2, 0.2, 5.6), 0.03)
		for z in (0.35, 1.9, 3.45, 5.0):
			cbox(top, (0, 0, z), (SW, SD, 0.14), 0.03)
		for k in range(3):
			jar(jars, -1.3 + k * 1.3, 0.0, 3.52, 0.3, 0.9)
		for k in range(2):
			lat(food, [(0.0, 1.97), (0.55, 1.97), (0.6, 2.12), (0.55, 2.3), (0.0, 2.3)], 12, -1.0 + k * 1.3, 0.0)
		for k in range(3):
			ball(trim, (-1.2 + k * 0.9, 0.0, 0.72), 0.3, 8, 5)
		for k in range(2):
			jar(jars, -0.8 + k * 1.6, 0.0, 5.07, 0.26, 0.6)
	elif era == 4:
		# a steel rack: four posts on feet, four shelves with a copper lip; glass jars of goo, copper pans
		for sx in (-1, 1):
			for sy in (-1, 1):
				cbox(body, (sx * (SW / 2 - 0.08), sy * (SD / 2 - 0.08), 2.8), (0.14, 0.14, 5.6), 0.02)
		for z in (0.4, 1.95, 3.5, 5.05):
			cbox(body, (0, 0, z), (SW, SD, 0.1), 0.02)
			bar(trim, (-SW / 2 + 0.1, SD / 2 - 0.05, z + 0.12), (SW / 2 - 0.1, SD / 2 - 0.05, z + 0.12), 0.05, 0.05)
		for z in (2.0, 3.55):
			for k in range(4):
				lat(glow, [(0.0, z), (0.25, z), (0.25, z + 0.75), (0.0, z + 0.75)], 8, -1.4 + k * 0.95, 0.0)
				disc(trim, -1.4 + k * 0.95, 0.0, z + 0.75, 0.27, 0.08)
		for k in range(2):
			pot(jars, -0.9 + k * 1.8, 0.0, 0.46, 0.5, 0.5)
		for k in range(3):
			disc(jars, -1.2 + k * 1.2, 0.0, 5.12, 0.4, 0.12)
	else:
		# a marble cabinet: a gold-banded base with two doors, open marble shelves edged in gold, blue porcelain on them
		cbox(body, (0, 0, 1.3), (SW, SD, 2.6), 0.06)
		cbox(trim, (0, 0, 0.12), (SW + 0.1, SD + 0.1, 0.24), 0.04)
		cbox(top, (0, 0.05, 2.68), (SW + 0.2, SD + 0.15, 0.16), 0.04)
		for sx in (-1, 1):
			cbox(trim, (sx * 0.95, SD / 2 + 0.02, 1.35), (1.6, 0.06, 1.9), 0.03)
			cbox(body, (sx * 0.95, SD / 2 + 0.05, 1.35), (1.35, 0.06, 1.65), 0.03)
			ball(trim, (sx * 0.3, SD / 2 + 0.12, 1.45), 0.08, 6, 4)
			cbox(body, (sx * (SW / 2 - 0.12), by + 0.35, 4.15), (0.24, 0.7, 2.8), 0.04)
		cbox(body, (0, by + 0.05, 4.15), (SW, 0.1, 2.8), 0.03)
		for z in (3.5, 4.7):
			cbox(top, (0, by + 0.35, z), (SW - 0.3, 0.65, 0.12), 0.02)
			cbox(trim, (0, by + 0.69, z), (SW - 0.3, 0.04, 0.14), 0.01)
		cbox(trim, (0, by + 0.35, 5.6), (SW + 0.3, 0.8, 0.16), 0.04)
		for k in range(3):
			jar(jars, -1.2 + k * 1.2, by + 0.38, 3.56, 0.22, 0.85)
		for k in range(4):
			plate(plates, -1.35 + k * 0.9, by + 0.3, 5.18)
		for k in range(3):
			jar(jars, -1.0 + k * 1.0, 0.1, 2.76, 0.2, 0.5)
	n = "KitchenShelf%d_" % era
	o = (0, 0, 0)
	out = [(n + "Body", body, o, "Body", 35), (n + "Top", top, o, "Top", 30), (n + "Trim", trim, o, "Trim", 40),
		(n + "Jars", jars, o, "Jar", 45), (n + "Food", food, o, "Food", 50), (n + "Plates", plates, o, "Plates", 45),
		(n + "Glow", glow, o, "Glow", 40)]
	return [p for p in out if p[1].f]


PIECES = [("KitchenHob%d" % e, (lambda e=e: hob(e))) for e in (2, 3, 4, 5)] \
	+ [("KitchenTable%d" % e, (lambda e=e: table(e))) for e in (1, 2, 3, 4, 5)] \
	+ [("KitchenShelf%d" % e, (lambda e=e: shelf(e))) for e in (1, 2, 3, 4, 5)]

if __name__ == "__main__":
	for name, _ in PIECES:
		G.FRONT[name] = (0.55, 1.25, 0.6)
	G.build(PIECES, merge=True)
