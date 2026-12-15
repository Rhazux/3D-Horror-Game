---
title: Světlo a plynulost v chodbě A · High R2.1
date: 2026-12-15
tags: [vyvoj, vykon, testy, v0-18]
aliases: [High R2.1, Osvětlení chodby A]
---

# 0.18-dev Ledger 05 · High R2.1

[**Stáhnout hru pro Windows x64**](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/660812740757d0ba120479968f05a60bb044cc22) · [Galerie před a po](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/9ef513f9099fa860cb7d4859deb59b831ebfb3c7)

[[stav-0-18-5|Předchozí Windows sestavení]] · [[denik-vyvoje|Vývojový deník]] · [Měření a limity](../../docs/atlas-0.18/high-r2/README.md) · [Graf a srovnání](../../docs/atlas-0.18/high-r2/index.html)

## Nemocnice sv. Anny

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

Mediány tří jízd každou verzí. 1% low vychází z průměru nejpomalejšího procenta snímků. Hodnota 8,33 ms odpovídá 120 FPS.

![Časy v chodbě](../../docs/atlas-0.18/high-r2/route.svg)

### Párová kontrola po zahřátí

V šesti střídavých jízdách na zahřáté grafice bylo 1% low v chodbě A 86,7 → 93,4 FPS a při otočce 84,1 → 91,9 FPS. Tato měření jsou samostatná. Při průchodu se zapnutými stíny zůstal nejpomalejší úsek pod cílem.

[Párové výsledky](../../docs/atlas-0.18/high-r2/data/pairs/metrics.json) · [Ověření vstupů a časů](../../tools/latency/field_01806/verify.py)

## Co se změnilo

High R2.1 připravuje část nepřímého světla před posunem světelné mřížky. Při změně polohy předmětu se světlo přepočítá. Měkké stíny mají plný počet vzorků. Herní data jsou totožná s Ledger 05. Zdroj vykreslování je [`a062a5577`](https://github.com/Rhazux/3D-Horror-Game/tree/a062a5577148c0c5927e48ba894f9da1f918eea3). [Sestavení rendereru](../../tools/engine/README.md) · [Příprava nepřímého světla](../../tools/engine/sdfgi-predict-strip.patch) · [Filtry stínů](../../tools/engine/soft-shadow-taps.patch) · [Mezipaměť Vulkanu](../../tools/engine/pipeline-threshold.patch)

Předvýpočet využívá nejvýše dvě aktualizace bez nutnosti skutečného posunu mřížky. Zkontroluje plochy, jejich polohu i částice. Při diagnostickém průchodu chodbou bylo možné dvanáctkrát použít obě připravené části, jednou pouze vzdálenosti a třikrát proběhl celý výpočet. Pokud by budoucí obsah upravoval vrcholy, polohy v MultiMesh nebo výřezy materiálů bez změny identity či mezí, doplň zneplatnění mezipaměti.

## Co jsme ověřili

Obě verze prošly na RTX 4060 Laptop třikrát stejnou trasu na každé mapě při 1920 × 1080 High. V dalších třech dvojicích jízd jsme přímo vystřídali obě verze v nemocnici. Zvlášť proběhlo srovnání 24 dvojic záběrů. Po stažení prošla kontrola všech 23 souborů, čtyři automatická vyšetřování s výsledkem 2/2 a archivem, snímek za pohybu, ukládání a zavření při zápisu fotky.

V kapli ve stejném úseku první interakce kleslo maximum ze tří jízd z 27,616 / 25,678 / 18,931 ms v meziverzi R2 na 8,368 / 6,611 / 6,740 ms v R2.1. V první jízdě R2.1 se jinde při chůzi objevil snímek 48,308 ms. Zůstal ve výsledcích.

### Zápis mezipaměti Vulkanu v kapli

V kroku 788 třetí jízdy R2 se prodleva sešla se zápisem mezipaměti o velikosti 33 202 118 bajtů ve 13,144 s. S již uloženou mezipamětí trval nejdelší snímek v krocích 781–802 pouze 6,995 a 6,693 ms. Při zkoušce se zvýšením intervalu na 64 MiB to bylo 6,647 ms i v čistém profilu. Proto má R2.1 tento interval přímo v enginu. V dlouhé relaci se objem může znovu naplnit. Při běžném ukončení se zbývající data zapíšou. Ukládání případů je nezávislé.

U kroku 760 první jízdy R2.1 činil čas GPU 5,479 ms. Důvod delšího intervalu hry v tomto snímku se nepodařilo prokázat. [Měření úseku a kontrolní běhy](../../docs/atlas-0.18/high-r2/data/pipeline.json) · [Příprava osvětlení při diagnostické jízdě](../../docs/atlas-0.18/high-r2/data/sdfgi-check.json)

SHA-256 Windows ZIPu je `1c2994d30d168382fe8633390dded55df44e10f706f68b6e5a4827b8c34f613c`. [Ověření souborů](../../CURRENT.json) · [Trasy a data](../../docs/atlas-0.18/high-r2/data/runs.json) · [Přepočet výsledků](../../tools/latency/field_01806/report.py)

## Další práce

V Godotu otevři `src/project.godot`. F5 spustí služebnu s vykreslováním editoru. Pro měření použij Windows EXE z balíčku High R2.1. Odložené spisy a Shelved Files jsou jedna hra. První mapou zůstává původní nemocnice sv. Anny s kostkovanou recepcí.

Další měření začni v N113-AAA8T-A při otočce mezi kroky 2490 a 2601 a při přechodu k sesterně kolem kroku 2751. Sleduj současně čas GPU, délku celého snímku a pohyb rekvizity. Porovnej nejdřív původní High R2.1 s novou změnou. Používej oddělený profil.

[[../technika/vykon|Výkon]] · [[../technika/testy|Testy]] · [[../technika/graphify|Graphify]]
