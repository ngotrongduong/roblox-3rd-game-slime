# The monster slimes' fight actions after the first five (docs/fights/MOTION.md, "Monster clips"): Cast, Charge, Leap,
# Land, Dodge, Knockdown, GetUp, Stagger, Roar. Baked in memory onto the rigs of <region>_rigged.blend by
# tools/blender/monster_clips.py (and the previews of monster_clip_previews.py); the .blend is never saved, so the mesh,
# bones, skin and rest pose the game already loads stay exactly as tools/blender/monster_rig.py made them.
# Same style as monster_rig.py: every action is a function of time. The jelly moves by its cage (Body, Top, Front, Back,
# Left, Right, Mid: the same rule as monster_rig.cage_pose, since Bone.Transform has no scale); every other bone (horns,
# jaws, arms, wings, spines) moves by blends of its OWN poses taken from the monster's own actions (the wind-up and the
# blow of its Attack, the flinch of its Hit, the slump at the end of its Die), each part a little behind its parent, so
# every body keeps the joints and the range its rig was built for. The Root never moves and nothing travels: the game
# moves the root (FightMoves).
import math
from mathutils import Vector, Quaternion

FPS = 30
TAU = 2 * math.pi
# name -> (seconds, loops)
NEW = {
	"Cast": (0.8, False),
	"Charge": (1.0, True),
	"Leap": (0.6, False),
	"Land": (0.5, False),
	"Dodge": (0.4, False),
	"Knockdown": (0.7, False),
	"GetUp": (0.8, False),
	"Stagger": (0.7, False),
	"Roar": (1.2, False),
}
CAGE = ("Body", "Top", "Front", "Back", "Left", "Right", "Mid")
DIRS = dict(Front=(0, -1, 0), Back=(0, 1, 0), Left=(1, 0, 0), Right=(-1, 0, 0))
LAG = 0.035  # seconds each part trails its parent: the follow-through


def clamp(x, a=0.0, b=1.0):
	return a if x < a else b if x > b else x


def sstep(a, b, x):
	t = clamp((x - a) / (b - a))
	return t * t * (3 - 2 * t)


def keys(t, ks):
	"""Smooth (zero slope at each key) interpolation through [(time, value), ...]."""
	if t <= ks[0][0]:
		return ks[0][1]
	for (t0, v0), (t1, v1) in zip(ks, ks[1:]):
		if t <= t1:
			return v0 + (v1 - v0) * sstep(t0, t1, t)
	return ks[-1][1]


def ring(t, t0, amp, f, z):
	"""A damped spring set ringing at t0: overshoot and settle."""
	if t <= t0:
		return 0.0
	u = t - t0
	w = TAU * f
	return amp * math.exp(-z * w * u) * math.sin(w * math.sqrt(1 - z * z) * u)


def settle(t, t0, amp, f, z):
	"""A damped spring let go at t0 from amp: swings through 0 and settles."""
	if t <= t0:
		return amp
	u = t - t0
	w = TAU * f
	wd = w * math.sqrt(1 - z * z)
	return amp * math.exp(-z * w * u) * (math.cos(wd * u) + z / math.sqrt(1 - z * z) * math.sin(wd * u))


def hump(t, a, b):
	if t <= a or t >= b:
		return 0.0
	return math.sin(math.pi * (t - a) / (b - a)) ** 2


def qaxis(axis, ang):
	return Quaternion(Vector(axis).normalized(), ang)


def qeul(x=0.0, y=0.0, z=0.0):
	return qaxis((0, 0, 1), z) @ qaxis((0, 1, 0), y) @ qaxis((1, 0, 0), x)


def rotvec(q):
	if q.w < 0:
		q = -q
	s = math.sqrt(max(0.0, 1 - q.w * q.w))
	if s < 1e-9:
		return Vector((0, 0, 0))
	return Vector((q.x, q.y, q.z)) / s * 2 * math.acos(min(1.0, q.w))


