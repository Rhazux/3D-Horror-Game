---
title: Obtížnosti a obsah knihovny
date: 2026-12-06
tags: [hra, obsah, generator]
aliases: [Knihovna případů, Rodiny případů]
---

# Obtížnosti a obsah knihovny

Data jsou v `src/scripts/cases/case_library.gd`.

## Obtížnosti (`LEVELS`)

| Obtížnost | Podezřelí | Místnosti s vyšetřováním | Zavádějící linie |
|---|---:|---:|---:|
| Začátečník | 3 | 4 | 0 |
| Vyšetřovatel | 4 | 5 | 1 |
| Specialista | 5 | 6 | 1 |
| Expert | 6 | 7 | 2 |

## Šest dramatických rodin (`FAMILIES`), každá ve dvou variantách

| Rodina | Varianta 1 | Varianta 2 | Otázka pro hráče |
|---|---|---|---|
| Poslední políčko | Poslední políčko | Stín za stojanem | Kdo jde vyloučit ze špatného snímku? |
| Hlas po zavírací době | Hlas po zavírací době | Věta z druhé linky | Mluvil člověk, nebo nahrávka? |
| Jméno pod sklem | Jméno pod sklem | Klíč od vitríny | Kdo jednal za koho? |
| Prázdné místo ve sboru | Prázdné místo ve sboru | Píseň bez sólistky | Co svědek ze svého místa opravdu viděl? |
| Dvě cesty vozíku | Dvě cesty vozíku | Vozík se zelenými koly | Cestoval člověk, nebo předmět s jeho jménem? |
| Nedělní vydání | Nedělní vydání | Vrácený exemplář | Kdo mohl znát jedinou větu z vydání? |

Každá varianta má vlastní oběť, rozhodný rozpor, vztah pachatele k oběti a lidský následek. Pachatel, místo, interval, spor i obsazení se losují.

## Slepé stopy (`DECOYS`)

- zamlčená návštěva kvůli nepředanému dokumentu,
- zamlčená návštěva kvůli ochraně blízkého člověka,
- krev s nevinným původem,
- stará výhrůžka.

Učí hráče, že kdo lže, nemusel vraždit. Generátor hlídá, aby se podoby zamlčené návštěvy střídaly.

## Dispozice budovy (`PLANS`)

Osový trakt, Dvě křídla, Uzavřený okruh, Centrální hala. Podrobně ve [stavbě mapy](../systemy/stavba-mapy.md).

Related: [Generátor a řešič případů](../systemy/generator-a-resic.md), [Přehled hry](prehled-hry.md)
