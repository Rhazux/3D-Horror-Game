---
title: Export a synchronizace s PC
date: 2026-12-06
tags: [technika, export, windows]
aliases: [Build, Export]
---

# Export a synchronizace s PC

## 0.18-dev Ledger 04 · 14. 12. 2026

[Soubory pro Windows](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/880505adc43cc78646717b8316d7ee9658529d70) · [Manifest](../../CURRENT.json) · [Upravená šablona](../../tools/engine/README.md)

Godot 4.7.2 stable, Forward+ v editoru, verze exportních metadat 0.18.0.4. Herní zdroj `50f49733d9414fccfa9394ecde5492bdb4bf21ac`. Upravovaný projekt používá `src/project.godot`, F5 spouští `res://scenes/records_office.tscn`. Vývojový náhled na samostatném profilu lze spustit přímo pomocí `godot --path src res://tests/field_review_018.tscn -- --profil=review-018`. Běžnému F5 nepřidávej testovací parametry. Statický kořen v editoru je prázdný, prostředí vzniká při spuštění.

Čistou kopii zdroje načti přes `godot --headless --path src --import`. Windows PCK exportuj přes `godot --headless --path src --export-pack "Windows Desktop" C:/nova-slozka/Odlozene-spisy.pck` do existující nové složky. Přidej ověřený EXE s SHA-256 `9eb2abc4d3be676eb30a11cb6a0bb0ecce1ca013fe3cc94a687f83f151243f53`, licence, patche a pokyny podle manifestu. Vlastní renderer je pouze v hráčském EXE. Neměň `Odlozene-spisy` jako adresář uživatele. U nového exportu vytvoř nový identifikátor sestavení. Po odeslání stáhni ZIP z uvedeného odkazu a ověř všechny soubory, spuštění a pokračování mimo pracovní kopii.

### Starší záznamy

<!-- history -->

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
