import sys
from PIL import Image, ImageDraw

# python tools/map/sheet_grid.py <image> <out> <x0> <y0> <x1> <y1> [scale] [step]
# Crops a reference sheet's quarter, enlarges it and lines it every `step` px (every 5th darker, labelled in the
# SOURCE image's pixels), so a drawn part is measured, not guessed (the owner: "chia ô các thứ để đo cho chính xác").
src, out = sys.argv[1], sys.argv[2]
x0, y0, x1, y1 = (int(v) for v in sys.argv[3:7])
scale = float(sys.argv[7]) if len(sys.argv) > 7 else 2.0
step = int(sys.argv[8]) if len(sys.argv) > 8 else 10
im = Image.open(src).convert("RGB")
print("size", im.size)
c = im.crop((x0, y0, x1, y1)).resize((int((x1 - x0) * scale), int((y1 - y0) * scale)), Image.LANCZOS)
d = ImageDraw.Draw(c)
for x in range((x0 // step) * step, x1 + 1, step):
	if x < x0:
		continue
	X = (x - x0) * scale
	major = x % (step * 5) == 0
	d.line([(X, 0), (X, c.height)], fill=(255, 0, 0) if major else (255, 170, 170), width=1)
	if major:
		d.text((X + 2, 2), str(x), fill=(200, 0, 0))
for y in range((y0 // step) * step, y1 + 1, step):
	if y < y0:
		continue
	Y = (y - y0) * scale
	major = y % (step * 5) == 0
	d.line([(0, Y), (c.width, Y)], fill=(0, 0, 255) if major else (170, 170, 255), width=1)
	if major:
		d.text((2, Y + 2), str(y), fill=(0, 0, 200))
c.save(out)
