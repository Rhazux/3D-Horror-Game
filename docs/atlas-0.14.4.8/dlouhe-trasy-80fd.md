# Archiv kandidáta před opravou kamery

Tento kandidát používá PCK 80fd7e35. V grafické kontrole jeho běžná šablona obnovila při příchodu, otočení a opuštění deníku kameru hráče. V diagnostické šabloně skončilo předkreslení výjimkou u odstraněného seznamu karet a v nemocnici zůstala aktivní obrácená kamera. Při zdejších bězích běžné šablony se identita kamery v každém snímku tehdy nezaznamenávala. Novější opravený export přidává takovou kontrolu do samostatné měřicí jízdy. [Čtyři kontrolní spuštění](data/restored-camera.json) · [Nové měření po opravě](dlouhe-trasy.md)

## Dlouhé trasy na notebooku

[Interaktivní graf snímků na každé trase](cas-snimku-80fd.html) · [CPU, paměť a čtení disku](data/live/host-summary-80fd.json) · [Nejpomalejší skutečné snímky v každém běhu](data/live/slow-frames-80fd.json)


Finální zdroje pro tento export jsou na revizi [68767b397b4caba53deb8d557b28698aa6842361](https://github.com/Rhazux/3D-Horror-Game/commit/68767b397b4caba53deb8d557b28698aa6842361).

Každý průchod zaznamenává 130 sekund fyziky po 30 sekundách skutečného vykreslování od příchodu do mapy. Případy zahrnují chůzi, otočky, dveře, důkazy i čas čtení v deníku. Pohyb probíhá přes herní kolize. Testovací navigátor zná polohu cílů. I při stejném kódu a fyzice vedou drobné rozdíly v zaměření a časování ke změnám konkrétních sebraných předmětů. Sloupce s FPS níže zahrnují i všechny drahé snímky plánovače. Počet a dopad těchto snímků uvádí druhá tabulka.


**První běh .6 A měl jiné podmínky.** Během načítání používala integrovaný Radeon další relace. Při prvním měřeném úseku se ještě krátce objevila aktivita jiné hry na Radeonu. Tato relace zůstala v části prvního bloku v paměti. Systém zároveň četl data při probíhající úloze na pozadí. První výsledek .6 ukazuje surovou historii a není podkladem pro výpočet změny mezi verzemi. Pro porovnání .6 za uvolněných podmínek slouží běhy B a C.

| Verze | Mapa | Průměr FPS | 1% low | 0,1% low | P95 ms | P99 ms | Maximum ms | Do 8,33 ms | Do 6,94 ms |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| .6 A | Nemocnice | 46.2 | 7.2 | 1.3 | 31.37 | 45.10 | 1494.7 | 0.0 % | 0.0 % |
| .7 A | Nemocnice | 97.5 | 30.0 | 9.0 | 13.40 | 19.94 | 430.5 | 23.1 % | 2.5 % |
| 0.15 A | Nemocnice | 103.1 | 55.9 | 21.0 | 12.40 | 13.66 | 132.8 | 25.6 % | 1.5 % |
| 0.15 | Kino | 103.6 | 28.7 | 4.6 | 11.63 | 13.05 | 1623.3 | 20.1 % | 3.7 % |
| 0.15 | Třídírna | 113.3 | 47.9 | 10.8 | 10.79 | 12.07 | 169.1 | 39.0 % | 4.1 % |
| 0.15 | Kaple | 100.6 | 47.9 | 13.2 | 11.81 | 13.31 | 171.2 | 11.1 % | 1.1 % |
| 0.15 B | Nemocnice | 104.3 | 55.3 | 18.7 | 12.11 | 13.26 | 157.8 | 26.9 % | 1.5 % |
| .7 B | Nemocnice | 99.2 | 42.1 | 9.6 | 12.81 | 13.99 | 431.6 | 21.3 % | 2.0 % |
| .6 B | Nemocnice | 101.0 | 49.3 | 14.8 | 12.91 | 13.96 | 233.6 | 23.8 % | 1.4 % |
| 0.15 starší šablona | Nemocnice | 100.5 | 52.9 | 18.8 | 12.91 | 14.01 | 161.3 | 24.2 % | 1.4 % |
| .6 C | Nemocnice | 98.8 | 41.1 | 9.2 | 12.93 | 14.09 | 472.5 | 20.7 % | 1.7 % |

| Verze | Mapa | Odečtené snímky plánovače | Průměr bez plánovače | 1% low bez plánovače | Průměr v terénu | 1% low v terénu | GPU ms | CPU renderer ms | Načtení s | Trasa m |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| .6 A | Nemocnice | 16 | 47.4 | 11.4 | 44.3 | 11.9 | 7.67 | 8.70 | 65.0 | 187.2 |
| .7 A | Nemocnice | 16 | 98.2 | 37.0 | 96.7 | 36.3 | 9.34 | 1.41 | 13.8 | 191.1 |
| 0.15 A | Nemocnice | 9 | 103.4 | 65.4 | 102.3 | 68.3 | 8.97 | 1.29 | 11.6 | 180.8 |
| 0.15 | Kino | 17 | 105.9 | 69.3 | 103.7 | 73.1 | 8.85 | 1.12 | 11.2 | 191.8 |
| 0.15 | Třídírna | 15 | 114.3 | 74.7 | 112.7 | 78.4 | 8.02 | 1.21 | 11.3 | 194.4 |
| 0.15 | Kaple | 8 | 101.2 | 66.0 | 99.6 | 70.9 | 9.25 | 1.23 | 11.6 | 161.8 |
| 0.15 B | Nemocnice | 8 | 104.7 | 67.0 | 103.7 | 70.3 | 8.71 | 1.28 | 10.6 | 180.8 |
| .7 B | Nemocnice | 13 | 99.9 | 58.8 | 98.4 | 59.4 | 9.32 | 1.30 | 10.6 | 190.5 |
| .6 B | Nemocnice | 9 | 101.4 | 58.9 | 99.9 | 59.6 | 8.85 | 1.28 | 10.3 | 192.8 |
| 0.15 starší šablona | Nemocnice | 9 | 100.8 | 64.1 | 100.1 | 66.7 | 8.91 | 1.27 | 10.4 | 180.8 |
| .6 C | Nemocnice | 14 | 99.5 | 57.8 | 98.1 | 58.3 | 9.31 | 1.29 | 10.2 | 191.1 |

| Verze | Mapa | GPU takt MHz / W | Rozsah teplot °C | GPU vytížení | Pracovní RAM MiB | VRAM procesu MiB | Draw calls | Trojúhelníky/snímek | Souběžná hra na stejném enginu GPU, medián |
|---|---|---|---|---:|---:|---:|---:|---:|---:|
| .6 A | Nemocnice | 2445 / 49.2 | 68–76 | 40 % | 2324 | 1973 | 638 | 1059646 | 0.0 % |
| .7 A | Nemocnice | 1905 / 54.9 | 73–79 | 99 % | 2389 | 1973 | 587 | 903287 | 0.0 % |
| 0.15 A | Nemocnice | 1905 / 54.9 | 76–80 | 99 % | 2299 | 1943 | 621 | 907319 | 0.0 % |
| 0.15 | Kino | 1845 / 55.0 | 73–80 | 99 % | 2297 | 1311 | 435 | 1728521 | 0.0 % |
| 0.15 | Třídírna | 1875 / 54.9 | 76–81 | 99 % | 2252 | 1297 | 431 | 1110230 | 0.0 % |
| 0.15 | Kaple | 1845 / 55.0 | 77–81 | 99 % | 2224 | 1261 | 439 | 1299639 | 0.0 % |
| 0.15 B | Nemocnice | 1875 / 55.0 | 76–81 | 99 % | 2309 | 1952 | 621 | 908653 | 0.0 % |
| .7 B | Nemocnice | 1890 / 54.9 | 76–81 | 99 % | 2378 | 1975 | 593 | 912590 | 0.0 % |
| .6 B | Nemocnice | 1875 / 55.0 | 76–81 | 99 % | 2379 | 1976 | 645 | 1083540 | 0.0 % |
| 0.15 starší šablona | Nemocnice | 1875 / 55.0 | 76–81 | 99 % | 2302 | 1943 | 620 | 902889 | 0.0 % |
| .6 C | Nemocnice | 1875 / 55.0 | 75–81 | 99 % | 2303 | 1975 | 645 | 1072750 | 0.0 % |

Profil s polem BEGIN_UNIX vymezuje měřenou jízdu. Mediány GPU teplot, taktů a spotřeby pocházejí z NVML po půl sekundě. GPU limit či podíl jiné aplikace je měřen zvlášť dle fyzického adaptéru, ostatní telemetrie zahrnuje i skutečná provozní omezení notebooku. Herní RAM je maximum pracovního setu procesu. VRAM v tabulce odpovídá mediánu alokací hlášených enginem během pobytu v terénu. Před každým během se zakládá nový profil a nepoužívají se hráčské uložené pozice. Ovladač zařízení může využít vlastní cache mezi procesy.

Finální data hry mají SHA-256 `80fd7e35fce9768035bdcf5fd09d7e669ed61c9c8c2a5c4c6ce5d9b5a0658e88`. [Úplná data včetně nejpomalejších snímků, hardwarové telemetrie a časů herních akcí](data/live/summary-80fd.json) · [Návod pro přepočet snímků](../../tools/latency/frame_stability/README.md)
