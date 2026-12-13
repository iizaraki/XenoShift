# Heatblast model and rig

Open the [new model and Studio setup](remodel/README.md) for the current art pass. The [remodeled skin](remodel/Heatblast_Remodel.blend) keeps the chest dial, skeleton and 15 actions. Studio checkpoint **74** uses the [remodeled skin](remodel/Heatblast_Remodel.glb) with animated fire in slot 1. The earlier template remains in `ServerStorage.HeatblastBeforeRemodel.Original`.

[Run and sprint in Studio](remodel/Heatblast_Studio_Run.mp4) · [Idle and fire in daylight and at night](remodel/Heatblast_Studio_Lighting.mp4)

![Heatblast remodel in Blender](remodel/Heatblast_Remodel_Action.png)

## Earlier skin

[Heatblast.blend](Heatblast.blend) and [Heatblast.glb](Heatblast.glb) preserve the previous art pass. The remaining notes describe that version.

![Heatblast in a relaxed standing pose](Heatblast_Preview.png)

## Side profile

The chest plates and molten seams now follow a deeper rib cage. The added depth tapers out below the throat. Chest depth at the review point went from 0.488 to 0.598 Blender units (+23%). [Profile comparison](Heatblast_ProfileReview.png) · [Measurements and rig checks](../../../docs/SIDE_PROFILE_REVIEW.md)

The [Blender profile script](Heatblast_Profile.py) also applies the same change to the animated source in [PR #20](https://github.com/iizaraki/XenoShift/pull/20).

The skull sits forward over a short basalt throat. The chin projects over a modeled underside, and the collar widens into the shoulders. The brow and cheekbones carry the red skull markings. Four curved flame tips grow from the same mesh as the forehead.

[Compare the previous and revised models at the same angle, then inspect the revised profile](Heatblast_Neck.png).

## Asset record

| Property | Value |
| --- | --- |
| Version | 2.2, classic-series interpretation |
| Authoring | XenoShift, modeled and rigged through the Blender Lab MCP extension in Blender 5.1.2 |
| Geometry | One skinned mesh, 5,059 source vertices, 9,888 triangles |
| Skeleton | 31 bones including the root and three VFX sockets. The head, torso, arms, individual digits, legs, and feet can be posed. |
| Surface | One UV set and one material. The [base color](Heatblast_Color.png) follows the beveled chest and arm plates and the molten seams. The [emissive map](Heatblast_Emissive.png) isolates the glowing areas. Both 2,048 × 2,048 maps are packed into the Blender file and embedded in the GLB. |
| Orientation | Upright on +Z and facing -Y in Blender. The floor is at the feet, with the root at the origin. |
| Studio status | The existing playable version uses a 6.5-stud template in slot 1. See [animation controls](animations/README.md). |
| Design source | Ben 10's classic Heatblast. The mesh and maps were authored for XenoShift using visual reference, including [designer Dave Johnson's concept sheet](https://x.com/TheDevilpig/status/1007968869397483523). Character licensing for public distribution is unverified. |

## Combat animations

The [three punches and two-handed guard](animations/README.md) include a motion preview, six FBX clips, contact times and Studio test steps. The actions are also saved in the Blender source.

## Open and pose

1. Open the Blender source. The mesh is saved in a relaxed A-pose. To see the skeleton, turn on **Viewport Overlays**, select **Heatblast_Rig** in the Outliner, and switch to **Pose Mode**.
2. Rotate **UpperArm.L**, then **Forearm.L**, to aim the left hand. Rotate the **Finger** and **Thumb** bones to change the hand shape. Use **FX_Palm.L**, **FX_Palm.R**, and **FX_Crown** as effect attachment targets.
3. To clear a test pose, select all bones in Pose Mode and use **Pose → Clear Transform → All**. The presentation camera and lights are in their own collection. The GLB contains only the character and its rig.

![Pose test of Heatblast reaching forward](Heatblast_Pose.png)

## Verification and next use

The saved Blender source was reopened and the GLB was separately reimported into Blender. Both passed deformation checks for the shoulder, forearm, hand, finger, head, thigh, shin, and foot. Clearing each test rotation returned the mesh to its bind pose. Vertex weights were normalized and the GLB retained one skinned mesh, one material, and all 31 bones. A topology check traced a closed surface from the chest through the throat, skull and flame tips. Four additional poses turned the head left and right and tilted it up and down. The jaw and collar met in each pose, the chest edge stayed anchored, and clearing the pose restored the bind shape in both files. A separate left/right test checked that the rock on each arm stayed in place when the opposite shoulder rotated.

Use the [new import checklist](remodel/README.md#studio-import) for the replacement. Keep this earlier version for comparison and rollback.
