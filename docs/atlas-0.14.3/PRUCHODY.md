# Vyšetřování podle obrazovky

[Galerie](README.md) · [Technické ověření](../../wiki/technika/prejimka-v0-14-3.md) · [Předchozí pokusy 0.14.2](../atlas-0.14.2/PRUCHODY.md)

Oddělený testující agent pracoval s běžným Windows EXE, obrazovkou a vstupy hráče na izolovaném profilu. Projektem a testovacím řešičem se při rozhodování neřídil. Technické průchody, které používají geometrii mapy a řešič, jsou [v samostatné tabulce](data/matice.csv). Nezávislé lidské hraní v této sadě neproběhlo.

## Výsledky prvního pokusu

| Běžné Windows EXE | Správně | Podloženo | Nálezy | Přiloženo | XP | Otevřeno v archivu |
|---|---:|---:|---:|---:|---:|---|
| Nemocnice D | 3/3 | 1/3 | 12 | 9 | 45 | ano |
| Kino K | 3/3 | 3/3 | 12/17 | 10 | 145 | ano |
| Třídírna N | 3/3 | 3/3 | 13/17 | 11 | 145 | ano |
| Kaple Q | 3/3 | 3/3 | 14/18 | 10 | 145 | ano |

Všechny čtyři případy na Beginner skončily vlastním protokolem a otevřením výsledku v archivu. Celkem deset z dvanácti odpovědí mělo dostatečné přílohy. Při žádném z těchto čtyř průchodů nedošlo k plnému porovnání laboratorního vzorku. Technické zkoušky laboratoře a srovnávací snímky mají odlišnou metodu. Žádný z průchodů nepoužíval finální verzi se všemi následnými opravami.

## Nemocnice sv. Anny · N113-LHW3V-A · Beginner

První pokus ve Windows D. Výběr na nástěnce, chůze, prozkoumání podkladů, dvě nahrávky, vlastní obvinění, fyzický odchod, vyhodnocení a otevření téhož výsledku v kartotéce. Odpovědi správně 3/3, doloženo 1/3. Hráč přiložil devět záznamů. Na konci bylo dvanáct nálezů a 45 XP. V laboratoři nebyl vložen žádný vzorek. Porovnání fotografie v příručce nenahrazuje laboratorní test.

![Služebna před výjezdem](pruchod/sluzebna.jpg)

[Chodba](pruchod/chodba.jpg) · [Vyšetřování](pruchod/teren.jpg) · [Návrat ke vchodu](pruchod/navrat.jpg)

<details><summary>Co rozhodlo a proč přílohy nestačily · obsahuje rozuzlení</summary>

Podle směny, přesunů a práce zůstala dvě jména. Agent odhadl rozdíl hodin na 5 minut 7 sekund ze začátků záznamů. Po srovnání časů vycházel Henry u přepážky. Vybral Williama Mercera. Uznanou odpověď podpořil záznam Property recovery report. K vyloučení druhé možnosti chyběly A clipped corner on the handover sheet a Evidence log of the first inquiry. Samotné dvě pásky nedokládaly jedinečnost události. Chyběl Electrical log book. Začátky obou záznamů dovolily odhadnout časový rozdíl bez rozpoznání společného jevu. Toto pozorování je omezení případu, nikoli prokázaná synchronizace.

[Vyhodnocení](pruchod/vysledek.jpg) · [Znovuotevření zprávy](pruchod/archiv.jpg)

</details>

Souvislý místní záznam má 28 min 16,75 s, 1602 × 932, H.264, 15 snímků/s a stereo AAC 44,1 kHz. Záznamové zařízení hlásilo nula přerušení zvuku. Soubor má 785 344 717 bajtů a SHA-256 `072f14e1a758d40c321992b2752f0c3e4cb1271266a38cf61743cddaaab81529`. Zůstává v původním znění včetně dob rozhodování. Starší ovládání AP-2, původní formulář, česká část výsledku a nesprávný údaj 13 místo 12 jsou součástí tohoto záznamu.

Po první hře jsme upravili čitelnost a zavírání AP-2, vracení do deníku, popis hodin, formulář, překlad vyhodnocení a počty nálezů. Podmínky důkazní opory zůstaly stejné. Hráč nyní před odchodem dostane připomínku, že vyplněný formulář neznamená prokázané závěry.

## Kino Greywick · N213-CLMUB-A · Beginner

