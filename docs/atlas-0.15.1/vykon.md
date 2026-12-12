# Nativní 1080p High · 0.15.1-dev

Windows x64, Ryzen 9 7845HX, GeForce RTX 4060 Laptop GPU, Vulkan Forward+, ovladač 617.42, 1920 × 1080, měřítko 1, FOV 75°, MSAA 2×, volumetrická mlha, SSR a SDFGI. Bez dynamického rozlišení, synchronizace a omezovače FPS. Zdrojem byla [stažená distribuce](package.json). Napájecí limity zůstaly pod kontrolou notebooku.

## Všechny snímky hry

| Mapa | Snímků | FPS | 1% low | 0,1% low | P95 ms | P99 ms | Maximum ms |
|---|---|---|---|---|---|---|---|
| Nemocnice | 13983 | 107,57 | 68,04 | 47,93 | 12,12 | 13,37 | 28,27 |
| Kino | 13929 | 107,15 | 71,18 | 47,78 | 11,39 | 12,73 | 31,83 |
| Třídírna | 14966 | 115,13 | 76,22 | 54,69 | 10,72 | 12,00 | 27,27 |
| Kaple | 13333 | 102,57 | 67,67 | 43,82 | 11,74 | 13,13 | 27,29 |

120 FPS dovoluje 8,33 ms na snímek, 144 FPS jen 6,94 ms. Průměr představuje počet snímků za celou měřenou dobu. Pro low se počítá 1000 děleno průměrným trváním nejpomalejšího procenta nebo promile snímků. P95 a P99 jsou percentily délky snímku. Počty zahrnují přepínání výbavy, otáčení, chůzi, běh, nálezy, zápis do deníku i atmosférické události.

| Mapa | m | Nad 8,33 ms | Nad 6,94 ms | Nad 16,67 ms | Nad 33,33 ms | Záznamů včetně zadání |
|---|---|---|---|---|---|---|
| Nemocnice | 179,0 | 9206 | 13200 | 9 | 0 | 7 |
| Kino | 191,0 | 10977 | 13489 | 10 | 0 | 8 |
| Třídírna | 197,9 | 8906 | 14234 | 6 | 0 | 7 |
| Kaple | 160,9 | 11681 | 13209 | 15 | 0 | 11 |

## Zátěž GPU

Trojice hodnot jsou minimum / průměr / maximum. Limit je aktuální vynucený strop, který hlásí ovladač. Údaj o omezení příkonem představuje podíl půlsekundových odečtů s aktivním sw_power_cap.

| Mapa | Příkon W | Limit W | Takt MHz | Teplota °C | Průměrné vytížení | Omezení příkonem | Tepelné omezení HW |
|---|---|---|---|---|---|---|---|
| Nemocnice | 53,8 / 57,5 / 69,6 | 55,0 / 63,6 / 98,8 | 1830,0 / 1954,7 / 2175,0 | 74,0 / 75,5 / 77,0 | 98,9 % | 80,0 % | 0,0 % |
| Kino | 53,8 / 54,9 / 56,3 | 55,0 / 55,0 / 55,0 | 1770,0 / 1874,0 / 1995,0 | 75,0 / 76,6 / 78,0 | 98,9 % | 99,6 % | 0,0 % |
| Třídírna | 53,0 / 54,9 / 56,2 | 55,0 / 55,0 / 55,0 | 1785,0 / 1871,2 / 1995,0 | 77,0 / 77,8 / 79,0 | 98,8 % | 100,0 % | 0,0 % |
| Kaple | 54,1 / 55,0 / 57,6 | 55,0 / 55,0 / 55,0 | 1755,0 / 1854,3 / 1995,0 | 77,0 / 78,4 / 79,0 | 98,8 % | 100,0 % | 0,0 % |

### Časy vykreslování v ms

Medián kladných měření časovače daného viewportu. U terminálu se počítá období animace. Po usazení se již vykreslený rám s rukama používá znovu. Měření z jednotlivých viewportů jsou asynchronní a nelze je sčítat.

| Mapa | Hlavní GPU | Hlavní CPU render | Ruka GPU | Terminál GPU | Snímků s rukou | Snímků s J |
|---|---|---|---|---|---|---|
| Nemocnice | 8,335 | 1,269 | 0,227 | 1,309 | 12038 | 1850 |
| Kino | 8,578 | 1,051 | 0,246 | 1,334 | 11943 | 1986 |
| Třídírna | 7,835 | 1,108 | 0,239 | 1,295 | 13233 | 1733 |
| Kaple | 8,975 | 1,102 | 0,243 | 1,342 | 10720 | 2613 |

