# Chodba A při otočení · Field 02 High H

**16. 12. 2026 · Windows x64 · RTX 4060 Laptop · nativních 1920 × 1080 · High**

[Otevřít interaktivní graf a obrazové srovnání v místní kopii](index.html) · [Jednotlivé běhy](runs.json) · [Souhrn a úseky](metrics.json) · [Jak měření zopakovat](../../../tools/latency/field_019_opaque/README.md)

**Stabilních 120–144 FPS se v chodbě A dosáhnout nepodařilo.** V otočce se 1% low změnilo z **102,46 na 106,37 FPS** (3,8 %). Zlepšilo se ve dvou ze tří dvojic. Průměr se změnil z 132,25 na 131,11 FPS. Podíl snímků do 8,33 ms klesl z 84,62 % na 81,63 %. Nejpomalejší snímek verze H v otočce trval 9,969 ms.

## Čtyři mapy

| Trasa | Průměr R5 → H | 1% low R5 → H | H do 8,33 ms | H do 6,94 ms | Nejdelší H |
| --- | ---: | ---: | ---: | ---: | ---: |
| Nemocnice | 161,87 → 163,05 | 112,71 → 114,14 | 98,76 % | 81,46 % | 14,247 ms |
| Otočka v chodbě A | 132,25 → 131,11 | 102,46 → 106,37 | 81,63 % | 17,96 % | 9,969 ms |
| Celá chodba A | 136,93 → 137,51 | 105,59 → 108,35 | 90,79 % | 33,77 % | 9,969 ms |
| Sesterna | 140,68 → 143,48 | 111,28 → 112,48 | 98,81 % | 51,06 % | 9,633 ms |
| Kaple | 163,17 → 163,23 | 120,95 → 125,35 | 99,89 % | 91,45 % | 10,323 ms |
| Blesk v kapli | 142,02 → 144,07 | 124,95 → 125,72 | 100,00 % | 47,92 % | 8,457 ms |
| Třídírna | 178,21 → 178,29 | 132,03 → 136,32 | 99,98 % | 98,66 % | 10,536 ms |
| Kino | 172,07 → 172,50 | 133,18 → 135,53 | 99,97 % | 98,23 % | 9,993 ms |

Mediány tří nezávislých průchodů každé varianty. Poslední sloupec vybírá nejdelší snímek ze všech tří měření H. Karta byla napájená ze sítě, hra běžela ve Vulkan Forward+ s pevnou úrovní High, FOV 75°, MSAA 2×, mlhou, SSR a SDFGI. Bez VSync, bez limitu FPS a bez snížení rozlišení. Na každé mapě jsme střídali pořadí obou verzí. Šlo o přehrávání vstupů přes skutečné kolize a interakce se shodnou trasou. Test ověřuje i počty vstupů a nálezů. Nejde o nové řešení případů.

Za 24 průchodů jsme použili 122058 intervalů. První interval navazující na přípravu jsme v každém běhu vynechali. 1% low je 1 000 děleno průměrnou délkou nejpomalejšího procenta snímků v ms. Počet snímků se zaokrouhluje nahoru. Počítáme čas mezi snímky hry, ne interval fyzického překreslení displeje.

| Trasa | 1% low R5 · 1 / 2 / 3 | 1% low H · 1 / 2 / 3 |
| --- | ---: | ---: |
| Nemocnice | 117,83 / 110,76 / 112,71 | 116,70 / 114,14 / 111,44 |
| Otočka v chodbě A | 103,42 / 96,66 / 102,46 | 108,87 / 106,37 / 101,88 |
| Celá chodba A | 110,54 / 101,67 / 105,59 | 111,15 / 108,35 / 104,33 |
| Sesterna | 115,87 / 111,28 / 109,73 | 115,86 / 111,50 / 112,48 |
| Kaple | 123,12 / 118,29 / 120,95 | 126,42 / 125,27 / 125,35 |
| Blesk v kapli | 124,95 / 128,88 / 120,63 | 118,25 / 127,76 / 125,72 |
| Třídírna | 132,03 / 133,67 / 129,86 | 135,39 / 136,32 / 137,11 |
| Kino | 133,18 / 132,61 / 133,63 | 135,68 / 135,41 / 135,53 |

