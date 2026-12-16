# Opakování případů N6

16. 12. 2026 • Godot 4.7.2 stable ed1daf0bf • Windows • samostatné místní profily • [úplné počty a SHA-256 zdrojů](history.json)

V šestnácti skupinách po sto případech se výběr i obsah vždy shodly po přerušení a novém startu procesu. Každá skupina odpovídá jedné adrese a obtížnosti. Řídicí proces připravil 1 600 případů. Druhý připravil prvních padesát pro každou kombinaci a skončil. Třetí pokračoval od 51. případu. Porovnání zahrnulo každý kód, otisk celého spisu, stav historie po uložení a na konci také oba soubory historie včetně zálohy. U pozic 1, 50, 51 a 100 se ověřilo i přímé znovuvytvoření podle kódu.

Stejná posloupnost vstupních semen simuluje běžné losování. Začátečník při prázdném profilu dostal volbu úvodního případu. Veškerá čísla níže počítají jen jednu z obou shodných sad. Jde o výběr a ukládání dat, ne o šestnáct set fyzických průchodů.

## Co se hráči může opakovat

Žádná dvojice nesmí překročit hranici mezi různými skupinami. Sloupec +3 srovnává první případ se čtvrtým, druhý s pátým a tak dále. Kromě přesného odstupu používá JSON také okno posledních 1, 3, 5 a 10 případů v poli `window`. Počítají se pouze pozice s plným oknem.

| Shoda | +1 z 1 584 | +3 z 1 552 | +5 z 1 520 | +10 z 1 440 |
| --- | ---: | ---: | ---: | ---: |
| Přesný kód | 0 | 0 | 0 | 0 |
| Zápletka bez jmen a místností | 0 | 0 | 1 | 0 |
| Podnět + oba postupy + zakončení | 0 | 16 | 29 | 36 |
| Podnět + postup u předmětu + zakončení | 0 | 108 | 111 | 105 |
| Původní teorie podle rodiny příběhu | 102 | 211 | 252 | 213 |
| Postup určení osoby | 0 | 357 | 391 | 397 |
| Postup určení předmětu | 0 | 354 | 358 | 355 |
| Úvodní listina | 0 | 354 | 358 | 355 |
| Druh koncové značky | 338 | 484 | 476 | 451 |
| Závislosti úkonů | 784 | 772 | 747 | 710 |
| Pořadí práce | 784 | 772 | 747 | 710 |
| Dvojice kontrola a inventář | 0 | 354 | 358 | 355 |
| Celý sled sektorů | 24 | 29 | 21 | 15 |
| První sektor | 1584 | 1552 | 1520 | 1440 |
| Poslední sektor | 557 | 761 | 732 | 726 |
| Typy stop k porovnání | 40 | 329 | 341 | 345 |
| Stejná hledaná osoba | 34 | 58 | 77 | 57 |
| Stejná oběť | 48 | 79 | 103 | 75 |
| Vizuální kompozice | 69 | 123 | 110 | 123 |
| Sekvence čtyř klidových událostí | 10 | 12 | 9 | 17 |

Zápletka bez jmen nezahrnuje číslo místnosti ani konkrétní osobu. Zahrnuje příběhovou rodinu, strukturu a druhy faktů ve stopách, obě úvahy, podnět, koncovou značku, zdroje, časový režim, druhy porovnání, pracovní pořadí a závislosti. První sektor vychází z počátku práce nad doklady. Celá trasa je sled přidělených sektorů podle pracovního pořadí, nikoli délka či přesná trasa chůze. Typy stop jsou dostupné k porovnání, povinnost použít konkrétní nástroj z nich nelze samostatně vyvodit. Původ mylné teorie odhaduje identifikátor premisy.

Čtyři zvukové události vybral skutečný výběrový kód v klidové fázi. Zachován je zvukový seed a počáteční losování časů. Pohyb, dveře, další fáze a průběh přehrávání do této kontroly nevstupují. Poslech a opakování při skutečné chůzi zůstávají samostatným testem.

## Rozložení a omezený výběr

