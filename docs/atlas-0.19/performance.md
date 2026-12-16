# Field 02 · Čas snímků při chůzi a obsluze důkazů

[Navazující test obou šablon se shodnými daty Field 02](high-r6/README.md) · [Interaktivní graf](high-r6/index.html)

**16. 12. 2026 · nezávislé starty R5 a Field 02 na jednom notebooku.** Podmínkou stabilních 120 FPS je snímek nejvýše za 8,33 ms. Pro 144 FPS je rozpočet 6,94 ms. Výsledky zprůměrované přes celý výjezd samy nepopisují plynulost při otočení.

| Úsek | Průměr FPS R5 → Field 02 | 1% low R5 → Field 02 | 0,1% low nové | P99 ms | Maximum ms¹ | Do 8,33 ms | Do 6,94 ms |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Nemocnice | 163,3 → 165,4 | 113,0 → 114,6 | 103,0 | 8,35 | 10,28 | 98,9 % | 83,6 % |
| ↳ Otočení v chodbě A | 130,7 → 132,8 | 104,6 → 101,6 | 97,3 | 9,31 | 10,28 | 85,5 % | 21,4 % |
| ↳ Celá chodba A | 137,0 → 138,6 | 107,3 → 107,4 | 97,3 | 8,95 | 10,28 | 92,6 % | 35,8 % |
| ↳ Sesterna | 142,5 → 143,3 | 113,0 → 112,6 | 103,1 | 8,49 | 9,70 | 98,4 % | 50,9 % |
| Kino | 175,3 → 176,3 | 134,1 → 134,8 | 116,7 | 7,04 | 9,66 | 99,9 % | 98,5 % |
| Třídírna | 181,9 → 182,3 | 125,4 → 123,9 | 83,3 | 7,09 | 24,36 | 99,9 % | 98,6 % |
| Kaple | 167,0 → 166,6 | 123,7 → 118,4 | 94,4 | 7,77 | 11,10 | 99,7 % | 93,9 % |

¹ Každá buňka je medián tří samostatných jízd. U maxima jde o medián tří maxim. Absolutně nejhorší snímky v novém sestavení a všechny tři hodnoty 1% low uvádí tato tabulka.

| Mapa | 1% low FPS po bězích | Nejdelší snímek ms | Krok trasy a surová data |
| --- | --- | ---: | ---: |
| Nemocnice | 115,3 / 114,6 / 113,4 | 10,79 | [2496](perf/Field02-2-hospital.csv.gz) |
| Kino | 136,6 / 134,8 / 129,3 | 9,74 | [1246](perf/Field02-1-cinema.csv.gz) |
| Třídírna | 129,7 / 123,9 / 95,6 | 109,86 | [199](perf/Field02-3-post.csv.gz) |
| Kaple | 118,4 / 122,6 / 115,7 | 11,30 | [581](perf/Field02-3-chapel.csv.gz) |

## Které propady se vrátily

V chodbě A se nejpomalejší procento při otáčení zhoršilo o 3,0 FPS. I přes vyšší průměr zde Field 02 překročil rozpočet 8,33 ms u přibližně jednoho snímku ze sedmi. Na GPU má nejpomalejší procento samotného hlavního pohledu 8,51 ms. V dalším testu má smysl odděleně profilovat stíny a nepřímé světlo ve stejných úhlech. Změnu filtru ani úbytek světel jsme do této verze nezahrnuli.

Výkyv ve třídírně nastal u vstupních dveří při 3,41 m chůze. V [třetím běhu](perf/Field02-3-post.csv.gz) mají sousední snímky 609, 610 a 611 délky 5,250, 109,863 a 3,131 ms. Záznam u snímku 610 ukazuje 5,030 ms pro hlavní pohled na GPU a 1,115 ms pro přípravu jeho vykreslení na CPU. Počet pipeline zůstal 487, počet zdrojů 694. Tyto čítače příčinu neurčují. V krocích 190 až 210 měl tentýž úsek v ostatních pěti jízdách maximum 5,938 až 6,249 ms. Výkyv zůstává započítaný do 1% i 0,1% low. Při dalším výskytu je potřeba spárovat pozici a snímek s časovou stopou plánovače a prezentace snímků.

## Interakce a zobrazování

Krok před interakcí až pět fyzikálních kroků po ní. Časy ukazují délku nejpomalejšího snímku v tomto krátkém intervalu. Celková odezva od stisku do vykreslení dokumentu může trvat více snímků. Krok 3042 patří přehrávači AP-2.

