# Odložené spisy · 0.19-dev Field 09

18. 12. 2026 · [Ověření](wiki/vyvoj/overeni-field09.md) · [Manifest](CURRENT.json) · [Galerie](docs/atlas-0.19/field09/README.md) · [Zdroj](src/project.godot)

Vývojový export `019-F09-1caff925-b1237da5`, zdroj `1caff925a9e203387a2d4ce44681aa58e6d1936d`. Spouštěj přes F5 v Godotu 4.7.2. Kódy s příponou -P1 rozšiřují historii směny a rozmístění stop. Při opravách zachovej původní kódy a odděleně kontroluj zrak, sluch, pomoc po restartu a archiv. Ověření zahrnuje 10 000 datových spisů a 48 automatických průchodů.

**Vydání pozastaveno.** Prioritou další nezávislé zkoušky je čitelnost svědectví a srozumitelnost nahrávek. Zbývají také přístupnost, dlouhé relace, práva k materiálům a schválení vlastníkem. Soukromé hlasy ani Windows balíček Field 09 do veřejné distribuce nepatří. Veřejný Windows je 0.18-dev Ledger 05.

## Archiv · Field 08

17. 12. 2026 · [Ověření](wiki/vyvoj/overeni-field08.md) · [Manifest](CURRENT.json) · [Zdroj](src/project.godot) · [Galerie](docs/atlas-0.19/field08/README.md)

Pokračuj z `development/astra-0.19` nebo z odpovídajícího novějšího stavu výchozí větve. Zkontroluj graf, pracovní strom, manifest a zálohu. Ověřený herní zdroj `e12024b7`, soukromý export `019-F08-e12024b7-8e19532a`. Godot 4.7.2, Forward+, High H. Pro hru používej F5, testuj s oddělenými daty.

1. Pro dávku [nezávislého čtení](tools/latency/field_019/README.md) ověř pořadí uzamčení a hodnocení. Řešení neotvírej před odevzdáním. Nezpřístupni historii směn během pátrání.
2. Zkus zkonstruovat rovnocenná vysvětlení i po odebrání všech kopií jednoho zdroje. Rozšiř kontrolu o dobové překážky a skutečné možnosti svědka něco vidět či slyšet. Uchovej původní kódy N1–N9.
3. K automatům doplň nezávislé hraní bez znalosti výsledku. Zvlášť zkontroluj uložení a obnovu, soukromé hlasy a práva. [Vydání pozastaveno](STEAM_READINESS.md). Zachovej odloženou optimalizaci FPS i původní nemocnici.

Nové spisy N9 používají vydání scény 4. Rozložení se odvíjí od kódu a fyzicky dostupných míst. Při načtení starého uložení se respektuje jeho verze scény. [Původní zkoušky směn](wiki/vyvoj/overeni-field07.md).

<!-- history -->

## Historie · Field 06 a starší, do 17. 12. 2026

### Odložené spisy · 0.19-dev Field 06

17. 12. 2026 · [Ověření](wiki/vyvoj/overeni-field06.md) · [Manifest](CURRENT.json) · [Atlas](docs/atlas-0.19/field06/README.md) · [Podmínky vydání](STEAM_READINESS.md)

Pokračuj v `src/project.godot` v Godotu 4.7.2, Forward+ Vulkan High H. Větev `development/astra-0.19`. Herní zdroj `41642f0e9554e6e9a6f7118fcb567c028d2365ec` odpovídá soukromému sestavení `019-F06-41642f0e-fec7d602`. Hra je jedna, první adresou je původní svatá Anna. Veřejný Windows balíček zůstává 0.18-dev Ledger 05. Při kontrole použij vlastní APPDATA, LOCALAPPDATA a oddělené `-- --data-dir=…`. Zachovej minulý funkční export i výchozí profil.

Zopakuj `res://tests/access_hud.tscn`, `res://tests/field_travel.tscn` a sledování klíčů přes `tools/latency/field_019/walk.gd`. Starý soukromý film5.gd čte uvolněný uzel. Nově užívej záznam s `--capture-record`. Detailní důkazy a testovací archivy patří mimo Git. Zbývá rozlišit historická oprávnění jednotlivých osob ke dveřím a nezávisle zkontrolovat jednoznačnost odpovědí. Žádné automatické vydání ani měření FPS.

