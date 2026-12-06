---
title: Důkazy ve světě
date: 2026-12-06
tags: [system, dukazy, interakce]
aliases: [Stopy, case_evidence]
---

# Důkazy ve světě

Soubor `src/scripts/cases/case_evidence.gd`. Každá stopa je uzel s druhem (`kind`), výzvou (`get_prompt`) a akcí (`interact`), která vyšle signál `used`. Zpracování je v `case_game.gd → _on_used`.

| Druh | Model | Co hráč dělá | Kam se zapíše |
|---|---|---|---|
| `doc` | desky s listem | přečte, obrátí list | Důkazy |
| `photo` | fotografie | prohlédne detail | Důkazy |
| `overlay` | průsvitka / srovnání | přiloží přes jiný podklad | Souvislosti |
| `tape` | magnetofon / diktafon | pustí záznam, čte přepis | Důkazy, Časová osa |
| `sample` | odběrová sada | odebere vzorek (animace stěru) | Laboratoř |
| `phone` | služební telefon | výslech, předložení podkladu | Výslech |
| `seat` | židle na místě svědka | sedne si a ověří výhled | Důkazy |
| `terminal` | laboratorní terminál | porovná vzorky, podepíše závěr | Spis |

## Místo svědka

`_sight_setup` postaví v místnosti, kde k činu skutečně došlo, židli a paraván. Po usednutí se kamera přesune do výšky očí (`seat_eye`) a hráč sám vidí, jestli svědek mohl cíl (`seat_target`) zahlédnout. Vstávání ověří raycastem, že se hráč nevynoří v nábytku.

## Předměty do inventáře

Služební karta (recepce) a opis klíče (místo činu) odemykají laboratoř a archiv. Klíč se při odemčení nespotřebuje (`consume_key = false`).

Related: [Vyšetřovací deník a terminál](vysetrovaci-denik.md), [Stavba mapy spisu](stavba-mapy.md)