Nejdelší snímek třetího nemocničního průchodu H mimo otočku trval 14,247 ms. Ve [zdrojových datech](H-3-hospital.csv.gz) připadá na krok 1575 a vstup do deníku v kartotéce. Současný záznam GPU hlavní kamery uvádí 5,116 ms. Jediný výskyt nestačí k určení příčiny.

## Kdy se průchod zadrhne

Otočka odpovídá krokům 2490–2601, celá chodba krokům 2407–2804, sesterna 2805–3120. Krátký výřez blesku v kapli sleduje 1315–1334. Pro každý průchod v tabulce uvádíme nejpomalejší snímek při otočce. Na tak krátkém úseku má na 1% low vliv i jeden zásek.

| Běh | Krok | Čas snímku | GPU kamery | 1% low | FPS |
| --- | ---: | ---: | ---: | ---: | ---: |
| R5 · 1 | 2497 | 9,857 ms | 7,190 ms | 103,42 | 139,39 |
| H · 1 | 2600 | 9,404 ms | 8,519 ms | 108,87 | 134,84 |
| R5 · 2 | 2570 | 11,005 ms | 7,819 ms | 96,66 | 129,38 |
| H · 2 | 2513 | 9,438 ms | 8,289 ms | 106,37 | 131,11 |
| R5 · 3 | 2553 | 9,962 ms | 6,874 ms | 102,46 | 132,25 |
| H · 3 | 2513 | 9,969 ms | 8,626 ms | 101,88 | 129,32 |

Čas GPU hlavní kamery se může vztahovat k dříve odeslané práci. Časy CPU a GPU se mohou překrývat. Na konci otočky zůstávají drahé pohledy s měkkými stíny a posunem mřížky nepřímého osvětlení. [Starší samostatný profil GPU](../high-r6/profile-hospital.csv) ukazuje při kroku 2599 na R5 čas 8,182 ms. Do aktuálního srovnání se žádný starší běh nezapočítal.

## Tři změny v H

1. **Měkké stíny na površích.** [Diagnostika ve stojícím záběru](surface.csv) v kroku 2496 ukázala 6,99 a 7,02 ms na GPU. Samotné dočasné potlačení stínů všesměrových světel vedlo na 5,23 a 5,23 ms. Nejbližší svítidlo samo odpovídalo rozdílu přibližně 1 ms. V H zůstávají světla, vzorky, rozlišení atlasu i nastavení materiálů. [Shader](../../../tools/engine/field-opaque-weather.patch) počítá středy obou polovin atlasu a poloviční rozměr před oběma smyčkami. Každý vzorek si zachovává vlastní volbu polokoule. [Samostatná kontrola výpočtu souřadnic GPU](projection.txt) zaznamenala `rays 1048576 changed 99381 invalid 0 max_texel_delta 0.000244141`. Rozdíl je uvedený v texelech atlasu 4096 × 4096. Z 1 048 576 paprsků mělo 99 381 nepatrně jiné souřadnice, nejvýše o 0,000244141 texelu. Žádné souřadnice nebyly neplatné.
2. **Pád kovové tyče.** [Výpis pohyblivých ploch](slabs.txt) zachytil dva přepočty během pohybu předmětu ve vyšetřovně. [Skript atmosféry](../../../src/scripts/events/dread_atmosphere.gd) teď při uvolnění tyče nebo plechovky přepne její síť do dynamického režimu. Předmět dál přijímá nepřímé světlo a vrhá stín. Přechodná poloha se nezapíše do statické mřížky SDFGI. Po ukončení simulace se vrátí původní režim. [Poloha, GI, vrhání stínu a stav tělesa](prop.txt).
3. **Vítr a déšť u oken.** [Časování uzlů](nodes.txt) zachytilo dvojice prostorových přehrávačů, které při startu spotřebovaly až 1,866 ms. Posun v Ogg nyní využije informace o délce zahazovaných bloků. Plné dekódování obnoví s předstihem kvůli překryvu. Na [osmi smyčkách](audio.json) se shodovalo všech 1 368 dekódovaných výřezů. Medián vyhledání pozice u deště klesl z 849 na 42 µs a u větru z 801 na 40 µs. [R5](audio-R5.csv.gz) · [H](audio-H.csv.gz).

