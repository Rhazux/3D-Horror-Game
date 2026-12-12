# Chůze ve čtyřech případech · 0.15.2-dev

[Balíček a kontrolní součty](package.json) · [Data včetně nejpomalejších snímků](data/replay/summary.json) · [Předchozí měření](../atlas-0.15.1/vykon.md)

Windows x64, Ryzen 9 7845HX, GeForce RTX 4060 Laptop GPU, ovladač 617.42, Vulkan Forward+. Nativní 1920 × 1080 High, FOV 75°, MSAA 2×, volumetrická mlha, SSR a SDFGI. Dynamické rozlišení, VSync a limit snímkové frekvence vypnuté. Jeden průchod každou mapou ve staženém sestavení.

| Mapa | Snímků | FPS | 1% low | 0,1% low | P95 ms | P99 ms | Maximum ms |
|---|---:|---:|---:|---:|---:|---:|---:|
| Nemocnice | 14091 | 108,39 | 68,21 | 47,36 | 11,92 | 13,22 | 30,11 |
| Kino | 14088 | 108,38 | 71,49 | 50,27 | 11,27 | 12,66 | 31,29 |
| Třídírna | 15278 | 117,53 | 76,26 | 56,43 | 10,53 | 11,95 | 27,89 |
| Kaple | 13462 | 103,56 | 68,03 | 44,13 | 11,73 | 13,07 | 27,8 |

## Srovnání se stejnou trasou v 0.15.1

| Trasa a vstupy | Záznam | FPS dříve → nyní | 1% low dříve → nyní | Metry | Příkon GPU během trasy |
|---|---|---:|---:|---:|---|
| [N113-AAA8T-A](inputs/N113-AAA8T-A.json.gz) | [Časy](data/replay/N113-AAA8T-A/samples.csv.gz) · [GPU](data/replay/N113-AAA8T-A/nvidia.csv) · [Log](data/replay/N113-AAA8T-A/run.txt) | 107,57 → 108,39 | 68,04 → 68,21 | 178,98 | 52,09 až 69,75 W |
| [N213-AD4CK-A](inputs/N213-AD4CK-A.json.gz) | [Časy](data/replay/N213-AD4CK-A/samples.csv.gz) · [GPU](data/replay/N213-AD4CK-A/nvidia.csv) · [Log](data/replay/N213-AD4CK-A/run.txt) | 107,15 → 108,38 | 71,18 → 71,49 | 190,97 | 53,39 až 56,73 W |
| [N313-AD885-A](inputs/N313-AD885-A.json.gz) | [Časy](data/replay/N313-AD885-A/samples.csv.gz) · [GPU](data/replay/N313-AD885-A/nvidia.csv) · [Log](data/replay/N313-AD885-A/run.txt) | 115,13 → 117,53 | 76,22 → 76,26 | 197,86 | 49,15 až 56,88 W |
| [N413-AED43-A](inputs/N413-AED43-A.json.gz) | [Časy](data/replay/N413-AED43-A/samples.csv.gz) · [GPU](data/replay/N413-AED43-A/nvidia.csv) · [Log](data/replay/N413-AED43-A/run.txt) | 102,57 → 103,56 | 67,67 → 68,03 | 160,86 | 49,23 až 56,42 W |

Hranici stabilních 120 až 144 FPS žádná trasa neudržela. Za 120 FPS se musí snímek vejít do 8,33 ms, při 144 FPS do 6,94 ms. Výsledky pocházejí ze samostatných běhů na notebooku s proměnlivým příkonem. Malé rozdíly nelze připsat samotné animaci ruky.

## Jak měření zopakovat

Použij [ovladač vstupů](../../tools/latency/frame_stability/replay_151.gd) v izolované kopii exportu. Rozbal vstup příslušného kódu jako `walk.json` do složky výstupu, registruj ovladač přes `override.cfg` jako autoload `AstraTest` a předej `-- --data-dir=... --out=... --solve=KÓD`. Vypni nahrávání a nepoužívej pevný časový krok. Testovací konfiguraci nepřidávej do distribuční složky.

Po zahřátí následuje 7 800 fyzikálních kroků, přibližně 130 s na mapu. Předem zaznamenané vstupy řídí pohyb hráče bez synchronního navigátoru. Započítává se i otevření deníku, změna výbavy, otáčení, získání důkazů a změny počasí. Výpočet používá [stejný skript](../../tools/latency/frame_stability/summarize_151.py) jako minulá verze. Pro 1% low se vydělí 1 000 průměrem délek nejpomalejšího procenta snímků v ms. P99 je naopak hranice, pod kterou se vejde 99 % délek snímků. Video z galerie je samostatný běh s pevným krokem.
