# The two Honor boards (Tripo image-to-3D models the owner made from art/concepts/honor_boards/*.webp), cleaned for the game:
# texture snapped to the reference picture's own palette with an edge-keeping majority filter (no colour bleeding, no baked
# light), the score panel one flat dark colour, decimated, 6.0 m tall (17.16 studs, 1 Blender unit = 1 stud), origin at the
# bottom centre, front -Y in Blender = -Z in Roblox (FBX axes as helm_export.py). Split into Body + Gold meshes sharing one
# texture (the orchestrator gives Gold a metal material). Writes art/models/honor_boards/<Name>.fbx + <Name>.png and
# review/<Name>_{raw,clean}_{front,threeq}.png beside the reference; prints a PANEL line in Roblox studs.
# Run: tools/blender/honor_boards.ps1 <Name>     (Name = HonorHatched or HonorMutations)
import bpy, bmesh, math, os, sys
import numpy as np
from mathutils import Matrix, Vector

NAME = sys.argv[sys.argv.index("--") + 1]
ROOT = "C:/Roblox 3rd game/art/models/honor_boards"
REF = "C:/Roblox 3rd game/art/concepts/honor_boards"
RAW = {  # which Tripo file is which (found by rendering both, round 0)
	"HonorHatched": ROOT + "/raw/tripo_convert_25bc18d0-ddab-4073-9edf-ae8829fe24d4.glb",
	"HonorMutations": ROOT + "/raw/tripo_convert_c1c6896a-15d3-4c39-b910-00fccd9414a0.glb",
}
REFPIC = {"HonorHatched": "tripo_hatched", "HonorMutations": "tripo_mutations"}
HEIGHT = 6.0 * 2.86  # 6.0 m board, 1 m = 2.86 studs
TRIS = 8000
TEX = 1024
K = 18  # palette size taken from the reference picture
LW = 0.35  # weight of lightness in the colour match
MERGE = 0.16  # palette colours closer than this (max channel) are one
# reference colours left out: shaded tan stone (d5ad85) pulled the cream egg and pillars to tan (round 2)
DROP = {"HonorHatched": ("d5ad85",)}
KT = 32  # colour classes found in the Tripo texture itself
SNAP = 0.08  # a class this close (max channel) to a reference colour takes that colour exactly
SAT = 1.1  # 1.2 turned the violet crystals magenta (round 3)
INK = 0.3
OUT = 2048  # final texture: the projected faces and emblems need it (round 4)
KR = 32  # colour groups of the projected reference
FRONT = 0.5  # faces whose normal points this much toward the front camera take the reference picture
CREAM = {"HonorHatched": (0xFB, 0xE9, 0xC3)}  # the reference's cream stone, measured on hatched.webp's pillars
WIN = 3  # majority filter window (texels at 1024)
PANEL = (0x2B, 0x21, 0x25)
os.makedirs(ROOT + "/review", exist_ok=True)

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene


def load_px(path):
	img = bpy.data.images.load(path)
	w, h = img.size
	a = np.array(img.pixels[:], dtype=np.float32).reshape(h, w, 4)
	return img, a


# --- import, join, weld, decimate, size --------------------------------------------------------
bpy.ops.import_scene.gltf(filepath=RAW[NAME])
meshes = [o for o in scene.objects if o.type == "MESH"]
bpy.ops.object.select_all(action="DESELECT")
for o in meshes:
	o.select_set(True)
bpy.context.view_layer.objects.active = meshes[0]
if len(meshes) > 1:
	bpy.ops.object.join()
ob = bpy.context.view_layer.objects.active
ob.parent = None
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
for o in list(scene.objects):
	if o != ob:
		bpy.data.objects.remove(o)
ob.name = ob.data.name = NAME
ob.data.calc_loop_triangles()
raw_tris = len(ob.data.loop_triangles)
vs = ob.data.vertices
lo = Vector(map(min, *[v.co for v in vs]))
hi = Vector(map(max, *[v.co for v in vs]))
s = HEIGHT / (hi.z - lo.z)
ob.data.transform(Matrix.Diagonal((s, s, s, 1)) @ Matrix.Translation(-Vector(((lo.x + hi.x) / 2, (lo.y + hi.y) / 2, lo.z))))

