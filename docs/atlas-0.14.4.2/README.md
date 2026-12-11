# Záznamy z terénu · 0.14.4.2-dev

[Windows x64](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/412bf4546332a838790bec26def4bc4cbf32b756/Odlozene-spisy-0.14.4.2-dev-Windows.zip) · [Vývojový zápis](../../wiki/vyvoj/stav-0-14-4-2.md) · [Výsledky případů bez řešení](cases.csv)

## Blackthorn Chapel

[Chůze a výměna čtyř nástrojů](walk.mp4) · [Prudká otočka během odběru](turn.mp4) · [Kontrola pohybu](motion.json)

Záznam pochází z Windows exportu při 1600 × 900. Pohyb běží v pevné simulaci 60 snímků za sekundu. Videa jsou bez střihu a bez zvuku. Řidič testu staví hráče k vybrané stopě před začátkem krátkého záběru. Potom používá herní vstupy, zkouší opakované E i změnu vybavení a zaznamená návrat z deníku.

| Záběr | V ruce | Při odběru |
| --- | --- | --- |
| [Sběrná páska](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/development/astra-0.14.4/docs/atlas-0.14.4.2/lift_tape.mp4) | ![Sběrná páska při chůzi](chapel-lift_tape.jpg) | ![Sběrná páska u stopy](contact-lift_tape.jpg) |
| [Pinzeta](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/development/astra-0.14.4/docs/atlas-0.14.4.2/tweezers.mp4) | ![Pinzeta při chůzi](chapel-tweezers.jpg) | ![Pinzeta u stopy](contact-tweezers.jpg) |
| [Odběrová tyčinka](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/development/astra-0.14.4/docs/atlas-0.14.4.2/sample.mp4) | ![Odběrová tyčinka při chůzi](chapel-sample.jpg) | ![Odběrová tyčinka u stopy](contact-sample.jpg) |
| [Štětec](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/development/astra-0.14.4/docs/atlas-0.14.4.2/print.mp4) | ![Štětec při chůzi](chapel-print.jpg) | ![Štětec u stopy](contact-print.jpg) |

## Nemocnice sv. Anny

Stejný případ N113-AAA8T-A, stejná stanoviště v obou exportech. Výchozí snímky pocházejí z [0.14.4-dev](https://github.com/Rhazux/3D-Horror-Game/tree/ecd5d27). Srovnání zahrnuje i [předchozí úpravu terminálu, sudů a květináče](../atlas-0.14.4.1/README.md). Kamera u podlahy slouží ke kontrole dosednutí židle a kola. Světla v místnosti se během hry mění.

| Pohled | 0.14.4-dev | 0.14.4.2-dev |
| --- | --- | --- |
| Sběrná páska | ![Sběrná páska před úpravou](before-lift_tape.jpg) | ![Sběrná páska po úpravě](after-lift_tape.jpg) |
| Pinzeta | ![Pinzeta před úpravou](before-tweezers.jpg) | ![Pinzeta po úpravě](after-tweezers.jpg) |
| Odběrová tyčinka | ![Odběrová tyčinka před úpravou](before-sample.jpg) | ![Odběrová tyčinka po úpravě](after-sample.jpg) |
| Štětec | ![Štětec před úpravou](before-print.jpg) | ![Štětec po úpravě](after-print.jpg) |
| Laboratoř LS‑3 | ![Laboratoř LS‑3 před úpravou](before-terminal.jpg) | ![Laboratoř LS‑3 po úpravě](after-terminal.jpg) |
| Návrat do knihy | ![Návrat do knihy před úpravou](before-book.jpg) | ![Návrat do knihy po úpravě](after-book.jpg) |
| Převrácená židle | ![Převrácená židle před úpravou](before-chair.jpg) | ![Převrácená židle po úpravě](after-chair.jpg) |
| Kolo vozíku | ![Kolo vozíku před úpravou](before-wheelchair.jpg) | ![Kolo vozíku po úpravě](after-wheelchair.jpg) |
| Průchod kolem sudů | ![Průchod kolem sudů před úpravou](before-drums.jpg) | ![Průchod kolem sudů po úpravě](after-drums.jpg) |
| Květináč u dveří | ![Květináč u dveří před úpravou](before-plant.jpg) | ![Květináč u dveří po úpravě](after-plant.jpg) |

## Zvuk a prostor

[Původní výstup hry ve stereu](hospital.wav) · [Časy a hlasitost](audio.csv). První dva pády začínají v 1,27 a 4,13 s. Následují kov, dveře, kroky, šepot, potrubí, vrzání, světlo a pád rekvizity. Jde o řízenou sekvenci pro poslech.

[Geometrie před opravou spár](geometry-before.txt) · [Po opravě](geometry-after.txt) · [Se sloučenými objekty](geometry-merged.txt) · [Výkon na dvou trasách](performance.csv)

Pro místní interaktivní prohlížení stáhni celou tuto složku a otevři [index.html](index.html).