def from_rotvec(v):
	a = v.length
	return Quaternion() if a < 1e-9 else Quaternion(v / a, a)


# ---------------------------------------------------------------- the actions
# Channels as in monster_rig.py (lift, fwd, side in fractions of the height; squash, swell; pitch > 0 leans forward,
# roll > 0 tips the top toward +x, yaw), and new ones: tip, the whole body turned rigidly about the point it rolls on
# (< 0 falls on its back), head, the top pushed forward (a fraction of the cage's height), and the parts' blends wind,
# strike, flinch, limp (0..1 of each own pose).
KEYS = ("lift", "fwd", "side", "squash", "swell", "pitch", "roll", "yaw", "tip", "head", "wind", "strike", "flinch", "limp")


def Z(**k):
	return {n: k.get(n, 0.0) for n in KEYS}


def end(t, T, d=0.12):
	return 1 - sstep(T - d, T, t)


def cast(t):
	"""Rear back, gather, then push forward and up (a skill, a heal)."""
	T = 0.8
	return Z(
		squash=keys(t, [(0, 0), (0.22, 0.28), (0.4, -0.3), (0.56, -0.12), (0.8, 0)]) + ring(t, 0.56, 0.08, 3.0, 0.4) * end(t, T),
		swell=0.15 * hump(t, 0.3, 0.72),
		pitch=keys(t, [(0, 0), (0.22, -0.32), (0.4, 0.28), (0.6, 0.12), (0.8, 0)]),
		head=keys(t, [(0, 0), (0.22, -0.05), (0.42, 0.15), (0.65, 0.08), (0.8, 0)]),
		wind=keys(t, [(0, 0), (0.22, 1), (0.38, 0)]),
		strike=keys(t, [(0.25, 0), (0.42, 1), (0.6, 0.8), (0.8, 0)]),
	)


def charge(t):
	"""A loop of gathering: low, swollen, trembling (whole cycles in one second, so it joins)."""
	w = TAU * t
	return Z(
		squash=0.18 + 0.05 * math.sin(w) + 0.02 * math.sin(13 * w),
		swell=0.12 + 0.06 * math.sin(2 * w),
		pitch=-0.12 + 0.03 * math.sin(w),
		roll=0.035 * math.sin(9 * w),
		yaw=0.02 * math.sin(7 * w),
		side=0.006 * math.sin(11 * w),
		wind=0.85 + 0.1 * math.sin(w) + 0.06 * math.sin(13 * w),
	)


LEAP_END = dict(squash=0.18, pitch=0.15, wind=0.6)


def leap(t):
	"""Crouch, launch (stretched), tucked in the air; it ends tucked for Land."""
	return Z(
		squash=keys(t, [(0, 0), (0.16, 0.4), (0.26, -0.4), (0.38, -0.1), (0.5, LEAP_END["squash"])]),
		pitch=keys(t, [(0, 0), (0.16, 0.22), (0.26, -0.1), (0.45, LEAP_END["pitch"])]),
		swell=-0.06 * hump(t, 0.2, 0.4),
		wind=keys(t, [(0, 0), (0.16, 0.8), (0.26, 0.1), (0.5, LEAP_END["wind"])]),
		strike=0.5 * hump(t, 0.2, 0.36),
	)


def land(t):
	"""From Leap's tuck: a heavy squash, a rebound and a settle."""
	T = 0.5
	return Z(
		squash=keys(t, [(0, LEAP_END["squash"]), (0.07, 0.55), (0.2, -0.12), (0.32, 0.08), (0.5, 0)]),
		swell=0.12 * hump(t, 0.0, 0.25),
		pitch=keys(t, [(0, LEAP_END["pitch"]), (0.07, 0.3), (0.25, -0.08), (0.5, 0)]) + ring(t, 0.25, 0.04, 3.0, 0.4) * end(t, T),
		wind=keys(t, [(0, LEAP_END["wind"]), (0.07, 0)]),
		flinch=keys(t, [(0, 0), (0.08, 0.7), (0.35, 0)]),
	)


