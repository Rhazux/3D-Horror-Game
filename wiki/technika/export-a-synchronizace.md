---
title: Export a synchronizace s PC
date: 2026-12-18
tags: [technika, export, windows]
aliases: [Build, Export]
---

# Export a synchronizace s PC

## 0.19-dev Field 09 · 18. 12. 2026

Soukromý Windows 019-F09-1caff925-b1237da5, zdroj 1caff925a9e203387a2d4ce44681aa58e6d1936d. ZIP má 27 souborů. Oba zástupci hry mají mířit na Field 09. F5 v odděleném editoru otevřelo služebnu. Veřejný Windows zůstává Ledger 05. [Protokol](../vyvoj/overeni-field09.md)

## 0.19-dev Field 08 · 17. 12. 2026

Soukromý 019-F08-e12024b7-8e19532a má 27 souborů. Změny scén začínají ve zdroji e12024b7. Veřejný Windows zůstává Ledger 05. Porovnej private_candidate a field07_archive v CURRENT.json. [Protokol](../vyvoj/overeni-field08.md)

## 0.19-dev Field 07 · 17. 12. 2026

[Manifest](../../CURRENT.json) drží soukromý Field 07 v private_candidate, Field 06 v field06_archive a veřejný Ledger 05 ve windows. Porovnej celý strom src, šablonu, PCK a všech 27 souborů. [Postup kontroly](../../tools/latency/field_019/README.md). [Protokol](../vyvoj/overeni-field07.md).

## 0.19-dev Field 06 · 17. 12. 2026

Herní zdroj `41642f0e9554e6e9a6f7118fcb567c028d2365ec` · soukromý Windows export `019-F06-41642f0e-fec7d602`. [CURRENT.json](../../CURRENT.json) obsahuje SHA i 27 položek. Přes `python tools/latency/field_019/verify.py --self-test --package C:/QA/Odlozene-spisy-0.19-dev-Field-06-r3-Windows-x64.zip` ověř archiv i neshody verze a odkazu. Zástupce na ploše byl ověřen s oddělenými daty. Field 05 zůstává pro návrat. Veřejně dostupný Windows ZIP je Ledger 05. [[../vyvoj/overeni-field06]]

## 0.19-dev Field 05 · 17. 12. 2026

Soukromou revizi Windows a kontrolní součty najdeš v [CURRENT.json](../../CURRENT.json). Použij Godot 4.7.2, Forward+ a ověřenou šablonu High H. Sestav v samostatné složce, zachovej starší verzi. Odděl složky APPDATA, LOCALAPPDATA, TEMP a TMP a zadej uživatelský argument `--data-dir`. V hotové složce nenechávej override.cfg. Po zabalení spusť `python tools/latency/field_019/verify.py --self-test --package C:/cesta/k/soukromemu.zip`.

V čisté kopii z GitHubu chybí neveřejné zkušební hlasy. Přepis lze používat i bez souborů OGG. Ověření licence pro vydání je samostatný krok. [Příprava pro Steam](../../STEAM_READINESS.md) · [[overeni-field05]]

<!-- history -->

## Historie · před Field 05

## 0.19-dev Field 04 · 16. 12. 2026

Zdroj `20c64cd8`, pravidla 8, profil 2, ukládání 1, tarif 2. Windows High H `019-F04c-20c64cd8-e93b301c`. Spusť Godot 4.7.2 s argumenty `--headless --path src --export-pack "Windows Desktop" <nový-adresář>/Odlozene-spisy.pck`. Soukromá zkouška vyžaduje místní stopy a doloženou šablonu z [manifestu](../../CURRENT.json). Veřejné zdroje obsahují časování a přepis. Zachovej doprovodné licence. Ověř celý oddělený adresář přes [kontrolu pro Steam](../../docs/steam-019/README.md).

Před obnovou ukonči hru normálně a zkopíruj celý datový adresář do soukromé zálohy. Opravu instalace prováděj novým rozbalením do prázdné složky. Před převodem účtu porovnej soubory s manifestem. K návratu k Field 03 použij jeho původní kopii dat na samostatném profilu. Případy N8 nepředávej staršímu editoru. [[overeni-field04]]

Soubor historie ve složce dat zálohuj včetně přípon .old a .new, aby se dal po výpadku ověřit poslední výjezd.

<!-- history -->

## Historie · před Field 04

## 0.19-dev Field 03

Zdroj 4307ccdd, Godot 4.7.2 Forward+, Windows High H. Použij vlastní šablonu podle tools/engine/README.md a export dat z nastavení Windows Desktop. Kopíruj všech 27 souborů podle docs/steam-019/files.txt. Sestavení se porovnává přes CURRENT.json a tools/latency/field_019/verify.py --self-test --package. Starý veřejný Ledger 05 ponech odděleně.

