# 1. Základní koncepce

[← Zpět na README](../README.md) · [Další kapitola →](02-game-design.md)

## Formální název projektu

**Odložené spisy** (pracovní název do verze 0.8: *Explore Abandoned Hospital*)

## Marketingový úvodník

Na oddělení znovuotevřených spisů leží desky, které nikdo nedořešil. Převezmi jeden, vstup do opuštěné nemocnice sv. Anny a najdi rozpor, který ostatní přehlédli. Každý spis je jiná vražda.

## Hrubý popis a pointa hry

Hráč je vyšetřovatel, který prochází staré nevyřešené případy. Ke každému spisu dostane oběť, hlášení služby, důvod, proč někdo žádá znovuotevření, a otevřenou otázku. Nemocnice se pro spis postaví podle případu a důkazy leží tam, kde dávají v příběhu smysl. Pointa každého případu stojí na jediném rozhodném rozporu, například hlas pocházel z přehrávky, svědek ze své židle neviděl nebo podpis přišel z jiné linky.

Hra hráči nic nenapovídá barvou ani šipkou. Co zjistí, si třídí ve vyšetřovacím deníku a závěr musí doložit aspoň dvěma podklady z různých pramenů. Opakovaná hratelnost je jádrem návrhu: případy generuje knihovna se 6 rodinami × 2 variantami a každý spis před vydáním ověří vestavěný řešič.

## Úvodní studie (proveditelnost, zdroje, technologie)

| Oblast | Rozhodnutí | Důvod |
|---|---|---|
| Game Engine | **Godot 4.7** | zdarma, open source, dobrá podpora 3D, volumetrické mlhy a GDScriptu |
| Zobrazení | **3D, pohled z první osoby** | nejsilnější pocit přítomnosti, typické pro žánr |
| Programovací jazyk | GDScript | přímo v Godotu, jednoduchá syntaxe |
| Obsah případů | vlastní generátor + řešič v GDScriptu | nekonečně mnoho spisů, ale každý ověřeně řešitelný |
| 3D modely | **Blender** (skript `assets-raw/blender/hospital_props.py`) | modely jsou generované skriptem, takže jdou kdykoli znovu vytvořit a upravit |
| Textury a rozhraní | vlastní procedurální generátory v Pythonu (Pillow) | bez licenčních problémů, jednotný styl papíru, kůže a razítek |
| Zvuky a hudba | vlastní syntéza v Pythonu (numpy, scipy) + ffmpeg | bez cizích nahrávek, plná kontrola nad zvukem |
| Platforma | PC – Windows | cílová platforma podle zadání |
| Verzování | Git + GitHub | podle pokynů předmětu |

**Vývoj rozsahu.** Projekt začal jako průzkum nemocnice se čtyřmi propojenými prostory, klíčem a pojistkou. Verze 0.5–0.7 přidaly pevný detektivní příběh pokoje 104. Ve verzi 0.8 vznikl režim generovaných případů a od verze 0.9 je hra postavená jen na nich, pod novým názvem *Odložené spisy*.

## Prostředí a velikost mapy

Každý spis má vlastní budovu. Postaví se z mřížky místností 7,5 × 7,5 m v jedné ze čtyř dispozic (osová, křídla, okruh, střed). Podle obtížnosti má 4–7 vyšetřovaných místností:

| Role místnosti | Obsah |
|---|---|
| Vestibul | vstup z venku, první orientace |
| Recepce / příjem | pult, kartotéka, první podklady |
| Místo činu | zařízené podle rodiny případu (redakce, klubovna, dílna, archiv…) |
| Laboratoř | terminál pro porovnání vzorků a podpis závěru |
| Další místnosti | archiv, technické zázemí, konzultační sál – podle obtížnosti |

Hráč na začátku zná jen vestibul a první místnost. Ostatní vidí ve spisové složce jako přerušované obrysy s otazníkem.

## Technologie a architektura

```
src/
├── project.godot              # nastavení projektu, ovládání (WASD, J, E, F, Esc)
├── scenes/
│   ├── main_menu.tscn         # hlavní menu (3D pozadí)
│   └── case_game.tscn         # vyšetřování spisu
├── scripts/
│   ├── autoload/game_state.gd # nastavení, zvuk, přechody, přenos starých uložených her
│   ├── cases/                 # knihovna případů, generátor + řešič, mapa, důkazy, deník, spisová složka
│   ├── level/                 # stavba zdí, světla, modely, detaily, slučování statických sítí
│   ├── player/player.gd       # pohyb, baterka, interakce
│   ├── interact/              # dveře, telefon, předměty
│   ├── events/                # ambientní zvuky, okluze zvuku, lekačky
│   └── ui/                    # HUD, pauza, nastavení, načítání, hlavní menu
├── assets/                    # textury, zvuky, hudba, písma, grafika rozhraní, modely (.glb)
└── tests/                     # generátor, průchody případy, snímky rozhraní, kontrola prolínání
```

Mapa se sestavuje kódem (`case_level.gd` nad `hospital_level.gd`). Zdi se generují z úseček s otvory pro dveře a okna a nábytek se rozmísťuje podle rolí místností s kontrolou kolizí. Modely z Blenderu se načítají jako `.glb` a jejich materiály se po importu nahradí PBR materiály s texturami. Pevný příběh z dřívějších verzí (`game.tscn`, `scripts/investigation/`) zůstal v repozitáři jako historie vývoje, ale z menu se už nespouští.
