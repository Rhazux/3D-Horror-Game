# Výkon rozbaleného Windows sestavení

Herní revize `4ed54caa5f0f2fb002d3a5ca8703ca1fd716c19a`. Godot 4.7.2, Forward+, Vulkan, RTX 4060 Laptop, skutečný cíl 1920 × 1080, High, render scale 1, VSync vypnutý a FPS bez limitu. V měření se nepořizovalo video ani snímky. Každý proces dostal samostatný profil. Disková a ovladačová cache systému mezi starty zůstávaly zahřáté.

Notebook běžel na baterii v profilu Silent. Soupisy klientů GPU, teploty, napájení a takty jsou u každého páru. Telemetrie před a po běhu neurčuje dobu vytížení ostatních aplikací během jednotlivého snímku.

## Nemocnice, stejný spis N112-6UUPW-A

Pořadí bylo před → po, po → před, před → po. Každá dvojice používá skutečnou chůzi kolem recepce a do chodby A se shodnými cílovými body. Tabulka počítá FPS jako počet vykreslených snímků dělený dobou úseku. Percentil používá nejbližší pořadovou statistiku směrem nahoru. Low FPS je převrácená hodnota průměru nejpomalejšího 1 % či 0,1 % snímků, zaokrouhleného počtem snímků nahoru.

| Úsek | Snímků | s | FPS | p50 ms | p95 | p99 | max | >25 | >50 | 1 % low FPS | 0,1 % low FPS | GPU p50 ms | render CPU p50 ms |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [1 / pred](mereni-nastenky/vykon-1-pred/frames.csv) | 950 | 12.08 | 78.67 | 12.78 | 14.53 | 16.36 | 17.01 | 0 | 0 | 60.11 | 58.78 | 12.22 | 3.60 |
| [1 / po](mereni-nastenky/vykon-1-po/frames.csv) | 943 | 12.11 | 77.87 | 12.89 | 14.68 | 16.44 | 17.45 | 0 | 0 | 59.23 | 57.32 | 12.34 | 3.81 |
| [2 / pred](mereni-nastenky/vykon-2-pred/frames.csv) | 931 | 12.11 | 76.87 | 13.06 | 14.83 | 16.68 | 17.20 | 0 | 0 | 59.10 | 58.14 | 12.49 | 3.23 |
| [2 / po](mereni-nastenky/vykon-2-po/frames.csv) | 931 | 12.12 | 76.82 | 13.12 | 14.93 | 16.71 | 17.57 | 0 | 0 | 58.61 | 56.91 | 12.56 | 3.69 |
| [3 / pred](mereni-nastenky/vykon-3-pred/frames.csv) | 922 | 12.11 | 76.15 | 13.18 | 15.04 | 16.83 | 17.47 | 0 | 0 | 58.55 | 57.23 | 12.62 | 3.23 |
| [3 / po](mereni-nastenky/vykon-3-po/frames.csv) | 931 | 12.11 | 76.90 | 13.05 | 14.74 | 16.77 | 17.31 | 0 | 0 | 58.84 | 57.78 | 12.48 | 3.25 |

## Obsluha interakcí a první vykreslený snímek

Časy jsou v ms. V každé dvojici je první čas návrat CPU z požadavku, druhý zahrnuje první dokončený snímek. Nový výjezd mění stav až tlačítkem Depart.

