# Feedback · Omniverse

**Current game asset.** The outline-free normal form has 22,364 triangles. The original modeling notes and previews below include the former outline pass. [Current geometry and Studio verification](../../../docs/OUTLINE_REMOVAL.md).

Roster entry 15. Model and rig complete in Blender.

![Feedback rig poses](Feedback_Rig.png)

[Blender source](Feedback.blend) · [Skinned GLB](Feedback.glb) · [Turnaround](Feedback_Turnaround.png) · [Portrait](Feedback_Preview.png) · [Detail](Feedback_Detail.png) · [Motion preview](Feedback_Rig.gif)

## Design

The approved flight pose carries into a 53-joint rig. Each head cable and the tail has six joints leading to its plug. Each of the eight fingers has two joints. The square fingertip contacts, paired plug pins and all 78 outline shells follow their corresponding controls.

Raise the near hand, curl its fingers and sweep both antennae in opposite directions. Watch the terminal pins from behind as the tail and cables change direction. [Omniverse flight drawing](https://ben10hero.com/wp-content/uploads/2017/05/feedback_art_ov.png) · [Cartoon Network clip](https://www.youtube.com/watch?v=CnTS1_7VAbE).

## Open and test

Open the source in Blender 5.1 and select `Feedback_Rig` in Pose Mode. In the Scripting workspace, run `feedback_pose_examples.py`. Set `AMOUNT` to 1 for the extended pose, -1 for the brace, or 0 to return to rest. In a working copy, `feedback_rebuild.py` regenerates the character. To inspect the GLB independently, import it in an empty scene using **File → Import → glTF 2.0**.

## Verification

The editable source and a fresh GLB import each have 53 joints, 166 skinned meshes and 78 outline shells. The model has 41,588 triangles including outlines. Every joint was exercised individually. Across 17 sampled poses, the tested anatomy edges stayed within the 0.45–1.8 rest-length range, and source and export positions agreed within 0.000018 Blender units. All vertices have normalized skin weights with at most four influences.

Studio import, gameplay-distance outline visibility, a place checkpoint and asset IDs are pending. The GLB contains the rig in its rest pose. The motion preview demonstrates hand-posed tests.

## Next step

Import the skinned GLB in a Studio test place. Check the elbow, fingertip contacts and cable tips through a reach, then record the checkpoint and relative scale.
