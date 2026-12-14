# Co je ve vývojovém balíčku

Čtyři tisky v src/assets/ui/dispatch jsou z vlastní hry. Ovladač tools/latency/field_018/prints.gd snímá původní 3D prostory v Godotu bez rozhraní a modelu v ruce. Vybrány byly snímky 01, 10, 22 a 30. Osvětlení pro reprodukci na kartách je pomocné. Import má limit 960 px pro plochu 664 × 214. Jde o výtisky na tabuli, načítací obrazovky jsou samostatné. Změny skříně používají stávající vybavení a povrchy. Původ podkladů v zobrazených lokacích zůstává součástí níže uvedené kontroly.

[Evidence souborů](data/provenance.csv) uvádí zdrojovou cestu, velikost, SHA-256, původní skupinu a výsledek revize. Zahrnuje i zdroje, které se neexportují. Samotné autorství ani oprávnění k šíření nelze vyvodit z hashe nebo přítomnosti v Gitu. Prototyp zatím nemá uzavřenou právní ani distribuční přejímku.

## Třináct otevřených grafických zdrojů z I

Původní zavedení nebo poslední změna dokládá posloupnost souborů. U žádného z těchto obrázků se mi nepodařilo najít dostatečný původní licenční doklad. Zákaznické vizuální předlohy nezakládají oprávnění k dalšímu prodeji. Nepoužil jsem žádnou novou cizí předlohu jako texturu.

| Soubor | Git | Stav v Ledger 02 |
| --- | --- | --- |
| county_survey.svg | 0aa21bf | Bez nalezené přímé vazby v aktivním GDScriptu. Export všech zdrojů může soubor zahrnout. |
| field_grips.png | 1fd7de0 | Mimo export. V archivu zdrojů kvůli historii. |
| camera.png | 47e4931 | Používá field_kit.gd. |
| lift_tape.png | 47e4931 | Používá field_kit.gd. |
| print.png | 47e4931 | Používá field_kit.gd. |
| rail.png | 47e4931 | Bez nalezené přímé vazby v aktivním GDScriptu. Export všech zdrojů může soubor zahrnout. |
| sample.png | 47e4931 | Používá field_kit.gd. |
| torch.png | 47e4931 | Používá field_kit.gd. |
| tray_stock.png | 47e4931 | Používá field_kit.gd. |
| tweezers.png | 47e4931 | Používá field_kit.gd. |
| office_cork.jpg | 4ed54ca | Používá field_dispatch_board.gd a unit_wall.gd. |
| sorting_pigeonholes.jpg | 4ed54ca | Bez nalezené přímé vazby v aktivním GDScriptu. Export všech zdrojů může soubor zahrnout. |
| workstation_ls3.png | 033d927 | Mimo export. V archivu zdrojů kvůli historii. |

## Další skupiny

- Podklad ruky vychází z [MakeHuman](https://static.makehumancommunity.org/about/license.html) a kůže [Aksel od Mindfront](https://static.makehumancommunity.org/assets/assetpacks/skins02.html). Oba zdroje uvádějí CC0. Kredity a použitý commit jsou v souboru THIRD_PARTY.txt v balíčku pro Windows. Pět zdrojů RES má zachovanou původní síť a vazbu kosti, materiál se mění ve hře.
- Skenované povrchy od [Poly Haven](https://polyhaven.com/license) mají samostatný výčet v oznámení hry. Pravidla pro stažené materiály se nevztahují automaticky na jiné části webu. Nové vrstvy vybavení mají původ v projektových skriptech pod assets-raw/blender a v kontaktním výpočtu ze sítě.
- Zvukové podklady zahrnují foley a počasí v tools/SOUND-SOURCES.md, vlastní syntézu v assets-raw/sounds a stávající hudbu. Při distribuci ověřit původ jednotlivých stop i provedení, která mají pouze skupinový záznam. K novému prostorovému mixu nebyla stažena další knihovna.
- Godot, Anton, Crimson Text, Liberation a TeX Gyre Cursor doprovázejí licenční texty v Licence/. Liberation Sans Narrow má jinou licenci než aktuální příbuzné řezy. Při změně sady ponechat výjimku pro font.
- Grafika tiskovin a kreslených portrétů vzniká také v assets-raw/graphics. U adresáře fiktivních lidí unit16/directory.png označuje starší registr obrazový výstup OpenAI. Oddělit jej od procedurálně kreslených portrétů. Zahrnout také finální texty, ilustrace nebo jiný obsah vytvořený s pomocí generativních nástrojů do kontroly předem vytvořeného obsahu podle [Steamworks Content Survey](https://partner.steamgames.com/doc/gettingstarted/contentsurvey?l=english). Výběr případů z pravidel a seedu ve hře nevolá žádnou generativní službu. Před publikací znovu prověřit obsah dotazníku a práva. Žádné podání do obchodu neproběhlo.