def dodge(t):
	"""A duck and a lean to its left (+x): the game mirrors the root move."""
	return Z(
		roll=keys(t, [(0, 0), (0.12, 0.5), (0.22, 0.4), (0.4, 0)]),
		side=keys(t, [(0, 0), (0.12, 0.1), (0.25, 0.08), (0.4, 0)]),
		squash=keys(t, [(0, 0), (0.1, 0.3), (0.22, 0.2), (0.4, 0)]),
		pitch=-0.08 * hump(t, 0.0, 0.35),
		yaw=0.15 * hump(t, 0.0, 0.38),
		flinch=0.5 * hump(t, 0.0, 0.35),
	)


def knockdown(t):
	"""Thrown back onto its back, a bounce, lying limp (held: the clip ends lying)."""
	return Z(
		tip=keys(t, [(0, 0), (0.08, -0.15), (0.4, -1.5)]) + ring(t, 0.4, 0.15, 3.0, 0.35),
		pitch=keys(t, [(0, 0), (0.08, -0.3), (0.4, 0.1), (0.7, 0.05)]),
		squash=ring(t, 0.4, 0.35, 3.5, 0.35) + keys(t, [(0, 0), (0.1, -0.1), (0.4, 0.1)]),
		flinch=keys(t, [(0, 0), (0.08, 1), (0.35, 0.3), (0.7, 0)]),
		limp=keys(t, [(0.3, 0), (0.55, 1)]),
		lift=-keys(t, [(0, 0), (0.4, 1)]),  # in hovers: a flyer falls to the ground
	)


K_END = knockdown(NEW["Knockdown"][0])


def getup(t):
	"""From Knockdown's last pose: rock back for a swing, roll up onto its base, overshoot and settle."""
	K = K_END
	return Z(
		tip=keys(t, [(0, K["tip"]), (0.18, K["tip"] - 0.12), (0.5, 0.12), (0.62, -0.05), (0.8, 0)]),
		squash=keys(t, [(0, K["squash"]), (0.18, 0.2), (0.4, -0.15), (0.55, 0.3), (0.7, -0.05), (0.8, 0)]),
		pitch=keys(t, [(0, K["pitch"]), (0.18, 0.25), (0.45, -0.1), (0.6, 0.12), (0.8, 0)]),
		limp=keys(t, [(0, K["limp"]), (0.3, 0.2), (0.5, 0)]),
		wind=keys(t, [(0.15, 0), (0.32, 0.8), (0.52, 0)]),
		lift=keys(t, [(0, K["lift"]), (0.45, K["lift"]), (0.8, 0)]),
	)


def stagger(t):
	"""A heavy blow: thrown back, then rocking off balance round both axes and back."""
	T = 0.7
	e = end(t, T, 0.15)
	return Z(
		pitch=(-0.4 * sstep(0, 0.1, t) if t < 0.1 else settle(t, 0.1, -0.4, 1.6, 0.3)) * e,
		roll=ring(t, 0.12, 0.35, 1.4, 0.25) * e,
		side=ring(t, 0.12, 0.06, 1.4, 0.25) * e,
		yaw=ring(t, 0.1, 0.15, 1.2, 0.3) * e,
		squash=ring(t, 0.05, 0.25, 3.0, 0.35) * e + 0.1 * hump(t, 0.3, 0.5),
		flinch=keys(t, [(0, 0), (0.08, 1), (0.5, 0.2), (0.7, 0)]),
		limp=0.3 * hump(t, 0.2, 0.6),
	)


