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

## 0.15.4-dev High test template

Apply the following patch from the same Godot 4.7.2 checkout after both renderer changes above. Use the same SCons arguments and ship the patch with the engine notices.

```text
git apply --ignore-whitespace /path/to/shadow-atlas-version.patch
```

If an allocated light cannot move to its preferred quadrant, mark its old slot with the light version on a requested redraw. This matches the usual path when a slot is reused. Further changes to the light or a caster can still invalidate the shadow map. Resolution, filtering and the update of moving lights remain unchanged. The stock editor does not include this patch.

Template SHA-256 `129d04c2d6aac27092280f9ad738f293d2411f6b55bd8378b5a6940bfa843e98`. [High measurements, limits and captures](../../docs/atlas-0.15.4-high/README.md)
