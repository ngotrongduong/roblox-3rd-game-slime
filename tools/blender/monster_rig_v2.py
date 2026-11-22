# The V2 Tripo monsters for tools/blender/monster_rig.py (exec'd into its namespace; region "v2", input v2/v2.blend made by
# monster_import.py). Per monster: a `rig_<name>` (its parts, measured on the mesh) and a line of `v2_motion([part names], ...)`
# (its five actions: the shared bodies, each part following the jelly with a lag); parts move by generic_move's rule (drives
# "<Part>.p/.r/.y", ".x/.f/.z", ".o"). Same bodies and shape of rows as monster_rig_lava.py.


def _hat(x, a, b):
	return np.array([sstep(a, b, v) for v in x])


def region(m, u=(-1, 1), v=(-1, 1), w=(0, 1)):
	"""The vertices inside a box in the model's own proportions: u across (0.5 = its left edge), v front to back (-0.5 =
	its front), w height as a fraction of the model's height."""
	lo, hi = m.co.min(0), m.co.max(0)
	n = (m.co - (lo + hi) / 2) / (hi - lo)
	h = (m.co[:, 2] - lo[2]) / (hi[2] - lo[2])
	return (n[:, 0] >= u[0]) & (n[:, 0] <= u[1]) & (n[:, 1] >= v[0]) & (n[:, 1] <= v[1]) & (h >= w[0]) & (h <= w[1])


def pieces(m, specs, k=2, label=""):
	"""Hard parts: specs = [(name, parent, mask), ...]; a vertex goes to the first part that wants it. Each part's bone sits at
	the bottom middle of its vertices, its seam fading k rings into the jelly."""
	taken = np.zeros(m.n, bool)
	parts = []
	for name, parent, mask in specs:
		mask = mask & ~taken
		taken |= mask
		if mask.sum() < 5:
			print(f"FAIL {label} {name} has {int(mask.sum())} vertices")
			continue
		lo, hi, c = _lohi(m, mask)
		print(f"JOINT {label} {name} {int(mask.sum())} vertices on {parent}, from z {lo[2]:.2f} to {hi[2]:.2f}")
		parts.append(part(name, parent, (c[0], c[1], lo[2]), soften(m, mask.astype(float), k), tail=(c[0], c[1], hi[2])))
	return parts


def _lobes(m, excl=0.0):
	"""Two lobes: the body's top half either side of its middle dip (excl: vertices that stay out, 1 = out)."""
	x, z = m.co[:, 0], m.co[:, 2]
	H, W = float(z.max()), float(np.ptp(x))
	up = _hat(z, 0.35 * H, 0.6 * H) * (1 - excl)
	left = _hat(x, -0.05 * W, 0.05 * W)
	return [part("LobeL", "Top", (0.25 * W, 0, 0.4 * H), up * left, tail=(0.25 * W, 0, H)),
		part("LobeR", "Top", (-0.25 * W, 0, 0.4 * H), up * (1 - left), tail=(-0.25 * W, 0, H))]


# ---------------------------------------------------------------- rigs
@monster("Cindergob", 3000)
def rig_cindergob(m):
	# the basalt ridge: the spikes standing above the dome ride one bone on Top, its seam fading into the jelly
	z = m.co[:, 2]
	H = float(z.max())
	ridge = z > 0.68 * H
	lo, hi, c = _lohi(m, ridge)
	print(f"JOINT Cindergob ridge from z {0.68 * H:.2f}, {int(ridge.sum())} vertices")
	return [part("Ridge", "Top", (c[0], c[1], 0.68 * H), soften(m, ridge.astype(float), 2), tail=(c[0], c[1], H))]


@monster("Sleetgrip", 3000)
def rig_sleetgrip(m):
	# the curling wave crest: the pale sheet above the face, a two-bone chain laid along it from its low back edge
	z = m.co[:, 2]
	H = float(z.max())
	crest = (z > 0.5 * H) & (m.sat < 0.5) & (m.val > 0.75) & (m.island == m.main)  # a chain walks the surface: one piece
	base = m.co[crest & (z < np.percentile(z[crest], 15))].mean(0)
	print(f"JOINT Sleetgrip crest {int(crest.sum())} vertices, base {np.round(base, 2).tolist()}")
	return geo_chain(m, crest, base, ["Crest1", "Crest2"], "Top", fade=0.2, label="Sleetgrip crest")[0]


@monster("Sporepop", 3000)
def rig_sporepop(m):
	# the three spore caps: the three biggest purple patches on the top, each a bone of its own (right, middle, left by x)
	z = m.co[:, 2]
	H = float(z.max())
	lab = m.components((m.hue > 240) & (m.hue < 330) & (m.sat > 0.3) & (z > 0.6 * H))
	big = sorted(range(lab.max() + 1), key=lambda k: -(lab == k).sum())[:3]
	big.sort(key=lambda k: m.co[lab == k, 0].mean())
	parts = []
	for k, name in zip(big, ("CapR", "CapC", "CapL")):
		sel = lab == k
		lo, hi, c = _lohi(m, sel)
		print(f"JOINT Sporepop {name} {int(sel.sum())} vertices centre {np.round(c, 2).tolist()}")
		parts.append(part(name, "Top", (c[0], c[1], lo[2] - 0.05), soften(m, sel.astype(float), 3), tail=(c[0], c[1], hi[2])))
	return parts


@monster("Bristlegoop", 3000)
def rig_bristlegoop(m):
	# two lobes (the body's top half either side of its middle dip) and the brown back bristles, which ride on their own bone
	z = m.co[:, 2]
	H = float(z.max())
	bristle = (m.hue > 5) & (m.hue < 40) & (m.val < 0.45) & (m.sat > 0.35) & (z > 0.4 * H)
	print(f"JOINT Bristlegoop bristles {int(bristle.sum())} vertices")
	return _lobes(m, bristle) + [part("Bristles", "Top", (0, 0, 0.5 * H), soften(m, bristle.astype(float), 1), tail=(0, 0, H))]


