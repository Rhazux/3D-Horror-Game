---
title: Chodba A a otevírání důkazů · High R5
date: 2026-12-15
tags: [vykon, testy, vyvoj]
---
# Odložené spisy · 0.18-dev Ledger 05 · High R5

[Windows ZIP](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/0f78794e9fd43f3817e4a9dece07e6fe07f00c31) · [Galerie](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/94cdb59a607dda3029635ffa2030fbaade1a9274) · [Data a postup](../../docs/atlas-0.18/high-r5/README.md)

Při otočce za běhu v chodbě A vyšel průměr 126,7 → 127,0 FPS a 1% low 102,3 → 100,4 FPS. Do 8,33 ms se v R5 vešlo 72,6 % snímků otočky. Stabilních 120–144 FPS se zatím nepodařilo dosáhnout.

![Otočka v nemocnici](../../docs/atlas-0.18/high-r5/images/hospital-R5-2521.jpg)

## Co se děje při otočce

Diagnostika ukázala, že vykreslení neprůhledných povrchů zabírá zhruba 3,1 ms ze 7 ms na grafické kartě. Při posunu mřížky nepřímého světla navíc vzniká krátká dávka práce. Přesun nezměněných dat o zakrytí lze připravit předem, i když se pohne rekvizita. Výpočet nových buněk a přepočet pohybujícího se povrchu vychází z živé scény. Změna směru může přípravu zahodit. Při dalším ladění porovnej záznamy okolo kroku 2522 včetně předchozích snímků. Nepoužívej nižší vzorkování stínů ani změnu měřítka.

| Trasa | Průměr FPS R4 → R5 | 1% low R4 → R5 | P99 R5 (ms) | Maximum R5 (ms) | Do 8,33 ms v R5 |
| --- | ---: | ---: | ---: | ---: | ---: |
| Nemocnice sv. Anny | 156,3 → 156,8 | 109,9 → 110,0 | 8,67 | 13,52 | 97,9 % |
| Chodba A | 131,7 → 132,3 | 105,1 → 103,0 | 9,32 | 10,16 | 85,4 % |
| Otočka za běhu | 126,7 → 127,0 | 102,3 → 100,4 | 9,82 | 10,16 | 72,6 % |
| Sesterna | 136,9 → 136,9 | 105,5 → 108,8 | 8,77 | 10,15 | 97,4 % |
| Kaple | 159,1 → 158,8 | 110,5 → 117,9 | 7,98 | 11,79 | 99,6 % |
| Třídírna | 172,9 → 172,2 | 121,4 → 120,6 | 7,37 | 64,29 | 99,8 % |
| Kino | 167,4 → 166,5 | 123,4 → 130,3 | 7,32 | 9,93 | 99,9 % |

| Krok ±2 | Nejdelší snímek R4 → R5 (ms) | Maximum GPU R4 → R5 (ms) |
| --- | ---: | ---: |
| 2522 | 9,41 → 9,78 | 9,16 → 8,99 |
| 2543 | 8,13 → 8,22 | 6,95 → 7,09 |
| 2555 | 9,75 → 9,67 | 6,91 → 7,00 |
| 2569 | 10,12 → 10,02 | 8,02 → 8,12 |
| 2600 | 9,56 → 9,68 | 8,61 → 8,51 |

U každého bodu porovnáváme pět kroků fyziky. Obě maxima počítáme nezávisle, protože hodnoty grafické karty se mohou hlásit se zpožděním. Od času snímku nelze jednoduše odečíst číslo GPU a zbytek připsat procesoru.

### Která část otočky je nejtěžší

| Pohled podél chodby A · krok 2499 | Pohled zpět k recepci · krok 2550 |
| --- | --- |
| ![Chodba A](../../docs/atlas-0.18/high-r5/images/hospital-R5-2499.jpg) | ![Zpět k recepci](../../docs/atlas-0.18/high-r5/images/hospital-R5-2550.jpg) |

