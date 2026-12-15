# Odložené spisy · 0.18-dev Ledger 05 · High R4

[**Windows x64**](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/86041bd23d22dbd7ae071bbee4b181adb9bca0dc) · [Galerie 48 dvojic](index.html) · [Časy snímků](data/metrics.json) · [Podmínky](data/runs.json) · [Kritické úseky](data/focus.json)

## Otočka v chodbě A

V chodbě A se 1% low změnilo z 100,4 na 104,2 FPS. Při otočce za běhu se průměr změnil z 123,4 na 127,5 FPS a 1% low z 99,9 na 102,2 FPS. Do 8,33 ms se při otočce vešlo 74,8 % snímků. Cíl stabilních 120–144 FPS zůstává otevřený.

![Otočka v původní nemocnici](images/hospital-R4-2521.jpg)

Při běhu se za zdí hýbe drobná kovová rekvizita. V R3 mohla vyvolat aktualizaci stínových map i u světel, ke kterým nemá přímou cestu. R4 ověřuje celý prostor mezi její předchozí a novou polohou. Stín nechá v platnosti pouze tehdy, když rekvizita bezpečně zůstala mimo dosah nebo ji zcela zakrývá jedna plná zeď. U otvorů a okrajů se stíny dál přepočítávají.

| Diagnostická jízda, krok 2500 | R3 | R4 |
| --- | ---: | ---: |
| Prvky hlavního obrazu | 323 | 323 |
| Trojúhelníky hlavního obrazu | 365 566 | 365 566 |
| Prvky ve stínových mapách | 1 758 | 901 |
| Vykreslovací volání pro stíny | 1 599 | 783 |
| Trojúhelníky ve stínech | 1 943 810 | 954 766 |

[Záznam R3](data/hospital-R3-layers.csv) · [Záznam R4](data/hospital-R4-layers.csv). Jde o první odečet v kroku 2500. Klesl počet průchodů přes již zakrytou geometrii. Cena viditelných povrchů, měkkých stínů, odrazů a mlhy zůstává významná. Když se dynamický povrch hýbe, R4 vynechá předběžnou přípravu příslušného řezu SDFGI. Při skutečném posunu mřížky nadále kontroluje geometrii. Pro hledání nejbližšího bodu sdílejí výpočty sousedních buněk druhou mocninu jeho vzdálenosti od počátku. Pořadí kandidátů při shodě zůstalo zachované.

## Čtyři mapy

| Místo | Ø FPS R3 → R4 | 1% low R3 → R4 | P99 R4 (ms) | Maximum R4 (ms) | Do 8,33 ms | Do 6,94 ms |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Nemocnice sv. Anny | 155,5 → 158,1 | 106,4 → 109,8 | 8,69 | 13,25 | 98,1 % | 76,8 % |
| ↳ Chodba A | 128,8 → 133,3 | 100,4 → 104,2 | 9,21 | 10,35 | 86,8 % | 24,2 % |
| ↳ Otočka za běhu | 123,4 → 127,5 | 99,9 → 102,2 | 9,66 | 10,35 | 74,8 % | 8,4 % |
| ↳ Sesterna | 136,0 → 138,1 | 102,8 → 103,5 | 8,81 | 11,30 | 97,6 % | 37,9 % |
| ↳ Dveře v chodbě | 135,6 → 140,5 | 111,0 → 112,7 | 8,37 | 9,60 | 98,7 % | 43,3 % |
| Kaple | 158,5 → 160,4 | 107,7 → 107,8 | 8,01 | 19,53 | 99,3 % | 90,1 % |
| Třídírna | 171,8 → 174,0 | 116,2 → 121,1 | 7,30 | 17,76 | 99,7 % | 97,4 % |
| Kino | 164,1 → 167,8 | 115,1 → 126,4 | 7,36 | 13,38 | 99,9 % | 96,9 % |

Mediány tří nových jízd každé verze. Maximum je nejdelší snímek ze všech tří jízd. Poslední dva sloupce ukazují, jaká část snímků se vešla do rozpočtu pro 120 a 144 FPS. Čísla popisují intervaly hry. Fyzické zobrazení panelu jsme neměřili.

