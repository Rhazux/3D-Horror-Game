# Odložené spisy · 0.15.1-dev

[Stáhnout hru pro Windows x64](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/896994a6a707d8ca7113a42f97f08f96c78b8173/Odlozene-spisy-0.15.1-dev-Windows.zip) · [Návod pro hráče](../../wiki/hra/navod-pro-hrace.md) · [Otevřít místní galerii](index.html) · [Výsledky měření](vykon.md)

![Při míření na spis v chodbě A se zobrazí jeho skutečný název](images/hospital-first.jpg)

### Na co se zaměřit v prvních deseti minutách

1. **Služebna.** Mezerník přitáhne tabuli. Klávesou J můžeš nejdřív projít krátký nácvik u stolu.
2. **První stopa.** Podívej se, kterou místnost zmiňuje spis. Na stole hledej záložku. Při zamíření porovnej název vedle E se zadáním. Z dálky se zobrazí výzva popojít.
3. **První hypotéza.** V J otevři Evidence → To analyse. Next check tě dovede ke konkrétnímu porovnání. V People zapni nebo zase vypni znak. Shoda může být náhoda, dokud ji nedokážeš vztáhnout k okamžiku události.
4. **První obvinění.** V protokolu zkontroluj zdroje, jejich datum a alibi. Odchodem přes východ spis odevzdáš. Uložení na později je samostatná volba.

| Služebna | Výběr mapy |
|---|---|
| ![Služebna](images/office.jpg) | ![Mapa](images/boards.jpg) |

| 0.15.0 | 0.15.1 |
|---|---|
| ![Původní lišta](images/before-slot-1.jpg) | ![Nová lišta](images/slot-1.jpg) |
| ![Původní štětec](images/before-slot-3.jpg) | ![Nový výběr štětce](images/slot-3.jpg) |
| ![Dřívější úchop fotoaparátu](../atlas-0.15/images/after-camera.jpg) | ![Fotoaparát v nižší poloze](images/camera.jpg) |

### Vybavení

Při přepnutí se štítek i zvýraznění posunou do zvolené kapsy. Po 2,4 sekundách zmizí delší nápověda. V nastavení můžeš zvolit ztlumení lišty. Na místním disku otevři soubor **index.html** pro posuvné porovnání snímků ze stejné pozice v obou verzích.

| [1 · Baterka](images/slot-1.jpg) | [2 · Tyčinka](images/slot-2.jpg) | [3 · Štětec](images/slot-3.jpg) |
|---|---|---|
| [4 · Fotoaparát](images/slot-4.jpg) | [5 · Pinzeta](images/slot-5.jpg) | [6 · Páska](images/slot-6.jpg) |

[Tab při 1024 × 768](images/open-1024x768.jpg) · [1280 × 720](images/open-tray.jpg) · [1920 × 1080](images/open-1920x1080.jpg) · [Baterka u stěny v širokém okně](images/wall-1600x720.jpg)

**Záznamy odběrů v reálné scéně** zachycují každý po 89 snímcích při pevném kroku 60 Hz. [Krev](video/sample.mp4) · [Otisk](video/print.mp4) · [Šňůra](video/tweezers.mp4) · [Vlákna](video/lift_tape.mp4)

### Kde začalo pátrání

| První stůl v sakristii | Zápisník u promítacího vybavení |
|---|---|
| ![Kaple](images/chapel-first.jpg) | ![Kino](images/cinema-first.jpg) |

![Příručka a mapa třídírny](images/sorting-plan.jpg)

Nemocnice a třídírna jsou zopakované vstupy z dřívějšího pozorování ve finálním exportu. Snímky kaple a kina pocházejí přímo ze samostatného hraní finálního balíčku.

### Kontroly

- [17 technických průchodů](data/matrix.json) pokrývá čtyři adresy na čtyřech obtížnostech a zvlášť kino N223-AD5JS-A. Tento test používá interní řešič. Měření výkonu i nezávislé hraní běží odděleně.
- [Zaměření a překážky](data/target.txt) · [Zavřené sklo](data/glass.txt) · [Dveře, okna a otvory](data/doors.txt) · [Polohy rukávu](data/sleeve.txt) · [Úchopy a optická osa](data/torch.txt).
- [Uložit a pokračovat](data/continue.txt) · [Nácvik](data/practice.txt) · [Protokol](data/report.txt) · [Ovládání včetně vlastního nastavení](data/oldslots.txt).
- Samostatné kontroly zdrojů v Godotu 4.7.2 ověřily [118 podmínek knihy a map](data/book.txt), [262 historických kódů](data/nc_v1_codes_test.txt), [20 stálých osob ve 160 případech](data/nc_v3_registry_test.txt), [archiv po restartu](data/legacy_archive_restart.txt), [vzácné výsledky](data/legacy_outcomes.txt) a [obnovu kariéry](data/nc_career_test.txt). Poslední test úmyslně načítá i porušený JSON.
- [Obsah a otisky ZIPu](package.json) · [Vývojový deník](../../wiki/vyvoj/denik-vyvoje.md). Uložené hry a osobní profily nejsou součástí balíčku.

### Záznam s řešením

**Pozor na vyzrazení příběhu kaple a kina.** [Celé vyšetřování v kapli se zvukem](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/f2795817948ed73f0f423a62109a745ed127f8f0/Odlozene-spisy-0.15.1-Blackthorn-Chapel.mp4) · [Údaje o filmu](data/film.json) · [Pozorování z obou vyšetřování](prvni-hrani.md) · [Kontrola důkazního omylu v kině](data/return-slip-spoilers.txt)
