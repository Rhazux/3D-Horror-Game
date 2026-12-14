# Kolik snímků se vejde do rozpočtu

0.18-dev Ledger 04 • Windows x64 • 14. 12. 2026

A = 0.17-dev I. B = 0.18-dev Ledger 04. Notebook v síti, Windows 11 Home 26300, Ryzen 9 7845HX, RAM 15,21 GiB dostupné systému, RTX 4060 Laptop 8 188 MiB, ovladač 621.47. Godot 4.7.2, vlastní Windows Forward+, Vulkan 1.4.357. High v nativních 1920 × 1080, poměr 1,00, vypnutá automatická regulace, VSync i limit snímků, FOV 75°, MSAA ×2, mlha, SSR a SDFGI. Přesná šablona i B v [manifestu](data/windows.json). PCK A má SHA-256 `3b02e5e61b2afdf3b856330f7efdecb7c79eb7592eb224130ed6174126a44525`.

Trasy v pořadí tabulky jsou N113-AAA8T-A, N213-AD4CK-A, N313-AD885-A, N413-AED43-A a otočka služby. Po každé dvojici map následuje další trasa, po páté ještě samostatná dvojice měření vstupů. Každá dvojice AB, BA, AB s novým procesem a izolovaným profilem. První start procesu zachycuje READY, měřený pohyb začíná po přípravě. Operační systém i cache ovladače byly po předchozích jízdách teplé. Není to start po restartu Windows. Čas a teplotu lze dohledat v souborech nvidia.csv.gz. Skryté vykreslování běželo na GPU notebooku, běžné služby Windows běžely dál.

## Tři páry pro každou trasu

Za každý běh počítám 1000 / průměr doby plných snímků v ms. U low počítám stejným způsobem nejpomalejší 1 % a 0,1 % po zaokrouhlení počtu snímků vzhůru. P95 a P99 jsou pořadové statistiky, první částečná delta je uložena zvlášť. Z běhů beru mediány, u Max nejpomalejší snímek ze všech tří a pro poslední tři sloupce součty počtů za všechny běhy. Časy jsou v ms. Podíly v procentech.

| Trasa | Build | FPS | 1% low | 0,1% low | P95 | P99 | Max | ≤8,33 % | ≤6,94 % | >16,67 | >33,33 | >100 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Nemocnice | I | 139.31 | 90.86 | 75.83 | 9.26 | 10.33 | 20.486 | 81.8 | 50.12 | 1 | 0 | 0 |
| Nemocnice | 04 | 138.67 | 90.36 | 76.51 | 9.25 | 10.31 | 17.361 | 81.25 | 47.89 | 1 | 0 | 0 |
| Kino | I | 150.23 | 102.61 | 83.23 | 7.69 | 9.09 | 14.705 | 98.0 | 66.33 | 0 | 0 | 0 |
| Kino | 04 | 149.2 | 101.69 | 80.14 | 7.76 | 9.08 | 14.859 | 98.05 | 64.08 | 0 | 0 | 0 |
| Třídírna | I | 153.9 | 104.17 | 87.58 | 7.7 | 8.94 | 13.343 | 97.98 | 76.12 | 0 | 0 | 0 |
| Třídírna | 04 | 154.28 | 104.03 | 86.03 | 7.68 | 8.97 | 14.589 | 98.06 | 76.54 | 0 | 0 | 0 |
| Kaple | I | 140.45 | 95.05 | 79.91 | 8.37 | 9.66 | 14.714 | 94.77 | 46.86 | 0 | 0 | 0 |
| Kaple | 04 | 140.24 | 96.61 | 73.9 | 8.36 | 9.47 | 15.981 | 94.85 | 47.18 | 0 | 0 | 0 |
| Služebna | I | 304.03 | 238.79 | 228.28 | 4.02 | 4.12 | 5.292 | 100.0 | 100.0 | 0 | 0 | 0 |
| Služebna | 04 | 310.21 | 239.43 | 225.8 | 3.92 | 4.04 | 9.073 | 100.0 | 100.0 | 0 | 0 | 0 |

