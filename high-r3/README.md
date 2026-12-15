# Odložené spisy · 0.18-dev Ledger 05 · High R3

[**Windows x64**](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/f9572706c6575c6e147e06e259b5a7e055b47038) · [Galerie 24 dvojic a dva grafy](index.html) · [Data všech jízd](data/metrics.json) · [Podmínky a telemetrie](data/runs.json)

## Otočka v chodbě A

V chodbě A se 1% low změnilo z 96,7 na 99,3 FPS. Při otočce za běhu se průměr zvýšil z 121,2 na 125,0 FPS a 1% low z 93,1 na 98,0 FPS. Do 8,33 ms se při otočce vešlo 66,5 % snímků. Cíl stabilních 120–144 FPS zůstává otevřený.

![Časy v chodbě A po čtvrtinách sekundy](route.svg)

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

Výsledky jsou mediány tří jízd. Maximum je nejdelší jednotlivý snímek ze všech tří jízd. Poslední dva sloupce ukazují, kolik procent časových intervalů hry se vešlo do rozpočtu pro 120 a 144 FPS. Výsledky nejsou záznamem fyzické obnovy panelu.

**Podmínky měření** — Windows, RTX 4060 Laptop GPU, Vulkan Forward+, nativních 1920 × 1080 High, MSAA 4×, SDFGI, SSR a volumetrická mlha. Bez limitu FPS, bez VSync a bez dynamického snížení rozlišení. Tři měření v každé mapě R3 a tři nové kontrolní jízdy R2.1 v nemocnici. V ostatních třech mapách jsou referencí starší měření stejné trasy R2.1. Tato srovnání ovlivňuje i stav notebooku. Kontrola obrazu a diagnostika běžely samostatně.

**Nemocnice** — průměry po jednotlivých jízdách. R2.1 / 1 — 2364 MHz, 86,3 °C · R3 / 1 — 2360 MHz, 86,4 °C · R2.1 / 2 — 2369 MHz, 86,3 °C · R3 / 2 — 2386 MHz, 85,9 °C · R2.1 / 3 — 2389 MHz, 85,8 °C · R3 / 3 — 2387 MHz, 86,0 °C.

## Kde se ztrácí čas

Nejdražší je dlouhý pohled přes osvětlenou chodbu v okamžiku posunu mřížky nepřímého světla. Diagnostika zaznamenala dvě změny polohy padající rekvizity mezi přípravou a skutečnou aktualizací. Připravená data pro tuto část prostoru se proto musí zahodit. Při měření R3 se stejná kontrola zachovává.

- Měkké stíny bodových světel otáčejí souřadnicové osy jednou na osvětlený bod, takže je není nutné otáčet pro každý vzorek zvlášť. Počet vzorků i nastavení stínů zůstávají stejné.
- U nepřímého světla stačí pro sousední sondy se shodnými souřadnicemi dvě čtení místo osmi. Kde se souřadnice liší, každý roh čte svou hodnotu zvlášť. Zůstává všech osm vah.
- V prázdných blocích bez překážek je viditelnost úplná. Obsazené oblasti počítá více vláken najednou. Přesun historie světla probíhá paralelně pro 16 složek, délka historie se nemění.
- První prototyp prohodil pořadí dvou os při vyhledávání okolních bodů. V sesterně ztmavl obraz. Tento prototyp byl vyřazen. R3 má v 24 dvojicích stejnou kameru a medián SSIM jasu 0,99880. Nejnižší SSIM je 0,99581. Obraz se liší v jednotlivých pixelech. [Hodnoty z původních PNG](data/pairs.csv)

## Zásek v kapli

Ve starším průchodu kaplí trval snímek 48,308 ms. Hra zrovna zpracovávala chůzi před první interakcí. Při třech nových průchodech trval nejdelší snímek v krocích 755–762 6,948 ms. Původní záznam nestačí k určení přesného místa čekání.

![Srovnání špičky při chůzi v kapli](chapel.svg)

Krok 760 ve staré jízdě `ref-0-3` odpovídá snímku 1983. Mezi kroky 757 a 760 byla mezera. Operace byla stále chůze. Pro hlavní pohled bylo v okolí devíti snímků na každou stranu nejvýše 7,524 ms na GPU. Počet sestavených grafických programů zůstal na 499. Hlavní smyčka zaznamenala v časovém okně maximum 47,034 ms. Tato hodnota zahrnuje i čekání na vykreslení a předání snímku. Údaje z GPU mají zpoždění. Ze samotného časového okna nelze rozlišit čekání na ovladač, práci procesoru ani zásah systému. Předchozí ukládání mezipaměti Vulkan při první interakci v meziverzi R2 nastávalo jindy.

