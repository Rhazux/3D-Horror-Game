# Kontrola na dalším počítači

Vyžaduje Windows x64, Python 3.11 nebo novější, rozbalenou hru Ledger 04 a tuto složku ze stejného atlasu. Program ověří každý soubor vydání, vytvoří vlastní dočasný adresář a kopii EXE s PCK. V ní připojí čitelný testovací skript route.gd. Používá izolovaný profil. Do složky se hrou nezapisuje.

Spouštěj z adresáře hardware. V příkladu nahraď cestu kořenem rozbaleného balíčku s EXE. Před testem zkontroluj napájení a skutečné rozlišení displeje, uzavři ostatní grafickou zátěž a nespouštěj nahrávání obrazovky. Spuštění s parametrem --check pouze ověří vstupy.

```powershell
python replay.py "C:\Games\Ledger04" --check
python replay.py "C:\Games\Ledger04" --size 1280x720 --quality Low --map 1
python replay.py "C:\Games\Ledger04" --size 1920x1080 --quality Medium --map 2
python replay.py "C:\Games\Ledger04" --size 2560x1440 --quality High --map 3
```

Hodnota mapy 1 znamená nemocnici, 2 kino, 3 třídírnu a 4 kapli. Trasy používají reprodukovatelné vstupy z historické sady. Ve všech případech se pro srovnání vynutí nativní 3D rozlišení, vypnutý limit a VSync. Skutečné hodnoty zkontroluj v řádku READY. Tento diagnostický průchod používá pevné vedení kamery. Nenahrazuje samostatné vyšetřování.

Pro RTX 5070 Ti a Ryzen 7 9800X3D vyzkoušej High v 1080p a 1440p. Pro GTX 1050 Ti, GTX 1060, RX 580 a integrovanou grafiku nejprve ověř samotný start a návrat, potom 720p Low a 1080p Low nebo Medium. V případě neúspěchu ulož první chybu, použij obnovu obrazu a neopravuj výsledek odhadem. Ověř i ruční průchod se čtením čísel u nálezu, J, dveřmi, uložením a návratem do archivu. Pro stabilitu porovnej první běh a tři zahřátá opakování. Doplň špičku VRAM, teplotu a případné škrcení.

Výsledky patří do vlastní kopie results.csv. Zachovej samples.csv i run.log a před předáním odstraň osobní cesty. Žádné výsledky z cizího hardwaru zde nejsou předvyplněné.
