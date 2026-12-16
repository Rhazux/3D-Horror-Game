# Windows release template • 0.14.2-dev

Source [Godot 4.7.2 stable](https://github.com/godotengine/godot/commit/ed1daf0bf001b61586d9930840f2f1394092c079), MIT. Apply reflection-atlas-4.7.2.patch from the root of an engine checkout. The colour cubemap owns six shared views. Freeing the parent releases its dependent views and framebuffers. The patch resets their handles as well. [Related issue](https://github.com/godotengine/godot/issues/122498).

The game pack comes from the unmodified 4.7.2 editor. Build the template in an x64 Visual Studio developer shell with Python 3.12 and SCons 4.10.1.

```text
git apply /path/to/reflection-atlas-4.7.2.patch
scons platform=windows target=template_release arch=x86_64 optimize=speed use_mingw=no d3d12=no msvc_version=14.5 accesskit=no -j10
```

For the local VS 18 Insiders installation only, SCons discovery required the preinitialised environment from vcvars64.bat. The optional build-host patch is separate. Use it only when compiling inside this configured developer shell. The ZIP includes the engine license, component notices and the rendering change. Tested on Vulkan Forward+ with a GeForce RTX 4060 Laptop. Direct3D 12 and the optional AccessKit bridge were not built in this template.

Template SHA-256 `ac45a1eea1d8c22f13bf05b3d465cba9a960976b8367218aad33487d92ac837c`.


## Forward+ local lights in the 0.15 Windows template

Apply zero-contribution-local-lights.patch after the reflection-atlas patch and build with the same SCons arguments above. The condition duplicates the sign of the existing clamped N·L term, including finite light source size. For covered materials, the shader skips the remaining omni or spot lighting computations only where both final contributions are zero. Custom light code, wrap and toon lighting, rim, backlight, clearcoat, transmission and shadow-to-opacity still use their original paths. Standard projector coordinates and shadow sampling settings are preserved.

This change applies to the custom Windows release template. An unmodified official Godot editor uses its own renderer when pressing F6 or F5.

Template SHA-256 `9eb2abc4d3be676eb30a11cb6a0bb0ecce1ca013fe3cc94a687f83f151243f53`. Ship the source patch alongside the Godot notices. [Measurements and matched captures](../../docs/atlas-0.14.4.8/README.md)

## Windows 0.18-dev Ledger 05

The project uses the official 4.7.2 editor for the PCK. The Windows executable uses the same Godot source and build options documented above. With a clean checkout at `ed1daf0bf001b61586d9930840f2f1394092c079`, apply the following patches in order. Set `$patch` to this directory before entering the engine checkout. The VS discovery workaround is specific to the local build host.

```powershell
git apply "$patch/reflection-atlas-4.7.2.patch"
git apply "$patch/zero-contribution-local-lights.patch"
git apply "$patch/shadow-atlas-version.patch"
git apply "$patch/sdfgi-shared-grid.patch"
git apply "$patch/pause-subtree.patch"
scons platform=windows target=template_release arch=x86_64 optimize=speed use_mingw=no d3d12=no msvc_version=14.5 accesskit=no -j10
```

* Record the redraw version for a light that stays in its original atlas slot when the requested size class is full. A change to a caster or light still invalidates it.
* Stage one RGBA8UI word per voxel in the jump flood tile. Load the complete halo, keep every sample and select the nearest candidate using the squared distance followed by its original tie index. At a fixed grid resolution all distances squared have fractional part 0 or all have fractional part .75. The early return for untouched probe regions is uniform across a workgroup.
* Within one pause traversal, avoid another recursive interpolation reset for descendants already visited by a pausing ancestor. All pause notifications, explicit resets and unpause notifications still run. This patch is scoped to this game. Review any future pause handler that moves descendants during the notification.
* The game uses a six-layer temporary snapshot of the active Vulkan target. Each frame transfers one strip. The main thread does not encode the JPEG or write the live case for ordinary field pickups. Explicit saves, submission and exit wait for the pending writer.

Template SHA-256 `05a4bae8b5aeeaff018c7f256390c81b9e550b0c772d57b0dc986b3a1262aa9e`. No GPU tracing or alternate shadow kernels in the distributed binary. F5 runs the editor's renderer and the project's GDScript. Use the Windows executable for the measured renderer.

## Ledger 05 · High R2.1

Use the five Ledger 05 patches above on the same Godot 4.7.2 source. Add the following three patches before running the same SCons command.

```powershell
git apply "$patch/sdfgi-predict-strip.patch"
git apply "$patch/soft-shadow-taps.patch"
git apply "$patch/pipeline-threshold.patch"
```

The Windows executable has SHA-256 `530e18a29a423254fb75cc5b57eed967bf03a97d1287487dfad64f112d24c97d`. Reuse the **unchanged** Ledger 05 pack `feb95ff8462926a42b8b098ffe5752c2f177fae4e4e82425400c3029d969bb2e`. The official editor still renders with its own code.

* Forward+ evaluates the radial cutoff early on the guarded standard lighting path. The power and soft cone are unnecessary after the attenuation curve has reached zero. At the second gate the same attenuation threshold as light_compute applies. Custom lighting, rim, transmittance and the other exceptional material paths keep the full evaluation.
* The PCF/PCSS loops request unrolling only in specialized shaders. They retain the same tap locations, sample count, rotated kernel, blur and depth comparisons. A shadow projection with w = 1 into the single-level depth atlas becomes a comparison sampler read at LOD 0. No shadow or reflection resolution changes.
* SDFGI can use two otherwise idle frames before a single-axis grid shift. The first computes distances, the second computes occlusion. All scratch data belongs to that view. No probe, history, cascade position or live light texture moves until the real shift. The actual frame re-voxelizes the slab to capture current albedo, emission and exposure. A short lead can reuse just the distance field.
* The real update checks cascade, origin, scroll vector, age, surface identity, mesh, shader, count, transform and bounds. An inactive one-shot emitter must also retain its simulation frame. Active emitters and unsupported vertex transforms fall back to the original path. Crossing two axes, crossing multiple cells, another real update or a mismatch invalidates the prediction.
* These are **game-specific assumptions**. The project keeps static mesh vertices, MultiMesh instance buffers, visibility cutouts and opaque coverage fixed after assembly. A future feature editing those in place must invalidate the cache or opt those surfaces out. Keep the two-frame preparation independent of the live history and retest rapid turns, moving props and teleports.
* Compare Windows routes with `tools/latency/frame_stability/routes_154.gd` and fixed-step views with `tools/latency/field_01805/matched_route.gd`. Reproduce the per-run statistics with `python tools/latency/field_01806/report.py docs/atlas-0.18/high-r2/data`.
* In R2.1 the default Vulkan pipeline cache save interval is 64 MiB of new data. With the default of 3 MiB, a cold chapel run crossed another write threshold during the first interaction. A worker serializes the cache under the RenderingDevice lock. The 64 MiB threshold covers all four measured single-case routes. The engine saves outstanding pipeline data on normal exit. A long session can still reach the threshold. On an unexpected exit, unsaved pipeline cache entries may have to be compiled again. This setting does not affect case saves.

## High R3 · Corridor A

Apply `sdfgi-frame-balance.patch` after the High R2.1 series, then build the same Vulkan release template. This is a project-specific patch for the 128³ SDFGI grid with a probe spacing of eight cells. The Windows template has SHA-256 `f2d4068dc10f2d81c85814153584624c440fcff2f4e9e0ea84c0b8327ee2bc0d`. The game pack and the editor remain unchanged.

* PCSS rotates both basis vectors once before sampling the same Vogel disk. Dual paraboloid projection divides XY by length plus absolute Z, retaining the normal bias. Standard spotlights can reject a zero cone multiplier.
* The distance pass ranks neighbours in contiguous triplets with the original X/Y/Z tie order. The refinement compares exact squared distances within 2×2×2 blocks.
* Workgroups pack facing values in consecutive lanes. Empty 16³ tiles propagate full visibility from the probe. For occupied tiles, the eight octants of each wavefront share all lanes, with a workgroup barrier between consecutive steps. A moving object still invalidates prediction at commit.
* Probe interpolation uses two RGBA lookups when all four XY coordinates on each slice coincide after clamping. The individual channel weights, parity and per-corner fallback are preserved.
* Each of the 16 spherical harmonic coefficients has its own dispatch layer during a scroll. History copies and parent interpolation have unique destinations. The read/write stages retain their original barrier.

Validate the patch before changing the engine version or cascade dimensions. Compare the same 24 fixed steps and time the standard walk without phase logging. To trace a separate run, generate a test driver using `python tools/latency/field_01807/phases.py C:/QA/driver.gd` and use that driver instead of routes_154.gd in an isolated profile. Its two in-memory buffers are written after the route.

## High R4 · Shadows behind walls

Apply `wall-shadow-culling.patch` after the R3 patch and build the same release template. This is specific to the solid walls in this game. The two accepted winding patterns are emitted by HospitalLevel._wall_piece and AddressHall._opaque. They describe inset, opaque, double-sided wall rectangles with identity basis. Do not use this patch on a project with other occluders that have these windings or with movable or transparent walls.

* The renderer projects both depth extremes of a caster onto a single inset wall from the actual light. It retains partial coverage, window openings, doorways, grazing angles, missing walls and near-plane cases. A moving mesh can leave a cached point-light shadow valid only when both positions and their enclosing box clear the light range with a margin or stay entirely behind one wall. Other causes of atlas invalidation still apply.
* The standard directional shader skips zero diffuse and GGX terms with a guard for alternate material paths. The original shadow filter, tap counts, atlas resolution, camera and environment settings are retained.
* For 128³ distance fields, the nearest-seed search shares the squared seed length within a workgroup. Omitting the same squared query length for every candidate preserves ordering, including ties. Moving geometry bypasses the speculative pass. Live updates still compare signatures and voxelize current surfaces.
* The HUD prepares the current prompt font, outline and shadow glyphs in small batches while the opening file is on screen. No attached canvas or visible test text is required. This part also works in the standard editor.

For a reproducible asset comparison use the original R3 PCK as the base, then export a fresh Windows pack with this source. Run `python tools/latency/field_01808/rebuild_hud.py R3.pck fresh.pck new.pck`. This checks the directory and all file digests, requires the same scripts except HUD and carries over exactly 1,361 entries. A new exporter can otherwise reserialize scenes and imported textures. Never use this narrow rebuild for a later version with other content changes.

Run `python tools/latency/field_01808/grid_checks.py` for geometric and distance-ranking checks. Generate an optional layered diagnostics driver with `python tools/latency/field_01808/layers.py C:/QA/layers.gd`. Use the original timing driver for all reported FPS. The standard desktop editor does not include these rendering patches.

## Ledger 05 High R5 · evidence and indirect lighting

Apply `field-frame-stability.patch` after the R4 patch. Use the same Windows template build as R4. Only the script changes run in an unmodified Godot editor.

* SDFGI stores the occupancy of each 2×2×2 cell group in the temporary validity byte. The selected seed carries that byte until upsampling. This retains the original parity and tie order. The 8×8 store workgroup shares four sets of 16 coefficients. Every lane reaches the barrier, including clipped edge lanes. The process shader lays out accumulators by coefficient.
* A moving shape still forces fresh voxelization, jump flood and dirty occlusion work. When a shift is predicted, only the unchanged overlap from the previous occlusion field can be copied ahead of time in that case. The scratch tag requires the same cascade, origin and scroll, is invalidated on any intervening real update and expires after 12 idle frames.
* Implicit interpolation reset and pause now share a walk down the tree. Reset and teleport notifications are preserved. Only six exact built-in types without scripts skip the second identical transform copy. This assumes the project's pause handlers do not depend on a child having already received its reset. Recheck that invariant when changing handlers or the engine.
* On the field path one worker owns each snapshot. Explicit exit and case completion still drain pending writes. Hidden evidence pages assemble in stages. The spare AP-2 panel primes glyphs while loading without a recording ID. No quality, exposure, sampling or resolution setting changed.

To preserve imported content, export a fresh Windows pack from this source, then run `python tools/latency/field_01809/rebuild_field.py R4.pck fresh.pck R5.pck`. Use the R4 game pack with SHA-256 `56b5b9e1b6fcd1629335960e50d58fcedb926032c6696234382940a6d77288d5`. Only the three case scripts may change. The script verifies every file and checks the final pack against this build. Run `python tools/latency/field_01809/grid_checks.py` for the CPU checks. Use `tools/latency/frame_stability/routes_154.gd` for timed walks. Visual probes and input stress tests run separately.

## Optional Field 02 jump flood experiment

After High R5, the separate [trial patch](field-jump-flood-trial.patch) changes one SDFGI preprocessing shader. It specializes the initial half-width jump, compares squared distances and keeps seed masks in the workgroup at smaller steps. The new shared allocation is 20,000 bytes including the prior 16,000. Check the target device before building. Keep the standard R5 template and installed game separate. The 4.7.2 editor remains unchanged.

[Reproduction](../latency/field_019_r6/README.md) · [Field 02 measurements](../../docs/atlas-0.19/high-r6/README.md)

## Field 02 High H

Apply [field-opaque-weather.patch](field-opaque-weather.patch) on top of High R5 alone. The Windows build uses the same Godot 4.7.2 release options. H factors the two inset paraboloid centres out of both soft shadow loops and keeps the original sampling pattern, ordering, normal bias and tap count. Vorbis seeks track blocks through libvorbis without inverse MDCT when their PCM cannot reach the requested sample. A long block of headroom primes the overlap. Header pages and final padding stay on the standard path.

The paired PCK changes only the falling prop GI classification. Use `high_h_trial` in [CURRENT.json](../../CURRENT.json) to check both binaries. Never mix them with the older trials. [Procedure](../latency/field_019_opaque/README.md) · [Runtime data](../../docs/atlas-0.19/opaque/README.md)