@monster("Vineclot", 3000)
def rig_vineclot(m):
	# the leaf hood: everything above the brow, a two-bone chain bending back and forth from its base
	z = m.co[:, 2]
	H = float(z.max())
	hood = z > 0.62 * H
	base = m.co[hood & (z < 0.67 * H)].mean(0)
	print(f"JOINT Vineclot hood {int(hood.sum())} vertices, base {np.round(base, 2).tolist()}")
	return geo_chain(m, hood, base, ["Hood1", "Hood2"], "Top", fade=0.15, label="Vineclot hood")[0]


def _skirt(m, label, cap, rimr, rimz):
	"""A cap (everything above height fraction cap[0], full by cap[1]) and a rim round the foot in four sectors (beyond radius
	fraction rimr of the 98th percentile, below height fraction rimz: a skirt of curls or frills)."""
	x, y, z = m.co.T
	H = float(z.max())
	cx, cy = (x.min() + x.max()) / 2, (y.min() + y.max()) / 2
	capw = _hat(z, cap[0] * H, cap[1] * H)
	r = np.hypot(x - cx, y - cy)
	R = float(np.percentile(r, 98))
	rim = _hat(r, rimr[0] * R, rimr[1] * R) * (1 - _hat(z, rimz[0] * H, rimz[1] * H))
	ang = np.arctan2(y - cy, x - cx)
	print(f"JOINT {label} cap from z {cap[0] * H:.2f}, rim beyond r {rimr[0] * R:.2f} of {R:.2f}")
	parts = [part("Cap", "Top", (cx, cy, cap[0] * H), capw, tail=(cx, cy, H))]
	for name, a in (("RimF", -math.pi / 2), ("RimB", math.pi / 2), ("RimL", 0.0), ("RimR", math.pi)):
		w = rim * np.clip(np.cos(angdiff(ang, a)), 0, 1) ** 2
		pp = part(name, "Body", (cx + 0.7 * R * math.cos(a), cy + 0.7 * R * math.sin(a), 0.1 * H), w, tail=(cx + R * math.cos(a), cy + R * math.sin(a), 0.1 * H))
		pp["out"] = Vector((math.cos(a), math.sin(a), 0))
		parts.append(pp)
	return parts


@monster("Mucogrip", 3000)
def rig_mucogrip(m):
	# the mushroom cap (everything above its brim) and the tendril rim (the curls round the foot, below the mouth)
	return _skirt(m, "Mucogrip", (0.5, 0.6), (0.55, 0.7), (0.22, 0.32))


@monster("Slagspawn", 3000)
def rig_slagspawn(m):
	return _lobes(m)  # the two basalt lobes


@monster("Hailburst", 3000)
def rig_hailburst(m):
	return pieces(m, [("Spike", "Top", region(m, u=(-0.2, 0.2), w=(0.78, 1))), ("WedgeL", "Left", region(m, u=(0.36, 0.6), w=(0.2, 0.65))),
		("WedgeR", "Right", region(m, u=(-0.6, -0.36), w=(0.2, 0.65)))], label="Hailburst")


_BROWN = lambda m: (m.hue > 15) & (m.hue < 45) & (m.sat > 0.35)
_CYAN = lambda m: (m.hue > 160) & (m.hue < 210) & (m.sat > 0.35) & (m.val > 0.75)


@monster("Mossgorge", 6000, role="miniboss")
def rig_mossgorge(m):
	horn = _BROWN(m)
	return pieces(m, [("HornL", "Top", region(m, u=(0.12, 0.6), w=(0.6, 1)) & horn), ("HornR", "Top", region(m, u=(-0.6, -0.12), w=(0.6, 1)) & horn),
		("Jaw", "Front", region(m, v=(-0.6, -0.12), w=(0.1, 0.36)))], label="Mossgorge")


@monster("Duskglob", 6000, role="miniboss")
def rig_duskglob(m):
	bulb = _CYAN(m)
	return pieces(m, [("HornL", "Top", region(m, u=(0.12, 0.6), w=(0.82, 1))), ("HornR", "Top", region(m, u=(-0.6, -0.12), w=(0.82, 1))),
		("BulbL", "Left", region(m, u=(0.2, 0.6), w=(0.15, 0.55)) & bulb), ("BulbR", "Right", region(m, u=(-0.6, -0.2), w=(0.15, 0.55)) & bulb)], label="Duskglob")


@monster("Emberclot", 6000, role="miniboss")
def rig_emberclot(m):
	return pieces(m, [("HornL", "Top", region(m, u=(0.18, 0.6), w=(0.8, 1))), ("HornR", "Top", region(m, u=(-0.6, -0.18), w=(0.8, 1))),
		("Plates", "Top", region(m, w=(0.45, 0.85)) & (m.val < 0.55))], label="Emberclot")


@monster("Glazeglut", 6000, role="miniboss")
def rig_glazeglut(m):
	return pieces(m, [("HornL", "Top", region(m, u=(0.1, 0.6), w=(0.7, 1))), ("HornR", "Top", region(m, u=(-0.6, -0.1), w=(0.7, 1))),
		("Jaw", "Front", region(m, v=(-0.6, -0.15), w=(0.08, 0.4)))], label="Glazeglut")


@monster("Thornmaw", 8000, role="boss")
def rig_thornmaw(m):
	return pieces(m, [("CrownL", "Top", region(m, u=(0.12, 0.6), w=(0.7, 1))), ("CrownR", "Top", region(m, u=(-0.6, -0.12), w=(0.7, 1))),
		("CrownC", "Top", region(m, w=(0.72, 1))), ("Bark", "Top", region(m, w=(0.35, 0.72)) & _BROWN(m))], label="Thornmaw")


