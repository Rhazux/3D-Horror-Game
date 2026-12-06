---
title: Testovací protokol v0.11
date: 2026-12-06
tags: [test, v0-11]
aliases: [Protokol testů v0.11, Ověření v0.11]
---

# Testovací protokol v0.11

Co se ověřilo, čím a s jakým výsledkem. Vše běželo v Linuxovém prostředí (Godot 4.7.2, headless; snímky přes xvfb + softwarový Vulkan lavapipe). **Na Windows ani na žádné grafické kartě se v0.11 zatím nespouštěla** – výkonová čísla tu proto nejsou.

| # | Oblast | Test (src/tests/) | Výsledek |
|---|---|---|---|
| 1 | Regrese starých spisů | `regression_test.tscn` | 12 z 12 starých kódů beze změny, stará uložená hra se načte, archiv se přehodnotí stejně. Starý průchod chůzí `case_playtest` (S14-AAAAC-A) a `case_flow_test`: PASS |
| 2 | Dávka generátoru | `nc_batch_test.gd` | 240 spisů (100 × 8 jmen, 100 × 20 jmen napříč 4 mapami, 40 kontrolních pro 6 a 12): 0 selhání, **0 záloh**, průměr 1,56 pokusu, nejdelší generování 59–88 ms. Mechanismy: krev 98, číslo 83, otisk 37, synchronizace 22. Místo činu ≠ nálezu 71×, čas jen nálezu 120×, 76 různých fyzických míst, všechny půdorysy 25–35×. Každý kód se zopakuje |
| 3 | Sabotáže | `nc_sabotage_test.tscn` | 6 spisů × 5 poškození (dva rovnocenní podezřelí, chybné přiřazení předmětu/stopy, nedosažitelná stopa, neúplná kniha jako alibi, záměna jmen): vše odhaleno. Záměnu jmen u čísla předmětu a synchronizace validátor zpočátku **neodhalil** – doplněna kontrola vazby jméno ↔ kód / karta / rozpis / záznam |
| 4 | Hraní přes scénu | `nc_playtest.tscn` | N121-AAAAB-A (8, otisk), N121-AAAAJ-A (8, synchronizace), N141-AAAAB-A (20, krev): chůze po podlaze 595 m bez teleportu, E u všech stop, J, 91 kliknutí myší (laboratoř, deník, přehrávač), vyškrtnutí a vrácení jména, připnutí a odepnutí, uložení a načtení uprostřed, odevzdání u dveří, archiv, kariéra. [Přímo] označené kroky: varianty protokolu (tip bez podkladů, minimum, alternativní kombinace, obvinění nevinného). PASS |
| 5 | Kariéra | `nc_career_test.tscn` | pád mezi archivem a profilem → dorovnání při startu, druhé dorovnání nic nepřidá, znovuotevření nic nepřidá, opakovaný kód bez bonusu (2 samostatné pokusy), poškozený profil → záloha + dorovnání, nepovedený zápis → odměna se doplní, vylepšení po prvním doloženém případu. PASS |
| 6 | Přímá integrace | `nc_ui_test.tscn` | 6 kódů (všechny mechanismy, 8 i 20 jmen): všechny stopy ve světě, všechny záložky deníku, filtr/skupiny/porovnání, laboratoř, osa, uložení a načtení, odevzdání, žádná dvojí odměna. PASS |
| 7 | 16 kombinací | `nc_combo_test.tscn` | každá mapa × obtížnost skutečnými kliknutími (Nový případ → mapa → Dál → obtížnost → Zpět na mapy → Dál → Vstoupit, 7 kliknutí), převzetí Enterem. Spis odpovídá volbě (mapa, obtížnost, počet jmen 6/8/12/20), menu ani načítání nic neprozradí, úvodní desky až ve 3D. 16 × PASS, 48 snímků |
| 8 | Změna rozmístění | `nc_placement_test.gd` | 4 nové případy na každé mapě (třetí s jinou obtížností): opakující se role se pokaždé přesunuly (0 na stejném místě), žádné konflikty, vše dosažitelné, kód v čistém profilu dá stejné rozmístění. PASS |
| 9 | Vzorek a otisk | `nc_playtest.tscn` | otisk O-01 sejmut ze stolu ve Vyšetřovně, vzorky K-01/K-02 v čekárně; opakovaný odběr nic nepřidá; v laboratoři kliknutím zpracovat a porovnat (8 a 21 karet), „Otevřít oba podklady“ ukázal stopu a kartu vedle sebe; výsledek v archivu |

## Co testy našly a co se opravilo

- Načítací obrazovka ukazovala **název případu** (jméno oběti) – u nových spisů teď jen pavilon.
- Úvodní desky se otevíraly pod doznívající načítací obrazovkou – teď až po ní.
- Laboratoř: tlačítka *Porovnat* a *Otevřít oba podklady* byla při dlouhých řádcích **mimo obrazovku** – nové rozvržení (tlačítko vlevo, text se zalamuje).
- Terminál se u nových spisů otevíral rovnou na protokolu i se nezpracovanou stopou.
- Časy před 21.00 (výdej klíče) se vypisovaly jako „21.-37“.
- Hodnocení vypisovalo úvodní spis jako „nepřiložený“ podklad a „7 další jména“.
- Seskupení podle oddělení prozrazovalo role před nalezením soupisu.
- Profil kariéry se zapisoval přímo – teď přes dočasný soubor a zálohu.

## Čísla, která tu nejsou

- Plynulost (FPS) – v0.11 neběžela na reálném GPU. Měřit na notebooku (RTX 4060 Laptop) stejným příkazem jako ve v0.10; RTX 5070 Ti jen pokud se tam opravdu spustí.
- Doba hraní člověkem – [slepý test](slepy-test.md) zatím neproběhl.

Related: [Nové spisy](../systemy/nove-spisy.md), [Testy a kontroly](testy.md), [Testovací protokol v0.10](testovaci-protokol.md), [Předání v0.11](../vyvoj/predani-v0-11.md)
