---
title: Přejímka Windows 0.14.3-dev
date: 2026-12-10
tags: [vyvoj, windows, testy]
---

# Odložené spisy · ověření 0.14.3-dev

[Windows x64](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/34878327ab458bee9e925fde31f26f718c986964/Odlozene-spisy-0.14.3-dev-Windows.zip) · [Integrita](../../docs/atlas-0.14.3/data/download.txt) · [Galerie](../../docs/atlas-0.14.3/README.md) · [[stav-0-14-3|Vývojový záznam]]

Zdrojová revize `6f0b13af290620eb6d04afa9685ff8e54b564df7` (K). Stažený ZIP se rozbalil bez chyb a všech 16 souborů odpovídalo lokálnímu exportu. Kontrolní ovladače a oddělená úložiště se přidávají pouze do testovacích složek. Distribuce neobsahuje override.cfg ani profil.

## Hranice ověření

[Průchody agenta podle obrazovky](../../docs/atlas-0.14.3/PRUCHODY.md) jsou samostatné. Následující technický test používá geometrii pro chůzi, pracuje s nalezenými daty a automatickým řešičem. Umí odhalit rozbité dveře, obsluhu a návrat do archivu. Neslouží k posouzení srozumitelnosti pro člověka.

[16 kombinací + N223-AD5JS-A](../../docs/atlas-0.14.3/data/matice.csv) · [Cesta ovladače](../../src/tests/v3_acceptance.gd)

- Každý kód má vlastní profil. Vstup do místností, sběr, otevření přenosného počítače, výběr odpovědí a příloh, kontrola konceptu, vstupní dveře, potvrzení, návrat do služebny, otevření záznamu se stejným ID. Kontrola stejných počtů, anglických otázek a dříve pozorovaných nepřeložených řetězců v obou zobrazeních výsledku.
- Kontrola půdorysu zkouší trasu ke každé místnosti a jedinečnost názvů. Zkouška rozhraní pro N113-HQHN6-A, N213-PNHWS-A, N313-DGYX6-A a N413-3M6KN-A používá připravený obsah karet. Kontroluje rub, filtry, poznámku s identifikátorem zdroje, sloupce laboratoře a všechny tři kroky včetně změny i vymazání odpovědi. Kód N243-AAG6T-A navíc zkouší AP-2. [Ovladač obrazové kontroly](../../tools/latency/field_ui_143.gd).
- Pro kontrolu výsledku předchozí revize J sloužil paralelní bezobrazový běh. U N123-AAG6M-A se při inicializaci objevila chyba RendererDummy při alokaci textury a úniku RID. Opakování této kombinace v K bylo čisté. Příčina sporadického hlášení v testovacím rendereru není prokázána.
- [Sestavení enginu](../../tools/engine/README.md) používá stejnou šablonu jako 0.14.2. [Dvě měřené série](../../docs/atlas-0.14.3/VYKON.md) vznikly v J, revize `45f95c3`. K změnilo ve hře už jen rozložení laboratoře. Závěry o výkonu se týkají uvedených tras a hardwaru.

## Spuštění a reprodukce

Rozbalit celý ZIP do vlastní složky. V PowerShellu z této složky spustit na novém izolovaném profilu.

```powershell
$profilePath = Join-Path $env:TEMP ([guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $profilePath
& .\Odlozene-spisy.exe -- "--data-dir=$profilePath"
```

Zdrojový projekt je ve složce src. Import v Godotu 4.7.2, poté z kořene repozitáře lze přehrát jeden technický případ ve vlastním adresáři. Pro každý další případ založit nový profil. Pro vývojářské testy nenastavovat cestu k osobním uloženým hrám.

```powershell
godot --headless --path src --editor --quit
$qaPath = Join-Path $env:TEMP ([guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $qaPath
godot --headless --path src --fixed-fps 60 --script res://tests/v3_acceptance.gd -- "--data-dir=$qaPath" --solve=N113-AAG6L-A --layout
godot --headless --path src --export-pack "Windows Desktop" "$qaPath/Odlozene-spisy.pck"
```

K zabalení je potřeba přidat popsanou šablonu EXE, seznam licencí a pokyny. Test ve Windows používá stejný ovladač jako Node vložený přes lokální override.cfg v samostatné kopii. Ovladač upravuje pouze přístup k SceneTree. Klávesu zavření AP-2 kontroluje zvlášť skript field_ui_143.gd včetně Esc po návratu na mapu.

## Zkoušky K · 6f0b13a

V technické sadě prošlo 17 odevzdání včetně dodatečného kina. Celkem 47 ze 47 podložených odpovědí. Hra po cestě do archivu u všech 17 pokusů zopakovala správný počet záznamů. V základní matici ani dodatečném kině není chyba nebo varování v logu.

- Čtyři kontroly dveří z obou stran, uložení a obnovení směru křídla prošly. Geometrický audit hlásí 0 závad.
- 262 historických kódů v1 beze změny. Obnovení případu, 12 starších spisů ve čtyřech stavech, 72 nápověd, 24 porovnání a historický archiv se dvěma pokusy po restartu prošly. V kariéře jsou očekávané chyby čtení záměrně poškozeného JSON. Obnova zálohy, dopočet odměny a blokování duplicitní odměny prošly.
- Registr ověřil 160 případů a dvacet profilů. Test atmosféry prošel. Jedná se o technickou kontrolu, nikoli lidský poslech.
- Chybná volba, prázdný protokol a správná odpověď bez podkladů vyvolaly odlišná očekávaná hodnocení. V prvním bezobrazovém pokusu s prázdným protokolem ohlásil RendererDummy problém s vytvořením textury a jeden nevrácený RID. Po stažení z GitHubu stejný pokus prošel bez chyb.
- V rozbalené kopii z GitHubu proběhl také kompletní technický N123-AAG6M-A s výsledkem 2/2, opakované otevření v archivu, nácvik ve služebně, kontrola AP-2 v N243-AAG6T-A a laboratoř v N113-HQHN6-A. Žádné chyby ani varování v těchto pěti kontrolách.

Provozní záznamy jsou uložené místně mimo veřejné předání. Veřejné tabulky obsahují jen zkoušené kódy, souhrnné výsledky a číselná měření.
