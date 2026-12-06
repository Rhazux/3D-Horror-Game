---
title: Zvuky a hudba
date: 2026-12-06
tags: [zvuk, hudba, synteza]
aliases: [Audio]
---

# Zvuky a hudba

Všechny zvuky a hudba jsou **syntetizované v Pythonu** (numpy, scipy) a převedené přes ffmpeg. Zdroje v `assets-raw/sounds/` a `assets-raw/music/`, hotové soubory v `src/assets/sounds|music/`.

## Prostorový zvuk

`AudioStreamPlayer3D` s útlumem a okluzí (`scripts/events/occluded_audio.gd`): zvuk za zdí je tlumený, takže zvonek z jiné místnosti opravdu zní „zpoza zdi“. Ambience (`ambience.gd`): déšť u oken, bzučení zářivek, vzdálené rány.

## Zvuky vyšetřování

| Situace | Zvuk |
|---|---|
| odběr vzorku | `sample_seal` |
| záznam | `tape_start` |
| list, deník | `paper`, `sheet_rustle` |
| služební linka | `phone_ring` |
| terminál | `keypad_beep`, `keypad_ok`, `keypad_err` |
| strašidelné situace | `nurse_bell`, `door_slam`, `whisper` |

## Hudba

`menu_theme.ogg` v hlavním menu. `end_theme` a `chase_theme` zůstaly z pevného příběhu a v případech se nepoužívají.

Related: [Napětí a strašidelné situace](../systemy/napeti.md)
