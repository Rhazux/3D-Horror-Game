---
title: Vyšetřovací deník a terminál
date: 2026-12-06
tags: [system, ui, denik]
aliases: [Deník, Journal, case_journal]
---

# Vyšetřovací deník a terminál

Soubor `src/scripts/cases/case_journal.gd`. Otevírá se klávesou **J** (nebo automaticky po použití stopy). Navrhuje se v pevném rozměru 1720 × 1000 bodů a celý kořen se škáluje na rozlišení okna.

## Vzhled

Rozevřená kožená kniha (NinePatch kůže), dvě stránky (čistá a linkovaná), hřbet s gradientem a barevné záložky vpravo. Grafiku kreslí `generate_ui.py`, viz [grafika rozhraní](../grafika-a-zvuk/grafika-rozhrani.md).

## Záložky

| Záložka | Obsah |
|---|---|
| Spis | polaroid oběti, hlášení strojopisem, otevřená otázka rukou, nápověda ve 3 stupních, odložení spisu |
| Podezřelí | mřížka polaroidů s páskou, razítka PODEZŘELÝ / VYLOUČEN, karta osoby, kde je kdo zmíněn |
| Důkazy | karty s ikonou druhu, filtr podle místností, razítko NOVÉ, list k obrácení, přehrání pásky, vlastní poznámka |
| Časová osa | intervaly a výpovědi v čase, poznámky |
| Souvislosti | dva podklady vedle sebe: podporuje / odporuje / nejasné |
| Výslech | otázky přes služební linku, předložení podkladu |

## CRT terminál

Stejný soubor kreslí zelený terminál (`_draw_crt`): porovnání vzorků s kartotékou (zvuky `keypad_ok` / `keypad_err`), koncept závěrečného protokolu (výběr kdo / kde / kdy / proč, zaškrtnutí podkladů `[X]`, stav „vyplněno N ze 4“). Od v0.10 se tu nic nepodepisuje ani nevyhodnocuje – protokol se odevzdává u venkovních dveří, viz [Závěrečný protokol](zaverecny-protokol.md).

## Technické poznámky

- Polaroid je `Control` „rám“ s kartou, páskou a razítkem uvnitř. Kdyby páska byla přímo v `PanelContainer`, kontejner by ji roztáhl přes celou fotku (tak vznikla dřívější vybledlá jména).
- Textury stránek mají `EXPAND_IGNORE_SIZE`, jinak by minimální velikost textury roztáhla stránku.
- API, na které spoléhá `case_game.gd` a testy: `setup`, `open_desk(mode, focus)`, `close_desk`, `_tab`, `_redraw`, signály `closed`, `shelve_requested`, `finished_requested`.

Related: [Důkazy ve světě](dukazy.md), [Grafika rozhraní a písma](../grafika-a-zvuk/grafika-rozhrani.md)
