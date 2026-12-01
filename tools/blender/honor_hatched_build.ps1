# Builds the "Most Slimes Hatched" honour board in Blender from scratch (tools/blender/honor_hatched_build.py):
#   & "C:\Roblox 3rd game\tools\blender\honor_hatched_build.ps1" r3      (r3 = round name, prefixes review/*.png)
param([string]$Tag = "r")
& "C:\Program Files\Blender Foundation\Blender 5.2\blender.exe" -b --factory-startup -P "C:\Roblox 3rd game\tools\blender\honor_hatched_build.py" -- $Tag 2>&1 | Select-String -Pattern "^(LEAF|TRIS|SIZE|PANEL|IOU|DONE)|Error|Traceback|line \d+"
