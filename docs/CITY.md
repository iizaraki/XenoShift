# XenoShift city

Open XenoShift place `111745467845008`, Studio checkpoint **32**. Press **Play** to spawn in Civic Commons. To inspect a landmark in Edit, search its name in Explorer, select its model and press **F**. The editable map lives in `Workspace.XenoShiftCity`.

![Battery State and the surrounding avenues, seen from the northwest](images/city-skyline.jpg)

## Xeno Square and the surrounding blocks

[Team Create checkpoint 53](images/xeno-square.jpg) updates the tower and the red steps. Run [rename-xeno-square.luau](../tools/studio/rename-xeno-square.luau) once on older built cities. Fresh builds already use the new name.

From spawn, walk **east along +X across Meridian Avenue**. Look for the red steps and the tower with a luminous ball. The X in the pavement marks the center at (278, 0). Continue east across the next avenue to the Orpheum and the arcade. Search for `Workspace.XenoShiftCity.Xeno Square` in Explorer.

![The two pedestrian plazas, red steps, theaters and nearby streets](images/city-square-day.jpg)

Clearing six standard buildings opened up a 192 × 212-stud main plaza and a 122 × 212-stud theater promenade. The road between them and the surrounding crossings remain in place. The square has 16 display faces, a ticket pavilion, 18 illuminated steps, café tables and flower planters. Signs, shops and the rooftop ball are scenery. The 122 other billboards are mounted on buildings across 121 blocks in `XenoShiftCity.City billboards`. Nine original ad designs use Roblox UI elements. The outer neighborhoods have more space between ads than downtown.

![A billboard on a distant block and illuminated office windows](images/city-avenue-night.jpg)

## Day and night

Press **Play**. Each new server begins at 5 PM. A full day lasts 24 real minutes. The sun moves continuously, and the streetlights, plaza floodlights, building windows and light cast by the theater signs brighten from about 5 PM to 6:30 PM. At dawn they fade from about 5:30 AM to 7 AM. Billboard artwork remains visible all day.

![Xeno Square tower in Studio](images/xeno-square-tower.jpg)

![The same view during the morning fade](images/city-square-dawn.jpg)

Under `ServerScriptService.CityClock`, change the numeric **StartHour** and **DayLengthMinutes** attributes to adjust the initial hour and the length of a complete cycle. Speed changes preserve the current time. For a quick preview, set **DayLengthMinutes** to `0.5` on the **server during Play**. Stop Play to discard the preview settings. The Edit viewport stays at its daytime setting.

The server shares a clock origin and day length. Each client follows server time and uses the sun's height to control 1,136 lamps and 10 sign lights as they stream into view. The 7,820 tagged facades cover all 2,608 buildings. Window lights use local strips of warm or cool color with stable per-building patterns. They have no collision or shadows. The client builds them in batches and skips the backs of opaque facades. It reuses strips during travel and clears them at daybreak. See the [performance report and repeatable checks](CITY_PERFORMANCE.md).

## Street furniture and parks

The streets and squares have 960 avenue fixtures, 170 garden lanterns, six plaza floodlights, 94 benches, 295 fire hydrants and 18 hose reels. The hydrants and hoses are decorative. The trees include 406 oaks and 2,095 maples. Grass and sedge grow in 4,069 clumps. Look for the pergolas, planted borders, fountain jets, pond stones, lilies and reeds in the parks.

![Lanterns, the fountain, benches and planted borders in Civic Commons](images/city-commons.jpg)

![A clear footbridge and planted pond edge](images/city-water-garden.jpg)

## Landmarks and scale

The city covers **10,000 × 10,000 studs**, centered on spawn. Its 772 blocks contain 2,608 buildings, 17 parks and 99 skyscrapers. Building heights are seeded so the same map can be rebuilt. The table uses X and Z relative to spawn.

| Landmark | X, Z in studs | What to look for |
| --- | --- | --- |
| Civic Commons | 0, 0 | Spawn plaza, fountain and the columned Civic Exchange |
| Xeno Square | 278, 0 | Red steps, ticket pavilion, lit tower and stone compass |
| Theater promenade | 497, 0 | Orpheum theater and East Side Arcade |
| Meridian Bank | −56, 342 | Enter the lobby through the south portico on Laurel Street |
| North Park | 0, −1,530 | A reservoir, terrace, oval walking circuit, playing field and Great Lawn |
| Battery State | −57, 2,788 | Tallest spire, 815 studs above the city's ground datum |
| Passenger terminal 25734 | 4,140, 546 | A 356-stud-wide terminal with a covered drop-off |
| East River Suspension Bridge | 2,362, 409 | A road crossing between the island and Kingsport |
| Southern boundary | 1,920, 4,992 | A cream parapet and teal band above the harbor promenade |

