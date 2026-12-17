---
title: Historie směn a ověření stop ve Field 07
date: 2026-12-17
tags: [vyvoj, zkousky, v0-19]
---

# Field 07 · zkoušky zdroje 2977a36e

[Navazující Field 08](overeni-field08.md) · [Galerie](../../docs/atlas-0.19/field07/README.md) · [Přehled verzí](../../CURRENT.json)

Testovaný soukromý Windows x64 má ID `019-F07-2977a36e-ec18c40c`. Godot 4.7.2, Forward+, High H. Všechny výsledky níže patří tomuto zdroji nebo uvedenému exportu. Každý běh má vlastní data.

## Co se dá po vyšetřování rekonstruovat

V novém N9 je pro každou směnu samostatný chronologický záznam. Zahrnuje dvacet osob v adresáři, oběť, personál i další účastníky události. Osoby se stejnou směnou mají společné události. Průchod a návrat, vydání klíče, převod předmětu, přestávku či převoz lze číst v časovém pořadí. Hra rozlišuje činnost, výrok člověka a zdroj, který byl při pátrání k dispozici. Příchod na rubu seznamu je přístupný až po jeho otočení. Další kontrolou je účetní kniha, průvodka nebo záznam hodin.

Úplná rekonstrukce je dostupná ve výsledku a po návratu z archivu. Při generování nového spisu se odmítá například souběh neslučitelných povinností. Starý kód nedostane náhradní řešení. Pokud k němu nelze bezpečně doplnit osu, zůstane bez tohoto rozšíření. Kontrola 128 starších kódů N1 až N8 zachovala původní otisky.

Úseky vycházejí z povinných událostí scénáře a tras přes průchody. Čas cesty je odhad. Některé služby probíhají mimo herní prostory. Nejsou zmapované veškeré dobové překážky, zorná pole, slyšitelnost ani vědomosti všech osob. Podpisy příběhů zachycují opakování základní struktury. Nejsou měřítkem toho, zda je zážitek pro člověka pokaždé nový.

## Dvě oddělená ověření

| Adresa | Automatické případy v exportu | Doložené odpovědi |
|---|---:|---:|
| Nemocnice sv. Anny | 13 | 48 |
| Kino | 12 | 43 |
| Třídírna | 12 | 44 |
| Kaple | 12 | 46 |
| Celkem | 49 | 181 |

Po třech průchodech v každé ze 16 kombinací a jeden opakovaný výjezd do nemocnice. 17 průchodů se ztlumeným zvukem. Celkem 1 432 nálezů a přibližně 24,69 km pohybu při zkoušce bez kreslení. Sedm vykreslených opakování na RTX 4060 Laptop je v galerii odděleně. Záběry z archivu a celý rozhovor s řešením zůstaly soukromé.

Řízení pohybu používá souřadnice, druh předmětu, kontroly fyziky a zkouší dosažitelné postoje. Získává data odběrem, čtením obou stran, laboratoří a citacemi AP-2. Uspořádání dokumentů a voleb je promíchané. Oddělený proces před hodnocením zapíše odpovědi, důvody a tituly zdrojů. Jeho vstupem jsou hráčské texty. Zná pravidla a formulace současných šablon. Nesvědčí to o samostatném objevení stopy člověkem. Závěrečný protokol se vyhodnotí až po uzamčení. Ověřen je také obsah 49 samostatných archivů.

Druhou zkouškou bylo 10 000 spisů s úplnými podklady, po 625 na kombinaci. Vzniklo 293 005 časových os, 42 044 předání a 27 159 pozorování. Zaznamenáno 794 odmítnutých pokusů. Počítají se jen odmítnutí zaznamenaná validátorem. Přijato 36 704 voleb. Vzniklo 672 různých strukturních podpisů, nejčastější byl použit 48krát. Ve všech 10 000 zkouškách přeskupení podkladů zůstaly odpovědi stejné. Čtenář odmítl stejně pojmenované osoby, zdvojený zdroj, kopii rozhovoru a cizí pole. Ve 40 000 případech se po odstranění jednoho ze čtyř podkladů úlohy s nahrávkou zdržel odpovědi.

## Kontroly ve zdroji a soukromém balíčku

- 96 směn, 2 809 souvislých os, 13 260 úseků pěšky, 1 103 přestávek, 388 převodů, 261 kontaktů a 92 úseků společného převozu. Test zachytil i porušenou pečeť po změně obsahu. Samostatně 4 683 kontrol času cesty, z toho 151 uzamčených průchodů a šest překročení půlnoci.
- 16 sérií po 100, celkem 16 926 kontrol, 12 scén a 24 větví. Podpis tvoří scéna nahrávky, struktura případu, trasa, změna stavu a místo. V řadách vyšlo 69 až 80 podpisů. Žádné opakování v posledních pěti, nejvýše pět návratů stejného podpisu v jedné stovce.
- Oddělená sada 768 spisů ve zdroji, 2 802 voleb. Z 19 842 odstranění jedné položky zůstalo 10 926 závěrů beze změny a u 8 916 čtenář odmítl rozhodnout. V žádné zkoušce nepřeskočil na jinou osobu. Dalších 64 trojic kontrol postihlo nesprávnou volbu, přiložení všeho a slabé doložení. Stále chybí vyčerpávající zkouška rovnocenných minimálních sad i všech odvozených kopií.
- Zablokovaný zápis a opakování, restart, připnutá poznámka na rubu, citace v časové ose, přehrání po uzavření ze stejné pozice 1,1 s. Ověřeno 1 536 kontrol klíčů, 90 poloh ukazatelů a šest simulací kariéry po 100 pokusech. Ruční poslech a dlouhodobý návrat hráče dosud chybějí.

## Zaznamenané problémy

Tři dávky při časném odchodu hlásily osm zbylých objektů a čtyři prostředky. Při opakování po načtení přes běžné ukončení hry se varování nevrátilo. Obdobné varování měly krátké zkoušky zvuku a historie. Příčina v enginu není prokázána. Opravené pořadí kontroly kamery odstranilo chybu pomocné zkoušky před přiřazením hráče. Přerušená zkouška obnovy se opakovala od začátku na jiném profilu. Původní neúplný běh se nezapočítal.
