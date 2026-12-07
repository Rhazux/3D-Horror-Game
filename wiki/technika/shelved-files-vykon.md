# Shelved Files · měření Windows exportu

Ryzen 9 7845HX, GeForce RTX 4060 Laptop GPU, Windows x64, Godot 4.7.2, Vulkan Forward+, High, GI a odrazy, MSAA 4×, měřítko 3D 1, VSync vypnutá. Nativní EXE načítalo PCK s SHA-256 uvedeným v BUILD.json. Každý řádek začal v novém procesu s vlastním profilem. Cache ovladače zůstala zachována.

## Nové lokace

Okno 1920 × 1080, renderovací sonda 1920 × 1080, logické plátno 1600 × 900. Kontrolní běh kina vypnul škálování plátna. V každé místnosti měřil první a druhý 1,6sekundový úsek s pohybem kamery a krátkou chůzí. Mezi místnostmi se kamera přesune. Dlouhé přechody, vstup do lokace a rozhraní jsou měřeny zvlášť. 1% low je převrácená hodnota průměru nejpomalejšího procenta časů snímků.

| Místo | Průchod | Snímky | Medián ms | p95 ms | p99 ms | 1% low FPS | Nad 25 ms | Nejvyšší ms |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| County Records Office | první | 389 | 4.10 | 4.59 | 4.92 | 178.0 | 0 | 6.3 |
| County Records Office | druhý | 390 | 4.12 | 4.56 | 4.69 | 193.6 | 0 | 6.0 |
| St. Anne’s Hospital | první | 2013 | 4.73 | 5.66 | 5.95 | 148.2 | 0 | 11.0 |
| St. Anne’s Hospital | druhý | 1975 | 4.81 | 5.92 | 6.63 | 127.2 | 0 | 15.0 |
| Blackthorn Chapel | první | 2022 | 4.71 | 5.66 | 6.01 | 135.6 | 0 | 23.4 |
| Blackthorn Chapel | druhý | 1892 | 5.08 | 5.82 | 6.83 | 117.6 | 0 | 17.3 |
| North Quay Sorting Office | první | 2330 | 4.08 | 5.12 | 5.55 | 145.2 | 0 | 24.7 |
| North Quay Sorting Office | druhý | 2013 | 4.79 | 5.54 | 6.32 | 124.8 | 0 | 16.3 |
| Cinder Beck Pumping Station | první | 2155 | 4.42 | 5.25 | 6.26 | 121.3 | 1 | 29.1 |
| Cinder Beck Pumping Station | druhý | 2039 | 4.72 | 5.35 | 5.81 | 139.1 | 0 | 13.7 |
| Greywick Picture House | první | 2381 | 4.03 | 4.92 | 5.24 | 156.5 | 0 | 15.2 |
| Greywick Picture House | druhý | 2123 | 4.52 | 5.31 | 6.26 | 122.2 | 0 | 16.6 |
| Greywick · nativní plátno, velké písmo | první | 2361 | 4.03 | 5.12 | 6.12 | 126.5 | 0 | 14.5 |
| Greywick · nativní plátno, velké písmo | druhý | 2114 | 4.54 | 5.30 | 5.62 | 125.9 | 0 | 15.7 |

Úseky chůze nad 25 ms: Cinder Beck Pumping Station, průchod 1, Control Room (1×).

| Místo | První služebna s | Výjezd s | Špička pracovní paměti MiB | VRAM na konci MiB |
|---|---:|---:|---:|---:|
| County Records Office | 2.50 | — | 1070 | 765 |
| St. Anne’s Hospital | 1.72 | 1.19 | 1211 | 782 |
| Blackthorn Chapel | 1.97 | 0.05 | 1095 | 775 |
| North Quay Sorting Office | 2.03 | 0.05 | 1087 | 777 |
| Cinder Beck Pumping Station | 2.03 | 1.19 | 1203 | 778 |
| Greywick Picture House | 1.99 | 1.43 | 1256 | 774 |
| Greywick · nativní plátno, velké písmo | 2.03 | 0.45 | 1138 | 756 |

## Otevření rozhraní a návrat

První sloupec v ms měří synchronní zpracování akce. Čas do vykreslení končí signálem frame_post_draw. Poslední sloupec měří celý snímek. Nový expert má 20 známých osob a všechny podklady. Pro měření zápisu archivu se odevzdá prázdný koncept. Oddělený herní test ověřuje plně doložené odevzdání.

