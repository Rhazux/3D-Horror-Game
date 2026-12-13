# Stabilita a návrat na služebnu · 0.17-dev I

[Průběh po cyklech](data/stabilityI.csv) · [Výstup Windows](data/stabilityI.txt) · [RAM](data/stabilityI-rss.csv) · [GPU](data/stabilityI-nvidia.csv) · [Ovladač testu](https://github.com/Rhazux/3D-Horror-Game/blob/feccc0adb66b70ecdaa1d3baa86e4a29a65f9774/tools/latency/field_017/extended.gd)

Windows PCK 3b02e5e6. Jeden proces se po 32 výjezdech a návratech ukončil. Čas mezi prvním a posledním odečtem paměti byl 247 sekund. Simulace běžela s pevným krokem. Každý cyklus otevřel listy deníku a pak případ odložil. Tato smyčka neodevzdává 32 protokolů. Samostatná zkouška odevzdání a kariéry používá [39 odlišných případů](data/casesI.csv) v izolovaných profilech. Zpočátku souběžně dobíhala i část technických zkoušek. Průchod slouží ke sledování životnosti zdrojů, srovnání výkonu se měří zvlášť.

| Návrat | Přehrávače | Uzly | Zdroje | Viewporty | GPU MiB | Textury MiB |
|---:|---:|---:|---:|---:|---:|---:|
| 0 | 2 | 1197 | 481 | 3 | 733.5 | 573.2 |
| 1 | 2 | 1203 | 651 | 3 | 1580.8 | 1291.1 |
| 2 | 2 | 1203 | 661 | 3 | 1621.7 | 1331.3 |
| 4 | 2 | 1203 | 666 | 3 | 1639.1 | 1347.3 |
| 8 | 2 | 1203 | 667 | 3 | 1639.2 | 1347.3 |
| 16 | 2 | 1203 | 668 | 3 | 1639.4 | 1347.3 |
| 24 | 2 | 1203 | 668 | 3 | 1639.4 | 1347.3 |
| 32 | 2 | 1203 | 668 | 3 | 1640.9 | 1347.3 |

Předem připravený přenosný přístroj má v kanceláři svůj vlastní vykreslovací cíl. Cena je vidět při porovnání s [předchozí verzí H](data/stability.csv). Ta při posledním návratu hlásila dva viewporty a 1 511,7 MiB. Obě smyčky pracují na prázdném profilu. Při [uzavření během zápisu](data/closeI-run.txt) ovladač vyvolal oznámení o zavření okna v průběhu zápisu JPEG. Snímek šel znovu načíst a byl zapsaný právě jednou. Test neukončuje proces násilně.

Paměť při prvních návštěvách roste s načtenými zdroji. Čísla videopaměti udává engine. Rezidentní paměť procesu se může měnit i vlivem stránkování Windows. Ve výstupu tohoto běhu se neobjevila chyba Vulkanu, fyziky ani skriptů. Nejde o důkaz několikahodinové stability s trvale rostoucím archivem fotografií. Chování ladicí hloubkové mapy popisuje [kontrola zakrytí](vykreslovani.md).

## Displeje a uložení

Kontroly fyzických monitorů, zvětšeného terminálu a 32 dveří zde pocházejí ze sestavení H. Ověření úvodu, start, režim obnovy a smyčka výjezdů se opakovaly na I.

[Oba připojené monitory](data/screenH.txt) pracovaly při DPI 96. Tato zkouška změnila pouze okno izolované hry. Ověřila návrat z druhé obrazovky na bod (0, 0) při rozměru 1920 × 1080. Rozlišení nad fyzickou plochou bylo vyzkoušeno jako rozměr okna. Skutečný displej 4K, vysoké DPI a fyzické Alt+Tab při hraní vyžadují zvláštní ověření.

[Kontrola úvodu](data/welcomeI-run.txt) pokrývá současnou výbavu a titulky. [Velké písmo](data/largeH-run.txt) je samostatný průchod terminálem. [První start](data/startI.txt) a [režim obnovy](data/recoveryI.txt) proběhly v čistém staženém balíčku. Ostatní automatická měření používají přesnou kopii EXE a PCK a zvláštní zaváděcí skript mimo distribuční složku.

Pohyb a stav otevíratelných dveří se ověřoval samostatně na 32 dveřích. [Nemocnice](data/doorH0.txt) · [Kino](data/doorH1.txt) · [Třídírna](data/doorH2.txt) · [Kaple](data/doorH3.txt). Zkouška obnovy kontroluje stranu a otevření po opětovném načtení. Geometrická kontrola bez obrazu používá jemnější krok a [jiný soubor otvorů](data/swingE.txt).