| Kroky při otočce | Snímky nad 8,33 ms / celkem R4 | Totéž v R5 | Objekty R5 | Volání kreslení R5 | Trojúhelníky R5 | GPU R5 (ms) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 2490–2519 | 86 / 182 | 93 / 180 | 1845 | 1162 | 1457861 | 7,74 |
| 2520–2534 | 18 / 98 | 28 / 96 | 1568 | 915 | 1258944 | 7,14 |
| 2535–2564 | 7 / 206 | 5 / 201 | 1178 | 593 | 940935 | 6,84 |
| 2565–2579 | 23 / 97 | 29 / 95 | 1662 | 1069 | 1373805 | 7,22 |
| 2580–2601 | 32 / 140 | 55 / 136 | 1771 | 1162 | 1490301 | 7,42 |

Tady sčítáme snímky všech tří jízd v daném úseku. Počty objektů, volání a trojúhelníků a čas GPU jsou průměry za snímek. Úvodní půlsekunda je v R5 nejdražší. Při pohledu podél chodby vykreslíme průměrně 1 845 objektů. Při otočení zpět ke kostkované recepci klesne průměr na 1 178. V první půlsekundě překračuje časový limit 93 ze 180 snímků a ve střední půlsekundě 5 z 201. Opačný směr má také méně trojúhelníků a volání kreslení. Počítadlo grafických pipeline se uvnitř otočky ani jednou nezměnilo. Pro další test rozděl čas vykreslování pohledu podél chodby mezi povrchy a stíny. Samotný počet objektů nedokazuje příčinu každého zaseknutí.

Průměrné takty GPU během tří průchodů nemocnicí byly v R4 2414 / 2317 / 2323 MHz a v R5 2372 / 2347 / 2321 MHz. Teploty ve stejném pořadí byly 84,1 / 86,5 / 86,4 °C a 86,2 / 86,4 / 86,5 °C. Malé rozdíly v FPS proto nelze připsat jen změně kódu.

Nejdelší snímek R4 zaznamenala trasa Třídírna · krok 666 · 106,50 ms. V R5 to byla trasa Třídírna · krok 98 · 64,29 ms. Všechna maxima zůstala v měření. Krátký čas GPU u dlouhého snímku sám o sobě neurčuje příčinu čekání. V hlavním měření R5 trval nejdelší snímek u vstupních dveří třídírny postupně 21,60, 64,29 a 19,83 ms. Ve dvou dodatečných dvojicích jízd s novým profilem jsme porovnali kroky 90 až 105. Při prázdné mezipaměti trval nejdelší snímek 11,93 a 19,40 ms. Po přenesení pouze složek vulkan a shader_cache z předchozí jízdy do nového profilu to bylo 7,08 a 7,20 ms. Čas vykreslování na procesoru v tomto okně klesl z maxim 10,21 a 17,08 ms na 1,57 a 2,40 ms. Čas GPU zůstal pod 5,73 ms a počítadlo grafických pipeline se uvnitř okna nezměnilo. Pořadí běhů bylo vždy stejné. Výsledek ukazuje souvislost s prvním použitím, samotnou kompilaci shaderů jako příčinu nepotvrzuje. Tyto čtyři jízdy se do hlavního srovnání nezapočítávají. [Záznam maxim](../../docs/atlas-0.18/high-r5/data/maxima.csv)

## Otevírání důkazů

Při otevření prvního dokumentu v nemocnici se nejdelší snímek změnil z 10,58 na 7,75 ms. V kapli vyšlo 10,22 → 7,72 ms a u přehrávače AP-2 na sesterně 11,34 → 9,45 ms. Jde o mediány tří jízd na každé verzi.

