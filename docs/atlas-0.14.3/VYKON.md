# Měření na RTX 4060 Laptop · 0.14.3-dev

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
