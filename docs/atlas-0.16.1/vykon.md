# Windows · High v nativním 1080p

[Galerie](README.md) · [Časy podle místností a činností](data/metrics.json) · [Záznamy](data/) · [Ovládací skript](../../tools/latency/frame_stability/routes_154.gd)

**Při E klesla nejhorší prodleva ze zhruba 27 ms na 12 až 16,4 ms.** Na čtyřech stejných trasách se počet snímků nad 16,67 ms změnil z devíti na nulu. Na stabilních 120 FPS je ale třeba udržet snímky do 8,33 ms, pro 144 FPS do 6,94 ms.

## 0.16-dev → 0.16.1-dev

| Trasa | FPS | 1% low | 0,1% low | E max (ms) | E 1% low | P99 (ms) | Max (ms) |
|---|---:|---:|---:|---:|---:|---:|---:|
| Nemocnice sv. Anny | 143,0 → 145,2 | 87,7 → 93,9 | 59,4 → 83,4 | 26,7 → 12,4 | 64,5 → 94,2 | 10,2 → 10,0 | 26,7 → 12,7 |
| Kaple | 144,7 → 144,8 | 88,4 → 99,3 | 52,2 → 82,7 | 26,9 → 12,2 | 52,2 → 88,7 | 9,5 → 9,4 | 26,9 → 13,7 |
| Třídírna | 158,1 → 156,3 | 99,6 → 99,4 | 62,1 → 77,5 | 27,5 → 16,4 | 65,1 → 86,4 | 8,9 → 9,1 | 27,5 → 16,4 |
| Kino | 150,5 → 152,1 | 96,2 → 100,5 | 59,5 → 78,2 | 26,5 → 13,5 | 62,2 → 92,0 | 9,0 → 8,9 | 26,5 → 14,8 |

E označuje úseky `input_interact` podle zaznamenaných vstupů. Max je délka nejpomalejšího snímku, nikoli doba od stisku do dokončení animace. Sloupce bez E zahrnují celou trasu. FPS je 1 000 děleno průměrnou délkou snímku v ms. Pro 1% a 0,1% low se stejný výpočet použije na nejpomalejší procento a promile snímků, zaokrouhlené počtem nahoru. P99 je 99. percentil délky snímku. Úvodní interval se vynechává.

## Kontrolní běh ze stažené kopie

| Mapa | m | Nálezů | FPS | 1% low | 0,1% low | E max (ms) | Max (ms) |
|---|---:|---:|---:|---:|---:|---:|---:|
| Nemocnice | 65,96 | 4 | 143,1 | 89,1 | 77,7 | 13,8 | 13,8 |
| Kaple | 38,03 | 2 | 145,4 | 95,9 | 74,5 | 13,4 | 15,8 |

Největší rozdíl je při otevření nálezu. Rozdíly v průměru celé trasy jsou malé. Ve třídírně se průměr i 1% low mírně snížily. V chodbě A vyšlo při prvním měření po opravě 117,9 FPS, 1% low 85,8 a medián GPU 7,6 ms. Výsledky při chůzi a otáčení tedy dál omezují plynulost.

## Podmínky

- Windows, Godot 4.7.2 s projektovým renderovacím sestavením, Vulkan Forward+, RTX 4060 Laptop. Stejná binárka v obou verzích. SHA-256 EXE `9eb2abc4d3be676eb30a11cb6a0bb0ecce1ca013fe3cc94a687f83f151243f53`.
- High, 1 920 × 1 080, měřítko 1,0, FOV 75°, MSAA 2×, objemová mlha, SSR a SDFGI. Bez dynamické změny rozlišení, synchronizace a limitu FPS. Nastavení kvality a stínů, modely a textury zůstaly stejné.
- Jedna dvojice průchodů na každou mapu a navíc opakování nemocnice a kaple. Měření začíná po načtení scény. Identické vstupy v 60 fyzikálních krocích za sekundu, skutečná kamera, kolize a interakce. Počet nálezů i délka trasy se kontrolují. Zkušební vývojový průchod s vynechanou nahrávkou byl vyřazen před zabalením.
- Skripty běžely přes dočasný `override.cfg` v kopii na odděleném profilu. Distribuční ZIP toto přesměrování neobsahuje. Čísla souborů odpovídají 0 nemocnici, 1 kinu, 2 třídírně a 3 kapli. Soubory `github` zaznamenávají nové spuštění z kontrolního stažení.
- [Kontrola](../../tools/latency/field_0161/check.py) porovnává v místním testovacím adresáři shodu PCK, tras, výsledků případů, odběrů, průchodů a návratů. [Kaple](../../tools/latency/field_0161/chapel.gd) používá nastavené výchozí pozice. [Nástroje](../../tools/latency/field_0161/reopen.gd) ovládá test klávesami. Kontroly jsou automatizované.
