# HonorMutations v3 (built in Blender from scratch) - rounds

Reference: art/concepts/honor_boards/mutations.webp, front crop tripo_mutations_front.png (1536 px). Measured there: foot
row 1453, star tip row 81, silhouette x 178..1357, centre column 767.5, k = 17.2 / 1372 studs per px. Panel 482..1062 x
566..1200; frame outer 422..1113 x 462..1246; gems at row 507, x 548/658/768/878/988, r 29; ring medallion centre row 300,
outer 180 x 160 px; slime 632..905 x 185..435; pillars centre x 342 / 1193, shaft 145 px; crystals to row 328; arch
ellipse rx 378 rz 282 round row 478. Depths inferred from the three-quarter view.
Script: tools/blender/honor_mutations_build.py (runner .ps1 <round>); pictures review/<round>_{front,threeq}_cmp.png, _game.png.

## r1 - first draft (11908 tris, IoU front 0.945)
All pieces placed. Wrong: over budget (two-segment frame bevels, round tubes); three-quarter camera on the wrong side;
violet crystals hidden; laurels long and flat; flask glass cap too big; spirals faint; eyes and mouth small; star thin.

## r2 - (10004, 0.945)
Camera yaw +35; bigger violets, upright laurel sprigs, thin glass shoulder, bolder spirals and scrolls, bigger eyes and
mouth, fatter star; one-chamfer frame, 4-sided tubes. Violets now squat lumps; stone pale lavender.

## r3 - (9270, 0.944)
Stone #7A529E (picture #764A95); cyan crystal wider and forward, violets slim; fewer segments on gems, flasks, arch, ring.

## r4/r5 - (9134, 0.946) final
Violets moved out so both show beside the cyan; slime 20x9; laurel sprigs 110 x 125 px clear of the flask, leaves 0.6.

## r6 - orchestrator's list (9230 tris, IoU front 0.945, 17 meshes)
Crystals as long hexagonal prisms with short faceted tips (cyan 185 px x 52, three violets leaning out; a 40 px cyan read
as a needle); gems 1.4x (r 40), domed, in bezels 0.25 proud of the top bar; medallion rim 1.5x (45 px) with a StoneDark
field behind the slime, star moved down onto the ring; laurels 5 pairs of small separate leaves on a curved stem; pillar
spirals raised 0.16 with a 0.17 bar; new StoneDark #5E4C78 for the pillar collars, the medallion field and the base's
lower course; base blocks 0.35 proud with 10 px joints. Height now 17.38 (the taller cyan crystal is the top-most piece
beside the star).

## r7a-r7 - owner: "the crystals and both laurels are wrong" (8778 tris, IoU front 0.951, panel unchanged)
Checked on 1536-px close-up crops, picture | render: review/<round>_crop_{crystal,laurel}_{front,threeq}.png.
Measured on the picture's left pillar: cyan foot (325, 500), 55 px wide at the foot, 105 at the shoulder (row 380), tip
row 329 (point = a third of the height); violet tips (237, 402) and (407, 402). Laurel stem foot (722, 1412), bow
(662, 1362), top (645, 1290); 4 leaf pairs + a tip leaf, leaves ~46 x 28 px.
r7a: crystal() rebuilt as a tapered six-sided prism (narrow foot, wide shoulder, sharp pyramid), a corner to the camera,
flat shaded; cluster = cyan + two violets leaning out + a tiny violet point in front; laurel = a "(" stem (quadratic
curve) with almond leaves that have a raised ridge and a flat back. Violets read as thin wedges, leaves thin.
r7b: violets plumper, leaves wider (14 px half-width), 40 degrees off the stem. Violets now flat shards beside the cyan.
r7c: violet feet 28 px out, 30-degree lean, longer body; matches the crop. Leaves faceted and jagged.
r7: leaves smooth shaded. Crops match in count and shape; the old gold tube sprigs gone.

## r8 - flasks (9028 tris, IoU front 0.951, panel unchanged)
The three flasks were a ball in a ring with a white stub. Now a relief flask from a measured profile (plaque flask
rb 50 px: lip rows 1242..1260, neck 33 px, widest 118 px at row 1347, bottom row 1392): gold band 7 px round the whole
outline, green liquid below the centre row, glass shoulder and neck above, gold lip; banner flasks the same at rb 34.
r8a's straight cone read as a lab flask; r8b rounded the belly. Crops review/r8_crop_{flask,bannerflask}_front.png.
The glass is near white (the Glass mesh is shared with the eye glints); the picture's glass is pale green-tinted.

Still differs: laurel sprigs read as small fans, not the picture's crisp leaves; gold is flat orange (Metal in game will
help); pillar collar is the same stone (the picture's is greyer); slime and crystals have no painted glow/gloss; base
blocks are plain gaps, no darker mortar colour. No fresh judge subagent was run (no agent tool here): my own comparison.