@monster("Veilgullet", 8000, role="boss")
def rig_veilgullet(m):
	return pieces(m, [("CapL", "Top", region(m, u=(0.12, 0.6), w=(0.78, 1))), ("CapR", "Top", region(m, u=(-0.6, -0.12), w=(0.78, 1))),
		("CapC", "Top", region(m, w=(0.78, 1))), ("VeilL", "Left", region(m, u=(0.28, 0.6), w=(0.15, 0.65))),
		("VeilR", "Right", region(m, u=(-0.6, -0.28), w=(0.15, 0.65)))], label="Veilgullet")


@monster("Cruciblob", 8000, role="boss")
def rig_cruciblob(m):
	return pieces(m, [("Crown", "Top", region(m, w=(0.78, 1))), ("ShoulderL", "Left", region(m, u=(0.28, 0.6), w=(0.35, 0.78))),
		("ShoulderR", "Right", region(m, u=(-0.6, -0.28), w=(0.35, 0.78))), ("Grate", "Front", region(m, u=(-0.3, 0.3), v=(-0.6, -0.2), w=(0.12, 0.5)))], label="Cruciblob")


@monster("Glaciergut", 8000, role="boss")
def rig_glaciergut(m):
	return pieces(m, [("CrownL", "Top", region(m, u=(0.08, 0.6), v=(-0.6, 0.1), w=(0.72, 1))), ("CrownR", "Top", region(m, u=(-0.6, -0.08), v=(-0.6, 0.1), w=(0.72, 1))),
		("CrownC", "Top", region(m, v=(-0.6, 0.1), w=(0.72, 1))), ("Jaw", "Front", region(m, v=(-0.6, -0.2), w=(0.1, 0.42))),
		("RidgeL", "Top", region(m, u=(0.25, 0.6), w=(0.4, 1))), ("RidgeR", "Top", region(m, u=(-0.6, -0.25), w=(0.4, 1)))], label="Glaciergut")


@monster("KingGoo", 10000, role="worldboss")
def rig_kinggoo(m):
	gold = (m.hue > 35) & (m.hue < 60) & (m.sat > 0.55) & (m.val > 0.7)
	return pieces(m, [("Crown", "Top", region(m, w=(0.75, 1))), ("ArmL", "Left", region(m, u=(0.28, 0.6), w=(0.1, 0.55))),
		("ArmR", "Right", region(m, u=(-0.6, -0.28), w=(0.1, 0.55))), ("Collar", "Top", region(m, u=(-0.3, 0.3), w=(0.35, 0.65)) & gold)], label="KingGoo")


_GOLD = lambda m: (m.hue > 30) & (m.hue < 62) & (m.sat > 0.5) & (m.val > 0.6)
_OLIVE = lambda m: (m.hue > 45) & (m.hue < 100) & (m.sat > 0.4) & (m.val > 0.35)
_FOAM = lambda m: (m.sat < 0.35) & (m.val > 0.75)
_CORAL = lambda m: ((m.hue < 30) | (m.hue > 340)) & (m.sat > 0.55) & (m.val > 0.6)


def _seg(m, a, b, r):
	"""Vertices within r of the line from a to b, both (across u, height w) in the model's proportions (a spear's shaft)."""
	lo, hi = m.co.min(0), m.co.max(0)
	u = (m.co[:, 0] - (lo[0] + hi[0]) / 2) / (hi[0] - lo[0])
	w = (m.co[:, 2] - lo[2]) / (hi[2] - lo[2])
	p, a, b = np.stack([u, w], 1), np.array(a, float), np.array(b, float)
	t = np.clip(((p - a) @ (b - a)) / ((b - a) @ (b - a)), 0, 1)
	return np.linalg.norm(p - (a + t[:, None] * (b - a)), axis=1) < r


@monster("QueenNyx", 10000, role="worldboss")
def rig_queennyx(m):
	# the silver moon on her head and the two star-dusted tendrils either side
	return pieces(m, [("Moon", "Top", region(m, u=(-0.2, 0.2), w=(0.84, 1))), ("TendrilL", "Left", region(m, u=(0.26, 0.6), w=(0.04, 1))),
		("TendrilR", "Right", region(m, u=(-0.6, -0.26), w=(0.04, 1)))], label="QueenNyx")


@monster("RoyalLancer", 6000, role="miniboss")
def rig_royallancer(m):
	# shield on his left, spear across his right (a line from its butt at the foot to its head by the crown), gold crown on top
	lo, hi = m.co.min(0), m.co.max(0)
	u = (m.co[:, 0] - (lo[0] + hi[0]) / 2) / (hi[0] - lo[0])
	w = (m.co[:, 2] - lo[2]) / (hi[2] - lo[2])
	disc = ((u - 0.34) / 0.18) ** 2 + ((w - 0.32) / 0.27) ** 2 < 1  # the round shield, seen on the concept's right
	return pieces(m, [("Shield", "Left", disc), ("Spear", "Right", _seg(m, (0.2, 0.0), (-0.5, 0.6), 0.055)),
		("Crown", "Top", region(m, u=(-0.34, 0.5), w=(0.45, 1)) & _GOLD(m))], label="RoyalLancer")


@monster("GemstoneGolem", 6000, role="miniboss")
def rig_gemstonegolem(m):
	# a fist and forearm each side, a leg each (knee and foot), the gold crest on the head
	return pieces(m, [("ArmL", "Left", region(m, u=(0.26, 0.6), w=(0.1, 0.75))), ("ArmR", "Right", region(m, u=(-0.6, -0.26), w=(0.1, 0.75))),
		("LegL", "Body", region(m, u=(0.02, 0.26), w=(0.0, 0.4))), ("LegR", "Body", region(m, u=(-0.26, -0.02), w=(0.0, 0.4))),
		("Crest", "Top", region(m, u=(-0.2, 0.2), w=(0.7, 1)))], label="GemstoneGolem")


