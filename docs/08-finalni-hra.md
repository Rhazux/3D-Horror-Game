# 8. Finální hra

[← Předchozí](07-propagace.md) · [README](../README.md) · [Další →](09-zaver.md)

> Stav: **v0.8-beta** (prosinec 2026). Finální verze 1.0 přijde po testech s hráči (fáze 4).

## Co je ve verzi 0.9-beta hratelné

Od verze 0.9 je hra jen o případech (menu: Pokračovat, Nový případ, Archiv spisů) a všechny poznatky se vedou ve vyšetřovacím deníku. Popis níže z verze 0.8 platí dál.

### Verze 0.8-beta

| Režim | Obsah |
|---|---|
| **Nový případ** | 4 obtížnosti, 6 dramatických rodin × 2 dějové varianty, 4 dispozice nemocnice; každý spis se před vstupem ověří řešičem (jediné řešení z dosažitelných stop). Briefing, vstup do vestibulu, stopy ve světě, laboratoř, výslechy přes služební linku, místo svědka, zápisník (J) se stopami, osobami, časovou osou, souvislostmi, poznámkami a nápovědou ve třech stupních, závěrečný protokol, vyprávění noci a lidský následek. Ukládání, Pokračovat, archiv spisů a opakování podle kódu. |
| **Příběhový případ – Poslední služba** | Pevný případ pokoje 104 z verze 0.7 beze změny pravidel (dvě zakončení, honička, generátor, terminál). |

## Sestavení pro Windows

- Export: Godot 4.7.2, šablona `windows_release_x86_64`, preset **Windows Desktop** v `src/export_presets.cfg`.
- Výstup: `Posledni-sluzba.exe` + sousední `Posledni-sluzba.pck` (data nejsou vložená do EXE). Balíček ZIP obsahuje i `SPUSTENI.txt` a licence.
- Testy (`src/tests/`) se do exportu nedávají.
- Spuštění exportu ověřeno na **Windows 11 na autorově notebooku (NVIDIA GeForce RTX 4060 Laptop GPU)**: `Posledni-sluzba.exe` se spustil, prošel menu, sestavil spis S33-AAAAZ-A a odehrál měřicí trasu. Na Linuxu ověřeno načtení `Posledni-sluzba.pck` bez chyb skriptů.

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

Měřicí trasa je součástí hry: `Posledni-sluzba.exe -- --case-code=S33-AAAAZ-A --benchmark`. Hráč postupně stojí v rohu každé ze sedmi místností spisu a za 6 s se otočí dokola; zapisují se délky všech snímků do `benchmark.txt` v uživatelské složce hry. VSync se pro měření vypne.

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

Rozpočet pro 60 FPS je 16,67 ms – 95. percentil je s velkou rezervou pod ním. **Neměřeno:** 1920 × 1080 a 2560 × 1440 na sestavě Ryzen 7 9800X3D / RTX 5070 Ti (v této relaci nebyla k dispozici – připojený počítač je notebook s RTX 4060), příběhový případ a delší trasy s otevíráním dveří. Čísla ze softwarového rendereru ve vývojovém prostředí se jako výsledek neuvádějí.

Co verze 0.8 dělá pro výkon: mapa nového případu má 5–8 místností 7,5 × 7,5 m, zdi mají okluzní síť (`OccluderInstance3D`), stíny vrhají jen vybrané zářivky a jen ve vysoké kvalitě, objemová mlha a SDFGI jdou vypnout v nastavení, vzdálená světla mizí podle vzdálenosti. Generátor spisu trvá průměrně **1,3 ms na pokus** (1800 sestavení v testu pokrytí).
