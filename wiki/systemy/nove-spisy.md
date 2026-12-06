---
title: Nové spisy (kódy N) – mapa, obtížnost, krev a otisky
date: 2026-12-06
tags: [systemy, generator, v0-11, v0-12]
aliases: [Kódy N, Nový generátor, nc_generator]
---

# Nové spisy (kódy N)

Od v0.11 vzniká **Nový případ** novým generátorem (`scripts/cases/nc_generator.gd`, data `nc_data.gd`). Staré spisy (kódy `S…`, generátor v3/v4) zůstaly beze změny – otevřou se stejně a hodnotí stejně (ověřuje `tests/regression_test.tscn`).

## Verze pravidel (v1 a v2)

Kód má tvar `N{mapa}{obtížnost}{verze}-SEMENO-POKUS`. Od v0.12 je `GEN_VERSION = 2`: nový případ z menu dostane kód s verzí `2`. Pravidla v1 jsou **zmrazená** v `nc_gen_v1.gd` + `nc_data_v1.gd`; `NG.from_code` předá kód s verzí `1` jim a `NG.rules_for(c)` vrátí správný generátor i pro hodnocení. Sdílený kód tak po aktualizaci dá stejný případ – ověřuje `tests/nc_v1_codes_test.gd` (262 kódů, SHA-256 celého spisu).

Co v2 mění: otisk s výdejkou, vrácením a nezávislým zápisem; dva záznamy se společnou zvukovou událostí a otázkou na směr posunu; krev v pracovní místnosti viníka jako *přítomnost*; příběhová vrstva (důvod znovuotevření, původní hypotéza, vztahy); pozdní podklady za zamčenými dveřmi; obměna při opakované mapě. Podrobně v [Důkazy a obrat](dukazy-a-obrat.md).

## Volba a stav

Menu: **mapa → obtížnost → vstup** (`case_menu.gd`: `show_maps`, `show_diffs`, `_enter_new`). Volba se drží ve `CaseMenu.sel_map/sel_diff`, *Zpět* ji nezapomene. Spis nese `map`, `layout`, `diff`, `gen` (verze generátoru), `seed` a pokus – vše je zakódované v kódu:

`N` + mapa (1–4) + obtížnost (1–4) + verze generátoru + `-` + seed (5 znaků) + `-` + pokus (A, B, …).

| Obtížnost | Jmen | Mechanismy | Čas činu | Místo činu |
|---|---|---|---|---|
| Začátečník | 6 | krev, otisk | úředně známý | = místo nálezu |
| Vyšetřovatel | 8 | synchronizace, číslo předmětu, otisk, krev | úředně známý | = místo nálezu |
| Specialista | 12 | totéž | jen čas nálezu | může se lišit |
| Expert | 20 | číslo předmětu, krev | jen čas nálezu | může se lišit, skupiny a rozpis směn |

Převzatá fakta (známý čas/místo) se v protokolu neptají – `c["questions"]` obsahuje jen skutečné otázky a souhrn „X ze N“ se řídí jimi.

## Odhalení až po vstupu

Načítací obrazovka u nového spisu ukazuje jen pavilon (`loading_screen.gd`). Úvodní desky (`case_intro.gd`) se otevřou po postavení mapy, hra stojí, dokud hráč spis nepřevezme. `intro_seen` se ukládá – po načtení se desky neopakují a případ se nikdy znovu nelosuje.

## Časová osa první, podklady z ní

Generátor nejdřív sestaví časy (sekundy od 21.00, okna „21.32 až 21.42“), pak z nich odvodí dokumenty. Čtyři mechanismy:

- **synchronizace** – dvě kamery s různými hodinami, jediný dvojitý výpadek světla jako společný bod (přehrávač ukazuje ztmavnutí obrazu),
- **číslo předmětu** – předmět nese jen číslo, výdejní kniha kód, seznam kódů jméno; předmět vedený jen na oddělení nikoho neurčuje,
- **otisk** – otisk na pouzdře služebního klíče ukáže nevinnou osobu; výdejka, list o vrácení a časové alibi to vysvětlí,
- **krev** – cizí krev na místě, čitelné znaky odpovídají dvěma lidem, rozhodne alibi.

Neúplné knihy (vytržené listy) jsou „nezjištěno“, nikdy alibi.

## Stopy: pozorováno → porovnáno → úsudek

Krev `K-xx` a otisky `O-xx` se nejdřív jen sejmou. Znaky se přečtou až v laboratoři (`processed`), porovnání s kartou dá *shoda / rozpor / nedostatek údajů* (`lab_compare_ref`). Úsudek dělá hráč: připne podklad ke jménu s důvodem. Řešič při hodnocení počítá stopu jen tehdy, když ji hráč zpracoval.

## Rozmístění

Každá stopa má roli (`role_key`) a dostane místnost a místo z ručně připravených pozic (8 míst na místnost: strana × poloha, plus místa na podlaze pro krev). Mapa pak položí stopu na odpovídající nábytek (`case_level.gd: _case_spots`, `_spot_surface`). Historie (`user://case_history_nc.json`) hlídá, aby se opakující role mezi dvěma novými případy na téže mapě přesunula; generátor zkusí další pokus, kód pokus nese, takže se rozmístění v čistém profilu zopakuje přesně.

## Kontrola spisu (`validate`)

Na slepé kopii bez pravdy a alternativy: právě jedno řešení; bez rozhodujícího podkladu zbývají přesně dvě jména; okruh lidí je nutný; neúplná kniha nenese fakta; každé jméno má ve světě vazbu; žádný podklad nejmenuje jen pachatele; v2 navíc `story_checks` (kdo zbývá po teorii, po obratu a po ověření); jména a časy alibi jsou v textu; jména sedí s kódy, kartami, rozpisem a záznamy; každá stopa je dosažitelná a má vlastní místo. Při selhání omezený počet deterministických pokusů, pak ověřená záloha (podíl záloh se měří, v dávce 240 spisů 0).

## Kariéra

`career.gd`: profil `user://profile.json` (úroveň, XP, výbava). Odměna se spočítá při odevzdání, uloží k archivnímu pokusu a do profilu se připíše **nejvýš jednou podle `run_id`**. Pád mezi archivem a profilem dorovná `Career.reconcile()` při startu menu. Zápis profilu jde přes dočasný soubor a zálohu `.bak`. Úrovně 0 / 120 / 320 / 650 XP; od úrovně 1 vylepšený přehrávač.

Related: [Generátor a řešič (staré spisy)](generator-a-resic.md), [Vyšetřovací deník](vysetrovaci-denik.md), [Závěrečný protokol](zaverecny-protokol.md), [Autorská řešení (SPOILER)](../hra/nove-spisy-reseni-spoiler.md), [Testovací protokol v0.11](../technika/testovaci-protokol-v0-11.md), [Testovací protokol v0.12](../technika/testovaci-protokol-v0-12.md), [Důkazy a obrat](dukazy-a-obrat.md)
