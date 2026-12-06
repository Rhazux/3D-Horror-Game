---
title: Obtížnosti, pavilony a knihovna případů
date: 2026-12-06
tags: [hra, obsah, generator, v0-10]
aliases: [Knihovna případů, Rodiny případů, Pavilony]
---

# Obtížnosti, pavilony a knihovna případů

Data jsou v `src/scripts/cases/case_library.gd` (`LEVELS`, `FAMILIES`, `PLANS4`). Od verze generátoru **4** (v0.10) je každá obtížnost samostatný **pavilon** téže nemocnice – volí se jako mapa ve Phasmophobii. Starší kódy spisů (verze 3) se dál otevírají přesně tak, jak vznikly; viz [generátor a řešič](../systemy/generator-a-resic.md).

## Čtyři pavilony

| Obtížnost | Pavilon | Podezřelí | Místnosti | Slepé linie | Odhad délky (orientačně) |
|---|---|---:|---:|---:|---|
| Začátečník | Příjmový pavilon | 3 | 4 | 0 | 20–30 min |
| Vyšetřovatel | Provozní křídlo | 4 | 5 | 1 | 30–45 min |
| Specialista | Zásobovací trakt | 5 | 6 | 1 | 45–60 min |
| Expert | Hudební pavilon | 6 | 7 | 2 | 60–90 min |

Časy jsou odhad autora, ne změřené hraní (hráčský test zatím neproběhl – viz [skript slepého testu](../technika/slepy-test.md)).

## Dva půdorysy na pavilon (`PLANS4`)

| Pavilon | Půdorys A | Půdorys B | Poznávací znaky ve 3D |
|---|---|---|---|
| Příjmový | Výstavní chodba | Prosklená čekárna | skleněná přepážka nad recepčním pultem, výstava sépiových fotografií se štítkem |
| Provozní | Křižovatka ústředny | Spojovací chodba | telefonní ústředna s polem zdířek a šňůrami, kabelové lávky pod stropem |
| Zásobovací | Expediční okruh | Předávací síň | výdejní okno „VÝDEJ · PŘÍJEM ZÁSILEK“, žluté a modré trasy na podlaze, vozíky a regály |
| Hudební | Postranní lodě | Chodba za kůrem | kůr (dřevěné stupně), dva bloky lavic se středovou uličkou, sloup kůru |

Půdorys vybírá generátor z kódu (`plans4[(pokus + hash) % 2]`). Karta obtížnosti v menu ukazuje skutečný snímek z pavilonu, **typický** plánek (konkrétní spis se liší) a jednu větu o tom, co se tu dělá. Převzetí spisu pak ukazuje přesný plánek konkrétního případu.

Každý spoj v půdorysu musí vést mezi sousedními buňkami – jinak by se dveře nepostavily. Tohle generátor od v0.10 kontroluje (chyba se našla v půdorysu Postranní lodě, kde kaple sousedila s loděmi jen přes roh).

## Rodiny a varianty (16)

| Pavilon | Rodina | Varianty |
|---|---|---|
| Příjmový | Poslední políčko | Poslední políčko · Stín za stojanem · **Světlo na posledním snímku** (nová) |
| Provozní | Hlas po zavírací době | Hlas po zavírací době · Věta z druhé linky · **Hlášení pro prázdný pokoj** (nová) |
| Provozní | Nedělní vydání | Nedělní vydání · Vrácený exemplář |
| Zásobovací | Jméno pod sklem | Jméno pod sklem · Klíč od vitríny |
| Zásobovací | Dvě cesty vozíku | Dvě cesty vozíku · Vozík se zelenými koly · **Modrá pečeť** (nová) |
| Hudební | Prázdné místo ve sboru | Prázdné místo ve sboru · Píseň bez sólistky · **Bez místa v první řadě** (nová) |

Nové varianty mají `"since": 4` – v kódech verze 3 se nikdy neobjeví. Každá má vlastní třístupňovou nápovědu (otázka → oblast → konkrétní dvojice podkladů) a skrytý detail, který odmění pozornost (např. ořez fotografie, druhá kopie předávacího lístku).

> [!WARNING]
> Rozuzlení jednotlivých variant jsou v autorské poznámce [Příběhy a rozuzlení](pribehy-spoiler.md). Kdo chce hru hrát, ať ji nečte.

## Slepé stopy (`DECOYS`)

Zamlčená návštěva (dvě podoby), krev s nevinným původem, stará výhrůžka. Učí hráče, že kdo lže, nemusel vraždit, a že shoda vzorku dokazuje jen původ.

Related: [Generátor a řešič případů](../systemy/generator-a-resic.md), [Stavba mapy spisu](../systemy/stavba-mapy.md), [Závěrečný protokol](../systemy/zaverecny-protokol.md), [Přehled hry](prehled-hry.md)
