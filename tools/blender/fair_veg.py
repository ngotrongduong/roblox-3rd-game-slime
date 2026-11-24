# The fair carts' vegetable kit (the owner, 2026-11-24: "the vegetables need high detail; build each vegetable as its own
# model as accurately and beautifully as possible, then arrange them nicely on the carts"). One function a kind, each at
# real size in metres, its foot on z = 0, smooth surfaces (enough segments; the build smooths the goods' colours at 50
# degrees), soft saturated colours read off the owner's picture (art/models/fair/blender/carts_owner_reference.webp), two
# greens where a leaf's light heart helps. `load` heaps a cart's goods on a hidden leafy mound, pieces resting on it and on
# each other, turned and scaled per copy. Used by tools/blender/fair_carts.py; veg_kit.png from fair_carts_vs.py.
import math
import random

PI, TAU = math.pi, 2 * math.pi

COLOURS = {  # (the owner's picture: bright, saturated, glossy)
	"VPumpkin": (246, 128, 30), "VStem": (120, 116, 50), "VCabbage": (104, 184, 58), "VHeart": (188, 226, 106),
	"VTomato": (230, 44, 34), "VLeaf": (62, 148, 44), "VPepGreen": (86, 182, 40), "VPepRed": (224, 40, 34),
	"VPepStem": (58, 120, 34), "VCarrot": (248, 122, 28), "VFrond": (92, 176, 52), "VLettuce": (150, 204, 62),
	"VLettuceHi": (200, 228, 104), "VApple": (214, 34, 42), "VBed": (58, 122, 40), "VWhite": (250, 246, 236),
}


# ---------------------------------------------------------------- small vector helpers
def _add(a, b):
	return (a[0] + b[0], a[1] + b[1], a[2] + b[2])


def _sub(a, b):
	return (a[0] - b[0], a[1] - b[1], a[2] - b[2])


def _mul(a, k):
	return (a[0] * k, a[1] * k, a[2] * k)


def _cross(a, b):
	return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])


def _dot(a, b):
	return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]


def _norm(a):
	l = math.sqrt(_dot(a, a)) or 1.0
	return (a[0] / l, a[1] / l, a[2] / l)


# ---------------------------------------------------------------- surfaces
def shell(m, fn, nu, nv):
	# a closed surface from fn(u, v): u round 0..1, v from the bottom pole (0) to the top pole (1)
	i0 = m.add([fn(0.0, 0.0)])
	for j in range(1, nv):
		m.add([fn(i / nu, j / nv) for i in range(nu)])
	top = m.add([fn(0.0, 1.0)])
	for i in range(nu):
		m.f.append((i0, i0 + 1 + (i + 1) % nu, i0 + 1 + i))
	for j in range(nv - 2):
		for i in range(nu):
			a, b = i0 + 1 + j * nu + i, i0 + 1 + j * nu + (i + 1) % nu
			m.f.append((a, b, b + nu, a + nu))
	for i in range(nu):
		a, b = i0 + 1 + (nv - 2) * nu + i, i0 + 1 + (nv - 2) * nu + (i + 1) % nu
		m.f.append((a, b, top))


def tube(m, path, radii, sides):
	# a round tube along `path` (rings kept square to it by parallel transport), capped at both ends
	n = len(path)
	tng = _norm(_sub(path[1], path[0]))
	ref = (0, 0, 1) if abs(tng[2]) < 0.9 else (1, 0, 0)
	nx = _norm(_cross(tng, ref))
	rings = []
	for k, p in enumerate(path):
		tng = _norm(_sub(path[min(k + 1, n - 1)], path[max(k - 1, 0)]))
		nx = _norm(_sub(nx, _mul(tng, _dot(nx, tng))))
		ny = _cross(tng, nx)
		r = radii[k]
		rings.append(m.add([_add(p, _add(_mul(nx, r * math.cos(TAU * i / sides)), _mul(ny, r * math.sin(TAU * i / sides)))) for i in range(sides)]))
	for a, b in zip(rings, rings[1:]):
		for i in range(sides):
			j = (i + 1) % sides
			m.f.append((a + i, a + j, b + j, b + i))
	m.f.append(tuple(rings[0] + i for i in reversed(range(sides))))
	m.f.append(tuple(rings[-1] + i for i in range(sides)))


