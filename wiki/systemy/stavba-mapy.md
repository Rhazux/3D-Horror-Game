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
| `_case_shell` | mřížka místností 8,25 × 8,25 m (do 6. 12. 2026 7,5 m) podle dispozice, zdi s otvory, podlahy, stropy |
| `_case_doors` | dveře (zamčené: laboratoř kartou, archiv opisem klíče), venkovní vchod |
| `_case_windows` | okna s žaluziemi a měsíčním světlem |
| `_case_lights` | zářivky; ve vyšetřovaných místnostech aspoň jedna svítí |
| `_case_furnish` | nábytek podle role místnosti (recepce, laboratoř, redakce, dílna…), místo svědka (paraván, nebo u varianty *Bez místa v první řadě* sloup kůru) |
| `_case_landmarks` | poznávací znaky pavilonu: skleněná přepážka a výstava, ústředna a kabelové lávky, výdejní okno a trasy, kůr a lavice |
| `_case_evidence` | [stopy](dukazy.md) na plochách nábytku, místo svědka |
| `_case_dress` | doplňkový nábytek podle role (`DRESS`) – staví se až po stopách, aby jim nevzal místo |
| `_case_access` | **kontrola průchodnosti** (po doplňkovém nábytku a znovu po nepořádku) |
| `_case_tabletop` | drobnosti na zbylých volných deskách (lampa, plechovka, papíry, rámeček) |
| `_case_clutter` | drobný nepořádek (převrácená židle, krabice, suť…) |
| `_case_decals`, `_case_details` | skvrny, praskliny, vypínače, zásuvky, hasicí přístroje, čidla |
| `_case_batch` | [slučování statických sítí](../technika/vykon.md) |

## Rozmísťování nábytku

- `_against_wall(role, model, side, t, surface)` staví ke zdi s odstupem `BACK` + polovina hloubky modelu + `EXTRA_BACK` (např. rostlina má větve přes svůj půdorys).
- `_center(...)` staví doprostřed místnosti.
- Každý kus si zabere obdélník v `_blocked[role]`. Nový kus se postaví jen do volného místa (`_free`) a nesmí zakrýt okno (`_window_hit`).
- `FOOT_OVERRIDE` opravuje půdorys modelů, které jsou větší než jejich kolizní krabice (recepční pult do L).
- Nepořádek (`_floor_spot`) se při nedostatku místa raději vynechá, než aby se kusy prolínaly.

## Volné přístupy

Každá plocha pro stopu si před sebou rezervuje 0,8 × 0,8 m (`_access`), kam se nesmí postavit nic dalšího. Hráč tak ke každé stopě dojde. Prostor před venkovními dveřmi a u oken (podle orientace parapetu) je také chráněný.

## Kontrola průchodnosti (v0.10)

Každá místnost se rastrem 20 cm (zábory nábytku rozšířené o poloměr hráče) prolije od svých dveří. Každé místo, odkud hráč na stopu nebo desku dosáhne (`_stands`), musí být dosažitelné. Když není:

1. deska bez stopy, ke které se nedá přistoupit, se odebere celá,
2. jinak se odebere nejbližší ozdobný kus (nikdy ne ten, na kterém leží stopa, ani recepční pult),
3. když nepomůže ani 40 kroků, zapíše se `Nedosažitelné místo` do `build_log` a playtest selže.

Do rastru se počítá i **otevřené křídlo dveří** v obou směrech. Dveře se v samostatných spisech otevírají od hráče (`HingedDoor.swing_away`), takže hráče nikdy nevtlačí do kouta, a úhel se ukládá. Deska, před kterou nezbývá volné místo, se jako plocha pro stopu vůbec nezaregistruje.

## Výzdoba zdí

`LevelDetails.DECOR` přidá podle role hodiny, tabule, nástěnky, obrázky, kříž a televizi. Každý kus se změří a vloží jen tam, kde se ničím neprolne.

## Plochy pro stopy

Stůl, příborník nebo pult zaregistruje plochy (`_add_surface`). Výška desky se zjišťuje **přímo z trojúhelníků modelu pod daným bodem** (`_surface_y`): hledá se nejvyšší vodorovná ploška pod bodem. V malém okolí se pak vybere místo, kde je holá deska do 4 cm od očekávané výšky (`SURFACE_H`) a kolem stopy z ní nic netrčí (`_clear_top`, např. pořadač nebo hrnek, které jsou součástí modelu příborníku). Spisy tak leží přesně na desce, nelevitují a neprolínají se. `take_surface(role)` vrátí volnou plochu, a když chybí, přistaví stolek.

## Hráč na začátku

Stojí ve vestibulu a dívá se na dveře do první místnosti. Kontrola `_floor_ok` ověří volné místo kapslí, při obnově uložené hry `_near_free` hledá nejbližší volné místo do 0,6 m.

Related: [Generátor a řešič případů](generator-a-resic.md), [3D modely z Blenderu](../grafika-a-zvuk/modely-blender.md), [Výkon a optimalizace](../technika/vykon.md)
