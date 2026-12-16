---
title: Ověření Windows 0.19-dev Field 04
date: 2026-12-17
tags: [vyvoj, testovani, v0-19]
---

# Předání · 0.19-dev Field 04

**Interní testování může pokračovat. Vydání je pozastavené.** Zdroj [20c64cd8](https://github.com/Rhazux/3D-Horror-Game/commit/20c64cd803971268765927fb46dba1b55fede02f) · [kontrolní součty](../../CURRENT.json) · [galerie](../../docs/atlas-0.19/field04/README.md) · [výsledky bez řešení](../../docs/atlas-0.19/field04/checks.json) · [Steam](../../STEAM_READINESS.md)

## Co hráč otevře

- Ve Windows má soukromá zkouška identitu `019-F04c-20c64cd8-e93b301c`. Ve hře se zobrazuje **0.19-dev Field 04**. Všechen obsah ZIPu patří do jedné složky vedle `Odlozene-spisy.exe`. Veřejně lze dál zdarma stáhnout [Ledger 05](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/0f78794e9fd43f3817e4a9dece07e6fe07f00c31).
- Editor Godot 4.7.2 otevře [projekt](../../src/project.godot). Kořen repozitáře je vault. Starší potvrzení F5 platilo pro Field 03. Původní editor zůstal otevřený bez simulovaných úhozů. Zkoušky 04c proběhly v samostatných procesech.
- Esc → Service record ukazuje postup a náhled další výbavy. K otevře výdejnu, B stěnu spisů. V J lze jít z vlastní poznámky na konkrétní místo na pásku. Doklady připojuj k jednotlivým otázkám. Odevzdání probíhá u východu.
- **Lidská přejímka je neověřená.** Počet nezávislých hráčů, schválených poslechů a finálních hlasových výkonů je nula. Žádné hodnocení zábavnosti, chuti hrát dál ani srozumitelnosti jsme nevyplňovali.

## Co ověřil poslední balíček

| Oblast | Důkaz a hranice výsledku |
|---|---|
| 04c Windows · splněno | Windows x64, vlastní High H, Godot 4.7.2, Forward+ Vulkan 1.4.357, RTX 4060 Laptop GPU. 27/27 souborů po rozbalení, 1 433 položek PCK. Souborový strom hry `fa1c85a17fe292fc41b1cf57fccab4f353a25e53`. Čistý start i kopie zástupce s odděleným profilem skončily kódem 0. |
| Kino N218-AAAAA-A · splněno technicky | Skutečná grafická scéna Windows 04c, 1280 × 720, 569,5 m. Ovladač prošel ze služebny na místo, otevřel originály, přehrávač i rub listin a zkontroloval oba kufříky. Doložil 3/3 odpovědí, 31/31 nálezů a 12 příloh. V archivu zůstalo 57 polohových klíčů a stejný výsledek. Jeden zápis výplaty 165 XP a 45 mincí. Postup z 1 na 2. Žádná chyba v logu tohoto běhu. Ovladač znal strukturu případu, používal řešitele a u kazety vycházel z viditelných údajů. |
| AP-2 · splněno technicky | 04c, 1920 × 1080, přímý mix. Řízená ukázka otevřela kazetu přes zkušební volání, přenesla repliku i poznámku, vrátila se z deníku na 00:15 a vybrala ruch při hlasitosti nula. Délka záznamu 35,67 s. Je to výřez postupu, nikoli celý případ bez zvuku. |
| Ukládání · splněno v rozsahu testu | 20c64cd8 obnovil jeden čekající zápis, odmítl starý a při poškozeném hlavním souboru použil předchozí platnou kopii. N6 historie ze 16 kombinací, každá po 100 výjezdech, se shodují v souvislém běhu i při restartu v polovině včetně záloh. Test starých kódů N7 48/48. Tento test nenahrazuje dva večery hraní po opravě instalace. |
| Ovladač tras · rozsah | Windows 04c bez vykreslení, 48/48 případů N8, 176/176 odpovědí. Každá ze 16 kombinací mapy a obtížnosti se zkoušela se základní výbavou, po restartu a s placenou přípravou a restartem. V 80 spuštěních nebylo chybové hlášení ani varování. Test ověřil archiv, účtenku a u placených služeb jediný odečet. Automat použil řešitele a u zvukové otázky přímo výsledek hodnoticí funkce. Nekontroluje nezávislou dedukci. |
| Účet a výdejna | Test kariéry zahrnuje tarify, nákupy, obnovení účtu i staré nároky. Snímky nákupu Angle stop ukazují 40 − 30 = 10. [Dřívější spojený pokus](overeni-field03.md) dokumentuje jeho použití ve druhé hře. [Srovnání skinů](../../docs/atlas-0.19/journal/index.html) pochází ze starší kontroly. Nové ověření všech kombinací povrchů není uzavřené. |
| Přístupnost a další stroje · neověřeno | Výběr zvuku v přepisu funguje bez poslechu. Nezávislé dokončení za těchto podmínek, odlišné monitory, ovladače, další GPU a dlouhá relace čekají na přejímku. |

## 17. 12. 2026 · Dodatečné kontroly 04c na exportu 20c64cd8

- **Celý záznam N218-AAAAA-A.** Při dalším grafickém průchodu ušel automat 568,5 m. Výsledek 3/3, 31/31 nálezů, 12 podkladů, 57 ověřených klíčů v archivu a výplata 165 XP a 45 mincí. Log zůstal bez chyb a varování i se zapnutým záznamem. Soukromé video trvá 382,386 s. Všech 4 100 vzorků obrazu po dekódování odpovídá časovým značkám podle počtu vzorků herního mixu zaokrouhleným na milisekundy. Úvodní obraz je podržený od začátku. Záznam obsahuje proměnlivé rozestupy mezi snímky včetně pauz při načítání. Automat rychle vybral všech 24 úseků přepisu. Pro poslech použij samostatný klip AP-2.
- **N216-AAAAA-A.** Dvě dílčí cesty prošly okolo stejných tří stanovišť jako ve Field 02, až k sedmému cíli. S ukládáním obrazů i bez něj skončily kódem 0. Při spuštění jsme požádali o 1280 × 720, hra ale u otevřených dokumentů hlásila okno 1920 × 1080. Chyba se znovu neprojevila. Shodu podmínek ani původ chyby jsme neprokázali.
- **[Výdejna po restartu](../../docs/atlas-0.19/field04/README.md).** Samostatná zkouška v exportu přes K a potvrzení nákupu. Z 80 mincí zůstalo po úpravě svítilny 55, po úpravě fotoaparátu nula. Oba povrchy měly samostatnou účtenku i v dalším procesu. Fotografie zachycují kufr, výdejnu a oba nástroje v ruce. Kód N216-AAAAU-A se použil pouze k výjezdu.

## Kontrolní běhy během vývoje

**Field 03 · 4307ccdd.** Původní přerušený záznam wayA zůstal beze změny. Obsahuje selhání při čtení stavu zanikající scény a cíl mimo mřížku. Dva další předčasně ukončené pokusy uvolnily prostředky nečistě. Ovladač nově kontroluje živou scénu, hranice mřížky a dostupnost potvrzení. Opakované záběry N217-AAPYM-A a N217-AAPZM-A dosáhly posledního stanoviště. U vlastních úplných zkoušek po 387,4 a 369,3 metrech první potvrzení předběhlo blokaci dalšího stisku. Oba rozehrané pokusy po obnovení a vyčkání na aktivní tlačítko skončily 3/3. Videa těchto dvou tras nekončí výplatou. [Snímky a rozdíly](../../docs/atlas-0.19/field04/README.md).

**Field 04 · 5a07a6da.** Kino se uložilo jako vyřešené, ale název pomocné značky animace výplaty obsahoval pomlčku. Oprava a6830498 používá v metadatech otisk ID běhu. Ověření nadále kontroluje skutečný popis otázky, nikoli chybějící klíč překladu.

**04a · a6830498.** Deset tisíc různých kódů N8, 625 na každou dvojici mapa a obtížnost, 36 706 otázek. Před přijetím proběhlo 146 opakování. Rekonstrukce z kódu a validace JSON prošly. V této sadě se testovala rodina dated a 12 scén. Nové série nevznikaly přehráváním těchto přímých volání. Čtyři dřívější služby na N7 prošly potvrzením, uložením, opětovným otevřením a stejným účtem. Při startu se 45 mincemi po restartu zůstalo 30 za přípravu, 25 za prioritu laboratoře, 30 za společný identifikátor a 35 za konzultaci. U konzultace propojení vytvořil ovladač voláním herní funkce. První matice chybně vyžadovala druhý kufřík i mimo odpovídající scénu. Další pokus odhalil skutečnou nedostupnost přípravy u nových formulací N8.

**04b · dc8d8b5d.** Služba páruje dvě už přečtené listiny podle čísla spisu. Před přečtením druhé nic nenabídne. Zkouška 48 rozložení kontroluje i stabilitu po otočení. Přes 5 × 100 požadavků na generátor připadlo 404 na hlasové scény a pět kandidátů bylo vyřazeno. V jednotlivých mapách byly tři nahrávky, nejmenší odstup tři spisy. Ve smíšené řadě dvanáct. Dvacet testů ověřilo výsledek, obnovu a odmítnutí úseku s pozměněným časem. Samostatný běh historie nalezl osm platných záznamů a devátý v dočasné kopii. První oprava porovnávala rozdílné číselné typy JSON. Konečná verze ověřuje přesný zápis a návaznost před načtením.

## Co stále blokuje vydání

- **Vulkan, technická přejímka nesplněna.** V úplném videu z 04a bylo 115 hlášení `uniform_set` mezi odečty kolem 33–80 s u průchodu po první listině. Šest kontrolovaných vzorků 320, 380, 445, 480, 520 a 560 ukázalo sál, průchod a chodbu. Počet chybových hlášení nelze převést na počet vadných polí. Bez záznamu stejný spis na 04a, 04b a 04c doběhl bez těchto chyb. Příčina není prokázána. Vývoj potřebuje zachytit jméno průchodu a identifikátor sady při zneplatnění a prověřit sestavu s původním rozlišením. [Starší kontrola a postup](../../docs/atlas-0.19/vulkan.md). Starší diagnostický záznam 04a má obrazovou časovou osu přizpůsobenou délce zvuku. Pro kontrolu časování používej samostatnou ukázku AP-2 a originály.
- **RendererDummy.** Po restartu N128-AAPYQ-A na 04a se projevila duplicitní inicializace DummyMesh RID. Lokální zdroj enginu používá pro DummyMesh fond bez zámku. Od 04b na tomto rendereru modely čekají na běžné načtení scény. Změna odstraňuje souběh přednačítání v testu. Na 04c se N127-AAPX8-A dokončil bez chyb třikrát včetně placené i základní varianty po restartu. N216-AAAAA-A bez obrazu dosáhl 2/2. Příčinná souvislost s dřívější chybou N127 není potvrzena. Grafická cesta se neměnila.
- **Prostor a výtvarná přejímka nesplněné.** Ověření 04b na čtyřech adresách a samostatná nemocnice skončily 0, celkem 2 095 988 a 1 981 392 paprsků. V 04c byl střed recepčních dveří uzavřený bez viditelné bílé spáry z obou stran. Zkouška nastavila křídla do čtyř poloh a použila dočasné světlé pozadí. Dva převrácené kusy nábytku mají spodní hranu kolizního objemu 30 mm pod podlahou, vozík přibližně 35,8 mm. U suti se objem překrývá o 0,40 m s blokací konce chodby B. Snímky ze dvou úhlů ani paprsky nedokládají chybu průchodu u těchto čtyř kontaktů. N348-AAPZJ-A v třídírně na Expert po restartu dosáhl 4/4 bez varování. Přesná příčina původního upozornění v sektoru R zůstává otevřená, stejně jako ruční přejímka [místností, modelů a úchopů](../../docs/atlas-0.19/models.html). Historický [prostorový audit](../../docs/atlas-0.19/space.md) se týká starší revize.
- **Angličtina a práva nesplněné.** Jedenáct obsazených ID má syntetické hlasy, včetně jedné anonymní oběti. Dvanáct scén a dovětek obsahují 66 replik, ve dvou zvukových mixech. Jde o 13 scénářů, nikoli 26 odlišných hereckých výkonů. U ostatních postav, alternativních přednesů a tváří chybí plné pokrytí i kontrola identity. Ověřených komerčních hlasových licencí a nezávisle schválených přiřazení portrétů je nula. Vlastník ověří [původ materiálů](../../docs/steam-019/rights.md) a schválí finální obsah.
- **Hratelnost jako celek není potvrzena.** Vývoj musí rozšířit logicky odlišné možnosti a dokončit přejímku práce s nástroji a skutečnou geometrií. Nezávislí hráči mají po průchodu sami popsat první vodítko, změnu názoru a důvody obvinění. Zvukový pozorovatel zaznamená přesný začátek a konec nejasné věty. Výsledky nejsou předvyplněné.
- **Steam neověřen.** Pouze místní Preview a zástupná ID. Bez účtu, uploadu, komerčního schválení nebo příslibu FPS. Test výkonu zůstává odložený.

## Opakování bez profilu hráče

V samostatném procesu nastav APPDATA, LOCALAPPDATA, TEMP a TMP na nové soukromé cesty. Spusť z kořene s nainstalovaným Godotem 4.7.2, jedinečným cílem pro každý běh a naimportovanými zdroji. Grafická scéna vyžaduje zobrazení. Pro test skutečných hlasů je nutný lokální obsah AP-2.

```powershell
godot --path src res://tests/field_recording.tscn -- --data-dir=<new1> --dest=<new1>
godot --headless --path src res://tests/field_07_test.tscn -- --data-dir=<new2>
godot --headless --path src res://tests/field_series.tscn -- --data-dir=<new3>
python tools/latency/field_019/history.py <godot.exe> <new4> --parallel
python tools/latency/field_019/verify.py --self-test --package <private-zip>
```

Hodnoty v ostrých závorkách nahraď cestami v uvozovkách. Plné záznamy obrazovky, soubory úloh, soukromý ovladač s řešením a marketingový adresář zůstávají mimo Git. [Starší kontrolní bod](overeni-field03.md) · [[denik-vyvoje]] · [[export-a-synchronizace]] · [[graphify]]
