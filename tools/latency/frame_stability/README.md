# Native Windows renderer measurements

Use a copy of the exported executable and its matching PCK. Each trial needs its own directory, writable temporary folder, APPDATA, LOCALAPPDATA and case-data directory. These drivers are for isolated QA installations.

For an isolated copy place the following section in its override.cfg. Use an absolute path for the driver.

~~~ini
[autoload]
AstraTest="*C:/absolute/path/to/live_route.gd"
~~~

~~~powershell
.\Odlozene-spisy.exe --windowed --audio-driver WASAPI --log-file C:/QA/log.txt -- --out=C:/QA --data-dir=C:/QA/data --solve=N113-AAA8T-A
~~~

The live route records 130 seconds of physics after 30 seconds of real GPU warmup. It starts the supplied case through the production case scene. An external path planner reads colliders and target positions to send movement, aim, use and journal actions. The game resolves collisions, pickups, doors and samples. Keep raw wall-clock results and report a separate distribution excluding path-planning work of 1 ms or more. Run with native rendering and no fixed-fps option. Keep screenshots disabled during timed runs. The CSV includes a wall-clock timestamp for joining external telemetry.

Use N113-AAA8T-A for hospital, N213-AD4CK-A for cinema, N313-AD885-A for sorting office and N413-AED43-A for chapel. The first map includes two rapid turns at the lobby counter, a scripted production storm strike and movement away. All four include production weather, a physical falling prop and use of the journal.

The camera scripts isolate render cost. The effect and material drivers toggle one diagnostic group and restore it. The comparison driver records five full-resolution PNGs and two 40-frame camera/door sequences with locked simulation speed. Pass --fixed-fps 60 only for the image comparison. For per-pass timestamps compile a separate 4.7.2 release template with profile-vulkan-passes.patch and per-frame-cpu.patch. Set SF_TRACE_CPU=1 and use --gpu-profile. Its standard output includes the original Vulkan capture frame number, CPU timestamp and individual GPU intervals. Keep this instrumented runtime separate from the release.

Use first_document.gd to exercise the real first inspection of the Porter’s book on a clean hospital profile. The driver records the item in the holding rig, the actual title and excerpt, first-hand pixels and the number of compiled pipelines around the physical lift and journal opening. Compare two packs made from the same directory with only the warm_document call changed.

The 1% and 0.1% low figures use 1000 divided by the mean duration of the slowest ceil(N × 0.01) or ceil(N × 0.001) rendered frames, respectively. P95 and P99 use nearest rank. The percentages under the frame budgets use 1000/120 and 1000/144 at full precision. The first table includes the path planner and every cold first use. A second distribution removes only frames in which the external QA navigation code spent at least 1 ms. The record counter and journal tabs continue to use normal game input.

Run summarize_frames.py with any published samples.csv.gz to recompute the frame statistics, including sprint, rapid turn, first journal, door movement and the weather phases. USAGE:

~~~powershell
python summarize_frames.py C:/QA/live/final-hospital-a-samples.csv.gz
~~~

The final END log's legacy "events" field is the unused cursor from an earlier playback mode. It is not a counter of live weather or sound. The 130-second route sets the seeded production event timer, invokes the production falling-prop routine at tick 2400 and records storm intervals per rendered frame. The fixed hospital-input replay uses a separate 144 Hz physics method, including the original turn and after-lightning counter approach. Refer to the data/reception-replay.json and data/reception-input.json.gz records in docs/atlas-0.14.4.8 when reproducing that short historical block.

## Player camera and journal regression

Use camera_after_prewarm.gd as AstraTest with the isolated exported PCK and the hospital code shown above. Run once with the shipping Windows executable and once in the official Godot 4.7.2 Windows editor executable with --main-pack C:/QA/Odlozene-spisy.pck. The QA copy of override.cfg belongs beside the PCK. Set a fresh APPDATA and LOCALAPPDATA before launching. Use a graphical window. The production warmup intentionally returns immediately in headless mode.

The driver checks camera identity before accepting the case, after taking the file, after a 0.7-radian turn and after putting the terminal away. It opens the journal, laboratory and the book again and records the actual state and node paths. The checker returns a failing exit code for a missing camera, journal round trip or reported engine error.

~~~powershell
python check_camera_report.py C:/QA/log.txt
~~~

Both runtimes passed on 56c0b5b1647fb85c13ed15b44c5abc1ae44e6be0. On the earlier package 80fd7e35 the diagnostic runtime reproduced a stuck reverse camera and a removed TABS member, while the shipping runtime returned to the player. See docs/atlas-0.14.4.8/data/restored-camera.json.

The instrumented runtime emits SF_MAIN, SF_CULL and SF_PASS. join_render_markers.py matches them to the production input callback's wall-clock interval, rejecting ambiguous or incomplete pairs. Python 3.11 or newer is required. Pass a run folder containing run.log, samples.csv and both runtime files, followed by the output directory. The CSV preserves every matched frame. Reprocessing the original prewarmer diagnosis reproduces 3,372 pairs and the 2,634 ms paper stall.

