# Rebuilding the field hand

The game ships the prepared Godot resource. Rebuilding it is optional. The two scripts operate locally and read only the listed input files. Use an empty working directory outside the Godot project.

1. From [MakeHuman](https://github.com/makehumancommunity/makehuman/tree/a8bc2d54ff0ac92e78ff71431b1023eda42bf482/makehuman/data), put `3dobjs/base.obj`, `rigs/default.mhskel` and `rigs/default_weights.mhw` in the working directory using their file names only.
2. From the [CC0 natural male skins](https://static.makehumancommunity.org/assets/assetpacks/skins02.html), extract the three PNG files from `skins/mindfront_aksel_skin` into that directory. Author Mindfront. The Godot bake packs the hand and wrist regions.
3. Run from the repository root using Blender 5.3 and Godot 4.7.2. Replace WORK with the absolute working directory and SCRIPT with the absolute path of assets-raw/blender/field_hand.gd.

```
blender --background --factory-startup --python assets-raw/blender/field_hand.py -- WORK
godot --headless --path src --script SCRIPT -- WORK
```

The original mesh is in decimetres. The Blender script converts to a wrist-centred frame in millimetres. The Godot bake outputs metres. Four influences per vertex are normalized after Catmull-Clark subdivision. The rest axes are shared so that finger animation can be expressed in the hand frame.

## SHA-256 of inputs

- `Aksel_Skin_diffuse.png`  `268ee6d1ea9665f8050d040c7b47971884428628021418ae52f68912859f5e60`
- `Aksel_Skin_NRM.png`  `2bf3632a4bfb1631d9ae15568c7de5c7254c780e5168f1546827f32d50f5212d`
- `Aksel_Skin_SPEC.png`  `d34638826d48d6fdb632f3a18296999630edf2879e7301356dfa60e6d61808f7`
- `base.obj`  `8e761e6624b8f54536409135d1636da63b32486a90d4897f84e121d144f6fb4c`
- `default.mhskel`  `99f179bce0aa850b45d4191a1d0d234c5851f881c057439470ded3bddf729a24`
- `default_weights.mhw`  `0f3641d651ae3d00ad6b4ccee43142edb109d3bd909d27d9e4139ef1beed8625`

## Contact rig in 0.15.2-dev

Keep the original hand and its UVs. Run the existing Blender step above to produce
`skin.json`. The fitted local rotations and instrument frames are baked outside
Godot. The full command from the repository root is

```powershell
$env:OPENBLAS_NUM_THREADS = "1"
uv run --no-project --python 3.12 --with numpy==2.5.5 --with scipy==1.18.1 python assets-raw/blender/fit_grips.py PATH/skin.json PATH/grips
```

Compare `PATH/grips/field_contacts.gd` with `src/scripts/cases/field_contacts.gd`
before replacing it. A tool name after the output directory solves only that
contact and writes diagnostic JSON. The tweezer press starts from its open pose.
Godot requires neither SciPy nor Blender.

Positions are millimetres in instrument space until emission. Each finger has
three rotations in parent space. Surface penalties use a subset of skinned
vertices, simplified solids, finger spacing and separate front and back faces
for paper. The printed gap values measure those proxies at rest. They cannot
certify zero triangle intersections or joint comfort. The physical LS-3 grip
offset and the angle of the torch are applied separately in field_hand_rig.gd.
Inspect Windows renders after changing any body, control, or jaw dimensions.
