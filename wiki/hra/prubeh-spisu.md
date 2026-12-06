---
title: Průběh jednoho spisu
date: 2026-12-06
tags: [hra, gameplay]
aliases: [Herní smyčka]
---

# Průběh jednoho spisu

```mermaid
flowchart LR
  A[Hlavní menu] --> B[Výběr pavilonu]
  B --> C[Převzetí spisu]
  C --> D[Načítání: stavba pavilonu]
  D --> E[Vyšetřování v nemocnici]
  E <--> F[Vyšetřovací deník J]
  E <--> G[Terminál: laboratoř a koncept protokolu]
  E --> H[Venkovní dveře vestibulu]
  H -->|Zůstat / Upravit| E
  H -->|Odložit| A
  H -->|Odevzdat| I[Výsledek a rekonstrukce]
  I --> A
  I --> B
```

1. **Hlavní menu**: Pokračovat (rozehraný spis), Nový případ, Archiv spisů, Nastavení, Jas, Autoři, Ukončit.
2. **Výběr pavilonu** (obtížnosti) ve [spisové složce](../systemy/menu-a-spisova-slozka.md): snímek pavilonu, typický plánek, počty a odhad délky. Viz [pavilony](obtiznosti-a-knihovna.md).
3. **Převzetí spisu**: oběť, hlášení služby, důvod znovuotevření, otevřená otázka a přesný plánek známých místností.
4. **Načítání**: [generátor](../systemy/generator-a-resic.md) případ ověří, [stavba mapy](../systemy/stavba-mapy.md) postaví pavilon a zkontroluje průchodnost.
5. **Vyšetřování**: hráč začíná ve vestibulu. Pracuje s [důkazy](../systemy/dukazy.md), služební linkou a terminálem.
6. **Deník (J)**: podezřelí, důkazy, časová osa, souvislosti, výslechy ([vyšetřovací deník](../systemy/vysetrovaci-denik.md)).
7. **Terminál**: porovnání vzorků a **koncept** závěrečného protokolu – ukládá se, nic neprozradí.
8. **Venkovní dveře**: rozhodnutí Zůstat / Upravit protokol / Odložit na později / Odevzdat a odejít. Podrobně v [závěrečném protokolu](../systemy/zaverecny-protokol.md).
9. **Výsledek**: čtyři otázky ve čtyřech stavech, rozhodující podklady, rekonstrukce, Nový případ nebo menu. Pokus se zapíše do [archivu](../systemy/ukladani-a-archiv.md).

Related: [Přehled hry](prehled-hry.md), [Napětí a strašidelné situace](../systemy/napeti.md)
