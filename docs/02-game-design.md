# 2. Game Design

[← Předchozí](01-koncepce.md) · [README](../README.md) · [Další →](03-grafika.md)

## Pravidla hry

- Hráč nemůže zemřít a nemá životy. Hra je o průzkumu, hádankách a napětí, ne o boji.
- Duch může hráče při honičce dostihnout. Následuje jumpscare a duch se objeví o kus dál, hra pokračuje.
- Hráč obnoví napájení východu záložním generátorem. K úplnému zakončení musí vyšetřit smrt na pokoji 104 a výsledný případ na terminálu podepsat.
- Předměty (klíč, pojistka, kleště, klíč od technické místnosti) se po sebrání uloží a na správném místě se použijí.
- Baterka má neomezenou kapacitu. Při některých událostech na chvíli zhasne a nejde zapnout.
- Každá hororová událost se během jednoho hraní spustí jen jednou.

## Ovládání

| Klávesa / zařízení | Akce |
|---|---|
| W, A, S, D | Pohyb |
| Shift | Běh (nové ve verzi 2 – kvůli honičce) |
| Myš | Rozhlížení |
| E | Interakce s předměty, dveřmi a zařízeními |
| F | Zapnutí a vypnutí baterky |
| J | Otevřít či zavřít zápisník případu |
| Esc | Pozastavení hry a nabídka |
| 0–9, Enter, Backspace | Zadávání kódu na číselném zámku |

## Příběh

Hra začíná rozporem. Převozní lístek uvádí pokoj 104 jako prázdný od 03:10. Ústředna z tohoto pokoje zaznamenala poslední hovor až v 03:17. Josef Novák, bývalý vrátný a později pacient, chtěl předat komisi dokument ze staršího úmrtí. V evidenci vystupují pacient a tři členové směny. Rozlišení doby hovoru, tělesné stopy a původu dokumentu dovolí hráči ověřit, kdo kam patřil.

### Rekonstrukce případu (obsahuje řešení)

| Otázka | Dvojice dokladů | Závěr |
| --- | --- | --- |
| Kde byl Novák při posledním volání? | Protokol A z lůžka + přepis z linky 104 | Krev patří Novákovi. Jeho hlas se z téhož pokoje ozývá i po čase převozu. |
| Kdo nastražil falešnou stopu? | Převozní lístek 061 + průklep z kanceláře | Číslo formuláře a čára na rohu se shodují. Havel si vyhradil doplnění iniciál sestry a odkaz na výtah. |
| Proč někomu na obálce záleželo? | Výpověď B/17 + protokol B ze zásuvky | Původní prázdný rozpis vyvrací Havlovo hlášení. Jeho krev je na vnitřním úchytu zásuvky. |
| Kde v té době byli zbývající dva zaměstnanci? | Přepis z linky 104 + výpis z dispečinku | Na operačním sále a ve strojovně zněly ve stejnou minutu hlasy Evy Malé a Pavla Krále. |

Profily v terminálu jsou smyšlené tříčástové kódy vytvořené pro hru. Některé karty se v části kódu shodují. Připsání osoby ke vzorku vyžaduje shodu všech částí. Samotný laboratorní výsledek neurčuje čas ani důvod přítomnosti člověka.

Havel zabil Nováka v noci z 12. na 13. listopadu. Pacient ho v posledním hovoru osloví, odmítne mu dát obálku a volá o pomoc. Pozdější lékařská revize potvrzuje násilné úmrtí. Hráč podepíše případ až po doložení všech čtyř závěrů. Chybné porovnání, špatná dvojice důkazů ani nepodložené označení člověka nemažou dosavadní práci.

### Dvě zakončení

Po nastartování generátoru se hráč vrátí k východu. S podepsaným případem předá ráno výpověď Novákově dceři a očistí neprávem obviněnou sestru. S otevřeným případem může vědomě odejít, nebo se vrátit k chybějícím stopám. Dokončení samotné analýzy v laboratoři hru neukončuje.

## Otevření nemocnice a cesta ven

