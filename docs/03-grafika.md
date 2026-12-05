# 3. Grafika

[← Předchozí](02-game-design.md) · [README](../README.md) · [Další →](04-zvuky.md)

## Pravidla vizuálu

- **3D, realistický styl**, zanedbaná nemocnice: zašlé stěny, oprýskaná barva, špinavá podlaha, rezavé vybavení, rozházené papíry.
- **Barevnost:** šedá, vybledlá zelená a studené modré odstíny. Teplé barvy jen u baterky a pouliční lampy venku.
- Každá místnost má rozpoznatelné vybavení podle své role ve spisu (recepční pult, kartotéka, laboratoř s terminálem, redakce, dílna, archiv…), aby se v ní hráč orientoval.
- **Světlo:** baterka, měsíční světlo z oken přes žaluzie a stropní zářivky, z nichž část nesvítí nebo bliká. Ve vyšetřovaných místnostech svítí aspoň jedno světlo, ostatní prostory jsou tmavé.
- **Rozhraní jako fyzické předměty:** spisová složka, kožený deník, polaroidy, razítka, strojopis a zelený CRT terminál. Teplý papír je záměrný kontrast ke studené nemocnici.
- **Post-processing:** volumetrická mlha (světelné kužely), SSAO, glow, vinětace, filmové zrno, lehká chromatická aberace a odbarvení.

## Software a hardware

| Nástroj | Použití |
|---|---|
| Blender 5.3 | 3D modely nábytku a vybavení (skript `assets-raw/blender/hospital_props.py`) |
| Python 3 + numpy + Pillow | procedurální textury (`assets-raw/graphics/generate_textures.py`) |
| Godot 4 | materiály, světla, post-processing, sestavení scény |
| PC (Windows) | vývoj a testování |

## Modely (Blender)

Skript `assets-raw/blender/hospital_props.py` vytváří modely nábytku a vybavení a každý vyexportuje jako `.glb` do `src/assets/models/`. Ve scéně Blenderu zůstanou seřazené v mřížce, takže je lze ručně dál upravovat.

- **Nábytek a vybavení** se skládá z kvádrů, válců, prstenců a trubek, se zkosením hran (Bevel) a vyhlazením podle úhlu.
- **Organické tvary** (duch, zakrytá těla v márnici) vznikají z kapslí a koulí, které se spojí modifikátorem **Remesh (voxel)** a vyhladí modifikátorem **Smooth**.
- **Police se plní automaticky** (`fill_row`): lahve, kanystry, rozprašovače, krabice, šanony a archivní krabice se skládají vedle sebe a každý předmět se nejdřív změří – když by přesáhl bočnici nebo hloubku police, už se nepoloží. Víčko lahve sdílí osu s lahví (nemůže „ujet“).
- **Dveře mají skutečný otvor pro sklo** (deska se skládá ze 4 dílů kolem okna), kliky s rozetou, panty a okopové plechy. Šířka křídla odpovídá otvoru, takže se křídla dvoukřídlých dveří nepřekrývají.

Spuštění: Blender → Scripting → Open `assets-raw/blender/hospital_props.py` → Run Script.

**Žádné blikající plochy (z-fighting):** když dvě stěny různých dílů leží přesně ve stejné rovině a míří stejným směrem, grafická karta nedokáže rozhodnout, která je vpředu, a podle úhlu kamery prosvítá jednou jedna, jednou druhá (např. bílý plech skrz dřevo pultu). `src/tests/zfight_audit.py` takové dvojice hledá v modelech (`/tmp/model_preview`) i v celé mapě (`--dump`). Ve v0.5 je v modelech **0** takových míst (dříve 68).

**Kontrola bez Blenderu:** `assets-raw/blender/tools/preview_models.py` spustí stejný skript s náhradními moduly (`bpy`, `bmesh`, `mathutils`) a modely uloží jako `.obj`. Tak lze geometrii zkontrolovat (`src/tests/model_sheet.tscn` vyrenderuje každý model zepředu i zezadu, `src/tests/clip_audit.py --models=…` hledá díly prostrčené skrz desky) ještě před exportem v Blenderu.

### Důkazy ve světě

Důkazy jsou samostatné předměty (`scripts/cases/case_evidence.gd`): desky s listem, fotografie, magnetofon a diktafon, telefon služební linky, odběrová sada se vzorkem, židle na místě svědka a laboratorní terminál. Leží na skutečných plochách nábytku, jejichž výška se čte přímo ze sítě modelu, takže nic neleží zapuštěné v desce. Po zamíření se ukáže výzva, co ruka udělá.

### Rozhraní: spisová složka, deník a terminál

