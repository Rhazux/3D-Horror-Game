# 1. Základní koncepce

[← Zpět na README](../README.md) · [Další kapitola →](02-game-design.md)

## Formální název projektu

**Explore Abandoned Hospital**

## Marketingový úvodník

V záznamech nemocnice se neshodují dva časy. Recepce uvádí převoz pacienta v 03:10, ale jeho lůžko volalo do sesterny ještě v 03:17. Kterou verzi někdo připravil pro ty, kteří přijdou až po něm?

## Hrubý popis a pointa hry

V kapitole Poslední služba požádá Novákova rodina hráče o prověření případu před předáním úmrtního spisu. Do nemocnice si přinese baterku a odběrovou sadu. Oprava napájení mu zpřístupňuje další důkazy i cestu ven. Analýza porovnává dva herní vzorky se čtyřmi osobními kartami. Čtyři otázky ve spise vedou od rozporné dokumentace k rekonstrukci jednání lidí. Pachatele hráč označí na terminálu a může si vybrat, zda z nemocnice vynese podepsaný spis.

Jsou zde dvě různě dlouhé trasy: útěk s otevřeným spisem a úplné vyšetření zakončené odchodem. Dobu obou tras určí měření s novými hráči.

## Úvodní studie (proveditelnost, zdroje, technologie)

| Oblast | Rozhodnutí | Důvod |
|---|---|---|
| Game Engine | **Godot 4** (vyvíjeno ve 4.3, testováno ve 4.7) | zdarma, open source, dobrá podpora 3D, volumetrické mlhy a GDScriptu |
| Zobrazení | **3D, pohled z první osoby** | nejsilnější pocit přítomnosti, typické pro žánr |
| Programovací jazyk | GDScript | přímo v Godotu, jednoduchá syntaxe |
| 3D modely | **Blender** (skript `assets-raw/blender/hospital_props.py`) | modely jsou generované skriptem, takže jdou kdykoli znovu vytvořit a upravit |
| Textury | vlastní procedurální generátor v Pythonu | bez licenčních problémů, textury jsou "tileable" a mají normal mapy |
| Zvuky a hudba | vlastní syntéza v Pythonu (numpy, scipy) + ffmpeg | bez cizích nahrávek, plná kontrola nad zvukem |
| Platforma | PC – Windows | cílová platforma podle zadání |
| Verzování | Git + GitHub | podle pokynů předmětu |

**Rozsah.** První prototyp používal čtyři propojené prostory. Beta rozšířila únik o oddělení B a kapitola Poslední služba využívá obě oddělení při sběru důkazů.

## Prostředí a velikost mapy

Mapa tvoří patnáct pojmenovaných prostorů včetně chodeb.

| Část | Místnosti |
|---|---|
| Oddělení A (interna) | recepce s čekárnou, chodba A, pokoj 104, pokoj 103, denní místnost sester, sesterna, vyšetřovna, údržba, kancelář primáře |
| Oddělení B (chirurgie) | chodba B, kartotéka, operační sál, technická místnost s generátorem, sklad, márnice (patologie) |

Oddělení B je na začátku zamčené řetězem. Schodiště je zatopené a nouzový východ zavalený sutí, takže jediná cesta ven vede vstupními dveřmi.

![Půdorys](images/mapa.png)

## Technologie a architektura

```
src/
├── project.godot              # nastavení projektu, ovládání (WASD, J, E, F, Esc)
├── scenes/
│   ├── main_menu.tscn         # hlavní menu (3D pozadí)
│   └── game.tscn              # samotná hra
├── scripts/
│   ├── autoload/game_state.gd # globální stav: příznaky, inventář, nastavení, zvuk, přechody
│   ├── level/                 # stavba mapy (zdi, okna, světla, rozmístění modelů)
│   ├── investigation/         # spis případu, zápisník a laboratorní terminál
│   ├── player/player.gd       # pohyb, baterka, interakce
│   ├── interact/              # dveře, vstupní dveře, předměty, poznámky, rozvaděč, zvonek
│   ├── events/                # režisér událostí, ambientní zvuky, spouštěcí zóny, okluze zvuku
│   └── ui/                    # HUD, pauza, nastavení, poznámka, konec hry, menu
├── assets/                    # finální textury, zvuky, hudba, fonty, modely (.glb)
└── tests/                     # automatický průchod hrou a screenshoty
```

Mapa se sestavuje kódem (`hospital_level.gd`) – zdi se generují ze seznamu úseček s otvory pro dveře a okna. Díky tomu lze rozvržení snadno měnit a vše je verzovatelné v Gitu. Nábytek jsou modely z Blenderu, které se načítají jako `.glb` a jejich materiály se po importu nahradí PBR materiály s texturami.