| Otevření | Krok | Špička R4 → R5 (ms) | Tři špičky R5 (ms) |
| --- | ---: | ---: | ---: |
| Nemocnice · dokument | 1371 | 10,58 → 7,75 | 7,18 / 7,80 / 7,75 |
| Nemocnice · stopa | 1588 | 11,43 → 10,29 | 9,98 / 10,29 / 10,30 |
| Sesterna · přehrávač AP-2 | 3042 | 11,34 → 9,45 | 9,70 / 9,45 / 8,77 |
| Kaple · dokument | 820 | 10,22 → 7,72 | 7,72 / 9,07 / 7,57 |
| Třídírna · dokument | 939 | 10,58 → 7,53 | 7,65 / 7,53 / 7,13 |
| Kino · dokument | 1166 | 10,79 → 7,71 | 8,24 / 7,51 / 7,71 |

V 18 otevřeních na každé verzi překročilo 8,33 ms v R4 celkem 35 z 322 snímků (10,9 %). V R5 jich bylo 9 z 338 (2,7 %). U prvního dokumentu nemocnice, třídírny a kina se do limitu vešly všechny tři pokusy. Tři delší snímky zůstaly u druhého nálezu v nemocnici, pět u AP-2 a jeden v kapli. Doba od začátku měřeného okna do viditelnosti stránky se u druhého nálezu v nemocnici prodloužila z 39,5 na 50,0 ms.

U nálezu v kapli původně v jednom snímku vznikla prodleva před pozastavením scény a pak se při sestavování celé stránky objevila druhá špička. Při samostatném měření trvala stavba stránky 6,6 ms. V R5 si kopii spisu přebírá fond vláken, při pozastavení sdílíme průchod stromem s resetem interpolace. Deník sestavuje seznam a detail postupně. V hotové stránce se nic nepřekresluje navíc. V rozpracovaném přechodu je zakázaný vstup do nabídky pauzy. Za cenu menších špiček se může deník ukázat o několik ms později. AP-2 připraví prvky přehrávače během načítání scény.

Do měření zahrnujeme sedm kroků fyziky kolem otevření. Délku nejpomalejšího snímku měříme odděleně od čekání na zobrazení deníku. [Jednotlivé přechody](../../docs/atlas-0.18/high-r5/data/openings.json)

## Ověření

Na RTX 4060 Laptop proběhlo 24 měření v nativním 1920 × 1080 High. Každou mapu jsme projeli třikrát v R4 a třikrát v R5. Porovnali jsme 48 dvojic ze stejných kamer. Po stažení prošla kontrola 26 souborů, čtyři automatická vyšetřování s výsledkem 2/2 včetně archivu, tři kontroly focení a zápisu a tři otevření při současném pokusu vyvolat pauzu. U 48 párů kontrolních pohledů byla stejná kamera a medián SSIM jasu vyšel 0,99770 v nemocnici a 0,99976 v kapli. Porovnání platí jen pro zachycené pohledy.

- Změny rendereru [45852b828](https://github.com/Rhazux/3D-Horror-Game/tree/45852b828069913ce1a1e20077b95aefb806b616/tools/engine). F5 používá vlastní renderer editoru. Měřené chování je ve Windows EXE R5.
- V balíčku se mezi R4 a R5 liší jen tři skripty pro spis, deník a přehrávač. Kontrola ověřila všech 1 362 položek. Zachována původní nemocnice, případy i formát profilů.
- SHA-256 staženého ZIPu je `4155aa92117258b6c9cc65cc185c91691872dcfed6a5d60dadcf56aebc3b72f0`.
- Výsledky přepočítá `python -B tools/latency/field_01809/verify.py`. Pro kontrolu adres osvětlení a voleb buněk spusť `grid_checks.py` ze stejné složky.

[[technika/vykon|Výkon]] · [[technika/testy|Testy]] · [[technika/graphify|Graphify]] · [[vyvoj/denik-vyvoje|Vývojový deník]] · [[vyvoj/stav-0-18-r4|Předchozí srovnání]]
