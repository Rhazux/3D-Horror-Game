---
title: Odložené spisy – wiki projektu
date: 2026-12-06
tags: [moc, index]
aliases: [Wiki, Rozcestník wiki]
---

# Odložené spisy – wiki projektu

Pracovní znalostní báze ke hře **Odložené spisy**: jak hra funguje, z čeho je postavená a proč je udělaná tak, jak je. Školní dokumentace podle zadání je v [docs/](../docs/01-koncepce.md) a v [README repozitáře](../README.md). Tahle wiki jde víc do hloubky a je psaná pro autora, který se ke kódu vrací.

> [!TIP]
> Otevři v Obsidianu celou složku repozitáře jako vault (*Open folder as vault*). Odkazy jsou obyčejné relativní markdownové odkazy, takže fungují i na GitHubu a ve VS Code.

## Hra

- [Návod pro hráče](hra/navod-pro-hrace.md): ovládání a první spis, bez rozuzlení.
- [Přehled hry](hra/prehled-hry.md): o čem hra je, žánr, cíl, co hráč dělá.
- [Průběh jednoho spisu](hra/prubeh-spisu.md): od výběru obtížnosti po podpis závěru.
- [Obtížnosti, pavilony a knihovna](hra/obtiznosti-a-knihovna.md): čtyři pavilony, osm půdorysů, 16 variant.
- [Příběhy a rozuzlení – SPOILER](hra/pribehy-spoiler.md): autorská poznámka, hráči nečíst.
- [Nové spisy – autorská řešení předávacích kódů (SPOILER)](hra/nove-spisy-reseni-spoiler.md): řešení N121-AAAAB-A, N121-AAAAJ-A, N141-AAAAB-A.

## Herní systémy

- [Nové spisy (kódy N)](systemy/nove-spisy.md): mapa × obtížnost, úvod po vstupu, krev a otisky, rozmístění, kontrola, kariéra (v0.11).
- [Generátor a řešič případů](systemy/generator-a-resic.md): jak vzniká spis a proč má vždy jediné řešení (staré kódy S).
- [Stavba mapy spisu](systemy/stavba-mapy.md): místnosti, dveře, okna, světla, nábytek a stopy.
- [Důkazy ve světě](systemy/dukazy.md): druhy stop a jak s nimi hráč pracuje.
- [Vyšetřovací deník a terminál](systemy/vysetrovaci-denik.md): záložky, razítka, poznámky, závěr.
- [Závěrečný protokol, odchod a vyhodnocení](systemy/zaverecny-protokol.md): koncept, venkovní dveře, 4 stavy, výsledek.
- [Spisová složka, menu a načítání](systemy/menu-a-spisova-slozka.md): obrazovky mimo nemocnici.
- [Ukládání, archiv a kódy spisů](systemy/ukladani-a-archiv.md): průběžné ukládání, Pokračovat, opakování.
- [Napětí a strašidelné situace](systemy/napeti.md): zvonek, návrat, klidný režim.

## Grafika a zvuk

- [3D modely z Blenderu](grafika-a-zvuk/modely-blender.md): skriptované modely, export, kontrola normál a prolínání.
- [Grafika rozhraní a písma](grafika-a-zvuk/grafika-rozhrani.md): papír, kůže, polaroidy, razítka, písma.
- [Osvětlení a materiály](grafika-a-zvuk/osvetleni-a-materialy.md): zářivky, baterka, GI, mlha, PBR.
- [Zvuky a hudba](grafika-a-zvuk/zvuky-a-hudba.md): procedurální syntéza, prostorový zvuk.

## Technika

- [Architektura kódu](technika/architektura.md): složky, autoloady, hlavní skripty.
- [Výkon a optimalizace](technika/vykon.md): co hra dělá pro plynulost a jak se měří.
- [Testy a kontroly](technika/testy.md): automatické průchody, snímky, audity modelů.
- [Testovací protokol v0.11](technika/testovaci-protokol-v0-11.md): regrese, 240 spisů, sabotáže, hraní 8 a 20 jmen, 16 kombinací, rozmístění, kariéra.
- [Testovací protokol v0.10](technika/testovaci-protokol.md): co přesně se ověřilo a na jakých kódech.
- [Skript slepého testu](technika/slepy-test.md): záznamový list na hodinu s kamarádem, který hru neviděl.
- [Export a synchronizace s PC](technika/export-a-synchronizace.md): build pro Windows, přenos na notebook.

## Vývoj

- [Deník vývoje](vyvoj/denik-vyvoje.md): co se kdy změnilo a proč.
- [Otevřené úkoly](vyvoj/otevrene-ukoly.md): co ještě chybí nebo čeká na ověření.
- [Předání v0.11](vyvoj/predani-v0-11.md): kde spustit, kódy, první vzorek, připnutí, první odměna, stav ověření.
- [Předání v0.10](vyvoj/predani-v0-10.md): kde spustit, první spis, co se opravilo, co zbývá, Steam demo.

Related: [README repozitáře](../README.md), [Ideový plán](../01-ideovy-plan/README.md)
