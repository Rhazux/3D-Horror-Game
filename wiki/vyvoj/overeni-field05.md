---
title: Ověření Windows · Field 05
date: 2026-12-17
tags: [vyvoj, windows, v0-19]
---

# Odložené spisy · 0.19-dev Field 05

**Soukromá zkouška pro Windows x64** · [Galerie bez výsledků](../../docs/atlas-0.19/field05/README.md) · [[denik-vyvoje|Vývojový deník]] · [[../hra/navod-pro-hrace|První služba]]

| Identita | Hodnota |
|---|---|
| Zdroj | `13c0542fadcba025c813a90ff49f9d6ca449e286` |
| Strom src | `6e6bde54214798140927b8bd16aa1cc4a7ced84b` |
| Windows | `019-F05-13c0542f-a0189c76` · 4.7.2 High H · Forward+ |
| SHA-256 EXE | `04496d8b9526cf3c6183bb7613989072c15511db501eb6473b6efbbfcb2b69d4` |
| SHA-256 PCK | `a0189c76ab3dc4a15acc67321c5245ff8749feb814101f0e736d93de8293d070` |
| SHA-256 ZIP | `0e0fea656b651469db218c1fa92e6986db67ef90e6c033acf187b517407232f7` |
| Souborů po rozbalení | 27 · celkem 121,704,692 bajtů v ZIPu |
| Pravidla | N9 · profil 2 · tarif 2 · spis 1 |
| Stav obchodu | Bez Steam Build ID a bez schválení k vydání |

## Stav stability

**WIP · vydání pozastaveno.** Při prvním grafickém průchodu N119-ACY2B-A spadl Windows proces s testovacím ovladačem. Návratový kód 0xC0000005. Poslední řádek zaznamenal postup ke klíči, chybí zásobník. Ve stejnou dobu běžely i další testy. To neurčuje příčinu. Tři opakování téže grafické trasy poté skončila s kódem nula. Než bude možné sestavení schválit, je třeba zachytit chybu s diagnostikou, rozlišit běžný vstup od ovladače a zopakovat dotčený úsek. Pracovní ZIP není určen k prodeji.

## Výsledky na rozbaleném sestavení

- **Průchodnost.** V N339-ACY2B-A rezervace pro rozbité sklo u dveří v T uzavírala pomocnou mřížku pro chůzi. Po oddělení rezervací pro předměty bez kolize se shodný kód dohrál 5/5 bez původních dvou varování. Překážky s tělem dál blokují cestu.
- **Kino.** V N217-AAPYM-A i N217-AAPZM-A došel ovladač s kontrolou živé scény, hranic navigace a aktivního potvrzení bez odložení až k archivu. Každý výsledek 3/3 a 49 klíčů polohy. Jde o regresi bez obrazu. Nové video těchto případů chybí.
- **Shoda na dvou profilech.** N119-AC29E-C proběhl ve dvou samostatných čistých profilech se základní výbavou. Liší se ID výjezdu. Pozice, odpovědi, citace včetně časů a hodnocení jsou shodné. Další počítač a odlišná výbava zbývají.
- **Editor.** F5 v izolované kopii s odděleným úložištěm načetl služebnu s účtem na úrovni 1. Godot 4.7.2, Forward+ na RTX 4060 Laptop. Vývojový projekt nemá přesměrování testovacího profilu.

- **Bezpečný odchod A07.** Chybu zápisu vyvolala neprůchozí cesta dočasného souboru a potom neexistující složka archivu. Kontrola odložení, nového případu, zavření okna, pauzy, protokolu, návratu a opakování zápisu prošla 16 body. Další 3 po samostatném startu ověřily aktuální poznámku, uložení a shodu s archivem. Nebylo třeba plnit disk. Skutečné odpojení zařízení se nezkoušelo.
- **48 automatických průchodů F03.** Tři spisy na každou kombinaci čtyř adres a čtyř obtížností. Vstup ze služebny přes kód, pohyb, otočení dokumentů, přepis, citace, přístroj, odevzdání a návrat k archivnímu záznamu. Všech 175 odpovědí bylo uznáno. Počet otázek vychází z konkrétního spisu. Ve všech 48 archivech sedí kód, identita výjezdu, počty nálezů i přílohy. U N349-ACZC9-C přetrvává varování o místě u zdi v R. Případ skončil 4/4. Další opakování čtvrtého nemocničního spisu se stejným ID po odložení a restartu skončilo opět 3/3. Automat zná polohy předmětů. Výsledek pásky odvodil z textů a pozorování. Ostatní otázky využívají stávající herní řešič. Úplná nezávislá zkouška i hráči zbývají.
- **AP-2.** Export načetl všech 50 místních zvukových souborů včetně 24 nových mixů. Test porovnal délku s časovým plánem tam, kde existuje. Přepisy jsou v projektu i bez místních OGG. Hlasové výkony jsou syntetické a neprošly lidskou přejímkou. V kontrole se nenašla dvě zkoušená testovací prostředí z adresáře tests.
- **Tři grafické návštěvy.** Na Windows s RTX 4060 Laptop se při obtížnosti Beginner ověřilo získání prvního listu, pásky a manipulace se zařízením. K prohlédnutí jsou skutečné snímky z vykreslování. Technické průchody mimo tyto návštěvy běžely bez kreslení.
- **Kompatibilita.** U 128 kódů N1 až N8 byl na Field 04c a Field 05 stejný otisk případu při generování a stejný otisk po serializaci a obnově. Srovnávaly se odpovídající fáze obou sestavení. Jde o vzorek všech map a obtížností. Staré profily uživatele zůstaly nedotčené.

