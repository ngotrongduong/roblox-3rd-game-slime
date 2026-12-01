# Honor boards: cleanup rounds (tools/blender/honor_boards.py)

1. Snap every texel to a k-means palette of the reference picture, majority 7: posterised, cream/tan noise, eggs and
   banners lost. Rejected.
2. Opponent-space match, palette merge, panel class only where the raw texel is near-black: black blotches gone, but
   gems and slime pink wrong (reference palette has no red/blue gem colours). Rejected.
3. Classes from the Tripo texture itself (32), each its own mean colour saturated x1.1, majority 3, dark ink kept for
   eyes and mouths (gated so dark teal stays teal); score panel exactly #2B2125. Hatched: cream stone classes set to
   the reference cream #FBE9C3 (Tripo had shaded it peach). Kept.
4. The reference front picture projected onto front faces (normal toward -Y: full from dot 0.5, fade to 0.35),
   fitted by silhouette IoU with separate width/height scales; z-buffer so hidden faces take nothing; the picture
   flattened to 32 own colours (farthest-point seeds keep gem and eye colours) + majority 3, panel exact #2B2125;
   texture 2048. Fit IoU: Hatched 0.899, Mutations 0.964. Faces, eye highlights, five gems, swirls, banners, laurels
   all back. A texel blur at the border faded every tiny Tripo UV island into a line grid: removed (4b).
   GLB with packed picture added (the FBX upload lost its texture).
No fresh judge subagent was run (no agent tool in this run); comparisons were read by eye.