## Rozdíl B oproti A v procentech

| Trasa | FPS mediánů | 1% mediánů | FPS párově | 1% párově |
| --- | --- | --- | --- | --- |
| Nemocnice | -0.46 | -0.55 | -0.74 | 0.23 |
| Kino | -0.69 | -0.9 | -0.69 | -0.9 |
| Třídírna | 0.25 | -0.13 | -0.24 | 0.09 |
| Kaple | -0.15 | 1.64 | -0.68 | -0.09 |
| Služebna | 2.03 | 0.27 | 1.93 | 1.42 |

Párově je medián tří procentních změn B/A. Sloupce mediánů porovnávají samostatné mediány obou verzí.

## Co je vidět při chůzi

V terénu na žádné trase nevyšlo současně P99 pod 8,33 ms a 1% low alespoň 120 FPS. Medián párové změny 1% low je u nemocnice +0,23 %, kina −0,90 %, třídírny +0,09 % a kaple −0,09 %. Ve služebně je to +1,42 %. Tři páry nezakládají jistotu, že jsou tak malé rozdíly trvalé. Na žádné trase neklesl párový medián FPS ani 1% low o více než 5 %.

V nemocnici vycházelo po třech jízdách P99 v chodbě A na 11,10 až 11,18 ms, na sesterně 10,72 až 11,12 ms a v recepci 9,92 až 10,10 ms. V okně po blesku se pohybovalo od 8,98 do 9,17 ms. Nejhorší samostatný snímek (17,361 ms) připadl na vstup pro interakci v místnosti Medical records v třetí jízdě, tick 1588. U téže kategorie vstupu bylo v prvních dvou jízdách maximum 16,539 a 15,048 ms. Ve 04 nad 16,67 ms vystoupil jeden z 63 214 měřených snímků všech pěti tras. Číslo nezahrnuje samostatné [měření fotografování a dalších úkonů](odezva04.md). Značka interakce sama o sobě neurčuje příčinu.

U držení nástrojů je zásadní [jiné měření](odbery.md). I při přesně stejném kroku v simulaci bylo v 03 možné pozorovat skok ruky. V 04 se největší posun při odběru krve v dané zkoušce zmenšil zhruba o 89 %. Získaná plynulost pohybu je změna animace.

## Zdroje a vykreslování

Časy kořenového viewportu v ms, paměť v MiB, teplota ve °C. Render CPU je práce vykreslování, čas skriptů a fyziky má vlastní sloupce v datech. GPU měří viewport se zpožděním. Ready zachycuje měřicí bod ovladače, ne čas do prvního kliknutí.

| Trasa | Build | CPU | GPU | Ruka | RAM | VRAM | Draw | Obj. | Troj. | T ↑ | Ready | m |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Nemocnice | I | 1.11 | 6.08 | 0.2 | 2623.0 | 2168.19 | 739.0 | 1378.0 | 983132.0 | 87.21 | 8980 | 65.96 |
| Nemocnice | 04 | 1.09 | 6.15 | 0.2 | 2946.4 | 2194.14 | 725.0 | 1394.0 | 1011538.0 | 87.29 | 10660 | 65.96 |
| Kino | I | 1.09 | 6.09 | 0.2 | 2492.9 | 1514.94 | 715.0 | 1353.0 | 1086971.0 | 87.32 | 11280 | 34.57 |
| Kino | 04 | 1.13 | 6.1 | 0.2 | 2806.7 | 1550.14 | 779.0 | 1394.0 | 1507049.0 | 87.38 | 12625 | 34.57 |
| Třídírna | I | 0.99 | 5.72 | 0.2 | 2550.4 | 1533.01 | 617.5 | 1296.0 | 766017.0 | 87.01 | 10432 | 35.68 |
| Třídírna | 04 | 1.0 | 5.71 | 0.2 | 2903.9 | 1554.66 | 614.0 | 1278.0 | 784973.0 | 87.07 | 11840 | 35.68 |
| Kaple | I | 1.07 | 6.5 | 0.2 | 2550.6 | 1481.61 | 738.0 | 1311.0 | 826989.0 | 87.18 | 11918 | 38.03 |
| Kaple | 04 | 1.12 | 6.52 | 0.2 | 2835.3 | 1511.57 | 774.0 | 1339.0 | 920684.0 | 87.5 | 12988 | 38.03 |
| Služebna | I | 0.72 | 3.0 | 0.0 | 1166.4 | 730.03 | 879.0 | 1319.0 | 368018.0 | 85.23 | 4352 | 0.0 |
| Služebna | 04 | 0.45 | 2.96 | 0.0 | 1220.0 | 750.31 | 419.0 | 765.0 | 196710.0 | 85.57 | 4911 | 0.0 |

