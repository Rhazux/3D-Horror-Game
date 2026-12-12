## Dlouhé trasy na notebooku

[Interaktivní graf snímků na každé trase](cas-snimku.html) · [CPU, paměť a čtení disku](data/live/host-summary.json) · [Nejpomalejší skutečné snímky v každém běhu](data/live/slow-frames-by-case.json)


Finální zdroje pro tento export jsou na revizi [613c789e2583efccfc81ee08ffc330d034d559cf](https://github.com/Rhazux/3D-Horror-Game/commit/613c789e2583efccfc81ee08ffc330d034d559cf).

Každý průchod zaznamenává 130 sekund fyziky po 30 sekundách skutečného vykreslování od příchodu do mapy. Případy zahrnují chůzi, otočky, dveře, důkazy i čas čtení v deníku. Pohyb probíhá přes herní kolize. Testovací navigátor zná polohu cílů. I při stejném kódu a fyzice vedou drobné rozdíly v zaměření a časování ke změnám konkrétních sebraných předmětů. Sloupce s FPS níže zahrnují i všechny drahé snímky plánovače. Počet a dopad těchto snímků uvádí druhá tabulka.


**První běh .6 A měl jiné podmínky.** Během načítání používala integrovaný Radeon další relace. Při prvním měřeném úseku se ještě krátce objevila aktivita jiné hry na Radeonu. Tato relace zůstala v části prvního bloku v paměti. Systém zároveň četl data při probíhající úloze na pozadí. První výsledek .6 ukazuje surovou historii a není podkladem pro výpočet změny mezi verzemi. Pro porovnání .6 za uvolněných podmínek slouží běhy B a C.

Při všech jízdách nad obsahem 12e9bf89 a diagnostickém přehrání obsahu ebfe2cd1 jsme navíc v každém snímku kontrolovali, zda je aktivní kamera hráče, zda je vyšetřovací pomůcka nebo terminál viditelný a jaké rozměry má jejich výstupní panel. Párová fotografie mimo načítání ověřuje i skutečný příspěvek do výsledného obrazu. Celý čas snímku zahrnuje i skládání rukou a přístroje. Sloupec GPU v terénu je čas hlavního viewportu, zatímco další MSAA viewport rukou má vlastní vykreslování. Samotný tento sloupec proto neposkytuje cenu kompletní ruky. [Kompozice nástrojů a terminálu](kompozice.html) · [Předchozí kandidát ebfe2cd1](dlouhe-trasy-ebfe.md) · [Předchozí kandidát 80fd7e35](dlouhe-trasy-80fd.md)

| Verze | Mapa | Průměr FPS | 1% low | 0,1% low | P95 ms | P99 ms | Maximum ms | Do 8,33 ms | Do 6,94 ms |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| .6 A | Nemocnice | 46.2 | 7.2 | 1.3 | 31.37 | 45.10 | 1494.7 | 0.0 % | 0.0 % |
| .7 A | Nemocnice | 97.5 | 30.0 | 9.0 | 13.40 | 19.94 | 430.5 | 23.1 % | 2.5 % |
| .7 B | Nemocnice | 99.2 | 42.1 | 9.6 | 12.81 | 13.99 | 431.6 | 21.3 % | 2.0 % |
| .6 B | Nemocnice | 101.0 | 49.3 | 14.8 | 12.91 | 13.96 | 233.6 | 23.8 % | 1.4 % |
| .6 C | Nemocnice | 98.8 | 41.1 | 9.2 | 12.93 | 14.09 | 472.5 | 20.7 % | 1.7 % |
| Předcházející obsah ebfe2cd1, nový renderer | Nemocnice | 106.9 | 59.0 | 22.4 | 11.90 | 13.10 | 129.0 | 31.3 % | 2.1 % |
| 0.15d · původní renderer A | Nemocnice | 101.8 | 56.2 | 22.1 | 12.76 | 13.86 | 129.6 | 26.9 % | 1.9 % |
| 0.15 A | Nemocnice | 105.4 | 58.0 | 21.5 | 12.01 | 13.25 | 137.4 | 29.0 % | 2.0 % |
| 0.15 | Kino | 104.8 | 29.5 | 4.7 | 11.30 | 12.76 | 1599.8 | 19.4 % | 2.5 % |
| 0.15 | Třídírna | 116.2 | 52.0 | 13.0 | 10.36 | 11.83 | 155.6 | 44.9 % | 4.4 % |
| 0.15 | Kaple | 101.7 | 50.6 | 14.2 | 11.47 | 12.97 | 173.8 | 9.1 % | 0.6 % |
| 0.15 B | Nemocnice | 106.6 | 57.4 | 19.5 | 11.81 | 12.92 | 161.0 | 32.2 % | 2.2 % |
| 0.15d · původní renderer B | Nemocnice | 102.2 | 53.2 | 18.0 | 12.59 | 13.60 | 172.4 | 27.8 % | 1.9 % |

| Verze | Mapa | Odečtené snímky plánovače | Průměr bez plánovače | 1% low bez plánovače | Průměr v terénu | 1% low v terénu | GPU ms | CPU renderer ms | Načtení s | Trasa m |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| .6 A | Nemocnice | 16 | 47.4 | 11.4 | 44.3 | 11.9 | 7.67 | 8.70 | 65.0 | 187.2 |
| .7 A | Nemocnice | 16 | 98.2 | 37.0 | 96.7 | 36.3 | 9.34 | 1.41 | 13.8 | 191.1 |
| .7 B | Nemocnice | 13 | 99.9 | 58.8 | 98.4 | 59.4 | 9.32 | 1.30 | 10.6 | 190.5 |
| .6 B | Nemocnice | 9 | 101.4 | 58.9 | 99.9 | 59.6 | 8.85 | 1.28 | 10.3 | 192.8 |
| .6 C | Nemocnice | 14 | 99.5 | 57.8 | 98.1 | 58.3 | 9.31 | 1.29 | 10.2 | 191.1 |
| Předcházející obsah ebfe2cd1, nový renderer | Nemocnice | 8 | 107.2 | 68.7 | 106.2 | 70.8 | 8.28 | 1.33 | 9.1 | 180.8 |
| 0.15d · původní renderer A | Nemocnice | 10 | 102.1 | 65.6 | 101.3 | 67.8 | 8.80 | 1.24 | 10.6 | 180.7 |
| 0.15 A | Nemocnice | 10 | 105.7 | 68.5 | 104.7 | 70.8 | 8.62 | 1.29 | 10.5 | 180.7 |
| 0.15 | Kino | 15 | 107.0 | 71.7 | 104.9 | 74.6 | 8.78 | 1.08 | 11.8 | 192.8 |
| 0.15 | Třídírna | 13 | 117.1 | 78.1 | 115.5 | 80.3 | 7.83 | 1.05 | 9.9 | 192.7 |
| 0.15 | Kaple | 6 | 102.2 | 69.2 | 101.0 | 73.8 | 9.17 | 1.09 | 11.0 | 171.9 |
| 0.15 B | Nemocnice | 10 | 107.0 | 70.1 | 106.0 | 72.1 | 8.68 | 1.18 | 10.2 | 180.7 |
| 0.15d · původní renderer B | Nemocnice | 10 | 102.6 | 65.4 | 101.9 | 67.3 | 8.94 | 1.19 | 10.8 | 180.7 |

| Verze | Mapa | GPU takt MHz / W | Rozsah teplot °C | GPU vytížení | Pracovní RAM MiB | VRAM procesu MiB | Draw calls | Trojúhelníky/snímek | Souběžná hra na stejném enginu GPU, medián |
|---|---|---|---|---:|---:|---:|---:|---:|---:|
| .6 A | Nemocnice | 2445 / 49.2 | 68–76 | 40 % | 2324 | 1973 | 638 | 1059646 | 0.0 % |
| .7 A | Nemocnice | 1905 / 54.9 | 73–79 | 99 % | 2389 | 1973 | 587 | 903287 | 0.0 % |
| .7 B | Nemocnice | 1890 / 54.9 | 76–81 | 99 % | 2378 | 1975 | 593 | 912590 | 0.0 % |
| .6 B | Nemocnice | 1875 / 55.0 | 76–81 | 99 % | 2379 | 1976 | 645 | 1083540 | 0.0 % |
| .6 C | Nemocnice | 1875 / 55.0 | 75–81 | 99 % | 2303 | 1975 | 645 | 1072750 | 0.0 % |
| Předcházející obsah ebfe2cd1, nový renderer | Nemocnice | 1905 / 54.9 | 71–77 | 99 % | 2333 | 1964 | 621 | 909005 | 0.0 % |
| 0.15d · původní renderer A | Nemocnice | 1905 / 54.9 | 74–79 | 99 % | 2283 | 1964 | 621 | 904061 | 0.0 % |
| 0.15 A | Nemocnice | 1890 / 55.0 | 76–80 | 99 % | 2318 | 1964 | 620 | 908697 | 0.0 % |
| 0.15 | Kino | 1815 / 54.9 | 74–80 | 99 % | 2246 | 1323 | 440 | 1739043 | 0.0 % |
| 0.15 | Třídírna | 1845 / 55.0 | 76–81 | 99 % | 2241 | 1312 | 437 | 1132303 | 0.0 % |
| 0.15 | Kaple | 1815 / 54.9 | 77–80 | 99 % | 2294 | 1281 | 433 | 1313639 | 0.0 % |
| 0.15 B | Nemocnice | 1860 / 55.0 | 75–81 | 99 % | 2325 | 1955 | 621 | 908227 | 0.0 % |
| 0.15d · původní renderer B | Nemocnice | 1860 / 54.9 | 76–81 | 99 % | 2323 | 1964 | 620 | 903405 | 0.0 % |

Profil s polem BEGIN_UNIX vymezuje měřenou jízdu. Mediány GPU teplot, taktů a spotřeby pocházejí z NVML po půl sekundě. GPU limit či podíl jiné aplikace je měřen zvlášť dle fyzického adaptéru, ostatní telemetrie zahrnuje i skutečná provozní omezení notebooku. Herní RAM je maximum pracovního setu procesu. VRAM v tabulce odpovídá mediánu alokací hlášených enginem během pobytu v terénu. Před každým během se zakládá nový profil a nepoužívají se hráčské uložené pozice. Ovladač zařízení může využít vlastní cache mezi procesy.

Finální data hry mají SHA-256 `12e9bf8931c7b093ce5d56096279a41e6a5db287827702e78a4ac729573c9d33`. [Úplná data včetně nejpomalejších snímků, hardwarové telemetrie a časů herních akcí](data/live/summary.json) · [Návod pro přepočet snímků](../../tools/latency/frame_stability/README.md)

## Otočky a cesta k pultu po blesku

Toto samostatné měření přesně přehrává původní záznam ovládání z 0.14.4.7. Hra zpracovává 144 fyzikálních vstupů za sekundu podle původní metodiky. Nejprve se 30 sekund vykresluje zahřátá nemocnice, potom pustíme přesnou posloupnost chůze a otoček bez navigačního plánovače. Začátek záznamu, příjezd k pultu i okamžik blesku jsou stejné ve všech třech exportech. Čtyři vybrané intervaly odpovídají původnímu měření 75,0 a 67,85 FPS v 1% low. Na archivovaných frame časech jsme stejným výpočtem samostatně reprodukovali všechny čtyři dřívější hodnoty obou verzí.

| Místo | .6 · průměr / 1% low | .7 · průměr / 1% low | 0.15 · průměr / 1% low |
|---|---:|---:|---:|
| Dvě rychlé otočky | 98.3 / 77.2 | 100.1 / 78.8 | 105.5 / 82.3 |
| Blesk od 1,94 do 3,11 s | 90.8 / 70.0 | 94.4 / 67.1 | 97.7 / 71.3 |
| Chůze k pultu od 3,11 do 6,11 s | 93.3 / 67.7 | 95.6 / 69.6 | 100.6 / 74.3 |
| U pultu od 6,11 do 10,28 s | 91.8 / 83.9 | 93.9 / 86.2 | 101.3 / 92.1 |

[Časy podle fáze a původní vstupy](data/reception-replay.json) · [Původní publikované výsledky](../atlas-0.14.4.7/data/sustained.json)

## Napájení a teplotní omezení

Po celou každou finální terénní jízdu Windows hlásil napájení ze sítě. Počet vzorků jednotlivých stavů limitu hlásí přímo ovladač NVIDIA zhruba jednou za sekundu. Hodnoty nezaručují pozorování každé krátké změny mezi vzorky. CPU je vytížení celého procesoru na systému, dostupná RAM je medián volné paměti systému.

| Mapa | Vzorky | Softwarový limit příkonu | Softwarové teplotní omezení | Hardwarové teplotní omezení | Dostupná RAM | Vytížení CPU |
|---|---:|---:|---:|---:|---:|---:|
| Nemocnice A | 129 | 129 | 0 | 0 | 4315 MiB | 12.3 % |
| Kino | 130 | 129 | 2 | 0 | 4291 MiB | 9.1 % |
| Třídírna | 129 | 127 | 1 | 0 | 4338 MiB | 10.2 % |
| Kaple | 129 | 129 | 0 | 0 | 4391 MiB | 8.3 % |
| Nemocnice, kontrolní šablona | 129 | 129 | 0 | 0 | 4273 MiB | 11.5 % |
| Nemocnice B | 129 | 128 | 1 | 0 | 4289 MiB | 9.7 % |
| Nemocnice, kontrolní šablona B | 129 | 127 | 2 | 0 | 4300 MiB | 8.5 % |

[Stavy limitů ve všech jízdách](data/live/named-power-limits.json) · [Detail CPU, RAM a čtení disku](data/live/host-summary.json)
