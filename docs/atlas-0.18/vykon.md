# Kolik snímků se vejde do rozpočtu

0.18-dev Ledger 02 • Windows x64 • 14. 12. 2026

A = 0.17-dev I. B = 0.18-dev Ledger 02. Notebook v síti, Windows 11 Home 26300, Ryzen 9 7845HX, RAM 15,21 GiB dostupné systému, RTX 4060 Laptop 8 188 MiB, ovladač 621.47. Godot 4.7.2, vlastní Windows Forward+, Vulkan 1.4.357. High v nativních 1920 × 1080, poměr 1,00, vypnutá automatická regulace, VSync i limit snímků, FOV 75°, MSAA ×2, mlha, SSR a SDFGI. Přesná šablona i B v [manifestu](data/windows02.json). PCK A má SHA-256 `3b02e5e61b2afdf3b856330f7efdecb7c79eb7592eb224130ed6174126a44525`.

Trasy v pořadí tabulky jsou N113-AAA8T-A, N213-AD4CK-A, N313-AD885-A, N413-AED43-A a otočka služby. Po každé dvojici map následuje další trasa, po páté ještě samostatná dvojice měření vstupů. Každá dvojice AB, BA, AB s novým procesem a izolovaným profilem. První start procesu zachycuje READY, měřený pohyb začíná po přípravě. Operační systém i cache ovladače byly po předchozích jízdách teplé. Není to start po restartu Windows. Čas a teplotu lze dohledat v souborech nvidia.csv.gz. Skryté vykreslování běželo na GPU notebooku, běžné služby Windows běžely dál.

## Tři páry pro každou trasu

Za každý běh počítám 1000 / průměr doby plných snímků v ms. U low počítám stejným způsobem nejpomalejší 1 % a 0,1 % po zaokrouhlení počtu snímků vzhůru. P95 a P99 jsou pořadové statistiky, první částečná delta je uložena zvlášť. Z běhů beru mediány, u Max nejpomalejší snímek ze všech tří a pro poslední tři sloupce součty počtů za všechny běhy. Časy jsou v ms. Podíly v procentech.

| Trasa | Build | FPS | 1% low | 0,1% low | P95 | P99 | Max | ≤8,33 % | ≤6,94 % | >16,67 | >33,33 | >100 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Nemocnice | I | 140.14 | 90.76 | 79.99 | 9.25 | 10.32 | 16.368 | 81.69 | 51.03 | 0 | 0 | 0 |
| Nemocnice | 02 | 140.01 | 91.48 | 73.1 | 9.18 | 10.21 | 17.326 | 82.08 | 50.64 | 1 | 0 | 0 |
| Kino | I | 151.29 | 103.1 | 81.42 | 7.65 | 8.95 | 14.727 | 98.19 | 69.26 | 0 | 0 | 0 |
| Kino | 02 | 149.76 | 100.44 | 76.53 | 7.72 | 9.02 | 16.601 | 97.94 | 65.12 | 0 | 0 | 0 |
| Třídírna | I | 155.88 | 104.57 | 81.12 | 7.6 | 8.76 | 15.654 | 98.22 | 78.91 | 0 | 0 | 0 |
| Třídírna | 02 | 155.15 | 101.1 | 84.47 | 7.66 | 9.04 | 13.938 | 98.18 | 78.25 | 0 | 0 | 0 |
| Kaple | I | 142.47 | 96.42 | 76.1 | 8.3 | 9.49 | 16.724 | 95.06 | 51.16 | 1 | 0 | 0 |
| Kaple | 02 | 141.02 | 94.84 | 70.85 | 8.3 | 9.52 | 18.475 | 95.16 | 48.86 | 2 | 0 | 0 |
| Služebna | I | 296.44 | 223.51 | 169.59 | 4.06 | 4.22 | 10.023 | 100.0 | 99.97 | 0 | 0 | 0 |
| Služebna | 02 | 304.81 | 239.17 | 220.03 | 3.96 | 4.09 | 5.306 | 100.0 | 100.0 | 0 | 0 | 0 |

## Rozdíl B oproti A v procentech

| Trasa | FPS mediánů | 1% mediánů | FPS párově | 1% párově |
| --- | --- | --- | --- | --- |
| Nemocnice | -0.09 | 0.79 | -1.0 | -1.88 |
| Kino | -1.01 | -2.58 | -1.17 | -1.71 |
| Třídírna | -0.47 | -3.32 | -0.47 | -2.06 |
| Kaple | -1.02 | -1.64 | -0.26 | -2.46 |
| Služebna | 2.82 | 7.01 | 2.81 | 10.07 |

