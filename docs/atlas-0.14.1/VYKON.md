# Výkon při vyšetřování · Windows x64

[Atlas](README.md) · [Všechny běhy](data/vykon.csv) · [Interakce](data/akce.csv) · [Snímky a logy](data/benchmark/)

Na notebooku při nativním 1080p High dosáhl export 0.14.1-dev v krátkých trasách průměrně **106 až 130 FPS**. Největší rozdíl v průměru vyšel v nemocnici. Nejvyšší podíl pomalých snímků má i po změnách nemocnice. V kině se 1% low mírně zhoršilo. Při výjezdu na tři nové adresy čeká hráč o 0,74 až 0,80 s déle.

## Stejná trasa, dva balíky

Výchozí export 0.14.0-dev z předání Opuse ještě neměl pozdější opravy zárubní. Druhé měření používá rozbalený distribuční ZIP 0.14.1-dev (zdroje `22e21f7`). Každá dvojice sloupců uvádí starý → nový výsledek.

| Spis | FPS | 1% low | 0,1% low | P99 ms | Připraveno ms | Volání kreslení | Primitiva |
|---|---|---|---|---|---|---|---|
| N113-AAA8T-A | 96.3 → 106.1 | 66.9 → 77.7 | 41.2 → 55.5 | 12.3 → 11.82 | 6935 → 6103 | 1153 → 1186 | 1992766 → 2019421 |
| N213-AD4CK-A | 119.4 → 128.3 | 82.3 → 81.0 | 57.4 → 45.7 | 11.01 → 10.38 | 4767 → 5510 | 814 → 830 | 1734493 → 1272598 |
| N313-AD885-A | 123.1 → 129.5 | 87.6 → 91.8 | 58.7 → 54.5 | 9.7 → 9.17 | 3714 → 4459 | 791 → 668 | 1407665 → 643072 |
| N413-AED43-A | 114.0 → 119.0 | 81.8 → 87.1 | 57.0 → 62.9 | 10.98 → 10.29 | 3559 → 4355 | 722 → 808 | 1116371 → 856980 |

## Snímky výsledného exportu

| Mapa | Snímků | Medián ms | P95 ms | P99 ms | Maximum ms | J maximum ms |
|---|---|---|---|---|---|---|
| St. Anne’s | 1379 | 9.48 | 10.4 | 11.82 | 23.46 | 23.46 |
| Greywick | 1667 | 7.79 | 9.12 | 10.38 | 23.1 | 23.1 |
| North | 1683 | 7.74 | 8.47 | 9.17 | 25.85 | 25.85 |
| Blackthorn | 1547 | 8.38 | 9.11 | 10.29 | 20.18 | 20.18 |

| Mapa | Godot process ms | GPU ms | VRAM max MiB | Volání kreslení | Primitiva |
|---|---|---|---|---|---|
| St. Anne’s | 11.06 | 8.85 | 1754 | 1186 | 2019421 |
| Greywick | 10.24 | 7.22 | 1805 | 830 | 1272598 |
| North | 9.79 | 7.11 | 1815 | 668 | 643072 |
| Blackthorn | 10.1 | 7.78 | 1813 | 808 | 856980 |

Špička pracovní sady procesu přes všechny čtyři mapy byla 1 826 → 1 832 MiB. Soubory ram.csv mají pořadí PID, pracovní sada v bajtech, soukromé bajty a kumulovaný čas CPU v sekundách. Godot TIME_PROCESS je diagnostika zpracování snímku včetně čekání. Čas GPU je údaj viewportu. Měření se překrývají a nemají se sčítat.

## Co se děje při práci se stopou

Doplňkový běh s fyzickým pohybem k prvnímu nálezu sleduje každý snímek podle právě prováděné akce. Nejdelší čas v ms v jednotlivých fázích uvádí tabulka. Pomlčka znamená, že trasa nevyžadovala otevření dveří.

| Mapa | Chůze | Dveře | Použití | Čtení | Baterka | Bouřka | Deník |
|---|---|---|---|---|---|---|---|
| St. Anne’s Hospital | 13.369 | – | 22.27 | 10.659 | 11.027 | 11.229 | 17.114 |
| Greywick Picture House | 109.257 | 9.976 | 25.141 | 9.885 | 9.626 | 10.001 | 15.81 |
| North Quay Sorting Office | 98.108 | 9.878 | 24.638 | 8.488 | 8.721 | 8.22 | 15.903 |
| Blackthorn Chapel | 12.598 | – | 24.785 | 11.853 | 10.085 | 11.186 | 17.187 |

