---
title: Povrchy a zvuk při otočce v chodbě A
date: 2026-12-16
tags: [vyvoj, vykon, v0-19]
aliases: [Field 02 High H]
---

# Povrchy a zvuk při otočce v chodbě A

[[stav-0-19|Stav projektu]] · [[denik-vyvoje|Vývojový deník]] · [[vykon-field-02|Předchozí pokus D]] · [Graf a srovnání obrázků](../../docs/atlas-0.19/opaque/index.html) · [Data a metodika](../../docs/atlas-0.19/opaque/README.md)

> [!important] Závěr
> Vyšší 1% low při otočce v chodbě A se projevilo ve dvou ze tří dvojic. Medián průměrných FPS je o 1,14 nižší. Pro 120 FPS je potřeba snímek do 8,33 ms, pro 144 FPS do 6,94 ms. Podíl snímků do 8,33 ms se v otočce snížil z 84,62 % na 81,63 %.

## Kde se změnil čas snímku

| Trasa | Průměr R5 → H | 1% low R5 → H | H do 8,33 ms | H do 6,94 ms | Nejdelší H |
| --- | ---: | ---: | ---: | ---: | ---: |
| Nemocnice | 161,87 → 163,05 | 112,71 → 114,14 | 98,76 % | 81,46 % | 14,247 ms |
| Otočka v chodbě A | 132,25 → 131,11 | 102,46 → 106,37 | 81,63 % | 17,96 % | 9,969 ms |
| Celá chodba A | 136,93 → 137,51 | 105,59 → 108,35 | 90,79 % | 33,77 % | 9,969 ms |
| Sesterna | 140,68 → 143,48 | 111,28 → 112,48 | 98,81 % | 51,06 % | 9,633 ms |
| Kaple | 163,17 → 163,23 | 120,95 → 125,35 | 99,89 % | 91,45 % | 10,323 ms |
| Blesk v kapli | 142,02 → 144,07 | 124,95 → 125,72 | 100,00 % | 47,92 % | 8,457 ms |
| Třídírna | 178,21 → 178,29 | 132,03 → 136,32 | 99,98 % | 98,66 % | 10,536 ms |
| Kino | 172,07 → 172,50 | 133,18 → 135,53 | 99,97 % | 98,23 % | 9,993 ms |

Mediány tří přehrání každé trasy a varianty v 1920 × 1080 High. Poslední sloupec vybírá nejdelší snímek ze všech tří měření. Takty mezi jednotlivými běhy kolísaly. V číslech zůstává i 14,247 ms při vstupu do deníku v kartotéce ve třetím H. Z jediného snímku nelze určit příčinu.

### Výchozí zdroje a kontrola

- Herní zdroj H je [412eb407](https://github.com/Rhazux/3D-Horror-Game/commit/412eb407d9d286f6baf0b58e433e856326dec1a7). V editoru se změnil [pád rekvizit](../../src/scripts/events/dread_atmosphere.gd). [Patch Godotu](../../tools/engine/field-opaque-weather.patch) je pouze v upravené Windows šabloně. Soukromá zkouška H zůstává vedle předchozího R5. Zástupce a veřejný Ledger 05 se nemění.
- Při pádu se v SDFGI nezapíše přechodná poloha do statického objemu. Kontrola sleduje režim sítě, vrhání stínu a návrat k původnímu stavu. Shader zachovává počet vzorků v obou fázích měkkého stínu.
- Změnu přehrávání prověřilo 1 368 shodných výřezů osmi zvuků. Ve dvou oknech kolem kroků 2553 a 2567 klesly nejvyšší časy snímků ze všech tří běhů z 9,96 a 9,44 ms na 8,23 a 8,39 ms. Bereme vždy dva kroky na každou stranu včetně uvedeného kroku.
- [Kontrola celého balíku](../../tools/latency/field_019_opaque/README.md) · SHA-256 soukromého ZIPu H `c3a32b7e5d61fd5b4ddc978345bff3d167e3beaf927e6dcb9026fc359bcbc790`.

### Co zbývá

V krocích 2511–2513 a 2599–2600 dochází při běhu k dlouhým snímkům s vysokým časem GPU. Pro další rozhodnutí je potřeba oddělit čas nepřímého osvětlení od času neprůhledných povrchů přímo na H. V kartotéce zopakovat otevření deníku v kroku 1575 a rozdělit přípravu stránky od čekání na vykreslení. Změny neměřit společně s ukládáním obrázků.
