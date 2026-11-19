import sys
from PIL import Image, ImageDraw

# python tools/map/sheet_compare.py <sheet> <x0> <y0> <x1> <y1> <sheet ground y> <sheet centre x> <sheet px a stud>
#        <render> <render ground y> <render centre x> <render px a stud> <out>
# The sheet's quarter scaled to the Blender elevation's studs (`landmark_bodies.py` writes <Piece>_front/_back/_left/
# _right.png), both on one ground and centre: the sheet, the render, then the sheet laid half over the render; a line
# every stud up from the ground and out from the centre (every 5th darker), labelled. Fit until the outlines meet.
a = sys.argv[1:]
sheet = Image.open(a[0]).convert("RGB")
x0, y0, x1, y1 = (int(v) for v in a[1:5])
sg, sc, sp = float(a[5]), float(a[6]), float(a[7])
ren = Image.open(a[8]).convert("RGB")
rg, rc, rp = float(a[9]), float(a[10]), float(a[11])
out_path = a[12]
k = rp / sp
q = sheet.crop((x0, y0, x1, y1))
q = q.resize((round(q.width * k), round(q.height * k)), Image.LANCZOS)
# the quarter placed on a canvas the render's size, ground and centre lined up
canvas = Image.new("RGB", ren.size, (215, 215, 220))
canvas.paste(q, (round(rc - (sc - x0) * k), round(rg - (sg - y0) * k)))
mix = Image.blend(ren, canvas, 0.5)
W, H = ren.size
out = Image.new("RGB", (W * 3 + 40, H), (255, 255, 255))
for i, im in enumerate((canvas, ren, mix)):
	im = im.copy()
	d = ImageDraw.Draw(im)
	for n in range(0, 20):
		y = rg - n * rp
		if y < 0:
			break
		d.line([(0, y), (W, y)], fill=(200, 0, 0) if n % 5 == 0 else (255, 150, 150), width=1)
		d.text((2, y - 11), str(n), fill=(160, 0, 0))
	for n in range(-9, 10):
		x = rc + n * rp
		d.line([(x, 0), (x, H)], fill=(0, 0, 200) if n % 5 == 0 else (170, 170, 255), width=1)
	out.paste(im, (i * (W + 20), 0))
out.save(out_path)
print(out.size)
