# Takes models out of art/models/village_ids.json so tools/kit/upload_village_pieces.js uploads them again (a body
# rebuilt after its upload: landmark-build 3a). Names it does not hold are reported, nothing else changes.
#   python tools/kit/forget_uploads.py BreedingBody1 BreedingTruss1
import json
import os
import sys

PATH = os.path.join(os.path.dirname(__file__), "..", "..", "art", "models", "village_ids.json")
with open(PATH, encoding="utf-8") as fh:
	ids = json.load(fh)
for name in sys.argv[1:]:
	print(name, "forgotten" if ids.pop(name, None) is not None else "was not uploaded")
with open(PATH, "w", encoding="utf-8", newline="\n") as fh:
	fh.write(json.dumps(ids, indent="\t") + "\n")
