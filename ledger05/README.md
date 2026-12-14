# Odložené spisy · 0.18-dev Ledger 05

[Posuvné porovnání 24 pohledů](index.html) · [Windows x64](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/b5d743d5d3a8625646e2a5ea2aca29e0121453d3) · [Protokol snímků](data/pairs.csv) · [Strojově čitelná měření](data/metrics.json)

## Jak plynule se hraje

Stabilních 120–144 FPS se v nemocnici dosáhnout nepodařilo. Nejdelší snímek při focení klesl z 18,00 na 8,46 ms v mediánu tří pokusů. Při průchodu nemocnicí se do 8,33 ms vešlo 79,4 % snímků.

| Místo | Ø FPS 04 → 05 | 1% low 04 → 05 | 0,1% low 05 | P99 ms 04 → 05 | Do 8,33 ms | Do 6,94 ms | Maximum ms 05 |
|---|---:|---:|---:|---:|---:|---:|---:|
| Nemocnice | 138,59 → 137,46 | 88,79 → 90,94 | 79,40 | 10,48 → 10,39 | 79,36 % | 46,61 % | 16,63 |
| Kino | 146,97 → 147,94 | 100,42 → 102,41 | 86,80 | 9,16 → 9,05 | 98,09 % | 61,34 % | 12,31 |
| Třídírna | 153,08 → 153,16 | 100,01 → 102,70 | 87,62 | 9,02 → 8,91 | 97,78 % | 74,45 % | 14,15 |
| Kaple | 138,97 → 138,64 | 94,39 → 96,05 | 80,31 | 9,67 → 9,59 | 93,50 % | 43,07 % | 17,69 |
| Služebna | 302,46 → 302,53 | 245,67 → 242,81 | 219,60 | 4,01 → 4,01 | 100,00 % | 100,00 % | 8,87 |

## Od chodby A k sesterně

| Místo | Ø FPS 04 → 05 | 1% low 04 → 05 | 0,1% low 05 | P99 ms 04 → 05 | Do 8,33 ms | Do 6,94 ms | Maximum ms 05 |
|---|---:|---:|---:|---:|---:|---:|---:|
| Chodba A | 109,94 → 110,10 | 83,67 → 81,54 | 74,56 | 11,43 → 11,63 | 21,75 % | 0,27 % | 16,63 |
| Sesterna | 115,75 → 116,89 | 79,30 → 88,39 | 80,96 | 11,26 → 10,84 | 38,37 % | 0,82 % | 12,60 |

Při průchodu od recepce přes zdravotní záznamy jsem samostatně vyhodnotil úsek od kroku 2407 v chodbě a od kroku 2805 v sesterně. Oba názvy přebírám z herního záznamu. Jsou to krátké výřezy jedné trasy, proto má jednotlivý výkyv na 1% low místnosti větší vliv než na celou budovu.

| Pozorování v nemocnici | 04 → 05 |
|---|---:|
| Chodba A, průměr volání kreslení na snímek | 1230 → 1190 |
| Sesterna, průměr volání kreslení na snímek | 1032 → 714 |
| Špička při otevření nahrávky, kroky 3039–3046 | 13,05 → 12,35 ms |
| Špička při zavření, kroky 3103–3110 | 15,12 → 11,18 ms |
| Špička ve sprintu, kroky 2490–2601 | 12,60 → 12,75 ms |

![Průchod chodbou A a sesternou po desetinách sekundy](route.svg)

V [datech grafu](data/peaks.csv) je vždy nejdelší snímek v šesti fyzikálních krocích, pak medián ze tří průchodů. Procenta v tabulce počítám z jednotlivých snímků. V chodbě se 1% low zhoršilo o 2,13 FPS. Při sprintu okolo kroku 2513 se špička v okně 2511–2515 zkrátila z 12,46 na 12,13 ms, zatímco v okně 2598–2601 se prodloužila z 12,60 na 12,74 ms. U dveří, v okně 2748–2752, stoupla z 11,93 na 12,39 ms. Do výsledku vstupuje i jednotlivý snímek 16,63 ms v kroku 2749 třetího průchodu.

Během průchodu chodbou zůstal počet vytvořených grafických pipeline v každém z nových běhů stejný. Načasování v samostatném [výpisu GPU](data/checks/gpuC.txt.gz) ukazuje, proč je těžké dodržet 8,33 ms. V záznamu 7498 zabraly neprůhledné povrchy 4,779 ms a pět označených částí posunu SDFGI dalších 1,819 ms. V záznamu 7667 trvaly stejné části 4,040 a 1,840 ms, průhledné povrchy přidaly 0,938 ms. Zbývají další operace včetně stínů a odrazů. Čísla diagnostických snímků platí pouze uvnitř tohoto výpisu. Měření CPU a GPU z různých front se nedají sčítat.