V kině a třídírně trval jeden snímek při chůzi 109 a 98 ms. Automat se při průchodu opakovaně střetl s překážkou a přepočítával trasu na hlavním vlákně. Tento náklad se do záznamu dostal spolu s prací hry. Přímou příčinu špičky nelze z těchto dat oddělit. Pro další měření přehrát předem uložené vstupy bez plánování trasy. Čas fáze použití zahrnuje i otevření podkladu. Jde o dobu snímku, nikoli latenci od vstupu po zobrazení na monitoru.

## Původ dvou nejdelších snímků

Při opakování na tomtéž ZIPu jsme do externího testovacího skriptu přidali časovač kolem celé funkce build_grid(). Herní EXE ani PCK se neměnily. Ovladač znovu došel ke stejnému nálezu, otevřel jedny dveře, získal dvě položky a použil J. Čas v posledním sloupci se počítá jen ze snímků chůze, ve kterých skript mřížku nestavěl.

| Trasa | Nejpomalejší snímek | Z toho tvorba mřížky testu | Nejdelší chůze bez přestavby |
|---|---|---|---|
| [Kino, 31,12 m](data/benchmark/mrizka-1.csv) | 100,266 ms | 93,821 ms | 10,911 ms |
| [Třídírna, 27,41 m](data/benchmark/mrizka-2.csv) | 97,985 ms | 90,597 ms | 11,971 ms |

V obou opakováních spotřeboval přes 92 % času nejdelšího snímku přepočet kolizní mřížky testovacího automatu. Hráčská distribuce tento ovladač nespouští. Původní hodnoty 109 a 98 ms zůstaly v základním výpisu. Opakování nepřepisuje starší data a nevylučuje prodlevy při jiných trasách. [Ovladač s časovačem](data/ovladace/interakce-cas-mrizky.gd) používá stejné parametry jako interakce.gd. [Výpis kina](data/benchmark/mrizka-1.txt) · [Výpis třídírny](data/benchmark/mrizka-2.txt)

## Podmínky a reprodukce

- Windows, Godot 4.7.2 stable, Vulkan Forward+, Ryzen 9 7845HX, RTX 4060 Laptop, ovladač 617.42. Napájení ze sítě, baterie 100 %. Bez ukládání obrázků během měření. Automatické rozlišení, limit FPS a VSync vypnuty. Okno 1920 × 1080, 3D měřítko 1,0.
- V každém procesu postupně nemocnice, kino, třídírna, kaple. Na mapu přibližně 13 s pohybu, otáčení, návratu, otevření J a pokračování. Celková vzdálenost na jednu trasu 7,4 až 9,7 m. Čas přípravy běží od založení výjezdu po připravenou scénu. Start EXE je mimo něj.
- Průměr FPS = 1 000 / průměr ms. Low = 1 000 / průměr nejpomalejšího podílu časů, počet se zaokrouhluje nahoru. P95 a P99 vybírají hodnotu na příslušném pořadí. U krátkého běhu představuje 0,1 % jen dva snímky. Srovnání používá native-original a native-final. První pokus v 2304 × 1296 bez pohybu byl vyřazen.
- Pořadí, chlazení a takty nebyly laboratorně vyrovnány. Část práce probíhala souběžně s diagnostikou bez grafiky. Výsledky popisují tento notebook a krátké trasy. Desktop RTX 5070 Ti / 9800X3D nebyl k dispozici.
- U meziverze s vypnutým a zapnutým zakrýváním křídel budov klesl počet volání v kině 1 096 → 829, ve třídírně 1 077 → 665 a v kapli 968 → 806. Ve druhém běhu přitom klesla FPS i v kontrolní nemocnici bez této změny. Přínos lze doložit pro odeslanou geometrii. Samostatný vliv na FPS zůstává nejistý. Srovnání je v cull-off a cull-on. Žádná z těchto optimalizací nesnižuje rozlišení textur, počet skutečných předmětů ani kvalitu světel.
- [Přesný postup a ovladače měření](REPRODUKCE.md) · [Výchozí log](data/benchmark/native-original/run.log) · [Výsledný log](data/benchmark/native-final/run.log) · [Dvanáct návratů](data/kontroly/loops4.txt)
