# Big Chill

Roster entry nine uses the lean, moth-like *Alien Force* design. The open-wing drawing guided the proportions, scalloped wing edges, blade-shaped antennae, spotted green eyes, three fingers and thumb, and two long front talons. The hood and overlapping blue wing panels follow the cloaked episode still. The rear markings and lower cloak hem are interpretations where the references leave the surface out of view. [Open-wing drawing](https://ben10hero.com/wp-content/uploads/2016/10/big_chill_render.png) · [Cloaked episode still](https://ben10hero.com/wp-content/uploads/2016/10/stld_57.png)

| Wings spread | Cloaked |
| --- | --- |
| [![Wings spread](BigChill_Preview.png)](BigChill_Preview.png) | [![Folded wing cloak](BigChill_Cloaked.png)](BigChill_Cloaked.png) |

## Open the checkpoint

- Open [BigChill.blend](BigChill.blend) in Blender 5.1. Press **F12** to render the open-wing portrait in the saved scene. The character collection contains the model and its outlines. The palette and build scripts are embedded.
- To see the cloak in Blender, open the Python Console and run the command below. Use **Spread** as the argument to return to the open wings. Both appearances share the head, torso, legs and feet. The folded appearance hides the forearms and hands underneath the wrap.
- To rebuild the checkpoint, run **bigchill_rebuild.py** from Blender’s Text Editor in a copy of the source. The script restores the selected appearance.
- Import the [spread GLB](BigChill.glb) or the [cloaked GLB](BigChill_Cloaked.glb) separately for review. The two exports represent alternate appearances. Rigging and the animated transition are pending.

~~~python
exec(bpy.data.texts["bc_appearance.py"].as_string())
set_appearance("Cloaked")
~~~

[Face close-up](BigChill_Face.png) · [Back of the wings](BigChill_Dorsal.png) · [Exported outlines on and off](BigChill_Outlines.png)

## Verification

| Appearance | Surface triangles | Outline triangles | Largest mesh |
| --- | ---: | ---: | ---: |
| Spread | 37,355 | 16,628 | 5,892 |
| Cloaked | 27,905 | 15,762 | 6,052 |

Reopened the Blender source, rebuilt each appearance and matched mesh positions, face topology, palette UVs and visibility. Both GLBs reimported with the expected meshes and their single-sided outline hulls. Each contains one embedded palette. Triangle indices and coordinates passed validation, and every exported triangle had positive area.

The outline comparison uses matched renders of the imported GLBs. The dark contour is geometry and follows the wing edges, hood, claws and body silhouette. Toggle the **BigChill_Ink** meshes together to inspect it.

## Handoff

The next step is likeness approval of the two silhouettes before binding the body, talons, antennae and four wings. Use this checkpoint for revisions. Studio import, place checkpoint, asset IDs, flight and cloak-transition animation are pending.
