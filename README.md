# Explore Abandoned Hospital

Český detektivní horor z pohledu první osoby. Převezmi spis, vstup do opuštěné nemocnice postavené právě pro tuto vraždu a z dokumentů, fotografií, záznamů, vzorků a výpovědí zjisti, co se tu kdysi v noci stalo. Každý **Nový případ** je jiný a vše, co zjistíš, se zapisuje do koženého vyšetřovacího deníku: podezřelí s fotografiemi a razítky, důkazy, časová osa, souvislosti a výslechy.

![Hlavní menu hry](docs/images/menu_v09.jpg)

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
| Stav projektu | Případy s vyšetřovacím deníkem (v0.9-beta) |
| Licence | MIT |

## Popis hry

Hra je postavená výhradně na vyšetřování případů.

**Nový případ.** Vybereš jednu ze čtyř obtížností – Začátečník, Vyšetřovatel, Specialista, Expert – a převezmeš nový vyšetřovací spis. Hra ho nejdřív sestaví a sama zkusí vyřešit jen z toho, co půjde ve světě najít; spis přijme, jen když vychází jediné správné řešení. Pak postaví nemocnici v jedné ze čtyř dispozic s místnostmi zařízenými podle příběhu. Baterkou prohledáváš recepci, místo ohledání, sesternu, laboratoř a podle obtížnosti i archiv, technické zázemí a konzultační sál. Obracíš listy, pouštíš záznamy, odebíráš vzorek, sedneš si na místo svědka a sám ověříš, co odtud mohl vidět, přes služební linku vyslýcháš pamětníky a předkládáš jim nalezené podklady. Na laboratorním terminálu podepíšeš závěr: kdo, kde, kdy a o jaký spor šlo – doložený aspoň dvěma podklady z různých pramenů. Další spis bude jiná vražda: knihovna má **6 rodin × 2 dějové varianty × 3 dispozice × 4 obtížnosti** (144 ověřených kombinací) a hra hlídá, aby se po sobě nešly stejné.

**Vyšetřovací deník (klávesa J).** Kožená kniha se dvěma stránkami a barevnými záložkami: *Spis* (oběť, hlášení, otevřená otázka, nápovědy), *Podezřelí* (polaroidy, razítka PODEZŘELÝ / VYLOUČEN, výpovědi a podklady, kde je kdo zmíněn), *Důkazy* (karty s ikonami, filtr podle místností, razítko NOVÉ, list k obrácení a vlastní poznámka), *Časová osa*, *Souvislosti* a *Výslech*. Závěr se podepisuje na zeleném CRT terminálu v laboratoři.

| | |
|---|---|
| ![Volba obtížnosti](docs/images/v09_obtiznost.jpg) | ![Převzetí spisu](docs/images/v09_prevzeti_spisu.jpg) |
| ![Vstup do nemocnice](docs/images/v08_vstup.jpg) | ![Deník – podezřelí](docs/images/v09_podezreli.jpg) |
| ![Deník – důkazy](docs/images/v09_dukazy.jpg) | ![Deník – časová osa](docs/images/v09_osa.jpg) |
| ![Laboratorní terminál – závěr](docs/images/v09_terminal.jpg) | ![Výslech přes služební linku](docs/images/v09_vyslech.jpg) |

## Ovládání

| Klávesa / zařízení | Akce |
| --- | --- |
| W, A, S, D | Pohyb |
| Shift | Běh |
| Myš | Rozhlížení |
| E | Prohlédnout důkaz, odebrat vzorek nebo použít zařízení |
| J | Otevřít nebo zavřít zápisník případu (stopy, osoby, časová osa, souvislosti, nápověda) |
| F | Zapnutí a vypnutí baterky |
| Esc | Pozastavení hry, zavření zápisníku, vstání z místa svědka |

## Spuštění

Ve vydaném balíčku pro Windows x64 (`Posledni-sluzba-0.9-beta-windows-x64.zip`, GitHub Releases) rozbal celý ZIP do jedné složky a spusť `Posledni-sluzba.exe`. Herní data `Posledni-sluzba.pck` mají být vedle programu. Ověřeno na Windows 11 (RTX 4060 Laptop: medián 6,9 ms na snímek, žádný snímek nad 33 ms – [měření](docs/08-finalni-hra.md#výkon)).

Pro spuštění zdrojové verze v editoru použij tento postup.

1. Otevři Godot 4.7.2. V Project Manageru zvol **Import** a vyber `src/project.godot`.
2. Počkej na dokončení prvního importu a stiskni **F5**.
3. V hlavním menu zvol **Nový případ**. U ovladatelných předmětů se po zamíření objeví výzva, co ruka udělá.

Rozehraný spis se ukládá průběžně (`%APPDATA%/Godot/app_userdata/Explore Abandoned Hospital/`). **Pokračovat** v menu otevře přesně uložený průchod, **Archiv spisů** drží odložené a uzavřené spisy a umí spis znovu otevřít podle kódu.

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
│   ├── scripts/cases/      # Nový případ: knihovna, generátor + řešič, mapa, zápisník
│   └── tests/              # automatický průchod hrou, generátor, průchod případem, kontrola prolínání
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
7. [Implementace](docs/06-implementace.md) · [protokol testů 0.8](docs/data/testy-0.8.md) · [pokrytí knihovny případů](docs/data/pokryti_pripadu.csv)
8. [Propagace](docs/07-propagace.md)
9. [Finální hra](docs/08-finalni-hra.md)
10. [Závěr](docs/09-zaver.md)

## Autoři a zdroje

- **Autor:** Daniel Verner
- **3D modely, textury, zvuky a hudba:** vlastní tvorba (generováno skripty v `assets-raw/`), bez cizích assetů.
- Liberation Sans (Regular, Bold) a Liberation Mono (Regular), verze 2.1.5. © 2010 Google Corporation, © 2012 Red Hat, Inc. [SIL Open Font License 1.1](https://github.com/liberationfonts/liberation-fonts/blob/main/LICENSE)
- Liberation Sans Narrow Bold, verze 1.07.5. © 2010 Oracle and/or its affiliates. [Liberation Fonts License pro větev 1.x](https://github.com/liberationfonts/liberation-1.7-fonts/blob/master/License.txt)
- Anton (Vernon Adams), Crimson Text (Sebastian Kosch) – [SIL Open Font License 1.1](src/assets/fonts/licence/)
- TeX Gyre Cursor (GUST e-foundry) – [GUST Font License](src/assets/fonts/licence/TeXGyreCursor-GUST.txt)
- **Engine:** [Godot Engine](https://godotengine.org/) – licence MIT.

## Licence

Kód projektu má licenci [MIT](LICENSE). Texty licencí písem v balíčku pro Windows jsou ve složce `Licence/`.
