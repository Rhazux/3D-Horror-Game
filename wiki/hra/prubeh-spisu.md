---
title: Průběh jednoho spisu
date: 2026-12-06
tags: [hra, gameplay]
aliases: [Herní smyčka]
---

# Průběh jednoho spisu

```mermaid
flowchart LR
  A[Hlavní menu] --> B[Výběr obtížnosti]
  B --> C[Převzetí spisu]
  C --> D[Načítání: stavba nemocnice]
  D --> E[Vyšetřování v nemocnici]
  E <--> F[Vyšetřovací deník J]
  E --> G[Laboratorní terminál]
  G -->|chybný závěr| E
  G -->|správný závěr| H[Uzavření spisu]
  H --> A
```

1. **Hlavní menu**: Pokračovat (rozehraný spis), Nový případ, Archiv spisů, Nastavení, Jas, Autoři, Ukončit.
2. **Výběr obtížnosti** ve [spisové složce](../systemy/menu-a-spisova-slozka.md) a nastavení přístupnosti.
3. **Převzetí spisu**: oběť (polaroid), hlášení služby strojopisem, důvod znovuotevření, otevřená otázka, nákres známých místností. Hlášení jde přehrát.
4. **Načítání**: [generátor](../systemy/generator-a-resic.md) případ ověří a [stavba mapy](../systemy/stavba-mapy.md) postaví nemocnici. Obrazovka ukazuje jen název spisu a průběh.
5. **Vyšetřování**: hráč začíná ve vestibulu čelem ke dveřím první místnosti. Prochází místnosti a pracuje s [důkazy](../systemy/dukazy.md): čte listy, pouští pásky, odebírá vzorky, sedá si na místo svědka a volá přes služební linku.
6. **Deník (J)**: třídí podezřelé, důkazy, časovou osu, souvislosti a výslechy. Viz [vyšetřovací deník](../systemy/vysetrovaci-denik.md).
7. **Terminál v laboratoři**: porovnání vzorků s kartotékou, pak závěrečný protokol (kdo, kde, kdy, proč + přiložené podklady) a podpis.
8. **Uzavření**: vyprávění noci a lidský následek. Spis jde do [archivu](../systemy/ukladani-a-archiv.md).

Chybný závěr nic nemaže. Hra řekne, kterému podkladu odporuje nebo co chybí, a hráč pokračuje.

Related: [Přehled hry](prehled-hry.md), [Napětí a strašidelné situace](../systemy/napeti.md)
