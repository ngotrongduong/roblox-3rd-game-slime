# Builds the "Most Mutations Found" honour board in Blender from scratch (tools/blender/honor_mutations_build.py):
#   & "C:\Roblox 3rd game\tools\blender\honor_mutations_build.ps1" r1      (r1 = round name, prefixes review/*.png)
param([string]$Tag = "r")
& "C:\Program Files\Blender Foundation\Blender 5.2\blender.exe" -b --factory-startup -P "C:\Roblox 3rd game\tools\blender\honor_mutations_build.py" -- $Tag 2>&1 | Select-String -Pattern "^(TRIS|SIZE|PANEL|IOU|DONE)|Error|Traceback|line \d+"