Postupy pro osobu podle dat generátoru • blood 331, chain 476, clock 425, witness 368.

Postupy pro předmět • counter 398, duplicate 404, overnight 402, press 396. Koncové značky • notch 539, stripe 529, stud 532.

Generátor zaznamenal 0 omezených voleb z 1 600. V této revizi hlásí `bounded choice`, jestliže se i po omezeném hledání zopakuje poslední podnět, postup pro osobu nebo kombinace postupů. Takto zaznamenaný výběr musí pořád projít validací. Počet odmítnutí kandidáta validací činí 0. Selhání vráceného výběru ani prázdný spis se nevyskytly. Datová kontrola nenahrazuje nezávislé řešení.

V první zkoušce stejných sledů měla každá mapa jediný úvod a jediný koncový symbol. Následující zkouška odhalila jen tři úvody na mapu. Nyní je nejnižší počet různých úvodních listin v jedné skupině 4 a koncových značek 3. U všech koncových značek se nadále používá boční osvětlení. Všem scénářům se může opakovat stejné první pracoviště.

## Dvojice k dalšímu srovnání

[Druhé vyhodnocení všech 79 200 dvojic](history-pairs.md) porovnává pracovní postupy a trasu po jednotlivých sektorech. U deseti dvojic se shodovalo všech třináct sledovaných vlastností.

V každé skupině jsme porovnali všech 4 950 dvojic. Skóre sčítá váhy shod, maximum je 17. Nejvyšší váhu mají trasa a úvaha nad předmětem. Přesné váhy jsou v `closest_weights`. Skóre nezahrnuje jména ani počty bodů. Stejné skóre rozhoduje pořadí kódů. Kontrola přímo ve světě zatím u těchto dvojic není doložená.

| Adresa | Obtížnost | Skóre | A | B |
| --- | --- | ---: | --- | --- |
| Nemocnice | Beginner | 15 | N116-R9FGK-C | N116-53F3A-D |
| Nemocnice | Investigator | 15 | N126-PQM4K-F | N126-ETVYG-C |
| Nemocnice | Specialist | 15 | N136-Z8ENK-B | N136-ETWYB-A |
| Nemocnice | Expert | 14 | N146-GPMTQ-C | N146-6U2RU-B |
| Kino | Beginner | 14 | N216-XTZG6-C | N216-7NKGQ-E |
| Kino | Investigator | 14 | N226-Z8HM4-D | N226-NXACW-F |
| Kino | Specialist | 14 | N236-J37YC-F | N236-D6WFE-D |
| Kino | Expert | 15 | N246-QNNZE-A | N246-4GPK5-C |
| Třídírna | Beginner | 16 | N316-JAR8Z-D | N316-HCXA8-A |
| Třídírna | Investigator | 14 | N326-ZE5WF-F | N326-3N9US-F |
| Třídírna | Specialist | 15 | N336-Z8NMB-J | N336-EYH5T-D |
| Třídírna | Expert | 14 | N346-UHWC7-E | N346-2VT5F-F |
| Kaple | Beginner | 15 | N416-53TZE-E | N416-C89GP-C |
| Kaple | Investigator | 16 | N426-93BLE-E | N426-NS64W-F |
| Kaple | Specialist | 14 | N436-Z4FDX-A | N436-GFACH-B |
| Kaple | Expert | 14 | N446-M54LB-A | N446-Z4GDS-C |

## Opakování měření

[Scéna](../../src/tests/field_history.gd) · [spouštění](../../tools/latency/field_019/history.py) · [vyhodnocení](../../tools/latency/field_019/history_report.py)

V kořeni repozitáře nastavit cestu k editoru 4.7.2 a k nové prázdné soukromé složce mimo repozitář. Při měření výkonu tuto kontrolu nespouštět.

```powershell
python -B tools/latency/field_019/history.py "$godot" "$out" --parallel
python -B tools/latency/field_019/history_report.py "$out" "$out/summary.json"
```

Soukromé řádky obsahují podklady k řešení. Zveřejnit lze pouze souhrn, který jednotlivé odpovědi vynechává.
