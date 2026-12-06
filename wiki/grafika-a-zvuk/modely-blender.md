---
title: 3D modely z Blenderu
date: 2026-12-06
tags: [grafika, blender, modely]
aliases: [hospital_props, Modely]
---

# 3D modely z Blenderu

Všechny modely jsou **vytvořené skriptem**, bez cizích assetů. Zdroj: `assets-raw/blender/hospital_props.py` (nábytek, vybavení, dveře, duch…) a `assets-raw/blender/investigation_props.py` (terminál, záznamník, desky). Výstup: `src/assets/models/*.glb` (97 modelů).

## Stavebnice `Prop`

Model se skládá z primitiv v souřadnicích Godotu (Y nahoru): `box`, `cyl` (i kužel přes `r_top`), `tube` (trubka mezi dvěma body), `torus`, `sphere`, `capsule`. `push`/`pop` skládají transformace skupin (kolečko, dvířka). `finish()`:

1. sloučí shodné vrcholy (`remove_doubles`),
2. převede osy Godot → Blender,
3. **`orient_outward()`**: každý ostrov plošek se záporným objemem otočí ven,
4. vyhlazení podle úhlu, modifikátory (zkosení hran, remesh, subdivision),
5. export do `.glb`.

> [!WARNING]
> Dřív se místo kroku 3 volalo `bmesh.ops.recalc_face_normals`. U dílů slepených z dotýkajících se kusů se spletlo a otočilo je naruby. Godot nekreslí zadní strany, takže díl byl z jedné strany průhledný (40 modelů). Opraveno 6. 12. 2026.

## Materiály

Názvy materiálů v Blenderu (`metal_white`, `chrome`, `paper`, …) se v Godotu nahradí PBR materiály z `scripts/level/mats.gd` přes `Props.material_for`. Většina z nich kreslí jen přední strany, sklo a závěsy jsou oboustranné.

## Spuštění exportu

V Blenderu (konzole Pythonu) nebo `blender -b -P assets-raw/blender/hospital_props.py`. Rychlý náhled bez Blenderu: `assets-raw/blender/tools/preview_models.py` → `.obj` → `src/tests/model_sheet.tscn`.

## Kontroly

- `src/tests/glb_normals_audit.py src/assets/models`: díly naruby a otevřené hrany.
- `src/tests/clip_audit.py --dump=...`: prolínání dílů uvnitř modelu i mezi objekty na mapě.
- `src/tests/model_sheet.tscn -- --dir=glb --only=a,b`: snímky modelů zepředu a zezadu.

Related: [Osvětlení a materiály](osvetleni-a-materialy.md), [Testy a kontroly](../technika/testy.md), [Stavba mapy spisu](../systemy/stavba-mapy.md)
