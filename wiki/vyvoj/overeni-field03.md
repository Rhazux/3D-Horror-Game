---
title: Ověření Windows 0.19-dev Field 03
date: 2026-12-16
tags: [vyvoj, testovani, v0-19]
---

# Ověření Windows 0.19-dev Field 03

**Soukromý vývojový export, vydání pozastaveno** · [zdroj 4307ccdd](https://github.com/Rhazux/3D-Horror-Game/commit/4307ccdda80723d570770b449c0605bcce170f30) · [Manifest a jednotlivé SHA-256](../../CURRENT.json) · [Galerie](../../docs/atlas-0.19/field03/README.md)

## Co bylo ověřeno

| Zkouška | Výsledek a meze |
|---|---|
| Čistý export 4307ccdd | Vlastní Windows x64 High H, Forward+ Vulkan, Godot 4.7.2. Po rozbalení prošlo 27/27 souborů, jejich SHA-256 a 1 367 interních položek PCK. RTX 4060 Laptop GPU, čisté spuštění i spuštění z oddělené kopie zástupce s návratovým kódem 0. |
| Kariéra | nc_career_test prošel včetně úrovní, záporných stavů, opakování, starých záznamů, nákupů povrchů a výměn doplňků. Doložení viny a předmětu jsou různé položky. Uzavření vyžaduje všechny otázky. |
| Dva navazující průchody 4307ccdd | Kino N216-AAAAA-A dosáhlo 2/2, 150 XP a 40 mincí. Po restartu nákup Angle stop v K za 30. V nemocnici N126-AF33K-A hráč vyvolal uložených 10° a dosáhl 2/2. Celkem 340 XP, 60 mincí. Použitý externí ovladač pracoval na jediné oddělené kariéře. |
| N7 ve zdroji | Dvě odlišné sady. První zkoušela 10 000 reprodukcí kódu a JSON. Další zkoušela 625 případů v každé ze 16 kombinací, 29 034 odpovědí a obnovu výsledku. Ze 10 294 pokusů o sestavení bylo potřeba 294 opakování před výběrem. Následná validace nezaznamenala odmítnutí. Výsledky pocházejí ze stejného kódu generátoru jako 4307ccdd. |
| Nezávislá kontrola | Samostatný Python výpočet nad zamíchanými podklady porovnal osobu, předmět, čas a místo u 10 000 z 10 000 případů. Vstupy zahrnují i strukturovaná fakta. Hra otestovala zbývající části protokolu vlastním řešitelem. Rozsah není důkazem pro všechna semena a všechny přípustné alternativy. |
| Fyzický průchod 4307ccdd | Celkem 48/48 případů napříč čtyřmi adresami a čtyřmi obtížnostmi, 136/136 odpovědí. Šestnáct se základní výbavou, šestnáct s hrazenou přípravou a šestnáct s přípravou i ukončením procesu a návratem. Poznámka, otočená strana, laboratoř, odevzdání a výsledek v archivu. Test používá znalost geometrie a řešitel nad získanými stopami. |
| Záporné protokoly 4307ccdd | Prázdný 0/2, nepodložený 0/2 a změněná osoba 1/2. U N127-AAPX8-A první běh doběhl s chybami RendererDummy při vytvoření mesh RID, proto se nepočítá. Opakování samostatně prošlo bez těchto chyb. Příčina zůstává otevřená. |
| Kompatibilita 4307ccdd | Přes oficiální Godot a připojený PCK souhlasilo 21 121 V1–V5 proti R5, včetně 55 kontrolních protokolů a 150 otázek. Pro 10 000 kódů N6 proti Field 02 High H se shodují otisky i výsledky starého kontrolního postupu. Dlouhé porovnání překročilo limit 1 200 s a dokončilo se po blocích. Kontrola N6 je porovnání shody. Starý ovladač při hodnocení neotáčí doklady, takže nepotvrzuje plné skóre ani pokračování každého rozpracovaného spisu. |
| Prostor 4307ccdd | Oba původní testy nad kopiemi z rozbaleného ZIPu skončily 0. U 58 otočných křídel nezjištěna kolize při testovaném pohybu, 62 oken v původním rozsahu. U posuvných dveří je nyní na rámu přeložené těsnění. Samostatná nemocnice 1 981 392 paprsků. Zůstávají čtyři hlášené páry k vizuálnímu posouzení. |
| Obraz a zvuk 4307ccdd | Kromě krátkých výjezdů v nemocnici, třídírně a kapli prošlo kino N216 od služebny po archiv na grafickém exportu, 29/29 předmětů a 2/2. Přímý mix hry. V tomto záznamu 0 hlášení ERROR. Snímky byly 1920 × 1080 i přes zadanou velikost okna 1280 × 720. Odlišné načasování a jiná metoda snímání neprokazují odstranění 34 původních hlášení při všech konfiguracích. |
| Kniha a dopisy | field_03_test prošel s obrazem po poslední změně přípravy. Původní chybné kotvení obálky opraveno. Výslovná kontrola výšky a šířky vyžaduje grafický běh. Bez vykreslení tato zkouška ohlásila visible letter. Test příběhů používá připravené údaje a obě volby, 24 pořadí a 8 vsuvek. |

[Po jednotlivých kódech bez řešení](../../docs/atlas-0.19/field03/checks.json) · [Starší rozsah prostorových testů](../../docs/atlas-0.19/space.md) · [Záznam staršího problému v kině](../../docs/atlas-0.19/vulkan.md)

## Co se musí dodělat před vydáním

- **Hratelnost a kariéra.** Herní tým musí doplnit skutečný návrat do kabiny s odrazem místo pracovního nákresu, další nezávislé rodiny vyšetřování, praktické zkoušky všech pozdních doplňků, fyzickou kroniku a jednotlivé malé odměny. Tři druhy závěrečného úkonu v každé budově sdílejí logiku pečeti. Nepovažovat za dvanáct samostatných mechanismů. Ověřit i všechny čtyři služby po restartu. Automatická matice používá Prepared reference.
- **Regrese a prostor.** Při přechodu mezi scénami znovu sledovat RID v pomocném rendereru i na Vulkanu, opakovat původní záznam kina. Vizuálně projít oba směry středového spoje, dvě židle, převržený vozík a suť u východu B. Prověřit rezervu u stěny R v třídírně na Expert. Dosud není nové dvojí obrazové srovnání všech 61 místností, všech modelů ani každé varianty nástrojů v pohybu. Starší atlas má vlastní označení.
- **Ukládání a zařízení.** Ověřit delší souvislou hru s opravou instalace, všechny fáze výpadku, kolizi dvou zápisů, alternativní ovládání, různá DPI, přechody mezi monitory, uspání, probuzení a dostupné kombinace přístupnosti. Vývojovou zkoušku nepoužívat jako podklad pro minimální specifikaci.
- **Hráči a zvuk.** [[vyvoj/prvni-vecer-field03|První večer]] dosud bez účastníků. Ověřit srozumitelnost, návrat k další službě, vnímanou obtížnost i slyšitelnost na sluchátkách a reproduktorech. U záznamu jsou nesouhlasící hodiny zvuku a snímků. Čas byl lineárně přepočítán. Před publikací zkontrolovat jednotlivé ruchy.
- **Distribuce.** Vlastník ověří práva k portrétům a zbytku registru, pravdivost Content Survey a údaje Steamworks. Veřejný starší ZIP a současné zdroje zůstávají dostupné. [Kontrolní seznam](../../STEAM_READINESS.md)

## Zopakování

Použij prázdnou soukromou složku pro každý běh. V prostředí přesměruj APPDATA, LOCALAPPDATA, TEMP a TMP. Hráčská data nesmí být cílem zkoušky. Nepřidávej ovladač do distribuční složky.

```powershell
& $godot --headless --path src res://tests/nc_career_test.tscn -- "--data-dir=$qa/career"
& $godot --path src --windowed --resolution 1280x720 res://tests/field_03_test.tscn -- "--data-dir=$qa/book"
& $godot --headless --path src res://tests/field_07_test.tscn -- "--data-dir=$qa/replay" --size=10000
& $godot --headless --path src --log-file "$qa/batch.log" res://tests/field_samples.tscn -- "--data-dir=$qa/samples" --n7 0 625
python -B tools/latency/field_019/independent.py "$qa/samples/public.jsonl" "$qa/batch.log"
python -B tools/latency/field_019/verify.py --self-test --package "$zip"
```

Dávky opakuj po 625 do 10 000 s jiným cílem. V oddělené kopii EXE s PCK načti přes override.cfg jako autoload externí [walk.gd](../../tools/latency/field_019/walk.gd). Použij `--headless --fixed-fps 60 -- --data-dir=... --solve=N117-AAPX4-A`. Pro placený průchod potřebuje testovací účet vydělané mince. K volbě `--with-aid` přidej při prvním spuštění `--resume-first` a při dalším `--resume-second` se stejnou složkou profilu. Vyžaduj správné ukončení, záznam SOLVED a žádné chyby. Prostory opakuj původními skripty z odkazu výše.
