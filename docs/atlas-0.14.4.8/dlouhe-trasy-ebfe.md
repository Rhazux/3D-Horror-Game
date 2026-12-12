# Archiv kandidáta před opravou velikosti panelu

Čísla na této stránce patří k datovému balíčku ebfe2cd1, zdrojům 56c0b5b a opravě obnovení kamery. V době těchto měření se po jednotlivých snímcích ověřovala aktivní hráčská kamera. Rozměr panelu, který skládá ruce do výsledné obrazovky, se tehdy neměřil. Následující oprava 9b56e92 výslovně nastavila rozměry obou panelů. [Měření vydaného balíčku s kontrolou kompozice](dlouhe-trasy.md)

U obsahu ebfe2cd1 mělo ve zvláštním opakování všech 12021 snímků se zapnutou rukou a všech 1764 snímků s otevřeným zařízením panel o nulovém rozměru. Jeho dřívější výsledky proto nejsou měřením kompletního vydaného obrazu s rukama. [Výstup kontroly](data/live/layout-prior-15b.json)

## Dlouhé trasy na notebooku

[Interaktivní graf snímků na každé trase](cas-snimku-ebfe.html) · [CPU, paměť a čtení disku](data/live/host-summary-ebfe.json) · [Nejpomalejší skutečné snímky v každém běhu](data/live/slow-frames-ebfe.json)


