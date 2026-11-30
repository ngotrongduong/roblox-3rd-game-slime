# Colours the owner's bare Tripo helms from his reference pictures (tools/blender/helm_paint.py):
# art/models/helms/source/painted_<id>.glb and art/models/helms/review/paint_<id>.png.
& "C:\Program Files\Blender Foundation\Blender 5.2\blender.exe" -b --factory-startup -P "C:\Roblox 3rd game\tools\blender\helm_paint.py" 2>&1 | Select-String -Pattern "^(PAINT|TILT|DONE)|Error|Traceback|line \d+"
