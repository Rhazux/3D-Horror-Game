---
title: Deník vývoje
date: 2026-12-06
tags: [vyvoj, changelog]
aliases: [Changelog, Historie verzí]
---

# Deník vývoje

Nejnovější nahoře. Podrobná tabulka verzí je i v [docs/06-implementace.md](../../docs/06-implementace.md).

## 2026-12-08 · Shelved Files 0.16

- Navázání na 0.15.1 a předávací revizi `3b5a3c9`. První nemocniční výjezd, potom čtyři adresy se dvěma režimy a osmi pracovními situacemi. Obnova z disku uchová napájení, rozpracovaný úkon a hráčovu poznámku.
- Oprava fyzikální zkoušky v kapli. Pevný bod před stolem někdy blokuje nábytek. Test dojde ke stolu z boční strany, ověří zásah pohledem a teprve potom s ním pracuje.
- Ze ZIPu prošlo 32 běžných kombinací a osm dalších nočních výjezdů se dvěma pevnými seedy na každé adrese. N222 dvakrát ukončil oba průchody s kódem 0. Staré S, N, SF1 a SF2 mají samostatné zkoušky.
- [Windows vydání a konkrétní kódy](0.16.md) · [Měření včetně záseku u kufru](../technika/0.16-vykon.md) · [Nové fotky a videa](../grafika-a-zvuk/0.16/README.md).
- Součástí každého dalšího předání je odpovídající zápis do vaultu, kontrola odkazů a při obrazové změně také obnova dotčené galerie. [Pravidla projektu](../../AGENTS.md).

## 2026-12-06 (pozdě v noci) – v0.12-beta „důkazy mění průběh“

- **Pravidla v2** (`N…2-…`): každý spis má teorii, obrat a ověření. Otisk na klíči ukáže držitele z výdejky, vrácení klíče teorii zboří, předávací sešit nebo kontrola tabule ji nahradí. Staré kódy `N…1-…` zmrazené a bajtově stejné (262 ověřeno).
- **Dva záznamy** se společnou poznatelnou událostí (ústředna, relé) a otázkou na směr posunu; 53 z 240 spisů, vždy mění závěr.
- **Krev**: přítomnost × čin. **Příběh**: důvody znovuotevření, původní hypotézy, vztahy; opakovaná mapa = jiný případ.
- **Deník**: filtr Nové, přečteno až po otevření, návrat z originálu k osobě, poznámky k laboratoři, tři časy na ose. **Výsledek**: co přílohy dokazují, otázka po otázce.
- **Oddělený profil** `--profil=` / `--data-dir=` pro testy a slepý test; atomický zápis kariéry.
- Všech 16 kombinací prošlo chůzí až po archiv; Windows export změřen proti 0.11 na RTX 4060 Laptop. Viz [testovací protokol v0.12](../technika/testovaci-protokol-v0-12.md), [předání v0.12](predani-v0-12.md).

## 2026-12-06 (noc) – v0.11-beta „mapa, obtížnost a důkazy“

- **Nový případ = mapa → obtížnost** (Začátečník 6, Vyšetřovatel 8, Specialista 12, Expert 20 jmen) na všech 4 mapách. Nový generátor (kódy `N…`): časová osa první, čtyři mechanismy (synchronizace dvou záznamů, číslo předmětu, otisk na přenosném předmětu, krev), převzatá fakta podle obtížnosti. Staré kódy `S…` beze změny.
- **Případ se ukáže až po vstupu** do mapy (úvodní desky, J). Načítání ukazuje jen pavilon.
- **Krev a otisky** ve třech stavech (pozorováno → porovnáno v laboratoři → úsudek hráče), referenční karty, „Otevřít oba podklady“.
- **Deník pro 20 jmen**: filtr, seskupení (oddělení po soupisu, směny po rozpisu), porovnání dvou osob, připnutí podkladu s důvodem, vrácení vyškrtnutých, zachovaná poloha. Časová osa se zdrojem a přesností + vlastní hypotézy.
- **Archivní přehrávač** (posun, rychlost, zápis času, zvuky textem); vylepšení A–B a druhý pult jako odměna.
- **Protokol podle schématu**: *Koho obviňuješ?*, *Čím*, kde/kdy jen pokud nejsou převzaté. Výsledek se souvislostmi a vysvětlením chyb.
- **Kariéra** s odměnou jednou na pokus (`run_id`), dorovnáním po pádu a zálohou profilu.
- Rozmístění stop se mezi novými případy na mapě mění; validátor s kontrolou záměny jmen. Viz [Nové spisy](../systemy/nove-spisy.md), [testovací protokol v0.11](../technika/testovaci-protokol-v0-11.md), [předání v0.11](predani-v0-11.md).