@monster("RingKeeper", 6000, role="miniboss")
def rig_ringkeeper(m):
	# two gold rings round the orb, the upper and the lower, each turning about its own axis
	gold = _GOLD(m)
	# the orb's own yellow swirl is gold too; the rings (and their gems) are islands apart from it, mostly gold
	gold = np.isin(m.island, [k for k in set(m.island.tolist()) - {m.main} if gold[m.island == k].mean() > 0.3])
	parts = []
	for name, sel in (("Ring1", gold & region(m, w=(0.5, 1))), ("Ring2", gold & region(m, w=(0, 0.5)))):
		if sel.sum() < 5:
			print(f"FAIL RingKeeper {name} has {int(sel.sum())} vertices")
			continue
		c, axes, _ = pca(m.co[sel])
		ax = Vector(axes[2])
		ax = ax if ax.z > 0 else -ax
		print(f"JOINT RingKeeper {name} centre {np.round(c, 2).tolist()} axis {np.round(ax, 2).tolist()}, {int(sel.sum())} vertices")
		pp = part(name, "Body", c, soften(m, sel.astype(float), 1), tail=Vector(c) + ax)
		pp["spin_axis"] = ax
		parts.append(pp)
	return parts


# ---- the Drowned Reef (these Tripo exports face +X: imported with a yaw of -90)
@monster("Barnaclump", 3000)
def rig_barnaclump(m):
	return pieces(m, [("ShellL", "Top", region(m, u=(0.0, 0.6), w=(0.5, 1))), ("ShellR", "Top", region(m, u=(-0.6, 0.0), w=(0.5, 1)))], label="Barnaclump")


@monster("Inkspurt", 3000)
def rig_inkspurt(m):
	return pieces(m, [("Spout", "Front", region(m, u=(-0.45, -0.05), v=(-0.6, -0.3), w=(0.2, 0.65))), ("Fin", "Top", region(m, v=(-0.1, 0.6), w=(0.5, 1)))], label="Inkspurt")


@monster("Driftglow", 3000)
def rig_driftglow(m):
	return _skirt(m, "Driftglow", (0.45, 0.6), (0.6, 0.8), (0.25, 0.4))


@monster("Coralcrag", 3000)
def rig_coralcrag(m):
	coral = _CORAL(m)
	return pieces(m, [("CoralL", "Top", region(m, u=(0.0, 0.6), w=(0.45, 1)) & coral), ("CoralR", "Top", region(m, u=(-0.6, 0.0), w=(0.45, 1)) & coral)], label="Coralcrag")


@monster("Kelpgorge", 6000, role="miniboss")
def rig_kelpgorge(m):
	kelp = _OLIVE(m)
	return pieces(m, [("HornL", "Top", region(m, u=(0.1, 0.6), w=(0.78, 1))), ("HornR", "Top", region(m, u=(-0.6, -0.1), w=(0.78, 1))),
		("KelpL", "Left", region(m, u=(0.12, 0.6), w=(0.1, 0.78)) & kelp), ("KelpR", "Right", region(m, u=(-0.6, -0.12), w=(0.1, 0.78)) & kelp)], label="Kelpgorge")


@monster("Pearlmaw", 6000, role="miniboss")
def rig_pearlmaw(m):
	return pieces(m, [("HornL", "Top", region(m, u=(0.2, 0.6), w=(0.8, 1))), ("HornR", "Top", region(m, u=(-0.6, -0.2), w=(0.8, 1))),
		("Pearl", "Top", region(m, u=(-0.22, 0.22), v=(-0.5, 0.1), w=(0.3, 0.65)) & _FOAM(m)), ("Lid", "Top", region(m, w=(0.6, 1))),
		("Jaw", "Front", region(m, v=(-0.6, 0.0), w=(0.28, 0.6)))], label="Pearlmaw")


@monster("Wreckhulk", 8000, role="boss")
def rig_wreckhulk(m):
	wood = (m.hue > 15) & (m.hue < 50) & (m.sat > 0.25) & (m.val < 0.75)
	return pieces(m, [("MastL", "Top", region(m, u=(0.12, 0.6), w=(0.62, 1))), ("MastR", "Top", region(m, u=(-0.6, -0.12), w=(0.62, 1))),
		("MastC", "Top", region(m, w=(0.62, 1))), ("Hull", "Top", region(m, w=(0.3, 0.62)) & wood)], label="Wreckhulk")


@monster("Whirlgut", 8000, role="boss")
def rig_whirlgut(m):
	foam = _FOAM(m)
	return pieces(m, [("CrestL", "Top", region(m, u=(0.1, 0.6), w=(0.68, 1))), ("CrestR", "Top", region(m, u=(-0.6, -0.1), w=(0.68, 1))),
		("CrestC", "Top", region(m, w=(0.68, 1))), ("FoamL", "Left", region(m, u=(0.2, 0.6), w=(0.08, 0.68)) & foam),
		("FoamR", "Right", region(m, u=(-0.6, -0.2), w=(0.08, 0.68)) & foam)], label="Whirlgut")


@monster("Abyssglob", 10000, role="worldboss")
def rig_abyssglob(m):
	kelp = _OLIVE(m)
	return pieces(m, [("Crown", "Top", region(m, w=(0.75, 1))), ("KelpL", "Left", region(m, u=(0.2, 0.6), w=(0.1, 0.75)) & kelp),
		("KelpR", "Right", region(m, u=(-0.6, -0.2), w=(0.1, 0.75)) & kelp),
		("Garland", "Top", region(m, u=(-0.4, 0.4), w=(0.3, 0.6)) & (m.hue > 30) & (m.hue < 60) & (m.sat < 0.45) & (m.val > 0.7))], label="Abyssglob")


