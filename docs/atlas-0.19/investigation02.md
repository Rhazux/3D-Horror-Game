# Odložené spisy 0.19-dev · Field 02

**Windows · Godot 4.7.2 · `1f3ac852` · bez vykreslení.** Ve všech 16 kombinacích mapy a obtížnosti prošly tři různé případy od služebny po opětovné otevření výsledku v archivu. Test tedy úspěšně dokončil 48 z 48 průchodů. Tři cíleně nedostatečné protokoly nedostaly plný počet bodů.

## Průchody ve scéně

| Způsob | Dokončeno | Doložené odpovědi | Nálezy | Přílohy |
|---|---:|---:|---:|---:|
| Základní výbava | 16/16 | 45/45 | 505 | 207 |
| Placená konzultace | 16/16 | 49/49 | 492 | 213 |
| Ukončení a obnovení | 16/16 | 43/43 | 504 | 193 |
| **Celkem** | 48/48 | 137/137 | 1 501 | 613 |

[Testovací skript](../../tools/latency/field_019/walk.gd) prošel scénou, získal důkazy a pomocí funkcí herního řešitele vybral odpovědi a přílohy. Zkontroloval 48 odpovědí na otázku po osobě, 48 na otázku po předmětu, 24 časových oken, 10 porovnání hodin a 7 míst. V archivu souhlasily součty i 2 712 údajů o umístění. S datovou dávkou se překrývá 47 průchodů, navíc je pevný úvodní případ kina.

- Konzultace odečetla jednou 10 ze 40 kreditů. V samostatné skupině po restartu souhlasil identifikátor průchodu, připnutá poznámka zůstala čitelná a rub šel znovu otevřít. Kombinace restartu s konzultací a jiné služby v matici nejsou.
- Všech 64 procesů skončilo s kódem 0. Ve třídírně na obtížnost Expert se dvakrát objevilo **upozornění na nedostatek místa u zdi v sektoru R**, jednou před restartem a jednou po něm. Průchod uspěl, osazení potřebuje vizuální kontrolu.
- Tři samostatné záporné zkoušky na úvodním případu kina ověřily výsledek i archiv. Prázdný protokol dostal 0/2, správné odpovědi bez příloh 0/2 a chybné obvinění s 11 přílohami 1/2. Všechny tři procesy skončily s kódem 0.

## Datová kontrola

Osm dávek po 1 250 případech dává 625 na každou kombinaci mapy a obtížnosti. S prázdnou historií generátor vyzkoušel 10 304 rozložení a 304 z nich zamítl. Další pokus potřebovalo 284 případů. Všech 10 000 vydaných případů mělo osm požadovaných sektorů, žádný nepropadl kontrolou. Datové testy ověřily 29 025 odpovědí a navíc u každého padesátého případu obnovu vybraných údajů podle kódu.

| Typ úvahy | Datové případy | Průchody ve scéně |
|---|---:|---:|
| Krevní stopa | 1 640 | 9 |
| Posloupnost předání | 4 180 | 18 |
| Porovnání hodin | 2 329 | 10 |
| Svědectví | 1 851 | 11 |

[Samostatný řešitel](../../tools/latency/field_019/independent.py) ověřil jediné řešení u 10 000 případů nad promíchanými podklady a strukturovanými fakty. Generování mělo medián 39,788 ms, p95 98,064 ms, p99 151,775 ms a maximum 1 002,546 ms. Dávky běžely souběžně, takže z rozdílu proti Field 01 nelze vyvodit změnu výkonu při běžné hře. Percentily používají pořadí zaokrouhlené nahoru. Časy měří pouze generátor. Testy nehodnotí FPS, čitelnost, přirozenou délku hraní ani samostatnou řešitelnost člověkem.

## Oddělení sestavení

[Veřejný souhrn](investigation02.json) vychází pouze ze složek `batch02`, `matrix02` a `invalid02-*`. Při sběru [nástroj](../../tools/latency/field_019/summary.py) ověřil SHA-256 souborů EXE a PCK a shodu jejich odkazů ve všech pracovních složkách. Dřívější [Field 01](investigation.md) má vlastní protokoly. Součty datové kontroly a průchodů se shodují včetně rozdělení podle map a obtížností.

Z kořene repozitáře spusťte jednu z následujících kontrol s Pythonem 3.10+ a cestou k soukromé složce QA019 v `$qa`.

```powershell
python -B tools/latency/field_019/summary.py "$qa" --field02 --check docs/atlas-0.19/investigation02.json
python -B tools/latency/field_019/summary.py "$qa/results02.zip" --field02 --check docs/atlas-0.19/investigation02.json
```

Přepočet ze soukromého ZIPu ověřil shodu souhrnu nad 158 protokoly a metadaty. Nepotřebuje sestavení a znovu nespouští hru ani řešitele. Zahrnuje závěrečné dávky a průchody, předchozí pracovní pokusy nezapočítává. Archiv obsahuje řešení a nesmí se zveřejnit.
