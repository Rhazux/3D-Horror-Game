# County Unit · Blender 5.3

Open CountyUnit.blend for the 27 editable models. All five shared material images are packed. The ruler, district survey, warning strip, runner, finishes and synthetic samples were authored for this project. No third-party photos or reference imagery are embedded. Game location photographs and portraits are loaded from the existing project. Existing font credits and licences are in src/assets/fonts/licence and the Windows Licence directory.

From this directory, run `python surface.py`, `python interior_prints.py` with NumPy and Pillow. Run `blender --background --factory-startup --python-exit-code 1 --python unit.py` to recreate the scene and GLBs. This regenerates CountyUnit.blend, so save manual edits separately before rebuilding. The export runs share_textures.py. Keep the GLBs beside the source images in src/assets/unit16. The shared GLB image references are relative.

Units are metres. Blender front is −Y, Godot front +Z. The tent material Number plate uses a 4×4 atlas. Numbered faces are selected per instance. Tape and tents do not create solid obstacles. The wall material is refreshed only when a different case is selected. The writing viewport redraws on edits.
