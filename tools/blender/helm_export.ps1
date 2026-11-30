# The approved helms into game files (tools/blender/helm_export.py): art/models/helms/helms.fbx, a texture a helm beside
# it, icon renders in art/models/helms/review/, then the Smithy pictures in art/icons/helms/.
& "C:\Program Files\Blender Foundation\Blender 5.2\blender.exe" -b --factory-startup -P "C:\Roblox 3rd game\tools\blender\helm_export.py" 2>&1 | Select-String -Pattern "^(HELMKIT|FBX|DONE)|Error|Traceback|line \d+"
& python "C:\Roblox 3rd game\tools\blender\weapon_icons_finish.py" helms helm-wood helm-iron helm-core helm-bramble helm-mooncap helm-toadstool helm-circlet helm-horned helm-tiara helm-seraph helm-feather helm-sun-tiara helm-crown helm-antler helm-wizard helm-paper helm-leaf helm-straw
