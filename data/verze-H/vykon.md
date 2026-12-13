# Noční trasy · 0.17-dev H

[Data všech běhů](metrics.json) · [Časy jednotlivých snímků, vstupy a senzory](frames/) · [Výpočet](https://github.com/Rhazux/3D-Horror-Game/blob/8a9e70a0e3dd10b7d7798b25c23e328740e38357/tools/latency/field_017/report.py)

**Notebook, RTX 4060 Laptop, Windows, Vulkan Forward+, nativní 1920 × 1080 High.** Starší balíček c036b2b a nový 7d06a01. Tři samostatná spuštění pro každou kombinaci. Pořadí starší → nová, nová → starší, starší → nová. Uvádím medián tří hodnot. Max je nejdelší snímek ze všech tří měření. Sloupce s jednou hodnotou ukazují novou verzi.

| Trasa | FPS před → po | 1% low před → po | 0,1% low | P95 / P99 (ms) | Max. (ms) | Do 8,33 ms | Do 6,94 ms |
|---|---:|---:|---:|---:|---:|---:|---:|
| Nemocnice | 145,7 → 145,8 | 93,8 → 94,4 | 81,3 | 8,95 / 9,98 | 14,78 | 87,0 % | 58,7 % |
| Kaple | 147,9 → 146,0 | 101,0 → 99,7 | 80,1 | 8,12 / 9,22 | 14,91 | 95,9 % | 59,4 % |
| Třídírna | 160,6 → 160,6 | 108,6 → 108,8 | 91,1 | 7,45 / 8,51 | 12,96 | 98,8 % | 85,6 % |
| Kino | 155,5 → 156,3 | 105,1 → 108,2 | 84,8 | 7,39 / 8,58 | 15,20 | 98,6 % | 80,7 % |
| Služebna | 318,1 → 317,2 | 249,2 → 249,5 | 209,7 | 3,74 / 3,86 | 7,19 | 100,0 % | 100,0 % |

## Co se dělo při pohybu

Hodnoty v jednotlivých situacích jsou v FPS, vždy 1% low před a po. Krátká událost má malý vzorek a může ji určit jediný snímek. Úsek po blesku odpovídá značce post_storm. Do interakcí patří stisky hráče, deník i dveře. Kód místnosti v záznamu může při průchodu prahem označovat sousední prostor.

| Trasa | 1% low při otočení | Po blesku | Dveře | Interakce a deník | Nejdelší snímek nové trasy |
|---|---:|---:|---:|---:|---|
| Nemocnice | 119,5 → 124,0 | 120,2 → 114,4 | 105,0 → 104,3 | 97,8 → 97,7 | Medical records · input_interact · — · 14,78 ms |
| Kaple | — → — | — → — | 109,8 → 112,4 | 100,3 → 96,0 | Public sanctuary · input_journal · — · 14,91 ms |
| Třídírna | — → — | — → — | 117,7 → 118,0 | 113,6 → 112,1 | Parcel concourse · input_journal · — · 12,96 ms |
| Kino | — → — | — → — | 121,8 → 119,6 | 100,1 → 103,1 | Public cinema · input_journal · — · 15,20 ms |

## Zátěž při stejných vstupech

| Trasa v 0.17 | CPU render / GPU ms | Proces / fyzika ms | Volání | Primitiva | RAM / VRAM MiB | Příprava s | W | MHz | °C |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Nemocnice | 1,08 / 5,76 | 8,32 / 0,80 | 733 | 983132 | 2609 / 2163 | 9,35 | 90,5 | 2368,4 | 86,2 |
| Kaple | 1,14 / 6,20 | 8,85 / 1,22 | 742 | 828096 | 2567 / 1478 | 11,82 | 93,6 | 2381,3 | 86,5 |
| Třídírna | 1,05 / 5,45 | 8,27 / 0,84 | 616 | 765921 | 2570 / 1529 | 10,42 | 93,1 | 2389,3 | 86,4 |
| Kino | 1,09 / 5,77 | 8,47 / 0,68 | 726 | 1087516 | 2527 / 1511 | 10,68 | 93,8 | 2387,3 | 86,4 |
| Služebna | 0,74 / 2,86 | 3,63 / 0,53 | 879 | 368024 | 1124 / 555 | 4,30 | 86,9 | 2430,0 | 85,2 |

**Napájení a teplota.** Před úpravou 15/15 AC, nejvýš 87,5 °C, příznak hardwarového teplotního omezení v 0 odečtech. Po úpravě 15/15 AC, nejvýš 87,6 °C, příznak hardwarového teplotního omezení v 0 odečtech. Odečty NVIDIA pokrývají celou GPU, včetně jiných aplikací. Výkonový limit, BIOS ani systémový profil se neměnily. Měřidlo CPU vykreslení a GPU patří hlavnímu viewportu, čas procesu obsahuje i jiné činnosti. Nelze je sčítat. RAM je špička rezidentní části procesu, VRAM je údaj enginu. Doba přípravy READY je podle hodin ovladače od zahájení přípravy scény, v kanceláři od startu procesu.

## Odezva přenosného terminálu

Tři skutečné první stisky v uloženém spisu na každé verzi. Vstup ovladače až k odpovídajícímu vykreslení, bez zpoždění fyzického displeje.

| První stisk | 0.16.2 (ms) | 0.17 (ms) |
|---|---:|---:|
| Field tools | 8,66 / 7,47 / 8,22 | 8,05 / 8,44 / 7,46 |
| Laboratory | 15,57 / 14,16 / 15,07 | 13,20 / 15,38 / 14,25 |
| 02 | 16,46 / 15,17 / 16,17 | 15,63 / 15,61 / 16,04 |
| Compare | 19,44 / 16,27 / 15,92 | 18,83 / 17,25 / 17,00 |
| Review | 16,58 / 16,65 / 16,20 | 16,61 / 15,41 / 14,98 |
| Cite pair | 15,74 / 14,56 / 15,57 | 15,35 / 15,41 / 15,81 |
| Open Both Records | 21,96 / 22,18 / 20,88 | 22,70 / 22,43 / 20,13 |
| Final Report | 10,91 / 10,90 / 10,62 | 11,00 / 10,21 / 10,34 |

## Jak zopakovat porovnání

- [Ovladač trasy](https://github.com/Rhazux/3D-Horror-Game/blob/8a9e70a0e3dd10b7d7798b25c23e328740e38357/tools/latency/frame_stability/routes_154.gd) bere uložené vstupy na fyzikálním taktu. Žádný synchronní navigátor nevyhledává trasu během měření. Kódy a hodnoty jsou ve složce frames. Čtyři mapy používají totožné starší kódy, aby změny rozložení nových spisů nezkreslovaly srovnání.
- [Služebna](https://github.com/Rhazux/3D-Horror-Game/blob/8a9e70a0e3dd10b7d7798b25c23e328740e38357/tools/latency/field_0162/office.gd) používá otáčení před tabulemi. Samostatně se vyhodnocuje [vstup do laboratoře](https://github.com/Rhazux/3D-Horror-Game/blob/8a9e70a0e3dd10b7d7798b25c23e328740e38357/tools/latency/field_0162/clicks.gd). Odběry jednotlivými nástroji a fotografování jsou funkční zkoušky mimo časované trasy. Kamera pro inspekci a nahrávání videa jsou při měření vypnuté.
- Průměr FPS je 1000 děleno průměrným časem snímku v ms. 1% a 0,1% low používají nejpomalejší procento nebo promile, počet zaokrouhlený nahoru. P95 a P99 jsou pořadové hodnoty. Každý pomalý snímek zůstává. První čas od založení čítače uprostřed snímku nemá předchozí hranici snímku. V surovém CSV je zachován a v JSON je i výpočet včetně něj v poli inclusive. Souhrn používá kompletní intervaly. Žádná mez pro vyhození extrémů se nepoužívá.
- Samotný počet vykreslovacích volání nedokládá zrychlení. [Diagnostika](../../vykreslovani.md) ukazuje úsporu viditelných objektů v konkrétních pohledech a hranice závěru.
