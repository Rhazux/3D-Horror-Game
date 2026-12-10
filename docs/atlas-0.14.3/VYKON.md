# Měření na RTX 4060 Laptop · 0.14.3.7-dev

[Stažený Windows export V](../../wiki/technika/prejimka-v0-14-3-7.md) · [Všech osm běhů](data/trasy-v.csv) · [142 oken kolem vstupů a událostí](data/akce-v.csv) · [Předchozí U](data/trasy-u.csv) · [Události U](data/akce-u.csv)

Ryzen 9 7845HX, RTX 4060 Laptop, Vulkan Forward+, 1920 × 1080 High, škála 1,0, bez automatické změny rozlišení, limitu FPS a VSync. Každý výjezd používá nový proces a izolovaný profil. Po doběhnutí technických testů se na oddělené ploše Windows spouštěla vždy jedna grafická instance. Zvukový ovladač byl Dummy. Uživatelský profil ani nastavení na hlavní ploše se neměnily. Jde o přehrání vstupů v exportu. Předchozí výsledky při jiném provozním zatížení nelze přímo připsat změně jednoho efektu.

Série A má pořadí nemocnice, kino, třídírna, kaple. Série B šla opačně. Čtení a návraty do J proběhly na všech trasách. Shoda vstupních souborů byla ověřena po bajtech. U každé mapy byl stejný případ i ušlá vzdálenost. Společné FPS vychází z celkového počtu snímků děleného časem obou běhů.

| Mapa | FPS A | FPS B | FPS celkem | 1 % low A/B | 0,1 % low A/B | P99 ms A/B | Nejhorší ms | RAM / VRAM MiB max | Načtení s A/B |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Nemocnice | 109.7 | 89.6 | 99.7 | 69.2 / 26.7 | 45.2 / 15.4 | 12.78 / 27.40 | 87.72 | 1840 / 1749 | 6.88 / 8.41 |
| Kino | 105.7 | 83.6 | 94.7 | 71.5 / 33.8 | 48.7 / 19.4 | 12.69 / 23.51 | 77.95 | 1819 / 1236 | 8.47 / 9.16 |
| Třídírna | 110.6 | 89.3 | 99.9 | 47.2 / 34.6 | 33.0 / 20.5 | 17.51 / 23.05 | 112.61 | 1821 / 1232 | 8.23 / 8.69 |
| Kaple | 94.1 | 87.3 | 90.7 | 37.0 / 29.7 | 21.7 / 15.9 | 21.74 / 24.99 | 109.61 | 1818 / 1201 | 9.25 / 9.32 |

**Stabilních 120 FPS nebylo dosaženo.** Druhý běh každé mapy byl pomalejší. Nejdelší snímek ve třídírně B trval 112,61 ms v průběhu práce s předmětem. V kapli B trval nejhorší snímek 109,61 ms při chůzi. Průměrné měřené časy GPU v obou sériích se pohybovaly kolem 8–9 ms. Samy nevysvětlují jednotlivé dlouhé prodlevy. Uvedené maximum GPU a délka snímku nemusí patřit ke stejnému vykreslovanému snímku. Z těchto běhů nelze určit jedinou příčinu. Na systémovém disku během testů zbýval přibližně 1 GB. RTX 5070 Ti nebyla k dispozici.

V nemocnici bylo kolem prvního čtení nejdelší okno snímku 28,46 ms a 33,57 ms. V kině 34,74 ms a 43,27 ms. Při samostatném otevření J v kině šlo o 24,00 ms a 42,74 ms. Okna zahrnují jeden fyzikální krok před vstupem a 36 kroků po něm. Čísla nepředstavují dobu od stisku do prvního pixelu na monitoru. Vedle práce s předměty obsahují tabulky také oba záblesky, žádost o fyzickou událost a práci s baterkou.

## Dřívější měření v J

Měřená herní revize je J, `45f95c3`. Pozdější K upravuje v herních skriptech pouze rozvržení laboratoře. Ta na těchto trasách není otevřená.

Ryzen 9 7845HX, RTX 4060 Laptop, Vulkan Forward+, 1920 × 1080 High, nativní škála 1,0. Bez dynamického rozlišení, VSync a omezení FPS. Měření používá jednu grafickou instanci a opakovaný záznam vstupu. Každý výjezd spouští nový proces s odděleným profilem. Systémové a ovladačové cache se nemažou. Dvě série mají obrácené pořadí map.

[Data běhů](data/vykon.csv) · [Události](data/akce.csv) · [Časy jednotlivých snímků](data/benchmark/) · [Totožné vstupy 0.14.2](../atlas-0.14.2/data/benchmark/) · [Přehrávač](../../tools/latency/input_replay_142.gd) · [Sestavení enginu](../../tools/engine/README.md)

## Výsledky

