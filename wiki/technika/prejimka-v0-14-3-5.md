---
title: Přejímka Windows 0.14.3.5-dev
date: 2026-12-10
tags: [vyvoj, windows, zvuk, testy]
---

# Odložené spisy · Windows 0.14.3.5-dev

[Windows x64](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/0bb4a2b160b59282d81c0ac1d867ffa38b00de1c/Odlozene-spisy-0.14.3.5-dev-Windows.zip) · [Zdroj a0204f4](https://github.com/Rhazux/3D-Horror-Game/tree/a0204f4d16746d2ae022c63f879e1024e3366ba2) · [Kontrolní součty](../../docs/atlas-0.14.3/data/download-final.txt) · [Šablona Godotu 4.7.2](../../tools/engine/README.md)

ZIP má 86 551 126 bajtů. Ve staženém ZIPu prošla kontrola CRC všech 16 souborů i jejich porovnání po bajtech s místním exportem. SHA-256 `49cdc89f30fc3ec0e2a53d06b8272857017bb00359ed9e7501b76bd9e125371f`.

## Co se změnilo oproti předchozímu balíčku

Zachovává [[prejimka-v0-14-3-3|opravu průchodů třídírnou]]. Při zavěšování vybavení na stěny jsou vyhrazené obě možné polohy cedulky. Baterka využívá existující kontrolu vzdálenosti od zdi. Když střed kuželu dopadne na blízkou tabulku v přestavěných prostorách, plynule se ztlumí. [Přímý a boční pohled v kině a dva průchody třídírnou](../../docs/atlas-0.14.3/PRUCHODY.md#kontrola-ze-stejných-míst--samostatná-technická-zkouška). Verze 0.14.3.4 byla místní mezikrok.

## Technická kontrola před odesláním

- [Matice 17 vyšetřování](../../docs/atlas-0.14.3/data/matice-final.csv) zahrnuje čtyři mapy na čtyřech obtížnostech a kino N223-AD5JS-A. Řešič doložil 47 ze 47 odpovědí. Po otevření v archivu souhlasily počty nálezů. Bez hlášených chyb a varování. Samostatná [hra podle obrazovky](../../docs/atlas-0.14.3/PRUCHODY.md) má vlastní popis a revize.
- Čtyři mapy prošly kontrolou směru otevírání dveří po uložení a obnovení. Kontrola úmyslně chybného, prázdného a nedostatečně doloženého protokolu potvrdila, že se liší správnost a doložení.
- V projektu prošlo 262 starých kódů, pokračování, 12 historických případů, kariéra, znovuotevření historického archivu po restartu, registr osob na 160 případech a atmosféra. Kontrola stavebních otvorů v meziverzi S překročila 450 sekund. Zopakovaný audit finálního T s delším limitem skončil s výsledkem `PROBLEMS 0`.

## Co bylo ověřeno po stažení z GitHubu

Na oddělených profilech s externími testovacími skripty prošlo všech 19 kontrol. ZIP se zákaznickou hrou žádné testovací nastavení neobsahuje.

| Zkouška | Počet | Výsledek |
|---|---:|---|
| [Rozhraní a AP-2](../../tools/latency/field_ui_143.gd) | 5 | Čtyři původní problematické případy a kontrolní spis. Žádné selhání. |
| [Zaučení](../../tools/latency/practice_143.gd) | 1 | Šest kroků a zavření cvičení. |
| [Zvukové události](../../tools/latency/sound_mix_143.gd) | 1 | Deset titulků a deset spuštěných událostí. |
| [Došlapy](../../tools/latency/walk_sound_143.gd) | 4 | Osm na každé mapě. Souhlas povrchů bez okamžitého opakování. |
| Případy s návratem do archivu | 4 | N123-AAG6M-A 2/2, N213-AAG6Q-A 2/2, N313-AAG6U-A 2/2 a N413-AAG6Y-A 3/3. |
| [Počasí](../../tools/latency/weather_143.gd) | 4 | Zvuk z příslušného okna, pauza při čtení a jediný hrom po záblesku. |

## Když se objeví titulek o pádu

Na recepci nemocnice za zdí ve vzdálenosti 13,81 m dosáhla první rána ve stažené hře −12,9 dBFS na sběrnici událostí v prvních 550 ms od nástupu. Původní měření stejného místa bylo −42,1 dBFS. [Dřívější srovnání](../../docs/atlas-0.14.3/zvuk/mereni.csv) · [Deset ukázek](../../docs/atlas-0.14.3/zvuk/POSLECH.html) · [Časování ve staženém T](../../docs/atlas-0.14.3/data/zvuk-export-t.csv).

Čas titulku a zjištění běžícího přehrávače se v měřicím skriptu lišil o 0 až 1 ms. Celá série na hlavní sběrnici měla špičku −7,9 dBFS, bez vzorků na digitálním maximu. Jde o řízený záznam přes ovladač Dummy ve stereu 44,1 kHz. Oba současně nahrávané proudy mají při zatížení různou délku. Nejde o měření zpoždění zvukové karty ani lidský poslech. [[zvuky-a-hudba|Původ a zpracování zvuků]].
