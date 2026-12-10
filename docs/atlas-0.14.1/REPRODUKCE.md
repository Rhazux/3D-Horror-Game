# Opakování testu na Windows

Použij samostatnou kopii rozbaleného [ověřeného ZIPu](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/5d3879151ffe210a662bb763b09d36601f1e60f8/Odlozene-spisy-0.14.1-dev-Windows.zip). Pro každý pokus vytvoř nový prázdný adresář. Původní instalaci a hráčský profil nech beze změn. Testovací skripty jsou externí a do hráčského ZIPu nepatří. Zde jsou jejich kopie přesně z testovacích složek.

1. V příkladu jsou EXE a PCK v `C:/QA/test01`. Přidej podsložky data, app a jeden soubor z [ovladačů](data/ovladace/) pod názvem driver.gd. Vedle EXE vytvoř override.cfg se dvěma řádky uvedenými níže. Při jiné cestě uprav všechny výskyty.
2. Pro matice použij pripad.gd. Spusť z nového dočasného PowerShellu v daném adresáři. První příkaz mění AppData pouze v tomto procesu a jeho potomcích. Po každém případu použij nový adresář a profil.

```ini
[autoload]
AstraTest="*C:/QA/test01/driver.gd"
```

```powershell
$env:APPDATA = 'C:/QA/test01/app'
& ./Odlozene-spisy.exe --headless --fixed-fps 60 --quit-after 55000 --log-file C:/QA/test01/engine.log -- --fixed-res --data-dir=C:/QA/test01/data --out=C:/QA/test01 --solve=N113-AAG6L-A
```

3. Z [matice](data/matice.csv) postupně přebírej kódy. U historického příznaku přidej na konec `--night`. Kontrola vyžaduje SOLVED, úplný nenulový výsledek a otevření shodného záznamu v archivu. Samotný návratový kód EXE nestačí. Pro samostatnou zkoušku dveří přidej `--door-test`, pro rozložení `--layout`. U testů rozhraní spusť grafické okno.
4. Pro grafické měření použij vykon.gd. Vynech `--headless --fixed-fps 60 --quit-after 55000` i parametr solve. Ve stejném okně zachovej parametry za dvojitou pomlčkou včetně izolace. Ověř v logu velikost okna, měřítko, ROUTE, otevření a zavření J a BENCH DONE. Vznikne frames.csv. Pro interakce použij interakce.gd s jedním kódem za solve. Pro opakované výjezdy slouží navraty.gd. [Výsledky a metoda](VYKON.md).
5. Zdrojový projekt se otevírá v Godotu 4.7.2 přes src/project.godot. Pro reprodukci herního balíku se z kořene projektu po importu použil `godot --headless --path src --export-pack "Windows Desktop" C:/QA/Odlozene-spisy.pck`. K němu patří stejný Windows x64 přehrávač Godot 4.7.2 z předání 0.14 a licenční texty z docs/distribution. Geometrický audit je v src/tests/door_audit.gd. Spouští se nad zdroji. Galerie, záznamy a měření používají samostatné běhy.