Windows K, `6f0b13a`. Samostatný testující agent dokončil první pokus s výsledkem **Supported accusation, 3/3 podloženo**. 12 ze 17 nalezených stop, 10 příloh, 145 XP. Po odevzdání u vchodu otevřel uzavřený spis znovu v archivu. Laboratoř navštívil, vlákna porovnal s příručkou. Rozbor vloženého vzorku při tomto hraní neproběhl. Místně existují dva oddělené úseky videa. Souvislý záznam celé hry zůstává u nemocnice.

[Výjezd](kino-k/dispatch.jpg) · [První rozpis](kino-k/evidence.jpg) · [Páska](kino-k/tape.jpg) · [Přehrávač](kino-k/desk.jpg) · [Odevzdání](kino-k/exit.jpg) · [Archiv](kino-k/archive.jpg)

<details><summary>Jak rozhodl a co si pouze odvodil · rozuzlení</summary>

Rozpis doložil přítomnost tří dalších lidí jinde, účtenka z kavárny čtvrtého. Oba zbývající lidé uváděli pokladnu. Na záznamu od pokladny byla Sophie Hughes. Aby se tam mohla nacházet v okamžiku zachyceném druhou kamerou, musely být hodiny kanceláře o tři minuty pozadu. Agent posun odvodil z časového okna a rozdílu začátků obou nahrávek. Přesnou sekundu dvojitého zabzučení samostatně nenašel. Podklady tvořily obě pásky a elektrický deník. Zbyl George Foster. Další odpověď opřel o shodu lékařského a majetkového záznamu.

[Kontrola příloh](kino-k/attachments.jpg) · [Znovu otevřený výsledek](kino-k/archived_report.jpg)

</details>

### Nález při chůzi

[Regál zakrýval část názvu Projection Booth](kino-k/obscured.jpg) při pohledu z kanceláře vedoucího. V témže kódu v K narazil jeden ze tří kontrolních paprsků před tabulkou do překážky. V P `267fc25` se tabulka přesunula na opačnou stranu zárubně a prošly všechny tři kolizní paprsky. Na snímku z R však přes text stále zasahuje tenká korková nástěnka. Samotná kolizní zkouška tento překryv nezachytila. Změna nehýbe nábytkem, dveřmi ani stopami. Všech 14 kontrolovaných cedulek na dané trase v P prošlo pouze zkouškou kolizí.

## Třídírna · N313-K6DSZ-A · Beginner

První pokus ve Windows N. Testující agent otevřel spis, prošel přes úzkou mezeru u regálu a dohledal 13 ze 17 podkladů. Připojil 11 příloh. Po fyzickém odchodu potvrdilo nové otevření v archivu všechny tři podložené odpovědi a první pokus za 145 XP. V laboratorní přihrádce nebyl mezi získanými nálezy žádný vzorek. Záznam trvá 5 549 sekund včetně dlouhého čekání při zaplnění systémového disku. Délka proto nevypovídá o běžné době řešení.

[Výjezd](tridirna-n/board.jpg) · [Přístup v N](tridirna-n/shelf.jpg) · [Půdorys](tridirna-n/map.jpg) · [Laboratoř](tridirna-n/lab.jpg)

<details><summary>Jak čas na kameře změnil obvinění · obsahuje řešení</summary>

Účtenky a vážní lístky vyloučily čtyři osoby. Podpis původně vedl k podezření na Samuela Bennetta. Ze začátku a konce možného intervalu vyšel jediný slučitelný posun hodin. Po přičtení 5 minut a 16 sekund k času 21.29.24 našel agent na druhé pásce ve 21.34.40 Bennetta u příjmu. Zůstal Edward Price. Protokol o nálezu propojil s lékařskou zprávou. K oběma záznamům přidal provozní deník a doklad o seřízení hodin. Snímek ověřoval přítomnost na místě dvanáct sekund po události.

[Druhá páska](tridirna-n/desk_exact.jpg) · [Přílohy](tridirna-n/citations.jpg) · [Archiv](tridirna-n/archived_report.jpg)

</details>

## Kontrola ze stejných míst · samostatná technická zkouška

Fotoaparát testovacího skriptu má pevné souřadnice. Tyto záběry se nezapočítávají do vyšetřování podle obrazovky. [Skript pro opakování](../../tools/latency/plate_views_143.gd) se spouští v izolované kopii exportu jako externí autoload na 1600 × 900, s argumenty `--solve=N213-CLMUB-A` nebo `--solve=N313-K6DSZ-A` a `--out` pro složku snímků.

