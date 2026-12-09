# Clockwork · Ultimate Alien

Roster entry 17. Static model ready for owner review before rigging.

![Clockwork turnaround](Clockwork_Turnaround.png)

[Blender source](Clockwork.blend) · [Static GLB](Clockwork.glb) · [Turnaround](Clockwork_Turnaround.png) · [Portrait](Clockwork_Preview.png) · [Detail](Clockwork_Detail.png)

## Design

A broad brass barrel encloses the gear mechanism behind the green chest window. The face sits below a wide winding key. Dark segmented limbs meet the riveted forearm shells, articulated-looking finger plates and flared boots.

Compare the width of the winding key and shoulders from the front. The profile shows the projection of the chest lens. The detail view shows the gear teeth, eyes and Ultimatrix. [Ultimate Alien design drawing](https://ben10hero.com/wp-content/uploads/2017/03/clockwork_ua.png) · [Episode still](https://ben10hero.com/wp-content/uploads/2017/03/cafs_189.png).

## Open and test

Open the source in Blender 5.1. Use the portrait camera for F12 and orbit around the character to compare the profile and back. In a working copy, `clockwork_rebuild.py` regenerates the character. To inspect the GLB independently, import it in an empty scene using **File → Import → glTF 2.0**.

## Verification

The model has 138 meshes and 32,258 triangles, including 14,168 triangles in 58 outline shells. The largest mesh has 3,100 triangles. Rebuilding the source and reimporting the GLB reproduced the geometry within 0.00005 Blender units. The export has zero zero-area triangles. Shell winding and thickness passed, and rendering the reimport with outlines enabled and hidden confirmed visible contours.

The export is static for likeness review. Rigging follows owner approval. Studio import, final game scale, performance at gameplay distance and asset IDs are pending.

## Next step

Owner reviews the winding key, face, chest mechanism and proportions in the turnaround before rigging.