<!-- history -->

## Historie · stav před Field 06, 17. 12. 2026

### Odložené spisy · 0.19-dev Field 05

17. 12. 2026 · `development/astra-0.19` · [manifest](CURRENT.json) · [ověření](wiki/vyvoj/overeni-field05.md) · [galerie](docs/atlas-0.19/field05/README.md)

Herní zdroj `13c0542fadcba025c813a90ff49f9d6ca449e286`, strom `6e6bde54214798140927b8bd16aa1cc4a7ced84b`, export `019-F05-13c0542f-a0189c76`. Pracovní Windows sestavení na High H je soukromé. Hlasové soubory v assets/ap2 jsou místní. Záloha před 05 má jméno backup/field04c-d5d712a2. Pracuj s odděleným profilem a vývojovým postupem v [AGENTS.md](AGENTS.md).

Začni diagnostikou pádu 0xC0000005 na trase N119-ACY2B-A ke druhému klíči. U exportu s externím ovladačem tři opakování prošla. Ověř také N349-ACZC9-C a umístění výdejního okna v R. Potom je třeba doplnit časové úseky mezi událostmi v nc_gen_v9.gd podle skutečné průchodnosti dveří. Ověř včetně návratu, že záznam nepřenáší potvrzená fakta přes půlnoc na chybný den. Zachovej N1 až N9. Dál rozšiř nezávislé odvození z pásky i na ostatní otázky. Při zaslepeném hraní zůstává klíč uzavřený až do odevzdání.

<!-- history -->

## Historie · před Field 05

### Odložené spisy · 0.19-dev Field 04

16. 12. 2026 · `development/astra-0.19` · [aktuální identita](CURRENT.json) · [předání](wiki/vyvoj/overeni-field04.md)

Zdroj `20c64cd803971268765927fb46dba1b55fede02f` je podkladem soukromého balíčku `019-F04c-20c64cd8-e93b301c`. Kořen repozitáře je vault. V Godotu 4.7.2 otevři [projekt](src/project.godot), Forward+ Vulkan. Zachovej práci otevřeného editoru. Testy spouštěj nad vlastními daty s izolovanými APPDATA, LOCALAPPDATA a volbou `-- --data-dir=...`. Nedotýkej se živých profilů.

Nejdřív zopakuj zkoušku přes [návod](wiki/hra/navod-pro-hrace.md), poté ověř vazbu nové citace na konkrétní záznam v `src/tests/field_recording.tscn`. Kód N7 musí i po aktualizaci zůstat N7. Archiv Field 03 ani přerušenou trasu nepřepisuj. Pro poslech používej samostatnou soukromou sadu. Z veřejného klonu samotného není možné obnovit zkušební hlasy.

[Kontroly](docs/atlas-0.19/field04/checks.json) · [Zbývající práce](STEAM_READINESS.md) · [Graf](wiki/technika/graphify.md)

<!-- history -->

## Historie · před Field 04

### Odložené spisy · 0.19-dev Field 03

**Windows x64, High H, soukromá zkušební verze** · [Manifest](CURRENT.json) · [Ověření](wiki/vyvoj/overeni-field03.md) · [Obrazový přehled](docs/atlas-0.19/field03/README.md)

