# Windows QA · 0.16-dev

All QA runs use a fresh, writable directory per run. Never edit the installed build or run with the player's profile. Place copies of Odlozene-spisy.exe and Odlozene-spisy.pck in the run directory and copy the selected external GDScript beside them as driver.gd. In that copy only, create override.cfg with two lines, replacing the example path.

```ini
[autoload]
AstraTest="*C:/QA/run/driver.gd"
```

Run the copy from the run directory. Keep an empty data directory there. Direct APPDATA, LOCALAPPDATA and TEMP to private folders for isolated use.

```
Odlozene-spisy.exe --windowed --borderless --screen 0 --position 0,0 --log-file C:/QA/run/engine.log -- --data-dir=C:/QA/run/data --out=C:/QA/run --solve=N113-AFUXB-A --primary-borderless
```

- office.gd adds `--size=1920x1080` after the double dash. It times a pair of rotations, then checks Space, map, difficulty and physical interaction. Add `details` to capture extra views. For persistence, copy only the QA data folder into a fresh run and repeat at 1280x720. archive.gd requires a closed test case.
- visit.gd replays key and mouse events on a clean profile. Add `--write-movie C:/QA/run/investigation.avi --fixed-fps 30 --resolution 1600x900` before the double dash. The pilot controls the input cadence and fixes the seed before dispatch. It does not read answers or move the player directly. This recording ends with Save Case and Return.
- lifecycle.gd cycles maps and reopens pages. tools.gd uses N213-AFUXF-A, places the actor by a marked exhibit and uses normal tool keys. site.gd stages gallery and macro angles. Neither driver qualifies as a blind run.
- For measured walks use ../frame_stability/routes_154.gd as driver.gd. Copy route-0.json, route-1.json, route-2.json or route-3.json to walk.json in the fresh folder. Use N113-AAA8T-A, N213-AD4CK-A, N313-AD885-A or N413-AED43-A respectively. The 7800-entry input tracks are trimmed by the driver to 3120 physics ticks for hospital, 1380 elsewhere. Do not combine with movie recording. See the atlas for timings.
- ../matrix_153.gd runs the known-answer technical checks with `--headless --fixed-fps 60` in place of window arguments. The code list is in docs/atlas-0.16/data/technical.json. It reads case internals.
- audit.gd is a SceneTree script for the imported editor copy. Run with `--headless --path C:/QA/src --script C:/QA/audit.gd -- --data-dir=C:/QA/run/data`. Node tests use their .tscn scene. legacy_archive_restart.gd needs a first run with `--seed-old`, followed by the same data folder without the flag.
- The independent runs used ../visible_154.gd with normal movement, visible prompts, rendered frames and the player's map. Keep these profiles separate from all known-answer runs. No private saves or personal user data belong in the repository.
