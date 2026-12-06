---
title: Testy a kontroly
date: 2026-12-06
tags: [technika, testy]
aliases: [QA]
---

# Testy a kontroly

Testy jsou v `src/tests/` a běží bez okna (`godot --headless`). Snímkové testy běží přes `xvfb-run` se softwarovým Vulkanem (lavapipe).

| Test | Spuštění | Co ověřuje |
|---|---|---|
| Generátor | `godot --headless -s res://tests/case_generator_test.gd` | stovky spisů: jediné řešení, dosažitelnost, rozmanitost, kódy |
| Průchod spisem | `godot --headless res://tests/case_playtest.tscn -- --level=0..3 --cases=N` | skutečné hraní: hráč dojde ke každé stopě, zamíří paprskem, odemkne dveře, porovná vzorky, podepíše závěr; uloží a obnoví hru |
| Smoke | `res://tests/case_smoke.tscn` | rychlé postavení spisu |
| Snímky UI | `res://tests/case_ui_shots.tscn -- --out=DIR --fast` | menu, složka, deník (všechny záložky), terminál, výslech |
| Prohlídka mapy | `res://tests/case_tour.tscn -- --code=KÓD --out=DIR` | snímek každé místnosti a každé stopy |
| Prolínání | `res://tests/dump_scene.tscn -- --case=KÓD` + `python3 tests/clip_audit.py --dump=/tmp/case_dump [--open]` | průniky objektů na mapě (zavřené i otevřené dveře) |
| Normály modelů | `python3 tests/glb_normals_audit.py assets/models` | díly naruby, otevřené hrany |
| Model sheet | `res://tests/model_sheet.tscn -- --dir=glb --only=a,b` | snímky modelů zepředu a zezadu |

Kontrolní spisy pro prolínání: `S13-AAAAM-A`, `S23-AAADL-A`, `S33-AAAAZ-A`, `S43-AAAA9-A`.

Related: [Generátor a řešič případů](../systemy/generator-a-resic.md), [3D modely z Blenderu](../grafika-a-zvuk/modely-blender.md)
