---
title: Přejímka Windows 0.14.3.2-dev
date: 2026-12-10
tags: [vyvoj, windows, zvuk, testy]
---

# Odložené spisy 0.14.3.2-dev

[Windows x64](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/1dad4d8875a57223256efdd8467bf8e071bc64a2/Odlozene-spisy-0.14.3.2-dev-Windows.zip) · [Zdroj 45834e6](https://github.com/Rhazux/3D-Horror-Game/tree/45834e69504fbbe2ec61ecdc12925825f292a1fe) · [Kontrolní součty](../../docs/atlas-0.14.3/data/download-weather.txt) · [Galerie](../../docs/atlas-0.14.3/README.md)

Soubor `Odlozene-spisy-0.14.3.2-dev-Windows.zip` má 86 549 471 bajtů. SHA-256 `7cd72096463075b5fed2ecc74e4b30893368c37da137e1162c2bd9d2207264e6`. Veřejná kopie má shodných všech 16 souborů, CRC je v pořádku. [Šablona Godotu 4.7.2](../../tools/engine/README.md) se neměnila.

## Testy exportu Q před odesláním

- [Technická matice](../../docs/atlas-0.14.3/data/matice-weather.csv) má 16 kombinací a konkrétní kino N223-AD5JS-A. 47/47 podložených odpovědí, dvojí kontrola počtů včetně archivu. Žádná chyba ani varování v těchto bězích. Řešič zná správné odpovědi. [Rozhodování podle obrazovky](../../docs/atlas-0.14.3/PRUCHODY.md) má vlastní výsledky a přesně uvedené sestavení.
- Čtyři kontroly otevírání dveří z obou stran a směru křídla po obnovení. Samostatně chybný, prázdný a nedostatečně podložený protokol.
- [Deset nahrávek pro poslech](../../docs/atlas-0.14.3/zvuk/POSLECH.html), [osm záznamů měření](../../docs/atlas-0.14.3/zvuk/mereni.csv) a [[zvuky-a-hudba|metoda a omezení]]. Při shodné vzdálenosti 13,81 m v nemocnici vzrostla špička sběrnice prostorových událostí z −42,1 na −12,9 dBFS. Master v témže úseku z −13,8 na −11,1 dBFS. Soubory zachovávají celý mix. Chybí nezávislý poslech člověkem.
- [Kontrola počasí](../../tools/latency/weather_143.gd) na všech adresách prokázala shodu pozice hromu s oknem, pozastavení odpočtu při čtení a jediný zvuk na záblesk. Všechny čtyři mapy jsou bez staré široké šipky. Archivní fotografie kina z K zachycuje i problém s regálem, který řeší již [[prejimka-v0-14-3-1|P]].

## Opakování po stažení z GitHubu

Ve stažené kopii proběhlo 19 kontrol bez chyby nebo varování. Externí ovladače se přidávaly k soukromým testovacím kopiím bez zásahů do EXE nebo PCK. Testovací profil je pro každý běh oddělený.

| Zkouška | Počet | Výsledek |
|---|---:|---|
| Rozhraní a koncept včetně AP-2 | 5 | Žádné selhání v původních čtyřech problémových případech a v N243-AAG6T-A |
| Cvičení ve služebně | 1 | Šestá fáze a návrat ovládání |
| Počasí a směrovky | 4 | Jeden zdroj za oknem, bez hromu během pauzy |
| Kroky při chůzi | 4 | 32 došlapů, správný materiál a bez opakování sousedních vzorků |
| Řízený poslech | 1 | 10 událostí s titulkem a stereo mixem |
| Převzetí, vyhodnocení, archiv | 4 | N123-AAG6M-A 2/2, N213-AAG6Q-A 2/2, N313-AAG6U-A 2/2, N413-AAG6Y-A 3/3 |

Ve zdrojích Q znovu prošly historické kódy, rozehrané i uzavřené případy, 12 starších scénářů, kariéra, archiv po restartu, registr osob, atmosféra a geometrický audit dveří. Výsledky bez grafického výstupu neposuzují snímkovou frekvenci. [Měření výkonu](../../docs/atlas-0.14.3/VYKON.md) uvádí vlastní revize.
