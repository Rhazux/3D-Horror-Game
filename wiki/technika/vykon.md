---
title: Výkon a optimalizace
date: 2026-12-06
tags: [technika, vykon, optimalizace]
aliases: [Optimalizace, Performance, FPS]
---

# Výkon a optimalizace

## 0.18-dev Ledger 05 · High R3 · 15. 12. 2026

V chodbě A se 1% low změnilo z 96,7 na 99,3 FPS. Při otočce za běhu se průměr zvýšil z 121,2 na 125,0 FPS a 1% low z 93,1 na 98,0 FPS. Do 8,33 ms se při otočce vešlo 66,5 % snímků. Cíl stabilních 120–144 FPS zůstává otevřený.

| Místo | Ø FPS R2.1 → R3 | 1% low R2.1 → R3 | P99 R3 (ms) | Maximum R3 (ms) | Do 8,33 ms | Do 6,94 ms |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Nemocnice sv. Anny | 153,0 → 156,7 | 103,2 → 105,1 | 8,97 | 21,93 | 96,8 % | 75,3 % |
| ↳ Chodba A | 126,1 → 131,1 | 96,7 → 99,3 | 9,59 | 10,99 | 81,8 % | 21,9 % |
| ↳ Otočka za běhu | 121,2 → 125,0 | 93,1 → 98,0 | 10,08 | 10,99 | 66,5 % | 5,6 % |
| ↳ Sesterna | 133,6 → 138,5 | 99,6 → 101,3 | 9,35 | 11,94 | 96,4 % | 39,6 % |
| ↳ Dveře v chodbě | 132,2 → 139,2 | 108,7 → 111,8 | 8,64 | 9,84 | 98,3 % | 42,3 % |
| Kaple | 157,3 → 158,4 | 106,0 → 105,7 | 8,73 | 16,23 | 98,3 % | 85,6 % |
| Třídírna | 170,0 → 172,8 | 113,3 → 118,9 | 7,99 | 10,31 | 99,5 % | 96,3 % |
| Kino | 162,4 → 164,8 | 111,1 → 115,7 | 8,05 | 15,65 | 99,3 % | 93,6 % |

R2.1 / 1 — 2364 MHz, 86,3 °C · R3 / 1 — 2360 MHz, 86,4 °C · R2.1 / 2 — 2369 MHz, 86,3 °C · R3 / 2 — 2386 MHz, 85,9 °C · R2.1 / 3 — 2389 MHz, 85,8 °C · R3 / 3 — 2387 MHz, 86,0 °C

Ve starším průchodu kaplí trval snímek 48,308 ms. Hra zrovna zpracovávala chůzi před první interakcí. Při třech nových průchodech trval nejdelší snímek v krocích 755–762 6,948 ms. Původní záznam nestačí k určení přesného místa čekání. [Grafy](../../docs/atlas-0.18/high-r3/index.html)

[[vyvoj/stav-0-18-r3|High R3 · chodba A a kaple]]

## 0.18-dev Ledger 05 · High R2.1 · 15. 12. 2026

[[../vyvoj/stav-0-18-r2|Stav High R2.1]] · [Měření a limity](../../docs/atlas-0.18/high-r2/README.md) · [Časy v chodbě](../../docs/atlas-0.18/high-r2/route.svg)

V chodbě A se průměr změnil z 113,8 na 130,3 FPS a 1% low z 88,7 na 95,3 FPS. Při otočce za běhu dosahuje 1% low 95,2 FPS. Stabilních 120–144 FPS se v nemocnici dosáhnout nepodařilo.

| Mapa nebo úsek | Průměr 05 → R2.1 | 1% low 05 → R2.1 | Podíl R2.1 do 8,33 ms |
|---|---:|---:|---:|
| Nemocnice | 142,4 → 155,2 | 93,4 → 103,8 | 96,7 % |
| Kaple | 140,7 → 157,3 | 98,6 → 106,0 | 98,3 % |
| Třídírna | 155,6 → 170,0 | 107,1 → 113,3 | 99,3 % |
| Kino | 151,1 → 162,4 | 105,1 → 111,1 | 99,0 % |
| Chodba A | 113,8 → 130,3 | 88,7 → 95,3 | 82,3 % |
| Otočka při sprintu | 109,5 → 125,2 | 86,5 → 95,2 | 66,9 % |
| Dveře v chodbě | 118,8 → 137,8 | 94,4 → 110,7 | 98,7 % |
| Sesterna | 120,8 → 136,9 | 88,8 → 101,3 | 96,1 % |

V kapli ve stejném úseku první interakce kleslo maximum ze tří jízd z 27,616 / 25,678 / 18,931 ms v meziverzi R2 na 8,368 / 6,611 / 6,740 ms v R2.1. V první jízdě R2.1 se jinde při chůzi objevil snímek 48,308 ms. Zůstal ve výsledcích.

## 0.18-dev Ledger 05 · 14. 12. 2026

