---
title: Otevřené úkoly
date: 2026-12-06
tags: [vyvoj, todo]
aliases: [TODO]
---

# Otevřené úkoly

- [x] Ověřit plynulost po úpravách z 6. 12. na autorově notebooku – nejhorší zásek ze 100 ms na 28 ms, viz [Výkon a optimalizace](../technika/vykon.md).
- [ ] Ověřit v reálném hraní na 144Hz displeji, že pohyb kamery už neposkakuje (měření procházkou to nezachytí, protože hráče posouvá mimo fyziku).
- [ ] Test se slabší grafikou: jak nízko sjede automatické rozlišení.
- [ ] Testy s hráči pro hypotézy (10 lidí), viz [ideový plán](../../01-ideovy-plan/README.md). Začít [slepým testem](../technika/slepy-test.md).
- [x] v0.10: Windows build spuštěn na notebooku (RTX 4060 Laptop) – běží.
- [ ] v0.10: zopakovat měření se zavřenými programy; medián vyšel 9,7 ms proti 5,7 ms ve v0.9.1 (nečisté srovnání), viz [testovací protokol](../technika/testovaci-protokol.md).
- [ ] v0.10: měření na PC s RTX 5070 Ti / Ryzen 7 9800X3D (neproběhlo).
- [ ] v0.10: drobná prolnutí z auditu (3,6 cm výstava × cedule, 2,7 cm plechovka na ponku, 1,9 cm skříňky × rostlina).
- [ ] v0.10: odhad délky hraní nahradit změřeným časem z hráčských testů.
- [ ] v0.11: spustit Windows build na notebooku a změřit plynulost (v0.11 zatím neběžela na GPU).
- [ ] v0.11: slepý test s kódem N121-AAAAB-A a čistým profilem; nahradit odhady délky v kartách obtížností.
- [ ] v0.11: připomínka nepřečtených podkladů v deníku pro nové spisy (zatím jen počítadlo na záložce).
- [ ] v0.11: synchronizace dvou záznamů se generuje méně často (22 z 240) než ostatní mechanismy – zvážit vyvážení.
- [ ] v0.11: u otisku stačí k doložení alibi ostatních; řetěz otisk → výdejka → vrácení je zatím vysvětlení pasti, ne povinný krok.
- [ ] Menší otvory na spojích některých modelů (hasicí přístroj, stojan na infuze, dveře) – ověřit, jestli jsou ve hře vidět.
- [ ] Zvážit Jolt Physics: rychlejší fyzika, ale v testu průchodu se jeden předmět nedal zaměřit. Zatím zůstává GodotPhysics.

Related: [Deník vývoje](denik-vyvoje.md)
