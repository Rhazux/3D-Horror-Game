# Kino · Diagnostika vykreslování ve Field 02

**Stav je otevřený.** Během záznamu případu `N216-AAAAA-A` Godot ohlásil 34 selhání při navázání sady prostředků pro kreslení. Jde o počet volání. Z výpisu nelze určit počet dotčených snímků, konkrétní objekt ani příčinu. Automatizovaný průchod pokračoval do výsledku 2/2 při 29 nálezech a znovu načetl výsledek z archivu. Přísná kontrola záznamu selhala.

- Windows x64, Godot 4.7.2 s vlastní šablonou, Vulkan 1.4.357, Forward+, NVIDIA GeForce RTX 4060 Laptop GPU. Okno 1280 × 720, parametr `--max-fps 60`. Záznam používal stereofonní herní mix 48 kHz a časovou základnu 24 Hz.
- [Soukromá verze 0.19-dev Field 02](../../CURRENT.json), zdroj `1f3ac852ca08e68bb2b5268164758144a5fe91ea`, SHA-256 PCK `b05fe9f2a22a9ae27cdc2b6a502fbd1829c7c0a0c96d8937770985f9293b004f`.
- Stejná hláška v `process.log` a `engine.log` označuje tentýž běh. Do součtu ji zahrnujeme jednou. Hlášení zní `ERROR: Parameter "uniform_set" is null.` v `RenderingDevice::draw_list_bind_uniform_set`, `rendering_device.cpp:5787`.

## Časová stopa

| Okno záznamu | Řádky v process.log | Hlášení | Události kolem chyby |
|---|---:|---:|---|
| 85,50 až 90,75 s | 35–44 | 5 | Zavření po nálezu `ambient_C`, pokus o cestu k další stopě, před otevřením `neuplna` |
| 90,75 až 95,75 s | 49–106 | 29 | Zavření po nálezu `neuplna`, před otevřením `scene_photos` |

Externí test zapisuje `VIDEO (1280, 720) vykreslení uložené_snímky / index`. Okraje intervalů vycházejí z indexů 2052, 2178 a 2298 dělených 24. Index vychází z odebraných vzorků zvuku. Řádky `VIDEO` vznikají až po každých 120 uložených obrázcích. Okolní řádky vymezují interval, přesný čas chyby GPU neobsahují. Při čtvrtém zavření byl hráč v X/Z 1,44 / 5,80 m, při pátém 2,80 / 8,65 m a u šestého nálezu 3,83 / 8,06 m. Záznam neuvádí transformaci kamery v okamžiku selhání.

## Co je na snímcích

Kontrola 14 vzorků z videa v sekundovém odstupu od přibližně 84,5 do 97,5 s ukazuje v první skupině otevření dveří pokladny, průchod a otočení. Po odběru zůstává v ruce páska. Kolem 92,5 s je vidět kniha návštěv, kolem 93,5 až 95,5 s návrat do místnosti a otočení u stejných dveří. Poté postava zvedá fotografii. Vzorky ukazují scénu nebo stránku. Záznam nelze použít jako důkaz bezchybnosti každého snímku.

Kontrola videa v délce 464,939 s uvádí 11 159 dekódovaných snímků. Pět úplně černých snímků leží jinde, na indexech 99 a 11 155 až 11 158. Detektor v dotčených intervalech neoznačil zmrazený obraz. Uložilo se 10 242 zdrojových záběrů z 35 310 průchodů obsluhou vykreslení, proto video nemůže obsahovat každý stav hry. Pro ověření původu zůstávají následující otisky SHA-256.

- Log procesu · `02719148fdd71b95b211d9bf61e72e8b8bbdaa74955dcd0358f337da88e1830d`
- Log enginu · `34ffc78a2f30bf6738358536879c74b88f354d7bd18865948bd8520bab94dd0a`
- Složené video · `18f6733765860b642fe1e34e8c3e688dd8387f319b81fc50e1696a806f8ba67b`

