# Echo Echo

Roster entry ten uses Echo Echo's *Alien Force* look. The oversized white head, angled green eyes, downturned mouth, ear receivers, wrist discs and cassette shins follow the character drawing. The episode still guided the open speaker shape. The pack depth, cable route around the shoulders and intermediate mouth shapes are interpretations for this model. [Character drawing](https://ben10hero.com/wp-content/uploads/2016/10/echo_echo-1.png) · [Episode still](https://ben10hero.com/wp-content/uploads/2016/10/b10r2_134.png)

![Echo Echo in neutral stance](EchoEcho_Preview.png)

## Open and inspect

- Open [EchoEcho.blend](EchoEcho.blend) in Blender 5.1. Press **F12** for the neutral portrait. The modeling scripts, palette, camera and lights are embedded.
- Select **EchoEcho_Head** and open **Object Data Properties → Shape Keys → Sonic Mouth**. Drag the value from 0 to 1 to open the speaker, lower the chin and narrow the eyes. The face and the outline share this control.
- Import [EchoEcho.glb](EchoEcho.glb) into an empty scene to test the export. The GLB contains the same mouth control and opens at neutral. Run **echoecho_rebuild.py** in a copy of the Blender source to regenerate the character.
- Compare the [turnaround](EchoEcho_Turnaround.png) and [open speaker detail](EchoEcho_Sonic.png). The motion below was rendered from the reimported GLB.

![Sonic Mouth morph from the reimported GLB](EchoEcho_Speaker.gif)

## Verification

The Blender rebuild reproduced the mesh coordinates, topology, palette UVs and mouth targets. The GLB contains 19 mesh objects, a packed palette, single-sided outlines and one mouth morph shared by the head's two materials. There are 18,618 surface triangles and 16,394 outline triangles. The largest mesh has 9,088 triangles.

The reimported mouth passed neutral, 25%, 50%, 75% and fully open checks, then returned to its original neutral coordinates. Both the face and outline moved, and triangle areas stayed positive at every sampled mouth position. Matched renders also confirmed that toggling the outlines changed the visible contour at both endpoints.

## Studio speaker pose

Import [EchoEcho.glb](EchoEcho.glb) and the [open speaker head](EchoEcho_SonicHead.glb) at the same origin and scale. For the shout pose, hide the neutral head and display the open head at the neutral head’s transform. Keep the same receiver and body meshes. Both head surfaces and their outlines are included. The Blender mouth control provides the visual guide for future joint-driven animation. [Roblox facial animation support](https://create.roblox.com/docs/onboarding/artists#rigs-and-animation)

The two reimported heads matched at full opening across all 5,106 painted triangles and 3,982 outline triangles, including their winding and palette UVs. Studio placement and visibility still need a test in the shared place.

## Handoff

Review the likeness and proportions, then rig the body and pose-test the receiver cables, hand discs and shin panels. Studio import, an asset ID, and the gameplay sound wave and duplication effects are pending.
