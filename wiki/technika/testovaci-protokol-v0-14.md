---
title: Testovací protokol 0.14
date: 2026-12-09
tags: [technika, testy, v0-14]
aliases: [Protokol 0.14]
---

# Testovací protokol 0.14.0-dev

Programové testy ověřují technickou funkčnost. Ovládání UI se ověřuje ve Windows exportu reálnou myší a klávesnicí na odděleném profilu (`--data-dir=D:\Codex\Opus-0.14\data-ui`); uživatelův `profile.json`, jeho zálohy, archiv, historie ani rozehraný slot se nepoužívají.

## Automatické testy (Linux, Godot 4.7.2)

| Test | Výsledek |
|---|---|
| `tests/nc_v3_registry_test.gd` | PASS (160 spisů, 20 pachatelů, 16 premis, 7 struktur) |
| `tests/regression_test.tscn` | PASS |
| `tests/english_case_test.tscn` | PASS (0) |
| `tests/continue_test.gd` | PASS: Save & Return → služebna → Continue Case → stejný kód a run_id, poznámka i nález zachované |
| `tests/office_board_shots.tscn` | PASS: šipky, mezerník vybere kartu a tabuli nezavře, Esc o úroveň zpět, jediný Depart, Esc menu a Nastavení |
| `tests/j_click_test.tscn` | PASS: skutečná událost myši přes okno přepne záložku J |
| `tests/dread_test.tscn` | PASS na 4 mapách |
| `tests/v3_acceptance.gd` | nemocnice N113-AAA8T-A 3/3; kaple, třídírna, kino dříve doloženy. **10. 12.: test padá na odstraněném `game.circuit`, nutná oprava testu** |
| `tests/door_audit.tscn` (10. 12.) | 104 nálezů → 14, zbytek vysvětlen; [report](mereni-0-14/door_audit_report.txt) |
| `tests/door_shots.tscn` (10. 12.) | vizuální listy všech dveří, vstupů a oken na 4 mapách |
| `regression_test`, `english_case_test`, `dread_test` po opravě dveří (10. 12.) | PASS, PASS (0), PASS na 4 mapách |

## Windows export (RTX 4060 Laptop, okno 1600×900 a maximalizované)

| Krok | Výsledek |
|---|---|
| Tabule adres → výběr kaple myší → Prepare departure | OK |
| Karty obtížností myší i šipkami + mezerník | OK, detail a souhrn se mění okamžitě |
| Dvojklik na Depart | jeden spis N413-YHNNV-A |
| J: záložky, nápověda | OK; kliknutí v pravé horní části obrazovky blokovalo cizí okno (diagnostika `probe.gd`), po posunutí okna OK napoprvé |
| Esc → Save & Return to Office | OK, na tabuli *Continue Case · N413-YHNNV-A* |
| Quit to Desktop → nové spuštění → Continue Case | OK, stejný spis |
| Změna velikosti okna (maximalizace) s otevřeným J | OK, J se přepočítá |

## Windows měření (10. 12.)

Benchmark 4 map a A/B cena efektů: [mereni-0-14](mereni-0-14/), shrnutí v [předání Astře](../vyvoj/PREDANI-PRO-ASTRU.md#57-optimalizace-a-měření). Video s herním zvukem: Movie Maker v exportu, 47 s.

## Neověřeno

Lidský poslech zvukové atmosféry, 2560×1440 a DPI 150 % mimo tento notebook, měření snímků na všech mapách v novém osvětlení.

Related: [Stav práce 0.14](../vyvoj/stav-0-14.md), [Jednotná hororová atmosféra](../systemy/atmosfera.md)
