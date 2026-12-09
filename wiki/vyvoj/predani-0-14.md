---
title: Předání 0.14.0-dev (výjezdová tabule, ovládání, atmosféra)
date: 2026-12-09
tags: [vyvoj, predani, v0-14]
aliases: [Předání Opus 0.14]
---

# Předání 0.14.0-dev

Větev `development/opus-2026-12-09` na GitHubu. Windows sestavení: `D:\Codex\Opus-0.14\Odlozene-spisy-0.14.0-dev-windows.zip` (SHA-256 `c0df13c931270ca9e7ba931b0de5bf70c741b5958e79a90d44c53160d1884d02`), rozbalené ve `D:\Codex\Opus-0.14\build`. Testovací profil: `D:\Codex\Opus-0.14\data-ui` (uživatelský profil, archiv ani rozehraný slot se nepoužily).

## Co se změnilo

- Výjezdový rozkaz se čtyřmi velkými barevnými kartami obtížnosti, detailem podle pravidel v3, souhrnem, přepínači titulků a velkého písma a jediným *Depart*.
- *Continue Case* přímo na tabuli adres; Save & Return → služebna → Continue Case ověřeno na Windows i po restartu hry. Odložení rozehraného spisu při novém odjezdu je chráněné: když archiv nejde zapsat, nic se nenahradí. Pokračování obnoví i odehraný čas.
- Esc vždy o úroveň zpět, mezerník na tabuli nezavírá rozkaz. Esc menu ve spisu i ve služebně v papírovém vzhledu.
- J: bez interního ID osob, Case Overview s *To establish* a *Current lead*, Final Report vypíše chybějící části. Anglické názvy otázek ve výsledku.
- Herní režimy Cold Case / Night Shift odstraněny. Jedna temná atmosféra pro všechny mapy a obtížnosti, viz [atmosféra](../systemy/atmosfera.md).

## Hlášené klikání v J

Diagnostika přímo ve Windows sestavení (dočasná sonda `probe.gd`, po měření vypnutá) ukázala, že kliknutí v pravé horní části obrazovky do okna hry vůbec nedorazila: systém hlásil odchod myši z okna, i když byl kurzor uvnitř. Po posunutí okna fungovalo první kliknutí na záložky hned. Příčinou bylo neviditelné okno jiné aplikace během dálkového ovládání. Hra navíc po uvolnění kurzoru posune ukazatel o pixel zpět, aby Windows ohlásil vstup myši. Pokud se problém objeví při běžném hraní bez dálkového ovládání, je potřeba zjistit, které okno leží nad hrou.

## Omezení a otevřené body

- Graf Graphify se v této relaci nepodařilo obnovit (nástroj není v pracovním prostředí nainstalovaný a nešlo ho stáhnout). Na PC spusť `python tools/graphify/refresh.py` a výsledný `graphify-out/graph.json` přidej do větve.
- Lidský poslech zvukové atmosféry a měření snímků v novém osvětlení na všech mapách nejsou provedené.
- Video průchodu nevzniklo; průběh Save & Return / Continue / restart je v [protokolu](../technika/testovaci-protokol-v0-14.md) a na snímcích.
- Prostorový audit dveří a oken, matice 32 kombinací ve Windows a kino N223-AD5JS-A (nedosažitelná oblast v nočním průchodu) zůstávají z hlavního zadání otevřené.

Related: [Stav práce 0.14](stav-0-14.md), [Snímky 0.14](../grafika-a-zvuk/snimky-v0-14.md), [Deník vývoje](denik-vyvoje.md)
