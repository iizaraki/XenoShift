# Alien X · Alien Force

Roster entry 20. Static model for owner review.

![Alien X from the front, side and back with a face detail](AlienX_Turnaround.png)

[Blender source](AlienX.blend) · [Static GLB](AlienX.glb) · [Portrait](AlienX_Preview.png) · [Detail](AlienX_Detail.png)

## Design

Alien X uses the lean Alien Force silhouette with a three-point crown, narrow green eyes, white hands, chest Omnitrix and stars distributed over the dark figure. The lifted knee and bent arms establish his floating rest pose. Reversed geometry with a white, single-sided material carries the outline into the GLB.

[Alien Force design drawing](https://ben10hero.com/wp-content/uploads/2016/12/alienx.png) · [X = Ben + 2 episode still](https://ben10hero.com/wp-content/uploads/2016/12/xb2_190.png).

## Open and test

Open `AlienX.blend` in Blender 5.1 and use F12 to render the portrait. In a working copy, the embedded `alienx_rebuild.py` regenerates the model. Import `AlienX.glb` in an empty scene to inspect the export.

## Verification

The source rebuild reproduced the geometry. A fresh GLB import matched the source within 0.00005 Blender units and contained no armature or animation clips. The model has 14 meshes and 30,972 triangles, including 13,932 triangles in 5 outline shells. The largest mesh has 9,500 triangles. The export had zero zero-area triangles. Outline winding and shell thickness passed their checks. The lowest exported geometry is 0.527 Blender units above the origin. The GLB’s outline material is white and single-sided. Hiding its outline shells identified 2,433 bright white contour pixels in the front render.

## Next step

Check the crown, eyes, hands and suspended pose. Use the profile and rear views to judge the white outline around the limbs and crown. Likeness review is pending. Rigging follows owner approval. Studio import, gameplay scale, camera-distance performance and asset IDs are pending. The owner will import the model into Roblox Studio for the later setup pass.
