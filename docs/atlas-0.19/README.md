# Odložené spisy · 0.19-dev Field 09

[Sedm návštěv a tři noci v kapli](field09/README.md) · [Galerie pro místní otevření](field09/index.html) · [Výsledky](../../wiki/vyvoj/overeni-field09.md)

Porovnej nález před odběrem, měřítko v knize a svou poznámku o tom, co mohl člověk vidět a slyšet. Záběry pocházejí z rozbaleného Windows sestavení.

## Archiv · Field 08

[Stopy na čtyřech adresách](field08/README.md) · [Offline prohlížeč](field08/index.html) · [Výsledky](../../wiki/vyvoj/overeni-field08.md) · [Přehled map a modelů](models.html)

Snímky Windows x64 zachycují nález, práci páskou a detail se stupnicí. [Směny z Field 07](field07/README.md) ukazují různá zadání na téže adrese. [Field 06](field06/README.md) zachycuje předchozí etapu.

<!-- history -->

## Historie · Field 06 a starší, do 17. 12. 2026

### Odložené spisy · 0.19-dev Field 06

[Nová galerie](field06/README.md) · [Offline porovnání](field06/index.html) · [Celý atlas](index.html) · [Kontroly](../../wiki/vyvoj/overeni-field06.md)

Klikni na fotografii pro plný detail. U svaté Anny přepínej příjezd, první list, kazetu, rozhovor a práci na místě. V kině porovnej klíče před úpravou a po ní, výbavu přes Tab a větší text. V hlavním atlasu najdeš také místnosti, modely, starší měření a video s původním zvukem.

<!-- history -->

## Historie · stav před Field 06, 17. 12. 2026

### Odložené spisy · 0.19-dev Field 05

[Tři služby u svaté Anny](field05/README.md) · [Interaktivní srovnání](field05/index.html) · [Výsledky](../../wiki/vyvoj/overeni-field05.md) · [Přehled atlasu](index.html)

Dvanáct záběrů na třech skutečně otevřených spisech na stejné obtížnosti. [Starší srovnání kina](field04/README.md) zůstává samostatné.

<!-- history -->

## Historie · před Field 05

### Odložené spisy · 0.19-dev Field 04

[Průkaz, dvě cesty kinem a výdejna](field04/README.md) · [Otevřít atlas lokálně](index.html) · [Výsledky](field04/checks.json) · [Stav hry](../../wiki/vyvoj/overeni-field04.md)

Rozbal celý adresář s přílohami a otevři `index.html`. Přepínač průkazu srovnává Field 03 se služebnou Field 04. Přepínače prostorů a modelů vedou ke starším stavebním kontrolám.

<!-- history -->

## Historie · před Field 04

### Odložené spisy · 0.19-dev Field 03

[Nová galerie](field03/README.md) · [Otevřít offline](field03/index.html) · [Ukázka se zvukem](field03/preview.mp4) · [Případy a meze](../../wiki/vyvoj/overeni-field03.md)

Současné záběry pocházejí ze zdroje 4307ccdd. Starší porovnání níže dokumentuje Field 01 a 02. Měření těchto verzí se nevztahují na Field 03.

<!-- history -->

## Historie · před Field 03