def sheet(m, P, ns, nt, th, rib=0.0):
	# a leaf: the mid surface P(s, t) (s across -1..1, t base 0 .. tip 1) given a lens-shaped thickness `th` (its edges
	# sharp, shared by both faces) and a raised midrib; closed at both ends
	e = 1e-3

	def nrm(s, t):
		ds = _sub(P(min(s + e, 1.0), t), P(max(s - e, -1.0), t))
		dt = _sub(P(s, min(t + e, 1.0)), P(s, max(t - e, 0.0)))
		return _norm(_cross(ds, dt))

	L = 2 * ns
	rings = []
	for k in range(nt + 1):
		t = k / nt
		top, bot = [], []
		for j in range(ns + 1):
			s = -1.0 + 2.0 * j / ns
			p, n = P(s, t), nrm(s, t)
			h = th / 2 * math.sqrt(max(0.0, 1 - s * s))
			top.append(_add(p, _mul(n, h + (rib if j * 2 == ns else 0.0))))
			if 0 < j < ns:
				bot.append(_sub(p, _mul(n, h)))
		rings.append(m.add(top + bot[::-1]))
	for a, b in zip(rings, rings[1:]):
		for i in range(L):
			j = (i + 1) % L
			m.f.append((a + i, a + j, b + j, b + i))
	m.f.append(tuple(rings[0] + i for i in reversed(range(L))))
	m.f.append(tuple(rings[-1] + i for i in range(L)))


def star(m, c, n, r_out, r_in, droop, lift=0.003):
	# a flat calyx star of n points round c, its tips drooping, a thin lens (top and bottom fans share the outline)
	o = m.add([(c[0] + (r_out if i % 2 == 0 else r_in) * math.cos(PI * i / n), c[1] + (r_out if i % 2 == 0 else r_in) * math.sin(PI * i / n),
		c[2] - (droop if i % 2 == 0 else droop * 0.2)) for i in range(2 * n)])
	t = m.add([(c[0], c[1], c[2] + lift)])
	b = m.add([(c[0], c[1], c[2] - lift)])
	for i in range(2 * n):
		j = (i + 1) % (2 * n)
		m.f.append((t, o + i, o + j))
		m.f.append((b, o + j, o + i))


# ---------------------------------------------------------------- the kinds (each fills a T: one mesh a colour)
def pumpkin(t):
	# 30 cm across, 0.75 as high, ten deep ribs meeting in a dimpled crown, a thick curved green-brown stem
	R = 0.15

	def fn(u, v):
		th, ph = TAU * u, PI * v
		rib = 1 - 0.13 * ((1 + math.cos(10 * th)) / 2) ** 4
		r = R * math.sin(ph) ** 0.85 * rib
		z = 0.75 * R * (1 - math.cos(ph))
		z -= 0.05 * math.exp(-((1 - v) / 0.16) ** 2) - 0.012 * math.exp(-(v / 0.12) ** 2)
		return (r * math.cos(th), r * math.sin(th), z)

	shell(t["VPumpkin"], fn, 30, 7)
	tube(t["VStem"], [(0, 0, 0.16), (0.002, 0, 0.19), (0.01, 0, 0.22), (0.026, 0, 0.24), (0.04, 0, 0.243)],
		[0.03, 0.019, 0.016, 0.014, 0.013], 6)


def cabbage(t):
	# 22 cm: a round pale heart wrapped by six broad cupped leaves, darker, curling out at their round tops, a raised midrib
	zc = 0.095
	shell(t["VHeart"], lambda u, v: (0.07 * math.sin(PI * v) * math.cos(TAU * u), 0.07 * math.sin(PI * v) * math.sin(TAU * u),
		zc + 0.072 * -math.cos(PI * v)), 8, 6)
	for k in range(5):
		a = TAU * k / 5 + 0.25 * (k % 2)
		Rl = 0.078 if k % 2 else 0.086

		def P(s, tt, a=a, Rl=Rl):
			span = 1.0 * math.sin(PI * (0.14 + 0.76 * tt)) ** 0.6
			az = a + s * span
			el = -1.25 + 2.45 * tt - 1.6 * max(0.0, tt - 0.7) ** 2 - 0.4 * s * s * tt ** 3
			R = Rl * (1 + 1.6 * max(0.0, tt - 0.7) ** 2)
			return (R * math.cos(el) * math.cos(az), R * math.cos(el) * math.sin(az), zc + 0.95 * R * math.sin(el))

		sheet(t["VCabbage"], P, 4, 4, 0.006, 0.004)


