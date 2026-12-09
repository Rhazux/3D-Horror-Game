---
title: Registr dvaceti osob a charakteristiky A–F
date: 2026-12-09
tags: [systemy, generator, v0-14]
aliases: [Registr osob, People registry, Charakteristiky A–F, Generátor v3]
---

# Registr dvaceti osob a charakteristiky A–F

Od verze 0.14 vznikají nové spisy podle **pravidel v3** (kód `N{mapa}{obtížnost}3-SEMENO-POKUS`). Stálé jsou osoby, jejich jména a znaky. Proměnlivá je oběť, premisa, průběh, alibi, časy a místa.

## Registr

- Kanonická data: `src/data/people_registry_v1.json` (převzato beze změny ze zadání) a kopie v kódu `src/scripts/cases/nc_data_v3.gd` (`PEOPLE`). Test `tests/nc_v3_registry_test.gd` porovnává obojí.
- 20 trvalých `person_id` (`person_01`–`person_20`), anglické jméno, pohlaví, **stálé povolání** a krátký životopis. Povolání dává smysl ve všech čtyřech budovách; mění se jen důvod přítomnosti (`PRESENCE`).
- Krevní znaky (`blood_profile`) a otisk (`print_profile`) se odvozují jen z `person_id`. Deset dvojic sdílí první dva krevní znaky; krevní struktura proto vždy nechá dvě jména a rozhodne alibi.
- Oběti mají vlastní registr `VICTIMS`, autoři záznamů registr `STAFF`. Test hlídá, že se žádné jméno nekryje s dvacítkou.
- `catalog_version = 1` a `generator_version = 3` se ukládají do spisu i do uložené hry. Zvýšení verze katalogu neopravňuje přejmenovat osobu.

## Charakteristiky

| Kód | Název | Postup ve hře |
|---|---|---|
| A | Twin-Notch Tool Mark | fotografie detailu (záblesk), porovnání s reliéfem v příručce |
| B | Waxed Cord | odběr fragmentu soupravou (klávesa 1), porovnání |
| C | Blue Wool Fibres | odběr vláken, porovnání struktury |
| D | Diagonal Tape Cut | fotografie obou konců pásky |
| E | Violet Copying Ink | čtení originálu a kopie, porovnání |
| F | Clipped Document Corner | nejdřív otočit list (Turn Over), pak porovnat |

Každý nový spis zpřístupní tři stopy pachatele (`trait_A`…), dva **spojovací záznamy** (`scene_photos`, `evidence_log`) a jednu obyčejnou stopu jiného znaku bez souvislosti s nocí (`ambient_*`). Stopa se do filtru dostane až po porovnání s referencí (`CaseFile.recognise`). Řešič ji počítá jen tehdy, když hráč našel i záznam, který ji spojuje s útokem.

## People a filtr profilu

- Stránka **People — N involved / 20 profiles**. Nahoře aktivní osoby, pod nimi **Does not match current hypothesis**, dole šedě a přeškrtnutě **Not involved in this case** (zdroj: *Contractors’ sign-out sheet*).
- **Why?** vypisuje každý důvod zvlášť: neúčast, nesoulad s hypotézou (a zda je stopa spojena s útokem), vyloučení záznamy (alibi), vlastní značka. Nesoulad s filtrem se nikdy nepíše jako vyloučení (`CaseFile.read_record_reason` charakteristiky ignoruje).
- Zrušení stopy ve filtru vrátí jen lidi, které vyřadila; ověřené alibi zůstává.
- Neznámé není negativní: nenalezený znak nikoho nevylučuje.

## Ověření

- `nc_v3_registry_test.gd`: 160 spisů, 20 jmen a 20 trojic unikátních, 10 profilů na znak, příklady 6→3→2→1 a 20→10→4→1, aktivní 6/8/12/20, pachatel aktivní, neaktivní nikde v textu, stejný kód = stejný spis, všech 20 pachatelů, 16 premis, 7 struktur. **PASS**.
- `v3_acceptance.gd`: hraní ze služebny po archiv, viz [stav práce 0.14](../vyvoj/stav-0-14.md).

Related: [Nové spisy](nove-spisy.md), [Důkazy a obrat](dukazy-a-obrat.md), [Premisy a struktury](premisy-a-struktury.md)