[[vyvoj/overeni-field03|Podrobný protokol]]

<!-- history -->

## Historie · před Field 03

## 0.19-dev Field 02 · 16. 12. 2026

Godot 4.7.2, Windows Desktop x64. V oddělené výstupní složce sestav `Godot --headless --path src --export-pack "Windows Desktop" <absolutní-cesta-k-PCK>`. Přiřaď vlastní šablonu High R5 dle SHA v [manifestu](../../CURRENT.json) a přidej licence. [Kontrola](../../docs/steam-019/README.md) porovnává přesný seznam souborů, jejich obsah a hlavičky. Steam Preview zůstává místní.

[[vyvoj/stav-0-19|Stav vydání a otevřené kontroly]]

<!-- current-field-02 -->
<!-- history -->

## Historie do 15. 12. 2026

## 0.18-dev Ledger 05 · High R5 · 15. 12. 2026

Na zdroje šablony R4 aplikuj `tools/engine/field-frame-stability.patch`. Sestav stejnou Windows šablonu Godotu 4.7.2 podle `tools/engine/README.md`. Revize [45852b828](https://github.com/Rhazux/3D-Horror-Game/tree/45852b828069913ce1a1e20077b95aefb806b616/tools/engine). Pro vytvoření shodného balíčku použij `tools/latency/field_01809/rebuild_field.py`. Měřený renderer je v EXE s SHA-256 `e2c48fe71eea0350ce56ac6816978121aa4f06516c791a4b08dc11e32e348530`.

[Windows ZIP](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/0f78794e9fd43f3817e4a9dece07e6fe07f00c31) · [Galerie](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/94cdb59a607dda3029635ffa2030fbaade1a9274) · [Data a postup](../../docs/atlas-0.18/high-r5/README.md)

[[vyvoj/stav-0-18-r5|High R5 · deník a otočka v chodbě]]

## 0.18-dev Ledger 05 · High R4 · 15. 12. 2026

Na zdroje šablony R3 aplikuj `tools/engine/wall-shadow-culling.patch`. Sestav stejnou Windows šablonu Godotu 4.7.2 podle `tools/engine/README.md`. Revize [f042c900d](https://github.com/Rhazux/3D-Horror-Game/tree/f042c900d67e25da190cbaadc19aaccdca9c0c61/tools/engine). Při porovnání R3 s R4 měň v původním balíčku pouze skript nápovědy podle `tools/latency/field_01808/rebuild_hud.py`. Měřený renderer je v EXE s SHA-256 `c123cf0e18f66315c221b7ada018e57ec879be1ec562c5d1c3a46f19ac32e7a7`.

[Windows ZIP](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/86041bd23d22dbd7ae071bbee4b181adb9bca0dc) · [Galerie](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/7b05fb30485dcff632dcf323c1effc381774a76b) · [Data a postup](../../docs/atlas-0.18/high-r4/README.md)

[[vyvoj/stav-0-18-r4|High R4 · stíny a otočky]]

## 0.18-dev Ledger 05 · High R3 · 15. 12. 2026

Na zdroje šablony R2.1 aplikuj ještě `tools/engine/sdfgi-frame-balance.patch`. Sestav stejnou Windows šablonu Godotu 4.7.2 podle `tools/engine/README.md`. Revize [4b82943b9](https://github.com/Rhazux/3D-Horror-Game/tree/4b82943b9e4ed8ba8857588d565c3a79c29f3a1d/tools/engine). Obsah PCK je beze změny. Měřený renderer je v EXE s SHA-256 `f2d4068dc10f2d81c85814153584624c440fcff2f4e9e0ea84c0b8327ee2bc0d`.

[Windows ZIP](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/f9572706c6575c6e147e06e259b5a7e055b47038) · [Galerie](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/0dcfb4166f1e27c366c895f548b47b2393323467) · [Data a postup](../../docs/atlas-0.18/high-r3/README.md)

[[vyvoj/stav-0-18-r3|High R3 · chodba A a kaple]]

## 0.18-dev Ledger 05 · High R2.1 · 15. 12. 2026

[**Stáhnout hru pro Windows x64**](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/660812740757d0ba120479968f05a60bb044cc22) · [Galerie před a po](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/9ef513f9099fa860cb7d4859deb59b831ebfb3c7)

Zdroj vykreslování je [`a062a5577`](https://github.com/Rhazux/3D-Horror-Game/tree/a062a5577148c0c5927e48ba894f9da1f918eea3). Při sestavení navazují na pět původních patchů Ledger 05 tři další. Použij [Sestavení rendereru](../../tools/engine/README.md). PCK zůstal shodný s `6e6fc47c6c7bbe1ce2165d2b21e224f9658f796f`. V kořeni ověř `python tools/verify_distribution.py C:/cesta/hra.zip --self-test`. Běžný editor nemá vlastní úpravy Windows EXE.

[[../vyvoj/stav-0-18-r2|Stav High R2.1]] · [Měření a limity](../../docs/atlas-0.18/high-r2/README.md)

## 0.18-dev Ledger 05 · 14. 12. 2026

[**Stáhnout hru pro Windows x64**](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/b5d743d5d3a8625646e2a5ea2aca29e0121453d3) · [Galerie před a po](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/7db26d5d07879b176611135dcb36f7af72b08edf) · [Manifest](../../CURRENT.json) · [[../vyvoj/stav-0-18-5|Stav revize]]

Zdroj sestavení je [`6e6fc47c6`](https://github.com/Rhazux/3D-Horror-Game/tree/6e6fc47c6c7bbe1ce2165d2b21e224f9658f796f). PCK exportuje oficiální editor Godot 4.7.2. Pro výkon použij [postup sestavení šablony](../../tools/engine/README.md) se všemi pěti opravami. V kořeni repozitáře ověř ZIP i rozbalenou složku příkazem `python tools/verify_distribution.py C:/cesta/hra.zip --self-test`. Profil a složky s uživatelskými daty do distribuce nepatří.

<!-- history -->

## Historie · Ledger 04 · 14. 12. 2026

[Soubory pro Windows](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/880505adc43cc78646717b8316d7ee9658529d70) · [Manifest](../../CURRENT.json) · [Upravená šablona](../../tools/engine/README.md)

Godot 4.7.2 stable, Forward+ v editoru, verze exportních metadat 0.18.0.4. Herní zdroj `50f49733d9414fccfa9394ecde5492bdb4bf21ac`. Upravovaný projekt používá `src/project.godot`, F5 spouští `res://scenes/records_office.tscn`. Vývojový náhled na samostatném profilu lze spustit přímo pomocí `godot --path src res://tests/field_review_018.tscn -- --profil=review-018`. Běžnému F5 nepřidávej testovací parametry. Statický kořen v editoru je prázdný, prostředí vzniká při spuštění.

Čistou kopii zdroje načti přes `godot --headless --path src --import`. Windows PCK exportuj přes `godot --headless --path src --export-pack "Windows Desktop" C:/nova-slozka/Odlozene-spisy.pck` do existující nové složky. Přidej ověřený EXE s SHA-256 `9eb2abc4d3be676eb30a11cb6a0bb0ecce1ca013fe3cc94a687f83f151243f53`, licence, patche a pokyny podle manifestu. Vlastní renderer je pouze v hráčském EXE. Neměň `Odlozene-spisy` jako adresář uživatele. U nového exportu vytvoř nový identifikátor sestavení. Po odeslání stáhni ZIP z uvedeného odkazu a ověř všechny soubory, spuštění a pokračování mimo pracovní kopii.

### Starší záznamy

## Export pro Windows

```
cd src
godot --headless --export-release "Windows Desktop" ../builds/windows/Odlozene-spisy.exe
```

Výstup: `Odlozene-spisy.exe` + `Odlozene-spisy.pck`, k tomu `SPUSTENI.txt`, `LICENSE.txt`, `LICENSES-THIRD-PARTY.txt` a složka `Licence/`. Složka `builds/` je mimo Git.

## Uživatelská data

`%APPDATA%\Odlozene-spisy\`: nastavení, uložený spis, archiv, historie, výsledky měření.

## Jak se projekt dostává na autorův notebook

Vývoj probíhá v cloudovém prostředí. Změny se dostanou na PC (`%USERPROFILE%\Documents\3D-Horror-Game`) takto:

1. Změněné soubory se zabalí do `_update.zip`, velké soubory (`.pck`, `.exe`) se rozdělí na části po 24 MB.
2. Soubory se zapíšou do `_sync\` ve složce projektu.
3. V konzoli Pythonu v Blenderu se spustí krátký skript, který ZIP rozbalí, části spojí a `_sync\` smaže.
4. Modely se exportují přímo v Blenderu na PC (`hospital_props.py`, `investigation_props.py`) a hotové `.glb` se přenesou zpět do repozitáře.

Repozitář: GitHub `Rhazux/Odlozene-spisy` (dříve `3D-Horror-Game`, GitHub přesměrovává).

Related: [Testy a kontroly](testy.md), [3D modely z Blenderu](../grafika-a-zvuk/modely-blender.md)