[[../vyvoj/stav-0-18-5|Stav a revize]] · [Časy všech průchodů](../../docs/atlas-0.18/ledger05/README.md) · [Graf chodby a sesterny](../../docs/atlas-0.18/ledger05/route.svg)

Vulkan Forward+, High, 1920 × 1080, RTX 4060 Laptop. Ve třech párech nemocnice dosáhl medián průměrných FPS 137,46, 1% low 90,94 a 0,1% low 79,40. Na 120 FPS se vešlo 79,36 % snímků, na 144 FPS 46,61 %. V chodbě je 1% low 81,54 oproti původním 83,67, v sesterně 88,39 oproti 79,30. Méně volání pro vykreslení nestačilo na pevné minimum při sprintu. Čísla vycházejí z opakovaných průchodů, nikoli z obrazové kontroly při pevném kroku.

Při dalším profilování porovnej okolí kroků 2513, 2600 a 2751. V samostatné diagnostice bylo na GPU vidět přibližně 1,8 ms navíc při posunu SDFGI. Neměnit pokrytí, intenzitu či dosah zdrojů, počet vzorků stínů, rozlišení ani materiály. Zkontrolovat stejné pohledy po každé změně.

### Dodatečná zkouška v chodbě A

Po výběru sestavení proběhly dva další páry na trase `N113-AAA8T-A`. Zkouška měla zrychlit posun mřížky v prostoru bez překážek a paralelně vyhodnotit osm kandidátů při rekonstrukci vyššího rozlišení. Tato varianta není součástí Ledger 05. Všechny čtyři běhy měly stejný PCK. Tabulka uvádí teplotu a takt z úseku chodby A.

| Pořadí | Šablona | MHz | GPU °C | Ø FPS v chodbě | 1% low v chodbě | 1% low celé trasy |
|---|---|---:|---:|---:|---:|---:|
| 1 | Pokus | 2430 | 84,1 | 118,18 | 85,21 | 89,59 |
| 2 | Ledger 05 | 2333 | 86,5 | 115,15 | 86,34 | 93,96 |
| 3 | Ledger 05 | 2268 | 86,5 | 111,23 | 86,30 | 92,33 |
| 4 | Pokus | 2239 | 86,6 | 111,59 | 88,09 | 93,32 |

Změna 1% low v chodbě byla −1,13 FPS v první dvojici a +1,79 FPS ve druhé. Takt se lišil, pořadí výsledku se obrátilo a zlepšení se nepotvrdilo. Tyto čtyři průchody nejsou zahrnuté do tabulky tří dvojic 04 a 05. Identifikátor SHA-256 zkušebního EXE je `38538075e1e414372f1bd0c4b17e9732c8b98076eff69bcde0b696e884809932`.

<!-- history -->

## Historie · Ledger 04 · 14. 12. 2026

[Párová měření a čas jednotlivých snímků](../../docs/atlas-0.18/vykon04.md) · [Odezva ovládání](../../docs/atlas-0.18/odezva04.md) · [Sada pro jiný hardware](../../docs/atlas-0.18/hardware/README.md)

Nativní 1080p High, Windows, jedna RTX 4060 Laptop. Samostatnou řadu starší I porovnávej s exportem 04 v téže relaci. Rozlišení, zdroj, verzi a renderer ověřuj dřív než rozdíly FPS. Nejsou ověřeny jiné stroje.

| Trasa | FPS | 1% low | P99 ms | ≤8,33 ms (%) | max ms |
| --- | --- | --- | --- | --- | --- |
| Nemocnice | 138.67 | 90.36 | 10.31 | 81.25 | 17.361 |
| Kino | 149.2 | 101.69 | 9.08 | 98.05 | 14.859 |
| Třídírna | 154.28 | 104.03 | 8.97 | 98.06 | 14.589 |
| Kaple | 140.24 | 96.61 | 9.47 | 94.85 | 15.981 |
| Služebna | 310.21 | 239.43 | 4.04 | 100.0 | 9.073 |


### Starší záznamy

## 0.16.2-dev · Úseky nálezu a průchody

[Úplná tabulka](../../docs/atlas-0.16.2/vykon.md) · [Data](../../docs/atlas-0.16.2/data/metrics.json) · [[vyvoj/stav-0-16-2|Stav verze]]

Test větších dávek stínů v nemocnici zvýšil počet zpracovaných trojúhelníků v chodbě. Nepřinesl spolehlivou úsporu času, proto zůstalo původní dělení. Nové detaily využívají sloučené statické modely, sdílené textury, materiál s průhlednou maskou, sdílený atlas portrétů a již existující dávkování připínáčků. Měření výjezdů nepotvrdilo souvislých 120 FPS.

## 0.16.1-dev · Interakce

[Časy snímků na High](../../docs/atlas-0.16.1/vykon.md) · Na čtyřech trasách se nejhorší snímek během interakce zkrátil o 40 až 55 %. Rozpočet 8,33 ms pro 120 FPS zůstává překročený. [[vyvoj/stav-0-16-1|Ověření verze]]

## 0.16-dev · Noční služba