## 2026-12-06 (večer) – v0.10-beta „dohratelná detektivka“

- **Konec hry přepracován**: terminál už neprozradí příběh, jen ukládá koncept protokolu. Odchod venkovními dveřmi s volbou Zůstat / Upravit protokol / Odložit na později / Odevzdat a odejít. Viz [Závěrečný protokol](../systemy/zaverecny-protokol.md).
- **Vyhodnocení po otázkách** ve 4 stavech s konkrétními podklady, rozhodujícími stopami (s místností a úryvkem) a rekonstrukcí. Krev sama osobu nedoloží; alternativní platné kombinace se uznávají.
- **Archiv pokusů**: stejný kód = nový pokus, výsledek se ukládá a jde znovu otevřít; zápis před smazáním pozice.
- **4 pavilony × 2 půdorysy** (generátor v4), 4 nové varianty, poznávací znaky ve 3D, karty obtížností se snímky. Kódy v3 se otevírají beze změny.
- **Hratelnost ověřená chůzí**: playtest už neteleportuje. Našel a opravilo se: dveře, které hráče vtlačily do kouta (teď se otevírají od hráče), půdorys s kaplí sousedící jen přes roh, uličky zablokované lavicemi a křídlem dveří, stopa na podlaze pod krabicí, když chyběla deska, desky bez přístupu. Nová **kontrola průchodnosti** při stavbě mapy.
- Otevřené dveře se po načtení obnoví otevřené (i úhel).
- Wiki: [návod pro hráče](../hra/navod-pro-hrace.md), [rozuzlení (spoiler)](../hra/pribehy-spoiler.md), [testovací protokol](../technika/testovaci-protokol.md), [slepý test](../technika/slepy-test.md), [předání v0.10](predani-v0-10.md).

## 2026-12-06 – plynulost, bohatší místnosti, wiki

- **Sekání vyřešeno u kořene:** fyzika tiká podle obnovovací frekvence displeje, kamera je interpolovaná, shadery a deník se zahřejí za načítací obrazovkou. Viz [Výkon a optimalizace](../technika/vykon.md).
- **Slučování sítí opraveno**: dřív se kvůli výchozí cestě ke kostře neslučovaly sítě vytvořené kódem. Teď ~3× méně objektů na mapě.
- **Automatické rozlišení (FSR 2)** pro slabší PC, nová volba v Nastavení → Obraz.
- **Spisy už nelevitují**: výška desky se čte z trojúhelníků modelu přímo pod stopou a hledá se holá deska (ne vestavěný pořadač nebo hrnek).
- **Bohatší místnosti**: doplňkový nábytek podle role, výzdoba zdí (hodiny, tabule, nástěnky, obrázky, televize), drobnosti na volných stolech, místa před stopami zůstávají volná.
- **Větší mapy**: místnosti 8,25 m místo 7,5 m.
- **Deník**: přehled na stránce Spis (počitadla, místnosti s ● nalezeno / ○ chybí, stav podezřelých) a *Záznam služby* na časové ose.
- **Modely bez děr**: 40 modelů mělo díly naruby a byly z jedné strany průhledné. Opraveno orientací podle objemu.
- Založena tato **wiki** (Obsidian vault).

## 2026-12-05 – v0.9-beta „Odložené spisy“

- Hra jen o případech, nový název, vlastní složka uložených her s přenosem.
- Kožený vyšetřovací deník ve stylu Phasmophobie, spisová složka, čisté menu a načítání bez doplňujících textů.
- Kontrola prolínání map a oprava rostlin, dveří, předmětů v deskách.

## 2026-12-04 – v0.8-beta „Nový případ“

- Generátor a řešič spisů, 6 rodin × 2 varianty, 4 obtížnosti, 4 dispozice.
- Výslechy, místo svědka, laboratorní terminál, archiv a kódy spisů, přístupnost.

## Do v0.7 – pevný příběh

Průzkum nemocnice a případ pokoje 104 (Josef Novák). Popis v [docs/02-game-design.md](../../docs/02-game-design.md).

Related: [Otevřené úkoly](otevrene-ukoly.md)