def tomato(t, s=1.0):
	# 8.5 cm across, a little flattened, five soft lobes, a green five-point calyx and a stub stem
	R = 0.042

	def fn(u, v):
		th, ph = TAU * u, PI * v
		r = R * math.sin(ph) ** 0.9 * (1 + 0.045 * math.cos(5 * th) * math.sin(ph))
		z = 0.036 * (1 - math.cos(ph)) - 0.008 * math.exp(-((1 - v) / 0.2) ** 2)
		return (r * math.cos(th), r * math.sin(th), z)

	shell(t["VTomato"], fn, 15, 6)
	star(t["VLeaf"], (0, 0, 0.069), 5, 0.03, 0.009, 0.009)
	tube(t["VLeaf"], [(0, 0, 0.066), (0.001, 0, 0.078), (0.004, 0, 0.085)], [0.005, 0.0045, 0.004], 5)


def pepper(t, col):
	# 11 cm high, four rounded lobes, broad shoulders, four bumps at the foot, a thick green stem
	R, H = 0.046, 0.11

	def fn(u, v):
		th, ph = TAU * u, PI * v
		lobe = 1 + 0.13 * math.cos(4 * th)
		r = R * lobe * math.sin(ph) ** 0.55 * (0.86 + 0.14 * v)
		z = H / 2 * (1 - math.cos(ph))
		z += 0.012 * (1 + math.cos(4 * th)) / 2 * max(0.0, 1 - v / 0.3) - 0.018 * math.exp(-((1 - v) / 0.18) ** 2)
		return (r * math.cos(th), r * math.sin(th), z)

	shell(t[col], fn, 16, 8)
	tube(t["VPepStem"], [(0, 0, 0.088), (0, 0, 0.1), (0.003, 0, 0.115), (0.01, 0, 0.128), (0.02, 0, 0.134)],
		[0.022, 0.011, 0.009, 0.008, 0.007], 6)


def carrot(t):
	# 17 cm, lying along +x (its top at x = 0): round shoulders, a taper, ring creases, a bushy top of feathery fronds
	R, Ln = 0.028, 0.17
	ss = [0.0, 0.03, 0.08, 0.15, 0.22, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0]
	m = t["VCarrot"]
	rings = []
	for s in ss:
		r = R * math.sqrt(min(1.0, (s + 0.04) / 0.14)) * (1 - s) ** 0.85 * (0.92 if s in (0.22, 0.4, 0.6, 0.8) else 1.0)
		if r < 1e-5:
			rings.append(m.add([(Ln * s, 0, R)]))
			continue
		rings.append(m.add([(Ln * s, r * math.cos(TAU * i / 8), R + r * math.sin(TAU * i / 8)) for i in range(8)]))
	for a, b in zip(rings[:-2], rings[1:-1]):
		for i in range(8):
			j = (i + 1) % 8
			m.f.append((a + i, a + j, b + j, b + i))
	a, tip = rings[-2], rings[-1]
	for i in range(8):
		m.f.append((a + i, a + (i + 1) % 8, tip))
	m.f.append(tuple(rings[0] + i for i in reversed(range(8))))
	for k, yaw in enumerate((-0.5, -0.15, 0.2, 0.55)):
		e = (0.7, 1.1, 0.95, 0.65)[k]

		def P(s, tt, yaw=yaw, e=e):
			l = 0.12 * tt
			d = (-math.cos(yaw), math.sin(yaw))
			x = l * math.cos(e) + 0.3 * 0.12 * tt * tt * math.sin(e)
			z = R + 0.004 + l * math.sin(e) - 0.35 * 0.12 * tt * tt * math.cos(e)
			w = 0.026 * (0.2 + 0.8 * math.sin(PI * min(tt, 0.9))) * (1.0 if round(tt * 7) % 2 else 0.55)
			return (d[0] * x - d[1] * s * w, d[1] * x + d[0] * s * w, z + 0.004 * s * s)

		sheet(t["VFrond"], P, 2, 6, 0.004)


