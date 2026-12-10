---
title: Osvětlení a materiály
date: 2026-12-06
tags: [grafika, svetlo, materialy]
aliases: [Světla, Mats]
---

# Osvětlení a materiály

## 0.14.1-dev · orientace podle povrchu

Materiály odlišují dřevo lavic a varhan, čalounění a reliéf kina, plech třídicího vybavení, pytlovinu, karton a světlé zdravotnické plochy. Okna kaple mají samostatně triangulované tabule s UV pro stékání vody. [Srovnání stejných kamer](../../docs/atlas-0.14.1/README.md) odděluje diagnostické světlo od herní scény. [Reference a použité licence](reference-0-14-1.md) evidují studijní zdroje zvlášť od prostředků distribuovaných ve hře.

## Starší stav

## Světla

- **Zářivky** (`scripts/level/ceiling_light.gd`): stropní svítidla s OmniLight3D, některá nesvítí, jedna může blikat. Stíny jen u vybraných světel, útlum stínů od 13 m.
- **Baterka** hráče (klávesa F).
- **Měsíc**: směrové světlo, které dopadá okny přes žaluzie.
- **Nouzová světla** (`emergency_glow.gd`) a zelené značky VÝCHOD.

## Prostředí (`hospital_level.gd → _environment`)

Podle nastavení kvality: SDFGI (globální osvětlení), SSAO, SSR (odrazy), volumetrická mlha, prach. Hra pro případy staví vlastní mlhu (`_fog_built`).

## Materiály (`scripts/level/mats.gd`)

PBR materiály s procedurálními texturami (barva, normála, drsnost), často triplanární, aby šly použít na libovolně velké díly. Textury generují skripty v `assets-raw/graphics/`. Obtisky (skvrny, praskliny) mizí s vzdáleností 16–22 m.

Related: [Výkon a optimalizace](../technika/vykon.md), [3D modely z Blenderu](modely-blender.md)
