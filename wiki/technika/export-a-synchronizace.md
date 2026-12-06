---
title: Export a synchronizace s PC
date: 2026-12-06
tags: [technika, export, windows]
aliases: [Build, Export]
---

# Export a synchronizace s PC

## Export pro Windows

```
cd src
godot --headless --export-release "Windows Desktop" ../builds/windows/Odlozene-spisy.exe
```

Výstup: `Odlozene-spisy.exe` + `Odlozene-spisy.pck`, k tomu `SPUSTENI.txt`, `LICENSE.txt`, `LICENSES-THIRD-PARTY.txt` a složka `Licence/`. Složka `builds/` je mimo Git.

## Uživatelská data

`%APPDATA%\Odlozene-spisy\`: nastavení, uložený spis, archiv, historie, výsledky měření.

## Jak se projekt dostává na autorův notebook

Vývoj probíhá v cloudovém prostředí. Změny se dostanou na PC (`C:\Users\danie\Documents\3D-Horror-Game`) takto:

1. Změněné soubory se zabalí do `_update.zip`, velké soubory (`.pck`, `.exe`) se rozdělí na části po 24 MB.
2. Soubory se zapíšou do `_sync\` ve složce projektu.
3. V konzoli Pythonu v Blenderu se spustí krátký skript, který ZIP rozbalí, části spojí a `_sync\` smaže.
4. Modely se exportují přímo v Blenderu na PC (`hospital_props.py`, `investigation_props.py`) a hotové `.glb` se přenesou zpět do repozitáře.

Repozitář: GitHub `Rhazux/Odlozene-spisy` (dříve `3D-Horror-Game`, GitHub přesměrovává).

Related: [Testy a kontroly](testy.md), [3D modely z Blenderu](../grafika-a-zvuk/modely-blender.md)