def lettuce(t):
	# 24 cm: a loose rosette of broad round ruffled leaves, four dark outer ones lying open, three light inner ones upright
	for k in range(7):
		inner = k >= 4
		a = TAU * k / 4 + 0.3 if not inner else TAU * (k - 4) / 3 + 1.0
		e, bend, Ln, W = (0.95, 1.1, 0.1, 0.075) if inner else (0.45, 0.8, 0.125, 0.095)  # (wide, low, open: not a cabbage)

		def P(s, tt, a=a, e=e, bend=bend, Ln=Ln, W=W, k=k):
			r = Ln * (tt * math.cos(e) + 0.5 * bend * tt * tt * math.sin(e))
			z = 0.012 + Ln * (tt * math.sin(e) - 0.5 * bend * tt * tt * math.cos(e))
			w = W * math.sin(PI * (0.06 + 0.86 * tt)) ** 0.45 * (0.5 + 0.5 * tt)
			ruff = 0.016 * s * s * tt * math.cos(PI * tt * 7 + (PI / 2 if s > 0 else 0) + k)
			dx, dy = math.cos(a), math.sin(a)
			# (cupped: the edges wrap forward round the midrib, so a leaf reads as a round spoon, not a blade)
			cup = 0.2 * W * s * s
			return (dx * (r - cup * 0.6) - dy * s * w, dy * (r - cup * 0.6) + dx * s * w, z + cup * 0.5 + ruff)

		sheet(t["VLettuceHi" if inner else "VLettuce"], P, 2, 7, 0.006, 0.003)


def apple(t):
	# 7.5 cm: a round apple wider at the shoulder, a deep top dimple, a stem and one small leaf
	R = 0.038

	def fn(u, v):
		th, ph = TAU * u, PI * v
		r = R * math.sin(ph) ** 0.85 * (1.0 - 0.07 * math.cos(ph))
		z = 0.035 * (1 - math.cos(ph)) - 0.016 * math.exp(-((1 - v) / 0.17) ** 2) + 0.005 * math.exp(-(v / 0.15) ** 2)
		return (r * math.cos(th), r * math.sin(th), z)

	shell(t["VApple"], fn, 12, 8)
	tube(t["VStem"], [(0, 0, 0.05), (0.001, 0, 0.068), (0.005, 0, 0.08)], [0.0035, 0.003, 0.0028], 4)

	def P(s, tt):
		w = 0.013 * math.sin(PI * (0.08 + 0.84 * tt)) ** 0.7
		return (0.002 + 0.035 * tt, s * w, 0.066 + 0.012 * tt - 0.012 * tt * tt + 0.003 * s * s)

	sheet(t["VLeaf"], P, 2, 3, 0.003)


def daisy(t):
	# (the roofed cart's flower box) eight white petals round a gold heart
	for k in range(7):
		a = TAU * k / 7

		def P(s, tt, a=a):
			r = 0.006 + 0.022 * tt
			w = 0.008 * (0.6 + 0.4 * tt)
			return (r * math.cos(a) - s * w * math.sin(a), r * math.sin(a) + s * w * math.cos(a), 0.01 + 0.004 * tt)

		sheet(t["VWhite"], P, 2, 1, 0.003)
	shell(t["CGold"], lambda u, v: (0.008 * math.sin(PI * v) * math.cos(TAU * u), 0.008 * math.sin(PI * v) * math.sin(TAU * u),
		0.008 + 0.006 * -math.cos(PI * v)), 6, 2)


# ---------------------------------------------------------------- cheap copies for the hidden lower layers (60-120 triangles)
def _ball(m, R, H, nu, nv, rib=0.0, ribs=0, dimple=0.0):
	def fn(u, v):
		th, ph = TAU * u, PI * v
		r = R * math.sin(ph) ** 0.85 * (1 - rib * ((1 + math.cos(ribs * th)) / 2) ** 2 if ribs else 1)
		return (r * math.cos(th), r * math.sin(th), H / 2 * (1 - math.cos(ph)) - dimple * (v > 0.99))

	shell(m, fn, nu, nv)