### Odložené spisy · 0.19-dev Field 02
**Windows x64 · 16. 12. 2026 · [High H · 412eb407](https://github.com/Rhazux/3D-Horror-Game/commit/412eb407d9d286f6baf0b58e433e856326dec1a7) · R5 [1f3ac852](https://github.com/Rhazux/3D-Horror-Game/commit/1f3ac852ca08e68bb2b5268164758144a5fe91ea)**

[Otevřít místní atlas](index.html) · [Otočka a zvuk · H](opaque/README.md) · [Dřívější test D](high-r6/README.md) · [Kniha a vybavení](journal/index.html) · [Modely a místnosti](models.html) · [Návod](../../wiki/hra/navod-pro-hrace.md) · [Stav vydání](../../wiki/vyvoj/stav-0-19.md)

V prohlížeči otevři `index.html` v úplné místní kopii repozitáře. Na GitHubu lze níže otevřít jednotlivé obrázky. Interaktivní srovnání přepíná stejnou fázi nákupu mezi Field 01 a Field 02. Detail zvětší snímek dvakrát, pozici si můžeš posunout.

| [Field 01 · před](journal/confirmation.jpg) | [Field 02 · po](book/confirmation.jpg) |
| --- | --- |
| ![Původní potvrzení](journal/confirmation.jpg) | ![Nové potvrzení](book/confirmation.jpg) |

**Kniha výbavy.** Klávesou K ve služebně otevřeš knihu. Na levé straně vyber nástroj a otoč ho myší. Na pravé stránce si vyber povrch. Buy & equip ukáže cenu, Confirm ji odečte a Cancel vrátí náhled. Při opětovném nasazení zakoupeného povrchu nic neplatíš. Přes Desk fittings se dostaneš k vybavení kanceláře.

- [Odečtení ceny](book/paid.jpg), [nový proces](book/restart.jpg) a [svítilna v ruce](book/hand.jpg) pocházejí ze stejného testovacího účtu. Night Shift stál 25 ze 40 mincí. Zůstalo 15.
- [Krátké video se zvukem](book/volba.mp4) ukazuje jiný testovací účet. Svítilna a fotoaparát dostaly dvě různé úpravy za celkem 80 mincí. [Obě v ruce a v kufru](journal/README.md).
- [Štětec](book/brush.jpg) a [stolní lampa](book/lamp.jpg) jsou z vykreslené zkoušky ve zdrojovém Godotu. Automatická kontrola zahrnuje 32 povrchů a šest položek služebny. [Původ modelů](origin.md).

### Kniha v posledním exportu

[Kontrola rozložení](../../tools/latency/field_019/check_folio.gd) prošla 40 kombinací nástroje s povrchem včetně výchozího, 32 stavy potvrzení a šesti náhledy služebny. Celkem 78 rozložení a 3 645 instancí popisků a tlačítek, bez hlášeného přesahu rámu, překrytí tlačítek navzájem nebo s oblastí náhledu. Ověřeno také sdílení barev deníku a tří textur vazby a papíru. Tento běh byl bez vykreslení a nekontroluje kontrast nebo obsah všech pixelů. Viditelné rozložení ukazují snímky z reálného vykreslení.

Pro samostatnou kontrolu použij pracovní kopii EXE s odpovídajícím PCK, prázdnou datovou složku a oddělené proměnné prostředí APPDATA a LOCALAPPDATA. Vedle testovací kopie nastav v samostatném `override.cfg` v sekci `[autoload]` položku `AstraTest="*C:/Temp/QA/check_folio.gd"` s přesnou cestou ke skriptu. Spusť z této složky `./Odlozene-spisy.exe --headless --fixed-fps 60 --quit-after 300 -- --data-dir=C:/Temp/QA/novy-profil`. Očekávaný výstup je `FOLIO 78 layouts 3645 controls 0 warnings` a návratový kód 0. Konfigurace testovací kopie nepatří do běžné instalace.

## Co se měřilo

| Oblast | Kontrola |
| --- | --- |
| Nové případy | [Field 02](investigation02.md) · [Field 01](investigation.md) · [Staré kódy](legacy.md) |
| Obměna | [Historie 16 × 100](history.md) · [Podobné dvojice](history-pairs.md) |
| Postup | [Odměny, migrace a poškozený profil](history-career.md) |
| Prostor | [61 místností a osazení dveří](space.md) · [Rejstřík 189 modelů](models.html) |
| Výkon | [Stejná trasa na dvou sestaveních](performance.md) · [Kino a tři opakování bez záznamu](vulkan.md) |
| Hraní člověkem | [Prázdné formuláře a pokyny](playtest/README.md) |
| Distribuce | [Manifest](../../CURRENT.json) · [Připravenost](../../STEAM_READINESS.md) · [Původ a licence](../steam-019/rights.md) |

Přehled místností obsahuje i dobové snímky 0.18 s uvedením verze. Úplné průchody s odpověďmi a pracovní profily nejsou součástí tohoto veřejného atlasu. Záznamy herní obrazovky jsou z automatizovaných testů. Neproběhlo nezávislé hraní člověkem.