V širším okně 720–803 se všechny tři průchody R3 zpomalily v kroku 775. Kamera se mezi kroky 774 a 775 otáčí ze 2,20484 na 0,29381 radiánu (asi 109,5°). Ve dvou diagnostických jízdách se při změně výhledu zvýšil počet vykreslených objektů z 914 na 2026 a z 912 na 2028. Mezi dokončením kreslení a dalším zpracováním snímku uplynulo 4,223 a 4,298 ms. Nejde o stejný okamžik jako krok 760. [Časy a počty objektů při otočce](data/chapel-turn.csv)

Další čtyři samostatné zkoušky s diagnostickým rendererem založeným na R2.1 špičku nezopakovaly. Ve dvou z nich se zaznamenávaly i fáze vykreslování a vznik a zánik uzlů. Potrubí se ozvalo v kroku 709. V jednom běhu zmizel přehrávač prostorového zvuku přesně v kroku 760, avšak v krocích 755–762 trval snímek nejvýše 6,902 ms. První interakce začíná až v kroku 778. Souvislost záseku se zvukem se tedy nepotvrdila. Běh souběžný s kompilací nebyl použit pro srovnání.

[Porovnání oken a maxim](data/chapel.json) · [Fáze snímků](data/chapel-phases-1.csv) · [Události](data/chapel-changes-1.csv) · [Původní nezkrácené intervaly](data/ref-0-3.csv.gz)

V nemocnici při třetím průchodu R3 zůstal ve výsledcích i snímek 21,926 ms na recepci v kroku 144 s pinzetou v ruce. V kině trval snímek v kroku 1166 druhého průchodu při interakci 15,646 ms. Jednotlivé špičky uvádíme i v tabulce.

## Opakování kontroly

1. Stáhni [R2.1](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/660812740757d0ba120479968f05a60bb044cc22) a [R3](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/f9572706c6575c6e147e06e259b5a7e055b47038). Obě verze mají shodný soubor PCK. Použij samostatné testovací kopie a uživatelské složky včetně APPDATA a LOCALAPPDATA.
2. V oddělené testovací kopii přidej do `override.cfg` v sekci `[autoload]` položku `AstraTest="*C:/QA/routes_154.gd"`. Skript je v `tools/latency/frame_stability`. Z `docs/atlas-0.17/data/frames` ulož trasu do výstupní složky jako `walk.json`. Čísla path0 až path3 odpovídají nemocnici, kinu, třídírně a kapli. Pro podrobnější diagnostiku použij samostatně `tools/latency/field_01807/phases.py`.
3. Příklad pro nemocnici je `Odlozene-spisy.exe --windowed --borderless --screen 0 --position 0,0 -- --primary-borderless --data-dir=C:/QA/profile --out=C:/QA/out --solve=N113-AAA8T-A`. Pohyb a ovládání se přehrávají s fyzikou 60 Hz. Otočka zahrnuje kroky 2490 až 2601. Z měření se vypouští pouze první interval přes hranici přípravy. 1% low je 1000 děleno průměrem nejdelšího procenta intervalů v ms. Počet intervalů se zaokrouhluje nahoru.
4. Výpočet z dat v repozitáři ověří `python -B tools/latency/field_01807/verify.py`. Výpočty mřížky kontroluje `grid_checks.py` ve stejné složce. Pro srovnání obrazu slouží `tools/latency/field_01805/matched_route.gd` při pevných 60 Hz. Ve standardním editoru Godotu zůstává jeho vlastní vykreslování.
5. [Čtyři automatická vyšetřování](data/cases.json) prošla z rozbaleného Windows ZIPu s výsledkem 2/2 a ověřením archivu. [Zkoušky fotografie a zápisu](data/shutter.json) kontrolují přímo focení, uložení a zavření při zápisu.

[Zdroj vykreslování](https://github.com/Rhazux/3D-Horror-Game/tree/4b82943b9e4ed8ba8857588d565c3a79c29f3a1d/tools/engine) · [Obsah Windows ZIPu](../data/windows-r3.json) · [Předchozí R2.1](../high-r2/README.md)