def pumpkin_lo(t):
	_ball(t["VPumpkin"], 0.148, 0.23, 12, 5, 0.12, 6, 0.03)


def cabbage_lo(t):
	_ball(t["VHeart"], 0.085, 0.17, 8, 5)
	for k in range(3):
		a = TAU * k / 3

		def P(s, tt, a=a):
			az, el, R = a + s * 0.9, -1.1 + 2.0 * tt, 0.1 * (1 + 0.3 * tt * tt)
			return (R * math.cos(el) * math.cos(az), R * math.cos(el) * math.sin(az), 0.1 + 0.9 * R * math.sin(el))

		sheet(t["VCabbage"], P, 2, 2, 0.006)


def tomato_lo(t):
	_ball(t["VTomato"], 0.042, 0.072, 8, 4)
	star(t["VLeaf"], (0, 0, 0.071), 5, 0.028, 0.009, 0.006)


def pepper_lo(t, col):
	_ball(t[col], 0.052, 0.12, 8, 5, -0.1, 4)
	tube(t["VPepStem"], [(0, 0, 0.11), (0.008, 0, 0.135)], [0.012, 0.008], 4)


def apple_lo(t):
	_ball(t["VApple"], 0.038, 0.074, 8, 4, 0, 0, 0.01)


def carrot_lo(t):
	m = t["VCarrot"]
	pr = [(0.012, 0.0), (0.028, 0.025), (0.024, 0.08), (0.014, 0.13), (0.0, 0.17)]
	rings = []
	for r, x in pr:
		rings.append(m.add([(x, r * math.cos(TAU * i / 6), 0.028 + r * math.sin(TAU * i / 6)) for i in range(6)] if r else [(x, 0, 0.028)]))
	for a, b in zip(rings[:-2], rings[1:-1]):
		for i in range(6):
			m.f.append((a + i, a + (i + 1) % 6, b + (i + 1) % 6, b + i))
	for i in range(6):
		m.f.append((rings[-2] + i, rings[-2] + (i + 1) % 6, rings[-1]))
	m.f.append(tuple(rings[0] + i for i in reversed(range(6))))
	sheet(t["VFrond"], lambda s, tt: (-0.1 * tt, s * 0.022 * (0.3 + 0.7 * math.sin(PI * min(tt, 0.9))), 0.03 + 0.03 * tt), 2, 3, 0.004)


def lettuce_lo(t):
	for k in range(4):
		a = TAU * k / 4

		def P(s, tt, a=a):
			r, w = 0.12 * tt, 0.08 * math.sin(PI * (0.1 + 0.8 * tt)) ** 0.5
			return (math.cos(a) * r - math.sin(a) * s * w, math.sin(a) * r + math.cos(a) * s * w, 0.01 + 0.07 * tt - 0.03 * tt * tt + 0.02 * s * s)

		sheet(t["VLettuce"], P, 2, 3, 0.006)


BUILD = {
	"pumpkin": pumpkin, "cabbage": cabbage, "tomato": tomato, "pepper_red": lambda t: pepper(t, "VPepRed"),
	"pepper_green": lambda t: pepper(t, "VPepGreen"), "carrot": carrot, "lettuce": lettuce, "apple": apple, "daisy": daisy,
	"pumpkin_lo": pumpkin_lo, "cabbage_lo": cabbage_lo, "tomato_lo": tomato_lo, "pepper_red_lo": lambda t: pepper_lo(t, "VPepRed"),
	"pepper_green_lo": lambda t: pepper_lo(t, "VPepGreen"), "carrot_lo": carrot_lo, "lettuce_lo": lettuce_lo, "apple_lo": apple_lo,
}
KIT, SIZE = {}, {}
FIT = {"cabbage": 1.24, "lettuce": 0.95, "pepper_red": 1.1, "pepper_green": 1.1}


def setup(V):
	V.PAL.update({k: V.rgb(*c) for k, c in COLOURS.items()})
	V.G.COL.update(V.PAL)
	V.GOODS.update(COLOURS)


