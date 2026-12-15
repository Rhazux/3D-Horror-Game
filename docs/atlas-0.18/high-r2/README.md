# Odložené spisy · 0.18-dev Ledger 05 · High R2.1

[**Windows x64**](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/660812740757d0ba120479968f05a60bb044cc22) · [Porovnat 24 pohledů a projít graf](index.html) · [Data všech měření](data/metrics.json) · [Konfigurace a telemetrie](data/runs.json)

## Chodba A

V chodbě se do rozpočtu pro 120 FPS vešlo 31,3 → 82,3 % snímků. Při otočce za běhu byla hodnota 1% low 86,5 → 95,2 FPS. **Stabilních 120–144 FPS se v nemocnici dosáhnout nepodařilo.** Tabulka uvádí u každé verze medián tří jízd. R2 v souborech označuje finální R2.1. Poslední dva sloupce ukazují, jaká část snímků R2.1 splnila příslušnou hranici.

| Místo | Ø FPS 05 → R2.1 | 1% low 05 → R2.1 | 0,1% low R2.1 | P99 ms 05 → R2.1 | Do 8,33 ms | Do 6,94 ms |
|---|---:|---:|---:|---:|---:|---:|
| Chodba A | 113,83 → 130,31 | 88,68 → 95,30 | 92,47 | 11,00 → 9,87 | 82,3 % | 18,9 % |
| Otočka při sprintu | 109,53 → 125,20 | 86,49 → 95,21 | 94,82 | 11,27 → 10,06 | 66,9 % | 6,4 % |
| Dveře v chodbě | 118,77 → 137,75 | 94,44 → 110,73 | 100,51 | 10,02 → 8,45 | 98,7 % | 36,1 % |
| Sesterna | 120,83 → 136,91 | 88,83 → 101,31 | 92,34 | 10,61 → 9,47 | 96,1 % | 32,5 % |
| Nemocnice | 142,41 → 155,18 | 93,41 → 103,76 | 92,20 | 10,07 → 8,98 | 96,7 % | 73,1 % |
| Kaple | 140,66 → 157,28 | 98,62 → 106,02 | 83,82 | 9,42 → 8,77 | 98,3 % | 83,7 % |
| Třídírna | 155,62 → 170,02 | 107,06 → 113,26 | 97,61 | 8,76 → 8,20 | 99,3 % | 94,8 % |
| Kino | 151,07 → 162,38 | 105,07 → 111,12 | 97,36 | 8,75 → 8,39 | 99,0 % | 90,3 % |

![Nejdelší snímky v jednotlivých úsecích chodby](route.svg)

Na vodorovné ose je čas od vstupu do chodby. Každý bod ukazuje medián nejdelšího snímku ze tří jízd v daném čtvrtsekundovém intervalu. Poslední interval končí vstupem do sesterny. Otočka pokrývá kroky 2490 až 2601, úsek dveří zahrnuje akci `door` v chodbě. V celé chodbě činil průměrný čas GPU 8,12 → 7,06 ms a u jeho nejpomalejšího procenta 10,51 → 9,52 ms. Doba GPU a celý interval mezi snímky jsou různé veličiny.

## Jak často se výsledek opakoval

| Místo | 1% low v 05 · běh 1 / 2 / 3 | 1% low v R2.1 · běh 1 / 2 / 3 | Nejhorší snímek 05 → R2.1 v ms |
|---|---:|---:|---:|
| Chodba A | 88,7 / 85,6 / 88,9 | 95,3 / 101,8 / 95,0 | 12,54 → 11,09 |
| Otočka při sprintu | 86,5 / 82,7 / 88,7 | 94,0 / 99,7 / 95,2 | 12,54 → 11,09 |
| Dveře v chodbě | 95,9 / 94,4 / 92,3 | 112,0 / 110,7 / 109,9 | 11,09 → 10,13 |
| Sesterna | 84,6 / 88,8 / 90,9 | 101,3 / 105,0 / 96,8 | 14,18 → 11,63 |
| Nemocnice | 93,4 / 92,1 / 95,1 | 103,8 / 107,1 / 101,3 | 14,51 → 12,17 |
| Kaple | 99,1 / 98,6 / 98,3 | 93,4 / 106,6 / 106,0 | 13,70 → 48,31 |
| Třídírna | 107,1 / 106,7 / 107,8 | 115,2 / 113,3 / 112,1 | 12,84 → 11,50 |
| Kino | 102,4 / 105,1 / 106,4 | 110,2 / 112,4 / 111,1 | 13,90 → 13,83 |

V kapli ve stejném úseku první interakce kleslo maximum ze tří jízd z 27,616 / 25,678 / 18,931 ms v meziverzi R2 na 8,368 / 6,611 / 6,740 ms v R2.1. V první jízdě R2.1 se jinde při chůzi objevil snímek 48,308 ms. Zůstal ve výsledcích.

### Zápis mezipaměti Vulkanu v kapli

