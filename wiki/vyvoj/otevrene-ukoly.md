---
title: Otevřené úkoly
date: 2026-12-06
tags: [vyvoj, todo]
aliases: [TODO]
---

# Otevřené úkoly

## Po exportu 0.14.1-dev

- [ ] Dohledat 7 textur a jednu instanci ObjectDB při ukončení na GPU. Oddělit od úklidu bezgrafických testů.
- [ ] Vyšetřit ojedinělou chybu dummy rendereru N323-AAG6V-A. Opakování prošlo bez této chyby.
- [ ] Změřit cestu k první stopě bez výpočtu trasy ve stejném vlákně, profilovat přípravu vybavení a odzkoušet delší relaci.
- [ ] Ověřit desktop 1440p, samostatné hraní bez znalosti češtiny a poslech skutečným člověkem.

[Podklady a stav](stav-0-14-1.md)

## Dřívější úkoly

- [x] Ověřit plynulost po úpravách z 6. 12. na autorově notebooku – nejhorší zásek ze 100 ms na 28 ms, viz [Výkon a optimalizace](../technika/vykon.md).
- [ ] Ověřit v reálném hraní na 144Hz displeji, že pohyb kamery už neposkakuje (měření procházkou to nezachytí, protože hráče posouvá mimo fyziku).
- [ ] Test se slabší grafikou: jak nízko sjede automatické rozlišení.
- [ ] Testy s hráči pro hypotézy (10 lidí), viz [ideový plán](../../01-ideovy-plan/README.md). Začít [slepým testem](../technika/slepy-test.md).
- [x] v0.10: Windows build spuštěn na notebooku (RTX 4060 Laptop) – běží.
- [ ] v0.10: zopakovat měření se zavřenými programy; medián vyšel 9,7 ms proti 5,7 ms ve v0.9.1 (nečisté srovnání), viz [testovací protokol](../technika/testovaci-protokol.md).
- [ ] v0.10: měření na PC s RTX 5070 Ti / Ryzen 7 9800X3D (neproběhlo).
- [ ] v0.10: drobná prolnutí z auditu (3,6 cm výstava × cedule, 2,7 cm plechovka na ponku, 1,9 cm skříňky × rostlina).
- [ ] v0.10: odhad délky hraní nahradit změřeným časem z hráčských testů.
- [x] v0.11/0.12: Windows build spuštěn a změřen na RTX 4060 Laptop, 0.11 i 0.12 na stejné trase, viz [testovací protokol v0.12](../technika/testovaci-protokol-v0-12.md).
- [ ] v0.12: slepý test s kódem N222-AAAAB-A a `--profil=slepy` (místo N121-AAAAB-A) ; nahradit odhady délky v kartách obtížností.
- [ ] v0.11: připomínka nepřečtených podkladů v deníku pro nové spisy (zatím jen počítadlo na záložce).
- [x] v0.12: synchronizace teď 53 z 240 a vždy mění závěr (dřív 22).
- [x] v0.12: řetěz otisk → výdejka → vrácení → nezávislý zápis je povinný (pravidla v2), viz [důkazy a obrat](../systemy/dukazy-a-obrat.md).
- [ ] Menší otvory na spojích některých modelů (hasicí přístroj, stojan na infuze, dveře) – ověřit, jestli jsou ve hře vidět.
- [ ] Zvážit Jolt Physics: rychlejší fyzika, ale v testu průchodu se jeden předmět nedal zaměřit. Zatím zůstává GodotPhysics.
- [ ] v0.12: jednorázový zásek ~50 ms při prvním otevření 20jmenného deníku, laboratoře se všemi kartami a karet pavilonů – stavět řádky postupně.
- [ ] v0.12: měření na RTX 5070 Ti (neproběhlo).

Related: [Deník vývoje](denik-vyvoje.md)