Grafiku rozhraní kreslí `assets-raw/graphics/generate_ui.py` (Pillow) do `src/assets/ui/`: papír čistý i linkovaný, kůže desek, manilová složka, polaroidy, lepicí páska, razítka (DŮVĚRNÉ, PODEZŘELÝ, VYLOUČEN, NOVÉ), ikony druhů důkazů a portréty podezřelých jako stínové siluety. Rozhraní se navrhuje v pevném rozměru (deník 1720 × 1000 bodů) a škáluje se na každé rozlišení.

| Písmo | Použití |
| --- | --- |
| Anton | nadpisy, záložky, názvy spisů, hlavní menu |
| Crimson Text (Regular, Italic, SemiBold) | běžný text, ručně psané poznámky |
| TeX Gyre Cursor Bold | strojopis hlášení a výpovědí |
| Liberation Mono | CRT terminál |

| Spisová složka | Deník – podezřelí |
| --- | --- |
| ![Převzetí spisu](images/v09_prevzeti_spisu.jpg) | ![Podezřelí](images/v09_podezreli.jpg) |
| **Deník – důkazy** | **Laboratorní terminál** |
| ![Důkazy](images/v09_dukazy.jpg) | ![Terminál](images/v09_terminal.jpg) |

Hlavní menu a načítání ukazují jen to podstatné: název hry a volby, při načítání název spisu, tenký pruh a procenta.

![Načítání spisu](images/v09_nacitani.jpg)

### Seznam modelů

- **v1 (46):** postele (3 varianty), noční stolek, židle, řada židlí, kancelářská židle, stůl, recepční pult, CRT monitor, skříňky, lékárna, regál, nosítka, invalidní vozík, stojan na infuze, vozík na prádlo, lehátko, lampa, instrumentační stolek, skříňka, krabička, koš, květina, stolek, hodiny, televize, umyvadlo, radiátor, krabice, paraván, váha, koš na odpad, zářivky, dveře, rozvaděč (3 části), pojistka, klíč, zvonek, výtah, dveře s řetězem, VÝCHOD, tabule. (Dveře s řetězem v jednom kuse byly ve v3 nahrazeny dvěma samostatnými křídly a řetězem.)
- **v4 (detaily pro realismus):** hasicí přístroj s hadicí, dávkovač dezinfekce, nouzové světlo, větrací mřížka, nástěnka s papíry, vypínač, zásuvka, hlásič kouře, sprinkler, suť, střepy; nový recepční pult (bez ploch ve stejné rovině).
- **v3 (přepracované a nové):** postele (prostěradlo, polštář, tvar těla pod dekou), skříňky (pootevřená dvířka s pláštěm a botami uvnitř), regály (lahve, kanystry, šanony, archivní krabice – nic nepřesahuje), kbelík s mopem a ždímačem, zářivky (mřížka), utržená zářivka (lanka spočítaná ke skutečným rohům svítidla), dveře (okno, kliky, panty), **dvoukřídlé dveře oddělení**, **široké dveře márnice**, řetěz omotaný kolem madel s visacím zámkem, vozík na prádlo, skříňka, koš s pytlem, nádoba na infekční odpad, lednice, automat (dutá výloha se zbožím), televize; nové: **sudy, rozvodná skříň, pracovní stůl s nářadím**, dvě varianty regálu údržby s volným místem pro předměty ze hry.
- **v2 (28):** duch (z doby pevného příběhu), zakryté tělo (2 části), generátor, operační stůl, operační lampa, anesteziologický přístroj, Mayův stolek, dveře sálu, chladicí boxy márnice, vysunovací box, pitevní stůl, kartotéka, regály se spisy, regál údržby, kbelík s mopem, štípací kleště, pohovka, lednice, kuchyňská linka, jídelní stůl, automat, krucifix, fotografie, stolní lampa, řetěz se zámkem, číselný zámek, suť, spadlý podhled.

Názvy materiálů v Blenderu (`metal_white`, `steel`, `ghost_skin`…) se po importu v Godotu nahradí PBR materiály s texturami (`scripts/level/props.gd → material_for`). Modely se kontrolují na prolínání (`src/tests/clip_audit.py`) na úrovni jednotlivých modelů i celé postavené mapy spisu.

## Textury

Nové ve v0.5: **keramický obklad** (`wall_tiles` – spáry, odštípnuté a chybějící dlaždice) v operačním sále a márnici, obtisky **prasklin, plísně, šmouh od nábytku, zatečených skvrn na stropě, děr po vypadlých deskách podhledu, otisků rukou a škrábanců**.


Generátor vytváří pro každý materiál trojici **albedo + normal map + roughness** (1024 × 1024 nebo 512 × 512, bezešvé). Šum se počítá ve frekvenční oblasti (FFT), proto na sebe textury přirozeně navazují.