## Nejdelší intervaly a první přepnutí

| Mapa | Nejdelší interval, tick | Operace | Stav bouřky | GPU hlavní ms | FPS mimo J | 1% low mimo J |
|---|---|---|---|---|---|---|
| Nemocnice | 3043 | input_interact | klid | 9,55 | 106,6 | 70,3 |
| Kino | 2947 | input_interact | klid | 7,12 | 104,9 | 74,8 |
| Třídírna | 3562 | input_interact | klid | 6,61 | 113,4 | 79,0 |
| Kaple | 822 | input_interact | klid | 8,47 | 101,0 | 72,0 |

Maxima v prvních půlsekundových oknech výměny nástrojů v ms. Baterka je na začátku v ruce, poslední sloupec znamená první návrat k ní. Během oken se postava může pohybovat. Jde o čas celé hry v daném okamžiku.

| Mapa | Tyčinka | Štětec | Fotoaparát | Pinzeta | Páska | Baterka |
|---|---|---|---|---|---|---|
| Nemocnice | 13,24 | 12,11 | 13,37 | 10,98 | 11,91 | 12,31 |
| Kino | 12,48 | 11,75 | 13,68 | 13,27 | 12,49 | 10,81 |
| Třídírna | 12,10 | 11,20 | 10,40 | 11,57 | 10,26 | 11,24 |
| Kaple | 12,85 | 12,59 | 12,70 | 12,95 | 12,07 | 10,63 |

## Jak test zopakovat

Každému běhu předcházelo 30 s zahřátí v úvodním spisu. Následuje 7 800 fyzikálních kroků při 60 Hz. Hra přehrává [předem připravené vstupy](inputs) s orientací kamery a hranami akcí. Fyzika a kolize zůstávají aktivní. Vyhledávání trasy proběhlo před měřením. Při průchodu se nepřemisťuje postava zadáním souřadnic, nečte se obraz z GPU ani se nezapisuje film. Na rozdíl od [starých dlouhých průchodů](../atlas-0.14.4.8/dlouhe-trasy.md) nevstupuje do časů žádný synchronní navigátor. Starou pauzu 1 599,8 ms nelze vydávat za zrychlení rendereru.

Čas měříme mezi voláními herní smyčky. Zahrnuje režii sběru čítačů. Nejde o přímé měření prezentace snímků na displeji. Každá mapa má jeden zaznamenaný průchod. Příkon a frekvence se mezi průchody mění, proto tabulky nejsou přímým A/B testem verzí. Žádné zpomalení jsme z celkového výsledku neodstraňovali. Časovač každého snímku je v samples.csv.gz.

[Postup a příkazy](../../tools/latency/frame_stability/README.md) · [Výpočet výsledků](../../tools/latency/frame_stability/summarize_151.py) · [Souhrnná data](data/replay/summary.json)

- [Nemocnice · N113-AAA8T-A](data/replay/N113-AAA8T-A/run.txt) · [snímky](data/replay/N113-AAA8T-A/samples.csv.gz) · [telemetrie](data/replay/N113-AAA8T-A/nvidia.csv) · [vstupy](inputs/N113-AAA8T-A.json.gz)
- [Kino · N213-AD4CK-A](data/replay/N213-AD4CK-A/run.txt) · [snímky](data/replay/N213-AD4CK-A/samples.csv.gz) · [telemetrie](data/replay/N213-AD4CK-A/nvidia.csv) · [vstupy](inputs/N213-AD4CK-A.json.gz)
- [Třídírna · N313-AD885-A](data/replay/N313-AD885-A/run.txt) · [snímky](data/replay/N313-AD885-A/samples.csv.gz) · [telemetrie](data/replay/N313-AD885-A/nvidia.csv) · [vstupy](inputs/N313-AD885-A.json.gz)
- [Kaple · N413-AED43-A](data/replay/N413-AED43-A/run.txt) · [snímky](data/replay/N413-AED43-A/samples.csv.gz) · [telemetrie](data/replay/N413-AED43-A/nvidia.csv) · [vstupy](inputs/N413-AED43-A.json.gz)

## Co v jednotlivých pohledech stojí čas

Samostatné diagnostické běhy s kamerou v pevném místě a malým otáčením. Každý sloupec znamená vlastní variantu. Po 65 ustalovacích snímcích je uveden medián následujících 80 GPU časů v ms. Sloupec materiálů vypíná normálovou a roughness mapu u sloučených povrchů s albedem. Sloupec stínů vypíná stíny viditelných lokálních světel. Obsah distribuované hry se při těchto testech nemění.