[Srovnání stejných tras před a po, 1 % a 0,1 % low, čas snímků a načítání](../../docs/atlas-0.16/vykon.md). Samostatná kontrola otočení v kanceláři zachovává rozlišení i profil map. [[stav-0-16|Stav a limity ověření]].

## 0.14.1-dev · srovnání exe na notebooku

[Časy a postup](../../docs/atlas-0.14.1/VYKON.md) · [Data po snímcích](../../docs/atlas-0.14.1/data/benchmark/)

Členění hal po šesti metrech dovoluje skrýt části za zdí bez odstranění vybavení. Zakrývací plochy jsou ustoupené od okrajů neprůhledných stěn a vynechávají otvory. Kontrola s vypnutou a zapnutou variantou doložila pokles odeslané geometrie. Příprava nových adres přesto trvá o 0,74 až 0,80 s déle oproti předání. Před dalším zásahem sledovat samostatně stavbu místností a první zobrazení.

Doplňkový časovač zaznamenal 93,821 ms ze 100,266 ms v kině a 90,597 ms z 97,985 ms ve třídírně uvnitř přepočtu kolizí testovacího automatu. V distribuční hře tento externí skript není. [Srovnání obou záznamů](../../docs/atlas-0.14.1/VYKON.md).

## Historie měření

Cíl: plynulá hra na jakémkoli PC **při stejném vzhledu**. Hra proto nesnižuje efekty, ale šetří práci, kterou hráč nevidí.

## Co bylo příčinou „sekání“ (6. 12. 2026)

Měření procházkou na RTX 4060 Laptop ukázalo medián 5,7 ms (≈170 FPS) a jen dva záseky. Sekání tedy nebylo nízké FPS, ale **nerovnoměrný pohyb kamery**:

- Pohyb hráče běží ve fyzice 60× za sekundu, displej notebooku kreslí 144 Hz a víc. Bez interpolace se kamera posunula jen každý 2.–3. snímek, takže obraz poskakoval i při vysokém FPS.
- První pohled do nové místnosti a první otevření deníku stály 75–100 ms (sestavení shaderů, rasterizace písem).

## Opatření

| Opatření | Kde | Účinek |
|---|---|---|
| Fyzika tiká stejně rychle jako displej (60–240 Hz) | `game_state.gd → _match_physics_to_display` | plynulý pohyb na 144/165Hz displejích |
| Interpolace fyziky + kamera skládaná v `_process` (poloha z interpolované hlavy, natočení z aktuální myši) | `project.godot`, `player.gd → _sync_cam` | plynulost i při kolísavém FPS, rozhlížení bez zpoždění |
| Zahřátí za načítací obrazovkou: kamera se rozhlédne ve všech místnostech, deník vykreslí všechny záložky | `case_game.gd → _prewarm` | bez záseku při prvním vstupu a prvním otevření deníku |
| **Slučování statických sítí opravdu všude** | `static_batcher.gd` | z ~730 samostatných sítí na ~250 objektů na mapě |
| Materiály s lokálním triplanárním mapováním se při slučování přepnou na světové | `static_batcher.gd → _batch_material` | sloučí se i nábytek |
| Automatické rozlišení: při GPU nad ~15 ms sníží vnitřní rozlišení 3D a dopočítá FSR 2 | `autoload/perf_governor.gd` | 60 FPS i na slabé grafice, UI zůstává ostré |
| Okluze zdmi, útlum stínů od 13 m, obtisky do 22 m | `hospital_level.gd`, `geo.gd` | méně kreslení za zdmi a v dálce |

> [!NOTE]
> Slučování dřív skoro nefungovalo: podmínka `skeleton == NodePath("")` vyřadila každou síť vytvořenou v kódu, protože výchozí hodnota je `".."`. Teď se kontroluje `skin == null`.

## Jak měřit

- **Procházka** (realistická chůze přes všechny dveře + deník): `Odlozene-spisy.exe -- --case-code=S23-AAADL-A --walk` → `%APPDATA%\Odlozene-spisy\benchmark_prochazka.txt`. Zapisuje medián, p95/p99, počet snímků nad 25/50 ms a každý zásek s místem a činností.
- **Stojící trasa**: `--benchmark` → `benchmark_pripad.txt`.
- Během měření je automatické rozlišení vypnuté (`--walk`, `--benchmark`, `--fixed-res`).

## Naměřeno

| Datum | Stroj | Medián | p99 | Záseky > 25 ms |
|---|---|---|---|---|
| 6. 12. 2026 (před úpravami) | RTX 4060 Laptop, 1600×900, vše zapnuto | 5,68 ms | 7,93 ms | 3, nejhorší 100 ms (deník), 77 ms (vestibul) |
| 6. 12. 2026 (v0.9.1, větší a plnější místnosti) | stejný | 5,71 ms | 8,24 ms | během chůze 1 (28 ms), deník 28 ms, nic nad 50 ms |

Related: [Osvětlení a materiály](../grafika-a-zvuk/osvetleni-a-materialy.md), [Stavba mapy spisu](../systemy/stavba-mapy.md), [Testy a kontroly](testy.md)
