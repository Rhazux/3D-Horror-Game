# 8. Finální hra

[← Předchozí](07-propagace.md) · [README](../README.md) · [Další →](09-zaver.md)

> Stav: **v0.8-beta** (prosinec 2026). Finální verze 1.0 přijde po testech s hráči (fáze 4).

## Co je ve verzi 0.8-beta hratelné

| Režim | Obsah |
|---|---|
| **Nový případ** | 4 obtížnosti, 6 dramatických rodin × 2 dějové varianty, 4 dispozice nemocnice; každý spis se před vstupem ověří řešičem (jediné řešení z dosažitelných stop). Briefing, vstup do vestibulu, stopy ve světě, laboratoř, výslechy přes služební linku, místo svědka, zápisník (J) se stopami, osobami, časovou osou, souvislostmi, poznámkami a nápovědou ve třech stupních, závěrečný protokol, vyprávění noci a lidský následek. Ukládání, Pokračovat, archiv spisů a opakování podle kódu. |
| **Příběhový případ – Poslední služba** | Pevný případ pokoje 104 z verze 0.7 beze změny pravidel (dvě zakončení, honička, generátor, terminál). |

## Sestavení pro Windows

- Export: Godot 4.7.2, šablona `windows_release_x86_64`, preset **Windows Desktop** v `src/export_presets.cfg`.
- Výstup: `Posledni-sluzba.exe` + sousední `Posledni-sluzba.pck` (data nejsou vložená do EXE). Balíček ZIP obsahuje i `SPUSTENI.txt` a licence.
- Testy (`src/tests/`) se do exportu nedávají.
- Spuštění exportu bylo ověřeno na Linuxu (Godot 4.7.2, načtení `Posledni-sluzba.pck` a start hlavního menu bez chyb skriptů). **Spuštění samotného `.exe` na Windows zatím ověřeno není** – čeká na první spuštění na autorově PC.

## Protokol zakončení (Nový případ)

| Situace | Co hra udělá |
|---|---|
| Podpis se správnou osobou, místem, intervalem a sporem, s podklady ze dvou různých pramenů, z nichž aspoň jeden určuje osobu | Spis se uzavře, terminál ukáže krátké vyprávění konkrétní noci, lidský následek a rozhodný rozpor; nabídne *Nový případ*, *Zobrazit spis*, *Návrat na oddělení*. Spis se přesune do archivu jako uzavřený. |
| Chybná osoba | Hra ukáže, kterému nalezenému podkladu závěr odporuje. Žádný podklad se neztratí, lze pokračovat. |
| Správná osoba, ale nedoložená | „Z těchto materiálů se závěr nedá vyloučit, ale ani doložit“ + která otázka (osoba / místo / čas / spor) chybí. Správné jméno samo neprojde. |
| Jen jeden podklad nebo dva opisy jednoho pramene | „Přilož aspoň dva podklady z různých pramenů.“ |
| Odchod venkovními dveřmi vestibulu bez uzavření | Volba *Pokračovat v pátrání* / *Odložit spis a odejít*; spis zůstane rozpracovaný v archivu a v *Pokračovat*. |
| Odchod po uzavření | Návrat do menu, spis v archivu jako uzavřený. |

## Výkon

Měření v tomto vývojovém prostředí běží jen na **softwarovém rendereru** (Mesa llvmpipe, Vulkan 1.4) bez grafické karty. Takové číslo nevypovídá o FPS na autorově PC, proto ho neuvádím jako výsledek. Cíl 60 FPS při 1080p High a ověření v 1440p na sestavě Ryzen 7 9800X3D / RTX 5070 Ti / 32 GB **čeká na měření** release exportem na Windows.

Co verze 0.8 dělá pro výkon: mapa nového případu má 5–8 místností 7,5 × 7,5 m (méně geometrie než příběhová nemocnice), zdi mají okluzní síť (`OccluderInstance3D`), stíny vrhají jen vybrané zářivky a jen ve vysoké kvalitě, objemová mlha a SDFGI jdou vypnout v nastavení, vzdálená světla mizí podle vzdálenosti. Generátor spisu trvá průměrně **1,3 ms na pokus** (1800 sestavení v testu pokrytí).
