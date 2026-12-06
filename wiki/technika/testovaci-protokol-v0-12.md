---
title: Testovací protokol v0.12
date: 2026-12-06
tags: [test, v0-12, vykon]
aliases: [Protokol testů v0.12, Ověření v0.12]
---

# Testovací protokol v0.12

Co se ověřilo, čím a s jakým výsledkem. Logika a hraní přes scénu běžely v Linuxu (Godot 4.7.2, headless; snímky přes xvfb + softwarový Vulkan lavapipe). **Výkon se měřil na skutečném Windows exportu** na notebooku s RTX 4060 Laptop (viz [Měření na Windows](#měření-na-windows)). Srovnávací build je 0.11 ze ZIPu se SHA-256 `77a646bf…` (85 490 949 B), na PC znovu sestavený a ověřený.

Rozlišuj, co který řádek dokazuje: **menu** = skutečné kliknutí přes nabídku, **data** = kontrola vygenerovaného spisu, **fyzicky** = chůze po podlaze a E u předmětů ve 3D scéně, **UI** = kliknutí myší do skutečného rozhraní (deník, laboratoř, přehrávač, terminál, dveře), **Windows** = běh skutečného `.exe`. Kroky, které test udělal voláním funkce místo kliknutí, jsou v logu značené `[přímo]`.

## Souhrn

| # | Oblast | Test (src/tests/) | Výsledek |
|---|---|---|---|
| 1 | Staré kódy (pravidla v1) | `nc_v1_codes_test.gd` + `fixtures/nc_v1_codes.json` | 262 kódů `N…1-…` dává po změně generátoru **bajtově stejný spis** (SHA-256 celého spisu). Pravidla v1 jsou zmrazená v `nc_gen_v1.gd` + `nc_data_v1.gd`. PASS |
| 2 | Regrese S-spisů | `regression_test.tscn` | 12 z 12 starých kódů beze změny. PASS |
| 3 | Dávka v2 | `nc_batch_test.gd` | 240 spisů: 0 selhání, 0 záloh. Mechanismy číslo 59, otisk 60, krev 68, synchronizace 53. 76 různých fyzických míst |
| 4 | Dva záznamy (míra) | `nc_analysis.gd` | v1: 22 / 22 / 22 z 240 (dva relevantní / synchronizovatelné / mění závěr). v2: **53 / 53 / 53**. Problém v1 byla četnost, ne funkce |
| 5 | Příběh a obrat | `nc_story_test.tscn` | `story_checks` každého spisu: kdo zbývá po podkladech teorie, po obratu a po ověření. Otisk: po výdejce jen „teoretik“, po vrácení zase dva, po nezávislém dokladu jen viník. PASS |
| 6 | Pořadí nálezů | `nc_order_test.gd` | Podklady teorie leží dřív než obrat: otisk 44/44, sync 51/51, krev 38/49, číslo 38/56. U otisku je teoretik jediné další jméno 31/44 |
| 7 | Odebírání podkladů | `nc_story_test` + `nc_sabotage_test.tscn` | Bez dokladu obratu zůstanou dva; bez výdejky se teorie nevytvoří; alternativní cesta (kontrola tabule místo předávacího zápisu) projde. Sabotáže v1 i v2 (prohozený držitel klíče, prohozené znaménko posunu) odhaleny |
| 8 | Obměna | `nc_variety_test.gd` | Opakovaný vstup na stejnou mapu: každý další spis se liší alespoň ve 3 ze 4 prvků (důvod znovuotevření, první hypotéza, místo klíčového nálezu, typ rozhodujícího důkazu). PASS |
| 9 | Rozmístění | `nc_placement_test.gd` | Texty stop sedí na skutečné místo („{misto}“), pozdní podklady jen v místnostech za předmětem, žádná přednost první místnosti v seznamu. PASS |
| 10 | Kariéra a profil | `nc_career_test.tscn`, `data_dir_test.tscn` | Atomický zápis s `.tmp`/`.bak`, dorovnání. Testovací profil `--profil=X` zapisuje jen do `user://profily/X/`, výchozí profil se nezmění (kontrola mtime i obsahu). PASS |
| 11 | 16 kombinací v menu | `nc_combo_test.tscn` | 112 kliknutí; kontrola **každého snímku** přechodu: v menu ani při načítání (ani v mizejícím načítání) není jméno oběti, viníka, čas ani mechanismus. Desky až v hotové scéně. 16 × PASS (opakováno s finálním buildem). Při opakování test nejdřív hlásil jméno oběti v deníku, který hra záměrně zahřívá **za neprůhlednou** načítací obrazovkou; snímek té chvíle ukázal jen pavilon, takže test teď za plně krytou načítací obrazovkou nepočítá – jakmile začne mizet, kontroluje vše. Deník se schová dřív, než mizení začne |
| 12 | Rozložení deníku | `nc_ui_layout.tscn` | 1600×900 i 1280×720 s velkým písmem, 20 jmen, nejdelší české jméno, poslední položka seznamu: všechna tlačítka na obrazovce. PASS |
| 13 | Hraní všech 16 kombinací | `nc_playtest.tscn` | viz tabulka níže. 4 běhy (runA, runA2 s opravou a regresemi v1, runB, np2), celkem 5 105 m chůze po podlaze a 2 504 kliknutí myší. Všechny spisy „Doložené obvinění“ |

## 16 kombinací skutečnou nemocnicí

Odpovědi v protokolu skládá test **jen z veřejně nalezených podkladů** (co hráč viděl), ne z autorského řešení; přílohy přikládá kliknutím na terminálu. Každý běh: výběr v menu → desky v hotové scéně → chůze → mechanismus → protokol → venkovní dveře → odevzdání → archiv po novém načtení.

| Kód | Mapa | Obt. | Půdorys | Mechanismus | Menu | Data | Fyzicky | UI | Windows |
|---|---|---|---|---|---|---|---|---|---|
| N112-AAAAW-A | Příjmový | 6 | Výstavní chodba | krev | ✔ | ✔ | ✔ | ✔ | – |
| N122-AAAA4-A | Příjmový | 8 | Prosklená čekárna | otisk | ✔ | ✔ | ✔ | ✔ | – |
| N132-AAABF-A | Příjmový | 12 | Výstavní chodba | synchronizace | ✔ | ✔ | ✔ | ✔ | – |
| N142-AAAA8-A | Příjmový | 20 | Prosklená čekárna | číslo předmětu | ✔ | ✔ | ✔ | ✔ | – |
| N212-AAAAX-A | Provozní | 6 | Křižovatka ústředny | synchronizace | ✔ | ✔ | ✔ | ✔ | – |
| **N222-AAAAB-A** | Provozní | 8 | Spojovací chodba | otisk | ✔ | ✔ | ✔ | ✔ | – |
| N232-AAAA7-A | Provozní | 12 | Křižovatka ústředny | synchronizace | ✔ | ✔ | ✔ | ✔ | – |
| N242-AAAA4-A | Provozní | 20 | Spojovací chodba | krev | ✔ | ✔ | ✔ | ✔ | ✔ měřeno |
| N312-AAAAW-A | Zásobovací | 6 | Expediční okruh | krev | ✔ | ✔ | ✔ | ✔ | – |
| N322-AAABE-A | Zásobovací | 8 | Předávací síň | synchronizace | ✔ | ✔ | ✔ | ✔ | – |
| N332-AAAA4-A | Zásobovací | 12 | Expediční okruh | číslo předmětu | ✔ | ✔ | ✔ | ✔ | – |
| N342-AAABD-A | Zásobovací | 20 | Předávací síň | otisk | ✔ | ✔ | ✔ | ✔ | – |
| N412-AAAAX-A | Hudební | 6 | Postranní lodě | otisk | ✔ | ✔ | ✔ | ✔ | – |
| N422-AAABD-A | Hudební | 8 | Chodba za kůrem | krev | ✔ | ✔ | ✔ | ✔ | – |
| N432-AAAAW-A | Hudební | 12 | Postranní lodě | synchronizace | ✔ | ✔ | ✔ | ✔ | – |
| N442-AAAA6-A | Hudební | 20 | Chodba za kůrem | synchronizace | ✔ | ✔ | ✔ | ✔ | ✔ měřeno |
| N121-AAAAB-A (v1) | Příjmový | 8 | Prosklená čekárna | otisk | – | ✔ | ✔ | ✔ | ✔ (N141) |
| N121-AAAAJ-A (v1) | Příjmový | 8 | Výstavní chodba | synchronizace | – | ✔ | ✔ | ✔ | – |
| N141-AAAAB-A (v1) | Příjmový | 20 | Výstavní chodba | krev | – | ✔ | ✔ | ✔ | ✔ měřeno |

Sloupec *Menu* u kódů v1 je prázdný záměrně: staré kódy se otevírají přes *Archiv → Otevřít podle kódu*, nová volba v menu je vždy v2. Menu ✔ u 16 kódů pochází z `nc_combo_test`, který vybírá mapu a obtížnost kliknutím; konkrétní kód se pak do playtestu zadává přes archiv.

### Na každý pavilon zvlášť

| Pavilon | Uložit / odejít / znovu načíst | Prázdný odchod | Chybný závěr | Správně bez opory | Alternativní plná cesta | Opakované otevření dveří |
|---|---|---|---|---|---|---|
| Příjmový | ✔ (všechny 4) | ✔ N122 | ✔ | ✔ | ✔ | ✔ |
| Provozní | ✔ | ✔ N212, N222 | ✔ | ✔ | ✔ | ✔ |
| Zásobovací | ✔ | ✔ N322 | ✔ | ✔ | ✔ | ✔ |
| Hudební | ✔ | ✔ N412 | ✔ | ✔ | ✔ | ✔ |

Po uložení a novém načtení zůstávají stopy na stejných místech, otevřené dveře, nepřečtené položky, poznámky i rozepsaný protokol (log: „uloženo, scéna opuštěna a znovu načtena“). Archiv po restartu ukazuje stejné odpovědi i přílohy; druhý pokus je samostatný záznam.

Dveře: *Zůstat* / *Upravit protokol* / *Odložit na později* / *Odevzdat* – každá volba kliknutím, dveře otevřené opakovaně, před odevzdáním žádná nápověda ke správnosti.

**Poznámka k poctivosti:** první běh (runA) hlásil 4 chyby „připnutí podkladu kliknutím nezafungovalo“ u 20jmenného seznamu – položka byla mimo viditelnou část. Test teď před kliknutím posune seznam; opakovaný běh (runA2) stejných kódů je bez chyby. Otevření výsledku z archivu se kliká jen v hlavním menu; mimo něj test volá signál přímo a značí to `[přímo]`.

## První úplný oblouk mimo Příjmový: N222-AAAAB-A

Provozní pavilon, Vyšetřovatel (8 jmen), otisk. Vývoj okruhu tak, jak ho hráč viděl (log `_track`):

1. **Úvod** – 7 jmen ve službě.
2. Kniha obchůzek a kamera → 5.
3. Ohledání (klíč od místnosti byl potřeba) + alibi → 2.
4. **Teorie:** výdejka klíče → zbývá 1: *Taťána Wagnerová*. Otisk na pouzdře klíče v laboratoři = shoda s její kartou. Vypadá to uzavřeně.
5. **Obrat:** vrácení klíče před oknem činu → zase 2. Otisk dokazuje jen dotyk, ne čin.
6. **Ověření:** sešit předávání (jmenuje vrátnou i toho, kdo klíč vzal z tabule) → 1: *Zdeňka Nedvědová*.
7. Protokol, dveře, odevzdání → „Doložené obvinění“, archivováno.

## Měření na Windows

Skutečný `Odlozene-spisy.exe` na notebooku uživatele. Každá verze běžela s vlastním `APPDATA` v `_bench\data_011` / `_bench\data_012`, takže **uživatelův `profile.json`, `.bak`, archiv, historie ani rozehraný slot se nedotkly**. Okno 1600×900, renderer forward_plus, **GPU NVIDIA GeForce RTX 4060 Laptop GPU** (hlášeno samotnou hrou), vysoká kvalita, GI, odrazy i prach zapnuté, stejné nastavení FPS limitu a automatického rozlišení u obou verzí. Měřicí režim u N-kódů zapisuje skutečně otevřený kód. RTX 5070 Ti se neměřila.

### Stejná trasa, stejný spis (časy snímku v ms)

**S14-AAAAB-A** (starý spis, trasa z 0.11):

| Průchod | 0.11 medián / p95 / p99 / max | 0.12 medián / p95 / p99 / max |
|---|---|---|
| 1. (studený) | 6.37 / 10.97 / 13.80 / 54.0 | 7.52 / 11.54 / 13.58 / 46.9 |
| 2. | 6.55 / 10.72 / 12.99 / 52.0 | 7.30 / 11.71 / 13.85 / 50.0 |
| 3. | 7.34 / 11.55 / 13.84 / 44.5 | 6.94 / 10.28 / 12.13 / 52.8 |
| 4. | 6.59 / 10.96 / 12.98 / 52.8 | 7.08 / 10.60 / 12.45 / 50.0 |

Snímků nad 25 ms: 0.11 19 / 9 / 2 / 7, 0.12 3 / 8 / 4 / 5.

**N141-AAAAB-A** (stejný spis v1 v obou verzích): 0.11 medián 8.21–8.67, p95 ~10.8, p99 12.9–13.5, max 47–55; 0.12 medián 6.71–7.71, p95 9.6–10.2, p99 12.0–12.2, max ~50. Pozor: měřicí trasa 0.11 nechává po celou dobu otevřené úvodní desky, takže zde srovnání není čisté.

**Kontrola rozdílu mediánu (střídavě, S14-AAAAB-A).** V prvním měření měla 0.12 medián o ~0,5 ms vyšší, jenže 0.11 běžela celá jako první na chladném notebooku. Proto druhá série na stejné trase **střídavě** v pořadí 0.11 → 0.12 → 0.12 → 0.11 → 0.11 → 0.12 → 0.12 → 0.11:

| Pořadí | Verze | Medián / p95 / p99 / max | nad 25 ms |
|---|---|---|---|
| 1 | 0.11 | 5.83 / 8.34 / 11.37 / 51.6 | 11 |
| 2 | 0.12 | 6.60 / 9.77 / 11.80 / 52.9 | 7 |
| 3 | 0.12 | 7.00 / 10.06 / 12.11 / 49.9 | 9 |
| 4 | 0.11 | 6.82 / 9.61 / 12.08 / 51.1 | 8 |
| 5 | 0.11 | 6.97 / 10.18 / 11.93 / 48.7 | 7 |
| 6 | 0.12 | 6.81 / 9.97 / 12.04 / 52.7 | 9 |
| 7 | 0.12 | 6.98 / 10.19 / 12.07 / 52.4 | 7 |
| 8 | 0.11 | 7.15 / 10.56 / 12.29 / 53.2 | 5 |

Medián roste s časem běhu u obou verzí stejně (zahřívání notebooku). Po prvním běhu jsou 0.11 a 0.12 v mediánu 6,8–7,2 ms, p95 ~10 ms a p99 ~12 ms bez rozdílu; průměr běhů 2–8: 0.11 6,98 ms, 0.12 6,85 ms. **Regrese se na stejném místě nezopakovala** – rozdíl z první série způsobilo pořadí měření, ne kód. Kvalita se proto nikde globálně nesnižovala.

### Kontrola finálního buildu (ten, který je v ZIPu)

Měření výše běželo na kandidátovi 0.12 před posledními úpravami textů a načítací obrazovky. Finální `.exe` (MD5 `590b7729…`, na PC ověřeno) prošel kontrolním měřením se stejným nastavením a odděleným `APPDATA`:

| Spis | Načítání | Medián / p95 / p99 / max | Okamžiky rozhraní |
|---|---|---|---|
| S14-AAAAB-A (1 průchod) | 4.9 s | 5.66 / 8.49 / 10.60 / 52.9 | – |
| N222-AAAAB-A (2 průchody: 5.95 · 6.13) | 6.8 s | 6.07 / 10.22 / 11.52 / 49.8 | desky 9.5, deník 18.1, podezřelí (8) 39.9, laboratoř 35.4, terminál 10.8, dveře 6.2, výsledek 14.2 ms |

Bez zhoršení proti kandidátovi.

### Nové scénáře 0.12 (jen 0.12; v 0.11 neexistují)

| Spis | Načítání | Medián / p95 / p99 / max | Pozn. |
|---|---|---|---|
| N242-AAAA4-A (Provozní, 20, krev) | 5.2 s | 6.86 / 9.95 / 12.20 / 51.6 | 4 průchody: 7.39 · 6.53 · 7.24 · 6.50 |
| N442-AAAA6-A (Hudební, 20, synchronizace) | 6.2 s | 7.76 / 9.88 / 12.10 / 51.4 | 2 průchody: 7.50 · 7.93 |
| N141-AAAAB-A | 5.6–6.0 s | viz výše | |

Načítání (scéna → ovládání) se vykazuje zvlášť a do snímků chůze se nepočítá.

### Okamžiky rozhraní (první snímek / nejhorší z 12)

| Okamžik | N141 | N242 | N442 |
|---|---|---|---|
| první otevření úvodních desek | 10.1 / 23.9 | 10.4 / 14.0 | 10.7 / 20.5 |
| první otevření deníku | 17.8 | 24.6 | 15.1 |
| deník – podezřelí (20 jmen) | 46.7 | 51.5 | 51.6 |
| laboratoř – porovnání se všemi kartami | 49.4 | 47.3 | 20.4 |
| přehrávač – dva záznamy vedle sebe | – | – | 19.1 |
| první otevření terminálu (protokol) | 17.2 | 19.0 | 14.2 |
| rozhodnutí u venkovních dveří | 9.7 / 11.1 | 9.6 / 10.6 | 7.6 / 10.4 |
| otevření výsledku | 26.2 | 32.4 | 41.8 |
| výběr pavilonu (karty) | 47.3 | 45.1 | 50.7 |

### Kde jsou záseky

- **Hned po načtení** (0.2–0.6 s): 3–4 snímky 32–51 ms. Je i v 0.11.
- **První pohled do nové místnosti** v 1. průchodu (vestibul, šatna sboru, vrátnice): ojedinělé ~50 ms; ve 2.–4. průchodu na stejném místě většinou zmizí → kompilace shaderů / první vykreslení materiálu, ne trvalá zátěž.
- **První otevření záložek deníku a velkých seznamů** (20 jmen, laboratoř se všemi kartami, karty pavilonů): jednorázově 45–52 ms, je to stavba stovek ovládacích prvků v jednom snímku (objekty 1 742 → 2 500–3 950). Stejný typ záseku měla 0.11 u deníku. Jednorázové, při chůzi se neopakuje.

Related: [Testovací protokol v0.11](testovaci-protokol-v0-11.md), [Výkon](vykon.md), [Důkazy a obrat](../systemy/dukazy-a-obrat.md), [Slepý test](slepy-test.md), [Předání v0.12](../vyvoj/predani-v0-12.md)