mat = ob.data.materials[0]
tex_node = next(n for n in mat.node_tree.nodes if n.type == "TEX_IMAGE" and any(l.to_socket.name == "Base Color" for l in n.outputs[0].links))
src = tex_node.image
print(f"RAW {NAME} tris={raw_tris} tex={src.size[0]}x{src.size[1]} mats={len(ob.data.materials)}")
for m in ob.data.materials[1:]:
	print("EXTRA MATERIAL", m.name)

# --- renders -----------------------------------------------------------------------------------
scene.render.engine = "BLENDER_WORKBENCH"
scene.display.shading.light = "FLAT"
scene.display.shading.color_type = "TEXTURE"
scene.view_settings.view_transform = "Standard"
scene.render.film_transparent = False
scene.world = bpy.data.worlds.new("w")
scene.world.color = (1, 1, 1)
scene.render.resolution_x = scene.render.resolution_y = 768
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
cam.data.type = "ORTHO"
cam.data.clip_end = 200
scene.collection.objects.link(cam)
scene.camera = cam


def shoot(tag):
	for view, yaw in (("front", 0.0), ("threeq", -35.0)):
		r = math.radians(yaw)
		d = Vector((math.sin(r), -math.cos(r), 0))
		cam.location = Vector((0, 0, HEIGHT / 2)) + d * 60
		cam.rotation_euler = (math.radians(90), 0, r)
		cam.data.ortho_scale = HEIGHT * 1.08
		out = f"{ROOT}/review/{NAME}_{tag}_{view}.png"
		scene.render.filepath = out
		bpy.ops.render.render(write_still=True)
		compose(out, f"{REF}/{REFPIC[NAME]}_{'front' if view == 'front' else 'three_quarter'}.png")


def compose(shot, refpath):
	a_img, a = load_px(shot)
	b_img, _ = load_px(refpath)
	b_img.scale(a.shape[1], a.shape[0])
	b = np.array(b_img.pixels[:], dtype=np.float32).reshape(a.shape[0], a.shape[1], 4)
	both = np.concatenate([b, a], axis=1)
	out = bpy.data.images.new("cmp", both.shape[1], both.shape[0])
	out.pixels[:] = both.ravel()
	out.filepath_raw = shot.replace(".png", "_cmp.png")
	out.file_format = "PNG"
	out.save()
	for i in (a_img, b_img, out):
		bpy.data.images.remove(i)


shoot("raw")

# --- decimate ----------------------------------------------------------------------------------
bm = bmesh.new()
bm.from_mesh(ob.data)
bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.0005)
bm.to_mesh(ob.data)
bm.free()
for _ in range(6):
	ob.data.calc_loop_triangles()
	n = len(ob.data.loop_triangles)
	if n <= TRIS:
		break
	mod = ob.modifiers.new("Cut", "DECIMATE")
	mod.ratio = TRIS / n * 0.98
	bpy.context.view_layer.objects.active = ob
	bpy.ops.object.modifier_apply(modifier=mod.name)
ob.data.calc_loop_triangles()

# --- the reference's front picture projected onto the front faces (round 4) ---------------------
def tris3():
	me = ob.data
	me.calc_loop_triangles()
	uv = me.uv_layers.active.data
	P = np.array([[me.vertices[v].co[:] for v in t.vertices] for t in me.loop_triangles], np.float32)
	U = np.array([[uv[l].uv[:] for l in t.loops] for t in me.loop_triangles], np.float32)
	N = np.array([t.normal[:] for t in me.loop_triangles], np.float32)
	return P, U, N