Původní sloupec je nové měření 0.14.2 na stejném počítači. A a B označují opakování stejného 0.14.3-dev. Všechny tři průchody na mapě otevřely tři obrazovky a skončily se třemi záznamy včetně úvodního popisu. Vzdálenost pochází ze skutečného pohybu postavy.

|Mapa|Běh|m|FPS|1 % low|0,1 % low|P99 ms|Max ms|RAM MiB|VRAM MiB|Načtení s|GPU ms|Volání|
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
|Nemocnice|0.14.2|48.139|121.3|74.2|56.68|12.307|22.515|1847.8|1768.8|6.13|7.63|994.26|
|Nemocnice|A|48.104|105.85|68.67|43.58|12.958|35.394|1844.3|1749.0|7.18|8.75|1189.4|
|Nemocnice|B|48.104|106.79|69.91|53.45|12.986|24.611|1852.3|1747.9|6.97|8.67|916.72|
|Kino|0.14.2|98.299|125.33|81.46|54.53|10.966|27.354|1792.1|1255.0|6.84|7.42|823.4|
|Kino|A|98.299|114.56|76.66|54.27|11.844|29.361|1830.8|1232.8|6.82|8.13|825.48|
|Kino|B|98.299|108.76|75.39|54.45|12.226|29.208|1810.7|1234.2|7.79|8.57|808.67|
|Třídírna|0.14.2|157.488|122.57|82.13|63.3|11.257|32.134|1766.9|1250.1|6.86|7.57|711.61|
|Třídírna|A|157.488|119.15|81.39|68.21|11.508|25.926|1820.4|1232.7|7.56|7.8|744.69|
|Třídírna|B|157.488|118.54|81.32|68.02|11.537|26.573|1793.9|1232.7|8.08|7.83|742.04|
|Kaple|0.14.2|118.970|111.92|76.37|65.63|12.369|23.979|1766.6|1220.5|8.05|8.31|769.4|
|Kaple|A|118.970|110.99|72.6|57.61|12.883|29.338|1785.9|1201.2|7.83|8.38|790.97|
|Kaple|B|118.970|109.94|74.44|58.96|12.599|30.276|1791.8|1199.8|8.16|8.46|800.75|

## Rozdíl vůči opakovanému měření 0.14.2

- Nemocnice 106.3 FPS ze dvou běhů (-15.0 FPS). Načtení 7.07 s oproti 6.13 s.
- Kino 111.7 FPS ze dvou běhů (-13.7 FPS). Načtení 7.30 s oproti 6.84 s.
- Třídírna 118.8 FPS ze dvou běhů (-3.7 FPS). Načtení 7.82 s oproti 6.86 s.
- Kaple 110.5 FPS ze dvou běhů (-1.5 FPS). Načtení 8.00 s oproti 8.05 s.

## Metoda a omezení

Vstupy obsahují směr pohledu, chůzi a klávesy. Krok fyziky je 144 Hz. Vzorky začínají po úvodní kartě a končí na konci trasy. Průměr FPS je počet snímků dělený časem. Low je převrácená průměrná doba nejpomalejšího procenta nebo promile snímků. P99 je čas snímku na 99. percentilu. RAM znamená špičku pracovní sady procesu, VRAM maximum hlášené Godotem. Výsledek není celková obsazenost paměti karty. Čas načtení končí odemčením úvodního listu.

Tabulka akcí pokrývá jeden krok před vstupem až 36 kroků po něm, včetně výzev k fyzické události a dvěma zábleskům. Zachycuje nejdelší snímek, nikoliv měření odezvy zvukového zařízení. Záznam kroků předchází prvnímu zobrazení karty. Počet otevření je ve sloupci desk_opens. Provozní záznamy zůstávají místní.

Časování GPU i výkon notebooku závisí na provozních podmínkách. Při bězích probíhala také práce na dokumentaci. První pokus původní nemocnice 0.14.2 nedokončil trasu v limitu 225 sekund. V tabulce je až dokončené opakování. RTX 5070 Ti při 1440p nebyla k dispozici. Průměr přes 120 FPS neprokazuje stabilitu při 120 FPS.

## Geometrie před a po změně

Srovnání ve stejném procesu tvorby scén bez vykreslování je v [profilu](data/geometrie.csv). Přepínače A vypínají nové slučování opakovaných dílů, okluzi pevných stěn a sdílení lišt. Pořadí ABBA. Kontrolní průchod začíná a končí kinem. V tomto měření není GPU ani doba do odemčení spisu.

Zachované materiály, stíny a trojúhelníky mají přednost před snížením počtu uzlů. První pokus s rozdělením skupin přidal další dávky, proto se nyní slučují jen celé kompatibilní skupiny. Lišty dveří zůstávají pod pohybujícím se křídlem. Okluzní plochy jsou uvnitř plných úseků zdiva. Okna, průchody a promítací otvory zůstaly volné. Méně uzlů automaticky nezaručuje rychlejší snímek. Rozlišení ani dohled se nesnižovaly.
