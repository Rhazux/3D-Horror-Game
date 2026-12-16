---
title: Přehled hry
date: 2026-12-06
tags: [hra, koncepce]
aliases: [O hře]
---

# Přehled hry

## 0.19-dev Field 02 · 16. 12. 2026

Základní postup vysvětluje [[hra/navod-pro-hrace]]. V kanceláři otevírá K knihu výbavy. V případu začni přes J, prohlédni rub a porovnej dva nezávislé podklady.

[[vyvoj/stav-0-19|Stav vydání a otevřené kontroly]]

<!-- current-field-02 -->
<!-- history -->

## Historie do 15. 12. 2026

V [[stav-0-17|0.17-dev]] je první adresou původní nemocnice sv. Anny. Vedle ní slouží kino, poštovní třídírna a kaple. Nové případy používají kódy N??4. Číslo směny ani shoda otisku samy nezaručují doložené obvinění. [[navod-pro-hrace|První výjezd bez řešení]]

**Odložené spisy** jsou český detektivní horor z pohledu první osoby pro Windows (Godot 4.7). Hráč je vyšetřovatel oddělení znovuotevřených spisů. Převezme starý nevyřešený případ, vstoupí do opuštěné nemocnice sv. Anny a z fyzických stop, záznamů a výslechů určí:

| Otázka | Příklad odpovědi |
|---|---|
| Kdo | jeden ze 3–6 podezřelých |
| Kde | místnost, kde k činu skutečně došlo |
| Kdy | časový interval (okno) |
| Proč | spor, o který šlo |

Závěr se podepisuje na laboratorním terminálu a musí být doložený aspoň dvěma podklady z různých pramenů. Hra hodnotí jen to, co hráč opravdu našel, takže hádání nefunguje.

## Co hru dělá jinou

- **Každý spis je jiný.** Spisy sestavuje [generátor](../systemy/generator-a-resic.md) a nemocnice se staví pro konkrétní případ ([stavba mapy](../systemy/stavba-mapy.md)).
- **Ověřená řešitelnost.** Vestavěný řešič spis před vydáním vyřeší jen z dosažitelných stop a pustí ho dál, jen když vychází jediné řešení.
- **Rozhraní jako předměty.** Spisová složka, kožený [deník](../systemy/vysetrovaci-denik.md), polaroidy, razítka a CRT terminál.
- **Napětí bez lekaček na každém kroku.** Tma, baterka, zvuk a dvě [strašidelné situace](../systemy/napeti.md) vázané na postup.

## Historie názvu

Do verze 0.8 se projekt jmenoval *Explore Abandoned Hospital* a měl jeden pevný příběh (pokoj 104, Josef Novák). Od verze 0.9 je hra jen o generovaných spisech a jmenuje se Odložené spisy. Podrobně v [deníku vývoje](../vyvoj/denik-vyvoje.md).

Related: [Průběh jednoho spisu](prubeh-spisu.md), [Obtížnosti a obsah knihovny](obtiznosti-a-knihovna.md)
