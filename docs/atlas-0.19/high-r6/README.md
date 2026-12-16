# Field 02 · Otočka v chodbě A a blesk v kapli

**16. prosince 2026 · Windows x64 · 1920 × 1080 High · RTX 4060 Laptop**

[Otevřít interaktivní graf v místní kopii](index.html) · [Data všech měření](runs.json) · [Výsledky](metrics.json) · [Postup, zdrojový patch a testy](../../../tools/latency/field_019_r6/README.md)

**Stabilních 120–144 FPS se v chodbě A dosáhnout nepodařilo.** V nejlépe srovnatelné dvojici měla karta v nemocnici 2325 MHz na R5 a 2318 MHz na D. V otočce pak vyšel průměr 131,78 → 132,04 FPS a 1% low 106,06 → 106,41 FPS. Největší rozdíly v kapli vyšly při vyšším taktu GPU. Pro běžnou instalaci proto zůstává High R5. Varianta D je samostatný test.

## Měření při přehrávání vstupů

| Úsek | FPS R5 → D | 1% low R5 → D | D do 8,33 ms | D do 6,94 ms | Nejdelší D |
| --- | ---: | ---: | ---: | ---: | ---: |
| Nemocnice | 163,17 → 165,96 | 113,54 → 116,39 | 99,15 % | 84,89 % | 10,321 ms |
| Otočka v chodbě A | 131,78 → 133,94 | 106,06 → 106,10 | 85,60 % | 28,40 % | 10,040 ms |
| Celá chodba A | 137,53 → 139,83 | 108,11 → 109,32 | 93,75 % | 40,30 % | 10,040 ms |
| Sesterna | 142,22 → 144,90 | 111,82 → 115,43 | 99,21 % | 54,13 % | 9,703 ms |
| Kaple | 164,72 → 168,58 | 120,80 → 125,85 | 99,82 % | 95,64 % | 11,326 ms |
| Blesk v kapli | 143,68 → 148,52 | 125,38 → 133,30 | 100,00 % | 59,18 % | 7,700 ms |
| Třídírna | 179,30 → 178,78 | 134,25 → 134,87 | 99,93 % | 98,47 % | 9,367 ms |
| Kino | 172,83 → 173,23 | 133,27 → 131,64 | 99,92 % | 98,17 % | 11,884 ms |

Každá běžná hodnota je medián tří měření. Poslední sloupec vybírá nejdelší snímek ze všech tří průchodů D. Krátká otočka znamená kroky 2490–2601 na trase od recepce k sesterně. Výřez blesku v kapli zahrnuje kroky 1315–1334. Na krátkých úsecích má velký vliv i jeden snímek.

| Úsek | 1% low R5 · 1 / 2 / 3 | 1% low D · 1 / 2 / 3 |
| --- | ---: | ---: |
| Nemocnice | 116,93 / 113,54 / 113,21 | 119,60 / 116,39 / 113,22 |
| Otočka v chodbě A | 107,33 / 105,88 / 106,06 | 106,10 / 104,09 / 106,41 |
| Celá chodba A | 109,67 / 108,11 / 107,33 | 111,41 / 109,32 / 108,29 |
| Sesterna | 115,04 / 111,82 / 110,52 | 118,08 / 115,43 / 111,98 |
| Kaple | 123,01 / 119,50 / 120,80 | 126,32 / 125,85 / 118,87 |
| Blesk v kapli | 127,05 / 123,24 / 125,38 | 134,93 / 133,30 / 129,87 |
| Třídírna | 134,15 / 134,49 / 134,25 | 135,23 / 134,87 / 132,78 |
| Kino | 133,27 / 133,35 / 132,68 | 133,97 / 131,64 / 130,09 |

## Co vytížilo GPU

