# Atomix · Omniverse

**Current game asset.** The outline-free normal form has 36,198 triangles. The original modeling notes and previews below include the former outline pass. [Current geometry and Studio verification](../../../docs/OUTLINE_REMOVAL.md).

Roster entry 19. The owner approved the Omniverse likeness. The Blender source and GLB now contain the 40-bone rig.

![Atomix from the front, side and back with a face detail](Atomix_Turnaround.png)

[Blender source](Atomix.blend) · [Skinned GLB](Atomix.glb) · [Portrait](Atomix_Preview.png) · [Detail](Atomix_Detail.png)

## Design

Atomix wears broad ivory chest armor over a black undersuit. The pointed helmet sits above a long jaw plate with two green fasteners. The chest hourglass, shoulder lenses and forearm canisters carry a packed green bubble pattern. The smaller Omnitrix sits on the belt. Raised knuckles, wrist bolts and flared shin armor carry the shape around to the profile.

[Omniverse design drawing](https://ben10hero.com/wp-content/uploads/2018/02/omniverseatomix.png) · [Episode still](https://ben10hero.com/wp-content/uploads/2018/04/fafbm_661.png) · [Cartoon Network appearance](https://www.youtube.com/watch?v=8ExGSqxwjhA).

## Rig preview

![Atomix bending both arms and legs, from the front and in profile](Atomix_Rig.gif)

Open `Atomix.blend` in Blender 5.1. Frame 1 is the approved rest pose. Play frames 1–49 to see the canisters swing and the wrists, fingers, knees and ankles articulate. Select `Atomix_Rig` in Pose Mode to try individual joints. The embedded `atomix_rebuild.py` rebuilds the mesh, rig, weights and check action in a working copy. Import `Atomix.glb` in an empty scene to inspect the skinned rest asset. The demonstration action lives in the Blender source.

The pauldron and shoulder lens follow the upper arm. Each forearm canister, both end caps and their bolts follow the forearm. The hand turns independently at the wrist. Each digit has two joints. The chest dial follows the chest, the belt Omnitrix follows the pelvis, and the crest follows the helmet.

## Verification

The rebuild reproduced the saved mesh positions and weights. The GLB has one 40-bone skin, 210 skinned meshes and 66,386 triangles, including the 97 outline shells. All vertices have normalized weights. Every shell has the same weights as its corresponding surface. Each bone was exercised individually in the source and fresh GLB import.

The full-body check sampled 17 poses plus independent 90° bends of both elbows and knees. The upper arms, forearm caps, wrist flanges, knee bearings and boots stayed joined at the tested sockets. No tested edge passed the deformation thresholds of 45% and 180% of its rest length. The seven compared source and export poses matched within 0.000005 Blender units. The front and profile preview was rendered from the reimported GLB.

## Animated liquid in Roblox Studio

The six green chambers animate in XenoShift place `111745467845008`. At checkpoint **15**, the replacement `Workspace.Atomix` stands between Way Big and Alien X, near `(106.8, 0, -28)`. His visible height is 11 studs. Press **Play** and walk along the lineup to see the bubbles move. The display root is anchored.

[Watch the liquid circulate during the bent-arm playtest](Atomix_Studio_Liquid.mp4) · [Client script](../../../src/client/AtomixLiquid.client.luau) · [Original reactor tile](Atomix_ReactorCells.png).

| Exported surface | Follows |
| --- | --- |
| `Atomix_ChestEnergy` | Chest |
| `Atomix_CrownCore` | Head |
| `Atomix_ShoulderCell.L`, `Atomix_ShoulderCell.R` | Corresponding upper arm |
| `Atomix_ForearmCell.L`, `Atomix_ForearmCell.R` | Corresponding forearm |

The Edit model carries the `AtomixReactorLiquid` tag on each of the six MeshParts above. The LocalScript named `AtomixLiquid` in `StarterPlayer.StarterPlayerScripts` adds local Texture projections to the chamber geometry in Play. Each chamber scrolls the imported tile (`rbxassetid://139048433205746`) with its own phase and period. The original SurfaceAppearance remains on the part for the Edit view. The script updates nearby chambers at up to 24 Hz. It works with the place’s current experience settings.

For a fresh GLB import, tag the six named MeshParts and install the linked LocalScript in StarterPlayerScripts. Clones of the prepared Studio model inherit the tags. Use an unanchored root when building a playable character.

In a Studio client, all 36 projections changed offset, both forearm canisters kept the moving pattern through elbow bends, and the client clone created one set of projections. Removing and restoring a chamber tag removed and restored its projections. The saved rig is in its rest pose. The current import uses the source green casings, ivory ceramic armor, dark undersuit and bright optics. [Roster heights and Studio materials](../../../docs/STUDIO_ROSTER_LINEUP.md).
