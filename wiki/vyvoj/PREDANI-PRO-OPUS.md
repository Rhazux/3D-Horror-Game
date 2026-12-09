---
title: Předání pro Opus
tags: [vyvoj, wip, predani]
---

# Odložené spisy · předání WIP · 9. prosince 2026

Pracovní projekt je `D:/Codex/Odlozene-spisy-0.13.4/projekt`. Godot otevírá `src/project.godot`. Obsidian vault je `C:/Users/danie/Documents/3D-Horror-Game`. Předávací balíček a neveřejná lokální záloha jsou v `D:/Codex/Predani-Opus-2026-12-09`.

Vývojová větev je `development/odlozene-spisy-original`, předávací větev `handoff/opus-terminal-2026-12-09`. Poslední doložená vydaná řada je 0.13.5-dev (herní revize `cbdebc1`, dokumentace vydání `bf39cd1`). Poslední exportovaný a dílčím způsobem ověřený kandidát je 0.13.6-dev ze zdrojů `5e2090d`. Nejnovější změna přidala skutečné trasy místnostmi do příručky a připravila model drženého zařízení při příchodu.

Odložené spisy a Shelved Files jsou dvě jména jedné hry. První mapou je původní nemocnice sv. Anny s kostkovanou recepcí, chodbou A a pokojem 104. Zachovat staré spisy, archivy, nástěnky, vizuál deníku a CRT. Pod J je implementovaný držený polní počítač s příručkou, laboratoří a závěrečným protokolem. Odevzdání případu stále patří k východu.

Práce se zastavila při čtení `src/scripts/cases/nc_generator.gd` (generování osob) a `nc_data.gd` pro požadavek na běžná anglická jména. Změna jmen zatím není napsaná. Rozsah jedinečnosti mezi kariérami ani mezi spisy nebyl potvrzen. Rozehraný vlastní případ `N112-PTX9A-A` v nemocnici nebyl dokončen. Night Shift má změněnou roli napájení. Výsledky kontroly a hranice ověření uvádí delší předání.

## Kde přesně navázat

1. Rozbal lokální `Soukrome/Rozehrane-testy-na-isolovanych-profilech.zip` mimo zdroje, zkopíruj adresář `hospital-final/data` do nového prázdného pracovního adresáře. Stejná výchozí data jsou v `D:/Codex/Odlozene-spisy-0.13.6/tests/hospital-final/data`. Spusť přiložený kandidát podle příkladu níže a zvol pokračování. Očekávaný spis je `N112-PTX9A-A`, run_id `1796828904-46318`, úvod a čtyři nalezené podklady. Otevři a zavři J, porovnej počet nálezů i polohu před a po. Pokud máš pouze sdílený ZIP, vytvoř izolovaný profil a otevři stejný kód jako nový případ. Přesná rozehraná pozice je pouze v soukromé záloze.
2. V nemocnici se podle hráčských informací dostaň přes sesternu do vyšetřovny. Projdi stopu, porovnání, návrat ke zdroji, vlastní protokol, odevzdání u východu a otevření zprávy v archivu. Přístup do vyšetřovny byl objasněn z půdorysu místností při práci na příručce. Tuto zkoušku označ jako interní s touto znalostí. Kontrolu začátečníkem vede jiný hráč. Pro slepý průchod předem neotvírej složky se spoilerovými logy.
3. Po uživatelově upřesnění jedinečnosti dej přednost anglickým jménům. Začni v `nc_generator.gd` a `nc_data.gd`, porovnej s historickým generátorem, skloňovanými zmínkami, iniciálami, deníkem, laboratoří, oběťmi a starým uloženým případem. Změř stabilitu osobních ID, opětovné načtení jména téže osoby a kolize podle schváleného rozsahu. Potom zopakuj měření a kontroly výsledného sestavení.

## Co je v kódu

