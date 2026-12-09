# Gravattack · Omniverse

Roster entry 16. The static model is ready for likeness review before rigging.

![Gravattack from the front, side and back, with a detail view](Gravattack_Turnaround.png)

[Blender source](Gravattack.blend) · [Static GLB](Gravattack.glb) · [Portrait](Gravattack_Preview.png) · [Detail](Gravattack_Detail.png)

Gravattack uses the standard *Omniverse* design. His face spans the upper crust of the body. The teeth are individually modeled stone blocks under a heavy brow, with the Omnitrix inset in the forehead. The exposed red core has curling lava channels. The broad stone feet support layered forearms and four-digit hands. The rear outcrops are individually seated on the crown, shoulders, forearms and shins.

## Review the model

Check the rocky bite and forehead dial against the drawing, then inspect the shoulder shelves, molten core and three-toed feet. The side and rear views show the depth of the crust. The depth of the jaw and the positions of the smaller rear rock outcrops are interpretations of the series design. [Drawing](https://ben10hero.com/wp-content/uploads/2017/06/gravattack_pose.png) · [Episode still](https://ben10hero.com/wp-content/uploads/2017/06/sacudidapasado_453.png) · [Design variants](https://ben10hero.com/additional-aliens/new-aliens-omniverse/gravattack/).

Open `Gravattack.blend` in Blender 5.1. The character collection contains the mesh and ink shells, and F12 renders the portrait. In a working copy, run the embedded `gravattack_rebuild.py` in the Scripting workspace to regenerate the character. To inspect the export, import the GLB in a fresh scene with **File → Import → glTF 2.0**.

## Verification

The model has 33,015 triangles including 12,400 outline triangles. The largest individual mesh has 2,530 triangles. All 233 meshes matched the editable source after GLB reimport within 0.00005 Blender units. The source rebuild reproduced the geometry and the export had zero zero-area triangles. All 96 outline shells passed reversed-winding and thickness checks. Comparing renders with the shells enabled and hidden confirmed visible contours on the reimported GLB.

The front silhouette of the character geometry overlaps 88.2% of the union with the drawing’s silhouette in the matched pose. The profile and rear views were reviewed separately.

The GLB contains only static geometry and materials. Rigging starts after the owner reviews the likeness. Studio import, an asset ID and gameplay-distance outline checks are pending.
