# Gravattack · Omniverse

**Current game asset.** The outline-free normal form has 29,107 triangles. The original modeling notes and previews below include the former outline pass. [Current geometry and Studio verification](../../../docs/OUTLINE_REMOVAL.md).

Roster entry 16. Model and rig complete in Blender.

![Gravattack rig poses](Gravattack_Rig.png)

[Blender source](Gravattack.blend) · [Skinned GLB](Gravattack.glb) · [Turnaround](Gravattack_Turnaround.png) · [Portrait](Gravattack_Preview.png) · [Detail](Gravattack_Detail.png) · [Motion preview](Gravattack_Rig.gif) · [Shoulder and forearm study](Gravattack_ArmStudy.png) · [Tuck study](Gravattack_Tuck.png)

## Design

Rebuilt the shoulder caps to wrap around the upper arms. Pale inner arm plates are visible between the caps and the layered forearm armor. The inset palms, wrist bridges and segmented fingers remain visible when both hands turn outward. The dorsal plate carries branching black fissures. The face has narrow green eyes, a round forehead dial and thirteen stone teeth. The exposed red core and paired ankle knobs read from the front.

Compare both shoulder caps in the rest and cast views. In the angled study, trace the elbow gap to the wrist and palm. The rear view shows how the shoulders rotate past the broad dorsal plate. The tuck study retracts the limbs under the face. [Design drawing](https://ben10hero.com/wp-content/uploads/2017/06/gravattack_pose.png) · [Raised forearms](https://ben10hero.com/wp-content/uploads/2017/07/vmc_394.png) · [Palm and fingers](https://ben10hero.com/wp-content/uploads/2017/07/hot_s35.png) · [Back plate and shoulder](https://ben10hero.com/wp-content/uploads/2017/07/roae_590.png) · [Eye slits and dial](https://ben10hero.com/wp-content/uploads/2017/07/sacudidapasado_448.png) · [Curled silhouette](https://ben10hero.com/wp-content/uploads/2017/07/fafbm_286.png).

## Open and test

Open the source in Blender 5.1 and select `Gravattack_Rig` in Pose Mode. In the Scripting workspace, run `gravattack_pose_examples.py`. Set `AMOUNT` to 1 for the extended pose, -1 for the brace, or 0 to return to rest. Set `PLANETOID = True` to try the compact tuck. This pose study uses the standing rig. In a working copy, `gravattack_rebuild.py` regenerates the character. To inspect the GLB independently, import it in an empty scene using **File → Import → glTF 2.0**.

## Verification

The editable source and a fresh GLB import each have 35 joints, 270 skinned meshes and 106 outline shells. The model has 43,799 triangles including outlines. Every joint was exercised individually. Across 17 sampled poses, the tested anatomy edges stayed within the 0.45–1.8 rest-length range, and source and export positions agreed within 0.000046 Blender units. All vertices have normalized skin weights with at most four influences.

Studio import, gameplay-distance outline visibility, a place checkpoint and asset IDs are pending. The GLB contains the rig in its rest pose. The motion preview demonstrates hand-posed tests.

## Next step

Import the skinned GLB in a Studio test place. Raise both arms and inspect the shoulder, elbow, wrist and outlines at gameplay distance. Record the checkpoint and scale.