# ---- Storm Peaks and Crystal Hollows (also +X exports: yaw -90)
_CLOUD = lambda m: (m.sat < 0.4) & (m.val > 0.55)
_COPPER = lambda m: (m.hue > 8) & (m.hue < 40) & (m.sat > 0.45) & (m.val > 0.3)
_GREEN = lambda m: (m.hue > 80) & (m.hue < 160) & (m.sat > 0.45) & (m.val > 0.5)


def _pair(m, name, parents, u, w, mask=None):
	"""Two specs for pieces(): <name>L (its left, u from `u` out) and <name>R, in height band w, on parents (left, right)."""
	ok = True if mask is None else mask
	return [(name + "L", parents[0], region(m, u=(u, 0.6), w=w) & ok), (name + "R", parents[1], region(m, u=(-0.6, -u), w=w) & ok)]


_TOP = ("Top", "Top")
_SIDES = ("Left", "Right")


@monster("Gustling", 3000)
def rig_gustling(m):
	return pieces(m, [("Wisp", "Top", region(m, v=(-0.1, 0.6), w=(0.45, 1)))], label="Gustling")  # the wind streaming back off its head


@monster("Voltblot", 3000)
def rig_voltblot(m):
	cu = _COPPER(m)
	return pieces(m, [("Spire", "Top", region(m, w=(0.72, 1)) & cu), ("Band", "Top", region(m, w=(0.2, 0.72)) & cu)], label="Voltblot")


@monster("Cragmote", 3000)
def rig_cragmote(m):
	return pieces(m, _pair(m, "Rock", _TOP, 0.0, (0.5, 1), (m.sat < 0.3) & (m.val > 0.3)), label="Cragmote")


@monster("Hailnip", 3000)
def rig_hailnip(m):
	return pieces(m, _pair(m, "Puff", _TOP, 0.0, (0.55, 1)), label="Hailnip")


@monster("Thunderhorn", 6000, role="miniboss")
def rig_thunderhorn(m):
	return pieces(m, _pair(m, "Horn", _TOP, 0.12, (0.7, 1)) + [("Mane", "Top", region(m, w=(0.45, 0.8)) & _CLOUD(m))], label="Thunderhorn")


@monster("Galeshroud", 6000, role="miniboss")
def rig_galeshroud(m):
	return pieces(m, _pair(m, "Feather", _TOP, 0.08, (0.8, 1)) + [("Hood", "Top", region(m, w=(0.45, 0.8)) & _CLOUD(m))]
		+ _pair(m, "Tatter", _SIDES, 0.25, (0.1, 0.6), _CLOUD(m)), label="Galeshroud")


@monster("Spirebrute", 8000, role="boss")
def rig_spirebrute(m):
	return pieces(m, [("Temple", "Top", region(m, u=(0.2, 0.6), w=(0.6, 1))), ("SpireC", "Top", region(m, u=(-0.12, 0.12), w=(0.68, 1))),
		("SpireL", "Top", region(m, u=(0.12, 0.2), w=(0.68, 1))), ("SpireR", "Top", region(m, u=(-0.6, -0.12), w=(0.68, 1))),
		("Banner", "Front", region(m, v=(-0.6, -0.1), w=(0.15, 0.5)) & ((m.hue < 20) | (m.hue > 340)) & (m.sat > 0.5))], label="Spirebrute")


@monster("Cyclongut", 8000, role="boss")
def rig_cyclongut(m):
	return pieces(m, _pair(m, "Wisp", _TOP, 0.15, (0.5, 1), _CLOUD(m)) + [("Mane", "Top", region(m, w=(0.6, 1)))], label="Cyclongut")


@monster("Tempestglob", 10000, role="worldboss")
def rig_tempestglob(m):
	return pieces(m, [("Crown", "Top", region(m, w=(0.72, 1))), ("Trim", "Top", region(m, w=(0.2, 0.72)) & _GOLD(m))]
		+ _pair(m, "Ruff", _SIDES, 0.2, (0.3, 0.7), _CLOUD(m)), label="Tempestglob")


@monster("Sparkguard", 6000, role="miniboss")
def rig_sparkguard(m):
	return pieces(m, [("Crest", "Top", region(m, w=(0.7, 1)))] + _pair(m, "Cloud", _SIDES, 0.2, (0.2, 0.6), _CLOUD(m)), label="Sparkguard")


@monster("Rodbearer", 6000, role="miniboss")
def rig_rodbearer(m):
	pole = ((m.val < 0.4) & (m.sat < 0.5)) | _GOLD(m)
	return pieces(m, [("Trident", "Top", region(m, w=(0.78, 1))), ("Staff", "Front", region(m, v=(-0.7, 0.0), w=(0.15, 0.78)) & pole)]
		+ _pair(m, "Cloud", _SIDES, 0.15, (0.15, 0.6), _CLOUD(m)), label="Rodbearer")


@monster("Cloudherald", 6000, role="miniboss")
def rig_cloudherald(m):
	return pieces(m, [("Horn", "Right", region(m, u=(-0.6, -0.2), w=(0.15, 0.6)) & _GOLD(m)), ("Crown", "Top", region(m, w=(0.65, 1)) & _GOLD(m))]
		+ _pair(m, "Cloud", _TOP, 0.1, (0.45, 0.85), _CLOUD(m)), label="Cloudherald")


@monster("Shardling", 3000)
def rig_shardling(m):
	return pieces(m, _pair(m, "Crystal", _TOP, 0.0, (0.5, 1), _GREEN(m)), label="Shardling")


@monster("Lanternmite", 3000)
def rig_lanternmite(m):
	return pieces(m, [("Handle", "Top", region(m, w=(0.88, 1))), ("Lantern", "Top", region(m, w=(0.5, 0.88)))], label="Lanternmite")


