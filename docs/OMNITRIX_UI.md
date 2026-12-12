# Omnitrix selector

[Open the editable Figma file](https://www.figma.com/design/WAaNimAxSBbJ1U0OkWtD3H/XenoShift-Omnitrix?node-id=2-3). The **Framewisp / Import** page has nine clean frames. **Play / Omnitrix** contains the clickable prototype and its components. Keep the prototype page out of the Studio import.

| Try it in Figma | Frame size | Watch HUD | First ten | Last ten |
| --- | --- | --- | --- | --- |
| [PC](https://www.figma.com/proto/WAaNimAxSBbJ1U0OkWtD3H/XenoShift-Omnitrix?page-id=6%3A62&node-id=6-8231&starting-point-node-id=6%3A8231&scaling=scale-down&content-scaling=fixed) | 1440 × 900 | [OmnitrixPCHUD](https://www.figma.com/design/WAaNimAxSBbJ1U0OkWtD3H/XenoShift-Omnitrix?node-id=2-2) | [OmnitrixPC01](https://www.figma.com/design/WAaNimAxSBbJ1U0OkWtD3H/XenoShift-Omnitrix?node-id=2-3) | [OmnitrixPC02](https://www.figma.com/design/WAaNimAxSBbJ1U0OkWtD3H/XenoShift-Omnitrix?node-id=2-4) |
| [Phone landscape](https://www.figma.com/proto/WAaNimAxSBbJ1U0OkWtD3H/XenoShift-Omnitrix?page-id=6%3A62&node-id=6-30787&starting-point-node-id=6%3A30787&scaling=scale-down&content-scaling=fixed) | 852 × 393 | [OmnitrixPhoneHUD](https://www.figma.com/design/WAaNimAxSBbJ1U0OkWtD3H/XenoShift-Omnitrix?node-id=2-5) | [OmnitrixPhone01](https://www.figma.com/design/WAaNimAxSBbJ1U0OkWtD3H/XenoShift-Omnitrix?node-id=2-6) | [OmnitrixPhone02](https://www.figma.com/design/WAaNimAxSBbJ1U0OkWtD3H/XenoShift-Omnitrix?node-id=2-7) |
| [Phone portrait](https://www.figma.com/proto/WAaNimAxSBbJ1U0OkWtD3H/XenoShift-Omnitrix?page-id=6%3A62&node-id=6-53945&starting-point-node-id=6%3A53945&scaling=scale-down&content-scaling=fixed) | 393 × 852 | [OmnitrixPortraitHUD](https://www.figma.com/design/WAaNimAxSBbJ1U0OkWtD3H/XenoShift-Omnitrix?node-id=2-8) | [OmnitrixPortrait01](https://www.figma.com/design/WAaNimAxSBbJ1U0OkWtD3H/XenoShift-Omnitrix?node-id=2-9) | [OmnitrixPortrait02](https://www.figma.com/design/WAaNimAxSBbJ1U0OkWtD3H/XenoShift-Omnitrix?node-id=2-10) |

![PC watch with Heatblast selected](images/omnitrix-pc.png)

### Review the flow

1. Tap or click the watch in the upper right. The dial opens with Heatblast highlighted.
2. Choose a power symbol. The ring, name, DNA number and special update together. Each page follows the [roster](ALIEN_ROSTER.md) in clockwise order from the top. The specials come from the [normal-form movesets](NORMAL_FORM_MOVESETS.md).
3. Use either arrow to switch between pages. The second starts with Lodestar and ends with Alien X.
4. Press **Select** or the central watch to return to the HUD with the chosen name. Reopen the watch to review that selection. The close button returns to the initial HUD in this prototype.

All 20 entries are open for review. The prototype grants no gameplay unlocks. In Studio the server still needs to check ownership, cooldowns and transformation eligibility.

[Landscape phone preview](images/omnitrix-phone.png) · [Portrait phone preview](images/omnitrix-portrait.png)

### Framewisp transfer

The PC watch is already in checkpoint **35**. Use the following setup for a clean rebuild. When continuing from that checkpoint, start with **OmnitrixPC01**. Reimporting a frame with a new code can create a second copy.

1. Open [Framewisp in Figma](https://www.figma.com/community/plugin/1657351737524801007) and sign in with Roblox. Install the [Studio plugin](https://create.roblox.com/store/asset/95374365998986/Framewisp). If the store listing is down, follow [Framewisp’s manual instructions](https://framewisp.com/) for the Studio Plugins folder. Use one copy.
2. Start with **OmnitrixPCHUD** on the import page. Choose **Send to Studio → Live** in Figma, pair with the Live panel in Studio, and turn on **Live Sync** and **Auto-sync** in Studio. Keep both panels open in Edit mode. Use the manual send on Free. Alternatively, choose **Code** in both plugins for a one-off import. See the [Framewisp guide](https://framewisp.com/docs).
3. Inspect the new hierarchy in `StarterGui` before sending **OmnitrixPC01** and **OmnitrixPC02** separately. Check that repeat sends update the intended frame. Use the phone frames for the corresponding orientations. Only one layout and one state should be visible at a time.
4. Keep the square wheel proportional and center it within the safe area reserved for it. Verify that touch controls, system insets and the camera leave every button reachable. The phone layouts move the readout beside or below the wheel.
5. Inspect the text mapping. Bangers is the display face. Static captions and decorative artwork use `_image` for fidelity. Changing fields use `_txt` to remain editable. Check any font substitutions in Studio. Inter carries smaller supporting text.

| Layer | Purpose |
| --- | --- |
| `CityPreview_ignore` | Preview skyline only. The live city should be visible behind the UI. |
| `Shade` | Open menus use a 78% opaque dark fill. Check for 0.22 background transparency in Studio. The closed HUD has no shade. |
| `OpenWatch_button` and `Equipped_txt` | Open the selection wheel and show the chosen name. |
| `Slot01_button` through `Slot20_button` | Select a roster index. Keep icons and captions inside their slot. |
| `Glyph_image` and `Highlight_image` | Normal and focused appearances. Check whether the importer skipped hidden highlight layers. |
| `AlienName_txt`, `Channel_txt` and `Special_txt` | Update all three fields when focus changes. |
| `Previous_button` and `Next_button` | Change pages. |
| `Select_button` and `ConfirmWatch_button` | Confirm the highlighted choice. |
| `Close_button` | Cancel. Preserve the player's actual equipped form in game. |

### Verification and remaining work

MCP checks covered the nine export frames, 60 slot placements, 20 unique names, font families, control bounds and pairwise button overlap. The smallest target was 46 px at the design sizes. These measurements apply to the design canvas. A separate readback traced all 903 click destinations across 123 reachable prototype frames and verified the highlighted slot, name, special and confirmed name for each choice.

### Studio watch checkpoint

![The imported PC watch in the upper right during Play](images/omnitrix-studio-watch.jpg)

Open XenoShift place **111745467845008**, Team Create checkpoint **35**. The PC HUD was imported from Figma node `2:2` with Framewisp Code mode, Keep layers, Full screen off and Fit & centre. The watch artwork is `rbxassetid://115510047313922`. The city mockup was excluded, leaving a transparent HUD.

1. Find `OmnitrixPCHUD` in the Framewisp ScreenGui under `StarterGui`. Its root uses `AnchorPoint = Vector2.new(1, 0.5)` and `Position = UDim2.fromScale(1, 0.5)` to keep the watch near the right edge on wide screens.
2. Keep the separate ScreenGui containing the previously imported `OmnitrixPortrait02` disabled on startup. This stops that menu from appearing over the watch.
3. Press Play. Look for `OpenWatch` under `OmnitrixPCHUDContent`. At a 938 × 420 viewport, the button measured about 70 × 85 px and the right margin was 16 px. The image loaded, `Equipped` used Bangers and its text fit. A temporary client listener verified that a mouse click fired `Activated`. The listener was discarded when Play ended.

The watch has button feedback only. Framewisp did not transfer Figma navigation. Next, transfer the two PC menu frames and connect open, select, page and cancel actions. Test mobile orientation, touch input and server transformation checks separately. This checkpoint was saved without publishing a release.
