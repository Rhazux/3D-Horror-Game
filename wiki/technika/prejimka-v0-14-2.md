---
title: Přejímka Windows 0.14.2-dev
date: 2026-12-10
tags: [vyvoj, windows, testy]
---

# Odložené spisy · přejímka 0.14.2-dev

[Windows x64](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/2975274267797ca0ffeb995f7f32f7d0164d9aaa/Odlozene-spisy-0.14.2-dev-Windows.zip) · [Herní revize 80dc0b6](https://github.com/Rhazux/3D-Horror-Game/commit/80dc0b64b75d205606bd4476cf1dafe5208504d0) · [[stav-0-14-2]] · [[denik-vyvoje]]

Stažení přes GitHub odpovědělo HTTP 200. Všech 82 846 842 bajtů odpovídá lokálnímu ZIPu. CRC a binární porovnání všech 16 rozbalených souborů prošly. SHA-256 `c579782cb96bb9e58e5e011eebae4cf6a5935afe3c89293c740115b8b26afd4e`. [Kontrolní součty EXE a PCK](../../docs/atlas-0.14.2/data/download.txt).

- [Automatické průchody a hledání podle obrazu](../../docs/atlas-0.14.2/PRUCHODY.md) jsou vyhodnocené samostatně. Čtyři rozehrané případy bez řešiče nedospěly k vlastnímu ověřenému obvinění. První nálezy se podařily v nemocnici a kapli. Největší problémy byly v orientaci mezi služebními místnostmi a ve čtení významu papírů na stolech.
- [Geometrie](../../docs/atlas-0.14.2/data/audit.txt) zahrnuje 57 křídel a 61 oken ve čtyřech testovaných dispozicích. Problémy 0. [Atmosféra](../../docs/atlas-0.14.2/data/kontroly/dreadI.txt) prošla včetně odezvy na pád a zabouchnutí.
- [Záznamy a zvuk](../../docs/atlas-0.14.2/ZVUK.md) jsou technicky ověřené. Poslech člověkem nebyl proveden.
- [Výkon](../../docs/atlas-0.14.2/VYKON.md) vychází z dlouhých průchodů s předem nahranými vstupy. Zhoršení některých výsledků není důvodem ke snížení kvality. Další kontrola má izolovat cenu interiérů v kině a dobu sestavení nové mapy.
- Úniky při ukončení se podařilo rozdělit na nenačtený výsledek požadavku na fotografii, nepřipojený panel vzorku a atlas odrazů. [Změna šablony Godotu](../../tools/engine/README.md) zachovává odrazy. Řetězec `Parameter "t" is null` se nepodařilo reprodukovat.

## Další průchod

Začněte úplně čistým profilem. Porovnejte, zda hráč po přečtení spisu rozliší veřejné prostory a provozní křídlo. U pokladny a váhy pozorujte, zda vnímá výzvu E jako rozhodující signál. Další nezávislé hraní má pokračovat bez souřadnic a bez nahlížení do spoilerových protokolů. Nepublikujte osobní profil.
