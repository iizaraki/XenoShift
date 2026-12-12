# Echo Echo

**Current game asset.** The outline-free normal form has 18,618 triangles. The original modeling notes and previews below include the former outline pass. [Current geometry and Studio verification](../../../docs/OUTLINE_REMOVAL.md).

Roster entry ten uses Echo Echo's *Alien Force* look. The oversized white head, angled green eyes, downturned mouth, ear receivers, wrist discs and cassette shins follow the character drawing. The episode still guided the open speaker shape. The pack depth, cable route around the shoulders and intermediate mouth shapes are interpretations for this model. [Character drawing](https://ben10hero.com/wp-content/uploads/2016/10/echo_echo-1.png) · [Episode still](https://ben10hero.com/wp-content/uploads/2016/10/b10r2_134.png)

![Echo Echo in neutral stance](EchoEcho_Preview.png)

## Rig and shoulder cables

Echo Echo’s approved model has 38 bones. Each cable is fixed to the ear receiver at one end and the backpack at the other. The span follows the clavicle and upper arm. In Pose Mode, rotate **CableGuide.L** or **CableGuide.R** to adjust the bend on that side. The cable and its outline use matching weights.

![Front view and rear cable close-up of the reimported rig reaching left and right](EchoEcho_Rig.gif)

## Open and inspect

- Open [EchoEcho.blend](EchoEcho.blend) in Blender 5.1. Press **F12** for the neutral portrait. The modeling scripts, palette, camera and lights are embedded.
- To play the rig check, select **EchoEcho_Rig**, choose **EchoEcho_RigCheck** in the Dope Sheet’s **Action Editor**, and play frames 1–53. Turn on viewport overlays to select individual bones in Pose Mode. The action is saved in the Blender file. The GLBs open in their bind poses.
- Select **EchoEcho_Head** and open **Object Data Properties → Shape Keys → Sonic Mouth**. Drag the value from 0 to 1 to open the speaker, lower the chin and narrow the eyes. The face and the outline share this control.
- Import [EchoEcho.glb](EchoEcho.glb) into an empty scene to test the export. The GLB contains the same mouth control and opens at neutral. Run **echoecho_rebuild.py** in a copy of the Blender source to regenerate the character.
- Compare the [turnaround](EchoEcho_Turnaround.png) and [open speaker detail](EchoEcho_Sonic.png). The motion below was rendered from the reimported GLB.

![Sonic Mouth morph from the reimported GLB](EchoEcho_Speaker.gif)

## Verification

The Blender rebuild reproduced the mesh coordinates, topology, palette UVs and mouth targets. The GLB contains 19 mesh objects, a packed palette, single-sided outlines and one mouth morph shared by the head's two materials. There are 18,618 surface triangles and 16,394 outline triangles. The largest mesh has 9,088 triangles.

The reimported mouth passed neutral, 25%, 50%, 75% and fully open checks, then returned to its original neutral coordinates. Both the face and outline moved, and triangle areas stayed positive at every sampled mouth position. Matched renders also confirmed that toggling the outlines changed the visible contour at both endpoints.

The saved Blender source rebuilt the geometry and weights. Each of the 38 bones was exercised independently in the source and in both reimported GLBs. The 19 meshes have normalized weights and at most four influences per vertex. All ten outlined regions tracked their matching surfaces, including the wrist discs, fingers, shins and both cables. Across the two combined reaches, the cable ends stayed within 0.000001 Blender units of their receiver and backpack anchors.

Across all 53 review frames, the deformation check found zero unweighted vertices and zero edges outside 0.45–1.8 times their rest length in all three files. The neutral and open-mouth exports share bone names, bind matrices and weights.

## Studio speaker pose

Import the [neutral rig](EchoEcho.glb) and [fully open sonic rig](EchoEcho_Sonic.glb) side by side at the same scale. Each is a complete skinned character. Turn the head and raise either arm to check each cable from behind, then check its outline at gameplay camera distance. The standalone [open speaker head](EchoEcho_SonicHead.glb) is also available for a head-swap implementation. The Blender mouth control provides the visual guide for future joint-driven animation. [Roblox facial animation support](https://create.roblox.com/docs/onboarding/artists#rigs-and-animation)

The two reimported heads matched at full opening across all 5,106 painted triangles and 3,982 outline triangles, including their winding and palette UVs. Studio placement and visibility still need a test in the shared place.

To regenerate the full sonic variant, export the neutral character collection as **EchoEcho.glb** beside the Blender file with skinning and shape keys enabled and animations disabled. Run its embedded **ee_export_sonic.py** text block.

## Handoff

Modeling and rigging are complete in Blender. Next, test both full rigs in Studio and record the place checkpoint, scale, cable clearance and asset IDs. Gameplay sound waves and duplication effects are pending.