Změna v atlasu stínů uchovává verzi již překreslené mapy, když při pokusu o přemístění světlo zůstane ve stávající pozici. Změny zdrojů a objektů vrhajících stín se dál překreslují. SDFGI používá stejné rozlišení, všechny sousedy a stejný výběr při shodě vzdáleností. Dlaždice s okrajem ve sdílené paměti zabírá 4 000 místo 16 000 bajtů.

V samostatné diagnostice 122 posunů mřížky klesl medián měřené části výpočtu vzdáleností z 0,754 na 0,675 ms. Další zkoušený přepočet souřadnic měkkých stínů nepřinesl jasnou výhodu a do EXE se nedostal. Při pauze už potomci neopakují celý reset interpolace, který provedl předek. V diagnostickém přehrání trval samotný přechod do pauzy v sesterně 3,409 → 2,118 ms. Čas zpracování pauzy je pouze část celého snímku. Diagnostické běhy s výpisy [GPU](data/checks/gpuC.txt.gz) a [pauzy](data/checks/traceD.txt) jsou oddělené od tabulek.

## Fotoaparát a ukládání

Nejdelší snímky v každém z měřených oken kolem použití spouště byly v původní verzi 18,00 / 17,70 / 19,14 ms a v aktualizaci 8,40 / 8,63 / 8,46 ms. **Medián maxima se změnil z 18,00 na 8,46 ms.** Okna měří čas snímků ve hře. Doba, než je JPEG na disku, je jiná veličina.

Vulkan uloží šest pruhů ze stejné expozice do vrstev jedné dočasné textury. Hra pak každý snímek přenese jeden pruh, obnoví JPEG v plné velikosti a zapíše ho mimo hlavní vlákno. Při nepodporovaném formátu zůstává původní synchronní cesta. Okno při běžném zavření počká na dokončení. Výslovné uložení a odevzdání případu počká na předchozí zápis. Test neověřuje násilné ukončení procesu nebo výpadek napájení.

- [Kontrola shody JPEG](data/checks/qa05_frame.txt) s referenčním čtením přesně stejného obrazu, včetně velikosti 1920 × 1080 a kvality 0,94. Při [přiřazení snímku k ID](data/checks/qa05_linked.txt) zůstala zachována i vazba.
- [Zavření okna](data/checks/qa05_close.txt), [odchod přes menu](data/checks/qa05_menu.txt) a [čekání při pauze](data/checks/qa05_leave.txt) zachovaly jeden soubor a jeden zápis. Kontrola okna vyvolává stejnou notifikaci jako zavření. Nezasílá vstupy na plochu.
- [12 rychlých změn](data/checks/qa05_saves.txt) ověřilo oddělené kopie, poslední dvě generace a obnovení zálohy po poškození hlavního souboru v dočasném profilu. [Opakování po stažení](data/checks/win5_saves.txt).
- Technické přehrání řešení čtyř spisů a kontrola archivu běžely samostatně. Test používá známé odpovědi. V [protokolech](data/cases/) jsou spoilery.

## Obraz

Porovnání vychází z 24 dvojic bezztrátových PNG při pevném kroku 60 Hz. Všechny pozice a natočení kamery v [04](data/cameras04.txt) a [05](data/cameras05.txt) souhlasí. Průměr SSIM jasu v blocích 8 × 8 je 0,9968, minimum 0,9910 u dveří v kroku 2643. Největší rozdíl v průměrném jasu byl v kroku 2499 přibližně 5,3 úrovně z 255. Oba obrazy ukazují detaily povrchu i stíny. Záběry nejsou pixelově totožné. Fotogalerie používá JPEG přímo z Godotu. Nastavení kvality a grafické podklady zůstaly zachované.

| Chodba A, 04 | Chodba A, 05 |
|---|---|
| ![Chodba před úpravou](images/04-2499.jpg) | ![Chodba po úpravě](images/05-2499.jpg) |
| ![Vstup před úpravou](images/04-2643.jpg) | ![Vstup po úpravě](images/05-2643.jpg) |
| ![Sesterna před úpravou](images/04-2912.jpg) | ![Sesterna po úpravě](images/05-2912.jpg) |

## Jednotlivé průchody

