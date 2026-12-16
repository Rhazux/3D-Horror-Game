# Odložené spisy · Kontrola prostoru 0.19

**Výsledek vyžaduje kontrolu spoje posuvných dveří na recepci.** Oba běhy skončily kódem 1. Na čtyřech adresách se nenašla překážka ve zkoušeném pohybu 58 otočných křídel. U všech 62 registrovaných oken paprsky zasáhly geometrii. Výsledky platí pro čtyři konkrétní případy ve Windows, Godot 4.7.2, bez vykreslování a zvuku.

[Úplná data po místnostech, křídlech a oknech](space.json) · [První běh](space-build.txt) · [Zpřesnění v nemocnici](space-hospital.txt) · [Obrazové srovnání ze starší 0.18](models.html#rooms)

| Mapa | Kód | Místnosti | Otočná křídla | Okna | Polohy křídel | Kolizní boxy rekvizit |
|---|---|---:|---:|---:|---:|---:|
| Nemocnice | `N113-AAA8T-A` | 15 | 16 | 13 | 1 440 | 161 |
| Kino | `N213-AD4CK-A` | 16 | 13 | 14 | 2 340 | 84 |
| Třídírna | `N313-AD885-A` | 15 | 16 | 14 | 2 795 | 86 |
| Kaple | `N413-AED43-A` | 15 | 13 | 21 | 3 636 | 67 |
| **Součet** | | **61** | **58** | **62** | **10 211** | **398** |

První průchod použil osm logických zón nemocnice. Opakování vzalo všech 15 fyzických místností z `ROOMS` podle [původní mapy](../../src/scripts/level/hospital_level.gd) a [pořizování záběrů](../../tools/latency/field_018/rooms.gd). Tabulka používá tento druhý nemocniční průchod a první běh ostatních map. Vazby na všech 61 položek původního registru byly ověřeny podle mapy a názvu nebo ID. Součty nezahrnují duplicitní měření nemocnice. Započtena jsou dvířka `ReturnsLocker` v třídírně. Posuvný vstup do nemocnice se testoval odděleně.

## Co vyžaduje pozornost

- Uprostřed zavřených [posuvných dveří](../../src/scripts/interact/exit_door.gd) na recepci, X = 6 m a Z = 14 m, hrubá síť našla jeden sloupec s 63 průchody. Šířka 4 cm v logu je rozteč vzorků. Detailní průchod ověřil 241 poloh po 0,1 mm v pásu ±12 mm, vždy v 64 výškách. Pouze přesná středová souřadnice měla 63 průchodů. Už o 0,1 mm vlevo a vpravo paprsky narazily do sousedních panelů. Výsledek odpovídá styku hran. Zbývá zkontrolovat proti světlému pozadí z obou stran a za pohybu.
- Čtyři páry kolizních těles v nemocnici stojí za vizuální kontrolu. U dvou židlí a převráceného vozíku je druhé těleso ve výšce podlahy. Ve čtvrtém páru se suť překrývá s interakční oblastí záměrně zavaleného východu chodby B. Přesné polohy jsou v [logu](space-hospital.txt) na řádcích `PAIR`. Ostatní tři adresy v tomto vzorku neměly žádnou takovou dvojici.
- U zavřených otočných křídel zůstalo v kině deset, v třídírně pět a v kapli sedm jednotlivých průchodů paprsku. Žádné křídlo nemělo více než jeden. V nemocnici se nevyskytly. [Původní kritérium](../../src/tests/door_audit.gd) hlásí závadu při více než šesti na křídlo.

## Rozsah a omezení

Z viditelných sítí a instancí vzniklo 3 593 pomocných kolizních tvarů. Přes 7 822 406 paprsků se prověřily výplně otvorů, stěny a spoj u vstupu. Uzavřená křídla a okna se měřila po 1 cm, stěny po 4 cm. Dveřní test vynechává spodních 2,5 cm. Pro pohyb po 1° používá zmenšený obal křídla bez klik. Samostatná kontrola [provozní kolize](../../tools/latency/clearance_144.gd) porovnává boxy označených rekvizit s fyzikou a zkouší otočení dveří po 3°. Otvory klasifikované jako průchod se automaticky nepovažují za chybu.

Test nepokrývá cestu hráče, dosažitelnost všech stop, otevírání za běhu, nasvícení rámů, průsvit materiálů, proměnlivou fázi deště ani nezávislé vizuální posouzení. Registr oken vychází z `storm.windows`. Neregistrovaná skla a skryté části scény mohou zůstat mimo kontrolu.

## Zdrojová data Blenderu

Blender 5.3.0 otevřel všech devět souborů `.blend` v [adresáři modelů](../../assets-raw/blender) s vypnutým automatickým spouštěním skriptů a bez přístupu k síti. V souborech bylo celkem 1 189 datových bloků sítí a 43 balených obrazových zdrojů. Funkce `bpy.utils.blend_paths` při vyloučení balených souborů nevrátila žádné externí cesty. Počet propojených knihoven byl nulový. Tyto počty mohou obsahovat opakované zdroje. Kontrola nepřegenerovala modely a neposuzovala licenční práva.

## Opakování

Použité otisky SHA-256 byly před spuštěním shodné s předaným sestavením.

- EXE `e2c48fe71eea0350ce56ac6816978121aa4f06516c791a4b08dc11e32e348530`
- PCK `ff02d801a5e27c71d3b7a9ccfbe0ea22438e2d79e092ed69da7f65a8984cbeba`

1. Spusťte vždy oddělenou kopii obou souborů se samostatnými prázdnými adresáři pro APPDATA, LOCALAPPDATA, TEMP a TMP. V kopii uložte [kontrolu čtyř map](space-driver.gd.txt) nebo [přesný průchod nemocnicí](space-hospital.gd.txt) jako `space.gd`.
2. Přidejte do `override.cfg` v kopii sekci `[autoload]` s položkou `AstraSpace="*C:/cesta/k/testu/space.gd"`. Použijte vlastní absolutní cestu. Spusťte `Odlozene-spisy.exe --headless --audio-driver Dummy --fixed-fps 60 --log-file C:/cesta/k/testu/space.log --quit-after 18000 -- --out=C:/cesta/k/testu --data-dir=C:/cesta/k/testu/profil`. Názvy mřížek PNG v logu označují pracovní výstupy vytvořené při tomto běhu.
3. Pro kontrolu zdrojů uložte [kontrolní skript](space-blender.py.txt) jako `blender_check.py` a zadejte `blender --background --factory-startup --disable-autoexec --offline-mode --threads 2 --python-exit-code 5 --python blender_check.py -- C:/cesta/k/repozitari C:/cesta/k/testu/blender.json`.
