---
title: Důkaz pro každou odpověď · 0.18-dev Ledger 04
date: 2026-12-14
tags: [vyvoj, vydani, testy, v0-18]
aliases: [Ledger 04, Spisy V5]
---

# 0.18-dev Ledger 04 · Důkaz pro každou odpověď

[**Stáhnout hru pro Windows x64**](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/880505adc43cc78646717b8316d7ee9658529d70) · [Galerie před a po](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/4ecadf0530bb731fff60c17a4b8aeb262cc86621) · [Čtyři adresy za 48 sekund](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/4ecadf0530bb731fff60c17a4b8aeb262cc86621/adresy04.mp4)

Ověřený zdroj [`50f49733d9414fccfa9394ecde5492bdb4bf21ac`](https://github.com/Rhazux/3D-Horror-Game/tree/50f49733d9414fccfa9394ecde5492bdb4bf21ac) vychází ze [[stav-0-17|služby I]]. Kód pravidel N??5 přidává tři druhy práce s předmětem. Pořadí událostí, účinnost změny a původ výpovědí se kombinují s dosavadními typy spisů. Vazba pramenů na jednotlivá tvrzení se dochová v archivu. Stará čísla případů vedou do původních pravidel.

## Odběr stopy

Při dotyku upravoval pohyb druhý výpočet zápěstí. Při odběru krve v nemocnici klesl maximální posun za 1/120 s z 56,93 na 6,42 mm. V 04 se dorovnává jen poloha skutečného hrotu, rukojeť a zápěstí se pohybují spolu. [Záznam před změnou a po ní](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/4ecadf0530bb731fff60c17a4b8aeb262cc86621/odbery.mp4) · [Měření všech čtyř úkonů](../../docs/atlas-0.18/odbery.md)

## Výdejna a tabule

[Osm přímých srovnání a rozsah zkoušek](../../docs/atlas-0.18/sluzebna.md) · [Přehled celého prostoru](../../docs/atlas-0.18/images/panels03/panels.jpg) · [Výdejna z boku](../../docs/atlas-0.18/images/panels03/side.jpg)

Ve Field Equipment je v každé ze šesti pozic skutečný model příslušného nástroje. Sada je ve hře vydaná automaticky. Vystavené modely není potřeba před odjezdem brát.

## Zážitek hráče

Na rušném stole se ukáže, kdy lze přepnout výběr pomocí Q. Písemné záznamy se dají přiblížit. V deníku porovnej dvě listiny a pro každou odpověď v protokolu vyber přesně to, čím ji podkládáš. Označení přiloženého pramene samo nepotvrzuje závěr. Cesta zpět do služebny rozlišuje odložení od definitivního odevzdání.

## Jak číst výsledky

- [Technické zkoušky a obrazový deník](../../docs/atlas-0.18/README.md) · [55 spisů v tabulce](../../docs/atlas-0.18/data/cases04.csv) · [Rozmanitost](../../docs/atlas-0.18/generator.md).
- [Modely a místnosti](../../docs/atlas-0.18/vytvarno.md) · [Velikost textu](../../docs/atlas-0.18/pismo.md) · [Otevřené body](../../docs/atlas-0.18/meze.md) · [Původ podkladů](../../docs/atlas-0.18/puvod.md).
- [[../technika/graphify|Souvislosti v grafu]] · [[../technika/export-a-synchronizace|Export]] · [[../technika/testy|Regrese]] · [Prázdný pozorovací list](../../docs/atlas-0.18/pozorovatel.md).
- [Záznam s řešením jednoho případu](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/4ecadf0530bb731fff60c17a4b8aeb262cc86621/pripad04.mp4) obsahuje konečný výběr. Byl předem nacvičen.

## Měření na RTX 4060 Laptop

| Trasa | FPS | 1% low | P99 ms | ≤8,33 ms (%) | max ms |
| --- | --- | --- | --- | --- | --- |
| Nemocnice | 138.67 | 90.36 | 10.31 | 81.25 | 17.361 |
| Kino | 149.2 | 101.69 | 9.08 | 98.05 | 14.859 |
| Třídírna | 154.28 | 104.03 | 8.97 | 98.06 | 14.589 |
| Kaple | 140.24 | 96.61 | 9.47 | 94.85 | 15.981 |
| Služebna | 310.21 | 239.43 | 4.04 | 100.0 | 9.073 |

[Trasy a data po snímcích](../../docs/atlas-0.18/vykon04.md) · [Stabilita a dlouhá relace](../../docs/atlas-0.18/stabilita.md) · [Časování při práci](../../docs/atlas-0.18/odezva04.md)

Dlouhá relace, podrobné měření sazby a soupis modelů se vztahují k 02. Tabule a ovládání výdejny byly ověřené v 03. V 04 se zopakoval průchod 55 kódy, film a měření výkonu. Dobře podloženo 150 ze 150 tvrzení, 1 329 nasbíraných položek. V N135 se při prvním pokusu ozval RendererDummy. Tři opakování a samostatný Vulkan prošly bez této chyby. Obnova z druhého procesu prošla na všech čtyřech adresách. Herní obsah uzavírá zdroj výše. Novější revize předání přidává materiály, graf a testy včetně opravy fyzikální zkoušky vyloučené z exportu. Sestavení Windows `880505adc43cc78646717b8316d7ee9658529d70` a galerie `4ecadf0530bb731fff60c17a4b8aeb262cc86621` mají každé vlastní manifest. Ověření cílové větve vyžaduje čerstvý dotaz po zveřejnění.
