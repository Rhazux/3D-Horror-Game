# 3. Grafika

[← Předchozí](02-game-design.md) · [README](../README.md) · [Další →](04-zvuky.md)

## Pravidla vizuálu

- **3D, realistický styl**, zanedbaná nemocnice: zašlé stěny, oprýskaná barva, špinavá podlaha, rezavé vybavení, rozházené papíry.
- **Barevnost:** šedá, vybledlá zelená a studené modré odstíny. Teplé barvy jen u baterky a pouliční lampy venku.
- Každá místnost má rozpoznatelné vybavení (postele, pult, lehátko, rozvaděč), aby se v ní hráč orientoval.
- **Světlo:** před obnovením proudu je hlavním zdrojem baterka, doplněná měsíčním světlem z oken přes žaluzie a zeleným nouzovým označením VÝCHOD. Po opravě se rozsvítí stropní zářivky; některé nesvítí, jedna bliká.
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

### Vyšetřovací rekvizity

Papírové desky, obálka, stolní záznamník a laboratorní terminál mají vlastní 3D modely. Převozní lístek i jeho průklep nesou číslo 061. Originál a průklep mají různou barvu papíru, takže hráč pozná kopii při návratu na místo. Na zápisníku a monitoru může všechny stopy přečíst ve větším písmu. Číselné části profilu se porovnávají přímo vedle osobní karty.

Zdroj geometrie je v `assets-raw/blender/investigation_props.py`. Kresby tiskopisů, monitoru a krevní stopy vytváří `assets-raw/graphics/investigation_prints.py`.

| Zápisník při průzkumu | Práce s laboratorním terminálem |
| --- | --- |
| ![Zápisník s přepisem důkazu](images/zapisnik_pripadu.png) | ![Vzorek a osobní karta](images/terminal_vzorky.png) |

### Postava ducha

Duch pana Nováka je vysoká vyhublá postava v roztrhané nemocniční košili s dlouhými černými vlasy přes obličej (230 pramenů a vlasová „čepice“). Model má **samostatné části s klouby**: tělo, hlava (počátek v krku) a obě ruce (počátek v ramenou). Díky tomu se v Godotu animuje procedurálně:

- dýchání a kymácení těla,
- nepravidelné škubání hlavou (při honičce rychlejší),
- natahování rukou při výpadu,
- trhaný „stop-motion“ pohyb při pronásledování.

![Duch](images/duch.png)

### Seznam modelů

- **v1 (46):** postele (3 varianty), noční stolek, židle, řada židlí, kancelářská židle, stůl, recepční pult, CRT monitor, skříňky, lékárna, regál, nosítka, invalidní vozík, stojan na infuze, vozík na prádlo, lehátko, lampa, instrumentační stolek, skříňka, krabička, koš, květina, stolek, hodiny, televize, umyvadlo, radiátor, krabice, paraván, váha, koš na odpad, zářivky, dveře, rozvaděč (3 části), pojistka, klíč, zvonek, výtah, dveře s řetězem, VÝCHOD, tabule. (Dveře s řetězem v jednom kuse byly ve v3 nahrazeny dvěma samostatnými křídly a řetězem.)
- **v4 (detaily pro realismus):** hasicí přístroj s hadicí, dávkovač dezinfekce, nouzové světlo, větrací mřížka, nástěnka s papíry, vypínač, zásuvka, hlásič kouře, sprinkler, suť, střepy; nový recepční pult (bez ploch ve stejné rovině).
- **v3 (přepracované a nové):** postele (prostěradlo, polštář, tvar těla pod dekou), skříňky (pootevřená dvířka s pláštěm a botami uvnitř), regály (lahve, kanystry, šanony, archivní krabice – nic nepřesahuje), kbelík s mopem a ždímačem, zářivky (mřížka), utržená zářivka (lanka spočítaná ke skutečným rohům svítidla), dveře (okno, kliky, panty), **dvoukřídlé dveře oddělení**, **široké dveře márnice**, řetěz omotaný kolem madel s visacím zámkem, vozík na prádlo, skříňka, koš s pytlem, nádoba na infekční odpad, lednice, automat (dutá výloha se zbožím), televize; nové: **sudy, rozvodná skříň, pracovní stůl s nářadím**, dvě varianty regálu údržby s volným místem pro předměty ze hry.
- **v2 (28):** duch, zakryté tělo (2 části), generátor, operační stůl, operační lampa, anesteziologický přístroj, Mayův stolek, dveře sálu, chladicí boxy márnice, vysunovací box, pitevní stůl, kartotéka, regály se spisy, regál údržby, kbelík s mopem, štípací kleště, pohovka, lednice, kuchyňská linka, jídelní stůl, automat, krucifix, fotografie, stolní lampa, řetěz se zámkem, číselný zámek, suť, spadlý podhled.

Názvy materiálů v Blenderu (`metal_white`, `steel`, `ghost_skin`…) se po importu v Godotu nahradí PBR materiály s texturami (`scripts/level/props.gd → material_for`). Duch má vlastní materiál s okrajovým světlem (rim), podsvícením a slabou emisí, aby byl ve tmě vidět jen jako přízračný obrys.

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

## Výkon kapitoly Poslední služba

