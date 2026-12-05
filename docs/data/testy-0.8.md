# Protokol testů verze 0.8-beta

[Zpět na implementaci](../06-implementace.md)

Prostředí: Linux, Godot 4.7.2 (headless pro logiku a průchody; Vulkan přes Mesa llvmpipe pro snímky). Výkon byl změřen zvlášť release exportem na Windows 11 s RTX 4060 Laptop – viz [Finální hra](../08-finalni-hra.md#výkon) (medián 6,94 ms, p95 9,09 ms, 0 snímků nad 33,3 ms).

## Generátor a logika (`tests/case_generator_test.gd`)

| Kontrola | Výsledek |
|---|---|
| Nové spisy přes `generate_new`: 4 obtížnosti × 64 seedů | 256 přijato, 0 selhání, 0 záložních |
| Opětovné sestavení každého z 256 spisů z jeho kódu | 256× totožné stopy i ID |
| Přímá sestavení všech pokusů (4 × 12 × 8) | 384 platných, 0 s vadou |
| 20 po sobě jdoucích spisů s historií | 0 porušení pravidla různosti |
| Záměrně pokažené spisy | 7 ze 7 odmítnuto (bez alibi, bez okruhu, stopa mimo mapu, pravda nesedí, karta za vlastními dveřmi, jeden pramen za dva, fakt není v textu) |
| Únik řešení: pozice viníka v abecedním seznamu (400 spisů, 4 osoby) | 99 / 109 / 92 / 100 – rovnoměrně |
| Únik řešení: věta výpovědi, kterou by říkal jen viník | 0 |

## Pokrytí knihovny (`tests/case_coverage.gd`)

6 rodin × 2 varianty × 3 dispozice × 4 obtížnosti = **144 kombinací, všechny ověřené** (1800 sestavení, 0 odmítnuto, průměr 1,3 ms na sestavení). Tabulka: [pokryti_pripadu.csv](pokryti_pripadu.csv). Po vyčerpání různých variant (historie posledních 12 spisů, 24 pokusů) hra použije první ověřený spis a v briefingu přizná podobnost.

## Průchody skutečnou scénou (`tests/case_playtest.tscn`)

Hráč stojí na podlaze, míří běžným paprskem a mačká E. Každá stopa musí jít zaměřit z volného místa na podlaze v dosahu 2,3 m.

| Běh | Spis | Výsledek |
|---|---|---|
| Začátečník, seed 11 | S13-AAAAM-A – Vozík se zelenými koly, Dvě křídla | PASS (7/7 stop; jeden stisk minul při otřesu kamery během strašidelné události a napodruhé prošel) |
| Vyšetřovatel, dva spisy po sobě | S23-AAAAF-A – Klíč od vitríny; S23-AAADL-J – Vozík se zelenými koly (dříve S23-AAADL-A – Prázdné místo ve sboru) | PASS, různost OK |
| Specialista, obrácené pořadí místností | S33-AAAAZ-A – Klíč od vitríny, Uzavřený okruh | PASS (10/10) |
| Specialista, dva spisy po sobě | S33-AAACP-A; S33-AAAFU-A – Píseň bez sólistky | PASS, různost OK |
| Expert, seed 31 | S43-AAAA9-A – Píseň bez sólistky, Uzavřený okruh | PASS (13/13) |

V každém běhu: zamčené dveře laboratoře odmítnou vstup bez karty, karta a opis se seberou, druhý odběr vzorku nic nepřidá, uložení v půli a nové načtení vrátí stejné stopy, polohu i inventář (sebrané předměty se neobjeví znovu), laboratoř nejdřív odmítne kartu „skoro shody“ (liší se prostřední znak) a pak potvrdí správnou, výslech přes linku, neúplné podání, chybné obvinění i správný závěr.

## Dva spisy po sobě – co změnilo domněnku a proč stejná zkratka selže

Běh `--level=1 --seed=5 --cases=2` (Vyšetřovatel, historie zapnutá).

**Spis 1 – „Klíč od vitríny“ (S23-AAAAF-A, dispozice Dvě křídla).** Ve stole leží výhrůžný dopis s podpisem kustodky Edity Pavlíkové. To je první lákavá domněnka. Změnily ji dva nálezy: **„Vysvětlení okolnosti“** (rub dopisu a smírná odpověď – šlo o jiný předmět) a **„Souvislý záznam 2“** (kniha dílny drží Editu po celý interval hlásiče jinde). Pachatelku Zoru Skálovou určí interval z hlásiče a tři nezávislá alibi ostatních. Test podal nejdřív obvinění Edity – hra odpověděla, že závěr odporuje „Souvislému záznamu 2“.

**Spis 2 – „Vozík se zelenými koly“ (S23-AAADL-J, dispozice Osový trakt).** Generátor odmítl variantu se stejnou slepou stopou a přijal spis, kde se **stejná podezřelá okolnost – zamlčená návštěva – objeví s jiným významem**: účetní Olga Prchalová odcházela od místa činu a nikomu to neřekla, protože odváděla nemocného příbuzného (zápis noční sestry a razítko příjmu). Zkratka ze spisu 1 („podezřelá okolnost + mlčení = vyvrácená stopa, zbytek dořeší alibi“) tu sama nestačí: hráč nejdřív musí pochopit, že vozík se zelenými koly ukazuje jen na prádelnu, ne na člověka, a rozhodný interval vzít z evidence brány. Kdo by obvinil Olgu kvůli zamlčené návštěvě, narazí na záznam ústředny, kde po celý interval mluví. Pachatel Jiří Pokorný zbude až po spojení intervalu z brány se třemi alibi.

Starší běh téže dvojice před zpřísněním pravidla slepých stop vybral jako druhý spis **„Prázdné místo ve sboru“ (S23-AAADL-A)**: klarinetista jmenuje člověka, kterého viděl jít za paraván; po usednutí na jeho židli hráč zjistí, že paraván zakrývá celé místo činu, takže jmenování neplatí (jiný způsob usvědčení – vyvrácený svědek). Kód S23-AAADL-A jde v archivu kdykoli otevřít znovu.

## Co zatím chybí

- Lidské průchody (délka, srozumitelnost nápovědy, čtení bez zvuku) – čekají na test s hráči.
- Měření FPS ve 1080p a 1440p na sestavě s RTX 5070 Ti (změřeno jen okno 1628 × 900 na RTX 4060 Laptop).
- Namluvené hlasy: výpovědi a hlášení jsou zatím jen přepisy s titulky; zvuk linky a pásky je pracovní (zvukový efekt, ne hlas).