| # | Cíl | Kde | Mechanika |
|---|---|---|---|
| 1 | Zjistit, odkud zvoní zvonek; vstupní dveře se zabouchnou | Recepce | úvod |
| 2 | Najít klíč od sesterny | Pokoj 104 (za závěsem) | průzkum, zvuk navádí |
| 3 | Prohlédnout rozvaděč – chybí pojistka | Sesterna | zařízení |
| 4 | Zjistit kód k vyšetřovně (**0317**) | karta pacienta, hodiny, deník sestry | hádanka, číselný zámek |
| 5 | Vzít pojistku, vložit ji, zapnout jistič | Vyšetřovna → sesterna | předmět + zařízení |
| 6 | Vstupní dveře hlásí poruchu sítě → generátor na oddělení B | Recepce | zvrat |
| 7 | Najít štípací kleště a přestřihnout řetěz | Údržba → recepce | předmět + animace |
| 8 | Najít klíč od technické místnosti | Márnice (nápověda v údržbě) | průzkum |
| 9 | Nastartovat generátor (napoprvé nechytne) | Technická místnost | opakovaná interakce |
| 10 | Utéct chodbou B do recepce a otevřít dveře | Chodba B → recepce | honička (Shift) |

Aktuální úkol se zobrazuje vlevo nahoře a mění se podle toho, co hráč už udělal (`horror_director.gd → _update_objective`).

## Hororové události

Každá se spustí nejvýše jednou za hru. Velké jumpscary kombinují křik, úder, třesení kamery, záblesk, zkreslení obrazu a chromatickou aberaci.

| # | Událost | Spouštěč | Typ |
|---|---|---|---|
| 1 | Vstupní dveře se zabouchnou | vstup do haly / 10 s | zvuk, třesení |
| 2 | Zvonek na pokoji 104 | od začátku | zvuk (motiv) |
| 3 | Kroky ze sesterny | sebrání klíče | pohybující se 3D zvuk |
| 4 | Židle se přesune | po klíči, mimo hráčův výhled | přesunutí předmětu |
| 5 | **Zjevení na konci chodby** | po klíči, pohled na sever | duch pod blikajícím světlem |
| 6 | Kovová rána | prohlédnutí rozvaděče | zvuk + baterka |
| 7 | **Výpad ve vyšetřovně** | sebrání pojistky | baterka zhasne, šepot, dech za zády, duch před obličejem |
| 8 | Prasklá zářivka | chodba po obnovení proudu | změna osvětlení |
| 9 | Zvonící telefon | chodba po obnovení proudu | zvuk + šepot ve sluchátku |
| 10 | Invalidní vozík se rozjede | vstup do pokoje 103 | pohyb předmětu |
| 11 | Dveře údržby se zabouchnou, klepání | sebrání kleští | zvuk |
| 12 | Rána na oddělení B, dveře sálu se otevřou | první vstup na chodbu B | zvuk + pohyb |
| 13 | Operační lampa se rozbliká, u stolu stojí duch | vstup na sál | světlo + zjevení |
| 14 | Box v márnici se sám vysune | vstup do márnice | pohyb předmětu |
| 15 | **Zakryté tělo se posadí** | sebrání klíče v márnici | velký jumpscare |
| 16 | **Honička** | po spuštění generátoru | zářivky zhasínají, duch pronásleduje |
| 17 | **Finále** u východu | průchod dveřmi | velký jumpscare, konec |

Napětí podporuje i „úroveň strachu“: po událostech hráč slyší tlukot srdce a obraz pulzuje (vinětace, odbarvení). Vše pozvolna odezní.

## Herní data

- [Předměty, zařízení, poznámky a události (CSV)](data/predmety_a_udalosti.csv)
- [Parametry hráče, ducha a světa (CSV)](data/hrac_a_svet.csv)

## Měření pro hypotézy

Hra do `user://playtests.csv` ukládá čas od převzetí postavy do útěku, včetně práce v zápisníku a u terminálu. Hodiny stojí při pauze i během potvrzování předčasného odchodu. Při slepém testování pozorovatel zvlášť zaznamená zvolené zakončení, schopnost vysvětlit rozpor v evidenci a hodnocení napětí. Automatický průchod kontroluje stavový postup a nedává odhad hráčské délky. [Hypotézy a způsob hodnocení](../01-ideovy-plan/README.md#dvě-hypotézy)
