---
title: Chodba A a kaple na High
date: 2026-12-16
tags: [vyvoj, vykon, v0-19]
---

# Chodba A a kaple na High

[[stav-0-19|Field 02]] · [[denik-vyvoje|Vývojový deník]] · [Interaktivní měření](../../docs/atlas-0.19/high-r6/index.html) · [Snímky ze stejných míst](../../docs/atlas-0.19/high-r6/README.md)

> [!important] Závěr
> Otočka v chodbě A dál klesá pod 120 FPS. Měření nepotvrdilo soustavné zrychlení. V běžné instalaci zůstává High R5. D je oddělená šablona pro srovnání.

## Jak test proběhl

Celkem dvanáct průchodů na variantu v exportu Field 02 s PCK ze zdroje `1f3ac852`. High v 1920 × 1080 při nativním měřítku, tři nezávislé starty každé mapy pro každý renderer. Vstupy, délka trasy, počet nálezů i aktivní kamera prošly kontrolou. Měření nezahrnuje dohrání celé zápletky. Mediány přes tři běhy a nejdelší snímky D uvádí tabulka.

| Úsek | FPS R5 → D | 1% low R5 → D | D do 8,33 ms | D do 6,94 ms | Nejdelší D |
| --- | ---: | ---: | ---: | ---: | ---: |
| Nemocnice | 163,17 → 165,96 | 113,54 → 116,39 | 99,15 % | 84,89 % | 10,321 ms |
| Otočka v chodbě A | 131,78 → 133,94 | 106,06 → 106,10 | 85,60 % | 28,40 % | 10,040 ms |
| Celá chodba A | 137,53 → 139,83 | 108,11 → 109,32 | 93,75 % | 40,30 % | 10,040 ms |
| Sesterna | 142,22 → 144,90 | 111,82 → 115,43 | 99,21 % | 54,13 % | 9,703 ms |
| Kaple | 164,72 → 168,58 | 120,80 → 125,85 | 99,82 % | 95,64 % | 11,326 ms |
| Blesk v kapli | 143,68 → 148,52 | 125,38 → 133,30 | 100,00 % | 59,18 % | 7,700 ms |
| Třídírna | 179,30 → 178,78 | 134,25 → 134,87 | 99,93 % | 98,47 % | 9,367 ms |
| Kino | 172,83 → 173,23 | 133,27 → 131,64 | 99,92 % | 98,17 % | 11,884 ms |

## Rozhodnutí

Při otočení stojí nejvíc vykreslení neprůhledných povrchů. V kroku 2522 se k němu přidal přepočet mřížky nepřímého světla. V kapli je třeba odlišit přesun mřížky kolem kroku 1169 od výpočtu stínů v krocích 1315–1334. Přímé srovnání na GPU vyřadilo náhradu mezivýsledků R8. Pokus D mění jen část hledání nejbližšího povrchu, zachovává výpočet okluze i vzorkování stínů a potřebuje o 4000 bajtů více sdílené paměti na skupinu. Vliv teploty a frekvence grafiky je u některých měření srovnatelný s rozdílem verzí.

## Zvláštní zkouška s limitem 144 FPS

Jeden další běh D pro každou z hlavních map, mimo matici 24 měření. V otočce vyšel průměr 131,39 FPS a 1% low 102,00 FPS. Kaple měla za celou trasu 143,99 FPS a 1% low 116,88 FPS. Limit nebyl uložen do profilu hráče.

V izolovaném testu klesl čas prvního kroku hledání nejbližšího povrchu z 32,53 na 17,84 µs. Druhý krok naopak vzrostl z 42,20 na 44,55 µs. Úspora v prvním kroku odpovídá jen 0,015 ms při aktualizaci mřížky, která se navíc neprovádí na každém snímku.

Příští měření má smysl zaměřit na práci s materiály v průchodu neprůhledných povrchů a na souběh této práce s aktualizací osvětlení při posunu kamery. Ověřit shodný takt obou běhů před přijetím změny.

[Patche a opakování](../../tools/latency/field_019_r6/README.md) · [Výsledky všech běhů](../../docs/atlas-0.19/high-r6/metrics.json)
