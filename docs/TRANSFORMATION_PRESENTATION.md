# Transformation presentation

Use the two owner-supplied GALVAN clips by ichi as the visual reference. In the boss clip, the dark figure and bright watch read in front of a fallen boss even at a distance. The arena clip shows the hover from below, with the arms down and the feet suspended above the floor. Use the watch selection, brief green flash and clear third-person reveal as direction for XenoShift’s own effects. Keep the reveal readable from another player’s camera during fights.

## Sound on reveal

Every successful transformation plays the incoming alien’s own sound once, including a later transformation back into the same species. The owner will supply the recordings or Roblox audio IDs. Store the numeric portion of each uploaded ID as a string in that species’ `RevealSoundId` field. Normal and ultimate can use the same species recording. Playback starts when the alien becomes visible to other players. Opening the dial, highlighting an alien, failing validation or cancelling before reveal produces no alien cue.

[TransformationAudio.luau](../src/server/TransformationAudio.luau) is a server ModuleScript. Place it alongside the morph controller in ServerScriptService. On a committed reveal, call the returned function with the active character’s root part, a monotonically increasing transformation revision on that root, and the selected species’ sound ID. On a return to human, pass the new revision and `nil` to end the previous cue. Destroy the old root with its character when swapping characters. The hook plays one spatial sound at the character so nearby players can hear it. A missing ID allows the reveal to continue silently.

## Fixed Alien X hover

Both forms use the stance baked into their skinned GLBs. Keep the head level, arms hanging beside the hips, fingers relaxed, legs close and toes down. On idle, travel, braking and turning, translate or turn the movement root as a unit. Keep a visible gap beneath the toes. Locomotion adds zero joint motion, bob, run cycles or footsteps. Space Fold preserves this stance and the landing altitude selected by the movement controller.

[AlienXVisual.luau](../src/server/AlienXVisual.luau) mounts a clone of the imported visual on the existing movement root. Place this ModuleScript alongside the morph controller. Use a clean mesh-and-bones Model template with the rest pose intact and no animation scripts. Pass a form-specific `CFrame` offset from the carrier root to the **imported Model pivot**. For a first comparison, leave a gap from the floor to the toes of about 18% of the visible model height, as in the Blender glide previews. Tune that value at the gameplay camera after import. The clone’s parts follow the root by weld and carry no collision or mass. The existing controller owns hitboxes, altitude, input, and the visible avatar swap. Its footsteps and locomotion tracks should be disabled while presenting either Alien X form, then restored when leaving the form. Destroy the returned visual when the form ends.

```lua
-- Inside the server's successful transformation reveal.
local playReveal = require(script.Parent.TransformationAudio)
local mountAlienX = require(script.Parent.AlienXVisual)

-- form is the validated species/form configuration; root is a BasePart.
-- The caller disposes of the previous visual when committing the new form.
if form.Species == "Alien X" then
    currentVisual = mountAlienX(form.VisualTemplate, root, form.RootToVisualPivot)
end
playReveal(root, revision, form.RevealSoundId)
```

## Studio acceptance

1. Import both GLBs at the same scale. Check the dial, horns, both profiles and the rear view. Set each visual pivot offset. White outlines are a separate Studio pass.
2. Stand still, glide, strafe, turn, stop and teleport. Watch the feet, fingers and shadow from the front, side and rear. They should maintain the same stance and stay clear of level ground. Verify the controller holds altitude after an airborne teleport.
3. With the owner’s audio IDs, transform into two different aliens, revert, and select the first again. Each reveal should play its species’ cue once. Reject a cooldown-blocked switch, cancel selection, and retry a duplicate reveal. These actions should produce no extra cue.
4. Repeat with a second client nearby. Confirm spatial audio, visible hover, clean replacement on death or respawn, and restoration of ordinary footsteps after leaving Alien X. Record the test place checkpoint, import scale, sound IDs and observed results in the PR.
