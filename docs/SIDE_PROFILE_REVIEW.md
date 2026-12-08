# Alien side-profile review

Ten character models preceding Lodestar were reviewed from the front and side using their game exports. Each before-and-after pair uses the same orthographic camera, framing and neutral pose. The changes add thickness along the front-to-back axis.

## Revised models

| Alien | Region | Probe (X, Z) | Previous depth | Revised depth | Change |
| --- | --- | --- | ---: | ---: | ---: |
| [Humungousaur](../assets/aliens/humungousaur/Humungousaur_ProfileReview.png) | Ribs under the tan chest plates | 0.49, 4.42 | 2.213 | 2.624 | +19% |
| [Four Arms](../assets/aliens/four-arms/FourArms_ProfileReview.png) | Upper rib cage | 0.22, 3.46 | 0.914 | 1.175 | +29% |
| [Diamondhead](../assets/aliens/diamondhead/Diamondhead_ProfileReview.png) | Chest behind the suit | 0.28, 3.21 | 0.712 | 0.911 | +28% |
| [Heatblast](../assets/aliens/heatblast/Heatblast_ProfileReview.png) | Basalt chest | 0.135, 2.32 | 0.488 | 0.598 | +23% |
| [Swampfire](../assets/aliens/swampfire/Swampfire_ProfileReview.png) | Upper trunk | 0.14, 4.19 | 0.496 | 0.635 | +28% |

Each probe records the distance between the front and back surface at a fixed lateral position X and height Z in Blender units. Use the same coordinates on the two neutral GLBs to repeat a measurement. Height and frontal width match the previous exports vertex for vertex within 0.000004 units.

## Other profiles

- **XLR8** has a pitched-forward torso, projecting snout and long counterbalancing tail. His lean side silhouette suits a runner.
- **Cannonbolt** carries substantial depth in the chest, abdomen and back shell. His rolled export already forms a ball.
- **Rath** has a projecting chest, a tapered waist and thick forearms that read clearly from the side.
- **Big Chill** has a narrow insect-like thorax. His spread wings and folded cloak give the two forms their distinct profiles.
- **Echo Echo** already has a deep helmet and a projecting backpack. Both the neutral and open-mouth exports were inspected.

![Matched front and profile views of the five retained silhouettes](reference/Reviewed_Side_Profiles.png)

## Rig and export checks

The five revised GLBs retain their skeletons, bind matrices, weights, triangle indices, UVs, material settings and embedded images. Their rendered surface vertices matched the editable Blender sources to within 0.000013 Blender units. The embedded profile stages can be rerun. Swampfire’s full character rebuild reproduced the revised geometry.

A 33-frame reach and turn exercised both sides in the previous and revised Blender files and in fresh GLB imports. Every vertex had normalized deform weights, rest drift was below 0.00001 Blender units and each skinned outline moved with its rig. For every mesh, the highest count of edges outside 45–180% of rest length stayed level or fell. Humungousaur still shows some localized stretch in the arm outlines at the deepest reach, as in the previous rig. His 17 isolated joint tests also passed in the source and the GLB. All eight of Diamondhead’s tagged arm panels retained their flat faces.

All six combat clips from Heatblast’s animation PR played on the deeper mesh in a local copy of its source. When combining the two branches, start with the animated Blender file, run **Heatblast_Profile.py** in Blender’s Text Editor, then save it beside the revised GLB. The profile stage uses stored baseline depths, so rerunning it produces the same geometry. [Profile script](../assets/aliens/heatblast/Heatblast_Profile.py) · [Animation PR #20](https://github.com/iizaraki/XenoShift/pull/20)

## Next check

Import the five revised GLBs in a Studio test place. Start with Humungousaur beside Rath at the gameplay camera distance and check the shoulder contour as he reaches. Then check spacing between Four Arms’ upper and lower arms and Heatblast’s guard against his chest. Record the place checkpoint and the resulting asset IDs.