Párově je medián tří procentních změn B/A. Sloupce mediánů porovnávají samostatné mediány obou verzí.

## Zdroje a vykreslování

Časy kořenového viewportu v ms, paměť v MiB, teplota ve °C. Render CPU je práce vykreslování, čas skriptů a fyziky má vlastní sloupce v datech. GPU měří viewport se zpožděním. Ready zachycuje měřicí bod ovladače, ne čas do prvního kliknutí.

| Trasa | Build | CPU | GPU | Ruka | RAM | VRAM | Draw | Obj. | Troj. | T ↑ | Ready | m |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Nemocnice | I | 1.1 | 6.04 | 0.2 | 2620.1 | 2168.2 | 766.0 | 1383.0 | 983132.0 | 87.24 | 9178 | 65.96 |
| Nemocnice | 02 | 1.15 | 6.04 | 0.2 | 2935.7 | 2177.88 | 744.0 | 1382.0 | 1011538.0 | 87.18 | 11130 | 65.96 |
| Kino | I | 1.12 | 5.99 | 0.2 | 2538.6 | 1513.54 | 716.0 | 1323.0 | 1086971.0 | 87.07 | 11206 | 34.57 |
| Kino | 02 | 1.15 | 6.08 | 0.2 | 2801.6 | 1531.64 | 779.0 | 1394.0 | 1508541.0 | 86.86 | 12685 | 34.57 |
| Třídírna | I | 1.07 | 5.66 | 0.2 | 2550.8 | 1533.01 | 615.0 | 1296.0 | 765867.0 | 86.89 | 10464 | 35.68 |
| Třídírna | 02 | 1.07 | 5.68 | 0.2 | 2908.2 | 1538.41 | 616.0 | 1279.0 | 785425.0 | 86.92 | 11969 | 35.68 |
| Kaple | I | 1.19 | 6.37 | 0.2 | 2547.2 | 1481.61 | 737.0 | 1310.0 | 826802.0 | 86.86 | 12620 | 38.03 |
| Kaple | 02 | 1.14 | 6.46 | 0.2 | 2853.9 | 1492.69 | 770.0 | 1340.0 | 920684.0 | 86.92 | 13333 | 38.03 |
| Služebna | I | 0.72 | 3.01 | 0.0 | 1197.2 | 730.03 | 879.0 | 1319.0 | 368024.0 | 83.82 | 4427 | 0.0 |
| Služebna | 02 | 0.43 | 2.93 | 0.0 | 1204.7 | 724.63 | 418.0 | 765.0 | 178668.0 | 84.31 | 4571 | 0.0 |

## Snímky nad 33,33 ms

Žádný ve 30 jízdách.

Ve zkušební sadě Ledger 01 v předchozí fázi padl jeden snímek na 460,206 ms u recepce při návratu od kartotéky, 38,29 m, tick 2005. Pipeline držela 515, GPU 5,516 ms, render CPU 1,008 ms. Samotná tato čísla nevysvětlují čekání. Historické špičky 126,91 ms a 111,56 ms rovněž zůstávají bez prokázané příčiny. Oddělené [předběžné měření](data/preliminary/metrics.json) používá PCK Ledger 01, SHA-256 2c33fd6198c3eadb2a5775db8674229fcc0adbc380e9da4ebcd681f1356081f9.

## Jednotlivé běhy

