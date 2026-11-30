# Helms worn by the slimes, from the owner's low-poly library (tools/blender/helm_kit.py): the review picture
# art/models/helms/review/helms_on_slime.png. With the owner's numbers (helm_kit.ps1 2 3 14): only those, front and
# side, into review/helms_check.png.
& "C:\Program Files\Blender Foundation\Blender 5.2\blender.exe" -b --factory-startup -P "C:\Roblox 3rd game\tools\blender\helm_kit.py" -- @args 2>&1 | Select-String -Pattern "^(HELM|DONE)|Error|Traceback|line \d+"
