# The owner's Meshy window picture with its wood toned to a house's timber (the owner, 2026-11-18: "khung cửa sổ có màu
# hơi bị lệch nếu có thể chỉnh hoặc dựng lại cho khớp thì tốt"): every saturated orange-brown texel takes saturation
# * s, value * v and an optional hue shift, fading out towards the light ones (rope lashings, the lit panes), so only
# the logs change. His own file is kept; the toned one is a texture of its own, worn only by that window.
#   python tools/map/tone_wood.py <in.png> <out.png> <s> <v> [hue shift in degrees]
# The hamlet's Window_Log: 0.8 0.8 -7 put its logs at (91, 45, 20) beside the posts' (84, 44, 19) in the game's light.
import sys

import numpy as np
from PIL import Image

src, out, ks, kv = sys.argv[1], sys.argv[2], float(sys.argv[3]), float(sys.argv[4])
dh = float(sys.argv[5]) if len(sys.argv) > 5 else 0.0
rgb = np.asarray(Image.open(src).convert("RGB")).astype(float) / 255
mx, mn = rgb.max(2), rgb.min(2)
v = mx
s = np.where(mx > 0, (mx - mn) / np.maximum(mx, 1e-6), 0)
r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
d = np.maximum(mx - mn, 1e-6)
h = np.where(mx == r, ((g - b) / d) % 6, np.where(mx == g, (b - r) / d + 2, (r - g) / d + 4)) * 60
# the logs: orange-brown (hue 12-42), saturated, not bright
w = np.clip((s - 0.6) / 0.15, 0, 1) * np.clip((0.8 - v) / 0.15, 0, 1) * ((h > 12) & (h < 42))
s2 = s * (1 - w * (1 - ks))
v2 = v * (1 - w * (1 - kv))
h = (h + w * dh) % 360
# back to RGB
c = v2 * s2
x = c * (1 - np.abs((h / 60) % 2 - 1))
m = v2 - c
hi = (h // 60).astype(int) % 6
z = np.zeros_like(c)
table = [(c, x, z), (x, c, z), (z, c, x), (z, x, c), (x, z, c), (c, z, x)]
res = np.zeros_like(rgb)
for i, (a, bb, cc) in enumerate(table):
	sel = hi == i
	res[..., 0][sel], res[..., 1][sel], res[..., 2][sel] = (a + m)[sel], (bb + m)[sel], (cc + m)[sel]
Image.fromarray((np.clip(res, 0, 1) * 255 + 0.5).astype(np.uint8)).save(out)
print(out, "texels changed:", round(float((w > 0).mean()) * 100, 1), "%")
