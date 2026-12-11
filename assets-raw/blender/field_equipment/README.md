# Field equipment

Open [Field equipment.blend](<Field equipment.blend>) to edit the separate model parts, bevel radii, UVs and packed surface maps. Each named collection is one instrument. Dimensions are in metres. The runtime exports use the same vertices and shading with the static parts joined by material.

Open [Hand and sampling instruments.blend](<Hand and sampling instruments.blend>) to edit the right hand, 16 bones, continuous skin, coat cuff, individual probe parts and grip poses. The default action and visible tool are the swab. To inspect another grip, select its armature action in the Action Editor, hide the swab collection and enable the matching instrument collection in the Outliner. Play frames 1–61 at 30 Hz. The terminal action holds a rail. The terminal chassis itself is in the equipment file. The game mirrors the second hand for the opposite rail.

## Reproduction

The editable files open without the original working directory. Rebuilding them is optional. [Hand source and licences](../field_hand.md) records the upstream versions and checksums. The MakeHuman base mesh and weights and Mindfront's Aksel textures are CC0. First-party equipment geometry and scripts use the [project licence](../../../LICENSE). The copied skin regions, normal and specular maps are packed into the hand file.

1. With Blender 5.3, run `blender --background --factory-startup --python build_equipment.py -- PATH/TO/src/assets/models/field_equipment`. [The generator](build_equipment.py) preserves editable originals and exports nine GLBs. [Texture sharing](share_textures.py) reuses the game's existing image files when their bytes match; the packed material-channel texture is stored once.
2. With the imported Godot project, run `godot --headless --path PATH/TO/src --script ABSOLUTE/PATH/capture_rig.gd -- CAPTURE_DIR`. The [capture script](capture_rig.gd) reads the actual runtime poses, working instruments and hand textures. Use an existing empty capture directory.
3. Run `blender --background --factory-startup --python build_rig.py -- UPSTREAM_HAND_DIR CAPTURE_DIR`. The [rig builder](build_rig.py) keeps the low-resolution cage, editable subdivision, UVs, weights, armature actions and tool mounts.
4. Run `blender --background --factory-startup --python-exit-code 2 --python verify_sources.py -- REPORT.json` to reopen both files and verify packed images, weights and moving joints.

The runtime [hand rig](../../../src/scripts/cases/field_hand_rig.gd), [held view](../../../src/scripts/cases/field_grip_view.gd), [terminal housing](../../../src/scripts/cases/field_terminal_shell.gd) and [recorder controls](../../../src/scripts/cases/case_player.gd) keep the game interaction separate from the authoring files.
