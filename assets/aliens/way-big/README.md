# Way Big · Secret of the Omnitrix

Roster entry 18. Revised original-series model awaiting likeness review before rigging.

![Previous and revised face, shoulder and knee at matching camera angles](WayBig_Revision.png)

[Turnaround](WayBig_Turnaround.png) · [Face close-up](WayBig_Detail.png) · [Portrait](WayBig_Preview.png) · [Blender source](WayBig.blend) · [Static GLB](WayBig.glb)

## Design

The black eye sockets sit inside raised ivory rims. The gold eyes slope toward the temples, the cheek eyes have recessed collars, and the white lower face follows the surface down to a projecting chin. The dark shoulder fins extend across the chest. The chest Omnitrix follows the pectoral surface. The torso and both legs share a continuous mesh across the hips. The elbows flex forward and the knee silhouette has a projecting kneecap and a crease beneath it.

[Original-series design drawing](https://ben10hero.com/wp-content/uploads/2016/09/way_big_render.png) · [Front view from Secret of the Omnitrix](https://ben10hero.com/wp-content/uploads/2016/09/waybig.jpg) · [Film close-up](https://ben10hero.com/wp-content/uploads/2016/09/hrvqc1.gif).

## Open and test

Open the source in Blender 5.1 and orbit from the face to the side of the torso and knees. F12 renders the portrait. In a working copy, run the embedded `waybig_rebuild.py` to reproduce the revised geometry. Import the GLB into an empty scene to inspect the static mesh.

## Verification

The chest measures 20% wider and 32% deeper across the same section as the previous model. The knee measures 15% wider. The hip join passed a closed-surface check. The source rebuild and fresh GLB import matched within 0.00005 Blender units. The export has 156 meshes and 84,804 triangles, including 35,370 triangles across 50 outline shells. The largest mesh has 9,342 triangles. The export passed zero-area, shell winding and shell thickness checks. The exported contours remained visible in an outlines-on/off render comparison.

Studio import, giant scale and gameplay-distance performance checks are pending.

## Next step

Review the revised face, elbows, knees and hip-to-torso silhouette in the comparison and turnaround. Rigging follows owner approval of this version.