V kroku 788 třetí jízdy R2 se prodleva sešla se zápisem mezipaměti o velikosti 33 202 118 bajtů ve 13,144 s. S již uloženou mezipamětí trval nejdelší snímek v krocích 781–802 pouze 6,995 a 6,693 ms. Při zkoušce se zvýšením intervalu na 64 MiB to bylo 6,647 ms i v čistém profilu. Proto má R2.1 tento interval přímo v enginu. V dlouhé relaci se objem může znovu naplnit. Při běžném ukončení se zbývající data zapíšou. Ukládání případů je nezávislé.

U kroku 760 první jízdy R2.1 činil čas GPU 5,479 ms. Důvod delšího intervalu hry v tomto snímku se nepodařilo prokázat. [Měření úseku a kontrolní běhy](data/pipeline.json) · [Příprava osvětlení při diagnostické jízdě](data/sdfgi-check.json)

[Nejdelší snímky ve všech jízdách](data/peaks.csv) · [Přesné časy a snímky](data/runs.json)

### Kontrolní série v nemocnici

V hlavním srovnání čtyř map se mezi původní a poslední sérií lišil takt GPU (2392,8 → 2430,0 MHz) i teplota (86,4 → 83,8 °C). První dva průchody R2.1 proběhly před přerušením. Nedokončenou jízdu kina bez výsledku nahradila celá jízda v čistém profilu. Pro kontrolu jsme na stejném notebooku dodatečně vystřídali obě verze po dvojicích v pořadí 05/R2.1, R2.1/05 a 05/R2.1. Každý průchod začal ve vlastním profilu. Výsledky šesti jízd jsou tady zvlášť.

Ve druhé sérii činil medián průměrných taktů GPU 2348,1 → 2364,1 MHz, teplot 86,5 → 86,3 °C a příkonu 88,3 → 91,5 W. V chodbě A vyšlo 1% low 86,7 → 93,4 FPS. Nejdelší procento snímků při otočce trvalo v R2.1 průměrně 10,88 ms. Na 120 FPS připadá 8,33 ms.

| Úsek | Průměr 05 → R2.1 | 1% low 05 → R2.1 | Tři 1% low 05 | Tři 1% low R2.1 | P99 v ms 05 → R2.1 |
|---|---:|---:|---:|---:|---:|
| Chodba A | 113,0 → 126,3 | 86,7 → 93,4 | 89,6 / 86,7 / 84,7 | 95,1 / 93,4 / 92,8 | 11,04 → 10,27 |
| Otočka při sprintu | 108,3 → 120,7 | 84,1 → 91,9 | 85,8 / 84,1 / 80,2 | 93,8 / 91,5 / 91,9 | 11,48 → 10,51 |
| Dveře v chodbě | 119,1 → 133,4 | 96,5 → 107,9 | 98,5 / 96,5 / 90,9 | 105,1 / 109,6 / 107,9 | 9,72 → 8,71 |
| Sesterna | 120,0 → 132,2 | 88,7 → 97,6 | 93,0 / 88,7 / 87,6 | 97,6 / 97,7 / 96,9 | 10,76 → 9,82 |
| Nemocnice | 140,7 → 152,1 | 93,9 → 100,9 | 97,0 / 93,9 / 89,1 | 100,9 / 101,2 / 100,7 | 10,17 → 9,29 |

[Data šesti kontrolních jízd](data/pairs/runs.json) · [Výpočet FPS včetně snímků pod 120 FPS](data/pairs/metrics.json)

### Kde se ještě zadrhne pohyb

Na první otočce směrem k vozíku, v krocích 2510 až 2529, trvaly nejhorší snímky v hlavní sérii 12,14 / 12,54 / 11,24 ms v původní verzi a 11,09 / 10,10 / 10,55 ms v R2.1. [Stejná poloha před úpravou](images/05-2521.jpg) · [Po úpravě](images/R2-2521.jpg). Při rychlé změně výhledu na celou chodbu zůstává náročné současné vykreslení povrchů, světel a posun mřížky SDFGI. Čas GPU pro nejpomalejší procento v otočce klesl z 10,88 na 9,77 ms. Přesné rozdělení nákladů jednotlivých průchodů vyžaduje samostatný GPU záznam.

## Co se změnilo

U bodových a kuželových světel vyřadí shader nulový příspěvek dříve. Filtry PCF a PCSS používají stále všechny vzorky, původní rozložení bodů a původní měkkost stínu. V optimalizovaných variantách může překladač rozvinout smyčky. U atlasu s jedinou úrovní se čte přímo tato úroveň.

Při chůzi hra zkusí ve dvou snímcích před posunem světelné mřížky připravit vzdálenosti k povrchům a zastínění. Dělá to pouze tehdy, když zrovna žádná úroveň mřížky nevyžaduje skutečný posun. Při posunu ověří plochy, jejich polohu i stav částic. Při změně použije plný výpočet. Barva a emise ploch se vzorkují znovu. Během diagnostické jízdy po chodbě využila 12× oba kroky, 1× jen vzdálenosti a 3× celý původní postup. Diagnostické výpisy jsou ve finálním EXE vypnuté.

## Obraz

