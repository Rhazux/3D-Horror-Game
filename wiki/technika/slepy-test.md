---
title: Skript slepého testu s kamarádem
date: 2026-12-06
tags: [test, hrac, v0-10]
aliases: [Slepý test, Hráčský test]
---

# Skript slepého testu

Automatické testy ověří, že spis jde dohrát a férově vyhodnotit. Neověří, jestli ho **člověk** pochopí. Na to je tenhle skript – na 45 minut s jedním kamarádem, který hru neviděl.

## Příprava (autor)

- Windows build z `builds/windows/` (rozbalený ZIP), titulky zapnuté.
- Kód spisu: **S14-AAAAC-A** (Začátečník, Prosklená čekárna) – nový případ, ne z archivu.
- Papír na poznámky a stopky. Nahrávání obrazovky jen se souhlasem.

## Co říct testerovi (doslova)

> „Je to detektivka. Nebudu ti nic vysvětlovat ani radit. Mluv nahlas, co si myslíš a co hledáš. Když se zasekneš na pět minut, řekni to.“

## Co sledovat (nezasahovat)

| Čas | Sleduj | Zapiš |
|---|---|---|
| 0–5 min | Najde Nový případ a Začátečníka? Přečte briefing? | kde váhal |
| 5–20 min | Otevře deník (J) sám? Pochopí zamčené dveře a kartu? | kdy poprvé otevřel deník |
| 20–35 min | Najde terminál a koncept protokolu? Přikládá podklady? | co přiložil |
| konec | Najde venkovní dveře? Pochopí čtyři volby? | co zvolil a proč |

## Otázky po hře

1. Co se podle tebe stalo – vlastními slovy, než se podíváš na výsledek?
2. Které hodnocení na výsledku tě překvapilo? Přišlo ti férové?
3. Kde jsi nevěděl, co dál? Pomohla nápověda?
4. Co bys změnil jako první?

## Vyhodnocení

Zapiš do [otevřených úkolů](../vyvoj/otevrene-ukoly.md) každé místo, kde tester váhal déle než 3 minuty, a každý stav na výsledku, který označil za nefér.

Related: [Testovací protokol](testovaci-protokol.md), [Návod pro hráče](../hra/navod-pro-hrace.md)