- Samotná otočka za běhu v krocích 2490 až 2601, 1% low v FPS. R3 — 100,1, 99,9, 97,6 · R4 — 100,2, 102,3, 102,2.
- Průměr nejpomalejšího procenta časů hlavního pohledu na GPU při otočce v ms. R3 — 9,0, 9,0, 9,1 · R4 — 8,6, 8,6, 8,8. Čas GPU může pocházet z dřívějšího snímku.
- Frekvence a teplota GPU při jízdách v nemocnici. R3 / 1 — 2417 MHz, 84,0 °C · R4 / 1 — 2385 MHz, 86,0 °C · R3 / 2 — 2338 MHz, 86,4 °C · R4 / 2 — 2358 MHz, 86,3 °C · R3 / 3 — 2371 MHz, 86,1 °C · R4 / 3 — 2353 MHz, 86,5 °C.

Na Windows s RTX 4060 Laptop GPU jsme na každé mapě třikrát projeli stejnou trasu v R3 i R4 se střídáním pořadí verzí. Vulkan Forward+, nativních 1920 × 1080 High, FOV 75°, MSAA 4×, SDFGI, SSR a volumetrická mlha, VSync vypnutý a bez limitu FPS. Celkem 117767 intervalů. První interval každé trasy přesahuje do přípravy, proto jej vynecháváme. Ø FPS je 1 000 děleno průměrným časem snímku v ms. 1% low používá průměr nejpomalejšího procenta intervalů se zaokrouhlením počtu nahoru. P99 používá nejbližší pořadovou statistiku shora. Vzorky mohou kolísat s teplotou, taktem a plánováním Windows. Malé rozdíly ze tří jízd jsou orientační.

## Kaple

![Dokument v kapli](images/chapel-R4-775.jpg)

V kroku 775 při prvním zaměření dokumentu klesl medián nejdelšího snímku z 10,86 na 7,45 ms. Ve zvlášť měřeném rozkladu se špička změnila z 2 024 na 1 651 položek. Část skoku zůstává, protože záběr potřebuje nové stíny a výzvu k interakci.

| Diagnostika těsně kolem změny směru | R3 před | R3 po | R4 před | R4 po |
| --- | ---: | ---: | ---: | ---: |
| Hlavní obraz | 107 | 54 | 106 | 54 |
| Stínové průchody | 205 | 1 193 | 176 | 822 |
| Rozhraní | 583 | 762 | 581 | 760 |
| Všechny pohledy | 910 | 2 024 | 878 | 1 651 |

V předchozí sérii ukázalo počítadlo [2 026 a 2 028 položek](../high-r3/data/chapel-turn.csv). V samostatném rozkladu jsme zachytili 2 024. Godot počítá opakované vykreslení téhož objektu a celková hodnota zahrnuje i další pohledy, například ruce. Údaje z rendereru popisují dokončený obraz, proto se změna směru a změna počítadel mohou projevit v sousedních odečtech.

Kamera v trase během jednoho kroku změnila vodorovný úhel o 109,5°. Při pohledu k dokumentu se součet dvou oblastí směrových stínů změnil ze 142 na 646, stín baterky z 63 na 195. Šest stran mapy bodového světla v poloze (10,275 / 2,55 / 20,625) přidalo jednorázově dalších 352. Součet přírůstků je 988 a počet přímých prvků se současně snížil. Samostatný rozpis světel R3 vynechává sedm položek vedlejšího pohledu. V následujícím odečtu klesly stínové prvky na 841 v R3 a 588 v R4.

[Průchody světel R3](data/light-passes.txt) · [Rozklad R3](data/chapel-R3-layers.csv) · [Rozklad R4](data/chapel-R4-layers.csv)

### První zaměření stopy

Při prvním zobrazení nápovědy se připravovaly znaky včetně obrysu a stínu. V R4 se glyfy aktuálního písma připravují v malých dávkách během úvodního spisu. V oddělené diagnostice trval první interval kroku 775 v R3 10,307 ms, v R4 7,226 ms. Obě úpravy působí současně. Čisté časované jízdy jsou níže, odděleně od rozkladu.

| Jízda | Max. 755–762 (ms) | Max. 775 (ms) | Nejvíc položek 775–776 | Max. 776–779 (ms) | Max. 819–823 (ms) |
| --- | ---: | ---: | ---: | ---: | ---: |
| R3 / 1 | 6,599 | 10,824 | 2022 | 6,932 | 12,308 |
| R3 / 2 | 6,929 | 10,855 | 2026 | 7,844 | 12,221 |
| R3 / 3 | 6,600 | 11,157 | 2022 | 8,260 | 9,920 |
| R4 / 1 | 6,639 | 7,787 | 1651 | 6,549 | 13,398 |
| R4 / 2 | 6,512 | 7,430 | 1667 | 7,405 | 16,424 |
| R4 / 3 | 6,608 | 7,447 | 1657 | 6,604 | 10,393 |