The 88 whole-lot buildings include covered markets, passenger terminals, freight depots and terraced offices. Six skyscrapers rise from broad office podiums. The complexes measure 146–356 studs wide and 111–319 studs deep. The smallest measured margin between a complex and its block edge is 17.6 studs. Across the city, the nearest neighboring skyscraper averages 464 studs away, up from 156 in the 7,000-stud draft. The closest pair is 293 studs apart.

![A passenger terminal with a broad base and covered entrance beside smaller buildings](images/city-terminal.jpg)

## Streets and boundary

The street network has 894 connected junctions, 1,663 road segments, 3,326 marked zebra crossings and four river bridges. Paint has collision and queries disabled. A continuous, solid perimeter wall follows the four edges at X or Z ±5,000. It rises 40 studs above grade and has a footing beneath the rivers. Its height allows flying characters to clear it.

![The southern perimeter wall and its teal identification band, seen from the promenade](images/city-wall.jpg)

## Studio verification

- Measured 10,000 × 10,000 studs, 191,187 anchored city parts and 245 distinct rounded building heights. The checks cover 99 skyscrapers, 88 large complexes and all 17 parks. The first city draft's 183 overlapping roof lids have been removed.
- Checked the surface of every road segment and junction. All 894 junctions connect through the street graph, including the four river bridges. All 1,620 wall probes passed. At the earlier city checkpoint, an avatar walked toward the south wall and stopped at Z 4,991.47.
- Tested six points behind each of the 122 street billboards. All 732 rays reached the intended building after adjusting five signs to fit the lower facades.
- In Play, the server found all 14 routes with jumping disabled. The sample routes measured 278 studs from spawn to the new plaza, 252 to continue to the theater promenade, 44 up the red steps and 457 from spawn to Meridian Bank. Both garden footbridges and all four river crossings passed.
- Ran an accelerated cycle across midnight. At checkpoint 31, a sample of 211 streamed lights and 1,813 local window strips reached full brightness together, faded with sunrise and left zero strips by about 7 AM. Near Z 4,439 a separate night sample matched all 136 loaded window walls and ten lamps. Studio streaming uses a 640-stud target radius. A fast camera jump can briefly show blank signs while the artwork renders. Mobile frame time, high-speed flight and multiplayer synchronization still need testing.

## Rebuild and test

Checkpoint 32 already contains the city and its scripts. For a reconstruction, use a **separate Studio test place** with streaming enabled, a Baseplate whose top is at Y = 0, and a single SpawnLocation at (0, 0.5, 0). The detail and plaza passes use this origin. Run each builder once in the **Edit command bar**.

1. Run [build-city.luau](../tools/studio/build-city.luau) for the base map from checkpoint 23. It stops if `XenoShiftCity` already exists.
2. Run [dress-city.luau](../tools/studio/dress-city.luau) for planting, lamps and street furniture. This pass requires Creator Store access in Studio.
3. Run [build-xeno-square.luau](../tools/studio/build-xeno-square.luau) for the two plazas, billboards, lighting tags and night brightness values. The builder replaces the six specified lots.
4. Create a Script named `CityClock` under `ServerScriptService` using [CityClock.server.luau](../tools/studio/CityClock.server.luau). Add number attributes `StartHour` = 17 and `DayLengthMinutes` = 24. Create a LocalScript named `CityLights` under `StarterPlayer.StarterPlayerScripts` using [CityLights.client.luau](../tools/studio/CityLights.client.luau).
5. Run [verify-city.luau](../tools/studio/verify-city.luau) in Edit. Press Play and run [verify-city-paths.luau](../tools/studio/verify-city-paths.luau) on the server. Stand in Xeno Square and run [verify-city-lights.luau](../tools/studio/verify-city-lights.luau) on the client after streaming settles, at twilight, night and midday.

The checkpoint was built and tested in stages. A complete replay in an empty place remains unverified.

### Creator Store sources

The planting pass copies 18 selected MeshParts and their surface maps in Edit mode. It strips other children, attributes and tags from the copied parts. The game does not load the packs at runtime.

- [Realistic Oak Tree](https://create.roblox.com/store/asset/128707014921507) and [Realistic Oak trees free](https://create.roblox.com/store/asset/14036141628) by Letaij
- [Grass meshes](https://create.roblox.com/store/asset/14634111615) by 4w4qz
- [Flowers](https://create.roblox.com/store/asset/15556305244) by Angry_Dummy52
- [PBR Fire Hydrant](https://create.roblox.com/store/asset/11452670349) by bayern10

## Roster

The 20 alien display rigs are parked in `ServerStorage.ParkedAlienRoster`. To preview a character in a test copy, clone that model into Workspace and position it on the street. The previous import batch is in `ServerStorage.PreviousAlienLineup`. Heights and materials are recorded in the [roster handoff](STUDIO_ROSTER_LINEUP.md).

The city checkpoint contains the environment and bank interior. The next gameplay task is to stage the Heatblast robbery and guard encounter at Meridian Bank.
