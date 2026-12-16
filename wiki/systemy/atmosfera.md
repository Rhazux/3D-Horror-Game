---
title: Jednotná hororová atmosféra
date: 2026-12-16
tags: [system, horor, zvuk, svetlo, v0-14]
aliases: [Atmosféra, DreadAtmosphere, Dread]
---

# Jednotná hororová atmosféra

## 0.19-dev Field 04 · 16. 12. 2026

AP-2 má v soukromém balíčku studiovou a páskovou verzi se shodnými body řeči a ruchů. Místní poslechová pomůcka dovoluje označit začátek a konec nejasného místa. Kontroluj odděleně srozumitelnost vět, identitu mluvčího, překrytí, ruch prostředí a přenos stejného významu do přepisu. Výsledky lidí zůstávají prázdné. [[overeni-field04]]

<!-- history -->

## Historie · před Field 04

## 0.19-dev Field 02 · 16. 12. 2026

Kontrola [historie](../../docs/atlas-0.19/history.md) vzorkuje čtyři klidové události na začátku. Z toho nelze usuzovat na kvalitu celého zvukového průběhu ani prostorový poslech člověkem.

[[vyvoj/stav-0-19|Stav vydání a otevřené kontroly]]

<!-- current-field-02 -->
<!-- history -->

## Historie do 15. 12. 2026

## 0.14.1-dev · okna a předměty

Déšť využívá vlastní souřadnice skutečných tabulí v lomeném ostění kaple. Prosklení dveří je mimo soubor venkovních oken. Blesk vychází z vybraného okenního otvoru. Zvuk dopadu se řídí povrchem a může vzniknout až po uvolnění tělesa. Zmrazení po uklidnění zachová dosaženou polohu a náklon. Mezi událostmi je opět dostupná ozvěna. [Scénář atmosféry](../../src/scripts/events/dread_atmosphere.gd) · [Ukázky s původním zvukem](../../docs/atlas-0.14.1/README.md)

## Výchozí systém

Od 0.14 hráč vybírá jen adresu a obtížnost. Volba *Cold Case / Night Shift* je z tabulí, archivu i výjezdu odstraněná a nic ji nenahrazuje. Všechny čtyři mapy a všechny obtížnosti (6/8/12/20 osob) mají stejný temný charakter. Starší uložení s `field_mode = "night"` se načtou, hodnota se ignoruje. Přenosné zařízení J na elektřině nezávisí.

Kód: `src/scripts/events/dread_atmosphere.gd`, připojený v `case_game.gd` ke každému spisu.

## Světlo

Světlo se vyvažuje **po místnostech**, ne plošným zesvětlením mapy. Pro každou místnost se svítidla rozdělí na funkční, polofunkční (nepravidelné poblikávání s elektrickým praskáním a bzučením) a mrtvá. Každá místnost má aspoň jedno funkční nebo polofunkční svítidlo, žádné svítidlo do 3,5 m od záznamu není mrtvé. Výkon jednoho svítidla je 30–50 % původního (čím víc svítidel v místnosti, tím slabší každé). Okolní výplň 45 %, adaptace oka omezená, baterka odhaluje detaily. Výběr stavů je pro tentýž kód spisu stejný.

Každé světlo svítí ze skutečného svítidla: zářivky (`CeilingLight`) mění světlo i svítící difuzor najednou; světlo bez viditelného modelu dostane kovové stínidlo se žárovkou, jejíž svit sleduje stav světla. Měsíční kužele u oken nejsou svítidla.

Omezené blikání (`calm_motion`): pomalejší změny, nikdy úplná tma, blesk jedním slabším pulzem.

## Bouřka za okny (`storm.gd`)

- Okna se hledají podle skleněných tabulí: okno je tabule, která má na jedné straně budovu a na druhé venek (prosklené vnitřní dveře se nepočítají).
- Za každým oknem prší (částice), po skle stéká voda (shader `rain_glass.gdshader`).
- Blesk: krátké bodové světlo se stíny těsně za okny na zasažené straně u hráče. Do místnosti pronikne jen sklem, rámy, žaluzie i nábytek vrhají stíny; okolní světlo budovy se nemění. Obloha za okny se rozsvítí.
- Hrom zazní opožděně podle vzdálenosti úderu (0,8–5,5 s) z venku za oknem.
- Intervaly jsou nepravidelné: obvykle dlouhé (30 s + exponenciální čekání), někdy druhý úder brzy po prvním.

## Zvuk

Události běží jen při volném pohybu. Střídají se fáze klidu a napětí, jen jedna událost naráz (nepřekrývají se), po výrazné následuje 28–55 s ticha, blízké události mají vlastní dlouhý odstup. Všechny zdroje jsou 3D (`OccludedAudio`: útlum zdí a zavřených dveří) na sběrnici `Dread` s dozvukem podle budovy (kaple velký prostor, třídírna kovová hala, kino tlumené, nemocnice střední).

| Druh | Odkud |
|---|---|
| Potrubí, konstrukce | místnosti 5–26 m, strop |
| Kovové rány, vzdálený pád | vzdálené místnosti 12–40 m |
| Vadná zářivka | skutečné vadné svítidlo do 14 m, současně zabliká |
| Vrzání dveří | skutečné dveře 4–16 m |
| Kroky | za dveřmi, 1–3 kroky podél dveří a ticho |
| Šepot | z chodby za dveřmi 5–16 m |
| Padající tyč, plechovka | skutečné fyzikální těleso, viz níže |
| Leknutí | dveře 2–5 m od hráče, vzácně (5–9 min) |

## Skutečné události

Až dvě železné tyče stojí opřené o zeď vedle dveří (mimo nábytek, jiné dveře a záznamy), plechovka na volné desce. Při události se tyč skutečně převrhne (fyzika), dopadne a odrazí se; každý náraz přehraje vlastní zvuk podle rychlosti dopadu (`bar_hit_1–4`, `can_hit_1–2`). Po dopadu zůstane ležet, hráč jí projde.

## Ozvěny příběhu

Až tři za spis, jen ve fázi napětí, ze středu místnosti, kde bylo tělo **nalezeno** (veřejný údaj ze spisu, ne místo činu): šepot připomínající jméno oběti, tři pomalá zaklepání, odbíjení starých hodin. Neuvádějí jinou osobu, neoznačují místo činu a nezapisují se do spisu. Titulek popisuje zvuk, ne důkaz.

## Ověření

`tests/dread_test.tscn` (všechny čtyři mapy): každý druh zvuku najde věrohodný zdroj, vadná svítidla existují, při pauze se nic nespustí. Snímky ze vstupu do budov: [atmosfera-0-14](../grafika-a-zvuk/media-014/atmosfera-0-14.png). Video z Windows buildu s původním zvukem: viz [Snímky 0.14](../grafika-a-zvuk/snimky-v0-14.md).

Related: [Napětí a strašidelné situace](napeti.md), [Zvuky a hudba](../grafika-a-zvuk/zvuky-a-hudba.md), [Osvětlení a materiály](../grafika-a-zvuk/osvetleni-a-materialy.md)
