# 1. Základní koncepce

[← Zpět na README](../README.md) · [Další kapitola →](02-game-design.md)

## Formální název projektu

**Explore Abandoned Hospital**

## Marketingový úvodník

Nemocnice je už dávno zavřená. Přesto se z jejího opuštěného oddělení ozývá zvonek pro přivolání sestry. Vstoupíš dovnitř, abys zjistil, odkud zvuk přichází. Dveře se za tebou zavřou a jejich ovládání přestane reagovat.

S baterkou v ruce prozkoumej prázdné místnosti, najdi potřebné předměty a obnov napájení dveří. Pozorně sleduj své okolí. Ze sousedního pokoje se ozývají kroky a některé věci při návratu nejsou tam, kde původně byly.

Najdi cestu ven z oddělení, které možná není tak opuštěné, jak se zdá.

## Hrubý popis a pointa hry

Krátká 3D hororová hra z pohledu první osoby pro jednoho hráče. Hra je zaměřená na průzkum prostředí, hledání předmětů a budování napětí. Hráč se ocitne uvnitř opuštěné nemocnice. Kvůli nefunkčnímu elektrickému pohonu vstupních dveří musí obnovit jejich napájení, aby se dostal ven.

Předpokládaná délka prvního hraní je přibližně **5–10 minut** (verze 2).

Pointou je zvonek na pokoji 104: zvoní z lůžka, na kterém už nikdo neleží. Hráč nikdy nikoho neuvidí – napětí stojí jen na zvucích, světle a drobných změnách prostředí.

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

**Rozsah:** mapa má čtyři malé propojené prostory, což je pro jednoho autora a jeden školní rok zvládnutelné. Hlavní riziko (tvorba velkého množství 3D obsahu) je vyřešeno skriptovaným modelováním a procedurálními texturami.

## Prostředí a velikost mapy

Ve verzi 1 (Alpha) měla mapa čtyři prostory. Ve **verzi 2 (Beta)** je rozšířená zhruba **třikrát**: má 15 místností a asi 1000 m², a herní doba se tím prodloužila na 5–10 minut.

| Část | Místnosti |
|---|---|
| Oddělení A (interna) | recepce s čekárnou, chodba A, pokoj 104, pokoj 103, denní místnost sester, sesterna, vyšetřovna, údržba, kancelář primáře |
| Oddělení B (chirurgie) | chodba B, kartotéka, operační sál, technická místnost s generátorem, sklad, márnice (patologie) |

Oddělení B je na začátku zamčené řetězem. Schodiště je zatopené a nouzový východ zavalený sutí, takže jediná cesta ven vede vstupními dveřmi.

![Půdorys](images/mapa.png)

## Technologie a architektura

```
src/
├── project.godot              # nastavení projektu, ovládání (WASD, E, F, Esc)
├── scenes/
│   ├── main_menu.tscn         # hlavní menu (3D pozadí)
│   └── game.tscn              # samotná hra
├── scripts/
│   ├── autoload/game_state.gd # globální stav: příznaky, inventář, nastavení, zvuk, přechody
│   ├── level/                 # stavba mapy (zdi, okna, světla, rozmístění modelů)
│   ├── player/player.gd       # pohyb, baterka, interakce
│   ├── interact/              # dveře, vstupní dveře, předměty, poznámky, rozvaděč, zvonek
│   ├── events/                # režisér událostí, ambientní zvuky, spouštěcí zóny, okluze zvuku
│   └── ui/                    # HUD, pauza, nastavení, poznámka, konec hry, menu
├── assets/                    # finální textury, zvuky, hudba, fonty, modely (.glb)
└── tests/                     # automatický průchod hrou a screenshoty
```

Mapa se sestavuje kódem (`hospital_level.gd`) – zdi se generují ze seznamu úseček s otvory pro dveře a okna. Díky tomu lze rozvržení snadno měnit a vše je verzovatelné v Gitu. Nábytek jsou modely z Blenderu, které se načítají jako `.glb` a jejich materiály se po importu nahradí PBR materiály s texturami.
