# Odložené spisy · 0.18-dev Ledger 05 · High R2.1

[**Stáhnout hru pro Windows x64**](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/660812740757d0ba120479968f05a60bb044cc22) · [Galerie před a po](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/9ef513f9099fa860cb7d4859deb59b831ebfb3c7)

[Stav](wiki/vyvoj/stav-0-18-r2.md) · [24 pohledů a graf propadů](docs/atlas-0.18/high-r2/index.html) · [Časy snímků na čtyřech mapách](docs/atlas-0.18/high-r2/README.md) · [Zdroje šablony](tools/engine/README.md)

Zdroj vykreslování je [`a062a5577`](https://github.com/Rhazux/3D-Horror-Game/tree/a062a5577148c0c5927e48ba894f9da1f918eea3). Ověř `CURRENT.json`, větev `development/astra-0.18` a projektový graf.

V Godotu otevři `src/project.godot`. F5 spustí služebnu s vykreslováním editoru. Pro měření použij Windows EXE z balíčku High R2.1. Odložené spisy a Shelved Files jsou jedna hra. První mapou zůstává původní nemocnice sv. Anny s kostkovanou recepcí.

V chodbě A se průměr změnil z 113,8 na 130,3 FPS a 1% low z 88,7 na 95,3 FPS. Při otočce za běhu dosahuje 1% low 95,2 FPS. Stabilních 120–144 FPS se v nemocnici dosáhnout nepodařilo. Další měření začni v N113-AAA8T-A při otočce mezi kroky 2490 a 2601 a při přechodu k sesterně kolem kroku 2751. Sleduj současně čas GPU, délku celého snímku a pohyb rekvizity. Porovnej nejdřív původní High R2.1 s novou změnou. Používej oddělený profil.

<!-- history -->

## Odložené spisy · předání 0.18-dev Ledger 05

[**Stáhnout hru pro Windows x64**](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/b5d743d5d3a8625646e2a5ea2aca29e0121453d3) · [Galerie před a po](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/7db26d5d07879b176611135dcb36f7af72b08edf)

[Stav](wiki/vyvoj/stav-0-18-5.md) · [Výsledky](docs/atlas-0.18/ledger05/README.md) · [Manifest](CURRENT.json) · [Graphify](wiki/technika/graphify.md)

Zdroj sestavení je [`6e6fc47c6`](https://github.com/Rhazux/3D-Horror-Game/tree/6e6fc47c6c7bbe1ce2165d2b21e224f9658f796f). Pokračuj z aktuální historie větve main. Distribuční větve obsahují hotové balíčky. Použij `git status`, `git ls-remote --symref origin HEAD` a projektový graf.

Odložené spisy a Shelved Files jsou jedna hra. F5 nad `src/project.godot` otevře služebnu. První mapou zůstává původní nemocnice sv. Anny s kostkovanou recepcí. Výkon porovnávej na Windows EXE, protože běžný editor nemá úpravy renderování z `tools/engine`. Vývojové testy pouštěj pouze v dočasných profilech.

Nejdřív zopakuj trasu `N113-AAA8T-A` v okolí kroků 2513, 2600 a 2751. Sleduj čas neprůhledných povrchů a přesunu SDFGI. Udrž rozlišení, všechny vzorky, stíny a detaily. 1% low v chodbě A zaostává a stabilních 120–144 FPS není potvrzeno. Při dalších zásazích ověř spoušť při pohybu i těsně před ukončením hry.



## Starší předání 0.18-dev Ledger 04

[**Stáhnout hru pro Windows x64**](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/880505adc43cc78646717b8316d7ee9658529d70) · [Galerie před a po](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/4ecadf0530bb731fff60c17a4b8aeb262cc86621) · [Čtyři adresy za 48 sekund](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/4ecadf0530bb731fff60c17a4b8aeb262cc86621/adresy04.mp4)

[Stav](wiki/vyvoj/stav-0-18.md) · [Manifest](CURRENT.json) · [Testy](wiki/technika/testy.md) · [Graphify](wiki/technika/graphify.md)

Vycházej z poslední ověřené hlavní větve navazující na zdroj exportu `50f49733d9414fccfa9394ecde5492bdb4bf21ac`. Herní zdroje, distribuce Windows a atlas mají samostatné revize. Zkontroluj `git status`, `git ls-remote --symref origin HEAD` a graf dřív, než začneš měnit zdroje. Nespouštěj vývoj z větví distribution. Zkontroluj testy nezávislého profilu. Odložené spisy a Shelved Files jsou jedna hra. F5 na `src/project.godot` vede do služebny. První mapou je původní nemocnice sv. Anny.

První úkol pro pokračování je ověřit čitelnost na fyzickém malém displeji a první samostatné použití příloh. U výkonu zopakuj otočky a přechody v nemocnici se stopou GPU, bez snížení kvality. Dosavadní limity jsou v [přehledu](docs/atlas-0.18/meze.md).



## Archiv předávacích poznámek

Následující cesty, čísla verzí a pokyny pro starší vydání jsou historické.

# Odložené spisy · předání WIP · 9. prosince 2026

> **Historický dokument.** Aktuální vstup je [ASTRA-START-HERE.md](ASTRA-START-HERE.md) (předání Opus → Astra, 10. 12. 2026).

Pracovní projekt je `D:/Codex/Odlozene-spisy-0.13.4/projekt`. Godot otevírá `src/project.godot`. Obsidian vault je `C:/Users/danie/Documents/3D-Horror-Game`. Předávací balíček a neveřejná lokální záloha jsou v `D:/Codex/Predani-Opus-2026-12-09`.

Vývojová větev je `development/odlozene-spisy-original`, předávací větev `handoff/opus-terminal-2026-12-09`. Poslední doložená vydaná řada je 0.13.5-dev (herní revize `cbdebc1`, dokumentace vydání `bf39cd1`). Poslední exportovaný a dílčím způsobem ověřený kandidát je 0.13.6-dev ze zdrojů `5e2090d`. Nejnovější změna přidala skutečné trasy místnostmi do příručky a připravila model drženého zařízení při příchodu.

Odložené spisy a Shelved Files jsou dvě jména jedné hry. První mapou je původní nemocnice sv. Anny s kostkovanou recepcí, chodbou A a pokojem 104. Zachovat staré spisy, archivy, nástěnky, vizuál deníku a CRT. Pod J je implementovaný držený polní počítač s příručkou, laboratoří a závěrečným protokolem. Odevzdání případu stále patří k východu.

Práce se zastavila při čtení `src/scripts/cases/nc_generator.gd` (generování osob) a `nc_data.gd` pro požadavek na běžná anglická jména. Změna jmen zatím není napsaná. Rozsah jedinečnosti mezi kariérami ani mezi spisy nebyl potvrzen. Rozehraný vlastní případ `N112-PTX9A-A` v nemocnici nebyl dokončen. Night Shift má změněnou roli napájení. Výsledky kontroly a hranice ověření uvádí delší předání.

**První krok po převzetí:** otevři úplné zadání přenosného terminálu a na kopii izolovaného profilu `hospital-final/data` obnov uvedený případ v přiloženém Windows kandidátu. Přes J otevři laboratoř a protokol, zavři J a zkontroluj návrat na stejné místo se zachovanými nálezy. Kontrola před a po musí ukázat run_id `1796828904-46318`, úvod a čtyři nalezené podklady. Přesná kopie rozehraného spisu je v neveřejném ZIPu `Soukrome/Rozehrane-testy-na-isolovanych-profilech.zip`. Před implementací jmen vyčkej na avizované upřesnění uživatele.

Podrobnosti a odkazy jsou ve [vývojovém předání](wiki/vyvoj/PREDANI-PRO-OPUS.md).