| Akce | vykon-1-pred | vykon-1-po | vykon-2-pred | vykon-2-po | vykon-3-pred | vykon-3-po |
|---|---:|---:|---:|---:|---:|---:|
| board | 26.33 / 39.20 | 4.32 / 6.24 | 19.48 / 31.76 | 3.46 / 5.23 | 18.74 / 31.52 | 2.27 / 4.21 |
| board-repeat | 16.49 / 22.28 | 2.06 / 3.38 | 15.63 / 20.68 | 1.72 / 3.24 | 16.19 / 21.43 | 1.82 / 3.29 |
| kit | 10.57 / 16.14 | 12.27 / 21.77 | 8.74 / 13.68 | 12.15 / 21.48 | 8.57 / 13.68 | 11.22 / 20.73 |
| kit-repeat | 12.61 / 16.24 | 4.80 / 7.64 | 11.87 / 15.20 | 5.98 / 8.59 | 11.70 / 15.15 | 5.93 / 8.56 |
| book | 4.27 / 7.95 | 5.40 / 8.68 | 4.36 / 8.00 | 6.72 / 9.61 | 4.68 / 8.12 | 7.97 / 11.66 |
| book-repeat | 4.34 / 6.35 | 3.24 / 5.60 | 4.61 / 6.61 | 6.76 / 10.53 | 4.35 / 6.42 | 3.28 / 5.30 |
| document | 16.89 / 27.62 | 16.49 / 26.86 | 15.62 / 24.52 | 16.17 / 28.93 | 15.26 / 24.02 | 20.84 / 32.92 |
| document-repeat | 12.06 / 18.44 | 6.10 / 14.79 | 11.79 / 18.40 | 5.93 / 13.87 | 11.11 / 17.75 | 5.91 / 12.03 |
| journal | 10.95 / 18.89 | 8.40 / 16.14 | 11.26 / 19.51 | 5.85 / 12.28 | 11.81 / 20.68 | 5.82 / 12.97 |
| journal-repeat | 10.68 / 18.48 | 5.72 / 12.55 | 11.85 / 20.13 | 5.66 / 12.22 | 11.30 / 19.84 | 5.76 / 12.26 |
| door | 3.90 / 11.51 | 0.12 / 11.35 | 1.45 / 11.26 | 0.12 / 11.24 | 1.20 / 11.43 | 0.14 / 11.34 |
| door-repeat | 0.14 / 9.15 | 0.17 / 11.52 | 0.12 / 11.59 | 0.12 / 11.55 | 0.14 / 11.65 | 0.12 / 11.78 |

| Běh | Získání kontroly ve služebně ms | Konec přiblížení tabule ms | Výjezd až úvod případu ms | Výjezd až převzetí ms |
|---|---:|---:|---:|---:|
| vykon-1-pred | 4510 | 43.841 | 8236.421 | 9516.448 |
| vykon-1-po | 3376 | 321.07 | 7898.192 | 9229.801 |
| vykon-2-pred | 3322 | 35.613 | 8112.874 | 9387.114 |
| vykon-2-po | 3503 | 322.977 | 7589.578 | 8888.956 |
| vykon-3-pred | 3420 | 35.76 | 8156.41 | 9486.314 |
| vykon-3-po | 3367 | 320.217 | 7835.153 | 9168.911 |

## Ostatní prostory

Každý úsek zahrnuje čtyři úseky chůze s rozhlížením mezi stejnými dvěma body v hotové scéně. Výchozí postavení bylo zvoleno testovacím ovladačem.

| Úsek | Snímků | s | FPS | p50 ms | p95 | p99 | max | >25 | >50 | 1 % low FPS | 0,1 % low FPS | GPU p50 ms | render CPU p50 ms |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [chuze-kaple](mereni-nastenky/chuze-kaple/frames.csv) | 2034 | 22.08 | 92.12 | 10.79 | 12.83 | 14.66 | 35.19 | 1 | 0 | 60.75 | 38.98 | 10.24 | 1.58 |
| [chuze-kino](mereni-nastenky/chuze-kino/frames.csv) | 2080 | 22.60 | 92.03 | 10.93 | 12.08 | 14.53 | 15.07 | 0 | 0 | 68.03 | 66.67 | 10.36 | 1.74 |
| [chuze-office](mereni-nastenky/chuze-office/frames.csv) | 3358 | 7.85 | 427.90 | 2.19 | 2.79 | 2.86 | 4.50 | 0 | 0 | 331.95 | 275.24 | 1.72 | 0.41 |
| [chuze-posta](mereni-nastenky/chuze-posta/frames.csv) | 1812 | 19.03 | 95.24 | 10.38 | 12.28 | 13.72 | 14.40 | 0 | 0 | 71.60 | 69.72 | 9.81 | 1.66 |

Stejný výkon ve všech místnostech z těchto vzorků nevyplývá. Výsledky chůze patří konkrétním trasám. Náklady sestavení rekvizit zachycuje [samostatný test modelů](objekty/README.md). [Ovladač nemocnice](../../tools/latency/route.gd) · [Nastavení měření](../../tools/latency/start.gd) · [Chůze v ostatních prostorách](../../tools/latency/walk_public_rooms.gd).
