# XenoShift city performance

Studio place `111745467845008`, checkpoint **32**. The baseline is checkpoint 31, commit `6d6037f` on #37. The only change inside the place is [CityLights](../tools/studio/CityLights.client.luau) in `StarterPlayer.StarterPlayerScripts`. The 191,187 anchored parts, asset IDs, textures, shadows, quality settings, day length, spawn and streaming distances are unchanged.

## What the profiler showed

At dusk the original client updated 1,786 local window parts and about 200 lights every tenth of a second near Times Square. A MicroProfiler snapshot highlighted property writes in CityLights and work preparing instanced geometry. The client now retains the same seeded layout on each wall and creates strips for the sides that can be seen. Opaque rectangular facades hide their reverse sides. A margin reveals each side before the camera reaches its plane and keeps it active through small movements at a corner. No distance cutoff is applied.

The client tracks lamps as they stream, reuses up to 96 window parts during travel, and releases the pool and active windows in daylight. Unchanged material and switch settings skip repeated writes. The original fade curve, update interval, window colors, dimensions and positions are preserved.

## Measurements

Tested in Studio 0.750.0.7502041 on a Windows PC with an i7-8650U, Intel UHD 620 and 8 GB of RAM. One client and server ran in Studio. Both used the default 24-minute day and Play quality level 1. The PC viewport was 938 × 420. The Galaxy A06 landscape preset used 800 × 360 with a reported 705 × 338 client viewport and touch controls. The place uses Sensor orientation.

Both sets of frame timings measure this PC. The phone profile tests the simulated viewport, input and streaming behavior. No physical phone was connected. A phone's processor, GPU, sustained temperature and actual FPS remain unverified. Use 16.67 ms for 60 FPS and 33.33 ms for 30 FPS as comparison targets.

For each scene the table reports the median of three mean frame times and the median of their 95th percentiles. Lower is better. Each run samples three seconds of PreRender intervals after warm-up. See [individual samples](performance/city-timings.json) for CPU, GPU, frame counts and scene statistics. The two full-radius comparisons use the same avatar position and the 644-stud measured streaming radius. The time of day is controlled locally in a disposable Play session so the server clock cannot reset it mid-sample.

| Profile | View | Before ms | After ms | Before p95 ms | After p95 ms |
| --- | --- | ---: | ---: | ---: | ---: |
| PC | Times Square at dusk | 34.96 | 20.07 | 69.76 | 30.33 |
| PC | Times Square at night | 18.66 | 17.38 | 31.38 | 25.18 |
| PC | Civic Commons at noon | 16.67 | 16.93 | 19.28 | 20.63 |
| PC | Skyline by day | 17.66 | 16.89 | 22.99 | 20.54 |
| Galaxy viewport | Times Square at dusk | 23.85 | 19.42 | 38.64 | 29.27 |
| Galaxy viewport | Times Square at night | 17.17 | 18.05 | 21.04 | 28.25 |
| Galaxy viewport | Civic Commons at noon | 17.74 | 17.34 | 24.81 | 26.96 |
| Galaxy viewport | Skyline by day | 17.24 | 16.94 | 21.19 | 20.25 |

At dusk, desktop mean frame time fell by about 43% and the Galaxy viewport's by 19%. On desktop, median render CPU time fell from 32.64 to 18.32 ms and the heartbeat from 4.80 to 2.01 ms. The desktop sample's median render GPU time also varied from 17.69 to 9.74 ms, so timing alone cannot isolate how much of the improvement came from the script. A same-session desktop retest with the same 16,420 loaded parts reached 18.86 ms at dusk. The paired Galaxy viewport retest reached 18.00 ms.

The measured full-neighborhood samples used 164 streamed wall objects. Other parts varied between sessions as regions arrived near the edges. On the Galaxy viewport the dusk sample improved, while the median nighttime frame time increased by 0.88 ms and the p95 rose from 21.04 to 28.25 ms. The daytime pictures do not depend on the window parts. Their variation is useful context for comparing these short tests.

