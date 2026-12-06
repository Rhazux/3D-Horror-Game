---
title: Testovací protokol v0.10
date: 2026-12-06
tags: [test, protokol, v0-10]
aliases: [Testovací protokol, Výsledky testů v0.10]
---

# Testovací protokol v0.10-beta

Prostředí: Linux, Godot 4.7.2, bez okna (`--headless --fixed-fps 60`), fyzika GodotPhysics3D. **Žádný test neběžel na Windows ani na skutečné grafické kartě** – viz konec.

## 1. Generátor (`case_generator_test.gd`)

- 256 spisů napříč obtížnostmi a seedy: 0 selhání, 0 záložních, všech 32 kombinací rodina × varianta × půdorys.
- Kódy verze 3 dávají přesně stejné spisy jako v0.9.1 (porovnáno s předchozím commitem).
- Záměrně pokažené spisy – odhaleno **9 z 9**: bez alibi, bez okruhu osob, stopa mimo mapu, pravda nesedí, **karta za vlastními dveřmi**, jeden pramen za dva, fakt není v textu, **dva stejně obhajitelní viníci**, **nedosažitelná stopa (spoj přes roh)**.
- Výhled přes neprůhlednou překážku hlídá 3D playtest (paprsek z místa svědka musí narazit na sloup / paraván).

## 2. Hraní všech 8 půdorysů skutečnou chůzí (`case_playtest`)

Hráč chodí simulovanými klávesami po podlaze (A* po mřížce 20 cm, kolize kapslí), míří paprskem a mačká E. Žádný teleport. Zkratky: laboratoř, výslech a hodnocení protokolu se volají přímo, tlačítka u dveří přes `_choose`.

| Kód | Pavilon / půdorys | Varianta | Výsledek |
|---|---|---|---|
| S14-AAAAB-A | Příjmový / Výstavní chodba | Světlo na posledním snímku | PASS |
| S14-AAAAC-A | Příjmový / Prosklená čekárna | Stín za stojanem | PASS |
| S24-AAAAB-A | Provozní / Spojovací chodba | Vrácený exemplář | PASS |
| S24-AAAAC-A | Provozní / Křižovatka ústředny | Hlas po zavírací době | PASS |
| S34-AAAAB-A | Zásobovací / Předávací síň | Dvě cesty vozíku | PASS |
| S34-AAAAE-A | Zásobovací / Expediční okruh | Jméno pod sklem | PASS |
| S44-AAAAB-A | Hudební / Chodba za kůrem | Bez místa v první řadě | PASS |
| S44-AAAAC-A | Hudební / Postranní lodě | Bez místa v první řadě | PASS |

Ušlo celkem ~1 360 m. V každém spisu: všechny stopy, klíč a zamčené dveře (bez klíče se neotevřou), uložení a obnova v půli (poloha, stopy, otevřené dveře), laboratoř (chybná karta nic nezničí), výslech s předloženým podkladem, návrat do vestibulu.

Navíc 20 náhodných spisů (5 na obtížnost, `--level=N --cases=5`), všechny PASS (jedna chyba z prvního běhu – automatické uložení po odevzdání – opravena a ověřena).

## 3. Protokol a výsledek (v každém z 8 spisů)

| Scénář | Očekávání | Výsledek |
|---|---|---|
| Koncept na terminálu | nic nevyhodnotí, přežije uložení | OK |
| Kdo správně, kde špatně, kdy prázdné, spor správně | Doloženo · Chybný · Bez odpovědi · Doloženo | OK ve všech 8 |
| Správné odpovědi, jeden podklad | osoba „chybí opora“ + seznam chybějících | OK |
| Osoba jen podle krve | nikdy „Správně doloženo“ | OK |
| Alternativní platná kombinace | uznána | OK (kde existuje) |
| Obvinění nevinného | Chybný závěr s konkrétním podkladem (alibi / znak) | OK |
| Venkovní dveře: Esc | = Zůstat, ovládání se vrátí | OK |
| Opakované E v dialogu | nic nevybere | OK |
| Upravit protokol | otevře koncept u dveří | OK |
| Dvojí odevzdání (dvojklik) | jen jedno | OK |
| Plně doložený protokol | 4 ze 4, výsledek v archivu, pozice smazaná | OK |

## 4. Archiv a přechody (`case_flow_test`)

| Scénář | Výsledek |
|---|---|
| Prázdné odevzdání hned po příchodu → 4× Bez odpovědi | OK |
| Zůstat → pokračovat ve hře | OK |
| Stejný kód podruhé → nový pokus č. 2, odložený | OK |
| „Restart“ (archiv znovu z disku) → obnovit, koncept zachovaný, odevzdat | OK, první pokus nepřepsán |
| Starý záznam bez výsledku | beze změny |
| Selhání zápisu archivu | pozice zachovaná (před odevzdáním), hráč informován |
| 3× hra ↔ menu | uzlů −3 (bez úniku), objektů +304 (zdroje v mezipaměti) |

## 5. Prolínání (`clip_audit`, otevřené dveře)

0 / 1 / 0 / 0 / 0 / 0 / 1 / 1 nálezů v 8 kontrolních spisech; zbylé jsou 1,9–3,6 cm (výstava × cedule, plechovka na ponku, skříňky × rostlina) – v [otevřených úkolech](../vyvoj/otevrene-ukoly.md).

## 6. Výkon

Měření v tomto prostředí běží na softwarovém vykreslování (lavapipe), takže čísla GPU nic neříkají. Měření na Windows s RTX 5070 Ti / Ryzen 7 9800X3D **neproběhlo** – historická čísla z RTX 4060 jsou ve [výkonu](vykon.md). Okamžiky rozhraní (bez okna, jen CPU, první snímek):

| Okamžik | v0.10 bez okna |
|---|---:|
| první otevření deníku | 96,5 ms (ve hře s oknem se deník zahřívá za načítací obrazovkou) |
| první otevření terminálu (protokol) | 20,7 ms |
| rozhodnutí u venkovních dveří | 6,9 ms |
| otevření výsledku | 47,5 ms |
| návrat do výběru pavilonu | 26,1 ms |

Od v0.10 se za načítací obrazovkou zahřívá i terminál, dialog u dveří a obrazovka výsledku. Na PC to změří `Odlozene-spisy.exe -- --case-code=S14-AAAAB-A --walk` (soubor `%APPDATA%\Odlozene-spisy\benchmark_prochazka.txt`, část „okamžiky rozhraní“).

Related: [Testy a kontroly](testy.md), [Závěrečný protokol](../systemy/zaverecny-protokol.md), [Slepý test](slepy-test.md)