- Ve [stopě z nemocnice](profile-hospital.csv) se při otáčení spotřebovalo průměrně 6,98 ms GPU. Z toho bylo 3,16 ms v průchodu neprůhledných povrchů. V kroku 2522 se potkaly drahý pohled chodbou, posun mřížky, přepočet vzdáleností, okluze i zápis. GPU vykázalo celkem 8,897 ms. Části profilu mohou běžet současně.
- Ve [stopě z kaple](profile-chapel.csv) trval snímek v kroku 1169 na GPU 8,666 ms při aktualizaci nepřímého osvětlení. V krocích 1315–1334 se společná fáze osvětlení a stínů dostala na 1,399 ms oproti 0,575 ms v úseku 1200–1250. Při chůzi se mění i záběr.
- Jde o oddělené měření s instrumentovanou verzí R5. Při přípravě nemocnice narazilo 121 požadavků na limit značek časovače. Po začátku měřené trasy už tato chyba není. Ani jedna z obou instrumentovaných relací nevstupuje do výsledků FPS.

## Co se změnilo

D mění hledání nejbližšího povrchu při přepočtu nepřímého osvětlení. V prvním kroku jsou na každé ose jen dvě platné polohy, tedy osm kombinací. Porovnání používá druhé mocniny vzdáleností. Dále se opakovaně využijí načtené masky obsazenosti. Zůstává velikost mřížky, počet kroků i původní práce s okluzí. [28 kontrol GPU](volume.txt) porovnalo 16 777 216 bajtů beze změny. Dřívější pokus s náhradou mezivýsledků R8 v okluzi změnil 26 045 výstupů po zabalení. Do D se nedostal. Vyřazeno bylo také seskupování vzorků měkkých stínů.

## Zvláštní zkouška s limitem 144 FPS

Jeden další běh D pro každou z hlavních map, mimo matici 24 měření. V otočce vyšel průměr 131,39 FPS a 1% low 102,00 FPS. Kaple měla za celou trasu 143,99 FPS a 1% low 116,88 FPS. Limit nebyl uložen do profilu hráče.

V izolovaném testu klesl čas prvního kroku hledání nejbližšího povrchu z 32,53 na 17,84 µs. Druhý krok naopak vzrostl z 42,20 na 44,55 µs. Úspora v prvním kroku odpovídá jen 0,015 ms při aktualizaci mřížky, která se navíc neprovádí na každém snímku.

[Záznamy limitu](cap.json) · [Nemocnice](cap-D-1-hospital.csv.gz) · [Kaple](cap-D-1-chapel.csv.gz). V každém poli `frame` nebo `turn` je průměr FPS, 1% low, maximum v ms a průměr GPU v ms. V poli `gpu` je teplota, takt, výkon ve wattech a využití v procentech. Pro opakování změň v kopii měřicího skriptu pouze `gs.frame_limit` na 144 a zkontroluj skutečný limit v `Engine.max_fps`.

## Výpočet na stejných datech

Medián 12 střídavých dvojic na GPU. Dávka má 32 stejných spuštění a čas zahrnuje odeslání a synchronizaci. [Naměřená data](compute.csv). Toto izolované srovnání nevyjadřuje FPS při hraní.

| Mřížka | Krok | R5 v µs | D v µs |
| --- | ---: | ---: | ---: |
| 64³ | 32 | 32,53 | 17,84 |
| 64³ | 16 | 42,20 | 44,55 |
| 64³ | 8 | 44,78 | 44,86 |
| 64³ | 4 | 39,38 | 39,94 |
| 64³ | 2 | 34,72 | 34,69 |
| 64³ | 1 | 33,16 | 32,56 |
| 128³ | 1 | 219,27 | 218,73 |

## Podmínky

| Mapa | R5 MHz | D MHz | R5 °C | D °C | R5 W | D W |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Nemocnice | 2325,0 | 2380,0 | 86,5 | 86,2 | 89,3 | 93,3 |
| Kaple | 2358,0 | 2430,0 | 86,5 | 84,5 | 93,6 | 98,6 |
| Třídírna | 2371,0 | 2361,3 | 86,5 | 86,5 | 92,8 | 91,7 |
| Kino | 2360,7 | 2364,7 | 86,5 | 86,4 | 92,6 | 92,9 |