def roar(t):
	"""Draw in, then chest out and head forward with a shaking hold (a taunt, a win)."""
	shake = hump(t, 0.42, 1.0) * math.sin(TAU * 14 * t)
	return Z(
		squash=keys(t, [(0, 0), (0.25, 0.25), (0.42, -0.22), (0.95, -0.15), (1.2, 0)]) + 0.03 * shake,
		swell=keys(t, [(0, 0), (0.25, 0.05), (0.42, 0.25), (0.95, 0.2), (1.2, 0)]),
		pitch=keys(t, [(0, 0), (0.25, 0.2), (0.42, -0.3), (0.95, -0.25), (1.2, 0)]),
		head=keys(t, [(0, 0), (0.25, -0.05), (0.45, 0.22), (0.95, 0.2), (1.2, 0)]),
		roll=0.03 * shake,
		wind=keys(t, [(0, 0), (0.25, 0.8), (0.42, 0)]),
		strike=keys(t, [(0.25, 0), (0.45, 1), (0.95, 1), (1.2, 0)]) + 0.1 * shake,
	)


FNS = dict(Cast=cast, Charge=charge, Leap=leap, Land=land, Dodge=dodge, Knockdown=knockdown, GetUp=getup, Stagger=stagger, Roar=roar)


# ---------------------------------------------------------------- the body
class Body:
	"""One rig measured from its rest bones and its mesh (the same numbers monster_rig.cage measured)."""

	def __init__(self, rig, ob, spec, scene):
		self.rig = rig
		self.hover = float(spec["hover"])
		self.heads = {b.name: b.head_local.copy() for b in rig.data.bones}
		cos = [v.co for v in ob.data.vertices]
		self.lo = Vector([min(c[i] for c in cos) for i in range(3)])
		self.hi = Vector([max(c[i] for c in cos) for i in range(3)])
		self.H = self.hi.z
		h = self.heads
		self.cage = "Top" in h
		self.cx, self.cy = h["Body"].x, h["Body"].y
		if self.cage:
			self.zeq = h["Front"].z
			eq = Vector((self.cx, self.cy, self.zeq))
			self.ext = {k: (h[k] - eq).length / 0.75 for k in DIRS}
			self.Ht = h["Top"].z - h["Body"].z
			self.Hb = self.zeq - h["Body"].z
			# lying on its back it rolls on its back's curve: a turn about the middle at the back's own reach puts the
			# back on the floor
			self.pivot = Vector((self.cx, self.cy, self.ext["Back"]))
			self.tip_axis = (1, 0, 0)
		else:
			# a spine body (a long crawler) rolls over on its side about its long axis
			half = (self.hi.x - self.lo.x) / 2
			self.pivot = Vector((self.cx, self.cy, half))
			self.tip_axis = (0, 1, 0)
		self.parts = [b.name for b in rig.data.bones if b.name not in CAGE and b.name != "Root"]
		depth = {}
		for b in rig.data.bones:
			depth[b.name] = 0 if b.parent is None or b.parent.name in CAGE or b.parent.name == "Root" else depth[b.parent.name] + 1
		self.depth = depth
		self.refs = self.own_poses(spec, scene)

	def own_poses(self, spec, scene):
		"""Each part's own poses (its local move and turn) at the telling moments of its own actions."""
		rig = self.rig
		peak = float(spec.get("peak", 0.5))
		at = dict(wind=("Attack", 0.55 * peak), strike=("Attack", peak), flinch=("Hit", 0.08), limp=("Die", spec["actions"]["Die"][0]))
		ad = rig.animation_data or rig.animation_data_create()
		import bpy

		refs = {}
		for key, (an, sec) in at.items():
			act = bpy.data.actions[f"{rig.name[:-3]}_{an}"]
			ad.action = act
			if hasattr(ad, "action_slot") and len(act.slots):
				ad.action_slot = act.slots[0]
			scene.frame_set(int(round(sec * FPS)))
			refs[key] = {n: (rig.pose.bones[n].location.copy(), rotvec(rig.pose.bones[n].rotation_quaternion.normalized())) for n in self.parts}
		ad.action = None
		return refs

	def pose(self, fn, t, loop=None):
		"""Every bone's move (bone-local, as Blender keys it) at t; loop: the period, so a part's lag wraps round."""
		c = fn(t)
		h = self.heads
		out = {}
		# the Body: its own lean at its head, then the rigid tip about the pivot, then the shifts and the hover in world axes
		q = qeul(0.35 * c["pitch"], 0.35 * c["roll"], c["yaw"])
		R = qaxis(self.tip_axis, c["tip"])
		hb = h["Body"]
		lift = c["lift"] * self.hover if c["lift"] < 0 else c["lift"] * self.H
		loc = self.pivot + R @ (hb - self.pivot) - hb + Vector((c["side"] * self.H, c["fwd"] * self.H, lift + self.hover))
		out["Body"] = (loc, R @ q)
		sq, sw = c["squash"], c["swell"]
		if self.cage:
			Ht, Hb = self.Ht, self.Hb
			out["Top"] = (Vector((0.4 * c["roll"] * Ht, (-0.4 * c["pitch"] - c["head"]) * Ht, (-0.9 * sq + 0.5 * sw) * Ht)), qeul(0.65 * c["pitch"], 0.65 * c["roll"], 0))
			if "Mid" in h:
				out["Mid"] = (Vector((0.2 * c["roll"] * Ht, (-0.2 * c["pitch"] - 0.5 * c["head"]) * Ht, (-0.45 * sq + 0.25 * sw) * Ht)), qeul(0.3 * c["pitch"], 0.3 * c["roll"], 0))
			for k, dv in DIRS.items():
				out[k] = (Vector(dv) * 0.45 * (sq + sw) * self.ext[k] + Vector((0, 0, -0.4 * sq * Hb)), Quaternion())
		local = {}
		for n, (l, qq) in out.items():
			Qm = self.rig.data.bones[n].matrix_local.to_3x3()
			Qi = Qm.inverted()
			local[n] = (Qi @ l, (Qi @ qq.to_matrix() @ Qm).to_quaternion())
		# the parts: blends of their own poses, each a little later than its parent
		for n in self.parts:
			tl = t - LAG * (1 + self.depth[n])
			cc = fn(tl % loop if loop else max(0.0, tl))
			loc, rv = Vector(), Vector()
			for key in ("wind", "strike", "flinch", "limp"):
				w = cc[key]
				if w:
					l0, r0 = self.refs[key][n]
					loc += l0 * w
					rv += r0 * w
			if not self.cage and n.startswith("Spine"):  # a spine carries the squash (monster_rig.generic_move)
				Qm = self.rig.data.bones[n].matrix_local.to_3x3()
				if n == "Spine1":
					extra = Vector((0, 0, -0.3 * sq * self.H))
				else:
					prev = self.rig.data.bones[n].parent
					extra = (h[n] - h[prev.name]) * (-0.3 * sq)
				loc += Qm.inverted() @ extra
			local[n] = (loc, from_rotvec(rv))
		return local


def add_actions(rig, ob, spec, scene, only=None):
	"""Bakes the new actions as <Name>_<Action>; returns {action: (seconds, loops)}."""
	import bpy

	body = Body(rig, ob, spec, scene)
	ad = rig.animation_data or rig.animation_data_create()
	name = rig.name[:-3]
	for an, (T, loop) in NEW.items():
		if only and an not in only:
			continue
		old = bpy.data.actions.get(f"{name}_{an}")
		if old:
			bpy.data.actions.remove(old)
		act = bpy.data.actions.new(f"{name}_{an}")
		ad.action = act
		for pb in rig.pose.bones:
			pb.rotation_mode = "QUATERNION"
		N = int(round(T * FPS))
		for f in range(N + 1):
			p = body.pose(FNS[an], f / FPS, T if loop else None)
			for pb in rig.pose.bones:
				if pb.name == "Root":
					continue
				l, q = p.get(pb.name, (Vector(), Quaternion()))
				pb.location = l
				pb.rotation_quaternion = q
				pb.keyframe_insert("location", frame=f)
				pb.keyframe_insert("rotation_quaternion", frame=f)
	ad.action = None
	return dict(NEW)
