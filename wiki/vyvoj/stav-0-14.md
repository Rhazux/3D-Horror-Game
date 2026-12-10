---
title: Stav práce 0.14.0-dev (Opus)
date: 2026-12-09
tags: [vyvoj, stav, v0-14]
aliases: [Průběžný stav 0.14, Status Opus]
---

# Stav práce 0.14.0-dev

> [!NOTE]
> 10. 12. 2026 předáno Astře: [Předání pro Astru](PREDANI-PRO-ASTRU.md).

Navazuje na [předání od Astry](PREDANI-PRO-OPUS.md) (větev `handoff/opus-terminal-2026-12-09`, checkpoint `1b8d597`, herní revize `5e2090d`). Pracovní větev `development/opus-2026-12-09`. Zadání: `ZACNI-ZDE.md` ze ZIPu *Odlozene-spisy-Opus-kompletni-zadani*.

Stav: **hotovo** = implementováno a ověřeno uvedenou metodou · **rozpracováno** · **neověřeno**.

| Oblast | Stav | Doklad |
|---|---|---|
| Převzetí, pracovní větev | hotovo | checkpoint `1b8d597` beze změny historie |
| Registr 20 osob, verze `generator_version 3` / `catalog_version 1` | hotovo | `tests/nc_v3_registry_test.gd` PASS (160 spisů) |
| Oběti a úřední osoby v odděleném registru | hotovo | tentýž test (kolize jmen) |
| Aktivní 6/8/12/20, neaktivní mimo děj | hotovo | tentýž test + `validate` každého spisu |
| Charakteristiky A–F, spojovací záznamy, obyčejný výskyt | hotovo | test + průchody |
| People: involved / not involved, filtr profilu, Why? | hotovo | snímky všech obtížností (`tests/v3_ui_shots`) |
| 16 premis, 7 struktur, historie New Case | hotovo | test (16 premis, 7 struktur, 20 pachatelů) |
| Staré kódy v1 a v2 | hotovo | `nc_v1_codes_test` 262/262, `english_case_test`, `regression_test` PASS |
| Esc: Resume / Settings / Save & Return to Office / Credits / Quit | hotovo | Windows, reálná myš: Save & Return, Quit |
| Výjezdový rozkaz: 4 barevné karty, detail, souhrn, jediný Depart | hotovo | Windows snímky všech obtížností; `tests/office_board_shots` PASS (1600×900, 1280×720 velké písmo) |
| Continue Case na tabuli i po restartu | hotovo | Windows, reálný vstup: N413-YHNNV-A pokračuje po ukončení hry; `tests/continue_test.gd` PASS |
| Kliknutí v J | hotovo | Windows sonda: příčina mimo hru (cizí okno), první kliknutí funguje |
| Jedna temná atmosféra bez režimů | hotovo | `tests/dread_test` PASS na 4 mapách; snímky |
| Služebna jediný rozcestník, žádná cesta do `main_menu.tscn` | hotovo | `grep` + průchod do archivu |
| Výpovědi z J (Statements) s doplňujícími otázkami | hotovo | snímek, kód |
| Legacy Case označení | hotovo | úvodní desky, Case Overview |
| Průchod hrou ze spisu po archiv | rozpracováno | nemocnice N113-AAA8T-A 3/3, kaple N413-AED43-A doloženo, třídírna, kino viz [protokol](../technika/testovaci-protokol-v0-14.md) |
| Prostorový audit dveří, zárubní, oken | hotovo v kódu (Linux) | `tests/door_audit` 104 → 14 vysvětlených nálezů, `tests/door_shots`; Windows neověřeno, viz [předání Astře](PREDANI-PRO-ASTRU.md) |
| Zvukový audit | rozpracováno | prostorové události s okluzí a dozvukem, video z Windows s herním zvukem; poslech člověkem neproveden |
| Windows export a měření | rozpracováno | benchmark 4 map, A/B cena efektů (`wiki/technika/mereni-0-14`); build bez oprav dveří |
| Průchod `v3_acceptance.gd` po změně dveří | neověřeno | test padá na odstraněném `game.circuit` (oprava testu) |
| Lidské hraní a poslech | neověřeno | není k dispozici; neblokuje ostatní práci |

## Rozhodnutí

- Nové spisy jsou psané přímo anglicky (`lang: "en"`). Staré spisy dál používají překladovou vrstvu podle klíčů.
- Legacy spisy si nechávají původní česká jména. Anglické aliasy nejsou zavedené: jména jsou v nich vložená do vět, podpisů a nahrávek a plošná náhrada by mohla porušit důkazní řetězec. Výjimka je v úvodu označená jako **Legacy Case**.
- Charakteristika je hypotéza do chvíle, kdy hráč najde záznam spojující stopu s útokem. Řešič ji bez toho nepočítá.
- Starý analytický počítač na mapě v nových spisech není. Laboratoř, výpovědi a protokol jsou jen v zařízení na J.

Related: [Registr osob](../systemy/registr-osob-a-charakteristiky.md), [Premisy](../systemy/premisy-a-struktury.md), [Deník vývoje](denik-vyvoje.md)
