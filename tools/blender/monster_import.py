# Puts one Tripo model (art/models/monster_slimes/v2/tripo/<Name>.glb) into art/models/monster_slimes/v2/v2.blend, the file
# monster_rig.py reads for the pseudo-region "v2": one object named <Name>, standing on the ground at its own centre, facing
# -Y (Tripo's glTF already does), scaled to HEIGHT studs (1 Blender metre = 1 stud), its own material and texture kept, set
# 12 m apart from the others. Importing a name again replaces it in place.
# Run: tools/blender/monster_import.ps1 <Name> <height in studs>
import bpy, bmesh, math, os, sys
from mathutils import Matrix, Vector

NAME, HEIGHT, *rest = sys.argv[sys.argv.index("--") + 1 :]
HEIGHT = float(HEIGHT)
YAW = math.radians(float(rest[0])) if rest else 0.0  # degrees about Z, for a model that does not face -Y (Tripo's own model_url faces +X: -90)
KEEP = 20000
OUT = "C:/Roblox 3rd game/art/models/monster_slimes/v2"
BLEND = OUT + "/v2.blend"
os.makedirs(OUT + "/review", exist_ok=True)

if os.path.exists(BLEND):
	bpy.ops.wm.open_mainfile(filepath=BLEND)
else:
	bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
place = None
old = bpy.data.objects.get(NAME)
if old:
	place = old.location.copy()
	bpy.data.objects.remove(old)
slot = sum(1 for o in scene.objects if o.type == "MESH")
before = set(scene.objects)
bpy.ops.import_scene.gltf(filepath=f"{OUT}/tripo/{NAME}.glb")
new = [o for o in scene.objects if o not in before]
meshes = [o for o in new if o.type == "MESH"]
bpy.ops.object.select_all(action="DESELECT")
for o in meshes:
	o.select_set(True)
bpy.context.view_layer.objects.active = meshes[0]
if len(meshes) > 1:
	bpy.ops.object.join()
ob = bpy.context.view_layer.objects.active
ob.parent = None
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
for o in new:
	if o != ob:
		bpy.data.objects.remove(o)
ob.name = ob.data.name = NAME
bm = bmesh.new()  # weld (an export may leave every triangle with its own vertices, which decimation cannot collapse)
bm.from_mesh(ob.data)
bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.00001)
bm.to_mesh(ob.data)
bm.free()
ob.data.calc_loop_triangles()
tris = len(ob.data.loop_triangles)
for _ in range(6):  # a million-face export is cut down here so the .blend stays small (one pass may stop short); monster_rig.py cuts to the budget
	if tris <= KEEP * 1.1:
		break
	mod = ob.modifiers.new("Cut", "DECIMATE")
	mod.decimate_type = "COLLAPSE"
	mod.ratio = KEEP / tris
	bpy.ops.object.modifier_apply(modifier=mod.name)
	ob.data.calc_loop_triangles()
	print(f"CUT {NAME} {tris} -> {len(ob.data.loop_triangles)} triangles")
	tris = len(ob.data.loop_triangles)
if YAW:
	ob.data.transform(Matrix.Rotation(YAW, 4, "Z"))
vs = ob.data.vertices
lo = Vector((min(v.co.x for v in vs), min(v.co.y for v in vs), min(v.co.z for v in vs)))
hi = Vector((max(v.co.x for v in vs), max(v.co.y for v in vs), max(v.co.z for v in vs)))
s = HEIGHT / (hi.z - lo.z)
ob.data.transform(Matrix.Diagonal((s, s, s, 1)) @ Matrix.Translation(-Vector(((lo.x + hi.x) / 2, (lo.y + hi.y) / 2, lo.z))))
ob.location = place if place is not None else Vector((slot * 12.0, 0, 0))
ob.data.calc_loop_triangles()
size = (hi - lo) * s
print(f"MONSTER {NAME} tris {len(ob.data.loop_triangles)} size {size.x:.2f} x {size.y:.2f} x {size.z:.2f} (w, d, h)")
bpy.ops.wm.save_as_mainfile(filepath=BLEND, relative_remap=True)
print("DONE")
