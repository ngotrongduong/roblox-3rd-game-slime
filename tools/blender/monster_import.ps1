# Puts one Tripo model into v2/v2.blend (tools/blender/monster_import.py); Yaw (degrees about Z) only for a model not facing -Y:
#   & "C:\Roblox 3rd game\tools\blender\monster_import.ps1" Cindergob 3.8
#   & "C:\Roblox 3rd game\tools\blender\monster_import.ps1" Driftglow 3.4 -90
param([string]$Name, [string]$Height, [string]$Yaw = "0")
& "C:\Program Files\Blender Foundation\Blender 5.2\blender.exe" -b --factory-startup -P "C:\Roblox 3rd game\tools\blender\monster_import.py" -- $Name $Height $Yaw 2>&1 | Select-String -Pattern "^(MONSTER|CUT|DONE)|Error|Traceback|line \d+"