| Série | s | 1% | FPS | P99 | Max | °C max | Term. vzorky | RAM | VRAM |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| before0-0 | 52.024 | 90.631 | 139.226 | 10.36 | 14.381 | 81.7 | 0.0 | 2609.9 | 2166.328 |
| before1-0 | 52.021 | 90.757 | 140.141 | 10.318 | 16.368 | 87.24 | 0.0 | 2626.3 | 2168.203 |
| before2-0 | 52.02 | 93.335 | 142.182 | 10.134 | 13.915 | 87.27 | 0.0 | 2620.1 | 2168.203 |
| after0-0 | 52.025 | 88.924 | 137.838 | 10.408 | 16.471 | 85.14 | 0.0 | 2935.7 | 2177.895 |
| after1-0 | 52.024 | 92.339 | 141.421 | 10.056 | 16.605 | 87.35 | 0.0 | 2937.0 | 2177.884 |
| after2-0 | 52.022 | 91.482 | 140.006 | 10.215 | 17.326 | 87.18 | 0.0 | 2927.5 | 2177.884 |
| before0-1 | 23.02 | 100.199 | 147.903 | 9.114 | 13.939 | 84.54 | 0.0 | 2545.0 | 1513.537 |
| before1-1 | 23.022 | 103.099 | 151.543 | 8.951 | 14.727 | 87.09 | 0.0 | 2538.6 | 1513.537 |
| before2-1 | 23.021 | 104.209 | 151.294 | 8.812 | 12.889 | 87.07 | 0.0 | 2494.2 | 1514.945 |
| after0-1 | 23.023 | 100.222 | 146.031 | 9.09 | 16.601 | 84.43 | 0.0 | 2802.8 | 1531.639 |
| after1-1 | 23.022 | 101.341 | 149.764 | 9.02 | 14.135 | 86.86 | 0.0 | 2801.6 | 1531.633 |
| after2-1 | 23.022 | 100.442 | 151.197 | 8.915 | 15.343 | 87.04 | 0.0 | 2795.4 | 1531.639 |
| before0-2 | 23.021 | 98.319 | 151.705 | 9.314 | 15.654 | 84.62 | 0.0 | 2562.1 | 1534.413 |
| before1-2 | 23.021 | 104.573 | 155.878 | 8.756 | 13.978 | 86.89 | 0.0 | 2534.6 | 1533.005 |
| before2-2 | 23.021 | 107.881 | 156.781 | 8.612 | 11.477 | 86.98 | 0.0 | 2550.8 | 1533.005 |
| after0-2 | 23.018 | 101.101 | 151.369 | 9.248 | 13.757 | 84.88 | 0.0 | 2908.2 | 1538.408 |
| after1-2 | 23.02 | 101.031 | 155.147 | 9.04 | 13.938 | 86.92 | 0.0 | 2900.9 | 1538.408 |
| after2-2 | 23.02 | 105.664 | 155.714 | 8.71 | 13.916 | 87.07 | 0.0 | 2911.1 | 1538.408 |
| before0-3 | 23.022 | 93.02 | 138.015 | 9.697 | 16.724 | 85.92 | 0.0 | 2546.2 | 1481.609 |
| before1-3 | 23.02 | 96.42 | 142.471 | 9.495 | 14.672 | 86.86 | 0.0 | 2566.2 | 1481.609 |
| before2-3 | 23.019 | 97.227 | 142.725 | 9.373 | 14.203 | 87.09 | 0.0 | 2547.2 | 1481.359 |
| after0-3 | 23.019 | 90.664 | 137.694 | 9.807 | 16.867 | 86.23 | 0.0 | 2859.8 | 1492.688 |
| after1-3 | 23.021 | 95.217 | 141.021 | 9.522 | 14.593 | 87.18 | 0.0 | 2851.3 | 1492.688 |
| after2-3 | 23.017 | 94.839 | 142.359 | 9.417 | 18.475 | 86.92 | 0.0 | 2853.9 | 1492.688 |
| before0-4 | 12.002 | 210.503 | 295.819 | 4.384 | 7.151 | 83.51 | 0.0 | 1197.2 | 730.028 |
| before1-4 | 12.003 | 223.506 | 302.13 | 4.219 | 10.023 | 83.82 | 0.0 | 1163.1 | 730.028 |
| before2-4 | 12.0 | 224.414 | 296.44 | 4.129 | 5.178 | 84.66 | 0.0 | 1199.5 | 730.028 |
| after0-4 | 12.002 | 231.696 | 304.808 | 4.217 | 4.855 | 83.28 | 0.0 | 1210.0 | 724.626 |
| after1-4 | 12.001 | 239.167 | 310.62 | 4.09 | 5.306 | 84.34 | 0.0 | 1198.7 | 724.626 |
| after2-4 | 12.002 | 247.513 | 304.406 | 3.979 | 4.421 | 84.31 | 0.0 | 1204.7 | 724.626 |

## Jak zkontrolovat čísla

[Souhrn](data/metrics.json) obsahuje rozpad po místnostech, blesku, následném intervalu, akcích a odezvy kliknutí. [Události a sousední snímky](data/tails.json) zachycují změnu vstupu, místnosti, terminálu, nástroje, přírůstek počítadla pipeline a jednotlivé snímky delší než 16,67 ms. První označený snímek nemusí být první rozsvícený pixel panelu. Interval akce končí změnou značky v ovladači. Z fyzického displeje ani z videa zde žádnou latenci neodvozuji.

