# Chůze ve čtyřech případech · 0.15.3-dev

[Balíček a kontrolní součty](package.json) · [Data včetně nejpomalejších snímků](data/replay/summary.json) · [Předchozí měření](../atlas-0.15.2/vykon.md)

Windows x64, Ryzen 9 7845HX, GeForce RTX 4060 Laptop GPU, ovladač 617.42, Vulkan Forward+. Nativní 1920 × 1080 High, FOV 75°, MSAA 2×, volumetrická mlha, SSR a SDFGI. Dynamické rozlišení, VSync a limit snímkové frekvence vypnuté. Jeden průchod každou mapou ve staženém sestavení. Po odlišném průběhu interakcí se část tras liší. Pro porovnání verzí viz druhou tabulku.

| Mapa | Snímků | FPS | 1% low | 0,1% low | P95 ms | P99 ms | Maximum ms |
|---|---:|---:|---:|---:|---:|---:|---:|
| Nemocnice | 13452 | 103,48 | 70,9 | 51,77 | 11,8 | 12,99 | 38,25 |
| Kino | 14637 | 112,6 | 75,36 | 52,41 | 10,8 | 11,98 | 33,69 |
| Třídírna | 16468 | 126,68 | 80,71 | 65,88 | 10,11 | 11,38 | 30,17 |
| Kaple | 13538 | 104,14 | 71,95 | 51,31 | 11,49 | 12,62 | 27,06 |

## Srovnatelné úseky od začátku měření

Stejný záznam kláves kvůli novému průběhu přiblížení nemusí zachovat stejnou trasu. Například v nemocnici se na sesterně po interakci změnilo načasování deníku. Celých 130 sekund proto popisuje jen daný běh. Pro porovnání obou verzí používáme souvislý začátek do interakce před prvním rozdílem přes 15 cm v ušlé vzdálenosti nebo rozdílným stavem deníku po 12 společných krocích. [Výpočet](../../tools/latency/frame_stability/matched_153.py) · [Podrobný výstup](data/replay/matched.json)

| Mapa | Krok | Metry dříve → nyní | FPS dříve → nyní | 1% low dříve → nyní | Medián vrstvy ruky v ms dříve → nyní |
|---|---:|---:|---:|---:|---:|
| Nemocnice | 3138 | 66,04 → 66,04 | 111,17 → 109,28 | 66,71 → 68,38 | 0,251 → 0,242 |
| Kino | 4602 | 103,66 → 103,66 | 106,47 → 107,59 | 72,68 → 72,49 | 0,257 → 0,246 |
| Třídírna | 3341 | 80,22 → 80,22 | 115,29 → 116,73 | 77,3 → 78,46 | 0,258 → 0,243 |
| Kaple | 2472 | 59,35 → 59,35 | 101,84 → 103,46 | 70,87 → 72,13 | 0,259 → 0,248 |

Ve srovnatelném úseku chodby A mezi kroky 2 407 a 2 804 vyšel medián GPU času hlavního pohledu 10,26 ms, vrstva ruky měla 0,24 ms. Už samotný hlavní pohled v tomto úseku překračuje 8,33 ms pro 120 FPS. Nejdelší jednotlivý snímek v nemocnici trval 38,25 ms při interakci na sesterně. Z události nelze určit příčinu prodlevy. U vrstvy ruky se počítá medián nenulových měření. Údaje z jednotlivých průchodů nejsou důkazem příčinné souvislosti.

## Celé běhy se stejnými vstupy jako v 0.15.2

Časy v této tabulce zahrnují také části s jinou polohou hráče a jinak dlouhým čtením deníku.

| Trasa a vstupy | Záznam | FPS dříve → nyní | 1% low dříve → nyní | Metry | Příkon GPU během trasy |
|---|---|---:|---:|---:|---|
| [N113-AAA8T-A](inputs/N113-AAA8T-A.json.gz) | [Časy](data/replay/N113-AAA8T-A/samples.csv.gz) · [GPU](data/replay/N113-AAA8T-A/nvidia.csv) · [Log](data/replay/N113-AAA8T-A/run.txt) | 108,39 → 103,48 | 68,21 → 70,9 | 106,1 | 53,96 až 60,81 W |
| [N213-AD4CK-A](inputs/N213-AD4CK-A.json.gz) | [Časy](data/replay/N213-AD4CK-A/samples.csv.gz) · [GPU](data/replay/N213-AD4CK-A/nvidia.csv) · [Log](data/replay/N213-AD4CK-A/run.txt) | 108,38 → 112,6 | 71,49 → 75,36 | 114,64 | 54,06 až 55,69 W |
| [N313-AD885-A](inputs/N313-AD885-A.json.gz) | [Časy](data/replay/N313-AD885-A/samples.csv.gz) · [GPU](data/replay/N313-AD885-A/nvidia.csv) · [Log](data/replay/N313-AD885-A/run.txt) | 117,53 → 126,68 | 76,26 → 80,71 | 129,74 | 53,19 až 56,1 W |
| [N413-AED43-A](inputs/N413-AED43-A.json.gz) | [Časy](data/replay/N413-AED43-A/samples.csv.gz) · [GPU](data/replay/N413-AED43-A/nvidia.csv) · [Log](data/replay/N413-AED43-A/run.txt) | 103,56 → 104,14 | 68,03 → 71,95 | 123,37 | 53,98 až 56,8 W |

Hranici stabilních 120 až 144 FPS žádná trasa neudržela. Za 120 FPS se musí snímek vejít do 8,33 ms, při 144 FPS do 6,94 ms. Výsledky pocházejí ze samostatných běhů na notebooku s proměnlivým příkonem. Malé rozdíly nelze připsat samotné animaci ruky.

## Jak měření zopakovat

Použij [ovladač vstupů](../../tools/latency/frame_stability/replay_151.gd) v izolované kopii exportu. Rozbal vstup příslušného kódu jako `walk.json` do složky výstupu, registruj ovladač přes `override.cfg` jako autoload `AstraTest` a předej `-- --data-dir=... --out=... --solve=KÓD`. Vypni nahrávání a nepoužívej pevný časový krok. Testovací konfiguraci nepřidávej do distribuční složky.

Po zahřátí následuje 7 800 fyzikálních kroků, přibližně 130 s na mapu. Předem zaznamenané vstupy řídí pohyb hráče bez synchronního navigátoru. Započítává se i otevření deníku, změna výbavy, otáčení, získání důkazů a změny počasí. Výpočet používá [stejný skript](../../tools/latency/frame_stability/summarize_151.py) jako minulá verze. Pro 1% low se vydělí 1 000 průměrem délek nejpomalejšího procenta snímků v ms. P99 je naopak hranice, pod kterou se vejde 99 % délek snímků. Video z galerie je samostatný běh s pevným krokem.
