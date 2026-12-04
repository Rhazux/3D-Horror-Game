# 6. Implementace

[← Předchozí](05-hudba.md) · [README](../README.md) · [Další →](07-propagace.md)

## Postup (iterační vývoj)

1. **Technologický prototyp:** pohyb z první osoby, baterka, zdi s kolizemi, dočasné kvádry místo nábytku.
2. **Herní smyčka (v0.2-alpha):** interakce, dveře, předměty, rozvaděč, vstupní dveře, úkoly a konec hry.
3. **Atmosféra:** textury, světla, volumetrická mlha, post-processing, zvuky a okluze zvuku.
4. **Modely z Blenderu:** kvádry nahrazeny modely. Hra funguje i bez nich, místo chybějícího modelu se vloží zástupný kvádr.
5. **Rozšíření (v0.3-beta):** mapa 3× větší, delší příběh, nové mechaniky (kódový zámek, řetěz, generátor, sprint), duch s animacemi, propracované jumpscary, honička, načítací obrazovka, rozšířené nastavení, kalibrace jasu.

## Stavba mapy

Místnosti jsou v `hospital_level.gd` zadané jako obdélníky (`ROOMS`). Zdi se **generují automaticky z mřížky 0,5 m**: kde spolu sousedí dvě různé místnosti nebo místnost a venek, vznikne zeď. Každá strana zdi dostane materiál podle místnosti, na kterou je otočená. Otvory pro dveře a okna jsou v seznamu `OPENINGS` a úseky bez madel za nábytkem v `NO_RAIL`. Nábytek se staví s pevným odstupem od zdí (`WB = 0,17 m`: zeď + madlo), aby se do nich neprolínal.

Mapa se staví postupně (`build_async`) a mezi jednotlivými místnostmi se překresluje **načítací obrazovka** s ukazatelem průběhu a tipy.

## Hlavní skripty

| Skript | Úloha |
|---|---|
| `autoload/game_state.gd` | příznaky postupu, inventář, nastavení (`user://settings.cfg`), přehrávání zvuků, přechody, zápis výsledků |
| `level/hospital_level.gd` | stavba mapy z mřížky, dveře, okna, světla (skupiny A/B), nábytek, poznámky, zóny |
| `level/props.gd` | načítání `.glb` modelů, náhrada materiálů, kolize |
| `player/player.gd` | pohyb, sprint, houpání hlavy, kroky podle povrchu, baterka, třesení kamery, FOV, interakce |
| `events/horror_director.gd` | příběh (17 úkolů), 17 jednorázových událostí, honička, úroveň strachu |
| `events/ghost.gd` | duch: procedurální animace (dech, škubání hlavy, ruce), trhané pronásledování, výpad |
| `events/occluded_audio.gd` | prostorový zvuk s okluzí přes zdi |
| `interact/*.gd` | dveře, vstupní dveře, předměty, poznámky, rozvaděč, zvonek, **číselný zámek, generátor, telefon** |
| `ui/*.gd` | HUD (+ efekty strachu), pauza, nastavení se záložkami, poznámka, klávesnice zámku, **načítací obrazovka**, **kalibrace jasu**, konec, menu |

## Jumpscary – jak fungují

`HorrorDirector._scare()` spojí několik vrstev najednou:

1. **Zvuk:** křik + hluboký úder.
2. **Kamera:** třesení a „úder“ do zorného pole (FOV).
3. **Obraz:** post-processing shader dostane záblesk, vlnění, chromatickou aberaci a zatmění.
4. **Duch:** `Ghost.place_in_front()` ho postaví těsně před kameru a `Ghost.lunge()` ho vrhne proti hráči s nataženýma rukama.
5. **Úroveň strachu:** zvýší se. Ozve se tlukot srdce a obraz pulzuje, pak to pozvolna odezní.

## Testování

| Test | Co dělá |
|---|---|
| `tests/autotest.tscn` | projde celou hru (všech 10 cílů a 17 událostí) a vypisuje úkoly; s `--shots=<složka>` pořídí screenshoty |
| `tests/overlap_check.tscn` | **kontrola prolínání**: pro každý kus nábytku fyzikálním dotazem zjistí, jestli nezasahuje do zdi nebo jiného nábytku |
| `tests/topdown.tscn` | pohled shora na celou mapu bez stropů |
| `tests/showcase.tscn` | ukázka modelů (duch, nové rekvizity) |

```
godot --path src res://tests/autotest.tscn -- --shots=C:/temp/shots
godot --headless --path src res://tests/overlap_check.tscn
```

Výsledek: celý průchod proběhne bez chyb. Kontrola prolínání našla jen záměrný případ (suť u zavaleného nouzového východu).

## Verze

| Verze | Obsah |
|---|---|
| v0.1-prototyp | pohyb, baterka, mapa z kvádrů |
| v0.2-alpha | herní smyčka, modely z Blenderu, textury, zvuky, hudba, menu |
| **v0.3-beta** | 3× větší mapa, delší příběh, duch a jumpscary, honička, nové modely a zvuky, načítací obrazovka, nastavení (aktuální) |
| v1.0-final | plán: testování s hráči, ladění, build pro Windows, propagace |

![Pohled shora na mapu](images/mapa_shora.png)
