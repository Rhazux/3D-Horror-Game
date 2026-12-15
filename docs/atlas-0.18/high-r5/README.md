# Odložené spisy · 0.18-dev Ledger 05 · High R5

[**Windows x64**](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/0f78794e9fd43f3817e4a9dece07e6fe07f00c31) · [Galerie 48 dvojic](index.html) · [Časy snímků](data/metrics.json) · [Podmínky](data/runs.json) · [Otevírání důkazů](data/openings.json)

## Otočka v chodbě A

Při otočce za běhu v chodbě A vyšel průměr 126,7 → 127,0 FPS a 1% low 102,3 → 100,4 FPS. Do 8,33 ms se v R5 vešlo 72,6 % snímků otočky. Stabilních 120–144 FPS se zatím nepodařilo dosáhnout.

![Otočka při běhu v původní nemocnici](images/hospital-R5-2521.jpg)

| Trasa | Průměr FPS R4 → R5 | 1% low R4 → R5 | P99 R5 (ms) | Maximum R5 (ms) | Do 8,33 ms v R5 |
| --- | ---: | ---: | ---: | ---: | ---: |
| Nemocnice sv. Anny | 156,3 → 156,8 | 109,9 → 110,0 | 8,67 | 13,52 | 97,9 % |
| Chodba A | 131,7 → 132,3 | 105,1 → 103,0 | 9,32 | 10,16 | 85,4 % |
| Otočka za běhu | 126,7 → 127,0 | 102,3 → 100,4 | 9,82 | 10,16 | 72,6 % |
| Sesterna | 136,9 → 136,9 | 105,5 → 108,8 | 8,77 | 10,15 | 97,4 % |
| Kaple | 159,1 → 158,8 | 110,5 → 117,9 | 7,98 | 11,79 | 99,6 % |
| Třídírna | 172,9 → 172,2 | 121,4 → 120,6 | 7,37 | 64,29 | 99,8 % |
| Kino | 167,4 → 166,5 | 123,4 → 130,3 | 7,32 | 9,93 | 99,9 % |

Průměrné takty GPU během tří průchodů nemocnicí byly v R4 2414 / 2317 / 2323 MHz a v R5 2372 / 2347 / 2321 MHz. Teploty ve stejném pořadí byly 84,1 / 86,5 / 86,4 °C a 86,2 / 86,4 / 86,5 °C. Malé rozdíly v FPS proto nelze připsat jen změně kódu.

### Pět míst, kde otočka zpomaluje

| Krok ±2 | Nejdelší snímek R4 → R5 (ms) | Maximum GPU R4 → R5 (ms) |
| --- | ---: | ---: |
| 2522 | 9,41 → 9,78 | 9,16 → 8,99 |
| 2543 | 8,13 → 8,22 | 6,95 → 7,09 |
| 2555 | 9,75 → 9,67 | 6,91 → 7,00 |
| 2569 | 10,12 → 10,02 | 8,02 → 8,12 |
| 2600 | 9,56 → 9,68 | 8,61 → 8,51 |

U každého bodu porovnáváme pět kroků fyziky. Obě maxima počítáme nezávisle, protože hodnoty grafické karty se mohou hlásit se zpožděním. Od času snímku nelze jednoduše odečíst číslo GPU a zbytek připsat procesoru. [Okna měření a takty při otočce](data/turn.json)

Při změně směru se s pohledem posouvá i mřížka pro nepřímé osvětlení. Když se v ní pohne předmět, R5 může předem přesunout nezměněný překryv předchozích dat. Pro nově odkrytou část proběhne výpočet nad aktuální scénou. Při změně směru posunu nebo jiné kaskádě se připravená data zahodí. Grafická karta sdílí světelné koeficienty sousedních bodů a při hledání nejbližšího povrchu přenáší obsazení osmi buněk společně.

Nejdelší snímek R4 zaznamenala trasa Třídírna · krok 666 · 106,50 ms. V R5 to byla trasa Třídírna · krok 98 · 64,29 ms. Všechna maxima zůstala v měření. Krátký čas GPU u dlouhého snímku sám o sobě neurčuje příčinu čekání. [Údaje pro všech 24 jízd a šest otoček](data/maxima.csv)

### Vstup do třídírny při prvním spuštění

V hlavním měření R5 trval nejdelší snímek u vstupních dveří třídírny postupně 21,60, 64,29 a 19,83 ms. Ve dvou dodatečných dvojicích jízd s novým profilem jsme porovnali kroky 90 až 105. Při prázdné mezipaměti trval nejdelší snímek 11,93 a 19,40 ms. Po přenesení pouze složek vulkan a shader_cache z předchozí jízdy do nového profilu to bylo 7,08 a 7,20 ms. Čas vykreslování na procesoru v tomto okně klesl z maxim 10,21 a 17,08 ms na 1,57 a 2,40 ms. Čas GPU zůstal pod 5,73 ms a počítadlo grafických pipeline se uvnitř okna nezměnilo. Pořadí běhů bylo vždy stejné. Výsledek ukazuje souvislost s prvním použitím, samotnou kompilaci shaderů jako příčinu nepotvrzuje. Tyto čtyři jízdy se do hlavního srovnání nezapočítávají. [Čtyři kontrolní průchody](data/entry.json)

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

