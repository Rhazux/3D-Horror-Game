---
title: Grafika rozhraní a písma
date: 2026-12-06
tags: [grafika, ui, pisma]
aliases: [generate_ui, UI grafika]
---

# Grafika rozhraní a písma

Generátor `assets-raw/graphics/generate_ui.py` (Pillow) kreslí do `src/assets/ui/`:

- papír čistý a linkovaný, skvrny a zažloutnutí,
- kůži desek deníku (NinePatch), hřbet,
- manilovou spisovou složku a její záložku,
- polaroid, lepicí pásku,
- razítka DŮVĚRNÉ, PODEZŘELÝ, VYLOUČEN, NOVÉ,
- ikony druhů důkazů a předmětů (karta, opis klíče),
- portréty podezřelých a obětí jako stínové siluety.

## Písma (`src/assets/fonts/`, licence v `licence/`)

| Písmo | Použití |
|---|---|
| Anton | nadpisy, záložky, název hry, tlačítka menu |
| Crimson Text Regular / Italic / SemiBold | text, rukopisné poznámky, výzvy |
| TeX Gyre Cursor Bold | strojopis hlášení a výpovědí |
| Liberation Mono | CRT terminál |
| Liberation Sans | zbytek rozhraní (nastavení) |

## Zásady

- Rozhraní vypadá jako **fyzické předměty** (Phasmophobia-like deník), ne jako okna.
- Žádné doplňující „AI texty“ po stranách obrazovky, jen to podstatné.
- Kontrast: inkoust `INK` na papíře, červená jen pro důležité (razítka, linka v menu).
- Pevný návrhový rozměr + škálování, aby vše sedělo na každém rozlišení.

Related: [Vyšetřovací deník a terminál](../systemy/vysetrovaci-denik.md), [Spisová složka, menu a načítání](../systemy/menu-a-spisova-slozka.md)
