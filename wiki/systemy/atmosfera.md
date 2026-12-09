---
title: Jednotná hororová atmosféra
date: 2026-12-09
tags: [system, horor, zvuk, svetlo, v0-14]
aliases: [Atmosféra, DreadAtmosphere, Dread]
---

# Jednotná hororová atmosféra

Od 0.14 hráč vybírá jen adresu a obtížnost. Volba *Cold Case / Night Shift* je z tabulí, archivu i výjezdu odstraněná a nic ji nenahrazuje. Všechny čtyři mapy a všechny obtížnosti (6/8/12/20 osob) mají stejný temný charakter. Starší uložení s `field_mode = "night"` se načtou, hodnota se ignoruje. Přenosné zařízení J na elektřině nezávisí.

Kód: `src/scripts/events/dread_atmosphere.gd`, připojený v `case_game.gd` ke každému spisu.

## Světlo

| Prvek | Hodnota | Proč |
|---|---|---|
| Všechna svítidla | 62 % původního výkonu | staré, unavené trubice |
| Okolní výplň (`ambient_scale`) | 50 % | hluboké stíny mezi svítidly |
| Měsíc | 60 % | okna nepřesvětlují interiér |
| Adaptace oka | max. citlivost 380 | tma zůstane tmou, baterka má význam |
| Vadná svítidla | ~30 %, podle kódu spisu | nepravidelné záblesky 0,4–2,6 s, mezi nimi 6 s + exponenciální čekání |
| Mrtvá svítidla | ~12 % hlavních svítidel | nikdy do 3,5 m od záznamu ani u příchodu |

Vadná svítidla u záznamů neklesnou pod polovinu, aby šlo důkazy číst. Výběr je pro tentýž kód spisu stejný, takže pokračování spisu vypadá stejně.

## Zvuk

Události běží jen při volném pohybu (ne v J, v Esc ani při čtení). Střídají se fáze **klid** (70–160 s, události po 32–85 s) a **napětí** (35–80 s, po 9–26 s). Po výrazné události (dveře, kroky, šepot) následuje 22–45 s ticha. Stejný druh se nehraje dvakrát za sebou a varianta se neopakuje hned po sobě. Nastavení `horror = 0` ponechá jen potrubí, praskání konstrukce a světel.

| Druh | Varianty | Odkud |
|---|---|---|
| Potrubí | `pipe_knock_1–3`, `distant_metal` | střed místnosti 5–22 m daleko, výška 2,7 m |
| Konstrukce | `creak_1–3`, `lamp_creak` | strop místnosti do 14 m |
| Vadná zářivka | `light_crackle_1–2`, `light_pop` | skutečné vadné svítidlo do 14 m; zároveň zabliká |
| Dveře | `door_creak_1–2`, `hinge_wood`, `hinge_metal` | skutečné dveře 4–16 m |
| Kroky | 8 jednotlivých kroků | jiná místnost 7–18 m, 1–3 kroky a ticho |
| Šepot | `whisper`, `whisper_2–4` | za dveřmi 4–12 m, odstup min. ~150 s |

Všechny zdroje jsou `OccludedAudio`: zeď nebo zavřené dveře mezi hráčem a zdrojem zvuk ztiší a ztlumí výšky. Nové varianty vytváří deterministicky `tools/make_dread_sounds.py` (seed 1995) ze stávajících nahrávek a syntézy.

## Ozvěny příběhu

Až tři za spis, jen ve fázi napětí, ze středu místnosti, kde bylo tělo **nalezeno** (veřejný údaj ze spisu, ne místo činu): šepot připomínající jméno oběti, tři pomalá zaklepání, odbíjení starých hodin. Neuvádějí jinou osobu, neoznačují místo činu a nezapisují se do spisu. Titulek popisuje zvuk, ne důkaz.

## Ověření

`tests/dread_test.tscn` (všechny čtyři mapy): každý druh zvuku najde věrohodný zdroj, vadná svítidla existují, při pauze se nic nespustí. Snímky ze vstupu do budov: [atmosfera-0-14](../grafika-a-zvuk/media-014/atmosfera-0-14.png).

Related: [Napětí a strašidelné situace](napeti.md), [Zvuky a hudba](../grafika-a-zvuk/zvuky-a-hudba.md), [Osvětlení a materiály](../grafika-a-zvuk/osvetleni-a-materialy.md)
