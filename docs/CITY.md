# XenoShift city

Open XenoShift place `111745467845008`, Studio checkpoint **23**. Press **Play** to spawn in Civic Commons. To inspect a landmark in Edit, search its name in Explorer, select its model and press **F**. The editable map lives in `Workspace.XenoShiftCity`.

![Battery State and the surrounding avenues, seen from the northwest](images/city-skyline.jpg)

## Landmarks and scale

The city covers **10,000 × 10,000 studs**, centered on spawn. Its 772 blocks contain 2,614 buildings, 17 parks and 99 skyscrapers. Building heights are seeded so the same map can be rebuilt. The table uses X and Z relative to spawn.

| Landmark | X, Z in studs | What to look for |
| --- | --- | --- |
| Civic Commons | 0, 0 | Spawn plaza, fountain and the columned Civic Exchange |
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

- Measured the geometry at 10,000 × 10,000 studs and checked all 99 landmark towers. Building height attributes span 245 distinct rounded values.
- Checked the surface of every road segment and junction and traversed the street graph, including all four bridge links. All 894 junctions were reachable.
- Cast 1,620 rays at corners, panel joints and wall centers at five elevations. The rays hit solid masonry below the parapet and cleared it above. In Play, an avatar walked 16.5 studs toward the south wall and stopped at Z 4,991.47.
- A default-size avatar spawned on the civic square. Server pathfinding with jumping disabled found a 441-stud route to the bank counter, a 74-stud route across a civic zebra crossing and a route over each bridge.
- The first city draft had 183 roof lids occupying the same plane as their cornices. Each affected roof now has one exposed cap. Inspected rooftop, skyline and street views in Studio.
- All 161,009 city parts are anchored. World streaming uses a 640-stud target radius. A Play client had 8,481 city parts loaded in one spawn sample. Static skyscrapers use Roblox SLIM for distance rendering. Mobile frame time and fast-flight streaming still need an on-device test.

## Source and roster

The [city builder](../tools/studio/build-city.luau) constructs the static geometry in Edit mode. For a fresh reconstruction, use a separate Studio test place with a Baseplate and one SpawnLocation. Paste the builder into the Edit command bar and run it once. It stops if a model named `XenoShiftCity` already exists. Run the [geometry and connectivity checks](../tools/studio/verify-city.luau) from the same command bar. No external city mesh or texture IDs are required.

The 20 alien display rigs are parked in `ServerStorage.ParkedAlienRoster`. To preview a character in a test copy, clone that model into Workspace and position it on the street. The previous import batch is in `ServerStorage.PreviousAlienLineup`. Heights and materials are recorded in the [roster handoff](STUDIO_ROSTER_LINEUP.md).

The city checkpoint contains the environment and bank interior. The next gameplay task is to stage the Heatblast robbery and guard encounter at Meridian Bank.
