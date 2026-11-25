# Contact strips of one monster's fight actions (tools/blender/monster_clip_previews.py):
#   & "C:\Roblox 3rd game\tools\blender\monster_clip_previews.ps1" <region> <Name>
param([string]$Region, [string]$Name)
& "C:\Program Files\Blender Foundation\Blender 5.2\blender.exe" -b --factory-startup -P "C:\Roblox 3rd game\tools\blender\monster_clip_previews.py" -- $Region $Name 2>&1 | Select-String -Pattern "^(STRIP|SHEET|DONE)|Error|Traceback|line \d+"
