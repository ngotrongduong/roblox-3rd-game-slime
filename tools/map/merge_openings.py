# Puts the chosen keys of a tools/map/window_openings.luau result into art/models/windows/openings.json and keeps
# every other house and era as it is (the preview of one house returns all five of its eras, and eras not remodelled
# yet must not be cut). Save the luau result to a file first, then:
#   python tools/map/merge_openings.py <result.json> Breeding1 [Training1 ...]
import json
import os
import sys

PATH = os.path.join(os.path.dirname(__file__), "..", "..", "art", "models", "windows", "openings.json")
new = json.load(open(sys.argv[1], encoding="utf-8-sig"))
with open(PATH, encoding="utf-8") as fh:
	old = json.load(fh)
for key in sys.argv[2:]:
	old["openings"][key] = new["openings"][key]
	note = [n for n in new["notes"] if n.startswith(key + ":")]
	old["notes"] = [n for n in old["notes"] if not n.startswith(key + ":")] + note
	print(key, len(new["openings"][key]), note)
with open(PATH, "w", encoding="utf-8", newline="\n") as fh:
	fh.write(json.dumps(old, separators=(",", ":")))
