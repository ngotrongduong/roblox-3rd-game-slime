# Builds the four ore deposits (tools/blender/ore_deposits.py) into art/models/granary/blender/ and their previews into
# art/models/ore/, and prints the composition table and any error.
#   & "C:\Roblox 3rd game\tools\blender\ore_deposits.ps1"
# ORE_ONLY=OreClay,OreStone builds only those.
$out = & "C:\Program Files\Blender Foundation\Blender 5.2\blender.exe" -b --factory-startup -P "C:\Roblox 3rd game\tools\blender\ore_deposits.py" 2>&1
$out | Where-Object { $_ -match "\[ore\]|granary_pieces|Error|Traceback|line \d+|Exception" } | ForEach-Object { "$_" }
