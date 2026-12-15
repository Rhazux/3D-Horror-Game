---
title: Chodba A a snímek v kapli · High R3
date: 2026-12-15
tags: [vykon, testy, vyvoj]
---
# Odložené spisy · 0.18-dev Ledger 05 · High R3

[Windows ZIP](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/f9572706c6575c6e147e06e259b5a7e055b47038) · [Galerie](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/0dcfb4166f1e27c366c895f548b47b2393323467) · [Data a postup](../../docs/atlas-0.18/high-r3/README.md)

V chodbě A se 1% low změnilo z 96,7 na 99,3 FPS. Při otočce za běhu se průměr zvýšil z 121,2 na 125,0 FPS a 1% low z 93,1 na 98,0 FPS. Do 8,33 ms se při otočce vešlo 66,5 % snímků. Cíl stabilních 120–144 FPS zůstává otevřený.

![Krok 2521 v nemocnici](../../docs/atlas-0.18/high-r3/images/R3-2521.jpg)

## Co se změnilo

Natočení vzorků měkkého stínu pro bodové světlo se počítá jednou na osvětlený bod. Při posunu mřížky SDFGI přesunuje grafika souběžně 16 složek historie. Osm okolních sond může sdílet dva čtené texely, pouze pokud se shodují jejich souřadnice. Prázdné bloky mají plnou viditelnost. V zaplněných blocích se práce dělí po jednotlivých osminách prostoru.

Když se při pádu změní poloha rekvizity, původní předvýpočet už neodpovídá scéně. V chodbě se to během diagnostiky stalo dvakrát. R3 nadále počítá se skutečnou polohou objektu. Část propadů tak zůstává. První pokus o úpravu řazení sousedů při shodě vzdáleností pozměnil jas sesterny. Vyřadili jsme jej. Upravený postup prošel porovnáním z 24 totožných kamer.

## Výsledky

| Místo | Ø FPS R2.1 → R3 | 1% low R2.1 → R3 | P99 R3 (ms) | Maximum R3 (ms) | Do 8,33 ms | Do 6,94 ms |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Nemocnice sv. Anny | 153,0 → 156,7 | 103,2 → 105,1 | 8,97 | 21,93 | 96,8 % | 75,3 % |
| ↳ Chodba A | 126,1 → 131,1 | 96,7 → 99,3 | 9,59 | 10,99 | 81,8 % | 21,9 % |
| ↳ Otočka za běhu | 121,2 → 125,0 | 93,1 → 98,0 | 10,08 | 10,99 | 66,5 % | 5,6 % |
| ↳ Sesterna | 133,6 → 138,5 | 99,6 → 101,3 | 9,35 | 11,94 | 96,4 % | 39,6 % |
| ↳ Dveře v chodbě | 132,2 → 139,2 | 108,7 → 111,8 | 8,64 | 9,84 | 98,3 % | 42,3 % |
| Kaple | 157,3 → 158,4 | 106,0 → 105,7 | 8,73 | 16,23 | 98,3 % | 85,6 % |
| Třídírna | 170,0 → 172,8 | 113,3 → 118,9 | 7,99 | 10,31 | 99,5 % | 96,3 % |
| Kino | 162,4 → 164,8 | 111,1 → 115,7 | 8,05 | 15,65 | 99,3 % | 93,6 % |

Na RTX 4060 Laptop proběhly tři nové jízdy R3 v každé mapě na 1920 × 1080 High. V nemocnici se mezi nimi vystřídaly i tři kontrolní jízdy R2.1. Ostatní srovnání vycházejí ze starších měření R2.1. Zvlášť jsme porovnali 24 stejných pohledů. Po stažení prošla kontrola 24 souborů, čtyři automatická vyšetřování s výsledkem 2/2 včetně archivu a tři kontroly focení a zápisu. Maximum zahrnuje nejdelší snímek ze všech tří jízd. Ostatní hodnoty jsou mediány.

## Kaple

Ve starším průchodu kaplí trval snímek 48,308 ms. Hra zrovna zpracovávala chůzi před první interakcí. Při třech nových průchodech trval nejdelší snímek v krocích 755–762 6,948 ms. Původní záznam nestačí k určení přesného místa čekání. Při rychlém otočení o 109,5° v kroku 775 vzrostl počet vykreslených objektů přibližně z 910 na 2030. Tento propad nastal o čtvrt sekundy později. V jednom opakování se prostorový přehrávač potrubí ukončil přesně v kroku 760 bez prodlevy. První interakce začíná později. Při opakování delší špičky je potřeba zachytit časovou osu CPU včetně čekání ve chvíli předání snímku. [Podrobné záznamy](../../docs/atlas-0.18/high-r3/data/chapel.json)

## Zdroj a kontrola

- Změny rendereru [4b82943b9](https://github.com/Rhazux/3D-Horror-Game/tree/4b82943b9e4ed8ba8857588d565c3a79c29f3a1d/tools/engine). Editor 4.7.2 po F5 používá vlastní renderer. Měřené chování je ve Windows EXE R3.
- Hra používá stejný PCK jako v R2.1. Data případů, profily, nastavení i původní nemocnice jsou zachované.
- SHA-256 staženého ZIPu je `7a536efd395412fd8bb1c2d71286ad060b76d0e10f8500dd6bb39171420184a9`.
- Výsledky se dají přepočítat příkazem `python -B tools/latency/field_01807/verify.py`. Pro kontrolu sousedů a projekcí spusť `grid_checks.py` ve stejné složce.

[[technika/vykon|Výkon]] · [[technika/testy|Testy]] · [[technika/graphify|Graphify]] · [[vyvoj/denik-vyvoje|Vývojový deník]] · [[vyvoj/stav-0-18-r2|Předchozí srovnání]]