### Memory pressure

The Galaxy A06 preset also ran with a separate **2 GB, high background load** memory simulation. After a 15-second wait at (278, 5) the full test reached 644 studs, with GCDistance 10 and 1,411 regions before and 1,439 after. Under pressure both versions reached 132 studs with GCDistance 2, 58 regions and 1,332 city parts. More distant blocks were absent in both captures. The 2 GB run had only four loaded window walls. Their active strips dropped from 99 to 50. Dusk took 17.04 ms before and 18.86 ms after. Night took 18.51 ms before and 17.30 ms after. The stress test cannot represent the full skyline.

The simulator's RAM control affects streaming. It does not reproduce a phone's memory use. The JSON field `mb` is Studio's reported total, including editor activity. Profile keys ending in `B` denote baseline and `A` denote installed code, except `trialPC` and `trialA`, which are same-session checks against the original desktop and Galaxy runs respectively. The pressure samples are `a06before` and `a06after`. The camera in a distant viewpoint can be outside the loaded radius under pressure.

## Quality checks and limits

- The same five camera positions, followed by a repeat of the first, produced identical checksums for the facing windows before and after. This checks positions, widths, heights and colors. In the fixed Times Square view the active part count fell from 1,786 to 898. The first camera position reached from the other side of a corner can retain one additional strip inside the exit margin.
- In a same-session Windows comparison, three eight-second nighttime camera orbits had median mean times of 17.56 ms before and 17.10 ms after. Median p95 changed from 21.54 to 20.45 ms. The original and candidate scripts ran one at a time. A fresh Play session tested the installed LocalScript separately.
- A round trip from the plaza to Z 4,439 and back verified streamed lighting on arrival. The client correctly tracked 136 window walls on the distant block. After sunrise there were no remaining window folders or strips. No map asset was changed. Studio logged an existing asset-type mismatch for ID `203785492` before editing. No matching reference was found in the city's mesh or surface maps.
- Timings vary with the host and streamed regions. Daytime and fully lit night results were mixed. The most consistent improvement was during the fade. These are short Play samples, with Studio and the server sharing the PC. They cannot establish sustained mobile FPS, GPU temperature or device memory use.

## Repeat the test

1. Open the checkpoint and start a fresh solo Play session with Studio in the foreground. Leave the standard 24-minute day length in place. Wait for the game clock to initialize.
2. Switch the command bar to **Server**. For the benchmark only, pause the server clock and put the avatar at the same spot in the square. These temporary changes vanish on Stop.

```lua
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsRunning())
assert(game.Lighting:GetAttribute("CityDayEpoch"))
game.ServerScriptService.CityClock.Enabled = false
game.Players:GetPlayers()[1].Character:PivotTo(CFrame.new(278,6,5))
```

3. After 15 seconds, run [benchmark-city.luau](../tools/studio/benchmark-city.luau) from the **Client** command bar. Leave the camera alone for about a minute. The temporary `Players.LocalPlayer.PlayerScripts.CityBench` string holds the JSON results. Check its `Done` and `Error` attributes.
4. For the night checks set the clock locally using the command below. Let the streamed window queue settle. Run [check-window-layout.luau](../tools/studio/check-window-layout.luau) on the client, then [benchmark-orbit.luau](../tools/studio/benchmark-orbit.luau) three times. Each orbit takes nine seconds including warm-up. The layout check returns the number and checksum of camera-facing strips followed by the total active strips. Compare the first two values only between runs with the same streamed walls.

```lua
game.Lighting:SetAttribute("CityDayEpoch",workspace:GetServerTimeNow()-20*60)
```

5. Stop Play, restore the device and graphics settings, and start a normal Play session for a final check of [lighting](../tools/studio/verify-city-lights.luau) and [walking routes](../tools/studio/verify-city-paths.luau). The benchmark and layout scripts belong in the command bar only.

For a release decision, repeat the dusk walk and a sustained flight on physical phones, watching for heat-related slowdowns, late-loaded signs and missing distant landmarks.
