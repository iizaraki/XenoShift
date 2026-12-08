# Ghostfreak

Roster entry 12 is Ben’s original-series Ghostfreak in his protective grey skin. The model follows the hunched pose in the series drawing, including the tilted cowl, single pink eye, classic chest dial, pointed elbows, long fingers and hooked tail. The episode frame guided the shoulder slope and the way the skin opens around the eye and dial. The rear markings and front-to-back depth are interpretations. [Full-body drawing](https://ben10hero.com/wp-content/uploads/2016/07/ghostfreak_os.png) · [Episode frame](https://ben10hero.com/wp-content/uploads/2016/07/ghostfreak_ghostfreaked_out_1.png)

![Original-series Ghostfreak in the reference pose](Ghostfreak_Preview.png)

## Open and inspect

- Open the [editable source](Ghostfreak.blend) in Blender 5.1. The **Ghostfreak | character** collection contains the model. Press **F12** for the reference-angle portrait. Run the embedded **gf_rebuild.py** in a copy to regenerate the geometry and materials.
- Import the [static GLB](Ghostfreak.glb) into an empty scene. The dark fissures, eye and dial are fitted geometry. Five **Ghostfreak_Ink** meshes draw the exterior outline around the cowl, mantle, tail and arms. Select the five together to toggle the outline. In Blender’s solid viewport use material colors and enable backface culling.
- The turnaround and close-ups below were rendered from a fresh GLB import. Compare the elbow tips, the bend in the tail and the gaps between the fingers from more than one angle.

![Ghostfreak from the reference angle, three-quarter view, profile and rear](Ghostfreak_Turnaround.png)

![Ghostfreak’s eye slit, chest dial and four-digit hand](Ghostfreak_Details.png)

## Verification

| Check | Result |
| --- | --- |
| Shape | At the drawing’s angle, the exported silhouette and the reference occupied 94.8% common area divided by their combined area. The side and rear were reviewed separately. |
| Surface | The five skin regions join into one closed exterior when their matching boundary vertices are welded. Every triangle had positive area in both files. |
| Outlines | Each shell has the same connectivity as its skin region with reversed face winding. Outline offsets range from 0.01056 to 0.01467 Blender units. Toggling outlines changed 4,726 pixels by more than 30/255 in the 410 × 500 front render. |
| Fingers | Rays hit all four near-hand digits and passed through all three intervening gaps on the outlined source and export. |
| Rebuild and export | Rebuilding the saved Blender file reproduced vertex positions and triangle counts. The reimported GLB matched each mesh’s surface positions and counts. The model has 21,071 surface and detail triangles plus 15,398 outline triangles across 17 meshes. The largest individual mesh has 4,498 triangles. |

## Handoff

Next, review the likeness against the drawing. After approval, rig the cowl, shoulders, elbows, fingers and tail. Bind each outline to the matching skin and test the near-hand openings while flexing the digits. Studio scale, asset IDs, phasing effects and gameplay animations are pending.
