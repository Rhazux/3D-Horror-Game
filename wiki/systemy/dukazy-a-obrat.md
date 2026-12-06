---
title: Důkazy, které mění vyšetřování (pravidla v2)
date: 2026-12-06
tags: [systemy, generator, dukazy, v0-12]
aliases: [Obrat ve vyšetřování, Pravidla v2, Teorie a obrat]
---

# Důkazy, které mění vyšetřování (pravidla v2, 0.12)

Cíl 0.12 je jeden konkrétní zážitek. Hráč si udělá uvěřitelnou teorii. Pak najde důkaz, který ho donutí ji přehodnotit. U dveří umí vysvětlit, proč obvinil právě tohoto člověka. Pravidla v2 (`nc_generator.gd`, kódy `N??2-…`) proto každý mechanismus stavějí jako **teorii → obrat → závěr**. Generátor ten průběh u každého spisu ověří (`story_checks` ve `validate`). Spis, ve kterém obrat nefunguje, se nevydá.

## Otisk: kontakt není držení klíče

| Krok | Co hráč ví | Co je pořád možné |
|---|---|---|
| úvodní desky + alibi | místnost byla zamčená, zámek celý (ohledání); dva lidé nemají alibi | oba |
| otisk na pouzdře klíče (E → O-01) | dotkl se ho člověk A (po porovnání s kartou) | oba – otisk neříká kdy |
| výdejka klíčů | A si klíč vzal/a, kolonka „vráceno“ prázdná | **jen A** – silná, ale mylná teorie |
| list o vrácení (nebo kontrola tabule) | A klíč vrátil/a dávno před činem | zase oba |
| sešit vrátnice (nebo zápis pozorování) | B si klíč vzal/a z tabule těsně před činem | **jen B** |

- Řešič zná skutečnosti `needs_key`, `key_hold`, `key_return` a `key_board`. Kdo vešel do zamčené místnosti, musel mít klíč. Držení trvá od výdeje do vrácení nebo do chvíle, kdy klíč visel na tabuli.
- **Odebírací test:** bez sešitu (B) jsou znovu možní oba. Bez vrácení i sešitu se hráč vrátí k mylné teorii A. Bez stop ke klíči zbývají oba.
- **Jiné platné cesty:** sešit sám dokládá, že klíč visel na tabuli, takže stačí místo listu o vrácení. Kontrola tabule nahradí vrácení. Pozorování („viděla B odemykat“) nahradí sešit. Hodnocení nestojí na pořadí ani na „správných třech předmětech“: rozhoduje, co přílohy dohromady prokazují.
- Pořadí: podklady teorie (výdejka, pouzdro, alibi) leží v přístupných místnostech. Obrat (vrácení, sešit) leží za zamčenými dveřmi: v archivu, laboratoři, nebo kde mapa potřebuje kartu či opis. Viz test pořadí níže.

## Krev: přítomnost, nebo čin

- Laboratoř řekne, komu stopa **může** patřit: čitelné znaky jsou dva ze tří, takže sedí na dva lidi.
- Spojení s činem dává až ohledání: „útočník se při zápase pořezal“. Kdo přiloží jen krev obviněného, dostane *Správný tip bez dostatečné opory* s vysvětlením, že doložil jen přítomnost. V polovině spisů pachatel v té místnosti navíc běžně pracuje, a výsledek to řekne.
- S ohledáním a alibi druhé shody se krev vyhodnotí společně jako doložené obvinění.

## Dva záznamy: jedna událost, dva časy

- Obě kamery zachytí **tutéž** událost: ústředna dvakrát zabzučí, cvakne relé a obraz krátce potemní. Přehrávač ji ukáže v obraze, ve zvuku i v přepisu (`[zvuk: dvojí zabzučení ústředny, pak cvaknutí relé]`). Provozní kniha rozvodny dokládá, že taková událost byla v noci jediná.
- Návnada: jednotlivé krátké výpadky byly během noci několikrát. Kamera i recepce mají každá jiný, takže posun z nich nevychází.
- Kniha vrátnice dokládá, že hodiny recepce jsou seřízené podle rozhlasu. Teprve s ní jde čas z kamery převést na čas nemocnice. U obtížností bez známého času určuje interval činu právě tohle.
- Nový řádek protokolu **„Jak jdou hodiny kamery proti recepci“** má čtyři možnosti: správný posun, obrácené znaménko, posun z jednotlivých výpadků, „nelze srovnat“. Za dveřmi hra ukáže, kde se přepočet rozešel s údaji: společná událost, správný směr a v jaké chvíli kdo seděl u pultu. Bez přiložené provozní knihy dostane i správná odpověď jen *chybí opora*.
- Příklad kontroly výpočtu: kamera má událost ve 21.54.32 a recepce ve 21.49.40, takže kamera jde o 4 min 52 s napřed. Útok na kameře ve 22.14.06 je na recepci ve 22.09.14.

## Měření v dávce (240 spisů, s historií jako v menu)

| Hodnota | 0.11 (v1) | 0.12 (v2) |
|---|---|---|
| spisy se dvěma relevantními nahrávkami | 22 | 53 |
| … z nich jde srovnat | 22 | 53 |
| … z nich srovnání změní závěr | 22 | 53 |
| otisk / krev / číslo / záznamy | 37 / 98 / 83 / 22 | 60 / 68 / 59 / 53 |
| záložních spisů | 0 | 0 |

Pořadí objevů při přirozeném průchodu (`tests/nc_order_test.gd`): nejdřív otevřené místnosti, pak místnosti za kartou a opisem.

| Mechanismus | Spisů | Podklady teorie dřív než obrat | Teorie jako jediné jiné jméno |
|---|---|---|---|
| otisk | 44 | 44 | 31 |
| záznamy | 51 | 51 | – |
| krev | 49 | 38 | – |
| číslo předmětu | 56 | 38 | – |

## Znovuhratelnost

Na téže mapě se mezi novými spisy střídají:

- mechanismus (jiný než poslední dva),
- důvod znovuotevření (7 variant: anonymní dopis, revize pitvy, stížnost rodiny, krabice z inventury, pojišťovna, svědek, audit),
- původní závěr (nehoda / vetřelec / podezření na konkrétního člověka),
- vztahy k oběti (8 motivů),
- místnost hlavního podkladu.

Polohy rekvizit se mění zvlášť. Popisy stop se řídí skutečným místem („Cizí kapky krve – pod stolem u zdi“, pouzdro „leželo na místě činu, stůl u horní stěny“). Test pestrosti (`tests/nc_variety_test.gd`) projde šest spisů po sobě: každý se od předchozího liší aspoň ve 3 ze 4 příběhových prvků.

Related: [Nové spisy](nove-spisy.md), [Výchozí chování 0.11](../vyvoj/chovani-v0-11.md), [Závěrečný protokol](zaverecny-protokol.md), [Testovací protokol v0.12](../technika/testovaci-protokol-v0-12.md)