| Budova | Běh | Ø FPS 04 → 05 | 1% low 04 → 05 | GPU °C 04 → 05 | MHz 04 → 05 | GPU W 04 → 05 | GPU % 05 |
|---|---:|---:|---:|---:|---:|---:|---:|
| Nemocnice | 1 | 138,6 → 137,5 | 88,8 → 91,9 | 86,4 → 86,5 | 2318 → 2292 | 85,3 → 83,2 | 99,0 |
| Nemocnice | 2 | 136,3 → 139,4 | 87,6 → 90,9 | 86,5 → 86,4 | 2279 → 2327 | 82,7 → 86,2 | 99,0 |
| Nemocnice | 3 | 138,6 → 135,9 | 89,1 → 89,6 | 86,3 → 86,5 | 2350 → 2307 | 87,4 → 83,8 | 98,9 |
| Kino | 1 | 147,0 → 147,4 | 100,4 → 102,4 | 86,5 → 86,4 | 2313 → 2327 | 86,8 → 87,5 | 99,0 |
| Kino | 2 | 147,9 → 147,9 | 101,7 → 104,4 | 86,4 → 86,5 | 2343 → 2335 | 88,9 → 88,2 | 98,6 |
| Kino | 3 | 146,9 → 148,2 | 97,8 → 102,3 | 86,5 → 86,5 | 2325 → 2340 | 86,9 → 88,7 | 98,9 |
| Třídírna | 1 | 153,1 → 152,6 | 100,0 → 102,7 | 86,5 → 86,4 | 2332 → 2326 | 87,0 → 86,8 | 98,4 |
| Třídírna | 2 | 152,7 → 153,2 | 101,5 → 102,2 | 86,5 → 86,5 | 2338 → 2346 | 87,7 → 88,4 | 98,3 |
| Třídírna | 3 | 153,5 → 153,8 | 99,9 → 104,8 | 86,5 → 86,6 | 2341 → 2344 | 88,2 → 88,1 | 99,0 |
| Kaple | 1 | 138,3 → 138,5 | 95,3 → 96,8 | 86,6 → 86,5 | 2336 → 2330 | 88,5 → 88,0 | 99,0 |
| Kaple | 2 | 140,0 → 138,6 | 94,4 → 95,2 | 86,5 → 86,4 | 2360 → 2346 | 90,0 → 88,9 | 98,8 |
| Kaple | 3 | 139,0 → 139,3 | 92,2 → 96,1 | 86,5 → 86,6 | 2345 → 2347 | 89,3 → 89,2 | 99,0 |
| Služebna | 1 | 302,5 → 302,5 | 245,7 → 237,0 | 86,2 → 85,9 | 2430 → 2430 | 86,2 → 85,7 | 97,8 |
| Služebna | 2 | 302,5 → 301,5 | 246,6 → 242,8 | 85,3 → 85,4 | 2430 → 2430 | 84,7 → 84,6 | 98,2 |
| Služebna | 3 | 302,4 → 302,6 | 241,6 → 245,1 | 85,9 → 85,6 | 2430 → 2430 | 84,0 → 84,7 | 98,4 |

## Metoda

Windows, RTX 4060 Laptop, nativních 1920 × 1080, High, měřítko 1,0, MSAA 4×, SSR, SDFGI a prostorová mlha. VSync a limit snímků jsou při testu vypnuté. V každé dvojici se mění EXE a PCK, opakují se stejné kódy a stejné vstupy, fyzika 60 Hz. Dvojice běží v pořadí 04/05, 05/04, 04/05. Měřil se čas mezi celými snímky, první neúplný interval se vynechal. U nemocnice trvá pohyb 52 sekund, v dalších budovách 23 sekund. Úseky zahrnují otočení, interakce, světelné efekty a pohyb v produkčních kolizích. Všechny profily byly dočasné. FPS bylo vypočteno jako 1 000 děleno průměrným časem v ms. 1% a 0,1% low berou průměr nejpomalejšího procenta či promile zaokrouhleného nahoru. Souhrny uvádějí mediány tří běhů, sloupec maxima nejhorší jednotlivý snímek. Podíl pod limitem používá 8,33 a 6,94 ms.

Při prvním kole probíhalo automatické přebalování Gitu (22.03–22.11 místního času). Zasáhlo i začátek druhé dvojice nemocnice. Celé první kolo včetně služebny a ovládání i druhá dvojice nemocnice byly před vyhodnocením nahrazeny novými běhy obou verzí. [Vyřazená data](data/excluded/) zahrnují i zaznamenanou prodlevu 109,94 ms v kroku 51. Žádné jednotlivé pomalé snímky uvnitř započtených běhů nebyly odstraněny. Rozdíly při dlouhé zátěži ovlivňuje i takt a teplota notebooku.

[Průchody](data/frames/) · [Události fotoaparátu a odběrů](data/events/) · [Kontroly](data/checks/) · [Soubory Windows](../data/windows.json)

Původní EXE a PCK jsou z Ledger 04. Zdroj 05 je `6e6fc47c6c7bbe1ce2165d2b21e224f9658f796f`. Kód trasy a ovladače jsou v repozitáři pod `tools/latency`. Sestavení popisuje `tools/engine/README.md`.