## Co se v této části hry mění

- [Otevření a návrat](../../src/scripts/cases/case_game.gd#L735) přepíná ovládání, pauzu, HUD, držený model a nosič dokumentu. [Deník](../../src/scripts/cases/case_journal.gd#L433) se po animaci schová a vyšle `closed`. [Ruce](../../src/scripts/cases/field_grip_view.gd#L291) používají vlastní 3D obraz. [Terminál](../../src/scripts/cases/field_terminal_shell.gd#L30) při skrytí zastaví aktualizace svého obrazu a během animace žádá jednotlivé snímky. [HUD](../../src/scripts/ui/hud.gd#L29) při návratu opět zahrne [filtr čtoucí vykreslenou obrazovku](../../src/assets/shaders/post.gdshader#L5).
- [U dveří](../../src/scripts/interact/hinged_door.gd#L104) vybrané modely používají pro zakrývání vzdálených objektů spodní neprůhlednou část. Během otevírání se tento pomocný objekt skryje a po pohybu obnoví. Vliv konkrétních dveří lze odlišit od přepínání deníku samostatným pokusem.
- [Řízení rozlišení](../../src/scripts/autoload/perf_governor.gd#L25) může podle času GPU změnit interní měřítko, způsob zvětšení i MSAA. Rozměr uloženého snímku zůstane stejný. V tomto záznamu chybí `--fixed-res` a `--walk`, vstupní nastavení nepřepisovalo výchozí `auto_resolution`. Skutečné přepnutí v dané sekundě není zaznamenané.
- [Odběr](../../src/scripts/cases/case_evidence.gd#L262) rozlišuje vzorek a pořízení fotografie. [Znak C](../../src/scripts/cases/nc_data_v3.gd#L24) má metodu `sample`, [neuplna](../../src/scripts/cases/nc_gen_v3.gd#L391) je listina a [scene_photos](../../src/scripts/cases/nc_gen_v3.gd#L868) jsou nalezené fotografie. [Herní fotoaparát](../../src/scripts/cases/case_game.gd#L853) používá dočasnou texturu na šest pruhů a její uvolnění zadává vykreslovacímu vláknu. Výpis nedokládá volání závěrky během těchto hlášení. Testovací záznam samostatně čte hlavní obraz po `frame_post_draw` přes `get_texture().get_image()` a ukládá JPEG.
- Ve zkontrolovaných herních skriptech není přímé volání `draw_list_bind_uniform_set`. Chybí identifikátor prostředku i zásobník volajícího. Samotné časové sousedství neodliší změnu cílového obrazu, filtr HUD, vykreslení prostoru, aktualizaci ruky ani vliv pořizování videa.

## Opakování bez nahrávání · 16. 12. 2026

První série se zastavila ve všech třech režimech po 33 m, před problémovým místem. Řízení testu už hledalo tlačítko rubu, když zobrazení stránky ještě nebylo připravené. Ve výpisu následuje otevření knihy až po neúspěšném hledání dalšího záznamu. Test jsme změnili tak, aby po jednotlivých nálezech čekal na viditelnou stránku, nejvýše 300 snímků, a dalších 20 snímků na zobrazení. Toto je změna zkoušky. Herní soubory včetně PCK zůstaly stejné.

Druhá série se stejnou výchozí pozicí a pořadím pěti nálezů skončila po prohlédnutí fotografií. Všechny tři procesy skončily s kódem 0. Sloupec čekání uvádí počet dodatečných snímků do zobrazení knihy po jednotlivých nálezech, před rezervou 20 snímků.

| Windows 1280 × 720, strop 60 FPS | Trasa | Čekání v pořadí nálezů | Chyby v logu |
| --- | ---: | --- | ---: |
| Výchozí nastavení | 69,78 m | 2, 2, 0, 2, 2 | 0 |
| Pouze pevné rozlišení | 69,78 m | 2, 2, 0, 2, 2 | 0 |
| Pouze vypnutí zákrytu dveřmi | 69,78 m | 3, 2, 0, 2, 2 | 0 |

V každém režimu proběhl jediný průchod bez záznamu obrazu a zvuku. Ve vzorcích při běhu procesů zůstalo měřítko 1,000 a MSAA 2. Čítač VRAM při počátečním odečtu vrátil nulu a k určení paměťové zátěže nestačí. Čas a přesné kroky se liší od nahrávaného běhu. Chyba se při těchto průchodech neprojevila. Výsledek nevylučuje chybu při nahrávání ani při jiném načasování.

[Úpravu pro diagnostiku](../../tools/latency/field_019/cinema-probe.diff) lze v dočasné kopii zdrojů aplikovat z kořene pomocí `git apply --unidiff-zero tools/latency/field_019/cinema-probe.diff`. Použij takto vzniklý `walk.gd` jako externí autoload AstraTest jen v oddělené kopii exportu. Každý běh vyžaduje prázdný profil v nové složce, nastavení okna 1280 × 720 a vlastní výpis. Příklad parametrů je `--windowed --resolution 1280x720 --max-fps 60 -- --data-dir=C:/QA/Kino01/data --solve=N216-AAAAA-A --shots=C:/QA/Kino01 --clip-pauses`. Ve druhém a třetím samostatném běhu přidej za oddělovač jen `--fixed-res` nebo jen `--qa-no-door-occlusion`. Při nahrávání opakuj i výchozí režim s totožným čekáním.

## Další kontrola v pořadí

1. Stejnou cestu ze služebny přes archiv opakovat s kopií stejného profilu, v jednom grafickém procesu. Zaznamenat pod stejným čítačem pozici a otočení kamery, `Engine.get_frames_drawn()`, čas, viditelnost deníku a HUD, režimy aktualizace obou obrazů, `PerfGovernor.reading`, měřítko, MSAA, paměť GPU a stav `_pending_photo`. Při porovnání kontrolovat polohu i pořadí nálezů. [Testovací průchod](../../tools/latency/field_019/walk.gd#L449) řídí pohyb a pořadí úkonů, takže se časování může změnit.
2. V oddělených opakováních měnit jediný faktor. Nejdřív se stejnou trasou vynechat čtení snímků pro JPEG a zachovat časové značky. Potom zopakovat původní záznam s `--fixed-res` za oddělovačem `--`. V dalším samostatném průchodu použít pouze přepínač `--qa-no-door-occlusion` za `--` a zachovat původní záznam i měřítko. Porovnat četnost na průchod a první výskyt. Jeden čistý pokus nestačí k uzavření závady.
3. Při opakovatelném výskytu porovnat návrat z deníku bez chůze a stejný pohyb bez otevření stránky. V diagnostické kopii izolovat přepnutí HUD, ruky a terminálu zvlášť. Nechat běžné nastavení hry beze změny.
4. Pokud hlášení přetrvá, v odpovídajícím diagnostickém sestavení enginu zaznamenat u prvního selhání volající průchod, index sady, RID a okamžik jeho vytvoření nebo zneplatnění. Srovnat s čistou šablonou stejné verze na stejném PCK. Teprve podle tohoto výsledku rozhodnout o zásahu.

## Předchozí výskyty

[0.15.1](../atlas-0.15.1/vykon.md) eviduje rozdíl mezi pevným krokem 20 a 60 FPS v kapli. [0.15.2](../../wiki/vyvoj/stav-0-15-2.md) popisuje změnu filtru a krátké běhy bez hlášení. [0.16](../../wiki/vyvoj/stav-0-16.md) a [0.18](../atlas-0.18/sluzebna.md) zachytily podobné hlášení při souběhu grafických zkoušek. V tomto běhu současně probíhaly kontroly bez obrazu. Záznam nedokládá vyčerpání VRAM ani shodu příčiny se staršími případy.
