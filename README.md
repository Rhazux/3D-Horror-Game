# Explore Abandoned Hospital

Český detektivní horor z pohledu první osoby. V nemocnici sv. Anny někdo přepsal příběh poslední noci na pokoji 104. Obnov napájení budovy a zjisti, kdo chtěl, aby se převoznímu lístku věřilo víc než pacientovi.

![Hlavní menu hry](docs/images/menu.png)

## Rozcestník

- [Základní informace](#základní-informace)
- [Popis hry](#popis-hry)
- [Ovládání](#ovládání)
- [Spuštění](#spuštění)
- [Technologie](#technologie)
- [Struktura repozitáře](#struktura-repozitáře)
- [Dokumentace](#dokumentace)
  - [01 – Ideový plán hry](01-ideovy-plan/README.md)
  - [Kapitola 1 – Základní koncepce](docs/01-koncepce.md)
  - [Kapitola 2 – Game Design](docs/02-game-design.md)
  - [Kapitola 3 – Grafika](docs/03-grafika.md)
  - [Kapitola 4 – Zvuky](docs/04-zvuky.md)
  - [Kapitola 5 – Hudba](docs/05-hudba.md)
  - [Kapitola 6 – Implementace](docs/06-implementace.md)
  - [Kapitola 7 – Propagace](docs/07-propagace.md)
  - [Kapitola 8 – Finální hra](docs/08-finalni-hra.md)
  - [Kapitola 9 – Závěr](docs/09-zaver.md)
- [Autoři a zdroje](#autoři-a-zdroje)
- [Licence](#licence)

## Základní informace

| Údaj | Hodnota |
| --- | --- |
| Název projektu | Explore Abandoned Hospital |
| Autor | Daniel Verner |
| Rok | 2026 |
| Škola | VOŠ, SPŠ a SOŠ Varnsdorf |
| Žánr | Detektivní horor z pohledu první osoby |
| Počet hráčů | Jeden hráč |
| Cílová platforma | PC – Windows |
| Stav projektu | Kapitola Poslední služba (v0.7-beta) |
| Licence | MIT |

## Popis hry

Na recepci leží lístek, podle něhož Josef Novák v 03:10 opustil pokoj 104. Ústředna z jeho pokoje zaznamenala hovor ještě v 03:17. Rodina má ráno převzít úmrtní spis. Na její žádost strávíš v nemocnici jednu noc, abys zjistil, co se tehdy stalo.

Baterkou prohledáváš dvě oddělení. Za chodu opravuješ proud, sbíráš listiny a vlastní sadou odebíráš dva vzorky krve. Po nahození jističe v sesterně na laboratorním terminálu porovnáš jejich fiktivní profily s kartotékou čtyř lidí. V zápisníku spojíš vždy dva důkazy, které dokládají společný závěr. Případ můžeš podepsat, až když dokážeš vysvětlit poslední místo oběti, původ převozního lístku, motiv a alibi noční směny.

Po zprovoznění východu lze odejít s podepsaným případem nebo vědomě ukončit pátrání s otevřeným spisem. Slepé první průchody nové verze s hráči teprve určí běžnou délku vyšetřování.

| | |
|---|---|
| ![Zápisník případu](docs/images/zapisnik_pripadu.png) | ![Porovnání vzorků na terminálu](docs/images/terminal_vzorky.png) |
| ![Pokoj 104](docs/images/pokoj104_klic.png) | ![Chodba](docs/images/chodba.png) |
| ![Duch](docs/images/duch.png) | ![Márnice](docs/images/marnice.png) |
| ![Operační sál](docs/images/operacni_sal.png) | ![Mapa shora](docs/images/mapa_shora.png) |

![Laboratorní stanice v noční nemocnici](docs/images/laborator_v_noci.png)

## Ovládání

| Klávesa / zařízení | Akce |
| --- | --- |
| W, A, S, D | Pohyb |
| Shift | Běh |
| Myš | Rozhlížení |
| E | Prohlédnout důkaz, odebrat vzorek nebo použít zařízení |
| J | Otevřít nebo zavřít zápisník případu |
| F | Zapnutí a vypnutí baterky |
| Esc | Pozastavení hry a otevření nabídky |

## Spuštění

Ve vydaném balíčku pro Windows x64 rozbal celý ZIP do jedné složky a spusť `Posledni-sluzba.exe`. Herní data `Posledni-sluzba.pck` mají být vedle programu.

Pro spuštění zdrojové verze v editoru použij tento postup.

1. Otevři Godot 4.7.2. V Project Manageru zvol **Import** a vyber `src/project.godot`.
2. Počkej na dokončení prvního importu a stiskni **F5**.
3. V hlavním menu spusť hru. U ovladatelných předmětů se po zamíření objeví výzva.

Modely, textury a herní zvuky jsou již součástí projektu. Jejich zdrojové generátory jsou v `assets-raw/`. Formuláře, panel terminálu a krvavou stopu lze znovu vytvořit příkazem `python assets-raw/graphics/investigation_prints.py` s knihovnou Pillow.

## Technologie

- **Godot 4** – tvorba samotné hry, mapy, osvětlení, zvuků a rozhraní.
- **GDScript** – programování pohybu, interakcí a herních událostí.
- **Blender** – tvorba 3D modelů prostředí, nábytku a předmětů (skriptem v Pythonu).
- **Python** (numpy, scipy, Pillow) – procedurální textury, zvuky a hudba.
- **Git a GitHub** – ukládání verzí projektu a dokumentace.
- **Markdown** – zápis dokumentace.

## Struktura repozitáře

```
3D-Horror-Game/
├── README.md               # tento soubor
├── .gitignore              # ignorované soubory (.godot/, builds/ …)
├── LICENSE                 # licence MIT
├── 01-ideovy-plan/         # ideový plán hry
├── docs/                   # projektová dokumentace (kapitoly 1–9)
│   ├── data/               # herní data a tabulky (CSV)
│   └── images/             # schémata a screenshoty
├── assets-raw/             # zdrojové a pracovní soubory mimo engine
│   ├── blender/            # zdroje modelů nemocnice, ducha a vyšetřovacích rekvizit
│   ├── graphics/           # generátor textur a půdorysu
│   ├── sounds/             # generátor zvuků (a hudby)
│   └── music/              # pracovní verze hudby
├── src/                    # projekt v Godotu
│   ├── scenes/             # scény (menu, hra)
│   ├── scripts/            # skripty GDScript
│   ├── assets/             # finální assety (textury, zvuky, hudba, modely .glb, fonty)
│   └── tests/              # automatický průchod hrou, kontrola prolínání modelů, ukázky
├── promo/                  # propagační materiály (web, bannery, video)
└── builds/                 # lokální exporty
```

## Dokumentace

1. [Ideový plán hry](01-ideovy-plan/README.md)
2. [Základní koncepce](docs/01-koncepce.md)
3. [Game Design](docs/02-game-design.md)
4. [Grafika](docs/03-grafika.md)
5. [Zvuky](docs/04-zvuky.md)
6. [Hudba](docs/05-hudba.md)
7. [Implementace](docs/06-implementace.md)
8. [Propagace](docs/07-propagace.md)
9. [Finální hra](docs/08-finalni-hra.md)
10. [Závěr](docs/09-zaver.md)

## Autoři a zdroje

- **Autor:** Daniel Verner
- **3D modely, textury, zvuky a hudba:** vlastní tvorba (generováno skripty v `assets-raw/`), bez cizích assetů.
- Liberation Sans (Regular, Bold) a Liberation Mono (Regular), verze 2.1.5. © 2010 Google Corporation, © 2012 Red Hat, Inc. [SIL Open Font License 1.1](https://github.com/liberationfonts/liberation-fonts/blob/main/LICENSE)
- Liberation Sans Narrow Bold, verze 1.07.5. © 2010 Oracle and/or its affiliates. [Liberation Fonts License pro větev 1.x](https://github.com/liberationfonts/liberation-1.7-fonts/blob/master/License.txt)
- **Engine:** [Godot Engine](https://godotengine.org/) – licence MIT.

## Licence

Kód projektu má licenci [MIT](LICENSE). Texty licencí písem v balíčku pro Windows jsou v souborech `Licence/Liberation-OFL.txt` a `Licence/Liberation-Narrow.txt`.