U nálezu měříme špičku v okně od kroku −1 po +5 vůči uvedenému bodu. V jednom kroku fyziky o frekvenci 60 Hz může proběhnout víc vykreslení. Nejde o délku celé animace. Tabulka níže navíc uvádí interval v ms od prvního změřeného snímku stejného okna po první viditelný deník. Nezahrnuje dobu zvedání předmětu. U AP-2 tento čas nesleduje počítadlo deníku. Při rozdělení práce může být jednotlivý snímek kratší a objevení stránky o pár ms pozdější.

| Nález | R4 (ms) | R5 (ms) |
| --- | ---: | ---: |
| Nemocnice · dokument | 48,6 | 54,4 |
| Nemocnice · stopa | 39,5 | 50,0 |
| Kaple · dokument | 48,7 | 55,6 |
| Třídírna · dokument | 53,5 | 55,1 |
| Kino · dokument | 54,0 | 52,5 |

R5 ukládá kopii získaného důkazu ve fondu pracovních vláken Godotu. Zápisy se nepřekrývají. Před odevzdáním, ukončením nebo uložením do archivu hra čeká na dokončení. Při otevření se nejdřív připraví rám deníku, potom seznam a vybraná stránka. Hotová stránka při návratu vynechá zbytečné čekání. Pozastavení scény a reset interpolace sdílejí jediný průchod stromem. Písmo a prvky přehrávače AP-2 se poprvé vykreslí za krytím načítací obrazovky. Při přechodu nemůže Esc vyvolat souběžnou nabídku pauzy.

<details><summary>Otevřené důkazy z nemocnice · obsahují stopy</summary>

![První list](images/field-1371.png)
![Druhý nález](images/field-1588.png)
![AP-2](images/field-3042.png)

</details>

## Co bylo ověřeno

Na RTX 4060 Laptop proběhlo 24 měření v nativním 1920 × 1080 High. Každou mapu jsme projeli třikrát v R4 a třikrát v R5. Porovnali jsme 48 dvojic ze stejných kamer. Po stažení prošla kontrola 26 souborů, čtyři automatická vyšetřování s výsledkem 2/2 včetně archivu, tři kontroly focení a zápisu a tři otevření při současném pokusu vyvolat pauzu. Snímky a automatické testy vznikly mimo časované jízdy. Automatický průchod ověřuje funkci hry a zápis výsledku. Samostatnou úvahu člověka ani lidský poslech tím nehodnotíme. [Výsledky kontrol](data/checks.json)

- Nativní 1080p, High, měřítko 1, MSAA 4×, stejná SDFGI, mlha, odrazy, velikost stínů, FOV 75°, bez VSync a limitu snímků. RTX 4060 Laptop na napájení. Stejná trasa, vstupy, počasí a profily pro srovnání verzí. Pořadí R4 a R5 se střídalo.
- Časování vychází z intervalů mezi snímky v herní smyčce. Počítáme všechny snímky včetně interakcí s výjimkou prvního intervalu z přípravné fáze. Průměr FPS je 1 000 děleno průměrným časem v ms. 1% low používá průměr nejpomalejšího procenta snímků se zaokrouhlením počtu nahoru. P99 je 99. percentil délky snímku. Uvádíme mediány tří jízd a nejdelší snímek ze všech tří. Otočka zahrnuje kroky 2490 až 2601 v chodbě A.
- Při samostatném průchodu s pevným krokem byla u 48 dvojic totožná kamera. Medián podobnosti jasu SSIM po blocích 8 × 8 byl v nemocnici 0,99770 a v kapli 0,99976. Minimum 0,99575. Výsledky platí pro tyto pohledy. JPEG slouží k prohlížení, hodnoty pocházejí z PNG. [Polohy, hodnoty a hashe](data/views.json)
- V balíčku se změnily pouze tři ze 1 362 položek herních dat. Vlastní renderer je součástí EXE, F5 v běžném editoru používá standardní renderer Godotu. [Zdroj revize 45852b828](https://github.com/Rhazux/3D-Horror-Game/tree/45852b828069913ce1a1e20077b95aefb806b616) · [Postup sestavení](../../../tools/engine/README.md)
- Výsledky lze přepočítat z kořene repozitáře příkazem `python -B tools/latency/field_01809/verify.py`. Výpočty mřížky prověří `python -B tools/latency/field_01809/grid_checks.py`. Pro vstupní test použij generátor `check_open.py` ze stejné složky se samostatnou cestou pro výstup a izolovaným profilem.
- SHA-256 staženého Windows ZIPu je `4155aa92117258b6c9cc65cc185c91691872dcfed6a5d60dadcf56aebc3b72f0`.
