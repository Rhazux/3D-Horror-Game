# Odložené spisy · čtyři výjezdy

[Windows x64 · 0.14.1-dev](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/5d3879151ffe210a662bb763b09d36601f1e60f8/Odlozene-spisy-0.14.1-dev-Windows.zip) · [Herní zdroje](https://github.com/Rhazux/3D-Horror-Game/tree/22e21f775cddc2940248d0bd9420ad50d1c40632) · [Ověření stažení](data/download.txt)

SHA-256 `e8307b6c3d87edbd118cc9e6963081a7b7be565557e414e5065caa7b53e42e03`

**Prohlížení offline** — po rozbalení celé složky otevři [ATLAS.html](ATLAS.html) v prohlížeči. Pod snímkem rozbal starší stav. Kliknutí zvětší fotografii, šipky přecházejí mezi snímky. Na GitHubu lze přímo otevřít jednotlivé složky, obrázky a záznamy. Videa obsahují blesky a náhlé zvuky.

[Protokol případů](PRUCHODY.md) · [Výkon](VYKON.md) · [Reprodukce](REPRODUKCE.md) · [Služebna](sluzebna/) · [Dveře a okna](kontrola/) · [Řezy zárubněmi](prurezy/)

| Místo | Pracoviště ve hře | Prohlídka s herním zvukem |
|---|---|---|
| ![Recepce](mapy/nemocnice.jpg) | **St. Anne’s Hospital** · 15 místností. Od pultu do chodby A, k vybavení pokoje 104 a dále na operační trakt. [Lůžko](po/0-r104-bed.jpg) | [Nemocnice](video/nemocnice.mp4) |
| ![Krov](mapy/kaple.jpg) | **Blackthorn Chapel** · 15 místností. Zpěvníky, vybavení sboru, svíce, ostění lomených oken a déšť. [Blesk](po/3-flash.jpg) | [Kaple](video/kaple.mp4) |
| ![Hala](mapy/tridirna.jpg) | **North Quay Sorting Office** · 15 místností. Výdejní místo, třídění zásilek, reklamace, přeprava a rampa. [Přepážka](po/2-counter-station.jpg) | [Třídírna](video/tridirna.mp4) |
| ![Kino](mapy/kino.jpg) | **Greywick Picture House** · 16 místností. Pokladna, čalouněné řady, promítání a sklad kopií. [Filmové kopie](po/1-cans-station.jpg) | [Kino](video/kino.mp4) |

## Jak číst snímky

Srovnání má 185 párových kamer včetně dvou pohledů na lomená okna. Souřadnice a orientace jsou v souborech [před](data/pred-kamera.json) a [po](data/po-kamera.json). Jde o společná stanoviště v 1600 × 900 při FOV 75°. Rozdíly v načasování bouřky a blikání nemusejí pocházet ze změny materiálu. Zachovány jsou i pohledy s překážkou. V pokoji 104 do dvou pohledů zasahuje závěs, u stanoviště 2-V je v popředí police. Doplňující detaily jsou u dané místnosti.

- [185 původních snímků](pred/) a [280 současných pohledů](po/) zahrnuje protizáběry, přiblížení vybavení a doplňkové kamery. Současná hra používá [tyto čtyři fotografie](mapy/) na korkové nástěnce i při načítání.
- [93 diagnostických sad](kontrola/) používá kontrolní světlo. [57 průřezů](prurezy/) a [výstup testu](data/audit.txt) ukazují technické osazení. Pro posouzení atmosféry otevři herní snímky a [sekvence událostí](pohyb/).
- Čtyři záznamy Windows exportu mají 30 snímků za sekundu, H.264 a původní stereofonní zvuk hry v AAC 48 kHz. Scénář vede postavu několik metrů, otevírá J a přemisťuje ji mezi kontrolními místy. Události se spouštějí řízeně. Tyto prohlídky nepředstavují nepřerušené lidské vyšetřování.