| Oblast | Místo a rozhodnutí |
| --- | --- |
| Držený počítač | `src/scripts/cases/field_terminal_shell.gd` vytváří 3D tělo, ruce, prsty a manžety v samostatném SubViewportu. `hand()` sestaví úchop, `set_resolution()` mění velikost výřezu. `case_journal.gd` řeší vytažení, `stow()`, vstupy a otevření existujících vnitřních obrazovek. |
| V terénu | `case_game.gd`, `case_evidence.gd`, `case_journal.gd`, `case_file.gd` propojují domácí stránku, nálezy, laboratorní srovnání, původní záznamy a protokol. Stav karet a rozpracovaný zápis přežívají uložení. Odevzdání a hodnocení probíhá u východu. Umístění starého terminálu zůstalo rezervované pro stabilitu generování. |
| Night Shift | `night_circuit.gd::install()` osazuje orientační a pracovní světla u skutečných pracovních ploch. `apply_power()` přepíná oba okruhy. Staré pole `instrument_power` dál čte uložené nastavení. Baterie terminálu umožňuje analýzu v obou polohách. |
| Služebna a nápověda | `records_office.gd`, `case_brief.gd`, `case_menu.gd`, `case_intro.gd`, `src/scripts/ui/hud.gd` a `src/locale/en.po`. Trasy vysvětlují fyzické propojení místností, včetně původní nemocnice. Filtry místností nesou předponu „Room ·“. |
| Historie implementace | `git diff --stat bf39cd1 5e2090d` vypíše úplný seznam změněných herních souborů. `767cadf0a18c949ccc3cbf7fc4515e7541678afb` je první implementační commit, `5e2090d6716c0e56ec0ce4db1d5f2e20dfd7b880` doplnil orientaci a přípravu drženého zařízení. |

## Ověření a otevřená místa

- **0.13.5-dev**. Zdroj hry `cbdebc18367ecbf03b64d9e020989479e88a32cf`, dokumentace `bf39cd1814929aa91075ef380975f848feaaf47d`. Čtyři dříve uzavřené případy a výsledky jsou v [atlasu](../../docs/atlas-0.13.5/README.md). [Windows ZIP vydané verze](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/f00a2eb71ef633d9e6d5441c2d607a81a779e84d/Odlozene-spisy-0.13.5-dev-Windows.zip) má SHA-256 `f164d7b6bc509b19ce2bbcfddf08a39c37e0a278cd98af5d6ffe3dc0eeb5f8db`.
- **0.13.6-dev WIP, zdroj 5e2090d**. Přiložený Windows ZIP má 97 769 620 bajtů a SHA-256 `4080d34ddc9f15ab0caed530690238d3e4414a28c76518186b724e33017dbbc7`. PCK má SHA-256 `adb83f60457062864d829ba7f9f7c47ea41603bf86d019ceece2f809d0a0bd93`. Logy `delivery-*` dokládají 32 automatizovaných vyšetřování, 101/101 doložených odpovědí a 32 průchodů výběrem na tabuli. Negativní varianty „empty“, „weak“ a „wrong“ skončily 0/2, 0/2 a 1/2. Test chodí a používá vstupy, má programovou navigaci. Samostatnou úvahu člověka je třeba ověřit zvlášť. Historický restart, návrat k seznamu osob, ukázka laboratoře, velký otisk v 720p a obrazovka v 1440p mají vlastní logy. Snímky této konkrétní sestavy jsou také v předávacím ZIPu v Kontroly.
- **Předchozí kandidát 767cadf**. `ui-poprve`, `ui-opakovane`, `po-1` a `po-2` používaly PCK s prefixem SHA `4f48423dd18c1e`. Zachytily odezvu J, zápis během editace, návrat k výbavě a trasu na RTX 4060 Laptop. CSV před úpravou jsou v `pred-1` a `pred-2`. Finální opakování A/B pro 5e2090d a stejný hardware zůstává otevřené. Starší náhled z `docs/atlas-0.13.6/stazeni.txt` předchází doplnění tras.
- **Chyby a slepé uličky**. Některé logy obsahují při ukončení ObjectDB, RID textur, v jednom či více bězích také „Parameter t is null“. Historický restart ohlásil čtyři prostředky používané při ukončení. Anonymní RefCounted se objevil i u staršího kontrolního sestavení. Příčina všech hlášení a případná souvislost s delší relací jsou otevřené. Vizuální nástroj jednou zvolil filtr místnosti „Laboratory“ místo karty, proto test zaciluje konkrétní panel. Technický úspěch průchodu nepoužívej jako důkaz bezchybného ukončení ani samostatného pochopení hry.
- Správný rozehraný save je `hospital-final/data`. V `hospital-guide/data` je jiný spis `N142-MX2GE-A`. Samostatné střetnutí se skutečnou stopou, úplné lidské dohrání a externí kontrola angličtiny zůstávají otevřené. Při předání neběží herní test ani další agent. Godot editor je otevřený nad kopií ve vaultu. Titulek okna neukazoval neuloženou scénu. Záloha zachycuje soubory na disku.