## Snímky nad 33,33 ms

Žádný ve 30 jízdách.

Ve zkušební sadě Ledger 01 v předchozí fázi padl jeden snímek na 460,206 ms u recepce při návratu od kartotéky, 38,29 m, tick 2005. Pipeline držela 515, GPU 5,516 ms, render CPU 1,008 ms. Samotná tato čísla nevysvětlují čekání. Historické špičky 126,91 ms a 111,56 ms rovněž zůstávají bez prokázané příčiny. Oddělené [předběžné měření](data/preliminary/metrics.json) používá PCK Ledger 01, SHA-256 2c33fd6198c3eadb2a5775db8674229fcc0adbc380e9da4ebcd681f1356081f9.

## Jednotlivé běhy

| Série | s | 1% | FPS | P99 | Max | °C max | Term. vzorky | RAM | VRAM |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| before0-0 | 52.023 | 90.157 | 138.766 | 10.373 | 13.382 | 83.88 | 0.0 | 2621.8 | 2168.192 |
| before1-0 | 52.025 | 90.86 | 139.305 | 10.326 | 14.504 | 87.41 | 0.0 | 2623.0 | 2166.578 |
| before2-0 | 52.022 | 91.062 | 140.255 | 10.243 | 20.486 | 87.21 | 0.0 | 2639.3 | 2168.192 |
| after0-0 | 52.024 | 90.36 | 138.671 | 10.314 | 16.539 | 86.95 | 0.0 | 2946.4 | 2194.136 |
| after1-0 | 52.018 | 91.134 | 138.281 | 10.324 | 15.048 | 87.29 | 0.0 | 2958.2 | 2194.148 |
| after2-0 | 52.026 | 90.263 | 139.132 | 10.28 | 17.361 | 87.38 | 0.0 | 2943.5 | 2192.489 |
| before0-1 | 23.022 | 99.47 | 148.328 | 9.165 | 14.705 | 86.86 | 0.0 | 2492.9 | 1513.543 |
| before1-1 | 23.014 | 102.613 | 150.768 | 9.0 | 14.019 | 87.32 | 0.0 | 2492.3 | 1514.945 |
| before2-1 | 23.017 | 104.11 | 150.234 | 9.085 | 14.093 | 87.38 | 0.0 | 2519.4 | 1514.951 |
| after0-1 | 23.024 | 99.841 | 147.493 | 9.173 | 13.827 | 86.75 | 0.0 | 2808.5 | 1550.136 |
| after1-1 | 23.019 | 101.687 | 149.729 | 9.013 | 14.172 | 87.64 | 0.0 | 2791.4 | 1550.142 |
| after2-1 | 23.023 | 101.764 | 149.198 | 9.08 | 14.859 | 87.38 | 0.0 | 2806.7 | 1548.734 |
| before0-2 | 23.018 | 105.554 | 153.024 | 8.856 | 11.876 | 86.98 | 0.0 | 2566.6 | 1533.005 |
| before1-2 | 23.021 | 104.17 | 154.646 | 8.957 | 13.343 | 87.09 | 0.0 | 2544.2 | 1533.005 |
| before2-2 | 23.024 | 103.937 | 153.901 | 8.936 | 12.958 | 87.01 | 0.0 | 2550.4 | 1533.005 |
| after0-2 | 23.019 | 101.329 | 152.592 | 9.074 | 13.505 | 86.89 | 0.0 | 2883.8 | 1554.661 |
| after1-2 | 23.014 | 104.35 | 154.278 | 8.968 | 14.589 | 87.07 | 0.0 | 2904.6 | 1554.661 |
| after2-2 | 23.021 | 104.034 | 154.756 | 8.788 | 13.653 | 87.29 | 0.0 | 2903.9 | 1554.661 |
| before0-3 | 23.02 | 95.047 | 138.6 | 9.71 | 14.714 | 87.18 | 0.0 | 2566.0 | 1481.609 |
| before1-3 | 23.019 | 94.513 | 141.202 | 9.663 | 13.872 | 87.18 | 0.0 | 2550.6 | 1481.609 |
| before2-3 | 23.015 | 98.05 | 140.447 | 9.52 | 12.214 | 87.52 | 0.0 | 2550.3 | 1481.609 |
| after0-3 | 23.024 | 93.054 | 137.322 | 9.851 | 14.878 | 87.5 | 0.0 | 2872.5 | 1511.566 |
| after1-3 | 23.021 | 96.607 | 140.237 | 9.474 | 15.981 | 87.15 | 0.0 | 2835.3 | 1511.566 |
| after2-3 | 23.015 | 97.958 | 140.367 | 9.46 | 14.506 | 87.61 | 0.0 | 2814.9 | 1511.566 |
| before0-4 | 12.004 | 228.688 | 298.528 | 4.279 | 5.292 | 84.74 | 0.0 | 1177.8 | 730.028 |
| before1-4 | 12.001 | 238.879 | 304.028 | 4.117 | 4.43 | 85.23 | 0.0 | 1166.4 | 730.028 |
| before2-4 | 12.002 | 238.793 | 304.492 | 4.122 | 4.397 | 85.71 | 0.0 | 1163.3 | 730.028 |
| after0-4 | 12.002 | 239.428 | 303.995 | 4.103 | 4.654 | 84.54 | 0.0 | 1221.8 | 750.309 |
| after1-4 | 12.003 | 238.822 | 310.207 | 3.991 | 9.073 | 85.71 | 0.0 | 1220.0 | 750.309 |
| after2-4 | 12.001 | 242.192 | 310.364 | 4.041 | 4.652 | 85.57 | 0.0 | 1213.4 | 750.309 |