## R10 · šestnáct sérií

Windows spustil 1 600 výběrů a v každé sérii po 50. volbě zopakoval druhou polovinu z historie načtené z JSON. Všech 16 926 kontrol včetně krajních hodnot kódů, vadných podkladů, otázky z pásky a opakování prošlo. Obnova historie zde proběhla v paměti. Spuštění samostatného procesu je doložené pro jeden rozehraný spis.

Při srovnání se ignorují jména, datum, pořadí možností a posun hodinek. Sledovanou kombinaci tvoří situace na lince, stav zařízení, metoda objasnění útoku, druh dokladu o předmětu, místo útoku a délka časového okna. Žádné dva sousední výjezdy neměly stejnou pásku. V předchozích pěti volbách se neopakovala ani kombinace bez délky okna. Později nastalo 106 opakovaných výskytů a 120 shodných dvojic. Tato metrika nevyjadřuje úplnou shodu minulosti ani prožitek hráče.

| Adresa | Obtížnost | Různé kombinace ze 100 | Další výskyty | Stejné dvojice |
|---|---|---:|---:|---:|
| Nemocnice | Beginner | 91 | 9 | 10 |
| Nemocnice | Investigator | 93 | 7 | 8 |
| Nemocnice | Specialist | 94 | 6 | 7 |
| Nemocnice | Expert | 92 | 8 | 12 |
| Kino | Beginner | 91 | 9 | 12 |
| Kino | Investigator | 88 | 12 | 13 |
| Kino | Specialist | 95 | 5 | 5 |
| Kino | Expert | 95 | 5 | 5 |
| Třídírna | Beginner | 94 | 6 | 6 |
| Třídírna | Investigator | 95 | 5 | 6 |
| Třídírna | Specialist | 93 | 7 | 7 |
| Třídírna | Expert | 94 | 6 | 6 |
| Kaple | Beginner | 95 | 5 | 5 |
| Kaple | Investigator | 94 | 6 | 7 |
| Kaple | Specialist | 93 | 7 | 8 |
| Kaple | Expert | 97 | 3 | 3 |

Populační test soukromého Windows exportu přijal 10 000 různých kódů a 10 000 různých otisků (625 pro každou kombinaci) po odmítnutí 1 815 návrhů. Závěrečné úkony byly zastoupeny 3 442× pinzetou, 3 285× svítilnou a 3 273× fotoaparátem. Obě větve pozorování nastaly 4 990× a 5 010×. Šlo o kontrolu dat, nikoli odehrané průchody.

## Otevřená práce

Mezi zapsanými událostmi zbývá dopočítat fyzické přesuny, čekání a výjimečné trasy podle skutečných dveří. Ochrana proti souběžnému pobytu a kontrola půlnoci tyto trasy nenahrazují. Nouzové zámky a pozorovací podmínky některých služeb dokládají listiny, část předmětů využívá sdílený model. Na kartách osob jsou základní poznámky ke zdroji. Srovnání dvou lidí a úplná přehratelná rekonstrukce zbývají. Před vydáním je nutná také samostatná kontrola prostředí, práv, přístupnosti, dlouhého hraní a uživatelských testů. FPS se v této etapě neřešilo.

## Jak kontrolu opakovat

Použij čistou složku pro APPDATA, LOCALAPPDATA a volbu --data-dir za oddělovačem --. V editorovém projektu jsou scény field_exit_guard, field_nights, field_population a starší testy. Pro dlouhou sérii přidej --large. U odchodu použij --shift a při druhém spuštění --resume-save se stejnými testovacími daty. Testovací ovladače Windows se připojovaly jen ke kopiím vedle výsledného balíčku. Souborům v soukromém ZIPu odpovídá [manifest](../../CURRENT.json). Spuštění kontrol balíčku uvádí tools/latency/field_019/verify.py.
