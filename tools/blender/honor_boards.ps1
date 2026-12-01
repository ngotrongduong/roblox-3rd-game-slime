# Cleans and exports one Honor board (tools/blender/honor_boards.py):
#   & "C:\Roblox 3rd game\tools\blender\honor_boards.ps1" HonorHatched
param([string]$Name)
& "C:\Program Files\Blender Foundation\Blender 5.2\blender.exe" -b --factory-startup -P "C:\Roblox 3rd game\tools\blender\honor_boards.py" -- $Name 2>&1 | Select-String -Pattern "^(RAW|PALETTE|CLASSES|FIT|FBX|GLB|SIZE|PANEL|GOLD|PART|EXTRA|DONE)|Error|Traceback|line \d+"