Jde o mediány průměrné telemetrie z měřených úseků, vzorkování 500 ms. Notebook byl připojen do sítě. Takt ani ventilátory jsme neměnili. Část původních průchodů proběhla před kompilací D, část později. Pořadí startů a průběh teplot uvádí [manifest](runs.json) a soubory končící na `-gpu.csv`. Vliv taktů a teplot nelze odečíst jako konstantu.

Jedná se o 24 spuštění, dohromady 122,882 intervalů po odstranění první neúplné delty každého běhu. Trasy přehrávají vstupy, práci s objekty a ovládání kamery přes běžné mechaniky. Proběhly na oddělených profilech se stejnou zahřívanou cache. Nastaven je nativní obraz 1,0, FOV 75°, MSAA 4×, SDFGI, SSR a volumetrická mlha. VSync a limit snímků jsou vypnuté. Snímky počítáme podle intervalů ve hře, skutečný výstup displeje jsme neměřili. 1% low je 1000 děleno průměrem nejdelšího procenta intervalů v ms s počtem zaokrouhleným nahoru. Nezapočítáváme načítání. Trasy nejsou celá vyšetřování.

## Obraz ze stejných míst

[12 párů PNG · polohy kamery, SHA-256 a SSIM](ssim.json). Podobnost RGB v nemocnici vyšla 0,996066 až 0,997450, v kapli 0,999601 až 0,999981. Časové efekty se mezi spuštěními liší. Obrázky níže jsou JPEG z nezávislých průchodů při pevném kroku. K měření FPS se nepoužily.

| High R5 | Zkušební D |
| --- | --- |
| ![Chodba A · světlo u pultu R5](hospital-2522-R5.jpg) | ![Chodba A · světlo u pultu D](hospital-2522-D.jpg) |
| ![Chodba A · otočení k recepci R5](hospital-2537-R5.jpg) | ![Chodba A · otočení k recepci D](hospital-2537-D.jpg) |
| ![Příchod na sesternu R5](hospital-2805-R5.jpg) | ![Příchod na sesternu D](hospital-2805-D.jpg) |
| ![Kaple · při změně osvětlení R5](chapel-1169-R5.jpg) | ![Kaple · při změně osvětlení D](chapel-1169-D.jpg) |
| ![Kaple · blesk v lodi R5](chapel-1322-R5.jpg) | ![Kaple · blesk v lodi D](chapel-1322-D.jpg) |
| ![Kaple · dozvuk blesku R5](chapel-1327-R5.jpg) | ![Kaple · dozvuk blesku D](chapel-1327-D.jpg) |

## Identita verze

- [Zdroj hry Field 02](https://github.com/Rhazux/3D-Horror-Game/commit/1f3ac852ca08e68bb2b5268164758144a5fe91ea), shodné PCK `b05fe9f2a22a9ae27cdc2b6a502fbd1829c7c0a0c96d8937770985f9293b004f`.
- Ověřená šablona pokusu D má SHA-256 `af6c3e8912d3d58584856c58905f1e0dd0d12367596b3813ab83a84474135c5c`. Vlastní renderer používá Windows EXE. Při spuštění z editoru se použije renderer editoru.
- Soukromý zkušební ZIP `Odlozene-spisy-0.19-Field-02-High-D-Windows-x64.zip`, SHA-256 `095fcad0a9e2b126ce7eda8e690704c1fc7963a471ac5775309fc7f7e6d3c760`. Obsah a CRC se ověřily, měřené soubory EXE a PCK jsou bajtově shodné. Na GitHubu jsou zdroje a měření. Veřejné vydání a běžný zástupce zůstaly zachované.
