---
title: Spisová složka, menu a načítání
date: 2026-12-06
tags: [system, ui, menu]
aliases: [Hlavní menu, Načítací obrazovka, case_menu]
---

# Spisová složka, menu a načítání

## Hlavní menu (`scripts/ui/main_menu.gd`)

3D pozadí s nemocnicí, vlevo jen nápis **ODLOŽENÉ SPISY** (Anton), krátká červená linka a volby: Pokračovat, Nový případ, Archiv spisů, Nastavení, Jas, Autoři, Ukončit. Žádné doplňující texty po stranách, to bylo výslovné přání.

## Spisová složka (`scripts/cases/case_menu.gd`)

Manilová složka (návrh 1600 × 940):

- **Výběr obtížnosti**: karty obtížností v barvách, přehled faktů, přepínače přístupnosti, velké tlačítko PŘEVZÍT SPIS.
- **Převzetí spisu**: polaroid oběti, razítko DŮVĚRNÉ, hlášení strojopisem, nákres (`_MiniMap`) se známými místnostmi a přerušovanými obrysy neznámých, tlačítko VSTOUPIT DO NEMOCNICE.
- **Archiv spisů**: pokračování rozpracovaných a opakování podle kódu.

## Načítání (`scripts/ui/loading_screen.gd`)

Tmavé pozadí s teplou vinětou, uprostřed velký název spisu, pod ním tenký červený pruh s pulzující jiskrou a procenta. Tipy a stavové věty byly záměrně odstraněny.

Related: [Průběh jednoho spisu](../hra/prubeh-spisu.md), [Grafika rozhraní a písma](../grafika-a-zvuk/grafika-rozhrani.md)
