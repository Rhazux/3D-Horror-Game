---
title: Odložené spisy 0.15 · výbava a vyšetřování
tags: [vyvoj, hratelnost, testovani]
---

# Výbava a vyšetřování

## Pracovní sestavení 12. prosince

Ve výchozím nastavení jednička vytáhne baterku. Další kapsy obsahují odběrovou tyčinku, štětec, fotoaparát, pinzetu a pásku. F ovládá světlo, Tab otevře přehled a kolečko přepíná nástroje ve stejném pořadí. Vlastní klávesy staršího profilu mají přednost. Ikony vznikly vyfotografováním skutečných modelů v Godotu.

Ruce a nástroje používají perspektivu hráčovy kamery. Baterka osvětluje scénu ze svého předního skla, u zdi se sklopí. U fotoaparátu míří ukazováček na spoušť a u baterky palec na vypínač. Přehled ověření obsahuje i záběry za chůze a v dalších poměrech stran. [Galerie](../../docs/atlas-0.15/README.md)

### První samostatný agentní průchod nemocnicí

Na čistém profilu v kandidátovi s PCK začínajícím `3fafdbf44168cb02` vyřešil testující nemocnici **N113-AAAD8-A** na první obvinění. Našel 12 z 18 záznamů, doložil obě odpovědi a v archivu přečetl výsledek **Closed, 135 XP**. Před odevzdáním sám popsal význam zpětně datovaných fotografií, hlídkové knihy a protokolu o nalezeném majetku. Přiložil šest podkladů. Číselné zkratky v této hráčské relaci odpovídají prvnímu rozložení 0.15. [Výsledek v archivu](../../docs/atlas-0.15/images/case-hospital.jpg)

Testující zaznamenal tři další stisky interakce u dvou překrývajících se dokumentů či po nepřesném namíření, dva kliky při hledání nápovědy a jeden klik z příliš velké vzdálenosti u archivní skříně. Zmínil také chybějící výpis pinzety a pásky na výjezdové tabuli. V aktualizovaném přehledu výbavy lze obě pomůcky vidět a vybrat.

### Ověření ovládání

Windows export rozlišil jednotlivé fyzické klávesy 1–6, oba přehledy a vlastní uložené klávesy. Odběr krve byl ověřen také na starším kódu **N111-AAFRA-A**. Krev, otisk, vlákna i šňůrka přidaly po opakovaném vstupu právě jeden nález. [Logy](../../docs/atlas-0.15/data/)

Předchozí [[stav-0-14-4-7|vydání 0.14.4.7]]. Další výsledky prvních hraní a přejímka společného Windows balíčku jsou rozpracované.
