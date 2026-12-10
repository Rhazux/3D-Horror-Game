---
title: Přejímka Windows 0.14.3.1-dev
date: 2026-12-10
tags: [vyvoj, windows, zvuk, testy]
---

# Odložené spisy 0.14.3.1-dev

[Windows x64](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/344786f880f342cfc4dfc96c229d17cc31a48c21/Odlozene-spisy-0.14.3.1-dev-Windows.zip) · [Zdroj 267fc25](https://github.com/Rhazux/3D-Horror-Game/tree/267fc2547b172d2a8ba195540f00451c50274c4b) · [Kontrolní součty](../../docs/atlas-0.14.3/data/download-audio.txt) · [Poslech](../../docs/atlas-0.14.3/zvuk/POSLECH.html)

Soubor `Odlozene-spisy-0.14.3.1-dev-Windows.zip` má 84 870 039 bajtů. SHA-256 `6bfb572870564eabfb359c9e29b0ee374e8222d86dfb8c8ced937c60f6c3e3c9`. Veřejná kopie stažená z GitHubu má shodných všech 16 souborů včetně EXE, PCK a licencí. Ověřena kontrola CRC. Export P používá stejnou [vlastní šablonu 4.7.2](../../tools/engine/README.md). Každá technická zkouška použila samostatný adresář s daty mimo osobní profil. Ovladače testů nejsou součástí distribuce.

## Co proběhlo v exportu

- [16 kombinací a další kino N223-AD5JS-A](../../docs/atlas-0.14.3/data/matice-audio.csv). Přehrání s interní znalostí spisu dalo 47/47 podložených odpovědí a ověřilo počty po opětovném otevření téhož spisu. V těchto 17 bězích nebyla v logu chyba ani varování. Zvlášť prošel chybný, prázdný a nedostatečně doložený protokol a všechny čtyři kontroly dveří s uložením a návratem.
- [Zrakové paprsky z přístupu ke dveřím](../../docs/atlas-0.14.3/data/cedule.csv). U 244 výskytů cedulek ve služebních místnostech na třech rozšířených adresách prošlo 732 paprsků z výšky 1,63 m. Zkouška z 1,8 m ověřuje kolize na přímém výhledu k levému okraji, středu a pravému okraji. Nelze z ní odvozovat čitelnost písma ze všech úhlů ani pokrytí dekorací bez kolize.
- [[zvuky-a-hudba|Čtyři porovnání před a po]]. Každá nová událost pádu měla u kontrolovaného vstupu zdroj a titulek v témže snímku. V samostatné zkoušce trvající 185 s herního času bez výběru druhu události zazněla zářivka, potrubí a šepot. Tři titulky se shodovaly se spuštěním hráče zvuku. U virtuálního zařízení Dummy se čas vzorků a čas scény rozcházejí. Obsah PCM z této zkoušky trvá 170,06 s.
- Ovladače [zvuk](../../tools/latency/sound_mix_143.gd), [kroky](../../tools/latency/walk_sound_143.gd), [cedulky](../../tools/latency/plates_143.gd) a [AP-2 a protokol](../../tools/latency/field_ui_143.gd) používají kopii Windows sestavení s dočasným autoloadem, `--headless` a samostatným `--data-dir`. Zvuk se měří v reálném čase bez `--fixed-fps`. Vizuální výkon se z těchto testů neurčuje.

## Znovu po stažení

- N123-AAG6M-A (2/2), N213-AAG6Q-A (2/2), N313-AAG6U-A (2/2), N413-AAG6Y-A (3/3). Technický návrat do archivu u jednoho spisu z každé mapy.
- Pět kontrol rozhraní ve čtyřech původních problémových případech a N243-AAG6T-A. Překlady voleb, koncept, přílohy, AP-2 a návrat. Cvičení ve služebně skončilo návratem ovládání.
- Zopakováno 32 kroků a deset vyvolaných zvukových událostí. Kontrolní mix obsahoval stereo PCM bez oříznutých špiček. Všech 15 kontrol stažené kopie skončilo bez hlášené chyby nebo varování.

## Kontroly ve zdrojovém projektu

262 historických kódů, uložení a obnovení, 12 starších případů, 72 nápověd, 24 srovnání, záchrana kariéry, archiv po restartu a registr osob prošly. Zkouška atmosféry proběhla na všech čtyřech mapách a geometrický audit skončil s nulou nálezů.

## Co zůstává oddělené

[Pokusy podle obrazovky](../../docs/atlas-0.14.3/PRUCHODY.md) mají vlastní výsledky. Nezávislé lidské hodnocení a poslech zatím chybí. [Měření výkonu J](../../docs/atlas-0.14.3/VYKON.md) přísluší starší revizi.

V meziverzi M se při N123-AAG6M-A v RendererDummy znovu objevila chyba inicializace textury. P načítá v bezobrazovém režimu fotografie tabule sériově. V grafickém režimu se jejich načítání nezměnilo. Kontrola N123-AAG6M-A prošla v P před i po stažení, příčinu sporadické chyby nelze z těchto opakování definitivně prokázat. Meziverze O s voláním nedostupné metody Rect2 při osazování cedulek neprošla kompilací při spuštění a nebyla vydána. Ve verzi P se testuje prostorový objem AABB.
