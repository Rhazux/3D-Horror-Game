# Výkon 0.15.4-dev · 13. prosince 2026

A je 0.15.3-dev (54493ce), B je [export 0.15.4-dev](package.json). Každý řádek zahrnuje tři jízdy danou verzí. Nativní 1920 × 1080 High, FOV 75°, Vulkan Forward+, MSAA, SDFGI, SSR a volumetrická mlha, bez VSync, dynamického rozlišení a limitu FPS. Ryzen 9 7845HX a RTX 4060 Laptop. RTX 5070 Ti s 9800X3D a 1440p jsme neměli k dispozici.

| Verze | FPS | 1% low | 0,1% low | P95 ms | P99 ms | max ms | >16,67 ms | >33,33 ms |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Nemocnice A | 132,08 | 76,78 | 39,54 | 9,85 | 11,02 | 55,77 | 15 | 4 |
| Nemocnice B | 132,35 | 81,46 | 50,66 | 9,76 | 10,90 | 28,59 | 12 | 0 |
| Kino A | 131,07 | 86,57 | 57,12 | 8,75 | 10,33 | 25,89 | 3 | 0 |
| Kino B | 140,49 | 87,49 | 50,65 | 8,26 | 9,77 | 29,51 | 6 | 0 |
| Třídírna A | 138,66 | 90,28 | 57,76 | 8,59 | 9,84 | 30,11 | 3 | 0 |
| Třídírna B | 145,00 | 92,67 | 61,21 | 8,28 | 9,48 | 27,61 | 3 | 0 |
| Kaple A | 126,99 | 83,00 | 53,21 | 9,32 | 10,59 | 27,27 | 4 | 0 |
| Kaple B | 133,62 | 84,92 | 53,25 | 8,82 | 10,32 | 30,30 | 3 | 0 |

## Co stojí čas

V sesterně po sebrání záznamu byl v okně fyzikálních kroků 3038–3049 nejdelší snímek před úpravou 42,879 / 55,765 / 36,594 ms. Po ní 16,762 / 16,302 / 17,294 ms. Zátěž šla reprodukovat při vytváření přehrávače AP-2. V oddělené diagnostice měl celý snímek asi 37 ms, hlavní GPU pohled asi 8 ms. Přípravu rozhraní a záznamu nyní rozkládáme do startu a pohybu při zvednutí. Přerušení ruší přípravu. Změnu dokládá opakování na stejném místě, původní historický snímek 38,25 ms nemá kompletní trasu volání.

Na ostatních třech mapách se snížil medián počtu trojúhelníků ve snímku, například v kině z 1,97 na 1,25 milionu. Menší dávky přidaly práci CPU, v kině z 471 na 726 volání vykreslení. Příprava mapy tam trvá o 1,26 s déle, ve třídírně o 1,35 s a v kapli o 2,45 s. Kino má šest snímků nad 16,67 ms místo tří a slabší 0,1% low. U nemocnice se zlepšily výkyvy, průměr je prakticky stejný. Ani jedna mapa stabilně neudrží 120–144 FPS ani 100 FPS v 1% low.

| Verze | CPU render ms | GPU ms | ruce ms | vytížení % | W | °C | RAM MiB | VRAM MiB | načtení ms |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Nemocnice A | 1,29 | 6,53 | 0,20 | 98,50 | 82,48 | 86,51 | 2344,30 | 1969,10 | 10251 |
| Nemocnice B | 1,26 | 6,53 | 0,20 | 98,45 | 82,37 | 86,50 | 2360,10 | 1959,56 | 9653 |
| Kino A | 1,24 | 7,00 | 0,20 | 98,47 | 85,50 | 86,52 | 2274,10 | 1318,31 | 10528 |
| Kino B | 1,32 | 6,48 | 0,20 | 98,11 | 86,46 | 86,53 | 2263,30 | 1316,79 | 11788 |
| Třídírna A | 1,12 | 6,43 | 0,20 | 97,98 | 85,21 | 86,57 | 2263,00 | 1328,27 | 9811 |
| Třídírna B | 1,19 | 6,16 | 0,20 | 98,16 | 85,60 | 86,58 | 2319,30 | 1328,30 | 11163 |
| Kaple A | 1,13 | 7,18 | 0,21 | 98,64 | 85,55 | 86,52 | 2285,80 | 1276,41 | 10651 |
| Kaple B | 1,20 | 6,80 | 0,20 | 98,00 | 85,80 | 86,52 | 2312,40 | 1276,38 | 13099 |

