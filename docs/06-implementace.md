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

9. **Poslední služba (v0.7-beta).** Pevný případ: sedm fyzických stop, dva laboratorní protokoly, tři podezřelí a čtyři dvojice důkazů. K dřívější únikové trase přibyl podepisovaný závěr případu.
10. **Nový případ (v0.8-beta).** Generátor a řešič spisů, mapa stavěná podle spisu, výslechy, místo svědka, archiv a kódy spisů.
11. **Odložené spisy (v0.9-beta).** Hra jen o případech pod novým názvem, kožený vyšetřovací deník, spisová složka, čisté menu a načítání, opravy prolínání, slučování statických sítí.

## Hlavní skripty

| Skript | Úloha |
|---|---|
| `cases/case_library.gd` | knihovna: obtížnosti, 6 rodin × 2 varianty, slepé stopy, dispozice, jména místností a předmětů |
| `cases/case_generator.gd` | sestavení spisu, řešič, kontrola jednoznačnosti a dosažitelnosti, kódy spisů, historie podobnosti |
| `cases/case_level.gd` | stavba nemocnice pro spis: místnosti, dveře, okna, světla, nábytek podle rolí, důkazy, detaily, slučování sítí |
| `cases/case_evidence.gd` | důkaz ve světě (dokument, fotografie, záznam, vzorek, telefon, místo svědka, terminál) |
| `cases/case_file.gd` | stav vyšetřování, laboratorní porovnání, nápověda, hodnocení závěru, ukládání |
| `cases/case_game.gd` | průběh spisu: načtení, hráč, HUD, strašidelné situace, automatické ukládání, odchod |
| `cases/case_journal.gd` | vyšetřovací deník a CRT terminál |
| `cases/case_menu.gd` | spisová složka: obtížnost, převzetí spisu, archiv |
| `cases/case_session.gd` | předávání spisu mezi scénami, archiv spisů |
| `level/hospital_level.gd`, `details.gd`, `static_batcher.gd` | zdi z mřížky, okna, světla, drobné detaily, slučování statických sítí |
| `player/player.gd` | pohyb, sprint, kroky podle povrchu, baterka, interakce |
| `ui/*.gd` | hlavní menu, načítání, HUD, pauza, nastavení, kalibrace jasu |

## Stavba mapy

Mapa spisu se staví v `case_level.gd` na mřížce místností 7,5 × 7,5 m podle zvolené dispozice. Zdi, okna a světla používají stejné nástroje jako starší pevná mapa popsaná níže.

Místnosti pevné mapy jsou v `hospital_level.gd` zadané jako obdélníky (`ROOMS`). Zdi se **generují automaticky z mřížky 0,5 m**: kde spolu sousedí dvě různé místnosti nebo místnost a venek, vznikne zeď. Každá strana zdi dostane materiál podle místnosti, na kterou je otočená. Otvory pro dveře a okna jsou v seznamu `OPENINGS` a úseky bez madel za nábytkem v `NO_RAIL`. Nábytek se staví s pevným odstupem od zdí (`WB = 0,17 m`: zeď + madlo), aby se do nich neprolínal.

Mapa se staví postupně a mezi kroky se překresluje **načítací obrazovka** s názvem spisu a ukazatelem průběhu.

## Skripty pevného příběhu (do v0.8, z menu se nespouští)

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

## Jumpscary pevného příběhu – jak fungovaly

`HorrorDirector._scare()` spojí několik vrstev najednou:

1. **Zvuk:** křik + hluboký úder.
2. **Kamera:** třesení a „úder“ do zorného pole (FOV).
3. **Obraz:** post-processing shader dostane záblesk, vlnění, chromatickou aberaci a zatmění.
4. **Duch:** `Ghost.place_in_front()` ho postaví těsně před kameru a `Ghost.lunge()` ho vrhne proti hráči s nataženýma rukama.
5. **Úroveň strachu:** zvýší se. Ozve se tlukot srdce a obraz pulzuje, pak to pozvolna odezní.

## Testování

