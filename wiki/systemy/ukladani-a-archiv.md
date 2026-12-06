---
title: Ukládání, archiv a kódy spisů
date: 2026-12-06
tags: [system, ukladani]
aliases: [Save, Archiv]
---

# Ukládání, archiv a kódy spisů

| Soubor (`user://`) | Obsah | Kdo zapisuje |
|---|---|---|
| `case_save.json` | rozehraný spis: nalezené stopy, přečtené, analýzy, výslechy, souvislosti, poznámky, razítka, nápovědy, pokusy, otevřené dveře, poloha a natočení hráče, herní čas | `case_file.gd` (schéma 1), automaticky každých 20 s |
| `case_archive.json` | odložené a uzavřené spisy: kód, obtížnost, stav, datum, počet nalezených podkladů, poznámky | `case_session.gd → archive_put` |
| `case_history.json` | podpisy posledních spisů pro hlídání podobnosti | `case_generator.gd` |
| `settings.cfg` | nastavení obrazu, zvuku, přístupnosti | `game_state.gd` |

## Složka uživatelských dat

Od verze 0.9 má projekt vlastní složku `%APPDATA%\Odlozene-spisy\` (`use_custom_user_dir`). `GameState._migrate_user_data()` při prvním spuštění zkopíruje soubory ze staré složky `Godot/app_userdata/Explore Abandoned Hospital`, pokud v nové ještě nejsou.

## Pokračovat

Menu ukáže **Pokračovat**, když existuje `case_save.json`. Obnova vrátí inventář, odebere sebrané předměty, odemkne otevřené dveře a postaví hráče na uložené místo (nebo nejbližší volné, viz `_near_free`).

Related: [Generátor a řešič případů](generator-a-resic.md), [Architektura kódu](../technika/architektura.md)