## Spuštění, reprodukce a nástroje

Godot 4.7.2.stable.official.ed1daf0bf, Blender 5.3.0, Git 2.56.0.windows.4, Python 3.15.0 a Graphify 0.9.129. Godot verze pochází z exportního protokolu. Samostatný dotaz na verzi v tomto prostředí vrátil nenulový kód. Příklad v PowerShellu počítá s rozbalením zdrojového ZIPu a pracovní kopií profilu.

~~~powershell
$godot = 'C:/Users/danie/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe'
& $godot --editor --path ./projekt/src
# Z rozbaleného Windows kandidáta. Předem zkopíruj hospital-final/data do vlastní složky.
./Odlozene-spisy.exe -- --data-dir=D:/Codex/Opus-pokus/data
# Samostatný výstupní adresář musí existovat.
& $godot --headless --path ./projekt/src --export-pack 'Windows Desktop' D:/Codex/Opus-export/Odlozene-spisy.pck
~~~

Pro stejný Windows obal použij EXE z přiloženého kandidáta, nový PCK a všechny licence. Pro čistý plný export použij odpovídající Windows exportní šablonu Godotu a `--export-release 'Windows Desktop'`. Během předání nevznikl nový export. Poslední exportní log je v `Kontroly/export.log`.

Pro technickou kontrolu exportu zkopíruj EXE a PCK do prázdné složky, přidej `driver.gd` z příslušného `Kontroly/tests/delivery-…` a oprav absolutní cestu v jeho `override.cfg` na tuto kopii. Příklad automatické kontroly případu používá níže pořadí argumentů. Spusť jej teprve po vlastním nespoilerovaném průchodu. Čisté herní sestavení se spouští bez ovladače testu.

~~~powershell
./Odlozene-spisy.exe --headless --fixed-fps 60 --quit-after 190000 --log-file D:/Codex/Opus-pokus/test.log -- D:/Codex/Opus-pokus --data-dir=D:/Codex/Opus-pokus/test-data --solve=N112-4TAXX-H --night
~~~

Původní dočasné testovací skripty, screenshoty a logy jsou v `D:/Codex/Odlozene-spisy-0.13.6`. V ZIPu jsou převzaté testovací skripty a logy pod `Kontroly`, obě sestavení pod `Windows` a celé autorské zadání pod `Zadani`, včetně originálního ZIPu, ZACNI-ZDE.md, REFERENCE.html a šesti referenčních obrázků. Obsidian čte Markdown přímo. Pro hledání bez Graphify použij `rg` v těchto cestách nebo načti JSON grafu. Pro obnovu se stageovanými zdroji spusť z projektu `python tools/graphify/refresh.py`. Push vyžaduje zápis na předávací větev existujícího GitHub repozitáře. Přihlaš se vlastním již schváleným Git účtem. Žádné přístupové údaje nepotřebuješ v projektu.

Blender podklady jsou generátory v `assets-raw/blender`, včetně jejich pomocných skriptů. V projektu a místním vaultu nebyl nalezen žádný soubor .blend. Všech 102 GLB v projektu má skutečnou hlavičku glTF a žádný externí URI odkaz na obraz či buffer. Materiály a textury definované Godotem jsou přibalené v projektu. Při předání se Blender modely nepřegenerovaly.

Soukromá záloha zachovává pracovní strom před checkpointem včetně .git, importních mezipamětí, nastavení editoru, změn ve vaultu a místních profilů. Druhý soukromý ZIP zachovává izolované testovací profily. Ke sdílení s Opusem slouží zdrojový ZIP. Přístup k rozehranému soukromému profilu uděluje vlastník zvlášť.