Testy generovaných spisů jsou popsané v oddílu [Testy nového režimu](#testy-nového-režimu). Následující tabulka pochází z doby pevného příběhu a jeho testy zůstávají v repozitáři.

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

## Nový případ – generátor, řešič a mapa (v0.8)

Samostatné případy žijí ve složce `src/scripts/cases/`. Stavba probíhá ve třech oddělených fázích:

1. **Autor** (`case_generator.gd → build_case`) z kořenového seedu a čísla pokusu deterministicky vybere rodinu a variantu z knihovny (`case_library.gd`), dispozici, obsazení, pravdu (kdo, kde, interval, spor) a vyrobí všechny stopy. Každá stopa má místnost, čitelný líc a rub, *pramen* (původce – vrátnice, kamera, kniha služebny…) a veřejné fakty.
2. **Rozmístění** – stopy dostanou místnosti dispozice; kontrola projde mapu od vestibulu se sbíráním karty a opisu klíče a ověří, že je každá stopa dosažitelná a žádný klíč neleží za vlastními dveřmi.
3. **Řešič** (`solve`) vyzkouší všechny hypotézy osoba × místo × interval × spor (bez soupisu osob i „neznámou osobu“) jen nad veřejnými fakty. Spis se přijme, když vyjde **právě jedno** řešení shodné s pravdou.

Další automatické kontroly každého spisu (`validate`): bez soupisu osob nesmí být řešení jednoznačné; osobu musí určovat aspoň **dva nezávislé prameny** (odebrání kteréhokoli z nich řešení rozbije); každé zavádějící tvrzení bez svého vyvrácení musí vést jinam; každý fakt musí být lidsky čitelný v textu předmětu (časy, jména, místa); žádná stopa mimo mapu ani nedosažitelná.

**Různost:** po přijetí se uloží podpis spisu (rodina, varianta, dispozice, rozhodný rozpor, způsob usvědčení, vztah, místo). Další spis musí změnit aspoň dvě ze čtyř vlastností (rozhodný rozpor, způsob usvědčení, vztah pachatele k oběti, místo), z toho aspoň jednu z prvních dvou, a nesmí opakovat stejnou dvojici rodina × dispozice. Pokusy jsou omezené (24); po jejich vyčerpání se použije první ověřený spis a briefing to přizná.

**Kód spisu** (např. `S23-ABCDE-F`) nese obtížnost, verzi generátoru, seed a přijatý pokus – ne řešení. Stejný kód vždy sestaví stejný spis (test to ověřuje porovnáním všech stop). Kód jiné verze generátoru hra odmítne s vysvětlením.

**Mapa** (`case_level.gd`, dědí z `HospitalLevel`): mřížka místností 7,5 × 7,5 m podle jedné ze čtyř dispozic. Zdi, dveře, okna, zářivky, materiály, nouzová světla, okluze zdí a vybavení stěn/stropů (`LevelDetails`) jsou stejné jako v příběhové nemocnici. Každá role má vlastní sadu nábytku (recepce s pultem, laboratoř s obkladem, archiv s regály…), místo ohledání se zařídí podle rodiny (kaple, dílna, redakce, spojovací trakt…). Nábytek, stopy a nepořádek se kladou do volných obdélníků s průchodem u dveří a volným místem před terminálem a telefonem. U rodiny „výhled“ se postaví židle svědka a paraván a výhled se **ověřuje paprskem z výšky očí** přímo ve hře.

**Ukládání:** `user://case_save.json` obsahuje celý přijatý spis (manifest), nalezené stopy, laboratoř, výslechy, souvislosti, poznámky, nápovědy, pokusy o závěr, odehrané události, odemčené dveře, inventář a polohu hráče. Načtení nepoužívá generátor znovu – osoby, časy a stopy tedy zůstanou stejné i po aktualizaci hry. Archiv (`user://case_archive.json`) drží rozpracované i uzavřené spisy; založení dalšího případu rozehraný neodstraní, ale odloží do archivu. Příběhový případ má vlastní scénu a nic z toho nepřepisuje.

| Soubor | Účel |
|---|---|
| `scripts/cases/case_library.gd` | šest rodin × dvě varianty, obtížnosti, slepé stopy, dispozice |
| `scripts/cases/case_generator.gd` | autor, řešič, kontrola, kódy, historie a různost |
| `scripts/cases/case_level.gd` | 3D nemocnice podle spisu |
| `scripts/cases/case_evidence.gd` | fyzická stopa (dokument, fotografie, záznam, vzorek, místo svědka, terminál, linka) |
| `scripts/cases/case_file.gd` | stav rozehraného spisu, laboratoř, výslechy, nápověda, vyhodnocení závěru, uložení |
| `scripts/cases/case_desk.gd` | zápisník (J), laboratoř, výslech, závěr |
| `scripts/cases/case_menu.gd` | volba obtížnosti, převzetí spisu, archiv |
| `scripts/cases/case_game.gd` | scéna případu, strašidelné momenty, titulky, ukládání |

### Testy nového režimu

| Test | Co ověřuje |
|---|---|
| `tests/case_generator_test.gd` | 4 obtížnosti × 64 seedů (256 spisů) přes `generate_new`, opětovné sestavení z kódu, 384 přímých sestavení, 20 po sobě jdoucích spisů s historií a 7 záměrně pokažených spisů (bez alibi, bez okruhu, stopa mimo mapu, pravda nesedí, karta za vlastními dveřmi, jeden pramen za dva, fakt není v textu) |
| `tests/case_coverage.gd` | tabulka pokrytí rodina × varianta × dispozice × obtížnost ([`docs/data/pokryti_pripadu.csv`](data/pokryti_pripadu.csv)) |
| `tests/case_playtest.tscn` | **průchod skutečnou scénou**: hráč stojí na podlaze, míří běžným paprskem, mačká E; zamčené dveře bez karty, sebrání karty a opisu, všechny stopy, opakovaný odběr, místo svědka, uložení v půli a načtení, laboratoř (chybná a správná karta), výslech, neúplný, chybný a správný závěr; `--cases=2` hraje dva spisy po sobě, `--order=reverse` mění pořadí místností |
| `tests/case_ui_shots.tscn` | snímky rozhraní z reálné hry |
| `tests/case_tour.tscn` | snímky všech místností vygenerované mapy (`--code=`, `--dark`) |

```
godot --headless --path src --script res://tests/case_generator_test.gd
godot --headless --path src --script res://tests/case_coverage.gd
godot --headless --path src res://tests/case_playtest.tscn -- --level=1 --seed=5 --cases=2
```

## Vyšetřovací deník, prolínání a výkon (v0.9)

- **Jen případy.** Hlavní menu nabízí *Pokračovat*, *Nový případ* a *Archiv spisů*; pevný příběh pokoje 104 v menu už není.
- **Deník** (`scripts/cases/case_journal.gd`) nahradil starý stůl s panely. Je to rozevřená kožená kniha (návrh 1720 × 1000 bodů, škáluje se na každé rozlišení) se záložkami *Spis, Podezřelí, Důkazy, Časová osa, Souvislosti, Výslech*. Textury papíru, kůže, polaroidů, pásky, razítek a ikon kreslí `assets-raw/graphics/generate_ui.py` (Pillow) do `src/assets/ui/`. Písma: Anton (nadpisy), Crimson Text (text a rukopisné poznámky), TeX Gyre Cursor (strojopis), Liberation Mono (CRT terminál).
- **Hlavní menu a načítání** ukazují jen to podstatné: název hry a volby menu, při načítání název spisu, tenký pruh a procenta – bez doplňujících vět a tipů po stranách.
- **Menu případu** (`case_menu.gd`) je manilová složka: volba obtížnosti, převzetí spisu s polaroidem oběti, razítkem DŮVĚRNÉ a nákresem známých místností.
- **Prolínání.** Kontrola `tests/clip_audit.py` nad výpisem scény (`tests/dump_scene.tscn -- --case=KÓD`) našla na mapách případů rostliny a venkovní dveře ve zdi, předměty zapuštěné do desek a převrácenou židli v pultu. Opraveno: skutečná výška horní plochy se čte ze sítě modelu, půdorys pultu do L se počítá celý, náhodný nepořádek se při nedostatku místa raději vynechá, modelům s přesahem (rostlina) se přidá odstup od zdi. Na čtyřech kontrolních spisech (`S13-AAAAM-A`, `S23-AAADL-A`, `S33-AAAAZ-A`, `S43-AAAA9-A`) je 0 průniků mezi objekty při zavřených i otevřených dveřích. Prádelní vozík v `hospital_props.py` má nově oddělené složené prádlo a přehoz.
- **Modely průhledné z jedné strany.** Blender skript dřív volal `recalc_face_normals`, který u dílů slepených z dotýkajících se kusů některé otočil naruby. Godot plochy odvrácené od kamery nekreslí, takže takový díl byl z jedné strany vidět skrz. Teď `orient_outward()` v `hospital_props.py` rozhoduje podle znaménka objemu každého ostrova plošek. `src/tests/glb_normals_audit.py` kontroluje všechny `.glb`: dřív 40 modelů s díly naruby, teď 0.
- **Plynulost (v0.9.1).** Sekání nezpůsobovalo nízké FPS (RTX 4060: medián 5,7 ms), ale pohyb kamery jen v 60Hz fyzice proti 144Hz displeji a záseky při prvním pohledu do místnosti a prvním otevření deníku. Oprava: fyzika tiká podle displeje, kamera se skládá v `_process` z interpolované polohy hlavy, za načítací obrazovkou se vše zahřeje. Slučování sítí dřív vynechávalo sítě vytvořené kódem (výchozí `skeleton` je `".."`), teď sloučí ~3× víc. `PerfGovernor` na slabé grafice sníží vnitřní rozlišení a dopočítá FSR 2. Podrobně ve [wiki](../wiki/technika/vykon.md).
- **Výkon beze změny vzhledu.** `scripts/level/static_batcher.gd` po postavení mapy slije nepohyblivé sítě stejného materiálu v jedné místnosti do jedné (dveře, sbíratelné předměty, světla, stopy a průhledné materiály vynechá) – méně volání vykreslování při stejném obrazu. Dál platí okluze stěnami, vzdálenostní útlum stínů a obtisků a stíny jen u vybraných světel. Měření: `Odlozene-spisy.exe -- --case-code=S33-AAAAZ-A --benchmark` zapíše `benchmark_pripad.txt` do uživatelských dat.

## Verze

| Verze | Obsah |
|---|---|
| v0.1-prototyp | pohyb, baterka, mapa z kvádrů |
| v0.2-alpha | herní smyčka, modely z Blenderu, textury, zvuky, hudba, menu |
| v0.3-beta | 3× větší mapa, delší příběh, duch a jumpscary, honička, nové modely a zvuky, načítací obrazovka, nastavení |
| v0.4-beta | oprava všech prolínání (automatická kontrola), přepracované modely, nové rekvizity, cedulky, menu s prachem a přízrakem |
| v0.5-beta | oprava blikajících ploch, vybavení stěn a stropů (≈ 400 detailů), obklady, praskliny, plíseň, díry v podhledu, suť a střepy |
| v0.6-beta | realistické světlo: globální osvětlení, odrazy, adaptace oka, barevné ladění, různé zářivky, jiskry, nouzová světla, bouřka, déšť, přízemní mlha, prach v baterce |
| v0.7-beta | kapitola Poslední služba, fyzické stopy, laboratorní porovnání, rekonstrukce a dvě zakončení |
| **v0.10-beta** | Dohratelná detektivka: 4 pavilony × 2 půdorysy, 16 variant (4 nové), koncept protokolu bez prozrazení, odchod venkovními dveřmi (Zůstat / Upravit / Odložit / Odevzdat), vyhodnocení každé otázky ve 4 stavech s konkrétními podklady, rekonstrukce, archiv pokusů; kontrola průchodnosti mapy, dveře od hráče a obnova otevřených dveří; playtest se skutečnou chůzí všech 8 půdorysů |
| **v0.9.1-beta** | Plynulost: fyzika podle obnovovací frekvence + interpolace kamery, zahřátí shaderů a deníku, opravené slučování sítí (~3× méně objektů), automatické rozlišení FSR 2; spisy přesně na deskách; bohatší místnosti a výzdoba, místnosti 8,25 m; přehled a záznam služby v deníku; wiki v Obsidianu |
| **v0.9-beta** | Jen případy; kožený vyšetřovací deník se záložkami (podezřelí, důkazy, osa, souvislosti, výslech), menu jako spisová složka, nová písma; opravy prolínání modelů a sloučení statických sítí kvůli výkonu |
| **v0.8-beta** | Nový případ: 4 obtížnosti, 6 rodin × 2 varianty, 4 dispozice, generátor s řešičem a kontrolou jednoznačnosti, mapa podle spisu, výslechy, místo svědka, archiv a kódy spisů, ukládání, přístupnost, build pro Windows |
| v1.0-final | plán: testování s hráči, ladění, build pro Windows, propagace |

![Pohled shora na mapu](images/mapa_shora.png)
