---
title: Předání v0.11-beta
date: 2026-12-06
tags: [vyvoj, predani, v0-11]
aliases: [Handoff v0.11]
---

# Předání v0.11-beta

## Kde spustit

- **Windows**: `Odlozene-spisy-0.11-beta-Windows.zip` → rozbalit → `Odlozene-spisy.exe` (vedle `.pck`), postup v `SPUSTENI.txt`. Kopie buildu je i ve složce projektu na PC v `builds\windows\`. Build je vyexportovaný z Linuxu; **na Windows zatím nespuštěný**.
- **Projekt**: `src/project.godot` v Godotu 4.7.2.
- Uložené hry, archiv a profil kariéry: `%APPDATA%\Odlozene-spisy\` (`profile.json` + záloha `profile.json.bak`; pro čistý profil smazat obě).

## Co je nové

Nový případ podle zadání *mapa, obtížnost a důkazy*: volba mapy a obtížnosti (16 kombinací), úvodní desky až po vstupu, krev a otisky ve třech stavech, laboratoř s referenčními kartami, deník pro 20 jmen (filtr, skupiny, porovnání, připnutí s důvodem, vrácení vyškrtnutých), časová osa se zdroji a hypotézami, archivní přehrávač, protokol podle schématu spisu (*Koho obviňuješ?*, *Čím*, převzatá fakta), výsledek se souvislostmi a kariéra. Podrobně: [Nové spisy](../systemy/nove-spisy.md). Staré kódy `S…` fungují beze změny.

## Kódy

| Kód | Mapa | Obtížnost | Poznámka |
|---|---|---|---|
| **N121-AAAAB-A** | Příjmový pavilon | Vyšetřovatel (8) | otisk na pouzdře klíče |
| **N121-AAAAJ-A** | Příjmový pavilon | Vyšetřovatel (8) | dvě kamery, dva časy |
| **N141-AAAAB-A** | Příjmový pavilon | Expert (20) | krev, všechny otázky otevřené |

Zadat přes *Archiv spisů → Otevřít podle kódu*. Řešení jsou odděleně v [autorských řešeních (SPOILER)](../hra/nove-spisy-reseni-spoiler.md).

## Rychle: první kroky

- **Kdy se poprvé ukáže případ** – až po načtení mapy, v úvodních deskách. Menu ani načítání nic neprozradí. Desky znovu: **J**.
- **První vzorek / otisk** – podívat se na krev nebo předmět a **E**. Pak terminál → kód stopy → *Zpracovat stopu* → *Porovnat*.
- **Připnutí ke jménu** – J → Podezřelí → jméno → vybrat podklad, napsat důvod → *Připnout podklad k tomuto jménu*.
- **První odměna** – po prvním dobře doloženém odevzdání výsledek ukáže *vylepšený přehrávač*. V dalším spisu má přehrávač tlačítka **Začátek A**, **Konec B**, **Smyčka A–B** a **▶ 2** (druhý záznam vedle).

Celý návod bez rozuzlení: [návod pro hráče](../hra/navod-pro-hrace.md).

## Skutečný stav ověření

Vše v [testovacím protokolu v0.11](../technika/testovaci-protokol-v0-11.md): regrese, 240 spisů, sabotáže, hraní 8 a 20 jmen přes scénu, 16 kombinací kliknutím se snímky, změny rozmístění, kariéra s pádem. **Neověřeno**: běh na Windows, plynulost na GPU, slepý test s člověkem ([list](../technika/slepy-test.md)).

## Co zbývá

- Spustit build na notebooku a zopakovat měření plynulosti.
- Slepý test (kód N121-AAAAB-A, čistý profil).
- Připomínka v deníku u nepřečtených podkladů je jen u starých spisů; u nových počítadlo na záložce.
- Body z [otevřených úkolů](otevrene-ukoly.md).

Related: [Předání v0.10](predani-v0-10.md), [Deník vývoje](denik-vyvoje.md)
