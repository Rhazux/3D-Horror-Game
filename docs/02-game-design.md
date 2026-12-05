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

## Nový případ (od verze 0.8)

Hlavní volba menu je **Nový případ**. Hráč vybere obtížnost, převezme vygenerovaný a ověřený spis a vstoupí do nemocnice postavené právě pro tuto vraždu. **Příběhový případ – Poslední služba** zůstává samostatnou volbou se svým pevným příběhem pokoje 104; na jeho dohrání nezávisí žádná obtížnost.

| Obtížnost | Podezřelí | Místnosti s vyšetřováním | Zavádějící linie | Odhad první služby | Co se mění |
|---|---:|---:|---:|---|---|
| Začátečník | 3 | 4 | 0 | 20–30 min | první konkrétní úkol v briefingu i v cíli, přehledné podklady |
| Vyšetřovatel | 4 | 5 | 1 | 30–45 min | jedna okolnost ukazuje špatným směrem a má ve světě vysvětlení |
| Specialista | 5 | 6 | 1 | 45–60 min | dvě nezávislé větve se doplňují, víc alibi |
| Expert | 6 | 7 | 2 | 60–90 min | dvě slepé stopy, časovou osu a pořadí výslechů skládá hráč sám |

Časy jsou odhady pro první lidský průchod – zatím nejsou změřené s hráči. Nic neběží na čas.

### Průchod hráče

1. **Výběr obtížnosti** – kliknutí jen mění náhled; přístupnost (titulky se zdrojem, větší písmo, klidný režim) se nastavuje zvlášť.
2. **Převzetí spisu** – titulní list s kódem spisu, obětí, důvodem znovuotevření, známou větou, otevřenou otázkou a orientační mapou známé části budovy. Tlačítka *Přehrát hlášení*, *Přečíst přepis*, *Vstoupit do nemocnice*, *Zpět*. Opakované otevření náhledu ukáže stejný spis.
3. **Vstup** – hráč stojí ve služebním vestibulu, dívá se na dveře s cedulí první místnosti.
4. **Vyšetřování** – dokumenty a fotografie (lze obrátit list), záznamy (přepis vždy čitelný), vzorek z místa činu (odběrová sada, porovnání na terminálu), místo svědka (hráč si sedne a sám ověří, co je odtud vidět), služební linka (výslechy, předložení podkladu otevře navazující otázku), souvislosti (dva podklady vedle sebe: podporuje / odporuje / nejasné), časová osa, vlastní poznámky.
5. **Závěr** – na laboratorním terminálu: kdo, kde, v jakém intervalu, o jaký spor šlo, a aspoň dva podklady z různých pramenů. Hra hodnotí jen to, co hráč skutečně našel: chybný pokus ukáže podklad, kterému odporuje, nebo řekne, která souvislost chybí. Postupné zkoušení jmen nefunguje jako věštírna – bez úplné sestavy podkladů neprojde ani správné jméno.
6. **Další služba** – po uzavření krátké vyprávění noci a lidský následek, pak *Nový případ*, *Zobrazit spis*, *Návrat na oddělení*. Archiv spisů vede rozpracované i uzavřené případy, hráčovy poznámky a kódy pro opakování.

### Šest dramatických rodin

| Rodina | Otázka, kterou se hráč učí klást | Varianta 1 – způsob usvědčení | Varianta 2 – způsob usvědčení |
|---|---|---|---|
| Poslední políčko | Koho lze na špatném snímku vyloučit a komu věříme, že byl jinde? | znak na snímku + alibi | vyvrácený svědek (výhled) |
| Hlas po zavírací době | Slyšel svědek člověka mluvit, nebo dřívější hlas? | oprava času (přehrávka) | vyloučení alibi |
| Jméno pod sklem | Kdo při neveřejném převzetí jednal za koho? | držitel přenosného předmětu | vyloučení alibi |
| Prázdné místo ve sboru | Co mohl svědek ze svého místa opravdu vidět? | vyvrácený svědek (výhled) | znak na oděvu + alibi |
| Dvě cesty vozíku | Cestoval nemocnicí člověk, nebo jen předmět s jeho jménem? | držitel jmenovky | vyloučení alibi |
| Nedělní vydání | Kdo mohl znát jedinou větu z konkrétního vydání? | znalost textu + alibi | znak (rukopis) + alibi |

Každá varianta má vlastní oběť, rozhodný rozpor, vztah pachatele k oběti a lidský následek. Skutečné místo činu, interval, spor, obsazení i pachatel se losují. Slepé stopy mají dvě podoby téže podezřelé okolnosti – „zamlčená návštěva“ jednou kvůli nepředanému dokumentu, podruhé kvůli ochraně blízkého člověka – plus krev s nevinným původem a starou výhrůžku. Hráč se tak učí, že „kdo lže, nemusel vraždit“.

### Čtyři dispozice nemocnice

Osový trakt, Dvě křídla, Uzavřený okruh a Centrální hala (podle návrhu `Mapy/Pudorysy.json`). Vestibul (vstup), recepce, místo ohledání, sesterna a laboratoř jsou vždy; archiv, technické zázemí a konzultační sál přibývají s obtížností. Laboratoř se otevírá služební kartou z recepce, archiv opisem klíče z místa ohledání. Každá rodina je propojená se třemi dispozicemi.

## Herní data

- [Předměty, zařízení, poznámky a události (CSV)](data/predmety_a_udalosti.csv)
- [Parametry hráče, ducha a světa (CSV)](data/hrac_a_svet.csv)

## Měření pro hypotézy

Hra do `user://playtests.csv` ukládá čas od převzetí postavy do útěku, včetně práce v zápisníku a u terminálu. Hodiny stojí při pauze i během potvrzování předčasného odchodu. Při slepém testování pozorovatel zvlášť zaznamená zvolené zakončení, schopnost vysvětlit rozpor v evidenci a hodnocení napětí. Automatický průchod kontroluje stavový postup a nedává odhad hráčské délky. [Hypotézy a způsob hodnocení](../01-ideovy-plan/README.md#dvě-hypotézy)
