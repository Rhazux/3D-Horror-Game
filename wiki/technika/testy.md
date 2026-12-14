---
title: Testy a kontroly
date: 2026-12-06
tags: [technika, testy]
aliases: [QA]
---

# Testy a kontroly

## 0.18-dev Ledger 05 · 14. 12. 2026

[[../vyvoj/stav-0-18-5|Přehled revize]] · [Kontroly fotoaparátu a ukládání](../../docs/atlas-0.18/ledger05/data/checks/) · [Protokoly s řešením](../../docs/atlas-0.18/ledger05/data/cases/)

Na staženém EXE a PCK proběhlo po jednom automatickém výjezdu pro každou mapu přes `tools/latency/field_018/matrix.gd`. Znovu se ověřila shoda fotografie, 12 po sobě jdoucích uložení s obnovou a zavření okna při rozpracované fotce. Ovladač `tools/latency/field_01805/shutter.gd` se pouští v dočasné kopii s odděleným profilem. Původních 55 spisů a uživatelské testy se do těchto čtyř průchodů nezapočítávají.

<!-- history -->

## Historie · Ledger 04 · 14. 12. 2026

[Výsledky, vstupy a meze](../../docs/atlas-0.18/README.md) · [Stabilita](../../docs/atlas-0.18/stabilita.md) · [[../vyvoj/stav-0-18|Revize]]

Testy mají vlastní profil. Ovladače jsou v tools/latency/field_018 mimo export. Pro ověření staženého balíčku v kořeni spusť `python tools/verify_distribution.py C:/cesta/hra.zip --self-test`. Záporné kontroly mění kopii dat v paměti. Dřívější chybu inference v testu prop_test.gd řeší explicitní typ PhysicsDirectSpaceState3D. Před uvolněním testovací mapy se zastaví přehrávače a po doběhu mixéru se volá GameState.quit_game().

### Starší záznamy

Testy jsou v `src/tests/` a běží bez okna (`godot --headless`). Snímkové testy běží přes `xvfb-run` se softwarovým Vulkanem (lavapipe).

| Test | Spuštění | Co ověřuje |
|---|---|---|
| Generátor | `godot --headless -s res://tests/case_generator_test.gd` | 256 spisů: jediné řešení, dosažitelnost, rozmanitost, kódy v3 i v4; 9 záměrně pokažených spisů (mj. karta za vlastními dveřmi, dva stejně obhajitelní viníci, nedosažitelná stopa přes roh) |
| Průchod spisem | `godot --headless --fixed-fps 60 res://tests/case_playtest.tscn -- --codes=K1,K2… \| --level=0..3 --cases=N [--teleport] [--navdump]` | **skutečná chůze** (A* po podlaze, simulované klávesy, žádný teleport): každá stopa, klíče, zamčené dveře, laboratoř, linka, uložení a obnova v půli (poloha, stopy, otevřené dveře), koncept protokolu, smíšený protokol, chybějící opora, krev bez opory, alternativní kombinace, obvinění nevinného, venkovní dveře (Esc, opakované E, Upravit, dvojí odevzdání), výsledek a archiv |
| Protokol a archiv | `godot --headless --fixed-fps 60 res://tests/case_flow_test.tscn` | prázdné odevzdání, Zůstat, odložení a obnovení po „restartu“, stejný kód dvakrát, starý záznam beze změny, selhání zápisu archivu, 3× hra ↔ menu bez úniku uzlů |
| Smoke | `res://tests/case_smoke.tscn` | rychlé postavení spisu |
| Snímky UI | `res://tests/case_ui_shots.tscn -- --out=DIR --fast` | menu, složka, deník (všechny záložky), terminál, výslech |
| Prohlídka mapy | `res://tests/case_tour.tscn -- --code=KÓD --out=DIR` | snímek každé místnosti a každé stopy |
| Prolínání | `res://tests/dump_scene.tscn -- --case=KÓD` + `python3 tests/clip_audit.py --dump=/tmp/case_dump [--open]` | průniky objektů na mapě (zavřené i otevřené dveře) |
| Normály modelů | `python3 tests/glb_normals_audit.py assets/models` | díly naruby, otevřené hrany |
| Model sheet | `res://tests/model_sheet.tscn -- --dir=glb --only=a,b` | snímky modelů zepředu a zezadu |

Kontrolní spisy v0.10 (všech 8 půdorysů): `S14-AAAAB-A`, `S14-AAAAC-A`, `S24-AAAAB-A`, `S24-AAAAC-A`, `S34-AAAAB-A`, `S34-AAAAE-A`, `S44-AAAAB-A`, `S44-AAAAC-A`. Výsledky jsou v [testovacím protokolu](testovaci-protokol.md).

Zkratky, které testy používají: laboratoř, výslech a hodnocení protokolu volají přímo funkce spisu (`lab_compare`, `ask`, `evaluate`) místo klikání v okně; tlačítka u východu se mačkají voláním `_choose`. Pohyb po mapě, míření a stisk E jsou skutečné.

Related: [Generátor a řešič případů](../systemy/generator-a-resic.md), [3D modely z Blenderu](../grafika-a-zvuk/modely-blender.md)
