---
title: Nové spisy – autorská řešení předávacích kódů (SPOILER)
date: 2026-12-06
tags: [hra, spoiler, autor, v0-11]
aliases: [Řešení N kódů, Autorské řešení]
---

# Nové spisy – autorská řešení (SPOILER)

## 0.12 – doporučené kódy (pravidla v2)

### N222-AAAAB-A – otisk, který změní teorii (Provozní pavilon, Spojovací chodba, Vyšetřovatel, 8 jmen)

- Převzato: čas 22.32–22.42, místo činu Zasedací sál. Ptá se: **kdo** a **čím**.
- Řešení: **Zdeňka Nedvědová**, **telefonní sluchátko**.
- Teorie: dva lidé bez alibi (Wagnerová, Nedvědová). Výdejka ukazuje, že si klíč vzala **Taťána Wagnerová** ve 20.21 a kolonka „vráceno“ je prázdná. Otisk O-01 na pouzdře klíče se shoduje s její kartou. Navíc se s obětí ten týden pohádala.
- Obrat: list o vrácení (Provozní archiv, za opisem) ukazuje, že klíč vrátila ve 21.20. Sešit vrátnice (laboratoř, za kartou) ukazuje, že ve 22.25 si klíč z tabule vzala **Zdeňka Nedvědová**. Otisk je z odpolední práce.
- Minimum: ohledání (zamčené dveře, zámek celý), protokol o předmětu, sešit vrátnice. Jiná platná cesta: vrácení + sešit.

### N322-AAABE-A – poctivá oprava času (Zásobovací pavilon, Předávací síň, Vyšetřovatel, 8 jmen)

- Převzato: čas 22.04–22.14, místo činu Předávací síň. Ptá se: **kdo**, **čím** a **jak jdou hodiny kamery proti recepci**.
- Řešení: **Petr Vacek**, **hasák z dílny**, kamera jde o **4 min 52 s napřed**.
- Teorie: na nesrovnaném záznamu recepce sedí v okamžiku útoku (kamera 22.14.06) u pultu Vacek, takže vypadá, že má alibi. Šuškalo se o Libuši Peškové.
- Obrat: dvojí zabzučení ústředny je na kameře ve 21.54.32 a na recepci ve 21.49.40. Provozní kniha rozvodny dokládá, že taková událost byla jediná. Útok je tedy na recepci ve 22.09.14, kdy u pultu seděla Pešková. Jednotlivé výpadky (22.31.34 a 22.20.14) jsou dva různé, srovnání podle nich je chyba.

### N422-AAABD-A – krev v jiném pavilonu (Hudební pavilon, Chodba za kůrem, Vyšetřovatel, 8 jmen)

- Převzato: čas 21.34–21.44, místo činu Zkušebna. Ptá se: **kdo** a **čím**.
- Řešení: **Jiří Šťastný**, **kovový stojan na infuze**.
- Cizí kapky krve ve zkušebně (pod stolem u zdi) mají čitelné znaky A · 17. Ty sedí na Šťastného i na **Simonu Kalinovou**, která měla s obětí vztah. Kalinová má alibi: samostatný list podpisového archu inventury v Notovém archivu. Krev se s činem spojuje přes ohledání (útočník se pořezal).

## 0.11 – předávací kódy (pravidla v1, beze změny)

> [!WARNING]
> Hráči nečíst. Návod bez rozuzlení je v [návodu pro hráče](navod-pro-hrace.md).

Řešení vypsal přímo generátor (`minimal_support()` v `case_file.gd` = nejmenší sada podkladů, která sama dokládá všechny otázky protokolu). Kódy se generují deterministicky, takže to platí v každém profilu.

## N121-AAAAB-A – Vyšetřovatel, Příjmový pavilon (Prosklená čekárna), 8 jmen, otisk

- Převzato: čas činu 21.32–21.42, místo činu Vyšetřovna. Ptá se: **kdo** a **čím**.
- Řešení: **Matěj Beneš**, **telefonní sluchátko**.
- Past: otisk O-01 na pouzdře klíče se shoduje s kartou **Olgy Sýkorové**. Podle výdejky a listu o vrácení měla klíč jen do 20.23 a v rozhodné době ležela na ošetřovně (alibi). Otisk dokazuje kontakt, ne čas.
- Minimum k doložení: Protokol o zajištění předmětu, Jízdní výkaz sanitky, Kniha obchůzek, Výpis hovorů ústředny, Záznam ošetřovny, Záznam ošetřovny – noční služba.

## N121-AAAAJ-A – Vyšetřovatel, Příjmový pavilon (Výstavní chodba), 8 jmen, synchronizace

- Převzato: čas 21.32–21.42, místo Vyšetřovna. Ptá se: **kdo** a **čím**.
- Řešení: **Karel Kalina**, **kovový stojan na infuze**.
- Jádro: hodiny kamery ve vyšetřovně a kamery u recepce se rozcházejí o 4 min 22 s. Srovnají se podle **dvojitého výpadku světla**, který je podle provozní knihy rozvodny v celé noci jediný. Po srovnání seděla v okamžiku útoku u pultu **Alena Lásková** – bez srovnání to vypadá obráceně.
- Minimum: Protokol o zajištění předmětu, Podpisový arch inventury, Jízdní výkaz sanitky, Záznam kamery – Vyšetřovna, Záznam kamery u pultu recepce, Provozní kniha rozvodny.

## N141-AAAAB-A – Expert, Příjmový pavilon (Výstavní chodba), 20 jmen, krev

- Nic není převzaté: **kdo, čím, kde, kdy**.
- Řešení: **Simona Hrubá**, **telefonní sluchátko**, **Čekárna**, **21.32–21.42**.
- Jádro: v čekárně je kromě krve oběti (K-01) i **cizí krev** (K-02 u radiátoru). Ohledání říká, že se útočník pořezal. Čitelné znaky K-02 odpovídají dvěma lidem – **Simoně Hrubé** a **Tomáši Láskovi**. Láska má v rozhodné době alibi (samostatný list prezenční listiny porady).
- Minimum: Lékařská zpráva a ohledání, Protokol o zajištění předmětu, Výpis posledního hovoru oběti, Krevní stopa na podlaze, Kapky krve u dveří, obě složky laboratorních karet, Prezenční listina porady – samostatný list.

Related: [Návod pro hráče](navod-pro-hrace.md), [Nové spisy – systém](../systemy/nove-spisy.md), [Předání v0.11](../vyvoj/predani-v0-11.md)