## Jak zkontrolovat čísla

[Souhrn](data/final/metrics.json) obsahuje rozpad po místnostech, blesku, následném intervalu, akcích a odezvy kliknutí. [Události a sousední snímky](data/final/tails.json) zachycují změnu vstupu, místnosti, terminálu, nástroje, přírůstek počítadla pipeline a jednotlivé snímky delší než 16,67 ms. První označený snímek nemusí být první rozsvícený pixel panelu. Interval akce končí změnou značky v ovladači. Z fyzického displeje ani z videa zde žádnou latenci neodvozuji.

Každý běh má v data/final/frames tři tabulky GZip (samples, rss, nvidia). Časová razítka snímků jsou v µs, délky v ms. Použij Python 3.12 a spusť z kořene zdrojů `python tools/latency/field_018/tails.py docs/atlas-0.18/data/final` nad rozbalenou kopií. Původní výpočet v tools/latency/field_017/report.py potřebuje jednotlivé složky se soubory run.log a done. Rozhodná jsou plná data po odečtení jediné neúplné počáteční delty.

## Viditelnost

Stejný výchozí pohled při zavřených dveřích bez ořezu a s ořezem ukazuje 734 → 106 objektů v nemocnici, 610 → 204 v kině, 555 → 155 v třídírně a 639 → 163 v kapli. Viz Ořez pro oba stavy, otočení a návrat. Jde o počty objektů. Při změně pohledu či stínového průchodu nelze výsledek mechanicky převést na procenta FPS. Zachován plný profil osvětlení, masky zakrytí, samostatné dveře a hledání stop. Vylepšené statické povrchy přenášejí kontakt jako atribut sloučené geometrie.