def raster(pts, fn, W, H, grow=0.0):
	# calls fn(rows, cols, barycentric weights) for every pixel centre inside the 2D triangle pts (3x2, pixel units)
	lo = np.floor(pts.min(0) - 1).astype(int)
	hi = np.ceil(pts.max(0) + 1).astype(int)
	lo = np.maximum(lo, 0)
	hi = np.minimum(hi, (W - 1, H - 1))
	if (hi < lo).any():
		return
	xs, ys = np.meshgrid(np.arange(lo[0], hi[0] + 1) + 0.5, np.arange(lo[1], hi[1] + 1) + 0.5)
	a, b, c = pts
	den = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1])
	if abs(den) < 1e-9:
		return
	w0 = ((b[1] - c[1]) * (xs - c[0]) + (c[0] - b[0]) * (ys - c[1])) / den
	w1 = ((c[1] - a[1]) * (xs - c[0]) + (a[0] - c[0]) * (ys - c[1])) / den
	w2 = 1 - w0 - w1
	m = (w0 >= -grow) & (w1 >= -grow) & (w2 >= -grow)
	if m.any():
		fn(ys[m].astype(int), xs[m].astype(int), np.stack([w0[m], w1[m], w2[m]], -1))


def project_front(base):
	S = base.shape[0]
	_, refpx = load_px(f"{REF}/{REFPIC[NAME]}_front.png")
	H, W = refpx.shape[:2]
	rgbR = refpx[..., :3]
	# page = near-white region reached from the border (cream and eye highlights inside stay)
	white = rgbR.min(-1) > 0.93
	if refpx[..., 3].min() < 0.5:
		white |= refpx[..., 3] < 0.5
	page = np.zeros_like(white)
	page[0, :] = page[-1, :] = page[:, 0] = page[:, -1] = True
	page &= white
	for _ in range(4000):
		g = page.copy()
		g[1:] |= page[:-1]
		g[:-1] |= page[1:]
		g[:, 1:] |= page[:, :-1]
		g[:, :-1] |= page[:, 1:]
		g &= white
		if (g == page).all():
			break
		page = g
	refmask = ~page
	# the model's front silhouette and depth at a working scale
	P, U, N = tris3()
	lo = P.reshape(-1, 3).min(0)
	hi = P.reshape(-1, 3).max(0)
	rr, cc = np.nonzero(refmask)
	# first guess: bounding boxes, uniform scale by height
	s0 = (rr.max() - rr.min() + 1) / (hi[2] - lo[2])
	ox0 = (cc.min() + cc.max() + 1) / 2 - s0 * (lo[0] + hi[0]) / 2
	oy0 = rr.min() - s0 * lo[2]
	D = 4  # fit on a quarter-size grid

	def silhouette(s, ox, oy, w, h, d):
		m = np.zeros((h, w), bool)

		def put(r, c, _):
			m[r, c] = True

		for t in P:
			raster(np.stack([(s[0] * t[:, 0] + ox) / d, (s[1] * t[:, 2] + oy) / d], -1), put, w, h)
		return m

	small = refmask[: H // D * D, : W // D * D].reshape(H // D, D, W // D, D).mean((1, 3)) > 0.5
	best = (-1, (s0, s0), ox0, oy0)
	# Tripo does not keep the picture's proportions exactly: width and height scales are fitted apart
	for kx in (0.92, 0.96, 1.0, 1.04, 1.08):
		for ky in (0.96, 0.98, 1.0, 1.02, 1.04):
			s = (s0 * kx, s0 * ky)
			ox = ox0 - (kx - 1) * s0 * (lo[0] + hi[0]) / 2
			oy = oy0 - (ky - 1) * s0 * lo[2]
			m0 = silhouette(s, ox, oy, W // D, H // D, D)
			for dx in range(-5, 6):  # shifts in grid cells (D px each)
				for dy in range(-5, 6):
					m = np.roll(np.roll(m0, dy, 0), dx, 1)
					iou = (m & small).sum() / max(1, (m | small).sum())
					if iou > best[0]:
						best = (iou, s, ox + dx * D, oy + dy * D)
	iou, (sx, sy), ox, oy = best
	s = (sx, sy)
	full = silhouette(s, ox, oy, W, H, 1)
	iou_full = (full & refmask).sum() / (full | refmask).sum()
	print(f"FIT {NAME} iou={iou_full:.3f} scale=({sx:.2f}, {sy:.2f}) px/stud offset=({ox:.1f}, {oy:.1f})")
	# z-buffer of the nearest surface along +Y (the camera looks from -Y)
	zb = np.full((H, W), np.inf, np.float32)
	for t in P:
		def depth(r, c, w, t=t):
			np.minimum.at(zb, (r, c), w @ t[:, 1])
		raster(np.stack([sx * t[:, 0] + ox, sy * t[:, 2] + oy], -1), depth, W, H)
	# reference flattened: own colours (k-means), small majority, panel exact
	o = rgbR[refmask]
	rng2 = np.random.default_rng(2)
	smp = o[rng2.choice(len(o), min(60000, len(o)), replace=False)]
	cen = [smp[0]]  # farthest-point seeds, so small gem and eye colours get a group of their own
	dmin = ((smp - cen[0]) ** 2).sum(1)
	for _ in range(KR - 1):
		cen.append(smp[dmin.argmax()])
		dmin = np.minimum(dmin, ((smp - cen[-1]) ** 2).sum(1))
	cen = np.array(cen)
	for _ in range(8):
		l = ((smp[:, None] - cen[None]) ** 2).sum(-1).argmin(1)
		for k in range(KR):
			if (l == k).any():
				cen[k] = smp[l == k].mean(0)
	flat = rgbR.reshape(-1, 3)
	labR = np.concatenate([((flat[i : i + 262144, None] - cen[None]) ** 2).sum(-1).argmin(1) for i in range(0, len(flat), 262144)]).reshape(H, W)
	counts = np.stack([box((labR == k).astype(np.float32), 3) for k in range(KR)], -1)
	labR = counts.argmax(-1)
	pc = np.array(PANEL) / 255.0
	cen[np.abs(cen - pc).max(1) < 0.1] = pc
	refc = cen[labR]
	# paint the front faces
	out = base.copy()
	wt = np.zeros((S, S), np.float32)
	col = np.zeros((S, S, 3), np.float32)
	for t, uv, n in zip(P, U, N):
		f = (-n[1] - FRONT + 0.15) / 0.15  # full from dot 0.5, fading out to dot 0.35 (a wider fade ghosted the egg)
		if f <= 0:
			continue

		def paint(r, c, w, t=t, f=min(1.0, f)):
			p = w @ t
			pr = np.clip((sy * p[:, 2] + oy).astype(int), 0, H - 1)
			pcol = np.clip((sx * p[:, 0] + ox).astype(int), 0, W - 1)
			ok = refmask[pr, pcol] & (p[:, 1] <= zb[pr, pcol] + 0.08)
			col[r[ok], c[ok]] = refc[pr[ok], pcol[ok]]
			wt[r[ok], c[ok]] = f

		raster(uv * S, paint, S, S, grow=0.02)
	# no texel blur: Tripo's UV islands are tiny, a blur faded every triangle edge into a grid of lines (round 4b);
	# the soft border is the per-face fade by facing (dot 0.35 -> 0.5) above
	out[..., :3] = base[..., :3] * (1 - wt[..., None]) + col * wt[..., None]
	return out


# --- texture: palette from the reference, nearest colour, majority filter -----------------------
_, ref = load_px(f"{REF}/{REFPIC[NAME]}_front.png")
rp = ref[..., :3].reshape(-1, 3)
alpha = ref[..., 3].reshape(-1)
keep = (alpha > 0.9) & ~(rp.min(axis=1) > 0.97)  # drop the white page
rp = rp[keep][:: max(1, keep.sum() // 60000)]
rng = np.random.default_rng(1)
pal = rp[rng.choice(len(rp), K, replace=False)]
for _ in range(25):  # k-means
	lab = ((rp[:, None, :] - pal[None]) ** 2).sum(-1).argmin(1)
	for k in range(K):
		if (lab == k).any():
			pal[k] = rp[lab == k].mean(0)
pal = list(pal[np.argsort(-np.bincount(lab, minlength=K))])  # biggest areas first, so a merge keeps the main colour
merged = []
for p in pal:  # near twins (shades of one material) become one colour
	if "%02x%02x%02x" % tuple(int(c * 255) for c in p) in DROP.get(NAME, ()):
		continue
	if all(np.abs(p - q).max() > MERGE for q in merged):
		merged.append(p)
pal = np.array(merged)
dark = ((pal - np.array(PANEL) / 255.0) ** 2).sum(1)
panel_k = int(dark.argmin())
pal[panel_k] = np.array(PANEL) / 255.0  # the score panel exactly as the reference
print("PALETTE", " ".join("%02x%02x%02x" % tuple(int(c * 255) for c in p) for p in pal))

if src.size[0] != TEX:
	src.scale(TEX, TEX)
tx = np.array(src.pixels[:], dtype=np.float32).reshape(TEX, TEX, 4)
rgb = tx[..., :3]


def opp(c):  # opponent space, lightness weighted down so baked shade/highlight matter less than hue
	r, g, b = c[..., 0], c[..., 1], c[..., 2]
	return np.stack([(r + g + b) / 3 * LW, r - g, (r + g) / 2 - b], -1)


# match the texture's colour spread to the reference's (Tripo textures come out washed and darker)
tm = rgb.reshape(-1, 3)
tm = tm[tm.max(1) > 0.25]
fix = lambda c: np.clip((c - tm.mean(0)) / tm.std(0) * rp.std(0) + rp.mean(0), 0, 1)
raw_dark = rgb.max(-1) < 0.2  # the panel (and eyes) in the raw texture; baked shadow is not this dark
# the texture's own colour classes (so gems, eyes, flasks keep a class of their own), then each class takes the
# nearest reference colour when one is close, else its own mean colour spread-matched to the reference
o = opp(rgb).reshape(-1, 3)
smp = o[rng.choice(len(o), 50000, replace=False)]
cen = smp[rng.choice(len(smp), KT, replace=False)]
for _ in range(20):
	l = ((smp[:, None] - cen[None]) ** 2).sum(-1).argmin(1)
	for k in range(KT):
		if (l == k).any():
			cen[k] = smp[l == k].mean(0)
lab = np.concatenate([((o[i : i + 262144, None] - cen[None]) ** 2).sum(-1).argmin(1) for i in range(0, len(o), 262144)]).reshape(TEX, TEX)
flat = rgb.reshape(-1, 3)
cols = []
for k in range(KT):
	m = lab.reshape(-1) == k
	if not m.any():
		cols.append(np.zeros(3))
		continue
	if raw_dark.reshape(-1)[m].mean() > 0.5:
		cols.append(np.array(PANEL) / 255.0)
		continue
	c = flat[m].mean(0)
	if NAME in CREAM and c.mean() > 0.5 and (c.max() - c.min()) / c.max() < 0.5:
		cols.append(np.array(CREAM[NAME]) / 255.0)  # Tripo shaded the cream stone peach/tan
		continue
	c = np.clip(c.mean() + (c - c.mean()) * SAT, 0, 1)  # Tripo colours come out washed; the reference is saturated
	dd = np.abs(pal - c).max(1)
	dd[panel_k] = 9
	cols.append(pal[dd.argmin()] if dd.min() < SNAP else c)
pal, inv = np.unique(np.array(cols), axis=0, return_inverse=True)  # classes of one final colour vote together
lab = inv.reshape(-1)[lab]
print("CLASSES", " ".join("%02x%02x%02x" % tuple(int(c * 255) for c in p) for p in pal))

def box(a, w):
	c = np.cumsum(np.cumsum(np.pad(a, ((w // 2 + 1, w // 2), (w // 2 + 1, w // 2))), 0), 1)
	return c[w:, w:] - c[:-w, w:] - c[w:, :-w] + c[:-w, :-w]


counts = np.stack([box((lab == k).astype(np.float32), WIN) for k in range(len(pal))], -1)
lab = counts.argmax(-1)
lum = rgb.mean(-1)
# eyes, mouths, outlines: much darker than their surroundings, kept as dark ink after the filter
ink = ((lum < INK) | ((lum < 0.45) & (lum < 0.6 * box(lum, 21) / 441.0))) & (pal[lab].mean(-1) > 0.4)
lab[ink] = int(np.abs(pal - np.array(PANEL) / 255.0).sum(1).argmin())
clean = np.concatenate([pal[lab], np.ones((TEX, TEX, 1), np.float32)], -1)
clean = project_front(np.repeat(np.repeat(clean, OUT // TEX, 0), OUT // TEX, 1))
img = bpy.data.images.new(NAME, OUT, OUT)
img.pixels[:] = clean.ravel()
img.filepath_raw = f"{ROOT}/{NAME}.png"
img.file_format = "PNG"
img.save()
tex_node.image = img
uvl = ob.data.uv_layers.active.data


def label_at(poly, grid=None):
	uv = sum((uvl[i].uv for i in poly.loop_indices), Vector((0, 0))) / poly.loop_total
	x = min(TEX - 1, max(0, int(uv.x * TEX)))
	y = min(TEX - 1, max(0, int(uv.y * TEX)))
	return (lab if grid is None else grid)[y, x]


# --- panel rectangle (front faces dark in the raw texture, on the main flat plane) ---------------
cand = [p for p in ob.data.polygons if label_at(p, raw_dark) and p.normal.y < -0.9]
mid_y = float(np.median([p.center.y for p in cand]))
pv = []
for p in cand:
	if abs(p.center.y - mid_y) < 0.15:
		pv += [ob.data.vertices[i].co for i in p.vertices]
allv = [v.co for v in ob.data.vertices]
lo = Vector(map(min, *allv))
hi = Vector(map(max, *allv))
plo = Vector(map(min, *pv))
phi = Vector(map(max, *pv))
# Roblox frame: (x, y, z) = (-bx, bz, by); front is -Z
print(f"SIZE {NAME} {hi.x - lo.x:.3f} x {hi.z - lo.z:.3f} x {hi.y - lo.y:.3f} studs (w h d)")
print(f"PANEL {NAME} centre=({-(plo.x + phi.x) / 2:.3f}, {(plo.z + phi.z) / 2:.3f}, {plo.y:.3f}) w={phi.x - plo.x:.3f} h={phi.z - plo.z:.3f} surface_z={plo.y:.3f} front_z={lo.y:.3f} recess={plo.y - lo.y:.3f}")

# --- split Gold / Body by face class -----------------------------------------------------------
gold = [k for k, p in enumerate(pal) if p[0] > 0.75 and 0.45 < p[1] < 0.85 and p[2] < 0.35]
print("GOLD classes", gold)
ob.data.calc_loop_triangles()
bm = bmesh.new()
bm.from_mesh(ob.data)
bm.faces.ensure_lookup_table()
sel = [bm.faces[p.index] for p in ob.data.polygons if label_at(p) in gold]
for f in bm.faces:
	f.select = False
for f in sel:
	f.select = True
bm.to_mesh(ob.data)
bm.free()
bpy.context.view_layer.objects.active = ob
ob.select_set(True)
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.separate(type="SELECTED")
bpy.ops.object.mode_set(mode="OBJECT")
parts = [o for o in scene.objects if o.type == "MESH"]
for o in parts:
	o.name = o.data.name = f"{NAME}Body" if o == ob else f"{NAME}Gold"
	o.data.calc_loop_triangles()
	print(f"PART {o.name} tris={len(o.data.loop_triangles)}")

shoot("clean")

bpy.ops.object.select_all(action="DESELECT")
for o in parts:
	o.select_set(True)
bpy.ops.export_scene.fbx(filepath=f"{ROOT}/{NAME}.fbx", use_selection=True, object_types={"MESH"},
	axis_forward="-Z", axis_up="Y", apply_scale_options="FBX_SCALE_ALL", apply_unit_scale=True,
	use_space_transform=True, bake_space_transform=False, mesh_smooth_type="FACE", use_mesh_modifiers=False,
	use_tspace=False, path_mode="AUTO", embed_textures=False)
print(f"FBX {NAME}.fbx")
# GLB with the picture packed in: an FBX upload reached Roblox without its texture (2026-12-01). The glTF exporter
# writes Blender (x, y, z) as (x, z, -y); per studio-build LESSONS an uploaded GLB/FBX lands with Blender -Y as Roblox -Z
# like the FBX test, so the panel faces -Z. The panel centre in glTF coordinates, for checking after upload:
print(f"GLB-PANEL {NAME} gltf=({(plo.x + phi.x) / 2:.3f}, {(plo.z + phi.z) / 2:.3f}, {-plo.y:.3f})")
bpy.ops.export_scene.gltf(filepath=f"{ROOT}/{NAME}.glb", export_format="GLB", use_selection=True,
	export_image_format="AUTO", export_yup=True, export_apply=False)
print("DONE")