Mediány časů hlavního viewportu nezahrnují celý snímek. CPU a GPU pracují souběžně. Senzory NVIDIA po 500 ms uvádějí medián ze tří průměrů během jízd. U RAM jde o medián maxim pracovní sady procesu včetně načítání, u VRAM o špičku hlášenou Godotem. Celkové využití paměti GPU i počty objektů, pipeline, čas fyziky a procesní čas jsou v [datech jednotlivých jízd](data/runs.csv). Načtení je medián do odemčení úvodního spisu.

## Hranice měření

[Ovladač tras](../../tools/latency/frame_stability/routes_154.gd) přehrává [vstupy](../atlas-0.15.3/inputs) v exportu. Šest sekund zahřátí, 60 fyzikálních kroků za sekundu, nemocnice 52 s a 65,96 m, další lokace po 23 s a 34,57 / 35,68 / 38,03 m. První snímek při přechodu na měření se vynechává. FPS je 1000 děleno průměrem délek snímků v ms. Low používá průměr nejpomalejšího procenta či promile zaokrouhleného nahoru. P95 a P99 jsou percentily času. Snímky ze tří jízd se pro každou verzi spojují. Pořadí A/B se střídalo. Poslední pár nemocnice se měřil po přerušení v nové relaci, během části testů běžely i samostatné procesy pro ovládání případů. Malé rozdíly mohou být šum. Starší pracovní exporty a nedokončené běhy nejsou v tabulce.

[Porovnání kamer](data/routes.csv) používá poslední záznam každého společného fyzikálního kroku. Největší rozdíl poloh 0,1 mm, úhly se shodují v přesnosti CSV, v posledním páru kaple se příznak deníku lišil v jednom kroku. Ne všechny kroky mají vykreslený snímek. Hra v každém běhu hlásila nulový počet chybných kamer. Služebna má [samostatný test deseti pohledů](data/office.txt), bez trojice chodeckých tras.

## Další práce

Při využití GPU asi 98 % zbývá největší prostor ve světlech, stínech a GI. V diagnostickém pohledu na chodbu A bylo při zachování všeho přibližně 7,9 ms, bez SDFGI 6,6 ms a bez stínů lamp 5,6 ms. Vypnutí occlusion cullingu zhoršilo výsledek na 9,7 ms. Jde o oddělené zásahy, jejich úspory se nesčítají. Zahřívání u pultu zkreslilo první kontrolní bod. [Chodba A](data/isolate0.csv) · [Kaple](data/isolate3.csv). Ve hře zůstávají efekty zapnuté. Vzorky při pevném pohledu nepokrývají přesný čas každého shaderu ani veškerou práci ovladače.

Nejdražší jednotlivé [kontrolní pohledy](data/views.txt) ve verzi B byly chodba A 8,34 ms, pokladna kina 7,27 ms, oddělení doporučených zásilek 7,16 ms a sakristie označená Vestry 7,36 ms. Ve služebně vyšel nejvýše archiv 2,39 ms. Tyto údaje nejsou FPS z chůze. Příští měření by mělo oddělit přípravu statických dávek od importu a prověřit ukládání předpočítané geometrie mimo kritickou cestu načtení.

## Ověření rozsahu

Během jízd vzrostlo počítadlo pipeline o 26 až 29. Samotný přírůstek neprokazuje, že kompilace byla příčinou konkrétního propadu. Hrubé vzorky jednotlivých snímků, RSS a NVIDIA jsou v souborech data/native*-*.csv.gz. Spuštění na izolovaném profilu používá kopii EXE a PCK, externí autoload AstraTest s routes_154.gd a rozbalený vstup walk.json v adresáři běhu. Přepínače za oddělovačem jsou --out=, --solve= a --data-dir=. Pro měření nepoužívat --fixed-fps. V distribučním ZIPu tyto testovací ovladače nejsou.