| Místo | Akce | Zpracování ms | Poprvé do vykreslení ms | Opakovaně ms | Celý první snímek ms |
|---|---|---:|---:|---:|---:|
| County Records Office | Planning Board | 30.0 | 38.4 | 29.7 / 28.1 | 39.0 |
| County Records Office | Equipment Counter | 13.6 | 19.6 | 13.4 / 13.5 | 20.0 |
| County Records Office | Case Archive | 3.9 | 6.5 | 6.4 / 6.6 | 7.2 |
| County Records Office | Field Manual | 5.8 | 9.9 | 7.3 / 7.9 | 10.7 |
| St. Anne’s Hospital | Evidence & Suspects | 7.5 | 12.7 | 8.4 / 8.5 | 13.1 |
| St. Anne’s Hospital | Collected | 5.7 | 9.2 | 7.6 / 7.0 | 9.8 |
| St. Anne’s Hospital | Field kit | 7.9 | 10.7 | 10.7 / 10.3 | 10.9 |
| St. Anne’s Hospital | Submit and archive | 17.4 | 24.0 |  | 24.1 |
| St. Anne’s Hospital | Return to office | 15.3 | 21.4 |  | 21.5 |
| St. Anne’s Hospital | Open updated archive | 3.3 | 5.8 |  | 6.0 |
| Blackthorn Chapel | Evidence & Suspects | 8.4 | 13.7 | 8.2 / 8.3 | 14.1 |
| Blackthorn Chapel | Collected | 5.2 | 8.9 | 7.0 / 7.3 | 9.2 |
| Blackthorn Chapel | Field kit | 7.8 | 10.3 | 9.6 / 9.4 | 10.5 |
| Blackthorn Chapel | Submit and archive | 14.2 | 20.0 |  | 20.1 |
| Blackthorn Chapel | Return to office | 16.2 | 22.5 |  | 22.6 |
| Blackthorn Chapel | Open updated archive | 3.3 | 5.6 |  | 5.8 |
| North Quay Sorting Office | Evidence & Suspects | 7.8 | 13.4 | 7.9 / 8.0 | 13.9 |
| North Quay Sorting Office | Collected | 4.9 | 8.9 | 7.0 / 7.1 | 9.3 |
| North Quay Sorting Office | Field kit | 7.8 | 10.7 | 10.0 / 9.9 | 10.9 |
| North Quay Sorting Office | Submit and archive | 13.6 | 19.3 |  | 19.3 |
| North Quay Sorting Office | Return to office | 15.3 | 21.6 |  | 21.7 |
| North Quay Sorting Office | Open updated archive | 3.0 | 5.0 |  | 5.5 |
| Cinder Beck Pumping Station | Evidence & Suspects | 7.8 | 13.1 | 9.1 / 7.5 | 13.7 |
| Cinder Beck Pumping Station | Collected | 5.1 | 8.5 | 6.9 / 7.1 | 8.6 |
| Cinder Beck Pumping Station | Field kit | 8.1 | 10.7 | 11.0 / 8.9 | 11.1 |
| Cinder Beck Pumping Station | Submit and archive | 15.8 | 21.6 |  | 21.7 |
| Cinder Beck Pumping Station | Return to office | 18.7 | 25.2 |  | 25.3 |
| Cinder Beck Pumping Station | Open updated archive | 3.1 | 5.4 |  | 5.8 |
| Greywick Picture House | Evidence & Suspects | 8.2 | 14.5 | 7.9 / 8.4 | 15.0 |
| Greywick Picture House | Collected | 6.0 | 10.3 | 7.9 / 7.2 | 10.7 |
| Greywick Picture House | Field kit | 9.0 | 12.2 | 10.5 / 10.2 | 12.7 |
| Greywick Picture House | Submit and archive | 14.4 | 20.4 |  | 20.4 |
| Greywick Picture House | Return to office | 13.5 | 20.0 |  | 20.2 |
| Greywick Picture House | Open updated archive | 3.3 | 5.6 |  | 6.1 |
| Greywick · nativní plátno, velké písmo | Evidence & Suspects | 8.5 | 12.7 | 8.6 / 8.8 | 13.2 |
| Greywick · nativní plátno, velké písmo | Collected | 5.1 | 8.6 | 7.7 / 7.2 | 8.7 |
| Greywick · nativní plátno, velké písmo | Field kit | 7.8 | 10.5 | 9.9 / 10.8 | 11.0 |
| Greywick · nativní plátno, velké písmo | Submit and archive | 13.8 | 17.5 |  | 17.6 |
| Greywick · nativní plátno, velké písmo | Return to office | 13.0 | 19.4 |  | 19.6 |
| Greywick · nativní plátno, velké písmo | Open updated archive | 3.0 | 4.9 |  | 5.3 |

## Stejná nemocniční trasa ve dvou verzích

| Build a kód | Průměr FPS | 1% low FPS | Medián ms | p95 ms | p99 ms | Nad 25 ms při chůzi |
|---|---:|---:|---:|---:|---:|---:|
| 0.13 před úpravou N242 | 151.1 | 134.9 | 6.64 | 6.99 | 7.11 | 0 |
| 0.13 finální N242 | 151.8 | 104.8 | 6.48 | 8.00 | 8.86 | 0 |
| Shelved Files N242 | 133.6 | 89.1 | 7.34 | 9.24 | 10.28 | 0 |
| 0.13 finální N222 · dva průchody | 127.0 | 85.3 | 7.76 | 9.54 | 10.83 | 1 |
| Shelved Files N222 · dva průchody | 129.4 | 89.2 | 7.66 | 9.29 | 10.59 | 1 |

V původní betě otevření People na celé trase N242 zabralo před úpravou 49,7 ms. Tři procesy finální 0.13 dosáhly 25,2 / 25,7 / 25,2 ms. Na stejném N242 v nové verzi to bylo 24,6 ms. Pomalejší akce nové služebny jsou dobře vidět v tabulce rozhraní. Sestavení tabule při prvním použití zabralo 30,0 ms ze 38,4 ms do vykreslení. Návrat po odevzdání znovu vytváří 3D služebnu. Pro přesné oddělení nákladů jednotlivých modelů by byl potřeba další profilovací běh. Měření z RTX 5070 Ti není k dispozici.
[Surová měření](shelved-mereni/)