Neprůhledné úseky zdí zakrývají geometrii místností za nimi. Otvory dveří a oken v těchto tvarech zůstávají volné. Stíny vybraných světel se zeslabují od 13 metrů a drobné obtisky postupně mizí mezi 16 a 22 metry. Všechny čtyři lokální mlhy sdílejí jednu 3D texturu šumu. Nízká kvalita vypíná 4× MSAA. Režim Compatibility používá hloubkovou mlhu. V pozadí hlavního menu vznikají dvě odrazové sondy a drobné rekvizity se vytvářejí jen pro viditelnou recepci a chodbu A.

**Měření stejného pohledu s vypnutým a zapnutým zakrýváním stěnami**

| Pohled | Kreslicí příkazy bez zakrývání | Se zakrýváním | Vykreslená primitiva bez zakrývání | Se zakrýváním |
| --- | ---: | ---: | ---: | ---: |
| Recepce | 766 | 766 | 100 780 | 100 780 |
| Pokoj 104 | 884 | 219 | 123 608 | 31 816 |
| Chodba B | 391 | 242 | 54 076 | 31 792 |

Podmínky měření: Godot 4.7.2, Linux, Forward+ přes Vulkan 1.4.305, softwarový ovladač llvmpipe, okno 320 × 180, nízká kvalita, vypnuté globální osvětlení a odrazy. Test načítá prostředí bez vyšetřovacích předmětů, nechá kameru na stejném místě a změní jediný přepínač. Měří množství kreslené geometrie. Snímková frekvence celé hry na Windows vyžaduje samostatné měření. Reprodukce z kořene repozitáře: `godot --path src res://tests/occlusion_benchmark.tscn` s grafickým výstupem.

## Osvětlení (v0.6)

Mapa se staví až při spuštění hry, proto v ní nejdou „zapéct“ lightmapy jako v Blenderu nebo Unity. Místo toho hra používá osvětlení počítané za běhu:

| Efekt | Jak je udělaný | K čemu je |
|---|---|---|
| **Globální osvětlení (SDFGI)** | Godot si z geometrie postaví vzdálenostní pole a počítá, kam se světlo odrazí | světlo zářivky zabarví i protější zeď, kužel baterky prosvětlí celou místnost, kouty zůstanou opravdu tmavé |
| **Odrazy** | odrazy v prostoru obrazovky (SSR) + v každé místnosti jedna odrazová sonda s promítnutím do kvádru | lesklá dlažba, kov a kaluže odrážejí zářivky a okna |
| **Adaptace oka** | automatická expozice kamery | po vstupu do tmy se obraz pomalu „rozkouká“, po rozsvícení chvíli oslní |
| **Barevné ladění** | křivka barev: stíny do studené modrozelené, světla do teplé | filmový vzhled jako v hororech |
| **Zářivky** | každá jinak stará (studená, zažloutlá, zelenavá, slabší), opar kolem difuzoru, měkké stíny, vypínání v dálce | žádné dvě chodby nevypadají stejně |
| **Jiskry** | částice s kolizí s podlahou + krátký oranžový záblesk + zvuk | utržená a rozbitá svítidla po obnovení proudu jiskří |
| **Nouzová světla** | slabá oranžová světla na baterii nad dveřmi chodeb, některá dodělávají a problikávají | i bez proudu jsou v mlze malé teplé ostrůvky |
| **Bouřka** | měsíční světlo na zlomek vteřiny mnohonásobně zesílí → okny dopadnou ostré stíny rámů a žaluzií, pak se zpožděním zahřmí | jumpscare bez ducha, ukáže na okamžik celou místnost |
| **Přízemní mlha** | objemy mlhy s 3D šumem (márnice, chodba B, sklad, technická místnost) | studený opar od chladicích boxů, prach |
| **Prach** | 420 drobných částic kolem hráče, svítí jen tam, kam dopadne světlo | typický „prach v baterce“ |

Náročné efekty jdou vypnout v **Nastavení → Video** (globální osvětlení, odrazy, prach, vysoká kvalita).

## Ukázky

| | |
|---|---|
| ![Menu](images/menu.png) | ![Chodba po obnovení proudu](images/chodba.png) |
| ![Pokoj 104](images/pokoj104_klic.png) | ![Rozvaděč](images/rozvadec.png) |
| ![Operační sál](images/operacni_sal.png) | ![Márnice](images/marnice.png) |
| ![Oddělení B](images/oddeleni_b.png) | ![Generátor](images/generator.png) |
| ![Kalibrace jasu](images/kalibrace.png) | ![Mapa shora](images/mapa_shora.png) |
| ![Chodba B s cedulkami](images/chodba_b.png) | ![Technická místnost](images/technicka.png) |
| ![Údržba – regál s kleštěmi](images/udrzba.png) | ![Recepční pult](images/recepce_pult.png) |
| ![Dveře oddělení B s řetězem](images/dvere_b_retez.png) | ![Chodba – hasicí přístroje, dávkovače, vypínače](images/chodba_detaily.png) |
| ![Márnice s obkladem](images/marnice_obklad.png) | ![v0.6 – chodba s odraženým světlem a barevným laděním](images/v06_chodba_gi.png) |
| ![v0.6 – chodba B bez proudu, nouzová světla na baterii](images/v06_nouzova_svetla.png) | ![v0.6 – márnice s přízemní mlhou a odrazy](images/v06_marnice_mlha.png) |
| ![v0.6 – recepce, zelená cedule EXIT a zářivky různého stáří](images/v06_recepce.png) | |