Každý běh má v data/frames tři tabulky GZip (samples, rss, nvidia). Časová razítka snímků jsou v µs, délky v ms. Použij Python 3.12 a spusť z kořene zdrojů `python tools/latency/field_018/tails.py docs/atlas-0.18/data` nad rozbalenou kopií. Původní výpočet v tools/latency/field_017/report.py potřebuje jednotlivé složky se soubory run.log a done. Rozhodná jsou plná data po odečtení jediné neúplné počáteční delty.

## Viditelnost

Stejný výchozí pohled při zavřených dveřích bez ořezu a s ořezem ukazuje 734 → 106 objektů v nemocnici, 610 → 204 v kině, 555 → 155 v třídírně a 639 → 163 v kapli. Viz Ořez pro oba stavy, otočení a návrat. Jde o počty objektů. Při změně pohledu či stínového průchodu nelze výsledek mechanicky převést na procenta FPS. Zachován plný profil osvětlení, masky zakrytí, samostatné dveře a hledání stop. Vylepšené statické povrchy přenášejí kontakt jako atribut sloučené geometrie.

## Kde se ztrácí čas

V poslední dvojici sérií má nemocnice medián časů GPU kořenového viewportu 6,04 ms v obou sestaveních. Samotné vykreslování na CPU se změnilo z 1,10 na 1,15 ms. V nové verzi má nejhorší opakované P99 chodba A (11,16 ms), následuje stanoviště sester (10,79), recepce (10,01) a kartotéka (8,10). V kapli vyšel veřejný prostor lodi na 9,63 ms, západní vstup 8,83 a předsíň 8,47. Jsou to mediány lokálních P99 ve třech jízdách na B. Nejhorší jednotlivá událost proto není totéž co nejnáročnější místnost.

| Medián P99 v ms na B | Chůze | Interakce | Změna místnosti | Blesk | Dveře |
| --- | --- | --- | --- | --- | --- |
| Nemocnice | 9,86 | 9,72 | 9,75 | 10,03 | 9,06 |
| Kino | 9,20 | 7,71 | 7,84 | 7,99 | 8,49 |
| Třídírna | 9,26 | 7,12 | 7,58 | 9,85 | 8,27 |
| Kaple | 9,52 | 7,79 | 7,52 | 9,92 | 8,96 |

Prudké otočení v nemocnici má medián P99 8,50 ms, interval za bleskem 8,98 ms. Vzorky zahrnují krátké skupiny a mohou se překrývat. Nejbližší diagnostika je zachytit na chodbě a před prosklením samostatně stíny, odrazy a synchronizaci GPU. Vyšší počet detailů v kině zvedl medián odeslaných trojúhelníků z 1 086 971 na 1 508 541. Při další úpravě prověřit zejména plochy opakovaných sedadel při pohledu ze strany. Počty draw calls ve služebně se liší (879 a 418), ale úsporu nelze celou připsat materiálu. Viditelnost během otáčky se mění.

Ve 63 422 plných snímcích B jsou tři pomalejší než 16,67 ms.
- Kaple, první série, předsíň, tick 144 při chůzi. Čas 16,867 ms se potkal se změnou počítadla pipeline ze 469 na 471. Korelace je jediná, příčinu nedokazuje.
- Nemocnice, třetí série, kartotéka, tick 1588 během interakce. Čas 17,326 ms, měření GPU 5,729 ms, render CPU 1,429 ms, stabilních 649 pipeline.
- Kaple, třetí série, loď, tick 820 při interakci. Čas 18,475 ms, GPU 6,060 ms, render CPU 1,079 ms, stabilních 485 pipeline.

Žádná z těchto tří událostí nemá označení blesku. Ani jedna z 15 jízd B nezaznamenala aktivní HW thermal slowdown ve vzorku ovladače. Nejvyšší pozorovaná teplota B byla 87,35 °C. Zachycení přesného okamžiku čekání na disk či plánovač by vyžadovalo systémovou stopu. Žádný párový medián FPS ani 1% low neklesl o více než 5 %. Ve služebně se low zlepšilo. V budovách se cíl P99 do 8,33 ms a 1% low 120 nesplnil. Hlavní přínos této řady je v interakcích a viditelných detailech při podobném výkonu. Stabilních 120 FPS nelze slíbit.
