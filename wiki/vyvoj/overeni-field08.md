---
title: Místa nálezu a ověření spisů ve Field 08
date: 2026-12-17
tags: [vyvoj, zkousky, v0-19]
---

# Field 08 · Místo nálezu

[Galerie a porovnání](../../docs/atlas-0.19/field08/README.md) · [Časové osy Field 07](overeni-field07.md) · [Postup zkoušek](../../tools/latency/field_019/README.md) · [Manifest](../../CURRENT.json)

Testovaný zdroj `e12024b74623760466c23c527706fe77288a8201`, sestavení `019-F08-e12024b7-8e19532a`. Soukromá zkouška Windows x64, Godot 4.7.2, Forward+, High H. Na testy se používají oddělené složky s kopiemi exportu. Pro automatické průchody se připojuje zkušební řízení. Běžné spuštění rozbaleného ZIPu proběhlo bez něho.

## Co hledat

Ve čtvrtém provedení místa činu N9 zůstává pracovní záznam u příslušného zařízení. Přenosné stopy a část listin ležících na stejné pracovní ploše mohou spadnout k jejímu okraji. Výběr místa vychází z kódu a konkrétního předmětu. Zohledňuje obsazenou plochu, pohyb dveří, odstup dalších nálezů a přístup k odběru. Při nedostatku vhodných bodů má přednost dosažitelnost. Stejná poloha se může v jiném spisu opakovat. Dříve uložená provedení 1 až 3 si ponechávají své rozmístění.

Na zemi lze najít jeden ze šesti nových detailů. Vezmi pásku v šestém slotu, zamiř na nález a použij **E**. V **J → Evidence** si prohlédni měřítko, otoč záznam a vrať se k líci. Zkus odlišit volné vlákno od nitě, která drží knoflík. Přítomnost vlasu sama nedokládá čas přenosu ani totožnost. Nález je doplňkový, neuvolňuje povinnou odpověď ani neoznačí viníka.

| Nález | Počet v 49 průchodech |
|---|---:|
| Vlasy v natržené podšívce | 8 |
| Knoflík přišitý k manžetě | 9 |
| Vlákna v roztrženém lemu | 5 |
| Nit na mosazném knoflíku | 10 |
| Vlasy zachycené v gáze | 8 |
| Odtržená podsádka kabátu | 9 |

Modely a záběry s měřítkem vznikly v Blenderu 5.3 ze [zdroje modelů](../../assets-raw/blender/traces19.py) a [fotografického nastavení](../../assets-raw/blender/examination19.py). Při kontrole zdroje `3013b074` byl materiál bez barev vrcholů. V `e12024b7` je hra čte přímo na povrchu stopy. Galerie porovnává tutéž scénu a polohu baterky. Úzký úhel 12° slouží jen ke kontrole detailu. Sedm vykreslených opakování na RTX 4060 Laptop pokrývá všechny adresy, včetně čtyř různých směn v nemocnici. Následovaly kontroly odběru a líce i rubu v deníku. Při jednom dřívějším přiblížení se změnil směr záběru a detail se musel znovu zaměřit. Offline galerie prošla kontrolou 42 položek, přepínače, filtrů a otevření detailu při šířkách 408 a 1366 px.

## Případy se skutečným pohybem v exportu

| Adresa | Uzavřené archivy | Přijaté volby |
|---|---:|---:|
| Nemocnice sv. Anny | 13 | 48 |
| Greywick Picture House | 12 | 43 |
| North Quay Sorting Office | 12 | 44 |
| Blackthorn Chapel | 12 | 46 |
| Celkem | 49 | 181 |

Automat v exportu při pohybu bez vykreslení využívá polohy a typy předmětů. Prochází fyzikou, zkouší postoje, sbírá stopy, používá laboratoř, otáčí listy a cituje AP-2. Do výběru odpovědí nepředává souřadnice, identifikátory odpovědí, kód ani správné řešení. [Samostatný čtenář](../../tools/latency/field_019/paper_reader.py) zpracuje promíchané hráčské texty, záznamy, hodnoty a nabídky. Zná formulace současných šablon. Před vyhodnocením se uloží závěry s prameny a jejich otisk. Po odevzdání se ověří obsah archivů. Zkouška neurčuje, zda nový hráč najde stopy bez pomoci, ani zda existují další obhajitelná řešení.

