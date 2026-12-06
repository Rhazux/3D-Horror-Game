---
title: Předání v0.10-beta
date: 2026-12-06
tags: [vyvoj, predani, v0-10]
aliases: [Handoff v0.10, Předání]
---

# Předání v0.10-beta

## Kde spustit

- **Windows**: rozbal `Odlozene-spisy-0.10-beta-Windows.zip` (exe + pck, `NAVOD.txt`, licence) a spusť `Odlozene-spisy.exe`. Build je vyexportovaný z Linuxu a **na Windows ověřený** na notebooku s RTX 4060 Laptop (měřicí procházka doběhla, návratový kód 0). Na PC s RTX 5070 Ti se nespouštěl.
- **Projekt**: otevři `src/project.godot` v Godotu 4.7.2.
- Uložené hry a archiv: `%APPDATA%\Odlozene-spisy\`.

## Doporučený první spis

Nový případ → **Začátečník – Příjmový pavilon**, nebo přes Archiv → *Otevřít podle kódu* **S14-AAAAC-A** (Prosklená čekárna, Stín za stojanem). Postup bez rozuzlení je v [návodu pro hráče](../hra/navod-pro-hrace.md).

## Hlavní chyba hratelnosti a její oprava

Dosavadní testy hráče **teleportovaly** k cíli, takže nikdy neověřily, že se k věcem dá dojít. Playtest se skutečnou chůzí ukázal, že na části map nešlo dohrát:

- otevírající se dveře vtlačily hráče do kouta mezi nábytek,
- v Postranních lodích vedla kaple k lodím jen přes roh (dveře se nepostavily, půl mapy nedostupné),
- lavice a otevřené křídlo dveří zavřely jedinou uličku,
- když v místnosti chyběla deska, stopa skončila na podlaze pod krabicí.

Oprava: dveře se otevírají od hráče, generátor kontroluje sousedství spojů, mapa po stavbě ověří průchodnost ke každé stopě (a odebere překážející ozdobu), lavice mají středovou uličku, stopa bez desky dostane volně stojící stolek. Všech 8 půdorysů a 20 náhodných spisů projde chůzí. Druhá velká oprava: **konec hry** – terminál už neprozrazuje příběh a protokol se hodnotí po otázkách. Viz [závěrečný protokol](../systemy/zaverecny-protokol.md) a [testovací protokol](../technika/testovaci-protokol.md).

## Co zbývá

- Zopakovat měření plynulosti se zavřenými programy (druhé měření vyšlo pomaleji než ve v0.9.1, ale srovnání není čisté) a změřit na PC s RTX 5070 Ti / Ryzen 7 9800X3D.
- [Slepý test](../technika/slepy-test.md) s člověkem – časy v kartách obtížností jsou zatím odhad.
- Drobná prolnutí 2–4 cm a další body v [otevřených úkolech](otevrene-ukoly.md).

## Co brání Steam demu

- Hra je jen česky – pro Steam aspoň angličtina (texty jsou v knihovně a skriptech, ne v překladových tabulkách).
- Chybí ovladač (gamepad) a ověření na Steam Decku.
- Žádná integrace Steamworks (achievementy, cloudové uložení) – pro demo není nutná, ale cloud by vyžadoval přesunout `user://`.
- Build není podepsaný (SmartScreen varování).
- Obchodní stránka: capsule obrázky, trailer, hodnocení obsahu (vražda, horor), poplatek za aplikaci.
- Ověřit licence všech zdrojů (písma OFL, procedurální zvuky a textury jsou vlastní).

Related: [Deník vývoje](denik-vyvoje.md), [Otevřené úkoly](otevrene-ukoly.md), [Export a synchronizace](../technika/export-a-synchronizace.md)