Kořen repozitáře je vault Obsidianu. Otevři `src/project.godot` v Godotu 4.7.2. Hlavní scéna je `res://scenes/records_office.tscn`. Zdroj sestavení je [4307ccdd](https://github.com/Rhazux/3D-Horror-Game/commit/4307ccdda80723d570770b449c0605bcce170f30). Nejdřív si přečti AGENTS.md a graf. Před testem přesměruj APPDATA, LOCALAPPDATA a --data-dir do prázdné soukromé složky. Pro běžné hraní jsou parametry testu vypnuté. Soukromá sestavení, odpovědi a testovací data zůstávají mimo Git.

Navazuj u fyzické rekonstrukce výhledu v kině, dosud dostupné jako nákres v dopise. V druhém průchodu ověř věrohodnost pohybu při zvednutí krytu a zda jsou výzvy ke změně nástroje srozumitelné hráči bez předchozí znalosti. Před vydáním vyžádej ověření práv a projdi [přípravu Steamworks](STEAM_READINESS.md).

<!-- history -->

## Historie · před Field 03

### Odložené spisy · 0.19-dev Field 02

Aktuální hra a kořen Obsidianu jsou v tomto repozitáři. Vývojová větev `development/astra-0.19`, zdroj `412eb407d9d286f6baf0b58e433e856326dec1a7`, strom `src` `aa6362fcd7cc553668700dd88a26a66cdec5e5e9`. Anglický titul je Shelved Files. Výchozí mapa zůstává původní nemocnice sv. Anny. V editoru Godot 4.7.2 otevři `src/project.godot` a použij F5. První scéna je `records_office.tscn`.

Nový test [High H](docs/atlas-0.19/opaque/README.md) používá aktuální zdroj a vlastní šablonu. Starší soukromý Field 02 R5 v manifestu patří k revizi `1f3ac852`. Pro nové testy se drž dvojic EXE a PCK uvedených v [postupu](tools/latency/field_019_opaque/README.md).

1. Přečti [aktuální stav](wiki/vyvoj/stav-0-19.md), [přehled kontrol](docs/atlas-0.19/README.md) a [Graphify](wiki/technika/graphify.md). Pro výstroj začni u `field_shop.gd` a `kit_preview.gd`, pro nový případ u `nc_gen_v6.gd`. Inkoust, záložky a textury sdílí obchod s `case_journal.gd`.
2. Rozlišuj [veřejný Windows R5](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/0f78794e9fd43f3817e4a9dece07e6fe07f00c31) a soukromý Field 02 v [manifestu](CURRENT.json). Poslední šablona je Godot 4.7.2 High R5 s úpravami rendereru. ZIP, účty a předávací balík s řešeními nepatří do veřejných zdrojů. Vnější záznam obsahuje SHA předání.
3. Pro další kontrolu použij vyhrazená data přes `-- --data-dir=<absolutní-testovací-složka>`. Začni kontrolou otevření rubu s proměnlivou dobou snímku, mezery na spoji vchodu a obměny téměř stejných postupů. Změnu generátoru drž odděleně od rekonstrukce starých kódů. Ověř opakovaný nákup, uložení a návrat do archivu. [Prodejní podmínky](STEAM_READINESS.md) zůstávají otevřené.

<!-- current-field-02 -->
<!-- history -->

## Historie do 15. 12. 2026

## Odložené spisy · 0.18-dev Ledger 05 · High R5

[**Stáhnout hru pro Windows x64**](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/0f78794e9fd43f3817e4a9dece07e6fe07f00c31) · [Galerie před a po](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/94cdb59a607dda3029635ffa2030fbaade1a9274)

[Stav](wiki/vyvoj/stav-0-18-r5.md) · [48 dvojic a rozbor propadů](docs/atlas-0.18/high-r5/index.html) · [Časy snímků na čtyřech mapách](docs/atlas-0.18/high-r5/README.md) · [Zdroje šablony](tools/engine/README.md)

Zdroj vykreslování je [`45852b828`](https://github.com/Rhazux/3D-Horror-Game/tree/45852b828069913ce1a1e20077b95aefb806b616). Ověř `CURRENT.json`, větev `development/astra-0.18` a projektový graf.

V Godotu otevři `src/project.godot`. F5 spustí služebnu s vykreslováním editoru. Pro měření použij Windows EXE z balíčku High R5. Odložené spisy a Shelved Files jsou jedna hra. První mapou zůstává původní nemocnice sv. Anny s kostkovanou recepcí.

Při otočce za běhu v chodbě A vyšel průměr 126,7 → 127,0 FPS a 1% low 102,3 → 100,4 FPS. Do 8,33 ms se v R5 vešlo 72,6 % snímků otočky. Stabilních 120–144 FPS se zatím nepodařilo dosáhnout. Při otevření prvního dokumentu v nemocnici se nejdelší snímek změnil z 10,58 na 7,75 ms. V kapli vyšlo 10,22 → 7,72 ms a u přehrávače AP-2 na sesterně 11,34 → 9,45 ms. Jde o mediány tří jízd na každé verzi. Sleduj úsek 2490 až 2601 v N113-AAA8T-A a nezaměňuj výpočet GPU s intervaly snímků. V nemocnici se otevírají nálezy kolem kroků 1371, 1588 a 3042. Diagnostiku vstupů a uložení spouštěj na odděleném profilu pomocí generátoru `tools/latency/field_01809/check_open.py`. Podrobná data jsou v galerii. Nespouštěj snímání při měření FPS.

<!-- history -->

## Odložené spisy · předání 0.18-dev Ledger 05

[**Stáhnout hru pro Windows x64**](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/b5d743d5d3a8625646e2a5ea2aca29e0121453d3) · [Galerie před a po](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/7db26d5d07879b176611135dcb36f7af72b08edf)

[Stav](wiki/vyvoj/stav-0-18-5.md) · [Výsledky](docs/atlas-0.18/ledger05/README.md) · [Manifest](CURRENT.json) · [Graphify](wiki/technika/graphify.md)

Zdroj sestavení je [`6e6fc47c6`](https://github.com/Rhazux/3D-Horror-Game/tree/6e6fc47c6c7bbe1ce2165d2b21e224f9658f796f). Pokračuj z aktuální historie větve main. Distribuční větve obsahují hotové balíčky. Použij `git status`, `git ls-remote --symref origin HEAD` a projektový graf.

Odložené spisy a Shelved Files jsou jedna hra. F5 nad `src/project.godot` otevře služebnu. První mapou zůstává původní nemocnice sv. Anny s kostkovanou recepcí. Výkon porovnávej na Windows EXE, protože běžný editor nemá úpravy renderování z `tools/engine`. Vývojové testy pouštěj pouze v dočasných profilech.

Nejdřív zopakuj trasu `N113-AAA8T-A` v okolí kroků 2513, 2600 a 2751. Sleduj čas neprůhledných povrchů a přesunu SDFGI. Udrž rozlišení, všechny vzorky, stíny a detaily. 1% low v chodbě A zaostává a stabilních 120–144 FPS není potvrzeno. Při dalších zásazích ověř spoušť při pohybu i těsně před ukončením hry.



## Starší předání 0.18-dev Ledger 04

[**Stáhnout hru pro Windows x64**](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/880505adc43cc78646717b8316d7ee9658529d70) · [Galerie před a po](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/4ecadf0530bb731fff60c17a4b8aeb262cc86621) · [Čtyři adresy za 48 sekund](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/4ecadf0530bb731fff60c17a4b8aeb262cc86621/adresy04.mp4)

[Stav](wiki/vyvoj/stav-0-18.md) · [Manifest](CURRENT.json) · [Testy](wiki/technika/testy.md) · [Graphify](wiki/technika/graphify.md)

Vycházej z poslední ověřené hlavní větve navazující na zdroj exportu `50f49733d9414fccfa9394ecde5492bdb4bf21ac`. Herní zdroje, distribuce Windows a atlas mají samostatné revize. Zkontroluj `git status`, `git ls-remote --symref origin HEAD` a graf dřív, než začneš měnit zdroje. Nespouštěj vývoj z větví distribution. Zkontroluj testy nezávislého profilu. Odložené spisy a Shelved Files jsou jedna hra. F5 na `src/project.godot` vede do služebny. První mapou je původní nemocnice sv. Anny.

První úkol pro pokračování je ověřit čitelnost na fyzickém malém displeji a první samostatné použití příloh. U výkonu zopakuj otočky a přechody v nemocnici se stopou GPU, bez snížení kvality. Dosavadní limity jsou v [přehledu](docs/atlas-0.18/meze.md).



## Archiv předávacích poznámek

Následující cesty, čísla verzí a pokyny pro starší vydání jsou historické.

### ASTRA – START HERE · Odložené spisy · předání 10. 12. 2026

**Odložené spisy a Shelved Files jsou jedna a tatáž hra.** Nevytváříme novou hru. Původní nemocnice sv. Anny (St. Anne's Hospital) zůstává první mapou.

## Kde je skutečný projekt

- GitHub: https://github.com/Rhazux/3D-Horror-Game
  - větev `development/opus-2026-12-09`; předávací checkpoint je commit `4cb560a` (kód, wiki) a za ním commit s touto opravou dokumentace (SHA ve zprávě předání a v souboru `CHECKPOINT.txt` v ZIPu)
  - samostatnou větev `handoff/astra-2026-12-10` a značku `checkpoint-astra-2026-12-10` se z mého prostředí nepodařilo nahrát (GitHub/proxy odmítl nové reference, HTTP 403). Založ je sama: `git branch handoff/astra-2026-12-10 4cb560a && git tag -a checkpoint-astra-2026-12-10 4cb560a -m "Předání Opus → Astra"`. Rozpracovaný stav, ne vydání.
- Předávací ZIP s celým projektem: na PC `D:\Codex\Predani-Astra-2026-12-10\` (SHA-256 vedle ZIPu)
- Verze 0.14.0-dev, Godot 4.7.2. Otevři `src/project.godot`.
- Obsidian: otevři kořen repozitáře jako vault, začni [wiki/vyvoj/PREDANI-PRO-ASTRU.md](wiki/vyvoj/PREDANI-PRO-ASTRU.md).
- Starší pracovní kopie `D:\Codex\Odlozene-spisy-0.13.4\projekt` **není aktuální** – nejdřív si v ní stáhni větev výše.

## Co jsem právě dokončil

Audit a opravu všech dveří, zárubní a otvorů na čtyřech mapách. Křídla teď sedí v zárubních se spárou 3 mm, mají doraz a panty na ose a otevírají se bez průniku. Venkovní dveře adres stojí ve skutečném otvoru a za zamčenými dveřmi chodby A je zatopené schodiště. Kód je hotový a ověřený v Linuxu (fyzikální audit + snímky). Ve Windows buildu ověřený **není**.

## Kde jsem skončil

Po regresních testech (PASS) jsem pouštěl průchod `tests/v3_acceptance.gd`. Ten padá na startu, protože test ještě volá odstraněný `game.circuit`. Chyba je v testu, ne ve hře. Zastaveno na pokyn k předání.

## Co udělat jako první

1. Stáhnout větev `development/opus-2026-12-09` a ověřit, že obsahuje commit `4cb560a`.
2. `python tools/graphify/refresh.py` na PC (Graphify se v mém prostředí nedal nainstalovat), commitnout `graphify-out/graph.json`.
3. Opravit `game.circuit` v `tests/v3_acceptance.gd` a projít `N113-AAA8T-A`, `N213-AD4CK-A`, `N313-AD885-A`, `N413-AED43-A` (i s `--door-test`), vždy s `--data-dir` v izolované složce.
4. Exportovat Windows build a projít dveře na všech mapách z obou stran.

## Co ještě zbývá splnit

- Ověření dveří ve Windows, lancetová okna kaple (bouřka je nevidí).
- Optimalizace podle A/B měření (světla a GI; hra je omezená GPU).
- Matice 32 kombinací ve Windows, kino `N223-AD5JS-A`, lidský poslech atmosféry.

Podrobně (hotovo / rozpracováno / nezačato): [PREDANI-PRO-ASTRU.md](wiki/vyvoj/PREDANI-PRO-ASTRU.md), kap. 3 a 9.

## Spuštění, testy, export

- Hra: Godot 4.7.2 → `src/project.godot` → F5.
- Testy: `godot --headless --path src res://tests/regression_test.tscn`, `english_case_test.tscn`, `dread_test.tscn`, `door_audit.tscn -- --out=DIR`. Snímkové testy přes xvfb a lavapipe (příkazy v předání, kap. 10).
- Export: `cd src && godot --headless --export-release "Windows Desktop" ../builds/X/Odlozene-spisy.exe`.
- Poslední Windows build: `D:\Codex\Opus-0.14\build\` (stav `2161ceb`, bez oprav dveří). Předchozí ověřený ZIP: `D:\Codex\Opus-0.14\Odlozene-spisy-0.14.0-dev-windows.zip`.

## Pravidla od uživatele (stále platí)

Nemazat ani neměnit `profile.json`, `.bak`, archiv, historii ani rozehraný slot. Testovat jen s odděleným `--data-dir`. Nepřepisovat historii a nemazat větve, značky ani vydání. Do repozitáře nedávat tokeny, hesla ani osobní data.