| Místo | Původní stav | Opravený stav v T |
|---|---|---|
| Promítací kabina | [R, korková nástěnka](pristupy/litverifiedr-booth0.jpg) · [S, přesvícený nápis](pristupy/lits-booth0.jpg) | [Přímý pohled](pristupy/litt-booth0.jpg) · [Úkrok o 42 cm](pristupy/litt-booth42.jpg) |
| Rampa | [Q](pristupy/rackviewsverifiedq-load0.jpg) | [T](pristupy/rackviewst-load0.jpg) |
| Sklad nářadí | [Q](pristupy/rackviewsverifiedq-tool0.jpg) | [T](pristupy/rackviewst-tool0.jpg) · [Ze strany](pristupy/rackviewst-tool42.jpg) |

Při výběru stěny pro nástěnku se předem rezervuje místo na obou možných stranách zárubně. V kině nestačila samotná rezervace. Při přímém nasvícení záře zesvětlovala písmo. Změna barvy písma ani rozptylu v mlze nepomohla. Zkouška sedmi úrovní baterky našla čitelný rozsah přibližně na polovině místního jasu. U tabulky se proto používá stávající paprsek automatického tlumení. Do 22 cm od středu činí násobek 0,48, ve vzdálenosti 60 cm od středu účinek mizí. S odstupem čtenáře mezi 3 a 4,6 m rovněž plynule mizí. Podlaha, zadní strana stěny a vzdálené cíle tuto korekci nedostávají. Globální nastavení záře i mlhy zůstávají stejná.

## Kaple · N413-JN2GJ-A · Beginner

Náhodný případ vybraný na nástěnce. Ve Windows Q (0.14.3.2-dev) testující agent našel knihu zvonění za dvěma stojany na noty. Kartu k zamčené sakristii nezískal. Protokol se dal odevzdat a ověřit na první pokus. V archivu byla všechna tři tvrzení podložena. Získal 145 XP se 14 z 18 nálezů a deseti přílohami. Souvislý místní záznam vlastního okna s původním zvukem trvá 59 minut a 48,8 sekundy včetně čtení a rozhodování.

[Nástěnka](kaple-q/board.jpg) · [Loď kaple](kaple-q/nave.jpg) · [Pohled od stojanů](kaple-q/hidden.jpg) · [Kniha zvonění](kaple-q/bells.jpg) · [Výstup](kaple-q/exit.jpg)

<details><summary>Co rozhodlo v kapli · obsahuje řešení</summary>

Koncert, jednání farní rady a zvonění pokryly čtyři alibi. Časový posun 4 minuty 27 sekund agent odvodil ze začátků nahrávek a nabízených možností. V okamžiku odpovídajícím 22.05 na druhé pásce uviděl u stolu Thomase Fletchera. Bez potvrzeného alibi zůstala Hannah Dawson. Dvojitý výpadek agent samostatně na obou nahrávkách nedohledal. Přesné časy společné události potvrdilo až odůvodnění hry. Přiložil také záznam o seřízení hodin a elektrický deník. Pro spojení dvou zpráv použil shodné označení E31Q.

[Kontrolní okamžik](kaple-q/matched_desk.jpg) · [Propojené listiny](kaple-q/connection.jpg) · [Protokol](kaple-q/report.jpg) · [Archiv](kaple-q/archived_report.jpg)
</details>

### Dvě nesrovnalosti v Q

Na [kartě dispečerky](kaple-q/dossier.jpg) se objevil úkol z kina. V U se popisy vybírají podle identifikátoru budovy. Při zkoumání [šňůrky](kaple-q/wax.jpg) [výzva](kaple-q/fragment4.jpg) nesprávně nabízela tampon. V laboratoři nebyl žádný použitelný vzorek, protože rozpoznávací znaky se porovnávají s příručkou. Závěrečnou úpravu nástrojů ověřuje samostatný test.

## Technická kontrola nástrojů ve Windows · N413-AAEDM-A

[Automatický test](../../tools/latency/trace_kit_143.gd) volá interakce skutečných uzlů z místa vstupu. Neověřuje trasu k předmětu. V kontrolním případu postupně připravil [pinzetu](odber-v/tweezers.jpg) pro [šňůrku](odber-v/tweezers_entry.jpg) a [odběrovou pásku](odber-v/lift_tape.jpg) pro [vlákna](odber-v/lift_tape_entry.jpg). Po prvním použití zůstal počet stop stejný. Druhé použití se současným opakovaným stisknutím přidalo jen jeden nový nález. Obě pomůcky přežily převod do uložených dat a zpět. Příručka slouží k porovnání znaků, do laboratoře patří krev a otisky.