def kit(V, kind):
	if kind not in KIT:
		t = V.T()
		BUILD[kind](t)
		k = FIT.get(kind, 1.0)  # (to the real sizes the owner set, measured on the bounding box: see kit_row's print)
		for m in t.values():
			m.v = [(p[0] * k, p[1] * k, p[2] * k) for p in m.v]
		KIT[kind] = t
		pts = [p for m in t.values() for p in m.v]
		SIZE[kind] = (max(max(abs(p[0]), abs(p[1])) for p in pts), max(p[2] for p in pts))  # (half width, height)
	return KIT[kind]


def tris(V, kind):
	return sum(sum(len(f) - 2 for f in m.f) for m in kit(V, kind).values())


def put(V, t, kind, at, rot=0.0, s=1.0, tilt=(0.0, 0.0)):
	# a copy: turned `rot` round z, tipped tilt (about x, about y) radians, scaled s, its foot at `at`
	k = kit(V, kind)
	cr, sr = math.cos(rot), math.sin(rot)
	ca, sa, cb, sb = math.cos(tilt[0]), math.sin(tilt[0]), math.cos(tilt[1]), math.sin(tilt[1])

	def f(p):
		x, y, z = p[0] * s, p[1] * s, p[2] * s
		x, y = x * cr - y * sr, x * sr + y * cr
		y, z = y * ca - z * sa, y * sa + z * ca
		x, z = x * cb + z * sb, -x * sb + z * cb
		return (at[0] + x, at[1] + y, at[2] + z)

	for col, m in k.items():
		V.put(t[col], m, f)


SINK = {"pumpkin": 0.2, "cabbage": 0.2, "lettuce": 0.1, "carrot": 0.25, "tomato": 0.2, "apple": 0.2,
	"pepper_red": 0.2, "pepper_green": 0.2}