~~~powershell
python join_render_markers.py C:/QA/stage-shipped-0 C:/QA/recomputed
~~~

The eight journal pages can exhaust the default 256 Vulkan profiling markers during graphical prewarming. On the first diagnostic run all 109 overflow messages preceded BEGIN_UNIX. For complete raw startup and in-game traces add the following section to the instrumented QA copy of override.cfg. The regular shipping settings and native FPS runs use no instrumentation.

~~~ini
[debug]
settings/profiler/max_timestamp_query_elements=1024
~~~

## Final-frame hand and device composition

Use hand_composition.gd as AstraTest with the same isolated export setup. The capture uses the game's initial window configuration. No window resize or layout override is made by this driver. It positions the player at the generated Room 104 print in N113-AAFRD-A, aims the player's camera at the real evidence, sends E, and records the resulting collected item and journal. Use fixed 60 FPS only for these image comparisons.

~~~powershell
.\Odlozene-spisy.exe --windowed --audio-driver WASAPI --fixed-fps 60 --log-file C:/QA/hand.log -- --out=C:/QA --data-dir=C:/QA/data --task=print --motion
~~~

Compare the release runtime on both packages: ebfe2cd1 and 12e9bf89. COMPOSITE records the panel and texture dimensions plus every fourth opaque source sample projected into the root framebuffer. The controlled capture records the unmodified final frame, one frame with the layer hidden and one with its original visibility restored. The count requires an RGB change above 0.07 when hidden and a reversal within the larger of 0.045 and half the original change. The included 89-frame before/after sequence shows actual collection and filing without a layout override. A zero rectangle and a missing final image are separate observations.

For regular uncapped performance measurements live_route.gd only counts drawable hand/terminal frames, zero-sized panels and disabled update modes in LAYOUT_END. It also checks the active camera on every rendered frame. It never hides a layer or reads any images during these timed runs.

## Recorded walks in 0.15.1

The four replay files under [the atlas](../../../docs/atlas-0.15.1/inputs) contain 7,800 physics steps each. The navigation work used to prepare the tracks finished before measurement. The live solver and the 17-case suite provide functional coverage only.

1. Extract the Windows ZIP into a disposable folder for each run. Set APPDATA, LOCALAPPDATA, TEMP and TMP to new writable test paths. Verify the EXE and PCK against [package.json](../../../docs/atlas-0.15.1/package.json).
2. Use the override section above with the absolute path to `replay_151.gd`. Unpack one input with gzip to `walk.json` in the output directory. Use the case code in its filename. Do not mix the files across addresses.
3. Start the NVIDIA sampler below in another terminal. Keep its header, stop that sampler after the case and use BEGIN_UNIX and elapsed frame time to keep only telemetry in the capture period. NVIDIA reports local time. On this laptop, power.limit returns N/A. We logged enforced.power.limit separately at the same frequency and paired nearest timestamps within 650 ms. The combined command below captures both directly. No clock or power controls are required.
4. Launch the normal renderer on an idle NVIDIA GPU, without a movie writer, debugger or a fixed render rate. For example, from a disposable copy on Windows run

~~~powershell
nvidia-smi --query-gpu=timestamp,temperature.gpu,clocks.current.graphics,power.draw,power.limit,utilization.gpu,clocks_event_reasons.sw_power_cap,clocks_event_reasons.hw_thermal_slowdown,memory.used,enforced.power.limit --format=csv,nounits -lms 500
.\Odlozene-spisy.exe --windowed --log-file C:/QA/run.txt -- --data-dir=C:/QA/profile --out=C:/QA --solve=N113-AAA8T-A
~~~

Each step stores absolute mouse orientation (yaw and pitch in radians), movement and sprint keys, action edges, a descriptive label and a storm trigger. A scheduled falling object exercises room audio. There are no position writes, path queries by a navigator or screenshot readbacks in the measured interval. The opening file has a 30 s warm-up. The field starts after accepting it. Elapsed time comes from the game process callback in microseconds. The sample includes rendering stalls and the overhead of counters and input injection. It is not a measurement of monitor presentation.

Keep every row in samples.csv. Check the END counter, 1920 × 1080 native size, 1.0 ratio, High preset, camera identity and the LAYOUT_END counters. These six counters cover visible hand frames, invalid hand area, disabled hand rendering, terminal frames, invalid terminal area and terminal reuse. The LS-3 redraws both skinned hands during its opening animation then reuses that texture. Subviewport timer readings may be delayed. Zero readings are omitted only from positive GPU timer distributions. No interval is omitted from FPS. The first six switch windows cover 30 ticks from each key press. They include movement and any nearby interaction.

Recreate the summary from the repository root with `python tools/latency/frame_stability/summarize_151.py docs/atlas-0.15.1/data/replay`. FPS is 1000 divided by mean frame ms. Lows use the mean of the slowest ceil(1%) and ceil(0.1%) of frames. Percentiles use nearest rank. Per-action tables can overlap storm windows. GPU metrics from the root and child viewports must not be added together. The separate cost_by_effect diagnostics temporarily change one feature for attribution. Those frames do not count as gameplay results.
