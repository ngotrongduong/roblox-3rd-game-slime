# Makes the extra weapon sets from the owner's low-poly library (tools/blender/weapon_sets.py): FBX a set and texture a
# weapon in art/models/weapons/, review pictures and icon renders in art/models/weapons/review/.
& "C:\Program Files\Blender Foundation\Blender 5.2\blender.exe" -b --factory-startup -P "C:\Roblox 3rd game\tools\blender\weapon_sets.py" 2>&1 | Select-String -Pattern "^(KIT|FBX|DONE)|Error|Traceback|line \d+"
& python "C:\Roblox 3rd game\tools\blender\weapon_icons_finish.py" axe-wood axe-iron axe-core ember-wood ember-iron ember-core crystal-wood crystal-iron crystal-core