@monster("Geodebulk", 3000)
def rig_geodebulk(m):
	return pieces(m, _pair(m, "Shell", _TOP, 0.0, (0.4, 1), (m.sat < 0.4) & (m.val > 0.4)), label="Geodebulk")


@monster("Glintgrub", 3000)
def rig_glintgrub(m):
	return pieces(m, [("SackMouth", "Top", region(m, w=(0.75, 1))), ("Sack", "Top", region(m, w=(0.4, 0.75)) & _BROWN(m))], label="Glintgrub")


@monster("Prismjaw", 6000, role="miniboss")
def rig_prismjaw(m):
	return pieces(m, _pair(m, "Horn", _TOP, 0.15, (0.7, 1)) + [("Jaw", "Front", region(m, v=(-0.6, -0.1), w=(0.1, 0.4)))], label="Prismjaw")


@monster("Minecrusher", 6000, role="miniboss")
def rig_minecrusher(m):
	return pieces(m, _pair(m, "Pick", _TOP, 0.1, (0.7, 1)) + [("Helm", "Top", region(m, w=(0.55, 1)))] + _pair(m, "Wheel", _SIDES, 0.25, (0.0, 0.4)), label="Minecrusher")


@monster("Veinmaw", 8000, role="boss")
def rig_veinmaw(m):
	return pieces(m, [("SpikeL", "Top", region(m, u=(0.1, 0.6), w=(0.7, 1))), ("SpikeR", "Top", region(m, u=(-0.6, -0.1), w=(0.7, 1))),
		("SpikeC", "Top", region(m, w=(0.7, 1))), ("Jaw", "Front", region(m, v=(-0.6, -0.1), w=(0.1, 0.4))),
		("Crust", "Top", region(m, w=(0.4, 0.7)) & (m.sat < 0.4))], label="Veinmaw")


@monster("Lumenhusk", 8000, role="boss")
def rig_lumenhusk(m):
	return pieces(m, [("CrysL", "Top", region(m, u=(0.1, 0.6), w=(0.7, 1))), ("CrysR", "Top", region(m, u=(-0.6, -0.1), w=(0.7, 1))),
		("CrysC", "Top", region(m, w=(0.7, 1)))] + _pair(m, "Mush", _SIDES, 0.25, (0.2, 0.6)), label="Lumenhusk")


@monster("Prismglob", 10000, role="worldboss")
def rig_prismglob(m):
	return pieces(m, [("Crown", "Top", region(m, w=(0.75, 1)))] + _pair(m, "Shoulder", _SIDES, 0.28, (0.2, 0.65)), label="Prismglob")


@monster("Gemwarden", 6000, role="miniboss")
def rig_gemwarden(m):
	return pieces(m, [("Crown", "Top", region(m, w=(0.65, 1)))] + _pair(m, "Shoulder", _SIDES, 0.28, (0.15, 0.65)), label="Gemwarden")


# ---------------------------------------------------------------- motions
def v2_motion(names, hop=0.06, heavy=1.3, depth=0.03, sway=0.02, ph=0.6, spread=(), chain=1, slow=1.0, jaws=(), alt=(), spin=()):
	"""The five actions for a monster whose parts are `names` (in chain or place order: part k lags k steps behind the jelly).
	Every attack is the same lunge (peak 0.52 s times slow: a boss is slower), its reach growing with the monster's height;
	jaws: parts that open (a Jaw, a Grate) while it gathers. spread: parts on a Body-child that must follow the cage's squash outward
	(a rim round the foot), by the same rule as the equator bones. chain: the parts are bones of one chain, whose turns and
	moves add up from bone to bone, so the attack's share for each is divided by it. alt: parts that step half a stride
	behind the rest (a leg, an arm swinging against it). spin: parts that turn about their own axis (a ring), the odd
	ones the other way."""

	def each(fn):
		d = {}
		for k, n in enumerate(names):
			d.update(fn(n, k))
		return d

	def mo(r):
		H, Ti, idle, Tm, move, Th, hit, Td, die = std(r, hop, heavy, depth)

		def turn(d, f):
			for k, n in enumerate(spin):
				d[n + ".spin"] = (1 if k % 2 == 0 else -1) * f
			return d

		def p_idle(t, c):
			return turn(each(lambda n, k: {n + ".z": 0.2 * H * (c["squash"] - ch(idle, t, "squash", 0.2, Ti)), n + ".p": sway * math.sin(math.pi * t - 1.3 - ph * k)}), TAU * t / Ti)

		def p_move(t, c):
			def one(n, k):
				u = (t + (0.5 * Tm if n in alt else 0.0)) % Tm
				return {n + ".z": 0.4 * (ch(move, t, "lift", 0.06, Tm) - c["lift"]) + ring(u, 0.68 + 0.02 * k, -0.05, 6, 0.3) + ring(u + Tm, 0.68 + 0.02 * k, -0.05, 6, 0.3),
					n + ".p": ring(u, 0.7 + 0.02 * k, 0.06, 7, 0.3) + ring(u + Tm, 0.7 + 0.02 * k, 0.06, 7, 0.3)}
			return turn(each(one), 2 * TAU * t / Tm)

		sc = max(1.0, H / 3.8) ** 0.7  # a bigger body lunges farther and moves its parts farther
		pk = 0.52 * slow

		def attack(t):
			u = t / slow
			return C(fwd=sc * keys(u, [(0, 0), (0.3, 0.3), (0.4, 0.3), (0.52, -1.2), (0.64, -1.1), (1.0, 0)]),
				squash=keys(u, [(0, 0), (0.3, 0.2), (0.45, -0.1), (0.54, 0.12), (0.72, 0)]) + ring(u, 0.54, 0.05, 3, 0.4),
				pitch=keys(u, [(0, 0), (0.3, -0.12), (0.52, 0.2), (1.0, 0)])), {}

		def p_attack(t, c):
			d = each(lambda n, k: {n + ".f": 0.5 / chain * (ch(attack, t, "fwd", 0.06 + 0.03 * k) - c["fwd"]), n + ".p": ring(t / slow, 0.52 + 0.02 * k, 0.1 / chain, 5, 0.3),
				n + ".z": sc * ring(t / slow, 0.52 + 0.02 * k, -0.08 / chain, 6, 0.3)})
			for n in jaws:  # the jaw drops as the body gathers, snaps shut at the blow
				d[n + ".p"] += 0.5 * keys(t / slow, [(0, 0), (0.3, 1), (0.5, 1), (0.6, -0.1), (0.75, 0)])
			return turn(d, 2 * TAU * sstep(0.05 * slow, slow, t))

		def p_hit(t, c):
			e = _end(t)
			return turn(each(lambda n, k: {n + ".r": ring(t, 0.02 * k, 0.06, 10, 0.2) * e, n + ".p": ring(t, 0.02 + 0.02 * k, 0.05, 9, 0.2) * e, n + ".z": sc * 0.05 * hump(t, 0, 0.2)}), 0.4 * hump(t, 0, 0.4))

		def p_die(t, c):
			d = each(lambda n, k: {n + ".p": keys(t, [(0, 0), (1.1, 0.15)]), n + ".r": keys(t, [(0, 0), (1.1, -0.1)]), n + ".z": sc * keys(t, [(0, 0), (0.15, 0.08), (1.1, -0.3)])})
			for n in jaws:
				d[n + ".p"] += keys(t, [(0, 0), (0.2, 0.3), (1.1, 0.4)])
			return turn(d, 1.2 * sstep(0, 1.1, t))

		def follow(p):
			def f(t, c):
				d = p(t, c)
				g = r["g"]
				for n in spread:
					d[n + ".o"] = 0.45 * g["ext"]["Front"] * c["squash"]
					d[n + ".z"] = d.get(n + ".z", 0.0) - 0.4 * c["squash"] * (g["zeq"] - 0.25 * g["Hj"])
				return d
			return f

		return _A(Ti, idle, follow(p_idle), Tm, move, follow(p_move), slow, attack, follow(p_attack), Th, hit, follow(p_hit), Td, die, follow(p_die)), pk

	return mo


