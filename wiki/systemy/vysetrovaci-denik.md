---
title: Vyšetřovací deník a terminál
date: 2026-12-16
tags: [system, ui, denik]
aliases: [Deník, Journal, case_journal]
---

# Vyšetřovací deník a terminál

## 0.19-dev Field 04 · 16. 12. 2026

Z přehrávače AP-2 cituj označenou repliku nebo zvuk. V deníku odděl doslovný úsek od svého výkladu. Z citace otevři původní zdroj, zkontroluj čas na příslušných hodinách a vyber další doklad do protokolu. X zavírá přehrávač. J otevírá přenosný počítač. [[navod-pro-hrace]] · [[overeni-field04]]

<!-- history -->

## Historie · před Field 04

## 0.19-dev Field 02 · 16. 12. 2026

U důkazu si poznamenej vlastní vysvětlení, připni je a porovnej dva podklady. Klávesa J zavře terminál, Backspace vrací z laboratoře do knihy. Obchod přes K ve služebně využívá tutéž paletu, textury a typografii.

[[vyvoj/stav-0-19|Stav vydání a otevřené kontroly]]

<!-- current-field-02 -->
<!-- history -->

## Historie do 15. 12. 2026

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

## Nové spisy: práce s dvaceti jmény (0.11–0.12)

- **Nepřečtené podklady**: počítadlo na záložce Důkazy a filtr **„● Nové“**. Podklad se označí jako přečtený až po otevření karty (klik, nebo zobrazení hned po sebrání). Přepnutí záložky nic neoznačí. Bez vybrané karty ukáže pravá strana seznam novinek s místem nálezu.
- **Podezřelí**: filtr (všichni / otevření / prověřuji / vyřazení) a seskupení podle oddělení, které odemkne soupis, nebo podle směny, kterou odemkne rozpis. Dále porovnání dvou osob, vrácení všech vyškrtnutých a zachovaná poloha seznamu.
- **Připnutí**: u osoby je seznam připnutých podkladů s vlastním důvodem. U každého je **Otevřít originál**, odkud se tlačítkem **◀ Zpět k osobě** hráč vrátí ke stejné osobě, filtru a poloze v seznamu. Připnutí je hráčovo spojení a hra ho neověřuje ani z něj nic nevyvozuje.
- **Stopa (krev, otisk)**: tři stavy: 1) nalezeno, 2) zpracováno (čitelné znaky), 3) porovnáno s N kartami. U každého porovnání je výsledek (shoda / rozpor / málo údajů), tlačítko **Karta** (originál karty vedle stopy) a vlastní poznámka. Dál je vidět místo nálezu a minuta vyšetřování, kdy byla stopa nalezena.
- **Časová osa** rozlišuje tři časy: kdy se to stalo podle zdroje, jakými hodinami to zdroj měřil (u záznamů „podle hodin kamery – nesrovnané“) a kdy hráč podklad našel. Vlastní hypotézy jdou přidat i smazat.
- Ověřeno v reálném rozložení s obsahem (`tests/nc_ui_layout.tscn`, expertní spis, 20 jmen, rozpracované vyšetřování) při 1600 × 900 i 1280 × 720 s větším písmem. Tlačítka laboratoře, připnutí, návratu z originálu, poslední přílohy protokolu a odevzdání leží na obrazovce.

## CRT terminál

Stejný soubor kreslí zelený terminál (`_draw_crt`): porovnání vzorků s kartotékou (zvuky `keypad_ok` / `keypad_err`), koncept závěrečného protokolu (výběr kdo / kde / kdy / proč, zaškrtnutí podkladů `[X]`, stav „vyplněno N ze 4“). Od v0.10 se tu nic nepodepisuje ani nevyhodnocuje – protokol se odevzdává u venkovních dveří, viz [Závěrečný protokol](zaverecny-protokol.md).

## Technické poznámky

- Polaroid je `Control` „rám“ s kartou, páskou a razítkem uvnitř. Kdyby páska byla přímo v `PanelContainer`, kontejner by ji roztáhl přes celou fotku (tak vznikla dřívější vybledlá jména).
- Textury stránek mají `EXPAND_IGNORE_SIZE`, jinak by minimální velikost textury roztáhla stránku.
- API, na které spoléhá `case_game.gd` a testy: `setup`, `open_desk(mode, focus)`, `close_desk`, `_tab`, `_redraw`, signály `closed`, `shelve_requested`, `finished_requested`.

Related: [Důkazy ve světě](dukazy.md), [Grafika rozhraní a písma](../grafika-a-zvuk/grafika-rozhrani.md)
