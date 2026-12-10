---
title: Přejímka Windows 0.14.3.7-dev
date: 2026-12-10
tags: [vyvoj, windows, zvuk, testy]
---

# Odložené spisy · Windows 0.14.3.7-dev

[Stáhnout hru](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/fd647069c8d1d5abae9aedcd0b33ee18b39377a2/Odlozene-spisy-0.14.3.7-dev-Windows.zip) · [Revize b276e55](https://github.com/Rhazux/3D-Horror-Game/tree/b276e556d49dc523a0f6cf482dbd3e748a4b9f06) · [Kontrolní součty](../../docs/atlas-0.14.3/data/download-tools.txt) · [Atlas a poslech](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/fdaf5e50fe7f442287c22395cf2cfce32bf429c4/Odlozene-spisy-0.14.3.7-Atlas-a-poslech.zip)

Rozbal celý archiv a ponech EXE a PCK u sebe. ZIP má 86 553 654 bajtů. SHA-256 `bb3f5a2edc259f3567499a54ae9ae04c42de717b458a06781b18856210fe85a8`. Po stažení souhlasilo CRC a obsah všech 16 souborů. [Parametry a původ šablony Godotu](../../tools/engine/README.md).

## Jak dopadlo samostatné hraní

[Testující agent](../../docs/atlas-0.14.3/PRUCHODY.md) ve čtyřech předchozích sestaveních otevřel všechny čtyři výsledky v archivu. V nemocnici doložil jednu ze tří správných odpovědí, v kině, třídírně a kapli po třech ze tří. V těchto případech neprovedl kompletní laboratorní porovnání. Ovládání laboratoře bylo zkoušeno technicky. Nezávislý lidský test ani poslech se neuskutečnily. Snímky při hráčském průchodu kaple ukazují ještě původní nesprávný pokyn k odběru.

## Co následovalo po zkoušce kaple

V U (0.14.3.6, [revize 701f5bd](https://github.com/Rhazux/3D-Horror-Game/tree/701f5bdc5eb5de77cc0d5384492bdbb9dd5444c3)) se opravilo 38 textů. Ověření pokrylo kombinace dvaceti profesí a čtyř budov. [Stažení U](../../docs/atlas-0.14.3/data/download-profiles.txt) a [technická matice U](../../docs/atlas-0.14.3/data/matice-profily.csv). Tato verze ještě zaměňovala pokyn u šňůrky a vláken s odběrem krve.

Ve V se vedle správného pokynu změnil držený nástroj i animace odběru. V kapli N413-AAEDM-A ověřil [test obou nástrojů](../../tools/latency/trace_kit_143.gd) přípravu, druhý stisk, ochranu proti opakování, jednu kartu pro každý nález, převod přes uložená data a přepnutí na tampon a štěteček. Prošel i po stažení. [Snímky](../../docs/atlas-0.14.3/PRUCHODY.md#technická-kontrola-nástrojů-ve-windows--n413-aaedm-a) dokládají zvolený nástroj a kartu. Zkouška používá přímou interakci s objektem z místa vstupu.

## Rozsah kontrol finálního V

- [Matice exportu](../../docs/atlas-0.14.3/data/matice-odbery.csv) zahrnuje všech 16 kombinací a kino N223-AD5JS-A. Řešič v 17 případech doložil všech 47 odpovědí. Po otevření v archivu souhlasily počty nálezů. V protokolech těchto běhů nebyla chyba ani varování.
- Směr dveří při přístupu z obou stran a po uložení a obnovení prošel na čtyřech mapách. Tři samostatné zkoušky odevzdaly chybný, prázdný a nedoložený protokol.
- Zdrojové testy ověřily 262 starších kódů, pokračování, 12 historických spisů, archiv po restartu, registr na 160 případech, atmosféru a stavební otvory. [Test kariéry](../../src/tests/nc_career_test.gd#L70-L78) záměrně poškodí izolovaný JSON. Tři hlášení chyby při jeho čtení byla očekávaná. Obnova ze zálohy a konečná kontrola XP prošly.
- **Po stažení** prošlo 19 kontrol. Pět kontrol rozhraní zahrnuje původní čtyři problematické případy, dále nácvik ve služebně, deset zvukových událostí, 32 došlapů ve čtyřech trasách, čtyři zkoušky počasí s pauzou a čtyři další vyšetřování s archivem (N123-AAG6M-A 2/2, N213-AAG6Q-A 2/2, N313-AAG6U-A 2/2, N413-AAG6Y-A 3/3).
- Navíc proběhl test obou nástrojů a všech 80 návštěv v kartotéce. Po odebrání textu návštěvy a jeho případného zopakování ve výpovědi se [obsah 17 případů v T a V](../../docs/atlas-0.14.3/data/shoda-final.csv) shoduje. Spisy se rekonstruovaly ze stejných kódů. Osobní profily hráče nebyly použity.

## Zvuk v ověřené kopii

U všech deseti řízených událostí byl v [záznamu skriptu](../../docs/atlas-0.14.3/data/zvuk-export-v.csv) čas zjištění běžícího přehrávače stejný jako čas titulku. Za stěnou nemocnice ve vzdálenosti 13,81 m namísto původních −42,1 dBFS dosáhla stopa události během prvních 550 ms od nástupu −12,9 dBFS. V celé sekvenci měl hlavní výstup špičku −8,0 dBFS, bez vzorků na digitálním maximu. Test používá digitální stereo výstup Godotu Dummy 44,1 kHz. Délky záznamů různých sběrnic se mírně liší. Neověřuje zpoždění reproduktorů ani subjektivní srozumitelnost.

[Poslech staršího srovnání](../../docs/atlas-0.14.3/zvuk/POSLECH.html) · [Původ zvuků](../../tools/SOUND-SOURCES.md) · [Výkon a hranice měření](../../docs/atlas-0.14.3/VYKON.md) · [[prejimka-v0-14-3-5|Předchozí opravy dveří a štítků]]

## Offline atlas

Archiv obsahuje 128 původních snímků z různých etap a 10 ukázek zvuku, dvě stránky HTML a tabulku měření. Všech 141 souborů souhlasilo s repozitářem, po stažení také SHA-256 `cbdc86782171222e489123346c072312597e2001ca455daaa573184c9db37199`. Po rozbalení otevři `ATLAS.html`.
