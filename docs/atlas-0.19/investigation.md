# Odložené spisy 0.19-dev · ověření vyšetřování

**Field 01 · `76f373b4` · Windows, Godot 4.7.2, bez obrazu.** Závěrečné dávky obsahují 10 000 platných případů a 48 dokončených průchodů od služebny po opětovné otevření výsledku v archivu. Tři úmyslně nedostatečná odevzdání dostala očekávané hodnocení. Výsledky platí pro tuto sadu na Field 01. Field 02 vyžaduje samostatnou kontrolu.

## Co ověřily průchody

Každá ze čtyř map a čtyř obtížností dostala tři různé případy. Ze 48 kódů se 47 vyskytuje i v datové dávce. Zbývající je pevný úvodní případ kina. [Testovací skript](../../tools/latency/field_019/walk.gd) prošel trasu ve scéně, získal důkazy a použil funkce herního řešitele nad zpřístupněnými záznamy. Výběr odpovědí i příloh byl automatický.

| Průchod | Dokončeno | Doložené odpovědi | Nálezy | Přílohy |
|---|---:|---:|---:|---:|
| Základní výbava | 16/16 | 45/45 | 505 | 207 |
| Placená konzultace | 16/16 | 49/49 | 492 | 213 |
| Ukončení a obnovení | 16/16 | 43/43 | 504 | 193 |
| Celkem | 48/48 | 137/137 | 1 501 | 613 |

- Test ověřil 48 určení osoby, 48 předmětu, 24 časových oken, 10 porovnání hodin a 7 míst. Ve všech 48 archivech se shodovaly počty na obrazovce výsledku a celkem 2 712 údajů o umístění.
- Konzultace odečetla jednou 10 ze 40 kreditů. Po obnovení ve druhém procesu souhlasil identifikátor průchodu, připnutá poznámka zůstala čitelná a rub šel znovu otevřít. Kombinace restartu s konzultací a jiné placené služby nejsou v této matici.
- Všech 64 procesů skončilo s kódem 0. **Dvě upozornění** na nedostatek místa u zdi v sektoru R vznikla před restartem i po něm u téhož případu ve třídírně na Expert. Průchod uspěl, osazení potřebuje vizuální kontrolu.
- Na samostatných kopiích úvodního případu dostal prázdný protokol 0/2, správné odpovědi bez příloh 0/2 a chybné obvinění s 11 přílohami 1/2. Po opětovném otevření archivu se počty shodovaly. Tyto tři kontroly mají jen logy, bez samostatných údajů o návratovém kódu.

## Co ověřily datové dávky

Osm dávek po 1 250 případech dává 625 případů na každou kombinaci mapy a obtížnosti. Při prázdné historii generátor zkusil 10 304 rozložení a 304 jich zamítl. Z 10 000 vydaných případů vyžadovalo 284 více pokusů, nejvýše čtyři. Kontrola nezachytila neplatný vydaný případ ani vyčerpání výběru. Každý obsahoval osm požadovaných sektorů.

| Typ úvahy | Datové případy | Průchody ve scéně |
|---|---:|---:|
| Krevní stopa | 1 640 | 9 |
| Posloupnost předání | 4 180 | 18 |
| Porovnání hodin | 2 329 | 10 |
| Svědectví | 1 851 | 11 |

Datový test programově zpřístupnil záznamy a porovnání, ověřil 29 025 odpovědí a u každého padesátého případu navíc zkontroloval obnovení vybraných dat podle kódu. [Samostatný řešitel](../../tools/latency/field_019/independent.py) pracoval s promíchanými podklady a strukturovanými fakty. Jeho souhrny potvrzují jediné řešení u 10 000 z 10 000 případů. [Opakování při delším hraní](history.md) řeší samostatný test.

Samotné generování mělo medián 27,782 ms, p95 70,719 ms, p99 98,076 ms a maximum 421,463 ms. Percentily používají pořadí zaokrouhlené nahoru. Časy nezahrnují vykreslení ani načtení scény. Z těchto testů nelze odvodit FPS, čitelnost, přirozenou délku hraní ani samostatnou řešitelnost člověkem.

## Jak přepočítat souhrn

[Veřejný JSON](investigation.json) obsahuje rozpad podle mapy, obtížnosti, typu úvahy, větve stop a způsobu průchodu. [Skript](../../tools/latency/field_019/summary.py) používá standardní knihovnu Pythonu 3.10+. V kořeni projektu nastavte `$qa` na soukromou složku QA019. Stačí jedna z příslušných kontrol.

```powershell
python -B tools/latency/field_019/summary.py "$qa" --check docs/atlas-0.19/investigation.json
python -B tools/latency/field_019/summary.py "$qa/results.zip" --check docs/atlas-0.19/investigation.json
```

Skript ověřuje dokončení osmi dávek, součty druhého řešitele, jednotlivé fáze průchodů a tři negativní kontroly. Při chybě zastaví výpočet. Součty zahrnují jen závěrečné sady, nezachycují předchozí pracovní pokusy. Přepočet znovu nespouští hru ani řešitele. `input_sha256` pokrývá 155 vstupů seřazených podle relativní cesty, každý jako cesta, tabulátor, SHA-256 a LF. Přepínač `--output` vytvoří nový JSON a `--private-zip` nový archiv vybraných protokolů mimo repozitář. **Archiv obsahuje řešení a patří pouze do soukromého úložiště.**