def load(V, t, box, H, items, seed=1):
	# a heap: a hidden leafy mound over the box (x0, x1, y0, y1, z at its edge), H high in the middle, and the goods
	# resting on it, items (kind, u across -1..1, w front 0 .. back 1, scale[, turn]); the hints are pushed apart until the
	# pieces just touch, each sits a little into the mound and leans with its slope
	x0, x1, y0, y1, zf = box
	cx, cy, a, b = (x0 + x1) / 2, (y0 + y1) / 2, (x1 - x0) / 2, (y1 - y0) / 2

	def mz(x, y):
		q = ((abs(x - cx) / a) ** 4 + (abs(y - cy) / b) ** 4) ** 0.25
		return zf + H * max(0.0, 1 - q * q) ** 0.6

	# the mound: a grid, its edge at zf (hidden under the rim)
	m = t["VBed"]
	n = 6
	i0 = m.add([(x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * j / n, 0.0) for j in range(n + 1) for i in range(n + 1)])
	for k in range(i0, len(m.v)):
		p = m.v[k]
		m.v[k] = (p[0], p[1], mz(p[0], p[1]) - 0.03 + 0.025 * math.sin(k * 2.7) * math.sin(k * 1.3))  # (a lumpy bed of leaves)
	for j in range(n):
		for i in range(n):
			q = i0 + j * (n + 1) + i
			m.f.append((q, q + 1, q + n + 2, q + n + 1))
	# a greengrocer's display: the box split into zones, one kind a zone (kind, u0, u1 across -1..1, w0, w1 front 0 .. back
	# 1, n on top). Each zone is packed full in a hex grid of cheap copies on the mound (carrots in a bundle lying one way),
	# then n full-detail copies rest on top of that layer, the only ones a player looks at closely
	rnd = random.Random(seed)
	placed = []
	counts = {}

	def foot(x, y, kind, s):
		r, h = SIZE[kind][0] * s, SIZE[kind][1] * s
		if kind.startswith("carrot"):  # (its body, lying from its foot along x; the fronds hold nothing up)
			r, h = 0.05 * s, 0.056 * s
		z = mz(x, y) - SINK[kind.replace("_lo", "")] * h
		lean = None
		for (px, py, pr, pf, ph) in placed if not kind.endswith("_lo") else ():  # (the packed layer lies side by side)
			d = math.hypot(x - px, y - py)
			if d < (r + pr) * 0.85:
				c = pf + ph * (0.4 + 0.5 * math.sqrt(max(0.0, 1 - (d / (r + pr)) ** 2))) - 0.25 * h
				if c > z:
					z, lean = c, ((x - px) / (d or 1), (y - py) / (d or 1))
		return z, r, h, lean

	def place(kind, x, y, s, rot):
		z, r, h, lean = foot(x, y, kind, s)
		e = 0.02
		if lean:
			gx, gy = -lean[0] * 0.5, -lean[1] * 0.5  # (leaning off the piece it rests on)
		else:
			gx, gy = (mz(x + e, y) - mz(x - e, y)) / (2 * e), (mz(x, y + e) - mz(x, y - e)) / (2 * e)
		tilt = (math.atan(gy * 0.8) + rnd.uniform(-0.1, 0.1), -math.atan(gx * 0.8) + rnd.uniform(-0.1, 0.1))
		put(V, t, kind, (x, y, z), rot, s, tilt)
		placed.append((x, y, r, z, h))
		counts[kind] = counts.get(kind, 0) + 1

	tops = []
	for kind, u0, u1, w0, w1, n in items:
		lo = kind + "_lo"
		kit(V, lo)
		kit(V, kind)
		zx0, zx1 = cx + u0 * a, cx + u1 * a
		zy0, zy1 = y1 - w1 * (y1 - y0), y1 - w0 * (y1 - y0)
		if kind == "carrot":  # (a bundle: rows across the cart, each carrot lying along x, tips alternating)
			yy, row = zy0 + 0.03, 0
			while yy < zy1 - 0.02:
				xx = zx0 + (0.0 if row % 2 else 0.03)
				while xx + 0.15 < zx1 + 0.02:
					place(lo, xx, yy, rnd.uniform(0.95, 1.05), rnd.uniform(-0.12, 0.12))
					xx += 0.16
				yy += 0.05
				row += 1
		else:
			r = SIZE[lo][0]
			d = 2 * r * 0.92
			yy, row = zy0 + r * 0.8, 0
			while yy < zy1 - r * 0.4:
				xx = zx0 + r * 0.8 + (d / 2 if row % 2 else 0.0)
				while xx < zx1 - r * 0.4:
					place(lo, xx, yy, rnd.uniform(0.95, 1.05), rnd.uniform(0, TAU))
					xx += d
				yy += d * 0.866
				row += 1
		for k in range(n):
			ux, uy = rnd.uniform(0.2, 0.8), (k + 0.5) / n
			x = zx0 + (zx1 - zx0) * (ux if kind != "carrot" else 0.5) - (0.08 if kind == "carrot" else 0.0)
			y = zy0 + (zy1 - zy0) * (0.15 + 0.7 * uy)
			tops.append((kind, x, y))
	for kind, x, y in tops:  # (the full pieces last, on top of every zone's packed layer)
		place(kind, x, y, rnd.uniform(0.95, 1.05), rnd.uniform(-0.15, 0.15) if kind == "carrot" else rnd.uniform(0, TAU))
	print("[veg] load: %d pieces %s" % (sum(counts.values()), " ".join("%s=%d" % kv for kv in sorted(counts.items()))))


def kit_row(V):
	# every kind in a row with a 10 cm bar before each, for veg_kit.png
	t = V.T()
	x = 0.0
	for kind in ("pumpkin", "cabbage", "lettuce", "carrot", "pepper_red", "pepper_green", "tomato", "apple", "daisy"):
		kit(V, kind)
		hw = SIZE[kind][0] if kind != "carrot" else 0.1
		x += hw + 0.05
		put(V, t, kind, (x, 0, 0), 0.5 if kind != "carrot" else 2.6, 1.0)
		V.G.box(t["CIron"], (x - hw - 0.02, 0.12, 0.05), (0.012, 0.012, 0.1))
		pts = [p for m in kit(V, kind).values() for p in m.v]
		ext = [(max(p[i] for p in pts) - min(p[i] for p in pts)) * 100 for i in range(3)]
		print("[veg] %s: %d triangles, bounding box %.1f x %.1f x %.1f cm (x, y, z)" % (kind, tris(V, kind), *ext))
		x += hw + 0.08
	return t
