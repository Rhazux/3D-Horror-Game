# 6. Implementace

[← Předchozí](05-hudba.md) · [README](../README.md) · [Další →](07-propagace.md)

## Postup (iterační vývoj)

1. **Technologický prototyp:** pohyb z první osoby, baterka, zdi s kolizemi, dočasné kvádry místo nábytku.
2. **Herní smyčka (v0.2-alpha):** interakce, dveře, předměty, rozvaděč, vstupní dveře, úkoly a konec hry.
3. **Atmosféra:** textury, světla, volumetrická mlha, post-processing, zvuky a okluze zvuku.
4. **Modely z Blenderu:** kvádry nahrazeny modely. Hra funguje i bez nich, místo chybějícího modelu se vloží zástupný kvádr.
5. **Rozšíření (v0.3-beta):** mapa 3× větší, delší příběh, nové mechaniky (kódový zámek, řetěz, generátor, sprint), duch s animacemi, propracované jumpscary, honička, načítací obrazovka, rozšířené nastavení, kalibrace jasu.
6. **Ladění vzhledu (v0.4-beta):** automatická kontrola prolínání celé mapy, přepracované modely, cedulky s textem, který se vždy vejde, dveře přesně do otvorů, baterka bez přepalu u zdí, zařízení prázdných místností, živější hlavní menu.
7. **Realismus (v0.5-beta):** `level/details.gd` automaticky vybaví všechny místnosti (≈ 400 předmětů: zásuvky, vypínače, hasicí přístroje, dávkovače, nouzová světla, nástěnky, mřížky, hlásiče kouře, sprinklery, suť, střepy, převrácené židle) a přidá obtisky. Každý předmět se před vložením změří a porovná se vším, co už v místnosti je – co by se prolnulo, se nevloží. Oprava blikajících ploch (z-fighting) v modelech i v mapě.
8. **Světlo a atmosféra (v0.6-beta):** globální osvětlení (SDFGI – světlo se odráží od stěn a podlah), odrazy (SSR + odrazová sonda v každé místnosti), přizpůsobení oka tmě (automatická expozice), filmové barevné ladění, různě staré zářivky (studené, zažloutlé, zelenavé), opar kolem zářivek, jiskřící utržená svítidla, nouzová světla na baterii, bouřka s blesky a deštěm, přízemní mlha v márnici a skladech, prach poletující v kuželu baterky, měkčí stíny.

9. **Poslední služba (v0.7-beta).** Sedm fyzických stop, dva laboratorní protokoly, tři podezřelí a čtyři dvojice důkazů. K dřívější únikové trase přibyl podepisovaný závěr případu.

## Stavba mapy

Místnosti jsou v `hospital_level.gd` zadané jako obdélníky (`ROOMS`). Zdi se **generují automaticky z mřížky 0,5 m**: kde spolu sousedí dvě různé místnosti nebo místnost a venek, vznikne zeď. Každá strana zdi dostane materiál podle místnosti, na kterou je otočená. Otvory pro dveře a okna jsou v seznamu `OPENINGS` a úseky bez madel za nábytkem v `NO_RAIL`. Nábytek se staví s pevným odstupem od zdí (`WB = 0,17 m`: zeď + madlo), aby se do nich neprolínal.

Mapa se staví postupně (`build_async`) a mezi jednotlivými místnostmi se překresluje **načítací obrazovka** s ukazatelem průběhu a tipy.

## Hlavní skripty

