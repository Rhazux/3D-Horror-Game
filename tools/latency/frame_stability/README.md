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
