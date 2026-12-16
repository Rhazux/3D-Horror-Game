---
title: Závěrečný protokol, odchod a vyhodnocení
date: 2026-12-16
tags: [system, protokol, vyhodnoceni, v0-10]
aliases: [Protokol, Odchod z nemocnice, Vyhodnocení]
---

# Závěrečný protokol, odchod a vyhodnocení

## 0.19-dev Field 04 · 16. 12. 2026

V N8 se otázka ke kazetě odvozuje od spisu. Protokol vyžaduje konkrétní citované pasáže a nezávislé podklady. Prohlídka jiného kufříku nemůže nahradit ověření platnosti listu. Kontrola výsledku pracuje s názvem otázky ze skutečného spisu. [[overeni-field04]]

<!-- history -->

## Historie · před Field 04

Jak hra od v0.10 končí. Kód: `case_file.gd` (koncept a `grade()`), `case_exit_dialog.gd` (rozhodnutí u dveří), `case_result.gd` (výsledek), `case_game.gd` (`request_exit`, `_submit`), `case_session.gd` (archiv).

## Co bylo špatně (audit v0.9.1)

| Situace | v0.9.1 | v0.10 |
|---|---|---|
| Podpis na terminálu se správným závěrem | hned ukázal celý příběh (rozuzlení uvnitř nemocnice) | terminál jen ukládá **koncept**, nic nevyhodnocuje |
| Odchod s prázdným protokolem | jen „Odložit spis a odejít“ | dialog: Zůstat / Upravit / Odložit / Odevzdat |
| Odchod s částečným protokolem | jen odložení – hráč se nedozvěděl nic | odevzdání vyhodnotí každou otázku zvlášť |
| Hodnocení | vše, nebo nic („podložený“ / „odporuje podkladu“) | 4 stavy na každou ze 4 otázek |
| Archiv | stejný kód přepsal starší záznam | každý pokus je samostatný záznam s výsledkem |

## Koncept na terminálu

Záložka *Závěrečný protokol* na laboratorním terminálu: kdo, kde, kdy, o jaký spor šlo a přílohy (podklady ze spisu). Každá změna se ukládá do `draft` v uložené pozici, takže přežije uložení, načtení i odložení spisu. Nic se nevyhodnocuje a nic se neprozrazuje.

## Venkovní dveře vestibulu

Klávesa E na venkovních dveřích otevře rozhodnutí: název spisu, „Vyplněny N ze 4 odpovědí“, počet příloh a nalezených stop a varování, že odevzdání prozradí rozuzlení.

- **Zůstat** – výchozí výběr, stejné jako Esc. Ovládání se vrátí.
- **Upravit protokol** – otevře koncept přímo u dveří.
- **Odložit na později** – uloží a zapíše rozpracovaný pokus do archivu.
- **Odevzdat a odejít** – vyžaduje druhé potvrzení („Zpět“ je předvybrané).

Ochrany: 0,25 s po otevření dialog nereaguje (opakované E ani dvojklik nic nevyberou), E a J v dialogu nic nedělají, druhé odevzdání téhož spisu se ignoruje.

## Čtyři stavy každé otázky

| Stav | Kdy |
|---|---|
| **Správně doloženo** | odpověď je pravdivá a řešič ji z *přiložených* podkladů odvodí jednoznačně; u osoby navíc aspoň dva nezávislé prameny |
| **Správně, chybí opora** | odpověď sedí, ale přílohy ji samy neprokazují – výsledek vyjmenuje, co chybělo (nalezeno a nepřiloženo / nenalezeno, s místností) |
| **Chybný závěr** | odpověď je nepravdivá – výsledek jmenuje konkrétní podklad, který jí odporuje (např. alibi), a zda ho hráč měl |
| **Bez odpovědi** | otázka zůstala prázdná |

Pravidla, která drží férovost:

- **Krev dokazuje původ, ne vinu.** Osoba opřená jen o shodu vzorku dostane „chybí opora“.
- **Alternativní platné kombinace** se uznávají – rozhoduje řešič nad přiloženou sadou, ne pevný seznam „správných“ příloh.
- **Přesnost intervalu**: interval je jedna z nabízených možností; jiný interval je chybný závěr s odkazem na podklad.
- Rozhodující podklady pro každou otázku se počítají tak, že se z celé sady stop jeden po druhém odeberou; ty, bez kterých odpověď přestane být jednoznačná, se ukážou s místností a úryvkem.

## Výsledek a rekonstrukce

Po odevzdání se výsledek nejdřív zapíše do archivu a **teprve potom** se smaže rozehraná pozice. Když zápis selže, pozice zůstane ve stavu před odevzdáním a hráč dostane zprávu. Obrazovka výsledku (označená jako rozuzlení) ukazuje čtyři otázky, rozbalitelné rozhodující podklady, *Rekonstrukci* (co se léta tvrdilo, co se skutečně stalo, proč stará verze působila věrohodně, lidský následek) a tlačítka **Nový případ** a **Hlavní menu**. Stejná obrazovka se otevře z archivu tlačítkem *Zobrazit výsledek*.

Related: [Vyšetřovací deník a terminál](vysetrovaci-denik.md), [Ukládání a archiv](ukladani-a-archiv.md), [Generátor a řešič](generator-a-resic.md), [Testovací protokol](../technika/testovaci-protokol.md)