Zapsáno 25 473,9 m pohybu, 1 440 nálezů, 1 436 osobních os a 17 průchodů se ztlumeným zvukem. Ve všech 49 případech se podařilo odebrat novou stopu. Nejmenší naměřená vzdálenost mezi středy kontrolovaných podlahových stop na místě činu byla 1,334 m. Ve dvou případech zůstala doplňková mosazná známka na samostatné ploše. Výsledky staršího exportu, záběry pro galerii ani opakování pro video nejsou přičteny.

## Zkouška nad úplnými podklady

V každé ze 16 kombinací mapy a obtížnosti bylo 625 různých vydaných spisů. U 10 000 případů vzniklo 293 005 časových os, 42 044 předání a 27 159 pozorování. Kontrola generátoru zaznamenala 794 odmítnutí, další interně přeskočené pokusy tento součet nezahrnuje. Vyhodnocení přijalo 36 704 zvolených odpovědí. Podklady i uzamčené závěry z předchozího exportu `3013b074` byly znovu porovnány a odevzdány na `e12024b7`. Po sjednocení pořadí byly podklady shodné, výsledné otisky hodnocení souhlasily u všech 20 dávek. Jde o kontrolu úsudku nad úplnými spisy bez hledání na mapě.

V každém spisu bylo zvlášť zkoušeno promíchání, přidané cizí pole, duplicitní zdroj, přepis a stejné jméno dvou osob. Po odebrání opory v záznamu se 40 000 dílčích kontrol zastavilo pro nedostatek podkladů. Výsledek platí pro testované šablony.

Základní struktura příběhu se opakuje. Vzniklo 672 podpisů a nejčastější byl použit 48krát. V oddělených 16 sériích po 100 případech se při 16 926 kontrolách neobjevila chyba. Podpis vychází ze scény, větve, trasy, stavu a místa bez jmen, pořadí voleb a posunu hodin. Žádné bezprostřední opakování mezi posledními pěti. Jedna struktura se v sérii objevila až pětkrát. Čísla nevyjadřují počet samostatně napsaných příběhů.

| Různé podpisy ze 100 | Beginner | Investigator | Specialist | Expert |
|---|---:|---:|---:|---:|
| Nemocnice | 69 | 75 | 74 | 73 |
| Kino | 69 | 69 | 80 | 75 |
| Třídírna | 74 | 73 | 74 | 72 |
| Kaple | 76 | 73 | 73 | 72 |

## Historie, obnova a hranice zkoušek

Po odevzdání otevři **Show full reconstruction → Reconstruct a person’s shift**. Totéž lze znovu udělat v archivu. Každý člověk má časovou osu, výroky a dohledatelné zdroje. Kontrola 96 směn zahrnula 2 809 lidí, 13 260 úseků pěší cesty, 1 103 přestávek, 388 předání a 261 kontaktů. Dalších 4 683 kontrol cest zahrnulo 151 zamčených průchodů a šest směn přes půlnoc. Model má [omezení popsaná ve Field 07](overeni-field07.md). Shodu se starým obsahem jsme porovnali na 128 kódech N1 až N8. Ověřený neúspěšný zápis, následné opakování a restart zachovaly případ. Po obnově fungovala citace AP-2 přes časovou osu a návrat do J i z archivu.

Export má 27 souborů a 1 515 položek PCK. Proběhla kontrola SHA-256, rozbalení a spuštění na Windows i vyvolání F5 v izolovaném editoru bez obrazu. Při časně vynuceném konci po 240 snímcích byl návratový kód 0, ale log ohlásil osm živých objektů a čtyři používané zdroje. Po delším načtení se hlášení neopakovalo. Příčina při krátkém ukončení zůstává otevřená. Podrobný log navíc hlásil chybějící systémovou vrstvu EOSOverlay. Nastavení systému se neměnilo.

**Vydání pozastaveno.** Nezávislé hraní člověkem, přístupnost, dlouhé relace na dalších strojích, konečné hlasy, oprávnění k distribuci včetně kontroly portrétů a přejímka ve Steamworks zůstávají otevřené. Pracovní zvuk, řešení, profily a nové binární sestavení zůstávají soukromé. Veřejný Windows balíček je nadále 0.18-dev Ledger 05. Výkon se v této etapě nehodnotil.
