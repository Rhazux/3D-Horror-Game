---
title: Skript slepého testu s kamarádem
date: 2026-12-06
tags: [test, hrac, v0-11]
aliases: [Slepý test, Hráčský test, Blind test]
---

# Skript slepého testu (v0.11)

Automatické testy ověří, že spis jde dohrát a férově vyhodnotit. Neověří, jestli ho **člověk** pochopí. Na to je tenhle list – na 60 minut s jedním kamarádem, který hru neviděl. Zatím neproběhl; časy v kartách obtížností jsou odhad.

## Příprava (autor)

- Windows build 0.11-beta (rozbalený ZIP), titulky zapnuté, **čistý profil** (smazat `%APPDATA%\Odlozene-spisy\profile.json`, ať tester začíná bez vylepšení).
- Kód: **N121-AAAAB-A** (Vyšetřovatel, Příjmový pavilon, 8 jmen) – zadat přes *Archiv → Otevřít podle kódu*. Druhý případ, pokud zbude čas: **N121-AAAAJ-A** (stejná mapa i obtížnost, jiný mechanismus).
- Stopky, papír, tahle tabulka vytištěná. Nahrávání obrazovky jen se souhlasem.

## Co říct testerovi (doslova)

> „Je to detektivka. Nebudu ti nic vysvětlovat ani radit. Mluv nahlas, co si myslíš a co hledáš. Když se zasekneš na pět minut, řekni to.“

## Záznamový list

| # | Sleduj (nezasahovat) | Čas (mm:ss) | Poznámka |
|---|---|---|---|
| 1 | Přečetl úvodní desky? Řekl vlastními slovy, na co se spis ptá? | | |
| 2 | Kdy poprvé sám otevřel deník (J)? | | |
| 3 | Našel soupis na vrátnici? Pochopil, že seskupení odemyká? | | |
| 4 | První sejmutý otisk / odebraný vzorek – pochopil, že je „nezpracovaný“? | | |
| 5 | Našel terminál a porovnal stopu s kartou? Co si myslel, že shoda znamená? | | |
| 6 | Připnul podklad ke jménu? Napsal důvod? | | |
| 7 | Vyškrtl někoho a pak ho vrátil? | | |
| 8 | Použil přehrávač, posun, zápis času na osu? | | |
| 9 | Našel venkovní dveře a odevzdal? Co zvolil a proč? | | |
| 10 | Přečetl výsledek a kariéru? Pochopil, za co dostal body? | | |

Zapiš každé místo, kde váhal déle než 3 minuty, a každé použití nápovědy (stupeň 1/2/3).

## Otázky po hře

1. Co se podle tebe stalo – vlastními slovy, než se podíváš na výsledek?
2. Co znamenala shoda otisku / krve? (Správně: kontakt nebo původ, ne vina ani čas.)
3. Které hodnocení tě překvapilo? Přišlo ti férové?
4. Kde jsi nevěděl, co dál?
5. Co bys změnil jako první?

## Vyhodnocení

Výsledky zapiš do [otevřených úkolů](../vyvoj/otevrene-ukoly.md): skutečný čas průchodu vs. odhad 30–45 min, místa váhání, nepochopené stavy výsledku.

Related: [Testovací protokol v0.11](testovaci-protokol-v0-11.md), [Návod pro hráče](../hra/navod-pro-hrace.md)