| Textura | Popis |
|---|---|
| `wall_green`, `wall_cream` | malovaná zeď se zatékáním, plísní a oprýskanými místy, pod kterými je beton |
| `floor_tiles` | šachovnicová dlažba se spárami, prasklinami a špínou u spár |
| `floor_lino` | linoleum s šmouhami od bot a švem |
| `ceiling` | kazetový podhled s mřížkou a hnědými skvrnami od vody |
| `metal_cream`, `metal_white`, `metal_green` | lakovaný kov s oloupanou barvou a rzí |
| `wood`, `sheet`, `mattress`, `concrete` | dřevo, prostěradlo se skvrnami, pruhovaná matrace, beton |
| decaly | špína, zatékání, kaluže, stopy bot |
| ostatní | plakáty, papíry, ušpiněné sklo, maska baterky, ikony předmětů, papír poznámky |

Materiály používají **triplanární mapování**, takže modely ani zdi nepotřebují UV mapy.

## Výkon

Vzhled zůstává stejný, šetří se jen práce grafické karty:

- **Slučování statických sítí** (`scripts/level/static_batcher.gd`): po postavení mapy se nepohyblivé sítě stejného materiálu v jedné místnosti spojí do jedné. Dveře, sbíratelné předměty, světla, důkazy a průhledné materiály zůstávají samostatné. Na kontrolní mapě vzniklo ze 136 sítí 78 sloučených.
- **Zakrývání zdmi:** neprůhledné úseky zdí slouží jako okludery, takže se nekreslí místnosti za nimi. Otvory dveří a oken zůstávají volné.
- **Vzdálenostní útlum:** stíny zářivek slábnou od 13 m, drobné obtisky mizí mezi 16 a 22 m.
- Nízká kvalita vypíná 4× MSAA, volumetrickou mlhu a SSAO.

Opakovatelné měření: `Odlozene-spisy.exe -- --case-code=S33-AAAAZ-A --benchmark`. Výsledek se zapíše do `%APPDATA%/Odlozene-spisy/benchmark_pripad.txt`.

## Osvětlení (v0.6)

Mapa se staví až při spuštění hry, proto v ní nejdou „zapéct“ lightmapy jako v Blenderu nebo Unity. Místo toho hra používá osvětlení počítané za běhu:

| Efekt | Jak je udělaný | K čemu je |
|---|---|---|
| **Globální osvětlení (SDFGI)** | Godot si z geometrie postaví vzdálenostní pole a počítá, kam se světlo odrazí | světlo zářivky zabarví i protější zeď, kužel baterky prosvětlí celou místnost, kouty zůstanou opravdu tmavé |
| **Odrazy** | odrazy v prostoru obrazovky (SSR) + v každé místnosti jedna odrazová sonda s promítnutím do kvádru | lesklá dlažba, kov a kaluže odrážejí zářivky a okna |
| **Adaptace oka** | automatická expozice kamery | po vstupu do tmy se obraz pomalu „rozkouká“, po rozsvícení chvíli oslní |
| **Barevné ladění** | křivka barev: stíny do studené modrozelené, světla do teplé | filmový vzhled jako v hororech |
| **Zářivky** | každá jinak stará (studená, zažloutlá, zelenavá, slabší), opar kolem difuzoru, měkké stíny, vypínání v dálce | žádné dvě chodby nevypadají stejně |
| **Jiskry** | částice s kolizí s podlahou + krátký oranžový záblesk + zvuk | utržená a rozbitá svítidla jiskří |
| **Nouzová světla** | slabá oranžová světla na baterii nad dveřmi chodeb, některá dodělávají a problikávají | i bez proudu jsou v mlze malé teplé ostrůvky |
| **Přízemní mlha** | objemy mlhy s 3D šumem (márnice, chodba B, sklad, technická místnost) | studený opar od chladicích boxů, prach |
| **Prach** | 420 drobných částic kolem hráče, svítí jen tam, kam dopadne světlo | typický „prach v baterce“ |

Náročné efekty jdou vypnout v **Nastavení → Obraz** (globální osvětlení, odrazy, prach, vysoká kvalita).

## Ukázky

| | |
|---|---|
| ![Hlavní menu](images/menu_v09.jpg) | ![Vstup do nemocnice](images/v08_vstup.jpg) |
| ![Recepce spisu](images/v08_recepce_pripadu.jpg) | ![Laboratoř](images/v08_laborator_mistnost.jpg) |
| ![Místo svědka](images/v08_misto_svedka.jpg) | ![Kaple](images/v08_kaple.jpg) |
| ![Deník – spis](images/v09_spis.jpg) | ![Deník – časová osa](images/v09_osa.jpg) |

Snímky z dřívějšího pevného příběhu (chodby oddělení A a B, márnice, operační sál) zůstávají ve složce `images/` jako dokumentace vývoje.
