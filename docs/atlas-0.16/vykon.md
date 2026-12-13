# Noční služba · Windows 1080p High

Jedna srovnatelná dvojice běhů na každou adresu a služebnu. Cíl stabilních 120–144 FPS se v nejpomalejším procentu snímků na všech trasách nepotvrdil. Krátká měření ovlivňují teplota notebooku, práce na pozadí a stav mezipamětí. Z těchto rozdílů nelze izolovat cenu jediného modelu nebo světla.


## 0.16-dev

| Lokace | FPS | 1 % low | 0,1 % low | Prům. ms | P95 ms | P99 ms | Max. ms | Start s |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|
| Nemocnice | 147,1 | 91,8 | 63,8 | 6,80 | 8,77 | 9,84 | 24,43 | 9,15 |
| Kino | 156,4 | 101,7 | 62,4 | 6,39 | 7,29 | 8,62 | 24,83 | 10,76 |
| Třídírna | 161,0 | 105,6 | 68,5 | 6,21 | 7,36 | 8,39 | 23,36 | 9,96 |
| Kaple | 148,6 | 96,7 | 64,7 | 6,73 | 7,83 | 9,03 | 22,51 | 11,34 |
| Služebna | 348,7 | 272,5 | 254,5 | 2,87 | 3,47 | 3,59 | 4,28 | 3,74 |

## 0.15.4-dev

| Lokace | FPS | 1 % low | 0,1 % low | Prům. ms | P95 ms | P99 ms | Max. ms | Start s |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|
| Nemocnice | 133,6 | 85,3 | 57,1 | 7,49 | 9,60 | 10,62 | 27,57 | 8,76 |
| Kino | 140,3 | 75,9 | 32,8 | 7,13 | 8,32 | 9,82 | 51,64 | 12,04 |
| Třídírna | 146,3 | 91,8 | 59,1 | 6,83 | 8,32 | 9,57 | 24,46 | 10,99 |
| Kaple | 135,1 | 88,4 | 58,0 | 7,40 | 8,74 | 10,00 | 26,77 | 12,32 |
| Služebna | 523,0 | 378,4 | 277,6 | 1,91 | 2,31 | 2,47 | 6,82 | 3,14 |

## Rozdíl a podmínky v 0.16-dev

| Lokace | Δ FPS | Δ low 1 % | Snímků | >16,67 ms | >33,33 ms | W | °C | MHz | GPU % | RAM MiB |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Nemocnice | 13,5 | 6,5 | 7646 | 2 | 0 | 93,5 | 84,5 | 2416 | 98,4 | 2395,5 |
| Kino | 16,1 | 25,8 | 3596 | 1 | 0 | 94,9 | 86,5 | 2396 | 98,4 | 2322,5 |
| Třídírna | 14,6 | 13,9 | 3701 | 1 | 0 | 91,6 | 86,4 | 2368 | 97,5 | 2338,9 |
| Kaple | 13,5 | 8,3 | 3416 | 1 | 0 | 95,6 | 86,3 | 2410 | 98,6 | 2339,0 |
| Služebna | -174,3 | -105,9 | 4184 | 0 | 0 | 81,6 | 76,5 | 2431 | 94,3 | 1160,0 |

## Nejpomalejší snímek každé trasy

| Lokace | Úsek | Akce | Tick | ms | GPU scéna ms | GPU ruce ms | Draw calls |
|:--|--:|--:|--:|--:|--:|--:|--:|
| Nemocnice | Medical records | input_interact | 1588 | 24,43 | 5,42 | 0,00 | 1073 |
| Kino | Public cinema | input_interact | 1167 | 24,83 | 5,46 | 0,00 | 613 |
| Třídírna | Parcel concourse | input_interact | 940 | 23,36 | 5,21 | 0,00 | 571 |
| Kaple | Public sanctuary | input_interact | 821 | 22,51 | 5,98 | 0,00 | 748 |

## Jak číst čísla

- Ryzen 9 7845HX, GeForce RTX 4060 Laptop, Windows, Godot 4.7.2 s upraveným exportním runtime projektu, Vulkan Forward+. V obou verzích stejná binárka EXE. High, 1920 × 1080, měřítko 1,0, bez automatického rozlišení, generování snímků, VSync a limitu FPS. Na mapách zapnutá mlha, SSR, SDFGI a MSAA podle High. Výkonové limity systému se neměnily.
- Časování po snímcích z herní smyčky. První interval se vynechává. FPS je 1000 děleno průměrným časem snímku v ms. Low vychází z průměru nejpomalejšího procenta nebo promile intervalů zaokrouhleného počtem nahoru. P95 a P99 jsou percentily v ms. Nejde o měření přítomnosti snímku na panelu.
- Mapy mají shodné sekvence vstupů a skutečné kolize. Čas startu měří změnu scény do aktivního úvodu. Do FPS nepatří načítání ani záznam videa. Kontrola kamery po celou dobu hlásí nulu chybných snímků. Čas GPU může být opožděný, proto nejpomalejší snímek neprokazuje příčinu záseku.
- Služebna má jiný test. Čas startu od inicializace procesu zahrnuje i 60 ustalovacích snímků. Měří se dva obraty za 12 sekund, samotné přiblížení k tabulím se ověřuje až potom. Údaj o senzorech je přibližný podle času startu. V mapách se používají skutečné značky začátku a konce.
- Příkon, teplota, takt a vytížení jsou průměry vzorků NVIDIA z intervalu hry po 500 ms. RAM je maximum pracovní sady procesu v průběhu běhu. Surová data a rozpad podle činnosti jsou v [metrics.json](data/metrics.json) a [komprimovaných CSV](data/). Indexy 0 až 4 odpovídají pořadí v tabulce.
- Trasy, vstupy a skripty najdeš v [testovacím adresáři](../../tools/latency/field_016/README.md). Při interpretaci zohledni zejména odlišný příkon sestavy. Spotřeba GPU v nemocnici stoupla v průměru z 87,8 W na 93,5 W. Stolní sestava RTX 5070 Ti pro měření 1440p nebyla připojená.