def v2_extremes(names):
	return [("parts jolt", C(squash=0.2), {n + k: v for n in names for k, v in ((".z", -0.08), (".p", 0.1))}),
		("parts lean", C(), {n + k: v for n in names for k, v in ((".p", 0.15), (".r", -0.1))}),
		("parts rattle", C(), {n + k: v for n in names for k, v in ((".r", 0.05), (".p", 0.04), (".z", 0.05))})]


V2 = dict(
	Cindergob=(["Ridge"], {}),
	Sleetgrip=(["Crest1", "Crest2"], dict(hop=0.1, heavy=1.0, depth=0.04, chain=2)),
	Sporepop=(["CapR", "CapC", "CapL"], dict(hop=0.2, heavy=0.9, depth=0.05, sway=0.04)),
	Bristlegoop=(["LobeL", "LobeR", "Bristles"], dict(hop=0.08, heavy=1.0, depth=0.04)),
	Vineclot=(["Hood1", "Hood2"], dict(hop=0.08, heavy=1.2, depth=0.04, sway=0.03, chain=2)),
	Mucogrip=(["Cap", "RimF", "RimB", "RimL", "RimR"], dict(hop=0.05, heavy=1.4, depth=0.035, spread=("RimF", "RimB", "RimL", "RimR"))),
	Slagspawn=(["LobeL", "LobeR"], dict(hop=0.08, heavy=1.1, depth=0.04)),
	Hailburst=(["Spike", "WedgeL", "WedgeR"], dict(hop=0.2, heavy=0.9, depth=0.05, sway=0.03)),
	Mossgorge=(["HornL", "HornR", "Jaw"], dict(hop=0.06, heavy=1.3, depth=0.035, slow=1.2, jaws=("Jaw",))),
	Duskglob=(["HornL", "HornR", "BulbL", "BulbR"], dict(hop=0.06, heavy=1.2, depth=0.035, sway=0.03, slow=1.2)),
	Emberclot=(["HornL", "HornR", "Plates"], dict(hop=0.06, heavy=1.3, depth=0.035, slow=1.2)),
	Glazeglut=(["HornL", "HornR", "Jaw"], dict(hop=0.06, heavy=1.3, depth=0.035, slow=1.2, jaws=("Jaw",))),
	Thornmaw=(["CrownL", "CrownC", "CrownR", "Bark"], dict(hop=0.05, heavy=1.5, depth=0.03, slow=1.5)),
	Veilgullet=(["CapL", "CapC", "CapR", "VeilL", "VeilR"], dict(hop=0.05, heavy=1.5, depth=0.03, sway=0.03, slow=1.5)),
	Cruciblob=(["Crown", "ShoulderL", "ShoulderR", "Grate"], dict(hop=0.05, heavy=1.5, depth=0.03, slow=1.5, jaws=("Grate",))),
	Glaciergut=(["CrownL", "CrownC", "CrownR", "Jaw", "RidgeL", "RidgeR"], dict(hop=0.05, heavy=1.5, depth=0.03, slow=1.5, jaws=("Jaw",))),
	KingGoo=(["Crown", "ArmL", "ArmR", "Collar"], dict(hop=0.04, heavy=1.6, depth=0.03, sway=0.03, slow=1.8)),
	QueenNyx=(["TendrilL", "TendrilR", "Moon"], dict(hop=0.04, heavy=1.6, depth=0.03, sway=0.07, slow=1.8)),
	RoyalLancer=(["Crown", "Shield", "Spear"], dict(hop=0.06, heavy=1.2, depth=0.035, slow=1.2)),
	GemstoneGolem=(["ArmL", "ArmR", "LegL", "LegR", "Crest"], dict(hop=0.05, heavy=1.4, depth=0.03, slow=1.2, alt=("ArmL", "LegR"))),
	RingKeeper=(["Ring1", "Ring2"], dict(hop=0.08, heavy=1.1, depth=0.04, spin=("Ring1", "Ring2"))),
	Barnaclump=(["ShellL", "ShellR"], dict(hop=0.05, heavy=1.3, depth=0.035)),
	Inkspurt=(["Fin", "Spout"], dict(hop=0.1, heavy=1.0, depth=0.04, sway=0.04, jaws=("Spout",))),
	Driftglow=(["Cap", "RimF", "RimB", "RimL", "RimR"], dict(hop=0.1, heavy=0.9, depth=0.04, spread=("RimF", "RimB", "RimL", "RimR"))),
	Coralcrag=(["CoralL", "CoralR"], dict(hop=0.06, heavy=1.1, depth=0.04, sway=0.03)),
	Kelpgorge=(["HornL", "HornR", "KelpL", "KelpR"], dict(hop=0.06, heavy=1.3, depth=0.035, sway=0.04, slow=1.2)),
	Pearlmaw=(["HornL", "HornR", "Pearl", "Lid", "Jaw"], dict(hop=0.05, heavy=1.4, depth=0.03, slow=1.2, jaws=("Jaw",))),
	Wreckhulk=(["MastL", "MastC", "MastR", "Hull"], dict(hop=0.05, heavy=1.5, depth=0.03, slow=1.5)),
	Whirlgut=(["CrestL", "CrestC", "CrestR", "FoamL", "FoamR"], dict(hop=0.05, heavy=1.4, depth=0.03, sway=0.04, slow=1.5)),
	Abyssglob=(["Crown", "KelpL", "KelpR", "Garland"], dict(hop=0.04, heavy=1.6, depth=0.03, sway=0.04, slow=1.8)),
	Gustling=(["Wisp"], dict(hop=0.1, heavy=0.9, depth=0.04, sway=0.05)),
	Voltblot=(["Spire", "Band"], dict(hop=0.08, heavy=1.1, depth=0.04, sway=0.03)),
	Cragmote=(["RockL", "RockR"], dict(hop=0.05, heavy=1.4, depth=0.035)),
	Hailnip=(["PuffL", "PuffR"], dict(hop=0.1, heavy=0.9, depth=0.04, sway=0.04)),
	Thunderhorn=(["HornL", "HornR", "Mane"], dict(hop=0.06, heavy=1.3, depth=0.035, slow=1.2)),
	Galeshroud=(["FeatherL", "FeatherR", "Hood", "TatterL", "TatterR"], dict(hop=0.08, heavy=1.0, depth=0.035, sway=0.05, slow=1.2)),
	Spirebrute=(["Temple", "SpireC", "SpireL", "SpireR", "Banner"], dict(hop=0.05, heavy=1.5, depth=0.03, slow=1.5)),
	Cyclongut=(["WispL", "WispR", "Mane"], dict(hop=0.06, heavy=1.3, depth=0.03, sway=0.05, slow=1.5)),
	Tempestglob=(["Crown", "Trim", "RuffL", "RuffR"], dict(hop=0.04, heavy=1.6, depth=0.03, sway=0.03, slow=1.8)),
	Sparkguard=(["Crest", "CloudL", "CloudR"], dict(hop=0.06, heavy=1.2, depth=0.035, sway=0.03, slow=1.2)),
	Rodbearer=(["Trident", "Staff", "CloudL", "CloudR"], dict(hop=0.05, heavy=1.2, depth=0.035, sway=0.03, slow=1.2)),
	Cloudherald=(["Horn", "Crown", "CloudL", "CloudR"], dict(hop=0.05, heavy=1.3, depth=0.035, sway=0.03, slow=1.2)),
	Shardling=(["CrystalL", "CrystalR"], dict(hop=0.08, heavy=1.1, depth=0.04)),
	Lanternmite=(["Handle", "Lantern"], dict(hop=0.1, heavy=0.9, depth=0.04, sway=0.05)),
	Geodebulk=(["ShellL", "ShellR"], dict(hop=0.05, heavy=1.4, depth=0.035)),
	Glintgrub=(["SackMouth", "Sack"], dict(hop=0.06, heavy=1.2, depth=0.04, sway=0.03)),
	Prismjaw=(["HornL", "HornR", "Jaw"], dict(hop=0.06, heavy=1.3, depth=0.035, slow=1.2, jaws=("Jaw",))),
	Minecrusher=(["PickL", "PickR", "Helm", "WheelL", "WheelR"], dict(hop=0.05, heavy=1.4, depth=0.03, slow=1.2, alt=("PickL",))),
	Veinmaw=(["SpikeL", "SpikeC", "SpikeR", "Jaw", "Crust"], dict(hop=0.05, heavy=1.5, depth=0.03, slow=1.5, jaws=("Jaw",))),
	Lumenhusk=(["CrysL", "CrysC", "CrysR", "MushL", "MushR"], dict(hop=0.05, heavy=1.5, depth=0.03, sway=0.03, slow=1.5)),
	Prismglob=(["Crown", "ShoulderL", "ShoulderR"], dict(hop=0.04, heavy=1.6, depth=0.03, slow=1.8)),
	Gemwarden=(["Crown", "ShoulderL", "ShoulderR"], dict(hop=0.05, heavy=1.3, depth=0.035, slow=1.2)),
)
for _n, (_parts, _kw) in V2.items():
	MOTION_FNS[_n] = v2_motion(_parts, **_kw)
	EXTREMES[_n] = v2_extremes(_parts)
