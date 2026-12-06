---
title: Generátor a řešič případů
date: 2026-12-06
tags: [system, generator, gdscript]
aliases: [Generátor, Řešič, case_generator]
---

# Generátor a řešič případů

Soubor `src/scripts/cases/case_generator.gd` (verze generátoru 3).

## Jak vzniká spis

1. `generate_new(level, seed, history)` vybere rodinu a variantu z [knihovny](../hra/obtiznosti-a-knihovna.md) a vylosuje obsazení, místo činu, interval a spor. Losování je deterministické (hash SHA-256 ze semínka), takže stejný kód dá vždy stejný spis.
2. `build_case(level, seed, attempt)` postaví **faktový model**: každá stopa nese fakta typu `circle` (okruh lidí), `place`, `window` (s `refuted_by`), `dispute`, `alibi`, `trait_req`/`traits`, `card_used`/`card_holder`, `named`, `suspicion`/`explains`.
3. Ke stopám vzniknou texty: výpovědi (`_statements`), listy, přepisy. Věty o tom, kde kdo byl, sdílí pachatel i nevinní a doplňující otázky jsou z neutrálních zásob, aby text sám neprozradil vinníka.

## Řešič (`solve`)

Prochází kombinace osoba × místo × interval × spor a vyřazuje ty, které odporují nalezeným faktům (`violation`). Neznámé hodnoty, kde chybí okruh, nechává jako `?`.

## Validace (`validate`), spis projde jen když

- ze všech dosažitelných stop vychází **právě jedno řešení**,
- k usvědčení je potřeba okruh podezřelých (kromě případů se služební kartou),
- usvědčení stojí aspoň na dvou zdrojích s různým původem,
- slepé stopy jsou opravdu slepé (mají vysvětlení),
- každé fakt je čitelné i v textu stopy,
- všechny stopy jsou dosažitelné: BFS přes dveře, zamčené místnosti jen se služební kartou nebo opisem klíče (`reachable_rooms`).

Když spis neprojde, zkusí se další pokus se stejným semínkem a jiným `attempt`.

## Rozmanitost (`signature`, `similarity_reject`)

Historie posledních spisů je v `user://case_history.json`. Generátor odmítne spis příliš podobný předchozím (stejná rodina, varianta, dispozice, pachatelova role) a střídá podoby slepých stop.

## Kódy spisů

Formát `S{obtížnost+1}{verze}-XXXXX-A` (base32), např. `S33-AAAAZ-A`. `from_code(code)` spis zrekonstruuje, takže jde zahrát znovu nebo poslat kamarádovi.

## Hodnocení závěru

`case_file.gd → evaluate(who, place, window, dispute, support)` posuzuje jen podle **nalezených** faktů, ne podle „věštby“ z generátoru. Chybný závěr vrátí odkaz na podklad, kterému odporuje.

Related: [Obtížnosti a obsah knihovny](../hra/obtiznosti-a-knihovna.md), [Stavba mapy spisu](stavba-mapy.md), [Testy a kontroly](../technika/testy.md)
