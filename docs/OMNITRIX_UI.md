# Omnitrix selector

[Open the editable Figma file](https://www.figma.com/design/WAaNimAxSBbJ1U0OkWtD3H/XenoShift-Omnitrix?node-id=2-3). **Framewisp / Import** has nine original screen layouts and 27 earlier individual HUD frames. Use [checkpoint 49](#studio-watch-checkpoint) for the current gameplay HUD. Figma still shows the earlier rounded controls and an earlier watch and charge design. The new finishes and meter edges are in the Studio exports. The Starter plan limit blocked the last edit. Review the Studio previews below before sending any new frames. **Play / Omnitrix** contains the clickable prototype and its components. Keep the prototype page out of the Studio import.

| Try it in Figma | Frame size | Watch HUD | First ten | Last ten |
| --- | --- | --- | --- | --- |
| [PC](https://www.figma.com/proto/WAaNimAxSBbJ1U0OkWtD3H/XenoShift-Omnitrix?page-id=6%3A62&node-id=6-8231&starting-point-node-id=6%3A8231&scaling=scale-down&content-scaling=fixed) | 1440 × 900 | [OmnitrixPCHUD](https://www.figma.com/design/WAaNimAxSBbJ1U0OkWtD3H/XenoShift-Omnitrix?node-id=2-2) | [OmnitrixPC01](https://www.figma.com/design/WAaNimAxSBbJ1U0OkWtD3H/XenoShift-Omnitrix?node-id=2-3) | [OmnitrixPC02](https://www.figma.com/design/WAaNimAxSBbJ1U0OkWtD3H/XenoShift-Omnitrix?node-id=2-4) |
| [Phone landscape](https://www.figma.com/proto/WAaNimAxSBbJ1U0OkWtD3H/XenoShift-Omnitrix?page-id=6%3A62&node-id=6-30787&starting-point-node-id=6%3A30787&scaling=scale-down&content-scaling=fixed) | 852 × 393 | [OmnitrixPhoneHUD](https://www.figma.com/design/WAaNimAxSBbJ1U0OkWtD3H/XenoShift-Omnitrix?node-id=2-5) | [OmnitrixPhone01](https://www.figma.com/design/WAaNimAxSBbJ1U0OkWtD3H/XenoShift-Omnitrix?node-id=2-6) | [OmnitrixPhone02](https://www.figma.com/design/WAaNimAxSBbJ1U0OkWtD3H/XenoShift-Omnitrix?node-id=2-7) |
| [Phone portrait](https://www.figma.com/proto/WAaNimAxSBbJ1U0OkWtD3H/XenoShift-Omnitrix?page-id=6%3A62&node-id=6-53945&starting-point-node-id=6%3A53945&scaling=scale-down&content-scaling=fixed) | 393 × 852 | [OmnitrixPortraitHUD](https://www.figma.com/design/WAaNimAxSBbJ1U0OkWtD3H/XenoShift-Omnitrix?node-id=2-8) | [OmnitrixPortrait01](https://www.figma.com/design/WAaNimAxSBbJ1U0OkWtD3H/XenoShift-Omnitrix?node-id=2-9) | [OmnitrixPortrait02](https://www.figma.com/design/WAaNimAxSBbJ1U0OkWtD3H/XenoShift-Omnitrix?node-id=2-10) |

![PC watch with Heatblast selected](images/omnitrix-pc.png)

### Review the Figma flow

1. Tap or click the watch at the top center. The dial opens with Heatblast highlighted.
2. Choose a power symbol. The ring, name, DNA number and special update together. Each page follows the [roster](ALIEN_ROSTER.md) in clockwise order from the top. The specials come from the [normal-form movesets](NORMAL_FORM_MOVESETS.md).
3. Use either arrow to switch between pages. The second starts with Lodestar and ends with Alien X.
4. Press **Select** or the central watch to return to the HUD with the chosen move names and accent color. Reopen the watch to review that selection. The close button returns to the initial HUD in this prototype.

All 20 entries are open for review. The prototype grants no gameplay unlocks. Checkpoint 51 validates transformation requests and cooldowns on the server. Heatblast, Four Arms and XLR8 start unlocked. Other slots show a [translucent lock and level requirement](images/watch-locked-slots.jpg). Selecting a different symbol turns the dial toward it.

[Landscape phone preview](images/omnitrix-phone.png) · [Portrait phone preview](images/omnitrix-portrait.png)

### Framewisp transfer

The original PC watch arrived via Framewisp in checkpoint **35**. Its disabled import is kept as an artwork source. The current Studio selector already works. For future artwork refreshes, import one menu at a time into a separate disabled screen. Reimporting a frame with a new code can create a second copy.

1. Open [Framewisp in Figma](https://www.figma.com/community/plugin/1657351737524801007) and sign in with Roblox. Install the [Studio plugin](https://create.roblox.com/store/asset/95374365998986/Framewisp). If the store listing is down, follow [Framewisp’s manual instructions](https://framewisp.com/) for the Studio Plugins folder. Use one copy.
2. Select the desired menu frame on the import page. Choose **Send to Studio → Live** in Figma, pair with the Live panel in Studio, and turn on **Live Sync** and **Auto-sync** in Studio. Keep both panels open in Edit mode. Use the manual send on Free. Alternatively, choose **Code** in both plugins for a one-off import. See the [Framewisp guide](https://framewisp.com/docs).
3. Inspect the hierarchy in `StarterGui` before sending **OmnitrixPC02**. Use the landscape phone menus on mobile. Portrait designs are retained for reference. Only one layout and one state should be visible at a time.
4. Keep the square wheel proportional and center it within the safe area reserved for it. Verify that touch controls, system insets and the camera leave every button reachable. The phone layouts move the readout beside or below the wheel.
5. Inspect the text mapping. Bangers is the display face. Static captions and decorative artwork use `_image` for fidelity. Changing fields use `_txt` to remain editable. Check any font substitutions in Studio. Inter carries smaller supporting text.

| Layer | Purpose |
| --- | --- |
| `CityPreview_ignore` | Preview skyline only. The live city should be visible behind the UI. |
| `Shade` | Open menus use a 78% opaque dark fill. Check for 0.22 background transparency in Studio. The closed HUD has no shade. |
| `OpenWatch_button` | Open the selection wheel. The green bar below the watch shows remaining charge. |
| `Slot01_button` through `Slot20_button` | Select a roster index. Keep icons and captions inside their slot. |
| `Glyph_image` and `Highlight_image` | Normal and focused appearances. Check whether the importer skipped hidden highlight layers. |
| `AlienName_txt`, `Channel_txt` and `Special_txt` | Update all three fields when focus changes. |
| `Previous_button` and `Next_button` | Change pages. |
| `Select_button` and `ConfirmWatch_button` | Confirm the highlighted choice. |
| `Close_button` | Cancel. Preserve the player's actual equipped form in game. |

### Studio watch checkpoint

Open XenoShift place **111745467845008**, Team Create checkpoint **57** or later. This is a saved, unpublished version. The HUD and two-page selector are editable under `StarterGui.CombatHUD`. Press Play and click the top-center watch. Choose a symbol to review its DNA number and special, then confirm with **Select** or the center watch. Reopening remembers the current choice. Closing with **X** or Backspace discards the pending choice. Left and right arrows switch pages, and Enter confirms.

![Second page of the Studio selector with Alien X highlighted](images/selector-studio-pc.jpg)

![First page in the phone simulator with XLR8 highlighted](images/selector-studio-phone.jpg)

Checkpoint 49 previews the chosen moves and ultimate meter color. The [transformation branch](TRANSFORMATIONS.md) changes confirmation to a server request. Human players see the watch and gain their move row on a successful reveal. While the menu is open, move inputs and the mobile movement overlay are suspended.

![PC at full charge with the G prompt](images/combat-hud-pc.jpg)

![Landscape mobile with the separate activation button above Jump](images/combat-hud-phone.jpg)

The original watch image `rbxassetid://115510047313922` is rotated 90° at the top center. Its green meter has no text or time readout. Both bars have a single 1 px edge at design size. The fill uses the full height of the track. Both fills are continuous. At design size, the watch bar is 11 px tall and the ultimate bar is 18 px tall. The ultimate bar has two parallel, forward-slanted ends. The fill, border and glow follow the same angle.

The `InterfaceScale` attribute on `StarterGui.CombatHUD` sets the scale for Play. It defaults to 0.70 for the watch, move deck, mobile activation, selector and close button. Apply it once, after the normal viewport fit. The dimming layer and Roblox movement controls keep their full screen bounds. The ultimate meter is separately centered at 70% of the move row width (336 of 480 design units). Its activation prompt stays above the fill.

**Only the ultimate meter changes color across forms.** Its fill and edge glow follow the alien. Move names and availability change, but every kit uses the same graphite panels, pale lettering and lime lights. Hover and press feedback, guard-bypass marks, the watch, the selector and the mobile button share this palette.

The 88 × 88 move buttons, 94 × 94 alien buttons and 72 × 72 touch control use square faces with 3–4 px corner radii at design size. The watch dial and the arrangement of the 20 choices remain circular. Inset key faces, satin metal edges, white Bangers lettering and green indicator strips give the controls a consistent finish. The selector uses the same materials with a recessed readout and a raised Select button. Diagonal marks identify the last two attacks that bypass guard. Way Big uses three centered cards. A light sweep follows a charge gain. A small spark and a soft edge glow indicate full charge. On PC the 16-unit G prompt sits directly on the filled line with a transparent background. Mobile has a separate button above Jump. Reduced motion suppresses these effects.

### Rebuild or replace a part

1. Keep the old Framewisp PC HUD and portrait menu disabled. The [10 HUD models](../assets/ui/combat-hud/) and [28 selector models](../assets/ui/selector/) are editable, script-free replacements. Each file contains one part or control. The two visibility states use separate controls, `Activate` for PC and `ActivateTouch` for mobile.
2. For a fresh install, put [HudKits](../src/shared/HudKits.luau) and [SelectorController](../src/shared/SelectorController.luau) in ReplicatedStorage and [HudCharge](../src/server/HudCharge.luau) in ServerScriptService as ModuleScripts. Run [build-combat-hud.luau](../tools/studio/build-combat-hud.luau) once in the Studio command bar in Edit mode. It builds the whole editable hierarchy, sets `StarterGui.ScreenOrientation` to `LandscapeSensor` and replaces any previously generated template. Back up custom edits first.
3. Follow the [transformation installation table](TRANSFORMATIONS.md#install-in-the-existing-place) for the complete set of scripts on this branch. Checkpoint 49 contains the earlier five-script preview.
4. To replace a single part, insert the matching model under the parent below, preserving the name and avoiding duplicates. Keep the selector and both activation controls hidden on startup. For manual upgrades from checkpoint 42, also set CombatDeck to 480 × 132 and update CombatHud so the move row keeps its new height. When replacing a container, move its separately exported children to the replacement as well.

| Parent under CombatHUD | Individual files |
| --- | --- |
| Root | OpenWatch, ActivateTouch |
| OpenWatch | WatchCharge |
| CombatDeck | Ultimate, Activate, Move1, Move2, Move3, Move4, Move5 |
| Root | Selector, which includes its Layout frame |
| Selector | Close |
| Selector.Layout | Wheel, Readout |
| Selector.Layout.Wheel | ConfirmWatch, Slot1 through Slot20 |
| Selector.Layout.Readout | Previous, Next, Select |

The dial (`138855322157573`), page arrows, close icon and second-page glyphs reuse Framewisp artwork. The display panel and Select button are native Studio shapes. The new Select button replaces the original flat plate. The first ten symbols are Studio shapes based on the PC reference. The other ten use a centered clip to hide the round rim of each imported icon. The builder lists every asset ID and recreates the controls independently of Framewisp’s runtime scripts.

### Test move cooldowns

Press 1 and 2 together as Heatblast. Only the first move should start. If Fireball starts, its square darkens, then clears from top to bottom over 3 seconds. It has no added line or countdown. After 0.4 seconds, try Flame Burst while Fireball is still recharging. Switching to another form and back must preserve the remaining time. Try the same sequence by tapping on mobile. [All cooldown values](NORMAL_FORM_MOVESETS.md#normal-move-cooldowns).

Select [XLR8](XLR8_COMBAT.md) and check four numbered attacks. Slots 3 and 4 carry the guard-bypass marks. **R** on PC and **Ultra Speed** on touch launch a separate 15-second boost. Its 25-second recharge begins after the boost.

Start with XLR8’s cyan meter empty. Deal 100 points of actual damage and check that the meter is one-third full. After dealing 300 damage in total, finish the current move and press **G** or tap **Activate**. Check that all four move names change, the meter drains over 45 seconds and existing slot cooldowns continue across both transitions.

The client sends the expected form and slot to `ReplicatedStorage.MoveInput`. The server checks the assigned form, living character, slot, active action and cooldown before acknowledging the requesting player. For a server-assigned form, the server-only event `ServerScriptService.MoveCooldowns.MoveStarted` supplies the player, form, slot, action end and cooldown end. XLR8 uses this event to start combat. Move timers last for the player’s current server session.

### Test and connect gameplay

On the transformation branch, select Heatblast with the watch before running this test. In Play, switch the command bar to **Server**. This temporary test applies damage to a disposable target.

```luau
local p = game.Players:GetPlayers()[1]
local meter = require(game.ServerScriptService.HudCharge)
assert(p:GetAttribute("ActiveAlien") == "Heatblast", "Select Heatblast first")
local dummy = Instance.new("Model")
local target = Instance.new("Humanoid")
target.RequiresNeck = false
target.Parent = dummy
dummy.Parent = workspace
meter.applyDamage(p, target, 62)
task.wait(1)
meter.applyDamage(p, target, 38)
dummy:Destroy()
```

- At 62% the activation control stays hidden. At 100% PC shows **Press G to activate**. Mobile shows **Activate** above Jump. The watch continues draining independently. This Heatblast test checks the prompt. Use XLR8 to test the playable Ultimate attacks.
- Client BindableEvents under CombatHUD are `WatchRequested`, `SelectionRequested(name)`, `MoveRequested(index, name)` and `UltimateRequested`. The 20 kits share 97 numbered slots. Use 1–4 for XLR8, 1–3 for Way Big and 1–5 for all other forms, or tap the corresponding buttons. The local MoveRequested signal fires on acceptance for the displayed form. The full-charge control and G emit the same activation request. Input alone grants no charge. Move input is disabled while human.
- The combat resolver must validate eligibility and pass post-guard damage to `HudCharge.applyDamage` exactly once. That method applies damage itself and credits health lost. A full bar requires 300 HP of damage for XLR8 and 100 HP for every other form. The server controls `ActiveAlien`, `WatchCharge` and `UltimateCharge`. Form changes reset the lower meter. Call `spendUltimate` only after the server accepts activation.
- Checkpoint 49 passed a single-client Studio test on PC and the Galaxy A06 simulator in both landscape orientations. Checked 20 kits, 98 timing pairs, both meters and the full-charge controls. Two Fireball taps during one cooldown gave one start. In a Way Big test, ten invalid requests were rejected and only one of fifteen rapid requests started. Two-client and physical-phone testing remain open.
- Earlier checks covered all 20 form colors against HudKits and verified fixed move and mobile accents across the roster. Verified all 20 slot names, DNA numbers, specials, two pages of ten and the confirm and cancel paths. Verified both landscape orientations on a simulated Galaxy A06, all 20 normal kits including text fit and bypass marks, the touch request, and keyboard input on PC. Temporary targets covered blocked damage, self hits, overkill, repeated spending and independent meter values. Physical-device testing remains open.

### Next step

Sync the current HUD back to Figma when access returns. Preserve the separate controls, continuous meters, angled ultimate bar and cooldown animation. Verify the [server transformation flow](TRANSFORMATIONS.md) with two clients and check XLR8’s four attacks, Ultra Speed and Ultimate controls on a physical phone.