| Skript | Úloha |
|---|---|
| `autoload/game_state.gd` | příznaky postupu, inventář, nastavení (`user://settings.cfg`), přehrávání zvuků, přechody, zápis výsledků |
| `level/hospital_level.gd` | stavba mapy z mřížky, dveře, okna, světla (skupiny A/B), nábytek, poznámky, zóny |
| `level/props.gd` | načítání `.glb` modelů, náhrada materiálů, kolize |
| `level/details.gd` | automatické vybavení stěn, stropů a podlah drobnostmi s kontrolou volného místa |
| `investigation/investigation_case.gd` | Obsah spisu a kontrola získaných důkazů, shody profilu, dvojic pro rekonstrukci a verdiktu. |
| `investigation/field_investigation.gd`, `evidence_spot.gd` | Umístění důkazů a jejich kolizních tvarů, odklopení saváku, odběr, napájení terminálu a potvrzení předčasného odchodu. |
| `investigation/investigation_desk.gd` | Přepisy důkazů, osoby, výběr vzorku, rekonstrukce a podepsání závěru. |
| `player/player.gd` | pohyb, sprint, houpání hlavy, kroky podle povrchu, baterka, třesení kamery, FOV, interakce |
| `events/horror_director.gd` | únikové úkoly, jednorázové hororové události, honička, úroveň strachu |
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
| `tests/investigation_case_test.gd` | Samostatně ověří důkazy v jiném pořadí, chyby a opakování, obě alibi, správné obvinění a počítání času při práci se spisem. |
| `tests/investigation_ui_test.gd` | Ovládá zápisník a terminál včetně porovnání a uzavření případu. |
| `tests/investigation_world.tscn` | Míří z pohledu první osoby na světové důkazy a terminál, prověřuje odběr a dokončení případu. |
| `tests/occlusion_benchmark.tscn` | Na třech pevných pozicích porovnává vykreslovací příkazy a počet vykreslených grafických primitiv po přepnutí zakrývání stěnami. |
| `tests/autotest.tscn` | Projde únikovou trasu a vypíše cíle; s `--shots=<složka>` pořídí screenshoty |
| `tests/dump_scene.tscn` + `tests/clip_audit.py` | **kontrola prolínání skutečné geometrie**: vyexportuje všechny viditelné sítě (i se zavřenými a s `--open` otevřenými dveřmi), rozdělí modely na díly a pro každou dvojici zjistí hloubku průniku (vrcholy a body na hranách proti konvexnímu obalu). Okna a zárubně ve zdi hlásí jen tehdy, když zeď prostrčí skrz. Záměrné případy mají v seznamu `IGNORE` důvod. |
| `tests/zfight_audit.py` | **blikající plochy**: dvojice stěn různých dílů ve stejné rovině (modely i celá mapa) |
| `tests/overlap_check.tscn` | rychlá kontrola kolizních kvádrů nábytku proti zdem |
| `tests/tour.tscn` | prohlídka: z rohů každé místnosti pořídí snímky (všechna světla rozsvícená) |
| `tests/model_sheet.tscn` | přehledové listy modelů (každý zepředu i zezadu), umí načíst `.glb` i náhledové `.obj` |
| `tests/topdown.tscn` | pohled shora na celou mapu bez stropů |
| `tests/showcase.tscn` | ukázka modelů (duch, nové rekvizity) |

```
godot --headless --path src --script res://tests/investigation_case_test.gd
godot --path src res://tests/autotest.tscn -- --shots=C:/temp/shots
godot --headless --path src res://tests/dump_scene.tscn
godot --headless --path src res://tests/dump_scene.tscn -- --open
python3 src/tests/clip_audit.py
python3 src/tests/clip_audit.py --dump=/tmp/scene_dump_open
```

Historické výsledky. Kontrola prolínání ve v0.3 našla přes 100 problémů (překrývající se křídla dveří oddělení B, krabice skrz bočnice regálů, víčka mimo lahve, cedulky otočené obráceně, otevřené dveře v zárubni, madlo skrz parapet, posuvné dveře skrz zárubeň, monitor v pultu…). Ve v0.4 hlásí **0 průniků** se zavřenými i otevřenými dveřmi.

## Verze

| Verze | Obsah |
|---|---|
| v0.1-prototyp | pohyb, baterka, mapa z kvádrů |
| v0.2-alpha | herní smyčka, modely z Blenderu, textury, zvuky, hudba, menu |
| v0.3-beta | 3× větší mapa, delší příběh, duch a jumpscary, honička, nové modely a zvuky, načítací obrazovka, nastavení |
| v0.4-beta | oprava všech prolínání (automatická kontrola), přepracované modely, nové rekvizity, cedulky, menu s prachem a přízrakem |
| v0.5-beta | oprava blikajících ploch, vybavení stěn a stropů (≈ 400 detailů), obklady, praskliny, plíseň, díry v podhledu, suť a střepy |
| **v0.6-beta** | realistické světlo: globální osvětlení, odrazy, adaptace oka, barevné ladění, různé zářivky, jiskry, nouzová světla, bouřka, déšť, přízemní mlha, prach v baterce |
| **v0.7-beta** | kapitola Poslední služba, fyzické stopy, laboratorní porovnání, rekonstrukce a dvě zakončení |
| v1.0-final | plán: testování s hráči, ladění, build pro Windows, propagace |

![Pohled shora na mapu](images/mapa_shora.png)
