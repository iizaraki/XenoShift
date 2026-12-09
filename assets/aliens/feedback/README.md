# Feedback · Omniverse

Roster entry 15. The static model is ready for likeness review before rigging.

![Feedback from the front, side and back, with a detail view](Feedback_Turnaround.png)

[Blender source](Feedback.blend) · [Static GLB](Feedback.glb) · [Portrait](Feedback_Preview.png) · [Detail](Feedback_Detail.png)

Feedback uses sixteen-year-old Ben’s black-and-green *Omniverse* design. The outstretched hand carries four square-ended contacts. The other hand, both antennae and the tail have modeled terminals. The two-toed feet, single green eye, white grin and angled Omnitrix follow the flight drawing.

## Review the model

Trace both head cables to their twin pins and compare the foreground sockets, eye and waist stripe. The side and rear views show the hand foreshortening and the back of the harness. I interpreted the forearm depth and the far side of the green harness from the front drawing. [Drawing](https://ben10hero.com/wp-content/uploads/2017/05/feedback_art_ov.png) · [Cartoon Network clip](https://www.youtube.com/watch?v=CnTS1_7VAbE) · [Design variants](https://ben10hero.com/additional-aliens/new-aliens-omniverse/feedback/).

Open `Feedback.blend` in Blender 5.1. The character collection contains the mesh and ink shells, and F12 renders the portrait. In a working copy, run the embedded `feedback_rebuild.py` in the Scripting workspace to regenerate the character. To inspect the export, import the GLB in a fresh scene with **File → Import → glTF 2.0**.

## Verification

The model has 41,588 triangles including 19,224 outline triangles. The largest individual mesh has 2,104 triangles. All 166 meshes matched the editable source after GLB reimport within 0.00005 Blender units. The source rebuild reproduced the geometry and the export had zero zero-area triangles. All 78 outline shells passed reversed-winding and thickness checks. Comparing renders with the shells enabled and hidden confirmed visible contours on the reimported GLB.

The front silhouette of the character geometry overlaps 83.1% of the union with the drawing’s silhouette in the matched pose. The profile and rear views were reviewed separately.

The GLB contains only static geometry and materials. Rigging starts after the owner reviews the likeness. Studio import, an asset ID and gameplay-distance outline checks are pending.