| Mapa | Vstup | Medián R5 ms | Medián Field 02 ms | Nejhorší Field 02 ms |
| --- | ---: | ---: | ---: | ---: |
| Kaple | 820 | 7,53 | 7,94 | 7,96 |
| Kino | 1166 | 7,71 | 8,04 | 8,59 |
| Nemocnice | 1371 | 7,62 | 8,10 | 8,50 |
| Nemocnice | 1588 | 9,94 | 10,11 | 10,21 |
| Nemocnice | 3042 | 8,50 | 8,60 | 9,15 |
| Třídírna | 939 | 7,01 | 7,41 | 7,47 |

| Field 02 | GPU ms | GPU nejpomalejší 1 % ms | CPU vykreslení ms | Fyzika ms | Průměr volání |
| --- | ---: | ---: | ---: | ---: | ---: |
| Nemocnice | 5,59 | 7,75 | 1,12 | 1,30 | 599,94 |
| ↳ Otočení v chodbě A | 7,05 | 8,51 | 1,28 | 1,68 | 946,55 |
| ↳ Celá chodba A | 6,75 | 8,28 | 1,23 | 1,58 | 763,29 |
| ↳ Sesterna | 6,48 | 7,53 | 1,00 | 1,11 | 580,84 |
| Kino | 5,23 | 6,31 | 1,14 | 1,17 | 666,33 |
| Třídírna | 5,04 | 6,72 | 1,06 | 1,23 | 536,92 |
| Kaple | 5,55 | 7,33 | 1,11 | 1,73 | 636,36 |

Měření hlavního viewportu popisuje souběžné části práce. Časy nelze prostě sečíst. Údaj o GPU v nejpomalejším procentu je vybraný podle GPU, ne podle času celé aplikace. Samotné statistiky nedokládají příčinu v konkrétním světle či stínu.

## Jak test zopakovat

- Windows 11 Home 26300, Ryzen 9 7845HX, RTX 4060 Laptop GPU, NVIDIA 621.47, 1920 × 1080 při 144 Hz, napájecí síť, při vstupní kontrole profil Silent. Rozpětí průměrných hodnot během jednotlivých tras je 82,8–86,5 °C, příkon 89,1–98,3 W, takt 2328,2–2433,8 MHz, využití 99,4–100,0 %. Součet vzorků hardwarového omezení teplotou je 0.
- Nezávislé procesy se zvláštní složkou pro každý výjezd, okno bez okraje na primární obrazovce. Vlastní Godot 4.7.2 High R5, Forward+ Vulkan, High 2, nativní 1,0, MSAA 4× (hodnota 2 v logu), FOV 75°, SDFGI, SSR a volumetrie zapnuté. Bez škálování, VSync a limitu. Tři páry pro každou mapu, střídání pořadí. Před měřením 6 sekund čekání. Postupná teplota notebooku, běžné pozadí Windows a mezipaměť ovladače mohou ovlivnit výsledky.
- Použita stejná uložená sekvence vstupů a starších kódů jako [u R5](../atlas-0.18/high-r5/README.md). Pohyb přes kolize, totožné pohledy, počasí, počty interakcí a nálezů. Chodba A při otáčení odpovídá krokům 2490–2601. Nemocnice běží 52 sekund, zbylé mapy 23 sekund. Začíná se ve scéně případu. Jde o regresní měření. Úplná nová vyšetřování N6 mají vlastní [výsledky](investigation02.md).
- Vyřadí se jedině první delta při přechodu z přípravy. Průměr FPS je 1000 děleno průměrnou délkou snímku v ms. 1% low je 1000 děleno průměrem nejdelšího procenta snímků, počet zaokrouhlen nahoru. 0,1% low stejným postupem.
- [Vstupy a SHA](perf/runs.json), [výsledky](perf/metrics.json), [přepočet](../../tools/latency/field_019/timing.py). Z kořene spusť `python -B tools/latency/field_019/timing.py --check`. Všechna CSV jsou v [perf](perf/). Pro samostatné opakování s kopií sestavení použij `python -B tools/latency/field_019/replay.py C:/Hra Field02-1-hospital C:/MericiSlozka`. Cíl musí být nová složka mimo instalaci a repo. Ovladač testu nepřidávej do hratelného balíčku.
- Samostatný limit 120 nebo 144 FPS, VSync, dlouhodobá teplotní stabilita, jiné stroje a plný průchod všemi místnostmi nemají v této sérii vlastní párové výsledky.
