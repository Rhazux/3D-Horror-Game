---
title: Stavba mapy spisu
date: 2026-12-06
tags: [system, level, proceduralni]
aliases: [CaseLevel, Mapa]
---

# Stavba mapy spisu

Soubor `src/scripts/cases/case_level.gd` (třída `CaseLevel`, dědí z `HospitalLevel`). Mapa se staví po krocích a mezi nimi se překresluje [načítací obrazovka](menu-a-spisova-slozka.md).

| Krok | Co dělá |
|---|---|
| `_environment` | obloha, mlha, GI, odrazy podle nastavení kvality |
| `_case_shell` | mřížka místností 7,5 × 7,5 m podle dispozice, zdi s otvory, podlahy, stropy |
| `_case_doors` | dveře (zamčené: laboratoř kartou, archiv opisem klíče), venkovní vchod |
| `_case_windows` | okna s žaluziemi a měsíčním světlem |
| `_case_lights` | zářivky; ve vyšetřovaných místnostech aspoň jedna svítí |
| `_case_furnish` | nábytek podle role místnosti (recepce, laboratoř, redakce, dílna…) |
| `_case_evidence` | [stopy](dukazy.md) na plochách nábytku, místo svědka |
| `_case_clutter` | drobný nepořádek (převrácená židle, krabice, suť…) |
| `_case_decals`, `_case_details` | skvrny, praskliny, vypínače, zásuvky, hasicí přístroje, čidla |
| `_case_batch` | [slučování statických sítí](../technika/vykon.md) |

## Rozmísťování nábytku

- `_against_wall(role, model, side, t, surface)` staví ke zdi s odstupem `BACK` + polovina hloubky modelu + `EXTRA_BACK` (např. rostlina má větve přes svůj půdorys).
- `_center(...)` staví doprostřed místnosti.
- Každý kus si zabere obdélník v `_blocked[role]`. Nový kus se postaví jen do volného místa (`_free`) a nesmí zakrýt okno (`_window_hit`).
- `FOOT_OVERRIDE` opravuje půdorys modelů, které jsou větší než jejich kolizní krabice (recepční pult do L).
- Nepořádek (`_floor_spot`) se při nedostatku místa raději vynechá, než aby se kusy prolínaly.

## Plochy pro stopy

Stůl, příborník nebo pult zaregistruje plochy (`_add_surface`). Výška desky se zjišťuje **přímo z trojúhelníků modelu pod daným bodem** (`_surface_y`): hledá se nejvyšší vodorovná ploška pod bodem do výšky `SURFACE_H + 12 cm`. Lampa ani nástavec tak spisy nezvednou do vzduchu. `take_surface(role)` vrátí volnou plochu, a když chybí, přistaví stolek.

## Hráč na začátku

Stojí ve vestibulu a dívá se na dveře do první místnosti. Kontrola `_floor_ok` ověří volné místo kapslí, při obnově uložené hry `_near_free` hledá nejbližší volné místo do 0,6 m.

Related: [Generátor a řešič případů](generator-a-resic.md), [3D modely z Blenderu](../grafika-a-zvuk/modely-blender.md), [Výkon a optimalizace](../technika/vykon.md)
