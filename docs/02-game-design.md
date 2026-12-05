# 2. Game Design

[← Předchozí](01-koncepce.md) · [README](../README.md) · [Další →](03-grafika.md)

## Pravidla hry

- Hráč nemůže zemřít a nemá životy. Hra je o vyšetřování, úsudku a napětí, ne o boji.
- Každý spis má právě jedno správné řešení: **kdo** to byl, **kde** k činu došlo, **v jakém intervalu** a **o jaký spor** šlo. Generátor spis vydá, jen když toto řešení jde odvodit z dosažitelných stop.
- Závěr musí být doložený aspoň dvěma podklady z různých pramenů. Hra hodnotí jen to, co hráč opravdu našel, takže zkoušení jmen nefunguje.
- Chybný závěr nic nemaže. Hra řekne, kterému podkladu odporuje nebo která souvislost chybí.
- Nic neběží na čas a čtení se nepenalizuje. Spis jde kdykoli odložit do archivu a později dohrát.
- Některé dveře jsou zamčené (laboratoř služební kartou z recepce, archiv opisem klíče z místa činu).
- Strašidelné situace jsou dvě a každá proběhne nejvýše jednou za spis. Klidný režim v přístupnosti je zmírní.

## Ovládání

| Klávesa / zařízení | Akce |
|---|---|
| W, A, S, D | Pohyb |
| Shift | Běh |
| Myš | Rozhlížení |
| E | Prohlédnout důkaz, odebrat vzorek, sednout si na místo svědka, zvednout telefon, použít terminál |
| J | Otevřít či zavřít vyšetřovací deník |
| F | Zapnutí a vypnutí baterky |
| Esc | Pozastavení hry, zavření deníku, vstání z místa svědka |

## Obtížnosti

| Obtížnost | Podezřelí | Místnosti s vyšetřováním | Zavádějící linie | Odhad první služby | Co se mění |
|---|---:|---:|---:|---|---|
| Začátečník | 3 | 4 | 0 | 20–30 min | první konkrétní úkol ve spisu, přehledné podklady |
| Vyšetřovatel | 4 | 5 | 1 | 30–45 min | jedna okolnost ukazuje špatným směrem a má ve světě vysvětlení |
| Specialista | 5 | 6 | 1 | 45–60 min | dvě nezávislé větve se doplňují, víc alibi |
| Expert | 6 | 7 | 2 | 60–90 min | dvě slepé stopy, časovou osu a pořadí výslechů skládá hráč sám |

Časy jsou odhady pro první lidský průchod, s hráči zatím nejsou změřené.

## Průchod hráče

1. **Výběr obtížnosti** ve spisové složce. Vedle se nastavuje přístupnost: titulky se zdrojem, větší písmo, klidný režim.
2. **Převzetí spisu**: kód spisu, oběť, hlášení služby, důvod znovuotevření, otevřená otázka a nákres známé části budovy. Hlášení jde přehrát.
3. **Vstup**: hráč stojí ve služebním vestibulu a dívá se na dveře první místnosti.
4. **Vyšetřování**:
   - dokumenty a fotografie (list jde obrátit),
   - záznamy s vždy čitelným přepisem,
   - vzorek z místa činu (odběrová sada, porovnání na terminálu),
   - místo svědka: hráč si sedne a sám ověří, co je odtud vidět,
   - služební linka: výslechy, předložení podkladu otevře navazující otázku.
5. **Vyšetřovací deník (J)** se záložkami Spis, Podezřelí, Důkazy, Časová osa, Souvislosti a Výslech. Podezřelým hráč dává razítka PODEZŘELÝ / VYLOUČEN, důkazy filtruje podle místností a píše k nim poznámky. V souvislostech klade dva podklady vedle sebe (podporuje / odporuje / nejasné).
6. **Závěr** na laboratorním terminálu: čtyři odpovědi a přiložené podklady, pak podpis.
7. **Další služba**: po uzavření krátké vyprávění noci a lidský následek, pak *Nový případ*, *Zobrazit spis* nebo *Návrat na oddělení*. Archiv vede rozpracované i uzavřené spisy, poznámky a kódy pro opakování.

