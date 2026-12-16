# Field 02 · Kontrola nepřímého osvětlení

Měření pro Windows x64 na RTX 4060 Laptop. Herní data odpovídají Field 02 (`1f3ac852`). Varianta D je volitelný experiment rendereru. Repozitář nezapíná pokusnou verzi při spuštění v editoru. Výchozí šablona zůstává High R5.

## Přepočet bez spuštění hry

Z kořene repozitáře spusť v Pythonu 3.12 nebo novějším

```text
python -B tools/latency/field_019_r6/analyse.py
python -B tools/latency/field_019_r6/build_viewer.py
```

První příkaz ověří hash každého archivu, hlavičky, dobu snímků podle časů v mikrosekundách, délku trasy a počet interakcí. Porovná i souhrn s uloženým výpočtem. Druhý přepíše místní [prohlížeč výsledků](../../../docs/atlas-0.19/high-r6/index.html) z naměřených dat. Soubor lze otevřít bez serveru a připojení. Výsledky [předchozí řady](../../../docs/atlas-0.19/performance.md) porovnávaly dvě verze herních dat. V této řadě používá R5 i D shodný balík z Field 02.

## Sestavení a kontrola

1. V oddělené pracovní kopii připrav Godot 4.7.2 pro Windows podle [postupu High R5](../../engine/README.md). Ulož si jeho `servers/rendering/renderer_rd/shaders/environment/sdfgi_preprocess.glsl` pod jménem `R5.glsl`.
2. Přidej k R5 pouze [field-jump-flood-trial.patch](../../engine/field-jump-flood-trial.patch) příkazem `git apply` z kořene enginu. Po úpravě ulož stejný soubor jako `R6.glsl`. Toto jméno vyžadují kontrolní skripty pro variantu D. Sestav stejným příkazem SCons jako R5. Porovnej všechny hashe před sdílením výsledků. Odlišná sada překladačů může změnit hash EXE.
3. Pro reprodukci jednotlivé trasy použij čistou kopii příslušného EXE a shodný PCK z Field 02. Použij nástroj `replay_trial.py` vedle tohoto dokumentu. Zvol existující jméno měření z [runs.json](../../../docs/atlas-0.19/high-r6/runs.json). Například
   ```text
   python -B tools/latency/field_019_r6/replay_trial.py C:/Test/VariantD D-1-hospital C:/Test/NovyBeh
   ```
   Program ověří soubory a použije nový adresář mimo projekt a instalaci. Původní běhy měly samostatné uložení a společnou izolovanou cache shaderů. Čistá cache nového pokusu může způsobit rozdíly při prvním spuštění. Pro každý pokus použij stejný ovladač grafiky, napájení ze sítě, stejný profil operačního systému a stejné podmínky chlazení. Při měření nezachytávej obraz. Srovnej teplotu, takt a spotřebu mezi dvojicemi.
4. Výpočet na GPU ověř zvlášť. Ve zcela prázdné testovací složce mimo repozitář a instalaci vedle kopií EXE a PCK umísti oba soubory GLSL a `check_volume.gd`. Vytvoř tam dočasný `override.cfg` s absolutní cestou v tomto tvaru
   ```ini
   [autoload]
   AstraTest="*C:/Test/Volume/check_volume.gd"
   ```
   Spusť z této složky `Odlozene-spisy.exe --windowed --log-file C:/Test/Volume/run.log -- --out=C:/Test/Volume --data-dir=C:/Test/Volume/data`. Pro měření dávek použij novou složku a nahraď název skriptu i cesty. Vyžaduje se skutečný Vulkan. Volba `--headless` nepřidělí požadované vykreslovací zařízení. Testovací autoload nepatří do hratelného balíčku.
5. Úspěšná kontrola obsahu vyžaduje 28 řádků `CHECK` s nulovými rozdíly v nezabalených datech, `VOLUME_END 0` a konec procesu s kódem nula. Používá se pevný seed, dvě hustoty překážek, osm posunů sond, dvě sady pozic a kroky 32 až 1. Samostatný `profile_jump.gd` měří od odeslání dávky do synchronizace, včetně režie fronty. Používá stejné vstupy v každé dvojici, prohazuje pořadí a ověřuje i plnou mřížku 128³. Jde o syntetickou úlohu, její čas nelze odečíst od celého snímku hry.

## Omezení

Optimalizace předpokládá zde použitou celočíselnou mřížku s hranou nejvýše 128. První průchod má na každé ose jen dvě platné souřadnice. Pořadí XYZ a přednost původní buňky při shodě vzdáleností zůstávají. V menších krocích má pracovní skupina včetně okraje 1000 pozic. K původním 16 000 bajtům sdílené paměti přidává 4000 bajtů na masky, což může ovlivnit obsazení GPU. Před nasazením na jiné kartě ověř limit sdílené paměti, časy i shodu výsledků. Žádné omezení kvality stínů, počtu světel, detailů, vyhlazování nebo rozlišení se pro tento experiment nepoužívá.