| Pohled | Plný začátek | Bez části map materiálů | Bez stínů lokálních světel | Bez okluze | Plný konec |
|---|---:|---:|---:|---:|---:|
| Nemocnice, pult | 9,66 | 9,13 | 7,47 | 9,99 | 9,87 |
| Nemocnice, chodba | 11,49 | 10,69 | 7,85 | 11,55 | 11,50 |
| Nemocnice, oddělení | 10,01 | 9,25 | 7,73 | 10,25 | 10,01 |
| Kaple, vstup | 8,50 | 7,29 | 7,68 | 8,73 | 8,51 |
| Kaple, loď | 7,87 | 6,81 | 7,20 | 7,93 | 7,79 |

[Úplný rozpis nemocnice](data/replay/cost-N113-AAA8T-A.csv) · [Úplný rozpis kaple](data/replay/cost-N413-AED43-A.csv)

U všech čtyř map přesahuje 99. percentil délky snímku rozpočet 8,33 ms. Rozsah 120–144 FPS není stabilní na žádné z nich. Ve třech průchodech hlásil ovladač vynucený strop 55 W po celou dobu měření. V nemocnici se měnil od 98,8 do 55 W. Vytížení GPU se v průměru pohybovalo kolem 99 %. V chodbě stojí samotný vykreslovací průchod při plné kvalitě víc než rozpočet celého snímku. V kapli mají ve vzorkovaných pohledech větší vliv materiály. Vypínání stínů, zjednodušování povrchů ani skrytí rukou proto nepoužíváme jako způsob splnění cíle.

Ruka stojí v typickém snímku přibližně 0,23–0,25 ms. Odstranili jsme opakované přepisování stejného režimu viewportu a mezikroky polohy a měřítka, které hráčova projekce ve stejném snímku přepsala. Nejdelší intervaly všech čtyř tras připadly na okna po interakci. V nemocnici měly tři nejdelší intervaly 28,27, 27,19 a 25,56 ms. Dva souvisejí se zobrazením deníku. Samotné časové souběhy neoddělují sestavení rozhraní, synchronizaci GPU, ukládání a fyziku. Užitečné další měření je profil jednotlivých kroků otevření dokumentu, vedle toho ověření opakovaného vykreslování stínů statických světel při změně směru pohledu.

### První dokument

Při samostatném testu byl ve vyrovnávací paměti model složky a při otevření se zkontroloval titul i text skutečného dokumentu. Ze 103 zaznamenaných intervalů měl nejdelší 27,653 ms, počitadlo kompilovaných grafických pipeline se mezi prvním a posledním snímkem nezvýšilo. Tento test sleduje otevření, nikoliv dobu načítání mapy. [Intervaly](data/replay/folio.csv) · [Kontrola textu a výbavy](data/replay/folio.txt)

Pro RTX 5070 Ti s Ryzenem 7 9800X3D zde není měření. Cíl 144 FPS při 1440p High nebo Ultra z tohoto notebooku nelze potvrdit.

### Kde ještě zůstává problém

- V průchodu nemocnicí ohlásila fyzika jednou `SelfList<GodotBody3D>::List::add` s podmínkou `p_elem->_root`. Stejné hlášení se objevilo při přípravě trasy bez grafiky. Trasa pokračovala do konce. Přesná příčina není potvrzená.
- Při natáčení kaple ohlásil Vulkan `uniform_set is null`. Ve zvláštním zopakování prvních 13 dávek vstupů stejného případu N413-AAAD4-A jsme ho zachytili 285krát při pevném kroku 20 FPS, ani jednou při pevných 60 FPS a ani jednou při proměnlivém tempu s horním limitem 90 FPS. V kontrolním běhu verze 0.15.0 při pevných 20 FPS se hlášení neobjevilo. Vzorkované snímky filmu ukazují scénu i ruku, ale příčina chyby a případný dopad na každý snímek zůstávají otevřené. Záznam není benchmark.
- Obě hry spuštěné přes `--case-code` skončily po znovuotevření archivu s návratovým kódem 0. Při ukončení vypisuje Godot chyby uvolnění zdrojů. Podrobný výpis přímého spuštění jmenuje `player.gd`, `records_office_world.gd` a `case_menu.gd`. Kontrolní start do běžné služebny, Space a ukončení proběhly bez těchto chyb. Při vývoji zkontrolovat zejména životnost objektů vytvořených ještě před odbočkou z úvodu do případu.
- Jména některých sousedních prostor a titulek uzavřeného spisu zůstávají matoucí. [Pozorování při hraní](prvni-hrani.md)