## Šest dramatických rodin

| Rodina | Otázka, kterou se hráč učí klást | Varianta 1 – způsob usvědčení | Varianta 2 – způsob usvědčení |
|---|---|---|---|
| Poslední políčko | Koho lze na špatném snímku vyloučit a komu věříme, že byl jinde? | znak na snímku + alibi | vyvrácený svědek (výhled) |
| Hlas po zavírací době | Slyšel svědek člověka mluvit, nebo dřívější hlas? | oprava času (přehrávka) | vyloučení alibi |
| Jméno pod sklem | Kdo při neveřejném převzetí jednal za koho? | držitel přenosného předmětu | vyloučení alibi |
| Prázdné místo ve sboru | Co mohl svědek ze svého místa opravdu vidět? | vyvrácený svědek (výhled) | znak na oděvu + alibi |
| Dvě cesty vozíku | Cestoval nemocnicí člověk, nebo jen předmět s jeho jménem? | držitel jmenovky | vyloučení alibi |
| Nedělní vydání | Kdo mohl znát jedinou větu z konkrétního vydání? | znalost textu + alibi | znak (rukopis) + alibi |

Každá varianta má vlastní oběť, rozhodný rozpor, vztah pachatele k oběti a lidský následek. Skutečné místo činu, interval, spor, obsazení i pachatel se losují. Slepé stopy mají několik podob:

- „zamlčená návštěva“, jednou kvůli nepředanému dokumentu, podruhé kvůli ochraně blízkého člověka,
- krev s nevinným původem,
- stará výhrůžka.

Hráč se tak učí, že kdo lže, nemusel vraždit.

## Čtyři dispozice nemocnice

Osový trakt, Dvě křídla, Uzavřený okruh a Centrální hala. Vestibul, recepce, místo činu, sesterna a laboratoř jsou vždy. Archiv, technické zázemí a konzultační sál přibývají s obtížností. Místnosti jsou zařízené podle rodiny případu a důkazy leží na skutečných plochách nábytku.

## Napětí a strašidelné situace

Hra nestaví na lekačkách co pár kroků. Napětí dělá tma, baterka, prázdná budova, zvuky zářivek a deště a vědomí, že se tu stala vražda. Dvě situace se vážou na postup vyšetřování:

| Situace | Spouštěč | Co se stane |
|---|---|---|
| Zvonek | hráč získá obě části rozhodného porovnání | v místnosti činu zazvoní dávno odpojený zvonek a zhasnou tam světla |
| Návrat | první návrat na místo činu po poslechu oběti | bouchnou dveře a ozve se šepot „…to jsem nebyl…“ |

Pokud je otevřený deník, situace počká, až ho hráč zavře. S titulky se zobrazí i jejich zdroj. Klidný režim tlumí záblesky a třesení obrazu.

## Herní data

- [Pokrytí knihovny případů (CSV)](data/pokryti_pripadu.csv)
- [Protokol automatických testů](data/testy-0.8.md)

## Měření pro hypotézy

Archiv spisů ukládá ke každému spisu kód, obtížnost, stav (rozpracovaný / uzavřený), datum, počet nalezených podkladů a poznámky hráče. Počet pokusů, použité nápovědy a herní čas drží uložený průchod spisu. Při slepém testování pozorovatel zvlášť zaznamená hodnocení napětí a odpověď na otázku, čím se druhý spis lišil od prvního. [Hypotézy a způsob hodnocení](../01-ideovy-plan/README.md#dvě-hypotézy)

## Historie: pevný příběh Poslední služba

Verze 0.1–0.7 obsahovaly jediný ručně napsaný případ pokoje 104 (Josef Novák, rozpor 03:10 / 03:17, obnova proudu, generátor a honička s duchem). Na něm se ověřily základní mechaniky: obracení listů, porovnání vzorků na terminálu a závěr doložený dvojicí podkladů. Od verze 0.9 ho nahradily generované spisy. Kód zůstal v repozitáři (`scenes/game.tscn`, `scripts/investigation/`), z menu se už nespouští.
