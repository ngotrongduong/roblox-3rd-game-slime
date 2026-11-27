# A ChatGPT sheet of icons on flat magenta, in a rows x cols grid, cut into one icon a cell: keyed (prepare_icons.key_out),
# trimmed, padded, and written twice - art/icons/<name>.png at 256 (in the game) and art/store/<name>.png at 512 (the
# Creator Hub picture of a game pass or developer product). "-" skips a cell.
#   python tools/chatgpt/cut_icon_grid.py art/inbox/sheet.webp 2 2 luck_clover luck_horseshoe - big_vault
#   python tools/chatgpt/cut_icon_grid.py --store art/inbox/redraw.webp 2 2 vip gold_pouch gold_sack gold_chest
import os
import sys
from PIL import Image

sys.path.insert(0, os.path.dirname(__file__))
from prepare_icons import key_out  # noqa: E402

ROOT = "C:/Roblox 3rd game/"
OUTS = ((ROOT + "art/icons/", 256, 8), (ROOT + "art/store/", 512, 16))


def fit(image, size, pad, round_mask):
	inner = size - 2 * pad
	scale = inner / max(image.size)
	if round_mask:
		# the store shows a game pass inside a circle: every drawn pixel stays inside it, corners included
		a = image.getchannel("A").load()
		cx, cy = image.width / 2, image.height / 2
		far = max(
			((x - cx) ** 2 + (y - cy) ** 2) ** 0.5
			for y in range(0, image.height, 2)
			for x in range(0, image.width, 2)
			if a[x, y] > 16
		)
		scale = min(scale, (inner / 2) / far)
	small = image.resize((max(1, round(image.width * scale)), max(1, round(image.height * scale))), Image.LANCZOS)
	sheet = Image.new("RGBA", (size, size), (0, 0, 0, 0))
	sheet.paste(small, ((size - small.width) // 2, (size - small.height) // 2), small)
	return sheet


# Where to cut between cells: ChatGPT does not keep to the even grid (a cork pokes above the middle line), so each cut
# goes through the emptiest line within a fifth of a cell of where the even grid puts it. `counts[i]` = opaque pixels.
def cuts(counts, parts):
	step = len(counts) / parts
	out = [0]
	for k in range(1, parts):
		lo, hi = round((k - 0.2) * step), round((k + 0.2) * step)
		out.append(min(range(lo, hi), key=lambda i: counts[i]))
	out.append(len(counts))
	return out


def main():
	args = sys.argv[1:]
	# --store: only the 512 store picture (a redraw of an icon the game already has: its in-game picture stays)
	outs = OUTS[1:] if "--store" in args else OUTS
	args = [a for a in args if a != "--store"]
	path, rows, cols, names = args[0], int(args[1]), int(args[2]), args[3:]
	sheet = Image.open(ROOT + path).convert("RGBA")
	key_out(sheet)
	alpha = sheet.getchannel("A").point(lambda a: 255 if a > 16 else 0)
	px = alpha.load()
	w, h = sheet.size
	ys = cuts([sum(1 for x in range(w) if px[x, y]) for y in range(h)], rows)
	for out, _, _ in outs:
		os.makedirs(out, exist_ok=True)
	for index, name in enumerate(names):
		if name == "-":
			continue
		r, c = divmod(index, cols)
		top, bottom = ys[r], ys[r + 1]
		xs = cuts([sum(1 for y in range(top, bottom) if px[x, y]) for x in range(w)], cols)
		cell = sheet.crop((xs[c], top, xs[c + 1], bottom))
		box = cell.getchannel("A").point(lambda a: 255 if a > 16 else 0).getbbox()
		cell = cell.crop(box)
		for out, size, pad in outs:
			fit(cell, size, pad, out.endswith("store/")).save(out + name + ".png")
		print(name, "cut, drawn size", cell.size)


if __name__ == "__main__":
	main()