Finální zdroje pro tento export jsou na revizi [56c0b5b1647fb85c13ed15b44c5abc1ae44e6be0](https://github.com/Rhazux/3D-Horror-Game/commit/56c0b5b1647fb85c13ed15b44c5abc1ae44e6be0).

Každý průchod zaznamenává 130 sekund fyziky po 30 sekundách skutečného vykreslování od příchodu do mapy. Případy zahrnují chůzi, otočky, dveře, důkazy i čas čtení v deníku. Pohyb probíhá přes herní kolize. Testovací navigátor zná polohu cílů. I při stejném kódu a fyzice vedou drobné rozdíly v zaměření a časování ke změnám konkrétních sebraných předmětů. Sloupce s FPS níže zahrnují i všechny drahé snímky plánovače. Počet a dopad těchto snímků uvádí druhá tabulka.


**První běh .6 A měl jiné podmínky.** Během načítání používala integrovaný Radeon další relace. Při prvním měřeném úseku se ještě krátce objevila aktivita jiné hry na Radeonu. Tato relace zůstala v části prvního bloku v paměti. Systém zároveň četl data při probíhající úloze na pozadí. První výsledek .6 ukazuje surovou historii a není podkladem pro výpočet změny mezi verzemi. Pro porovnání .6 za uvolněných podmínek slouží běhy B a C.

V opraveném PCK jsme navíc kontrolovali aktivní kameru v každém vykresleném snímku. Všech šest jízd včetně starší šablony prošlo s nulovým počtem záměn. [Ověření kamery na obou PCK](data/restored-camera.json) · [Zachovaná měření předchozího kandidáta](dlouhe-trasy-80fd.md)

| Verze | Mapa | Průměr FPS | 1% low | 0,1% low | P95 ms | P99 ms | Maximum ms | Do 8,33 ms | Do 6,94 ms |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| .6 A | Nemocnice | 46.2 | 7.2 | 1.3 | 31.37 | 45.10 | 1494.7 | 0.0 % | 0.0 % |
| .7 A | Nemocnice | 97.5 | 30.0 | 9.0 | 13.40 | 19.94 | 430.5 | 23.1 % | 2.5 % |
| 0.15 A | Nemocnice | 106.5 | 59.5 | 22.4 | 11.92 | 13.07 | 132.2 | 29.8 % | 2.0 % |
| 0.15 | Kino | 105.8 | 30.8 | 5.0 | 11.22 | 12.72 | 1514.6 | 22.2 % | 3.8 % |
| 0.15 | Třídírna | 116.0 | 50.2 | 12.4 | 10.50 | 11.97 | 141.4 | 45.2 % | 6.0 % |
| 0.15 | Kaple | 102.7 | 51.6 | 15.0 | 11.52 | 13.07 | 147.7 | 12.1 % | 1.1 % |
| 0.15 B | Nemocnice | 104.8 | 57.9 | 21.1 | 12.09 | 13.22 | 144.1 | 27.5 % | 1.8 % |
| .7 B | Nemocnice | 99.2 | 42.1 | 9.6 | 12.81 | 13.99 | 431.6 | 21.3 % | 2.0 % |
| .6 B | Nemocnice | 101.0 | 49.3 | 14.8 | 12.91 | 13.96 | 233.6 | 23.8 % | 1.4 % |
| 0.15 starší šablona | Nemocnice | 101.0 | 55.2 | 21.3 | 12.85 | 14.01 | 143.0 | 25.4 % | 1.4 % |
| .6 C | Nemocnice | 98.8 | 41.1 | 9.2 | 12.93 | 14.09 | 472.5 | 20.7 % | 1.7 % |

| Verze | Mapa | Odečtené snímky plánovače | Průměr bez plánovače | 1% low bez plánovače | Průměr v terénu | 1% low v terénu | GPU ms | CPU renderer ms | Načtení s | Trasa m |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| .6 A | Nemocnice | 16 | 47.4 | 11.4 | 44.3 | 11.9 | 7.67 | 8.70 | 65.0 | 187.2 |
| .7 A | Nemocnice | 16 | 98.2 | 37.0 | 96.7 | 36.3 | 9.34 | 1.41 | 13.8 | 191.1 |
| 0.15 A | Nemocnice | 8 | 106.8 | 69.7 | 105.9 | 72.1 | 8.45 | 1.27 | 10.5 | 184.7 |
| 0.15 | Kino | 16 | 108.0 | 71.5 | 105.8 | 75.1 | 8.56 | 1.12 | 11.4 | 191.1 |
| 0.15 | Třídírna | 13 | 117.0 | 73.8 | 115.2 | 76.5 | 7.71 | 1.12 | 10.4 | 197.5 |
| 0.15 | Kaple | 9 | 103.2 | 68.6 | 101.5 | 73.2 | 8.97 | 1.14 | 12.4 | 162.8 |
| 0.15 B | Nemocnice | 9 | 105.1 | 68.7 | 104.0 | 71.0 | 8.75 | 1.26 | 10.9 | 181.3 |
| .7 B | Nemocnice | 13 | 99.9 | 58.8 | 98.4 | 59.4 | 9.32 | 1.30 | 10.6 | 190.5 |
| .6 B | Nemocnice | 9 | 101.4 | 58.9 | 99.9 | 59.6 | 8.85 | 1.28 | 10.3 | 192.8 |
| 0.15 starší šablona | Nemocnice | 8 | 101.3 | 65.4 | 100.6 | 67.2 | 8.89 | 1.26 | 10.7 | 180.8 |
| .6 C | Nemocnice | 14 | 99.5 | 57.8 | 98.1 | 58.3 | 9.31 | 1.29 | 10.2 | 191.1 |

| Verze | Mapa | GPU takt MHz / W | Rozsah teplot °C | GPU vytížení | Pracovní RAM MiB | VRAM procesu MiB | Draw calls | Trojúhelníky/snímek | Souběžná hra na stejném enginu GPU, medián |
|---|---|---|---|---:|---:|---:|---:|---:|---:|
| .6 A | Nemocnice | 2445 / 49.2 | 68–76 | 40 % | 2324 | 1973 | 638 | 1059646 | 0.0 % |
| .7 A | Nemocnice | 1905 / 54.9 | 73–79 | 99 % | 2389 | 1973 | 587 | 903287 | 0.0 % |
| 0.15 A | Nemocnice | 1905 / 54.9 | 74–79 | 99 % | 2322 | 1964 | 621 | 902988 | 0.0 % |
| 0.15 | Kino | 1860 / 55.0 | 72–79 | 99 % | 2249 | 1315 | 434 | 1720987 | 0.0 % |
| 0.15 | Třídírna | 1875 / 54.9 | 76–80 | 99 % | 2241 | 1302 | 422 | 1069533 | 0.0 % |
| 0.15 | Kaple | 1845 / 54.9 | 75–80 | 99 % | 2242 | 1280 | 438 | 1297897 | 0.0 % |
| 0.15 B | Nemocnice | 1875 / 55.0 | 78–80 | 99 % | 2291 | 1955 | 620 | 908897 | 0.0 % |
| .7 B | Nemocnice | 1890 / 54.9 | 76–81 | 99 % | 2378 | 1975 | 593 | 912590 | 0.0 % |
| .6 B | Nemocnice | 1875 / 55.0 | 76–81 | 99 % | 2379 | 1976 | 645 | 1083540 | 0.0 % |
| 0.15 starší šablona | Nemocnice | 1890 / 54.9 | 77–80 | 99 % | 2313 | 1955 | 621 | 905275 | 0.0 % |
| .6 C | Nemocnice | 1875 / 55.0 | 75–81 | 99 % | 2303 | 1975 | 645 | 1072750 | 0.0 % |

Profil s polem BEGIN_UNIX vymezuje měřenou jízdu. Mediány GPU teplot, taktů a spotřeby pocházejí z NVML po půl sekundě. GPU limit či podíl jiné aplikace je měřen zvlášť dle fyzického adaptéru, ostatní telemetrie zahrnuje i skutečná provozní omezení notebooku. Herní RAM je maximum pracovního setu procesu. VRAM v tabulce odpovídá mediánu alokací hlášených enginem během pobytu v terénu. Před každým během se zakládá nový profil a nepoužívají se hráčské uložené pozice. Ovladač zařízení může využít vlastní cache mezi procesy.

Finální data hry mají SHA-256 `ebfe2cd11113efb56053b1e35101bd9cef67c72651350b75e8d709f42de0c1a6`. [Úplná data včetně nejpomalejších snímků, hardwarové telemetrie a časů herních akcí](data/live/summary-ebfe.json) · [Návod pro přepočet snímků](../../tools/latency/frame_stability/README.md)

## Otočky a cesta k pultu po blesku

Toto samostatné měření přesně přehrává původní záznam ovládání z 0.14.4.7. Hra zpracovává 144 fyzikálních vstupů za sekundu podle původní metodiky. Nejprve se 30 sekund vykresluje zahřátá nemocnice, potom pustíme přesnou posloupnost chůze a otoček bez navigačního plánovače. Začátek záznamu, příjezd k pultu i okamžik blesku jsou stejné ve všech třech exportech. Čtyři vybrané intervaly odpovídají původnímu měření 75,0 a 67,85 FPS v 1% low. Na archivovaných frame časech jsme stejným výpočtem samostatně reprodukovali všechny čtyři dřívější hodnoty obou verzí.

| Místo | .6 · průměr / 1% low | .7 · průměr / 1% low | 0.15 · průměr / 1% low |
|---|---:|---:|---:|
| Dvě rychlé otočky | 99.0 / 80.2 | 97.2 / 78.9 | 100.9 / 76.9 |
| Blesk od 1,94 do 3,11 s | 91.8 / 65.9 | 92.0 / 66.9 | 93.8 / 68.6 |
| Chůze k pultu od 3,11 do 6,11 s | 95.0 / 68.5 | 93.8 / 69.1 | 96.7 / 72.1 |
| U pultu od 6,11 do 10,28 s | 93.0 / 80.1 | 91.7 / 75.3 | 97.4 / 82.0 |

[Časy podle fáze a původní vstupy](data/reception-replay-ebfe.json) · [Původní publikované výsledky](../atlas-0.14.4.7/data/sustained.json)

## Napájení a teplotní omezení

Po celou každou finální terénní jízdu Windows hlásil napájení ze sítě. Počet vzorků jednotlivých stavů limitu hlásí přímo ovladač NVIDIA zhruba jednou za sekundu. Hodnoty nezaručují pozorování každé krátké změny mezi vzorky. CPU je vytížení celého procesoru na systému, dostupná RAM je medián volné paměti systému.

| Mapa | Vzorky | Softwarový limit příkonu | Softwarové teplotní omezení | Hardwarové teplotní omezení | Dostupná RAM | Vytížení CPU |
|---|---:|---:|---:|---:|---:|---:|
| Nemocnice A | 129 | 127 | 1 | 0 | 4150 MiB | 11.9 % |
| Kino | 131 | 129 | 2 | 0 | 4155 MiB | 11.3 % |
| Třídírna | 128 | 124 | 2 | 0 | 4026 MiB | 12.5 % |
| Kaple | 129 | 129 | 0 | 0 | 4030 MiB | 10.5 % |
| Nemocnice, kontrolní šablona | 129 | 128 | 1 | 0 | 3933 MiB | 11.2 % |
| Nemocnice B | 129 | 128 | 1 | 0 | 4042 MiB | 10.6 % |

[Stavy limitů ve všech jízdách](data/live/power-ebfe.json) · [Detail CPU, RAM a čtení disku](data/live/host-summary-ebfe.json)
