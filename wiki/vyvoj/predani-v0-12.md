---
title: Předání v0.12-beta
date: 2026-12-06
tags: [vyvoj, predani, v0-12]
aliases: [Handoff v0.12]
---

# Předání v0.12-beta

## Kde spustit

- **Windows**: `Odlozene-spisy-0.12-beta-Windows.zip` → rozbalit → `Odlozene-spisy.exe` (vedle `.pck`), postup v `SPUSTENI.txt`. Kopie je i na PC v `builds\windows\`. Tentokrát **na Windows skutečně spuštěno a změřeno** (RTX 4060 Laptop).
- **Testovací profil**: `Odlozene-spisy.exe -- --profil=test` zapisuje jen do `%APPDATA%\Odlozene-spisy\profily\test\`. Hlavní profil, `.bak`, archiv ani rozehraná hra se nezmění.
- **Projekt**: `src/project.godot` v Godotu 4.7.2.

## Co je nové: důkazy mění průběh

Spis už nejde vyřešit jen škrtáním jmen s alibi. Každý nový případ má **teorii, která vypadá uzavřeně, a podklad, který ji zboří**:

- **Otisk** na pouzdře klíče patří tomu, koho výdejka ukáže jako držitele. Laboratoř řekne jen *dotyk*. Vrácení klíče před oknem činu a nezávislý zápis (předávací sešit nebo kontrola tabule) teprve ukážou, kdo klíč měl v rozhodnou chvíli.
- **Dva záznamy** sdílí jednu poznatelnou událost (dvojí zabzučení ústředny a cvaknutí relé, je v přepisu). Správný posun hodin změní alibi; špatné znaménko výsledek u dveří vysvětlí. Podobné ale nespolehlivé bliknutí nic nedokáže. Teď ve 53 z 240 spisů (dřív 22).
- **Krev**: rozlišení *přítomnost* × *čin* (krev v dílně, kde viník běžně pracuje, sama nic nedokazuje).
- **Příběh**: 7 důvodů znovuotevření, 4 původní hypotézy, 8 vztahů; opakovaná mapa dá jiný případ.
- **Výsledek** po odevzdání hodnotí každou otázku zvlášť: co jsi tvrdil, co přílohy dokazují, co chybělo, celá pravda. Nenalezené podklady s místem a úryvkem až po odevzdání.
- **Pravidla v2**: nové kódy mají třetí číslici `2` (`N222-…`). Staré kódy `N…1-…` dávají bajtově stejný spis jako v 0.11 (262 kódů ověřeno).

Podrobně: [Důkazy a obrat](../systemy/dukazy-a-obrat.md), [chování 0.11 před změnou](chovani-v0-11.md).

## Tři doporučené kódy (bez prozrazení)

| Kód | Háček |
|---|---|
| **N222-AAAAB-A** (Provozní, 8 jmen) | Otisk, který tě nejdřív přesvědčí o jedné teorii. **Začni tímhle.** |
| **N322-AAABE-A** (Zásobovací, 8 jmen) | Dvě kamery, jedna událost a hodiny, kterým nejde věřit. |
| **N422-AAABD-A** (Hudební, 8 jmen) | Cizí krev ve zkušebně sedí na dva lidi. |

Zadat přes *Archiv spisů → Otevřít podle kódu*. Autorská řešení: [SPOILER](../hra/nove-spisy-reseni-spoiler.md).

## Co hráči umožní případ vyřešit

Úvodní desky (kdo, kdy naposledy spolehlivě viděn / nalezen, proč se spis otevírá, kde začít; **J** znovu) → stopy odebrat **E** → terminál: zpracovat a porovnat s kartami → deník: filtr *● Nové*, připnout podklad ke jménu s důvodem, časová osa (čas události × hodiny zdroje × čas nálezu) → protokol s přílohami → venkovní dveře → *Odevzdat*. Návod: [pro hráče](../hra/navod-pro-hrace.md).

## Skutečný stav ověření

- **Fyzicky prošlé pavilony**: všechny čtyři, každá z 16 kombinací mapa × obtížnost chůzí po podlaze až po archiv, plus 3 staré kódy. Odpovědi test skládal jen z nalezených podkladů. [Testovací protokol v0.12](../technika/testovaci-protokol-v0-12.md).
- **Windows**: skutečný export na RTX 4060 Laptop, odděleně od uživatelských dat, 0.11 i 0.12 na stejné trase (4 průchody + 8 běhů střídavě). Medián ~7 ms, p95 ~10 ms, p99 ~12 ms u obou verzí stejně – zdánlivý rozdíl 0,5 ms z první série byl pořadím měření, střídavě se nezopakoval; finální build ze ZIPu prošel kontrolním měřením (N222-AAAAB-A medián 6,1 ms, p99 11,5 ms); záseky ~50 ms jen po načtení, při prvním pohledu do místnosti a při prvním otevření velkých seznamů (stejné jako v 0.11).
- **Neověřeno**: RTX 5070 Ti (neběželo), slepý test s člověkem ([list](../technika/slepy-test.md) – automatické klikání v protokolu je automatická kontrola, ne slepý test).
- Steam: rozhodnutí je na tobě.

## Co zbývá

- Slepý test s člověkem na N222-AAAAB-A s čistým `--profil=slepy`.
- Zmenšit jednorázový zásek při prvním otevření 20jmenného deníku (stavět řádky postupně).
- Body z [otevřených úkolů](otevrene-ukoly.md).

Related: [Předání v0.11](predani-v0-11.md), [Deník vývoje](denik-vyvoje.md), [Testovací protokol v0.12](../technika/testovaci-protokol-v0-12.md)