V druhém průchodu R4 dosáhl interval v kroku 820 při interakci 16,424 ms. V okamžiku otevření dokumentu se zobrazil deník. V tomto okně se počet vykazovaných grafických pipeline nezměnil. Ve třetím průchodu kaplí R4 nastal delší interval 19,525 ms už v kroku 144 při chůzi a druhý 17,432 ms v kroku 1283 při běhu. Oba leží mimo sledovanou otočku a interakci. V [odděleném rozkladu R4](data/chapel-R4-timing.csv) trval interval ve stejném kroku 14,418 ms. Z toho mezi signálem začátku zpracování a aktualizací trasy uplynulo 8,864 ms. Do této části zasahuje pozastavení světa při čtení. Toto měření neizoluje cenu jednotlivých funkcí. V 11 z 12 jízd R4 měl [nejdelší interval](data/maxima.csv) značku vstupu pro interakci. Čas grafikou vykázaný v daném řádku nemusí patřit stejnému snímku.

Ve starším průchodu kaplí trval snímek 48,308 ms. Hra zrovna zpracovávala chůzi před první interakcí. Při třech nových průchodech trval nejdelší snímek v krocích 755–762 celkem 6,639 ms. Původní záznam nestačí k určení přesného místa čekání. [Předchozí hlášení a podklad](../high-r3/README.md#zásek-v-kapli)

## Vizuální a funkční kontrola

Ve 24 párech nemocnice a 24 párech kaple se shodují uložené polohy a natočení kamery. SSIM jasu po blocích 8 × 8 vyšlo v nemocnici v mediánu 0,99828, minimum 0,98845 u sesterny v kroku 2973. V kapli vyšlo 0,99978 a minimum 0,99866 v kroku 659. Počítali jsme z původních PNG, [galerie](index.html) ukazuje JPEG. Drobné rozdíly zůstávají. Kontrola nepokrývá každý možný pohled. [Souřadnice, metriky a otisky souborů](data/views.json)

| Největší rozdíl | R3 | R4 |
| --- | --- | --- |
| Sesterna | ![Sesterna R3](images/hospital-R3-2973.jpg) | ![Sesterna R4](images/hospital-R4-2973.jpg) |
| Kaple | ![Kaple R3](images/chapel-R3-659.jpg) | ![Kaple R4](images/chapel-R4-659.jpg) |

Stažená distribuce odpovídá měřenému EXE a PCK. [Automatické testy vyšetřování a uložení do archivu](data/cases.json) prošly ve všech čtyřech mapách. N115-AF3FC-A (2/2) · N215-AF7BQ-A (2/2) · N315-AFZVL-A (2/2) · N415-AFUFG-A (2/2). [Fotografie](data/shutter.json) prošly kontrolou snímku, zápisu a zavření. Testy odehrál skript.

## Jak výsledky ověřit

1. Stáhni [Windows ZIP R4](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/86041bd23d22dbd7ae071bbee4b181adb9bca0dc) nebo [kontrolní R3](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/f9572706c6575c6e147e06e259b5a7e055b47038). Spusť na izolovaném profilu trasu podle [měřicího skriptu](../../../tools/latency/frame_stability/routes_154.gd) a [manifestu](data/runs.json). Pro časy nepoužívej pevné FPS, snímání ani sledování průchodů rendereru.
2. Pro oddělenou diagnostiku použij `python -B tools/latency/field_01808/layers.py C:/QA/driver.gd`. V celkovém počítadle jsou i podřízené pohledy. Stínové průchody a počty prvků nejsou počty objektů v paměti.
3. Po stažení celého repozitáře spusť `python -B tools/latency/field_01808/verify.py` a `python -B tools/latency/field_01808/grid_checks.py`. První kontrola přepočte výsledky z 24 souborů CSV.gz, druhá ověří projekce a pořadí kandidátů. CSV s příponou `-gpu` obsahují telemetrii z doby průchodu, bez načítání.
4. Zdroj hry a [úpravy Godotu](https://github.com/Rhazux/3D-Horror-Game/tree/f042c900d67e25da190cbaadc19aaccdca9c0c61/tools/engine) jsou v revizi `f042c900d67e25da190cbaadc19aaccdca9c0c61`. Editor F5 zahrnuje přípravu písma. Pro upravený renderer spusť Windows EXE. Z 1 362 položek balíčku PCK se proti R3 změnil pouze přeložený `hud.gd`. SHA-256 Windows ZIPu je `41f2c871ad7d7c9a6129c93bcd6bf4a401ff75a1208ce49774f49a30ba68510a`.
