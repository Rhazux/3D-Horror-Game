---
title: Architektura kódu
date: 2026-12-06
tags: [technika, kod, godot]
aliases: [Struktura kódu]
---

# Architektura kódu

## 0.14.1-dev · vybavení a životnost scény

Původní nemocnici obsluhuje original_case_hospital.gd. Při obnově stavu se musí rozlišit chybějící hodnota od uloženého false. Prostředí se staví kolem průchodů, dveří a potřebných stop. [Period stations](../../src/scripts/cases/period_stations.gd) používá pro doplňky volné místo po zohlednění obsluhy. Vybavení bez bezpečné polohy lze vynechat. Identitu spisu ani stav důkazů nemění.

Statické části se sdružují po místnostech a úsecích haly, aby šly skrýt nezávisle. Pohyblivá křídla, předměty a fyzika zůstávají samostatné. Cache materiálů nemá přežívat mapu. Před odloženým otevřením úvodu se ověřuje životnost scény. [Testovací postup](prejimka-v0-14-1.md) zahrnuje i návrat během aktivního případu.

## Původní přehled

Projekt Godotu je v `src/` (Godot 4.7.2, GDScript, renderer Forward+).

```mermaid
flowchart TD
  MM[main_menu.gd] -->|Nový případ| CM[case_menu.gd]
  CM -->|kód spisu| GEN[case_generator.gd]
  GEN --> LIB[case_library.gd]
  CM -->|případ| CG[case_game.gd]
  CG --> CL[case_level.gd]
  CL --> HL[hospital_level.gd]
  CL --> DET[details.gd]
  CL --> SB[static_batcher.gd]
  CG --> CF[case_file.gd]
  CG --> J[case_journal.gd]
  CG --> P[player.gd]
  CG --> CE[case_evidence.gd]
```

## Autoloady

| Autoload | Úloha |
|---|---|
| `GameState` | nastavení (obraz, zvuk, přístupnost), přechody, zvuky 2D/3D, zprávy, cíl, přenos starých uložených her, tikání fyziky podle displeje |
| `PerfGovernor` | automatické rozlišení 3D (FSR 2) a vyhlazování |

## Složky skriptů

| Složka | Obsah |
|---|---|
| `scripts/cases/` | vše o spisech: knihovna, generátor, mapa, stopy, stav, deník, menu spisu, session |
| `scripts/level/` | stavebnice nemocnice: zdi, světla, materiály, modely (`props.gd`), detaily, slučování |
| `scripts/player/` | hráč: pohyb, baterka, interakce, kamera |
| `scripts/interact/` | dveře, předměty, telefon (společné s pevným příběhem) |
| `scripts/events/` | ambience, okluze zvuku, režisér lekaček (příběh) |
| `scripts/ui/` | hlavní menu, načítání, HUD, pauza, nastavení, kalibrace |
| `scripts/dev/` | měření výkonu (`benchmark.gd`) |
| `scripts/investigation/`, `scenes/game.tscn` | pevný příběh do v0.8 (z menu se nespouští) |

## Parametry příkazové řádky

| Parametr | Co dělá |
|---|---|
| `--case-code=S33-AAAAZ-A` | rovnou spustí daný spis |
| `--walk` | měření procházkou |
| `--benchmark` | měření ze stojících bodů |
| `--no-batch` | vypne slučování sítí (porovnání) |
| `--fixed-res` | vypne automatické rozlišení |

Related: [Stavba mapy spisu](../systemy/stavba-mapy.md), [Výkon a optimalizace](vykon.md)
