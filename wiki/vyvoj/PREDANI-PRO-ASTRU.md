---
title: Předání pro Astru (Opus → Astra, 10. 12. 2026)
date: 2026-12-10
tags: [vyvoj, predani, v0-14, astra]
aliases: [Předání Astře, Handoff Astra, PREDANI-PRO-ASTRU]
---

# Předání pro Astru

Uživatel 10. 12. 2026 ve 13:43 ukončil vývoj na straně Opusu. Další vývoj přebírá Astra. Tento dokument obsahuje celý stav. Vstupní stručná verze je [ASTRA-START-HERE.md](../../ASTRA-START-HERE.md) v kořeni repozitáře.

> [!IMPORTANT]
> **Odložené spisy a Shelved Files jsou jedna a tatáž hra.** Nevzniká nová hra. První mapou zůstává původní nemocnice sv. Anny (St. Anne's Hospital): kostkovaná recepce, chodba A, pokoj 104. Zachovat staré spisy, archivy, nástěnky, deník, CRT a kompatibilitu uložených her.

## 1. Kde je projekt

| Co | Kde |
|---|---|
| Repozitář | https://github.com/Rhazux/3D-Horror-Game (GitHub hlásí přesun na stejnou adresu, funguje) |
| Pracovní větev | `development/opus-2026-12-09` |
| Předávací checkpoint | commit `4cb560a` na `development/opus-2026-12-09` (rozpracovaný stav, **není** to ověřené vydání). Větev `handoff/astra-2026-12-10` a značku `checkpoint-astra-2026-12-10` GitHub/proxy z mého prostředí odmítl (HTTP 403); založ je příkazem v [ASTRA-START-HERE](../../ASTRA-START-HERE.md). |
| Verze | 0.14.0-dev |
| Godot | 4.7.2, otevírá se `src/project.godot` |
| Obsidian vault | celý kořen repozitáře (wiki je ve `wiki/`, rozcestník [wiki/README.md](../README.md)) |
| Předávací ZIP na PC | `D:\Codex\Predani-Astra-2026-12-10\` (ZIP + SHA-256) |
| Windows build a měřicí skripty na PC | `D:\Codex\Opus-0.14\` (`build\`, `video\`, `*.py`, `perf_driver.gd`, `cost_probe.gd`, `showcase_driver.gd`) |
| Testovací profily (izolované) | `D:\Codex\Opus-0.14\data-ui`, `data-video`, `data-perf` |
| Starší pracovní kopie Astry | `D:\Codex\Odlozene-spisy-0.13.4\projekt` – **Opus ji neaktualizoval**. Práce Opusu je jen v Gitu a v předávacím ZIPu. |

Osobní profil uživatele (`profile.json`, `.bak`, archiv, historie, rozehraný slot) se během práce nikdy nepoužil ani nezměnil. Testy běžely jen s `--data-dir` v izolovaných složkách.

## 2. Přesný bod ukončení

- Poslední dokončená práce: **audit a oprava dveří, zárubní a otvorů na všech čtyřech mapách** (kód hotový, ověřený v Linuxu fyzikálním auditem i renderovanými snímky, viz kap. 5.8). Ve Windows buildu zatím **neověřený a neexportovaný**.
- Po opravách proběhly: `regression_test` PASS, `english_case_test` PASS (0), `dread_test` PASS na 4 mapách, `door_audit` (zbylé nálezy vysvětlené níže), `door_shots` (vizuální kontrola).
- Rozběhnutý `tests/v3_acceptance.gd` (průchod hrou) se ukončil chybou hned na startu: test ještě volá `game.circuit`, který zmizel s odstraněním nočního okruhu. **Test je potřeba opravit** (řádek ~287: `if game.get("circuit") and …`), pak spustit pro čtyři kódy níže. Zastaveno na pokyn k předání.
- Optimalizace: změřeno (kap. 5.7). Nápad „stálá svítidla jako statická pro SDFGI“ (`tests/bake_check.gd`) není ověřený a **není zapnutý ve hře**.

## 3. Zadání uživatele v této konverzaci a stav

Úplné texty zadání jsou v předávacím ZIPu ve složce `zadani-a-reference/`.

| # | Zadání (zkráceně) | Stav |
|---|---|---|
| 1 | Převzít projekt od Astry (handoff 9. 12.), pracovat na větvi, nezasahovat do historie | **hotovo** |
| 2 | Kompletní zadání ZIP *Odlozene-spisy-Opus-kompletni-zadani*: generátor v3, registr 20 osob, charakteristiky A–F, pevné kombinace důkazů (16 premis, 7 struktur), obtížnosti 6/8/12/20, People (involved/not involved, Why?), výpovědi v J, Legacy Case | **hotovo** (testy v [stavu 0.14](stav-0-14.md)) |
| 3 | Zadání *dokončení výjezdové tabule a UI*: 4 barevné karty obtížnosti, detail, souhrn, jediný Depart, Continue Case, Esc o úroveň zpět, papírová Esc menu, J bez interního ID, kliknutí v J | **hotovo**, ověřeno i ve Windows |
| 4 | 9. 12. 20:57 – odstranit Cold Case / Night Shift, jedna temná atmosféra, prostorové zvuky, střídání ticha a napětí, propojení s historií vraždy, zachovat obtížnosti, J, původní nemocnici, generátor, profily, kompatibilitu | **hotovo** |
| 5 | 9. 12. 21:54 – (1) fokus a výběr karet obtížnosti, (2) světlo a tma po místnostech ze skutečných svítidel, (3) bouřka za skutečnými okny, (4) prostorové hororové zvuky s okluzí a dozvukem, (5) skutečné události (padající tyč), vzácné leknutí; atmosféra bez prozrazení řešení; srozumitelné nahrávky, J, omezené blikání; ověřit ve Windows a přiložit video s herním zvukem | **hotovo** (video `media/odlozene-spisy-atmosfera-windows.mp4` v ZIPu); lidský poslech **neproveden** |
| 6 | 10. 12. 07:46 – „extrémně to vše zoptimalizovat bez ztráty kvality“ | **rozpracováno**: hotové úspory a měření (kap. 5.7), hra je na GPU; další úspory bez ztráty kvality jen po měření |
| 7 | 10. 12. 12:52 – audit všech dveří, zárubní, otvorů a oken na 4 mapách, oprava osazení, mezer, dorazů, pantů, kolizí, otevírání; poškozené dvoukřídlé dveře; průniky světla; kontrola z obou stran | **hotovo v kódu**, ověřeno v Linuxu; **neověřeno ve Windows buildu**; „poškozené dvoukřídlé dveře s chybějícím křídlem“ ve hře nejsou (žádné takové dveře neexistují), nic se nevymýšlelo |
| 8 | 10. 12. 13:43 – ukončit vývoj, předat Astře | **probíhá tímto dokumentem** |
| – | Z předchozích zadání otevřené: matice 32 kombinací ve Windows, kino N223-AD5JS-A (nedosažitelná oblast v nočním průchodu z doby před odstraněním režimů), lidský poslech | **nezačato** / neověřeno |

## 4. Všechny změny Opusu (od checkpointu `1b8d597`)

Commity na `development/opus-2026-12-09` (od nejstaršího): `197dece` výjezdový rozkaz a UI · `f8ac1ba` jedna atmosféra bez režimů, J, anglické názvy otázek · `7397b3c` Continue Case s časem · `1aff833` wiki · `555afc3` bouřka, světla po místnostech, prostorové zvuky, tyč, leknutí, fokus karet · `fa717b3` blesk bodovými světly za okny, tyče u dveří, menší titulek, oprava shaderu · `ebe1c56` optimalizace bez ztráty kvality · `2161ceb` sloučení geometrie původní nemocnice, měřič ceny efektů · `4cb560a` audit dveří a zárubní, nástroje auditu, předání a wiki · následuje commit s opravou údajů o větvích (SHA v `CHECKPOINT.txt` v ZIPu).

## 5. Systémy, soubory a rozhodnutí

### 5.1 Generátor v3, registr 20 osob, důkazy, obtížnosti
- `src/scripts/cases/nc_gen_v3.gd`, `nc_data_v3.gd`, `nc_generator.gd` (kódy v1/v2/v3), `case_file.gd`, `case_session.gd`.
- 20 osob, oběti a úřední osoby zvlášť, aktivních 6/8/12/20 podle obtížnosti. Charakteristika je jen hypotéza, dokud hráč nenajde spojující záznam (řešič ji jinak nepočítá).
- 16 premis × 7 struktur, historie New Case. Podrobně: [Registr osob](../systemy/registr-osob-a-charakteristiky.md), [Premisy a struktury (spoiler)](../systemy/premisy-a-struktury.md).
- Nové spisy jsou psané anglicky (`lang: "en"`), Legacy spisy mají původní česká jména (vložená do vět a nahrávek, plošná náhrada by rozbila důkazy).

### 5.2 Fyzické lobby (služebna), nástěnky, výjezdový rozkaz
- `scripts/cases/records_office.gd`, `records_office_world.gd`, `field_dispatch_board.gd`.
- Tabule adres → výjezdový rozkaz se 4 kartami (barva + „✓ SELECTED“), samostatný šedý prstenec fokusu klávesnice, po kliknutí přejde fokus na vybranou kartu. Jediný Depart, Continue Case přímo na tabuli.

### 5.3 Přenosný počítač na J
- `case_journal.gd`, `case_paper_ui.gd`, laboratoř, výpovědi, Final Report. Kliknutí: problém v J byl mimo hru (cizí neviditelné okno při dálkovém ovládání), test `tests/j_click_test.tscn`.

### 5.4 Ukládání
- Save & Return to Office, Continue Case i po restartu (`tests/continue_test.gd`), obnoví i odehraný čas. Archiv se nepřepíše, když nejde zapsat.

### 5.5 Odstranění Cold Case / Night Shift
- Volba zmizela z tabulí, archivu i výjezdu. Staré uložení s `field_mode="night"` se načte a hodnota se ignoruje. Noční okruh (`circuit`) je pryč – proto padá starý `v3_acceptance.gd`.

### 5.6 Atmosféra, zvuk, bouřka, světlo – [podrobně](../systemy/atmosfera.md)
- `scripts/events/dread_atmosphere.gd` (třída `DreadAtmosphere`): světla po místnostech (funkční / polofunkční / mrtvá, každá místnost má aspoň jedno), svítidla bez modelu dostanou stínidlo se žárovkou, vadná bzučí a praskají; fáze klidu a napětí, jedna událost naráz, ticho po silné události; druhy pipes, creak, light, metal, fall_far, door, steps, whisper, prop, scare, echo.
- Skutečné události: železné tyče opřené vedle dveří (RigidBody, pád s rotací, zvuk podle rychlosti nárazu), plechovka na desce. Leknutí u dveří 2–5 m, odstup 5–9 min.
- Ozvěny příběhu jen z veřejného místa nálezu těla, nic nezapisují a nic nepotvrzují.
- `scripts/events/storm.gd` (`StormWindows`): okna = skleněné tabule s budovou na jedné a venkem na druhé straně (průhledy ve křídlech dveří se nepočítají). Déšť za oknem, stékání po skle (`assets/shaders/rain_glass.gdshader`, **bez uniform** – lavapipe padal), blesk = 3 bodová světla se stíny těsně za okny (rámy a žaluzie vrhají stíny), opožděný hrom.
- `scripts/events/occluded_audio.gd`: útlum zdmi a dveřmi (paprsek), za max. vzdáleností bez paprsku.
- Zvuky generuje `tools/make_dread_sounds.py` (seed 1995) do `src/assets/sounds/`.
- Omezené blikání (`calm_motion`) je respektované.

### 5.7 Optimalizace a měření
Hotové (bez ztráty kvality): déšť a sklo s `visibility_range`, vzdálené zvuky bez paprsků, bzučení dál než 10 m pozastavené, lampy za zdmi s `distance_fade`, sloučení statických sítí původní nemocnice po místnostech (`original_case_hospital.gd` → `StaticBatcher.merge`, `--no-batch` vypne).

Windows, RTX 4060 Laptop, 1920×1061, plná kvalita, vsync vypnuto (`D:\Codex\Opus-0.14\video\`, kopie ve [wiki/technika/mereni-0-14](../technika/mereni-0-14/)):

| Mapa | před (ms / draw calls) | po sloučení (ms / draw calls) |
|---|---|---|
| Nemocnice | 6,83 / 1390 | 7,97 / **824** |
| Kino | 6,32 / 209 | 6,60 / 209 |
| Třídírna | 7,07 / 536 | 7,40 / 535 |
| Kaple | 6,74 / 205 | 7,84 / 203 |

Měření kolísá teplotou notebooku o 20–40 % (A/B/A/B běhy `perf_after_1/2`, `perf_before_2/3` se postupně zhoršují bez ohledu na verzi). Hra je omezená **GPU**, ne CPU; snížení draw callů snímkovou frekvenci viditelně nemění.

Cena efektů A/B na místě (`tests/cost_probe.gd`, `cost8.txt`, jen nemocnice a kino – na třetí mapě se běh přerušil): pozicová světla 18–28 % GPU (z toho stíny 10–17 %), SDFGI 17–21 %, SSR 3–6 %, glow ~4 %, objemová mlha 1–5 %, SSAO 0–4 %, déšť 0 %. Další úspora bez ztráty kvality je tedy jen v práci světel a GI. Kandidát (neověřený): stálá svítidla `light_bake_mode = BAKE_STATIC` pro SDFGI – nutno vizuálně porovnat, zda GI po přepnutí nezmizí.

### 5.8 Dveře, zárubně, otvory (poslední zadání)
Příčiny nalezené auditem: u všech dveří ze stavby zdí (`hospital_level.gd` → `_door_frame`) byla na straně pantů průhledná spára ~3 cm po celé výšce a nad křídlem 1 cm (nemocnice) až 6 cm (pavilony, otvor 2,25 m, křídlo 2,19 m). Dveře v křídlech adres (`address_wing.gd → fit_door`) měly spáry 1–1,5 cm a otevřené křídlo zajíždělo do ostění (osa uprostřed tloušťky). Venkovní dveře adres byly nalepené na zeď bez otvoru. Dveře na zatopené schodiště vedly do prázdna a bouřka za nimi kreslila déšť. V kině opona zasahovala do služebních dveří a bránila jejich otevření. Bílé lišty starého ostění vedle dřevěné zárubně služebních dveří.

Opravy:
- `scripts/interact/hinged_door.gd`: tabulka skutečných rozměrů křídel (`SLAB`), osa otáčení na líci křídla na straně otevírání (`_set_axis`, mění se jen u zavřeného křídla, u oboustranných dveří podle směru), `handle_pos` z těla křídla.
- `scripts/level/hospital_level.gd → _fit_frames()`: zárubeň s dveřmi se přestaví na míru (křídlo vystředěné, spára 3 mm, nadpraží od horní hrany křídla, polodrážka/doraz u jednosměrných dveří, panty na ose). Průchody bez dveří mají původní ostění. Zárubně cizích dveří (veřejná hala) se odstraní.
- `scripts/cases/case_level.gd`: osa dveří −0,548 (vystředění), venkovní dveře adres osazené ve zdi s kolizí a obrácené dovnitř.
- `scripts/cases/address_wing.gd → fit_door`: zazděné ostění materiálem zdi s lištou, 2cm obložka kolem křídla, obložky a nadpraží, spáry 3 mm; skutečný otvor pro venkovní dveře (`STREET_HALF`, `STREET_HEAD`).
- `scripts/cases/address_hall.gd`: služební dveře na šířku řezu (1,54 m), venkovní dveře v otvoru se šlapákem a betonovou plochou, opona plátna stažená mimo dveře.
- `scripts/level/hospital_level.gd → _stairwell()`: zatopené schodiště za zamčenými dveřmi (podesta, 9 stupňů do černé vody, zábradlí).
- `scripts/events/storm.gd`: průhled ve křídle dveří není okno.

Ověření (Linux, Godot 4.7.2): `tests/door_audit.tscn` – 1cm mřížka paprsků přes každé zavřené křídlo, krokování otevírání po 5° proti veškeré geometrii, sken všech zdí po 4 cm, sken oken. Výsledek z 104 nálezů na 14, všechny zbylé vysvětlené: (a) styk dvou křídel OR na přesné hraně (paprsek na hraně, bez viditelné spáry), (b) 3mm spára u otevřeného křídla v kloubu (realistické), (c) skříňka *Staff returns* (dvířka skříně, ne dveře budovy), (d) prosklení venkovních dveří počítané jako okno. `tests/door_shots.tscn` – každé dveře ze 6 pohledů (obě strany zpředu, zblízka šikmo u nadpraží, otevřené z obou stran), vstupy a všechna okna; snímky v ZIPu `media/door-audit/` a ve [snímcích 0.14](../grafika-a-zvuk/snimky-v0-14.md).

## 6. Testy, které skutečně proběhly v této fázi

| Test | Výsledek |
|---|---|
| `tests/regression_test.tscn` | PASS (po opravě dveří) |
| `tests/english_case_test.tscn` | PASS (0) (po opravě dveří) |
| `tests/dread_test.tscn` | PASS na 4 mapách (po opravě dveří, headless) |
| `tests/door_audit.tscn` | 104 → 14 nálezů, zbytek vysvětlen (`technika/mereni-0-14/door_audit_report.txt`) |
| `tests/door_shots.tscn` | vizuálně prošlé všechny dveře, vstupy, okna |
| `tests/v3_acceptance.gd` | **padá na `game.circuit`** – test zastaral, hra ne |
| Windows: video s herním zvukem (Movie Maker, 47 s) | hotovo, `odlozene-spisy-atmosfera-windows.mp4` |
| Windows: benchmark 4 map, A/B cena efektů | hotovo (kap. 5.7) |
| Dříve: `office_board_shots`, `continue_test`, `j_click_test`, `nc_v3_registry_test`, `nc_v1_codes_test` | PASS (viz [protokol](../technika/testovaci-protokol-v0-14.md)) |

## 7. Známé chyby a možné příčiny

- `v3_acceptance.gd` volá neexistující `game.circuit` → opravit podmínkou.
- `cost_probe.gd` se na třetí mapě přeruší (scéna se během měření změnila, pravděpodobně pozice kamery u odchodu) → přeskočit pózy u východu.
- Lancetová okna kaple: audit jimi vidí skrz (sklo zřejmě není běžný `MeshInstance3D`) a bouřka je nebere jako okna → za nimi neprší a neblýská. Ověřit, jak se sklo lancet staví (`address_hall.gd → lancet / window_section`).
- Windows: když hru během měření zakryje jiné okno, hra se zastaví (Vulkan prezentace). Měřit jen s oknem hry v popředí.
- Windows build `D:\Codex\Opus-0.14\build` obsahuje stav `2161ceb` (bez oprav dveří).

## 8. Neúspěšné pokusy – neopakovat

- Blesk jako směrové světlo: zakryla ho sousední budova a žaluzie, do místností nepronikl. Řešení: bodová světla těsně za okny.
- `uniform float seed` v shaderu deště shazoval lavapipe (SIGSEGV). Bez uniform.
- Čekání na signál `finished` u zvuků v headless testu se zaseklo → čekat podle délky klipu.
- Tyče v rozích místností uvízly o nábytek a rámy → vedle dveří, s počáteční rotací a dorovnáním.
- Porovnávat výkon „před“ a „po“ jedním během po sobě: teplota notebooku zkreslí výsledek. Jen střídavě A/B na stejném místě (`cost_probe.gd`).
- Ověřovat SDFGI v lavapipe: příliš pomalé (`bake_check.gd` nedoběhl za 10 min).
- `override.cfg` nikdy nenechávat ve `src/` – drivery pouštět z kopie projektu nebo ve složce buildu, po běhu vrátit `; no autoload overrides`.
- Graphify nejde v cloudovém prostředí nainstalovat (bez sítě).
- Psaní do konzole Blenderu bez úspěšného kliknutí: 10. 12. kolem 07:46–07:50 se po selhaném kliknutí řádek Pythonu s Enterem napsal do okna, které mělo fokus (neznámé, uživatel pracoval ve VS Code). 10. 12. kolem 11:15 se řádek napsal do editoru Info v Blenderu (bez účinku). Klik a psaní vždy v jedné dávce, aby selhaný klik zastavil psaní.

## 9. Postup pro Astru (pořadí)

1. `git fetch` a `git checkout development/opus-2026-12-09` ve své pracovní kopii (obsahuje `4cb560a`), nebo rozbal předávací ZIP. Založ předávací větev a značku (příkaz v ASTRA-START-HERE).
2. Na PC spusť `python tools/graphify/refresh.py` (vyžaduje balík `graphify`), přidej `graphify-out/graph.json` a commitni.
3. Oprav `tests/v3_acceptance.gd` (`game.circuit`) a pusť průchody `N113-AAA8T-A`, `N213-AD4CK-A`, `N313-AD885-A`, `N413-AED43-A` (`--solve=KÓD --data-dir=izolovaná_složka`, varianta `--door-test`). Ověř průchodnost po změně dveří.
4. Exportuj Windows build a v něm projdi dveře na všech 4 mapách z obou stran (otevřít/zavřít), schodiště, venkovní dveře adres, kino (opona).
5. Lancetová okna kaple (sklo, bouřka).
6. Optimalizace: světla a GI podle A/B měření (`cost_probe.gd`), rozhodovat jen podle střídavých měření.
7. Matice 32 kombinací ve Windows, kino N223-AD5JS-A, lidský poslech atmosféry.

## 10. Jak spustit, testovat, exportovat

- Editor: Godot 4.7.2, `src/project.godot`.
- Test v Linuxu bez okna: `godot --headless --path src res://tests/regression_test.tscn`; se snímky přes xvfb a lavapipe: `VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json xvfb-run -a -s "-screen 0 960x540x24" godot --path src --resolution 960x540 res://tests/door_shots.tscn -- --out=/tmp/ds`.
- Audit dveří: `godot --headless --path src res://tests/door_audit.tscn -- --out=/tmp/doors [--maps=0,1]`.
- Export: `cd src && godot --headless --export-release "Windows Desktop" ../builds/X/Odlozene-spisy.exe`.
- Měření ve Windows: do složky buildu `override.cfg` s `[autoload] Perf="*D:/Codex/Opus-0.14/perf_driver.gd"` a spustit `Odlozene-spisy.exe --resolution 1920x1080 -- --fixed-res --data-dir=D:/Codex/Opus-0.14/data-perf --perf=D:/x/perf.txt`; cena efektů obdobně s `cost_probe.gd` a `--cost=`. Okno hry musí být v popředí.
- Video s herním zvukem: `--write-movie cesta.avi --fixed-fps 30` (Movie Maker funguje i v exportu).

Related: [Stav práce 0.14](stav-0-14.md), [Předání 0.14](predani-0-14.md), [Testovací protokol 0.14](../technika/testovaci-protokol-v0-14.md), [Atmosféra](../systemy/atmosfera.md), [Snímky 0.14](../grafika-a-zvuk/snimky-v0-14.md), [Deník vývoje](denik-vyvoje.md)
