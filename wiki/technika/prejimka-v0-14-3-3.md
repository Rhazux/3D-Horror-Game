---
title: Přejímka Windows 0.14.3.3-dev
date: 2026-12-10
tags: [vyvoj, windows, zvuk, testy]
---

# Přístup k rampě a do skladu nářadí

[Windows x64](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/56b0de61017f2057e45f4da7cf94b86c741e32bc/Odlozene-spisy-0.14.3.3-dev-Windows.zip) · [Zdroj 1112ef8](https://github.com/Rhazux/3D-Horror-Game/tree/1112ef885c9e1cdcfb2a600275fc9120ccd4896b) · [Kontrolní součty](../../docs/atlas-0.14.3/data/download-rack.txt)

ZIP má 86 549 885 bajtů. Kontrola CRC i srovnání všech 16 souborů se zdrojem po stažení prošly. SHA-256 `9083b56ca085777556d89f726a042f01090d003e007f383d3d72f81f959f8431`.

## Třídírna

Ve spisu N313-K6DSZ-A přehrazovaly regály obě cesty. V příjmu teď zůstal jeden volně stojící regál ze dvou. Druhý by bránil přístupu. Obsah spisu ani rozmístění důkazů se neměnily. [Pět spisů a 18 tras](../../docs/atlas-0.14.3/data/pruchody-regaly.csv) má po změně 16 přímých přístupů a dva s posunem o 36 cm. Žádná z 18 cest nezůstala neprůchodná. Kontrola používá tvar hráče a otevřené dveře. [Vyšetřování na obrazovce](../../docs/atlas-0.14.3/PRUCHODY.md) proběhlo dříve v N.

## Technická přejímka

- [16 kombinací a kino N223-AD5JS-A](../../docs/atlas-0.14.3/data/matice-pruchody.csv) prošlo s řešičem, 47/47 podložených odpovědí a shodný počet nálezů po novém otevření. Bez chyb a varování. Prošly čtyři kontroly dveří s uložením a obnovením i tři negativní kontroly protokolu.
- Po stažení prošlo dalších 19 kontrol. Pět kontrol rozhraní zahrnuje původní čtyři problematické kódy. Následuje nácvik, sada deseti zvukových událostí, čtyři zkoušky povrchů s celkem 32 kroky, čtyři případy s archivem a čtyři kontroly počasí včetně pozastaveného odpočtu.
- Zdroj v Godotu 4.7.2 prošel kontrolou 262 starých kódů, pokračování, kariéry, 12 historických případů, otevření archivu po restartu, registru osob, atmosféry a otvorů ve stěnách.

## Ověření zvuku

[Časy ve staženém sestavení](../../docs/atlas-0.14.3/data/zvuk-export-r.csv) zachycují první snímek, v němž skript zjistil titulek a běžící přehrávač. Rozdíl byl 0–1 ms. Není to údaj o latenci reproduktorů. V digitálním záznamu první rány za zdí v nemocnici, 13,81 m od hráče, byla špička události −12,9 dBFS během 550 ms od nástupu. Záznam celé série na hlavní sběrnici měl špičku −7,9 dBFS. Oba záznamy jsou stereo 44,1 kHz bez vzorků na digitálním maximu. Ovladač Dummy pod zátěží nezachytil shodnou délku obou stop. Vzájemnou synchronizaci WAV z nich nevyvozujeme. [Poslech před a po](../../docs/atlas-0.14.3/zvuk/POSLECH.html) vychází z dřívějších měření. Lidský poslech chybí.

## Známá závada této revize

Na tabulce Projection Booth v kině zasahuje nástěnka do písma navzdory volné kolizi. Následující oprava vyhrazuje při věšení dekorací prostor i na opačné straně zárubně.
