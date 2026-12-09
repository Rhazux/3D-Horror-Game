---
title: Napětí a strašidelné situace
date: 2026-12-06
tags: [system, horor, zvuk]
aliases: [Lekačky, Scares]
---

# Napětí a strašidelné situace

Hra nestaví na lekačkách co pár kroků. Atmosféru nese tma, kužel baterky, zvuky zářivek a deště, ozvěna kroků a vědomí, že se tu stala vražda.

| Situace | Spouštěč | Co se stane |
|---|---|---|
| **Zvonek** | hráč získá obě části rozhodného porovnání | v místnosti činu zazvoní dávno odpojený zvonek a zhasnou tam světla |
| **Návrat** | první návrat na místo činu po poslechu oběti | bouchnou dveře a ozve se šepot „…to jsem nebyl…“ |

- Každá proběhne nejvýše jednou za spis (`played_events` v uložení).
- Když je otevřený deník, situace počká ve frontě, až ho hráč zavře.
- S titulky se zobrazí i zdroj zvuku.
- **Klidný režim** (`calm_motion`) tlumí záblesky a třes obrazu, nastavení `horror` vypne lekačky úplně.

Od 0.14 sdílejí všechny mapy jednu temnou atmosféru s průběžnými prostorovými zvuky: [Jednotná hororová atmosféra](atmosfera.md).

Related: [Jednotná hororová atmosféra](atmosfera.md), [Zvuky a hudba](../grafika-a-zvuk/zvuky-a-hudba.md), [Průběh jednoho spisu](../hra/prubeh-spisu.md)
