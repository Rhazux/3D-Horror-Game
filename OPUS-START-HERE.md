# Odložené spisy · předání 0.18-dev Ledger 04

[**Stáhnout hru pro Windows x64**](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/880505adc43cc78646717b8316d7ee9658529d70) · [Galerie před a po](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/4ecadf0530bb731fff60c17a4b8aeb262cc86621) · [Čtyři adresy za 48 sekund](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/4ecadf0530bb731fff60c17a4b8aeb262cc86621/adresy04.mp4)

[Stav](wiki/vyvoj/stav-0-18.md) · [Manifest](CURRENT.json) · [Testy](wiki/technika/testy.md) · [Graphify](wiki/technika/graphify.md)

Vycházej z poslední ověřené hlavní větve navazující na zdroj exportu `50f49733d9414fccfa9394ecde5492bdb4bf21ac`. Herní zdroje, distribuce Windows a atlas mají samostatné revize. Zkontroluj `git status`, `git ls-remote --symref origin HEAD` a graf dřív, než začneš měnit zdroje. Nespouštěj vývoj z větví distribution. Zkontroluj testy nezávislého profilu. Odložené spisy a Shelved Files jsou jedna hra. F5 na `src/project.godot` vede do služebny. První mapou je původní nemocnice sv. Anny.

První úkol pro pokračování je ověřit čitelnost na fyzickém malém displeji a první samostatné použití příloh. U výkonu zopakuj otočky a přechody v nemocnici se stopou GPU, bez snížení kvality. Dosavadní limity jsou v [přehledu](docs/atlas-0.18/meze.md).

<!-- history -->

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
