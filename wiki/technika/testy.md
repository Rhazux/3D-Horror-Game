---
title: Testy a kontroly
date: 2026-12-18
tags: [technika, testy]
aliases: [QA]
---

# Testy a kontroly

## 0.19-dev Field 09 · 18. 12. 2026

Kontroly pokrývají 10 000 spisů, 48 automatických průchodů exportem a 7 vykreslených návštěv. Kontrolní čtenář odmítl změněný čas i chybějící a zdvojený zdroj. [Protokol](../vyvoj/overeni-field09.md)

## 0.19-dev Field 08 · 17. 12. 2026

Prověř přístup ke každému číslu samostatně. Samotné uzavření případu nedokládá dosažitelnost volitelného materiálu. Při kontrole porovnej polohu, promíchané podklady, čas uzamčení, vyhodnocení a archiv. [Protokol](../vyvoj/overeni-field08.md)

## 0.19-dev Field 07 · 17. 12. 2026

[Metoda a výsledky](../vyvoj/overeni-field07.md) · [Opakovatelná kontrola N9](../../tools/latency/field_019/README.md). U každé dávky zapečeť odpovědi před hodnocením. Počet spisů odděl od počtu fyzických průchodů i od počtu nezávislých hráčů.

## 0.19-dev Field 06 · 17. 12. 2026

Viz [[../vyvoj/overeni-field06|Výsledky Windows]]. Hlídáme vrácení do časové osy po přehrání citace a platnost přístupového předmětu po akci. Test access_hud.tscn vyžaduje samostatný profil. Projde tři velikosti textu i oba stavy výbavy. Při načtení musí být vidět i karta získaná před otevřením scény.

## 0.19-dev Field 05 · 17. 12. 2026

Začni odděleným profilem a kontrolou `field_exit_guard.tscn`. Poté spusť `field_nights.tscn` s uživatelským přepínačem `--large`. Kontroluje i to, že střepy nezablokují trasu jako pevný předmět. Populační zkouška v `field_population.tscn` čte řešení, a proto ji odděl od zaslepeného hraní. Scény tests se do balíčku nevyvážejí. Ovladače výsledného Windows balíčku umisťuj výhradně do soukromých testovacích kopií. Ověř celý počet otázek příslušného spisu a jeho vlastní záznam v archivu. [[overeni-field05]]

<!-- history -->

## Historie · před Field 05

## 0.19-dev Field 04 · 16. 12. 2026

[[overeni-field04|Postup a konkrétní výsledky]] · [Strojově čitelný souhrn](../../docs/atlas-0.19/field04/checks.json). Používej vždy novou prázdnou složku pro jednotlivé testy. Skripty nad kopií PCK a EXE patří pouze do dočasného pracovního adresáře. V předávané hře nesmí být `override.cfg` ani testovací ovladač.

<!-- history -->

## Historie · před Field 04

## 0.19-dev Field 02 · 16. 12. 2026

Pro kontrolu vydání spusť z kořene `python tools/latency/field_019/verify.py --self-test --package <ZIP>`. Nezávislé vyhodnocení dokumentů je v `independent.py`. Postup, rozsah a odchylky jsou v [atlasu](../../docs/atlas-0.19/README.md). Pro starší generátory viz [porovnání](../../docs/atlas-0.19/legacy.md).

[[vyvoj/stav-0-19|Stav vydání a otevřené kontroly]]

<!-- current-field-02 -->
<!-- history -->

## Historie do 15. 12. 2026

## 0.18-dev Ledger 05 · High R5 · 15. 12. 2026

Na RTX 4060 Laptop proběhlo 24 měření v nativním 1920 × 1080 High. Každou mapu jsme projeli třikrát v R4 a třikrát v R5. Porovnali jsme 48 dvojic ze stejných kamer. Po stažení prošla kontrola 26 souborů, čtyři automatická vyšetřování s výsledkem 2/2 včetně archivu, tři kontroly focení a zápisu a tři otevření při současném pokusu vyvolat pauzu.

Výsledky přepočítá `tools/latency/field_01809/verify.py`. Test `check_open.py` připraví samostatnou jízdu s pokusem o pauzu při každém otevření. Ověří vybraný záznam, obsah uloženého spisu a návrat do chůze. Při měření výkonu použij výhradně původní časovací skript.

[[vyvoj/stav-0-18-r5|High R5 · deník a otočka v chodbě]]

## 0.18-dev Ledger 05 · High R4 · 15. 12. 2026

Na RTX 4060 Laptop proběhlo 24 měření na 1920 × 1080 High. Každou ze čtyř map jsme projeli třikrát v R3 a třikrát v R4. Zvlášť jsme porovnali 48 pohledů ze stejných kamer. Po stažení prošla kontrola 25 souborů, čtyři automatická vyšetřování s výsledkem 2/2 včetně archivu a tři kontroly focení a zápisu.

Kontrolu výsledků provádí `tools/latency/field_01808/verify.py`. Projekce a shody vzdáleností kontroluje `grid_checks.py`. Pro rozklad počítadla na stíny, rozhraní a hlavní obraz použij `layers.py`. Diagnostické běhy do mediánů nepatří.

[[vyvoj/stav-0-18-r4|High R4 · stíny a otočky]]

## 0.18-dev Ledger 05 · High R3 · 15. 12. 2026

Na RTX 4060 Laptop proběhly tři nové jízdy R3 v každé mapě na 1920 × 1080 High. V nemocnici se mezi nimi vystřídaly i tři kontrolní jízdy R2.1. Ostatní srovnání vycházejí ze starších měření R2.1. Zvlášť jsme porovnali 24 stejných pohledů. Po stažení prošla kontrola 24 souborů, čtyři automatická vyšetřování s výsledkem 2/2 včetně archivu a tři kontroly focení a zápisu.

Kontrolu výsledků provádí `tools/latency/field_01807/verify.py`. Výpočet sousedů, projekci a paritu kontroluje `grid_checks.py`. `phases.py` vytváří samostatný měřicí skript. Diagnostické běhy se do mediánů nezahrnují.

[[vyvoj/stav-0-18-r3|High R3 · chodba A a kaple]]

## 0.18-dev Ledger 05 · High R2.1 · 15. 12. 2026

[[../vyvoj/stav-0-18-r2|Stav High R2.1]] · [Měření a limity](../../docs/atlas-0.18/high-r2/README.md) · [Protokol případů](../../docs/atlas-0.18/high-r2/data/cases.json)

Obě verze prošly na RTX 4060 Laptop třikrát stejnou trasu na každé mapě při 1920 × 1080 High. V dalších třech dvojicích jízd jsme přímo vystřídali obě verze v nemocnici. Zvlášť proběhlo srovnání 24 dvojic záběrů. Po stažení prošla kontrola všech 23 souborů, čtyři automatická vyšetřování s výsledkem 2/2 a archivem, snímek za pohybu, ukládání a zavření při zápisu fotky. V kapli ve stejném úseku první interakce kleslo maximum ze tří jízd z 27,616 / 25,678 / 18,931 ms v meziverzi R2 na 8,368 / 6,611 / 6,740 ms v R2.1. V první jízdě R2.1 se jinde při chůzi objevil snímek 48,308 ms. Zůstal ve výsledcích.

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
