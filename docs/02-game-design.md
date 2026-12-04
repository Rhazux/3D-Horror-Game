# 2. Game Design

[← Předchozí](01-koncepce.md) · [README](../README.md) · [Další →](03-grafika.md)

## Pravidla hry

- Hráč nemůže zemřít a nemá životy. Hra je o průzkumu, hádankách a napětí, ne o boji.
- Duch může hráče při honičce dostihnout. Následuje jumpscare a duch se objeví o kus dál, hra pokračuje.
- Cílem je spustit záložní generátor, obnovit napájení vstupních dveří a uprchnout z nemocnice.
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
| Esc | Pozastavení hry a nabídka |
| 0–9, Enter, Backspace | Zadávání kódu na číselném zámku |

## Příběh

Pan **Josef Novák** (81 let) ležel na pokoji 104. V noci z 12. na 13. listopadu zvonil na sestru 40 minut, nikdo ale nepřišel. Ve **3:17** zemřel. Primář záznam o zvonění z dokumentace odstranil a oddělení se později uzavřelo. Zvonek na pokoji 104 má vlastní baterii a zvoní dál. Všechny hodiny v nemocnici se zastavily ve 3:17.

Hráč se příběh dozvídá z poznámek: karta pacienta, deník pacienta z vedlejšího pokoje, deník sestry Horákové, vzkaz pro noční službu, lísteček údržbáře, interní zpráva primáře a spis v kartotéce.

## Průběh hry (cíl 5–10 minut)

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

Hra po dokončení zapíše čas průchodu do `user://playtests.csv` (ve Windows `%APPDATA%\Godot\app_userdata\Explore Abandoned Hospital\playtests.csv`). Čas se měří od získání ovládání po průchod vstupními dveřmi. Automatický test (`src/tests/autotest.tscn`) projde celou hru „ideální“ cestou za ~95 s herního času. Skutečný hráč s hledáním a čtením poznámek hraje odhadem 6–10 minut.
