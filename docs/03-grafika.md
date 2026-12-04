# 3. Grafika

[← Předchozí](02-game-design.md) · [README](../README.md) · [Další →](04-zvuky.md)

## Pravidla vizuálu

- **3D, realistický styl**, zanedbaná nemocnice: zašlé stěny, oprýskaná barva, špinavá podlaha, rezavé vybavení, rozházené papíry.
- **Barevnost:** šedá, vybledlá zelená a studené modré odstíny. Teplé barvy jen u baterky a pouliční lampy venku.
- Každá místnost má rozpoznatelné vybavení (postele, pult, lehátko, rozvaděč), aby se v ní hráč orientoval.
- **Světlo:** před obnovením proudu je hlavním zdrojem baterka, doplněná měsíčním světlem z oken přes žaluzie a zeleným nouzovým označením VÝCHOD. Po opravě se rozsvítí stropní zářivky; některé nesvítí, jedna bliká.
- **Post-processing:** volumetrická mlha (světelné kužely), SSAO, glow, vinětace, filmové zrno, lehká chromatická aberace a odbarvení.

## Software a hardware

| Nástroj | Použití |
|---|---|
| Blender 5.3 | 3D modely nábytku a vybavení (skript `assets-raw/blender/hospital_props.py`) |
| Python 3 + numpy + Pillow | procedurální textury (`assets-raw/graphics/generate_textures.py`) |
| Godot 4 | materiály, světla, post-processing, sestavení scény |
| PC (Windows) | vývoj a testování |

## Modely (Blender)

Skript vytvoří **46 modelů** z jednoduchých tvarů (kvádry, válce, prstence a trubky), přidá zkosení hran (modifikátor Bevel) a vyhlazení podle úhlu. Každý model se exportuje jako `.glb` do `src/assets/models/`. Ve scéně Blenderu zůstanou seřazené v mřížce, takže je lze ručně dál upravovat.

Spuštění: Blender → Scripting → Open `assets-raw/blender/hospital_props.py` → Run Script.

Seznam modelů: postel (3 varianty), noční stolek, židle, řada židlí do čekárny, kancelářská židle, stůl, recepční pult, CRT monitor, šatní skříňky, lékárna, regál se šanony, nosítka, invalidní vozík, stojan na infuze, vozík na prádlo, vyšetřovací lehátko, vyšetřovací lampa, instrumentační stolek, nízká skříňka, plechová krabička, koš, uschlá květina, konferenční stolek, hodiny, televize na držáku, umyvadlo se zrcadlem, radiátor, krabice, paraván, váha, nádoba na biologický odpad, zářivka (2 varianty), dveřní křídlo, rozvaděč (tělo, dvířka, páka), pojistka, klíč, panel zvonku, výtah, dvoukřídlé dveře s řetězem, značka VÝCHOD, tabule.

Názvy materiálů v Blenderu (`metal_white`, `wood`, `sheet`…) se po importu v Godotu nahradí PBR materiály s texturami (`scripts/level/props.gd → material_for`).

## Textury

Generátor vytváří pro každý materiál trojici **albedo + normal map + roughness** (1024 × 1024 nebo 512 × 512, bezešvé). Šum se počítá ve frekvenční oblasti (FFT), proto na sebe textury přirozeně navazují.

| Textura | Popis |
|---|---|
| `wall_green`, `wall_cream` | malovaná zeď se zatékáním, plísní a oprýskanými místy, pod kterými je beton |
| `floor_tiles` | šachovnicová dlažba se spárami, prasklinami a špínou u spár |
| `floor_lino` | linoleum s šmouhami od bot a švem |
| `ceiling` | kazetový podhled s mřížkou a hnědými skvrnami od vody |
| `metal_cream`, `metal_white`, `metal_green` | lakovaný kov s oloupanou barvou a rzí |
| `wood`, `sheet`, `mattress`, `concrete` | dřevo, prostěradlo se skvrnami, pruhovaná matrace, beton |
| decaly | špína, zatékání, kaluže, stopy bot |
| ostatní | plakáty, papíry, ušpiněné sklo, maska baterky, ikony předmětů, papír poznámky |

Materiály používají **triplanární mapování**, takže modely ani zdi nepotřebují UV mapy.

## Ukázky

| | |
|---|---|
| ![Menu](images/menu.png) | ![Chodba po obnovení proudu](images/chodba.png) |
| ![Pokoj 104](images/pokoj104_klic.png) | ![Rozvaděč](images/rozvadec.png) |
