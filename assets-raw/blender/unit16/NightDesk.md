# Noční služba · 0.16.2-dev

V Blenderu 5.3 otevři NightDesk.blend. Soubor obsahuje 19 sestav v metrech, 19 materiálů a 25 202 polygonů před triangulací. Při novém otevření mělo všech 19 objektů UV a všech pět souborových textur bylo zabalených. Použitá paleta, UV a materiály vycházejí z knihovny unit.py. Modely vznikly pro tento projekt. Podklady od uživatele sloužily k vizuálnímu srovnání.

Pro opakované vygenerování modelů slouží příkaz z kořene repozitáře. Před spuštěním ulož vlastní ruční změny pod jiným názvem, protože skript přepíše cílové soubory.

```sh
blender --background --factory-startup --python-exit-code 1 --python assets-raw/blender/unit16/night.py
```

Každý export GLB spojuje součásti jednoho předmětu. Obsahuje materiály, používá osu Y vzhůru a vynechává světla, animace i kamery. Skript share_textures.py znovu využívá textury z adresáře src/assets/unit16. Změny samotného souboru blend se do hry automaticky nepřenesou.

- token, thread a fray tvoří nález se stopou, šňůru a vlákna.
- web0 až web2 využívají pásku s volnými konci. remnant0 až remnant3 doplňují čtyři adresy.
- hangers, latches, refills, waiting, lounge, leaves, pending, calendar a copydesk tvoří vybavení služby.
- directory.png je samostatný atlas 20 fiktivních portrétů vygenerovaných pro hru nástrojem OpenAI. Vybírají se pomocí UV v unit_wall.gd. Nejde o fotografie skutečných podezřelých.