Do měření FPS nevstoupily diagnostické verze, izolace materiálů, zkouška dalšího řazení vzorků, delší fronta snímků ani obrazové kontroly. Změny H se měřily společně. Celý rozdíl proto nelze připsat samotnému shaderu.

## Srovnání ze stejných míst

Na 12 párech PNG ze stejné kamery bylo SSIM 0,997956 až 0,999983. Jednotlivé pixely se liší. Zrno a časové efekty se mezi spuštěními mohou měnit. Galerie používá JPEG. Výpočet podobnosti proběhl z PNG před převodem.

| Místo | R5 | H |
| --- | --- | --- |
| Chodba A · světlo nad dlaždicemi | ![R5](hospital-2496-R5.jpg) | ![H](hospital-2496-H.jpg) |
| Chodba A · pád ve vyšetřovně | ![R5](hospital-2522-R5.jpg) | ![H](hospital-2522-H.jpg) |
| Chodba A · pohled k recepci | ![R5](hospital-2537-R5.jpg) | ![H](hospital-2537-H.jpg) |
| Chodba A · konec otočky | ![R5](hospital-2600-R5.jpg) | ![H](hospital-2600-H.jpg) |
| Sesterna · vstup | ![R5](hospital-2805-R5.jpg) | ![H](hospital-2805-H.jpg) |
| Kaple · blesk | ![R5](chapel-1322-R5.jpg) | ![H](chapel-1322-H.jpg) |

### Pohled z vyšetřovny

Tato dvojice pochází ze samostatné kontrolní kamery v místnosti. Ve vyšetřovně byla tma. Jen u této kamery svítilo v obou verzích stejné kontrolní světlo. Ve hře, v hráčských záběrech ani v měřeních FPS žádné světlo nepřibylo. Hráčská trasa zůstává v chodbě. V [místní galerii](index.html) lze přepnout mezi pěti okamžiky.

| Původní R5 | High H |
| --- | --- |
| ![R5](side-2521-R5.jpg) | ![H](side-2521-H.jpg) |

## Provozní podmínky

| Trasa | R5 MHz | H MHz | R5 °C | H °C |
| --- | ---: | ---: | ---: | ---: |
| Nemocnice | 2409 / 2293 / 2298 | 2367 / 2318 / 2280 | 84,3 / 86,5 / 86,6 | 86,5 / 86,6 / 86,5 |
| Kaple | 2384 / 2321 / 2330 | 2388 / 2332 / 2321 | 86,4 / 86,5 / 86,5 | 86,5 / 86,5 / 86,5 |
| Třídírna | 2388 / 2351 / 2348 | 2390 / 2340 / 2354 | 86,3 / 86,5 / 86,5 | 86,5 / 86,5 / 86,4 |
| Kino | 2378 / 2350 / 2343 | 2387 / 2359 / 2354 | 86,4 / 86,4 / 86,3 | 86,4 / 86,5 / 86,6 |

Hodnoty v jednotlivých sloupcích jsou průměry během každého průchodu, se vzorkováním po 500 ms. Takty se měnily s teplotou a provozem notebooku. Výsledky nejsou přepočítané na stejnou frekvenci. Rozdíly několika FPS mohou odpovídat běžnému rozptylu.

Původní soukromý Field 02 R5 používá zdroj `1f3ac852`, High H používá `412eb407`. Přesné hashe EXE, PCK a obou neveřejných ZIPů jsou v [manifestu](../../../CURRENT.json). Veřejné vydání Ledger 05 se nezměnilo.
