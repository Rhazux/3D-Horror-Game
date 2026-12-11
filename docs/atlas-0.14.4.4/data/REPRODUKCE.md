# Jak zopakovat kontrolu na kopii Windows hry

Použij samostatnou rozbalenou kopii distribuce pro každý běh. Do běžné instalace hráče soubor `override.cfg` nepatří. Identitu hry určují SHA-256 v [manifestu](../package.json). Každý běh měl vlastní adresáře pro data hry, dočasné soubory a Windows AppData.

## Přehrání trasy

V adresáři pro výstup rozbal vybraný `route-0.json.gz` až `route-3.json.gz` do `input.json`. Čísla odpovídají nemocnici, kinu, třídírně a kapli. Kopii [ovladače průchodu](../../../tools/latency/world_replay_1444.gd) ulož k testované hře pod názvem `driver.gd`. V testovací kopii vytvoř `override.cfg`. Řádek s cestou uprav podle skutečného umístění.

```ini
[autoload]
AstraTest="*C:/SpisyQA/test/driver.gd"
```

Příklad při kontrole nemocnice v PowerShellu, spuštěný v této testovací kopii:

```powershell
$env:APPDATA = "C:/SpisyQA/profile/roaming"
$env:LOCALAPPDATA = "C:/SpisyQA/profile/local"
.\Odlozene-spisy.exe --audio-driver WASAPI --log-file C:/SpisyQA/test/engine.log -- --data-dir=C:/SpisyQA/profile/game --out=C:/SpisyQA/test --solve=N113-AAA8T-A
```

Kino používá `N213-AD4CK-A`, třídírna `N313-AD885-A` a kaple `N413-AED43-A`. Log musí obsahovat `READY` se skutečnou velikostí 1920 × 1080, měřítkem 1 a předvolbou 2. `FINISH` obsahuje počet fyzikálních kroků a ušlou vzdálenost. Výkon měř bez omezení FPS a bez pevné snímkové frekvence. [Ovladač odběru](../../../tools/latency/pickup_cost_1444.gd) pořizuje samostatné hodnoty ze skutečné interakce se stopou.

## Zdroje výsledků

- `old-N-frames.csv.gz` a `new-N-frames.csv.gz` obsahují všechny vykreslené snímky měřené trasy. `old` je 0.14.4.3-dev, `new` je 0.14.4.4-dev.
- `old-N-events.txt` a `new-N-events.txt` obsahují přechody mezi místnostmi a obsluhu deníku. Odběry mají vlastní soubory `*-pickup.csv.gz`.
- [Způsob výpočtu](../../../tools/latency/summarize_field_1444.py) vyhodnocuje všechny vzorky. Renderovací frekvence a frekvence fyziky nejsou totéž.
- [Body v případech](cases.csv), [viditelné průniky](visible-furniture.json) a [dráhy dveří a okna](doors.csv) uvádějí měřený rozsah. Záznamy dveří uvádějí příslušnou revizi prostřednictvím hashe PCK.
- Filmové záběry používají `--fixed-fps 60`. Jejich rychlost přehrávání nevypovídá o výkonu notebooku. Odběry a pohyb zaznamenává [ovladač kostry](../../../tools/latency/skeleton_motion_1444.gd), ostatní předměty [ovladač interakcí](../../../tools/latency/equipment_use_1444.gd).
