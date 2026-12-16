# Field 02 High H · reprodukce měření

[Galerie a tabulka se všemi běhy](../../../docs/atlas-0.19/opaque/README.md) · [Změna enginu](../../engine/field-opaque-weather.patch) · [Pád předmětů](../../../src/scripts/events/dread_atmosphere.gd)

## Co je v sestavení

Vyjdi z Windows High R5 podle [postupu pro Godot](../../engine/README.md). Nová větev měření používá pouze `field-opaque-weather.patch` nad R5. Experiment D z předchozího měření nepřidávej. Aplikaci patche ověříš z kořene zdrojů enginu příkazem `git apply --check <cesta-k-patchi>`. Po `git apply` sestav stejný x64 release s optimalizací na rychlost.

Herní zdroje patří k [412eb407](https://github.com/Rhazux/3D-Horror-Game/commit/412eb407d9d286f6baf0b58e433e856326dec1a7). PCK vznikl v oficiálním editoru Godot 4.7.2, preset Windows Desktop. V celém adresáři PCK se proti soukromému Field 02 R5 změnil obsah jedné položky z 1 361, `scripts/events/dread_atmosphere.gdc`. Referenční program a data jsou v poli `private_candidate` v [manifestu](../../../CURRENT.json). Zkušební dvojice patří do `high_h_trial`. Veřejná verze Ledger 05 má jiná herní data. V běžném editoru se při spuštění projeví změna skriptu, úpravy shaderu a dekodéru vyžadují upravený engine.

## Kontrola uložených výsledků

Z kořene repozitáře s Pythonem 3.12 nebo novějším

```text
python -B tools/latency/field_019_opaque/analyse.py
python -B tools/latency/field_019_opaque/build_viewer.py
python -B tools/latency/field_019/verify.py --self-test --package <ZIP-H>
```

První kontrola přepočte čas mezi dvojicemi snímků, výběr nejpomalejšího procenta, prahy 120 a 144 FPS a mediány. Porovná 24 hashů komprimovaných CSV, ovladač trasy, vstupy, počty interakcí a nálezů i oba soubory hry. Nakonec porovná SHA-256 jednotlivých dekódovaných výřezů zvuku. Druhý příkaz vytvoří místní galerii bez síťových závislostí. Poslední příkaz umí ověřit i původní soukromý Field 02.

## Nové přehrání

Použij napájení ze sítě, stejné rozlišení obrazovky a čistě rozbalenou kopii příslušného sestavení. Každý výstup potřebuje novou složku mimo hru i repozitář. Následující příklady používají PowerShell. Cesty jsou ukázkové.

```powershell
$replay = 'tools/latency/field_019_opaque/replay_trial.py'
python -B $replay C:\QA\R5 R5-1-hospital C:\QA\baseline
python -B $replay C:\QA\H H-1-hospital C:\QA\candidate
python -B $replay C:\QA\H H-1-hospital C:\QA\views --probe pictures
python -B $replay C:\QA\H H-1-hospital C:\QA\room --probe side
python -B $replay C:\QA\H H-1-hospital C:\QA\phases --probe times
python -B $replay C:\QA\H H-1-hospital C:\QA\audio --probe audio
python -B $replay C:\QA\H H-1-hospital C:\QA\uv --probe projection
python -B $replay C:\QA\R5 R5-1-hospital C:\QA\surface --probe surface
```

Identifikátory jsou v [runs.json](../../../docs/atlas-0.19/opaque/runs.json). Kontrolní trasy střídají pořadí R5 a H v sousedních mapách i opakováních. Každý průchod má vlastní proces, oddělený profil, stejnou kameru a před zahájením šest sekund na ustálení. Při měření jsme sdíleli izolovanou cache shaderů. Pomocný skript pro jednotlivou reprodukci zakládá soukromou cache, proto se při prvním spuštění může lišit průběh kompilace. Soubory s příponou `-gpu.csv` vznikly vedle hry pomocí `nvidia-smi` s intervalem půl sekundy. Provozní hodnoty patří celé kartě.

## Oddělené diagnostiky

- `pictures` pořizuje při pevném kroku hráčské záběry z nemocnice nebo kaple. `side` přidá samostatnou kameru ve vyšetřovně s kontrolním světlem pro srovnání pohybu a stínů v jinak zhasnuté místnosti. Její odchylka od hráčské kamery je očekávaná. Tyto běhy do FPS nevstupují.
- `surface` zastaví přehrávání u kroku 2496 a postupně izoluje jednotlivé složky. Jen tato diagnostika dočasně mění vazby materiálů a krytí stínů. Každý stav čeká 58 snímků a dalších 90 zaznamená. Druhá série běží v opačném pořadí. Rozdíly nelze sčítat.
- `times` rozliší fyziku, proces a fáze kreslení. Samostatná instrumentace SceneTree v původním vývojovém pokusu navíc změřila pomalé uzly. V dodaném EXE žádné výpisy uzlů ani mřížek nejsou.
- `audio` porovnává čas spuštění přehrávání na daném místě bez konstrukce přehrávače. Z každé pozice načte 8 192 stereo vzorků. Ověřuje desetinné pozice, počátky, konce i přechod do smyčky. Nehodnotí reproduktory ani poslech člověkem.
- `projection` zkouší algebraickou úpravu souřadnic měkkého stínu na GPU včetně hranice obou polokoulí a přechodu mezi řádky atlasu. Jde o kontrolu matematiky souřadnic. Výsledný obraz se posuzuje zvlášť.

Čas vykreslení hlavní kamery se může vztahovat k dříve odeslané práci GPU. Rozdíl mezi časem hlavní smyčky a časem GPU nelze interpretovat jako samostatný čas CPU.
