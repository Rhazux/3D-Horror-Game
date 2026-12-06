---
title: Výchozí chování 0.11 – rozbor tří předávacích kódů
date: 2026-12-06
tags: [vyvoj, analyza, v0-11, v0-12]
aliases: [Rozbor 0.11, Původní chování kódů]
---

# Výchozí chování 0.11 (záznam před úpravami 0.12)

Výchozí sestava pro srovnání je přiložený `Odlozene-spisy-0.11-beta-Windows.zip`, 85 490 949 bajtů. Jeho SHA-256 je `77a646bf90ae47c515cc061b4cbc493694d0edc5d37dcf9452afe3820737f910`. Shoduje se s ověřením na notebooku: ZIP jsem tam složil z částí, spočítal hash a rozbalil do `_bench\v011`.

Kódy vydané v 0.11 (pravidla v1) se v 0.12 otevírají beze změny. Pravidla v1 jsou zmrazená v `nc_gen_v1.gd` a `nc_data_v1.gd`. Test `tests/nc_v1_codes_test.gd` porovnává SHA-256 celého spisu u 262 kódů v1 (3 předávací, 16 z menu a 240 z dávky) a všech 262 je beze změny. Nová pravidla mají verzi 2, kódy `N??2-…`.

## Krok za krokem očima hráče

Rozbor dělá `tests/nc_analysis.gd`. Řešič dostane jen veřejné skutečnosti, pravdu nezná. U každého kroku je uvedeno, kolik jmen zbývá.

### N121-AAAAB-A – otisk (Prosklená čekárna, 8 jmen)

| Krok | Zbývá |
|---|---|
| před odběrem otisku (alibi, výpovědi, soupis) | 2 – Matěj Beneš, Olga Sýkorová |
| + otisk zpracovaný a porovnaný s kartami | 2 – beze změny |
| + výdejka klíčů | 2 – beze změny |
| + list o vrácení | 2 – beze změny |
| + záznam ošetřovny (alibi Sýkorové) | 1 – Matěj Beneš |

**Zápletku uzavřel obyčejný alibi list `alibi_otisk` („Záznam ošetřovny – noční služba“).** Otisk, výdejka ani vrácení v 0.11 nenesly žádnou skutečnost, se kterou by řešič počítal: byly to jen kulisy. Bez kterého podkladu přestane být osoba jediná: úvodní spis a pět alibi listů. Pátrání po otisku tedy nemělo co říct. Generátor takhle stavěl **každý** případ s otiskem (otisk vždy patřil alternativě a ta vždy dostala alibi), takže hlavní zápletku pravidelně znehodnotil sám.

### N121-AAAAJ-A – dva záznamy (Výstavní chodba, 8 jmen)

| Krok | Zbývá |
|---|---|
| bez záznamů | 2 – Karel Kalina, Alena Lásková |
| + kamera místa | 2 |
| + kamera recepce (nesrovnané hodiny) | 2 |
| + provozní kniha (jediný dvojitý výpadek) | 1 – Karel Kalina |

Tady obrat fungoval. Nesrovnaná recepce ukazuje u pultu v okamžiku útoku Kalinu, takže má zdánlivé alibi a podezřelá je Lásková. Po srovnání podle dvojitého výpadku seděla u pultu Lásková. Slabiny: ze záznamu nebylo poznat, že jde o tutéž událost (jen „obraz potemní“, bez zvuku). Nebylo doložené, které hodiny jdou správně. Hráč nemusel posun nikde uvést, takže hra nemohla poznat, jestli ho spočítal obráceně.

### N141-AAAAB-A – krev (Výstavní chodba, 20 jmen)

| Krok | Zbývá |
|---|---|
| bez krve | 11 |
| + krev a karty | 2 – Simona Hrubá, Tomáš Láska |
| + alibi Lásky | 1 – Simona Hrubá |

Krev okruh opravdu zúží. Vyhodnocení ale nerozlišovalo, jestli hráč doložil jen přítomnost, nebo spojení s činem.

## Synchronizace v dávce 0.11 (240 spisů, pravidla v1)

| Měřená hodnota | Počet |
|---|---|
| spisy se dvěma relevantními nahrávkami | 22 |
| z nich jde rozumně synchronizovat (jediná společná událost je v podkladech) | 22 |
| z nich synchronizace změní závěr (bez ní zbývají dva, s ní jeden) | 22 |

Dvojice tedy nebyly dějově nepodstatné, problém byla četnost. Mechanismus se losoval jen u obtížností Vyšetřovatel a Specialista. Začátečník a Expert ho nedostali nikdy, a na téže mapě se nic nestřídalo. Oprava v 0.12: synchronizace i otisk jsou na všech obtížnostech a mechanismus se střídá s posledními dvěma spisy na mapě. V dávce 0.12 vyšlo 58 ze 240.

Related: [Nové spisy – pravidla v2](../systemy/nove-spisy.md), [Důkazy, které mění vyšetřování](../systemy/dukazy-a-obrat.md), [Testovací protokol v0.12](../technika/testovaci-protokol-v0-12.md)