Nativní 1920 × 1080, High, měřítko 1,0, zorné pole 75°, MSAA 4×, SSR, prostorová mlha a SDFGI. Herní balík PCK je po bajtech shodný s Ledger 05. Ve všech 24 dvojicích souhlasila pozice i orientace kamery podle záznamu. Medián SSIM jasu přes bloky 8 × 8 byl 0,99907, minimum 0,99583 na recepci v kroku 684. Při pohledu z recepce vzrostl průměrný jas z 24,71 na 25,66 na škále 0–255. Při otočce v chodbě A (krok 2521) se změnil z 75,09 na 75,00. V chodbě a sesterně zůstaly měkké okraje stínů, odrazy na podlaze i světlo baterky. Jsou tu malé rozdíly v jasu. Kontrola nepokrývá každý možný pohled ani průběh všech bouřek.

[Záznamy kamer 05](data/cameras05.txt) · [R2.1](data/camerasR2.txt) · [Hodnoty a SHA-256 původních PNG](data/pairs.csv). V galerii jsou přímé JPEG z toho samého snímku. Sada 05 pochází z ověření původního EXE, pro R2.1 vznikla nová sada se stejnou trasou, ovladačem a pevným krokem 60 Hz. Snímání obrazu proběhlo odděleně od měření.

## Jak měření zopakovat

Windows x64, Vulkan Forward+, GeForce RTX 4060 Laptop GPU, napájení ze sítě, bez VSync a bez limitu FPS. Každá verze absolvovala tři průchody po každé mapě, celkem 110 893 měřených intervalů. V prvních 24 jízdách se střídala verze 05 s meziverzí R2. Po odhalení zadrhnutí v kapli jsme znovu změřili všechny čtyři mapy, každou třikrát s finální R2.1. Srovnání používá 12 původních jízd verze 05 a 12 nových jízd R2.1. Pořadí map se měnilo. [Původní zkouška včetně meziverze](data/pilot.json) zůstává k dispozici. Každý proces běžel ve vlastním dočasném profilu a na oddělené ploše Windows. Systémová mezipaměť ovladače se mezi jízdami nemaže. Čas GPU, frekvence, teploty a zatížení jsou uložené u každé jízdy. Výsledek platí pro tento notebook a tyto trasy.

1. Použij [původní EXE](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/b5d743d5d3a8625646e2a5ea2aca29e0121453d3) a [R2.1](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/660812740757d0ba120479968f05a60bb044cc22). Vždy rozbal do samostatné testovací složky. Profil nastav jen pro příslušný proces včetně APPDATA a LOCALAPPDATA.
2. V repozitáři najdi `tools/latency/frame_stability/routes_154.gd`. Do testovacího override.cfg přidej pod `[autoload]` položku `AstraTest="*C:/QA/routes_154.gd"` s cestou ke kopii tohoto souboru. Do výstupní složky ulož trasu z `docs/atlas-0.17/data/frames/path0.json` jako `walk.json`. Čísla 0 až 3 postupně označují nemocnici, kino, třídírnu a kapli. Kódy jsou v runs.json.
3. Spusť například `Odlozene-spisy.exe --windowed --borderless --screen 0 --position 0,0 -- --primary-borderless --data-dir=C:/QA/profile --out=C:/QA/out --solve=N113-AAA8T-A`. Ovladač přehrává směr pohledu, pohyb, interakce a klávesy ve skutečné mapě. Simulace používá 60 kroků za sekundu. Nemocnice trvá 52 sekund a zbývající trasy 23 sekund.
4. Výsledky přepočítáš příkazem `python tools/latency/field_01806/report.py docs/atlas-0.18/high-r2/data`. Pro každou jízdu vynech první interval přes hranici přípravy. Další intervaly včetně propadů zůstávají. Průměrné FPS se rovnají 1000 děleno průměrnou délkou snímku v ms. 1% low používá průměrnou délku nejpomalejšího procenta, počet zaokrouhlený nahoru. P99 je 99. percentil délky snímku. Měří se intervaly herní smyčky, nikoliv snímky fyzicky zobrazené panelem.
5. [Kontrola případů](data/cases.json) používá po rozbalení staženého ZIPu automatizovaný průchod přes `tools/latency/field_018/matrix.gd`. Ve všech čtyřech případech se ověřilo skóre 2/2 a zápis do archivu. Dále prošlo uložení snímku, uložení spisu a zavření při zápisu fotografie. Jde o technickou kontrolu.

Zdroj vykreslování [`a062a5577`](https://github.com/Rhazux/3D-Horror-Game/tree/a062a5577148c0c5927e48ba894f9da1f918eea3/tools/engine) · [Soubory Windows](../data/windows.json) · [Předchozí srovnání Ledger 05](../ledger05/README.md)

## Kontrola dat v repozitáři

Spusť `python -B tools/latency/field_01806/verify.py`. Skript ověří všech 30 dokončených jízd, časy podle časových značek, binární verze, shodu kamer i zápis výsledků čtyř automatických případů. Vstupy z testů jsou součástí repozitáře.
