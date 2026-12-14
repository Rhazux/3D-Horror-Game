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
