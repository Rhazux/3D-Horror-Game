# 8. Finální hra

[← Předchozí](07-propagace.md) · [README](../README.md) · [Další →](09-zaver.md)

> Stav: **v0.9-beta** (prosinec 2026). Finální verze 1.0 přijde po testech s hráči (fáze 4).

## Co je ve verzi 0.9-beta hratelné

Hlavní menu: **Pokračovat**, **Nový případ**, **Archiv spisů**, Nastavení, Jas, Autoři, Ukončit.

| Část | Obsah |
|---|---|
| Spisy | 4 obtížnosti, 6 dramatických rodin × 2 dějové varianty, 4 dispozice nemocnice. Každý spis se před vstupem ověří řešičem (jediné řešení z dosažitelných stop). |
| Vyšetřování | spisová složka, vstup do vestibulu, důkazy ve světě, laboratoř, výslechy přes služební linku, místo svědka, dvě strašidelné situace |
| Vyšetřovací deník (J) | Spis, Podezřelí (razítka), Důkazy (filtr, poznámky), Časová osa, Souvislosti, Výslech, nápověda ve třech stupních |
| Závěr | závěrečný protokol na CRT terminálu, vyprávění noci a lidský následek |
| Ukládání | průběžné ukládání, Pokračovat, archiv spisů, opakování podle kódu, přenos uložených her z verzí pod pracovním názvem |
| Přístupnost | titulky se zdrojem, větší písmo, klidný režim |

Pevný příběh pokoje 104 (verze 0.5–0.8) už z menu spustit nejde. Popis je v [kapitole 2](02-game-design.md#historie-pevný-příběh-poslední-služba).

## Sestavení pro Windows

- Export: Godot 4.7.2, šablona `windows_release_x86_64`, preset **Windows Desktop** v `src/export_presets.cfg`.
- Výstup: `Odlozene-spisy.exe` + sousední `Odlozene-spisy.pck` (data nejsou vložená do EXE). Balíček ZIP obsahuje i `SPUSTENI.txt` a licence (složka `Licence/`).
- Uživatelská data: `%APPDATA%/Odlozene-spisy/`.
- Testy (`src/tests/`) se do exportu nedávají.
- Spuštění exportu verze 0.8 bylo ověřeno na **Windows 11 na autorově notebooku (NVIDIA GeForce RTX 4060 Laptop GPU)**: hra prošla menu, sestavila spis S33-AAAAZ-A a odehrála měřicí trasu.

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

### Skutečné měření na Windows (release export)

Měřicí trasa je součástí hry: `Odlozene-spisy.exe -- --case-code=S33-AAAAZ-A --benchmark`. Hráč postupně stojí v rohu každé ze sedmi místností spisu a za 6 s se otočí dokola; zapisují se délky všech snímků do `benchmark_pripad.txt` v uživatelské složce hry. VSync se pro měření vypne.

| Údaj | Hodnota |
|---|---|
| Počítač | notebook autora, Windows 11, **NVIDIA GeForce RTX 4060 Laptop GPU** |
| Hra | release export 0.8-beta, Godot 4.7.2, Forward+ (Vulkan) |
| Okno | 1628 × 900 (vnitřní měřítko 100 %) |
| Nastavení | vysoká kvalita, globální osvětlení (SDFGI), odrazy, prach – vše zapnuto; VSync vypnut |
| Snímků | 5939 |
| Medián | **6,94 ms** (≈ 144 FPS) |
| 95. percentil | **9,09 ms** |
| 99. percentil | 10,00 ms |
| Snímky nad 33,3 ms | **0** |
| Nejhorší snímek | 11,26 ms (Služební vestibul – první snímky po načtení) |
| Průměr | 141,3 FPS |

Rozpočet pro 60 FPS je 16,67 ms – 95. percentil je s velkou rezervou pod ním. **Neměřeno:** 1920 × 1080 a 2560 × 1440 na sestavě Ryzen 7 9800X3D / RTX 5070 Ti (v této relaci nebyla k dispozici – připojený počítač je notebook s RTX 4060), delší trasy s otevíráním dveří. Čísla ze softwarového rendereru ve vývojovém prostředí se jako výsledek neuvádějí.

Měření výše pochází z verze 0.8. Verze 0.9 navíc slučuje statické sítě (viz [kapitola 3](03-grafika.md#výkon)), nové měření na stejném notebooku čeká na spuštění. Co hra dělá pro výkon: mapa nového případu má 5–8 místností 7,5 × 7,5 m, zdi mají okluzní síť (`OccluderInstance3D`), stíny vrhají jen vybrané zářivky a jen ve vysoké kvalitě, objemová mlha a SDFGI jdou vypnout v nastavení, vzdálená světla mizí podle vzdálenosti. Generátor spisu trvá průměrně **1,3 ms na pokus** (1800 sestavení v testu pokrytí).
