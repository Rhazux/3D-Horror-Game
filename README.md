# Explore Abandoned Hospital

Krátká 3D hororová hra z pohledu první osoby, odehrávající se uvnitř opuštěné nemocnice.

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
| Žánr | Atmosférický horor z pohledu první osoby |
| Počet hráčů | Jeden hráč |
| Cílová platforma | PC – Windows |
| Stav projektu | Fáze 3 – obsah a audiovizuál (v0.4-beta) |
| Licence | MIT |

## Popis hry

Nemocnice sv. Anny je už dávno zavřená, přesto se z jejího oddělení ozývá zvonek pro přivolání sestry. Hráč vstoupí dovnitř, dveře se za ním zabouchnou a jejich ovládání přestane reagovat.

S baterkou v ruce prochází dvě opuštěná oddělení: 15 místností včetně operačního sálu a márnice. Hledá klíče, luští kód, obnovuje proud a nakonec musí nastartovat záložní generátor. Z poznámek postupně skládá příběh pana Nováka z pokoje 104, který zemřel ve 3:17, protože na jeho zvonění nikdo nepřišel. Atmosféru tvoří tma, prostorové zvuky, duch s procedurálními animacemi, propracované jumpscary a závěrečná honička. Délka prvního hraní je přibližně 5–10 minut.

| | |
|---|---|
| ![Pokoj 104](docs/images/pokoj104_klic.png) | ![Chodba](docs/images/chodba.png) |
| ![Duch](docs/images/duch.png) | ![Márnice](docs/images/marnice.png) |
| ![Operační sál](docs/images/operacni_sal.png) | ![Mapa shora](docs/images/mapa_shora.png) |

## Ovládání

| Klávesa / zařízení | Akce |
| --- | --- |
| W, A, S, D | Pohyb |
| Shift | Běh |
| Myš | Rozhlížení |
| E | Interakce s předměty, dveřmi a zařízeními |
| F | Zapnutí a vypnutí baterky |
| Esc | Pozastavení hry a otevření nabídky |

## Spuštění

**Hraní:** stáhni hotovou verzi pro Windows z [GitHub Releases](../../releases) a spusť `.exe`.

**Ze zdrojových kódů:**
1. Nainstaluj [Godot 4](https://godotengine.org/) (verze 4.3 nebo novější).
2. V Project Manageru zvol **Import** a vyber soubor `src/project.godot`.
3. Spusť projekt klávesou **F5**.

**Znovuvytvoření assetů (volitelné):**
- 3D modely: Blender → Scripting → otevřít `assets-raw/blender/hospital_props.py` → Run Script
- textury: `python assets-raw/graphics/generate_textures.py`
- zvuky a hudba: `python assets-raw/sounds/generate_sounds.py` (vyžaduje numpy, scipy, ffmpeg)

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
│   ├── blender/            # skript pro tvorbu 81 modelů v Blenderu (vč. ducha) + náhled bez Blenderu (tools/)
│   ├── graphics/           # generátor textur a půdorysu
│   ├── sounds/             # generátor zvuků (a hudby)
│   └── music/              # pracovní verze hudby
├── src/                    # projekt v Godotu
│   ├── scenes/             # scény (menu, hra)
│   ├── scripts/            # skripty GDScript
│   ├── assets/             # finální assety (textury, zvuky, hudba, modely .glb, fonty)
│   └── tests/              # automatický průchod hrou, kontrola prolínání modelů, ukázky
├── promo/                  # propagační materiály (web, bannery, video)
└── builds/                 # pouze lokálně – hotové buildy jsou v GitHub Releases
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
- **Fonty:** Liberation Sans, Liberation Sans Narrow, Liberation Mono – © Red Hat, licence [SIL Open Font License 1.1](https://github.com/liberationfonts/liberation-fonts/blob/main/LICENSE).
- **Engine:** [Godot Engine](https://godotengine.org/) – licence MIT.

## Licence

Projekt je zveřejněn pod licencí [MIT](LICENSE).
