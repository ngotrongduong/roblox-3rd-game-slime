# Puts the sizes and places a landmark_bodies.py build printed (its `ROW` lines) into src/shared/ConfigMeshyKit.luau,
# keeping each row's mesh id (tools/kit/upload_village_pieces.js fills those). Save the build's output to a file first:
#   python tools/kit/rows_to_config.py <build output.txt>
# MISSING: a mesh the config has no row for (add it with mesh = 0); STALE: a row of the same models the build no
# longer makes (delete it). Nothing else in the file changes.
import os
import re
import sys

PATH = os.path.join(os.path.dirname(__file__), "..", "..", "src", "shared", "ConfigMeshyKit.luau")
ROW = re.compile(r"ROW\s+(\w+) = \{ \{ mesh = \d+, tex = \"\", (size = \{[^}]*\}, at = \{[^}]*\}) \} \},")
rows = {}
for line in open(sys.argv[1], encoding="utf-8-sig", errors="replace"):
	m = ROW.search(line)
	if m:
		rows[m.group(1)] = m.group(2)
with open(PATH, encoding="utf-8") as fh:
	src = fh.read()
changed = 0
for name, sa in rows.items():
	pat = re.compile(r"(\b" + name + r" = \{\s*\{ mesh = \d+, tex = \"[^\"]*\", )size = \{[^}]*\}, at = \{[^}]*\}")
	src, n = pat.subn(lambda m: m.group(1) + sa, src)
	if n == 0:
		print("MISSING", name)
	elif n > 1:
		print("TWICE", name)
	changed += n
models = {re.match(r"(\w+?)_", n).group(1) for n in rows if "_" in n}
for m in re.finditer(r"\b((\w+?)_\w+) = \{\s*\{ mesh", src):
	if m.group(2) in models and m.group(1) not in rows:
		print("STALE", m.group(1))
with open(PATH, "w", encoding="utf-8", newline="\n") as fh:
	fh.write(src)
print(len(rows), "rows read,", changed, "set")
