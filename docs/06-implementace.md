# 6. Implementace

[← Předchozí](05-hudba.md) · [README](../README.md) · [Další →](07-propagace.md)

## Postup (iterační vývoj)

1. **Technologický prototyp** – pohyb z první osoby, baterka, zdi s kolizemi, dočasné kvádry místo nábytku.
2. **Herní smyčka** – interakce (paprsek z kamery), dveře, předměty, rozvaděč, vstupní dveře, úkoly a konec hry.
3. **Atmosféra** – textury, světla, volumetrická mlha, post-processing, zvuky a okluze zvuku.
4. **Modely z Blenderu** – kvádry nahrazeny 46 modely; hra stále funguje i bez nich (záložní kvádry).
5. **UI** – hlavní menu se 3D pozadím, pauza s nastavením, zobrazení poznámek, závěrečná obrazovka s časem.

## Hlavní skripty

| Skript | Úloha |
|---|---|
| `autoload/game_state.gd` | příznaky postupu, inventář, nastavení (ukládá se do `user://settings.cfg`), přehrávání zvuků, přechody mezi scénami, zápis výsledků |
| `level/hospital_level.gd` | sestavení mapy: zdi s otvory, podlahy, strop, okna s žaluziemi, světla, nábytek, decaly, spouštěcí zóny |
| `level/props.gd` | načítání `.glb` modelů, náhrada materiálů, kolize |
| `level/mats.gd`, `level/geo.gd` | knihovna materiálů a pomocné funkce pro geometrii |
| `player/player.gd` | pohyb, houpání hlavy, kroky, baterka se zpožděním, odražené světlo, interakce |
| `interact/*.gd` | otočné dveře, posuvné vstupní dveře, sebratelné předměty, poznámky, rozvaděč, zvonek |
| `events/horror_director.gd` | úkoly a 8 jednorázových hororových událostí |
| `events/ambience.gd` | drone, vítr u oken, kapání, náhodné vzdálené zvuky |
| `ui/*.gd` | HUD, pauza, nastavení, poznámka, konec hry, hlavní menu |

## Interakce

Hráč má na kameře `RayCast3D` o délce 2,3 m. Když paprsek zasáhne objekt, hledá se směrem k rodičům uzel s metodami `interact()` a `get_prompt()`. Výzva se zobrazí pod zaměřovacím bodem (např. „[E] Otevřít dveře“). Tímto jednotným rozhraním fungují všechny interaktivní objekty.

## Testování

`src/tests/autotest.tscn` projde celou hru automaticky (dveře → zamčená sesterna → klíč → rozvaděč → pojistka → jistič → útěk) a vypisuje úkoly a příznaky. S parametrem `--shots=<složka>` pořídí screenshoty.

```
godot --path src res://tests/autotest.tscn -- --shots=C:/temp/shots
```

Výsledek testu: celý průchod proběhne bez chyb, všech 8 událostí se spustí, hra skončí závěrečnou obrazovkou.

## Prototypy a verze

| Verze | Obsah |
|---|---|
| v0.1-prototyp | pohyb, baterka, mapa z kvádrů |
| **v0.2-alpha** | kompletní herní smyčka, modely z Blenderu, textury, zvuky, hudba, menu (aktuální) |
| v0.3-beta | plán: doladění na základě testování s hráči, další detaily prostředí |
| v1.0-final | plán: finální build pro Windows, propagace |

![Recepce po návratu – přesunutá židle](images/recepce_zidle.png)
