# Dílna okresního archivu

[Inventura při převzetí](modely.md) · [Blender](https://github.com/Rhazux/3D-Horror-Game/blob/feccc0adb66b70ecdaa1d3baa86e4a29a65f9774/assets-raw/blender/unit16/Workshop17.blend) · [Výrobní skript](https://github.com/Rhazux/3D-Horror-Game/blob/feccc0adb66b70ecdaa1d3baa86e4a29a65f9774/assets-raw/blender/unit16/workshop.py) · [Tisk](https://github.com/Rhazux/3D-Horror-Game/blob/feccc0adb66b70ecdaa1d3baa86e4a29a65f9774/assets-raw/blender/unit16/workshop_prints.py)

Sada obsahuje 27 nových GLB. Dvanáct sdílených kusů v Props pokrývá pohovku, židle, spojená sedadla, pracoviště, dva typy stolu, skříně, kartotéku a rostlinu. Další modely patří do řad sedadel, k lavicím, přepážce, místním pracovištím a výstavním předmětům. Měřítko a styčné plochy vycházejí z původního umístění a bodů, na které se pokládají důkazy. Blender exportuje UV pro společný barevný atlas. Textura fittings_orm používá zelenou pro drsnost a modrou pro kov. Statické díly lze sloučit po místnostech. Opakovaná sedadla využívají instance. Zůstávají i starší předměty, zejména drobné dekorace, okna a konstrukce budov.

V nemocnici zůstala původní recepce a chodba A. Třídírna má zásuvky s adresními štítky. Kino používá vlastní čalouněné řady, kaple vlastní lavice. Všechna čtyři prostředí mají místní tiskoviny. Ve služebně se změnila pracovní deska a židle. Původní prostor s kartotékou, stolem, pracovním světlem, nástěnkami, archivem a čekárnou zůstává.

## Kontrola dveří

[První pokus](data/swing.txt) zachytil deset střetů na čtyřech kódech. Páska byla na dvou místech příliš nízko. V kapli se osa zavřeného křídla posouvala ihned na vnější líc zárubně. Nyní se pant vysouvá plynule mezi 15 a 58 stupni. Páska visí na překladu a konce jsou na stranách. Přechod z 5° na 1° ukázal ještě 21 kontaktů v prvních dvou stupních. [Měření nesloučených sítí](data/tesneni.txt) lokalizovalo pryžové pásky a střed dvojitých dveří. Počáteční pohyb křídla uvolní styčnou hranu maximálně o 2,9 mm.

[Opakování po 1°](data/swingD.txt) zahrnuje i těsnění. Test porovnává objem křídla s trojúhelníky scén včetně instancí, prohledává průhledy okolo zavřeného křídla a oken v centimetrovém rastru. Výsledek bez hlášeného problému má toleranci do šesti nezasažených bodů na otvor. Dutiny ve stěnách se procházejí po 4 cm v plné sadě. Test nekontroluje každou jednotlivou kliku v každé možné kombinaci náhodného vybavení. Čtyři testované spisy jsou v záhlaví jednotlivých map. Reprodukce v Godotu 4.7.2 v samostatné pracovní kopii s odděleným profilem

```powershell
& $godot --headless --path src res://tests/door_audit.tscn -- --v4 --out=C:/QA/doors --data-dir=C:/QA/profile
```
