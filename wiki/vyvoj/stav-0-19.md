---
title: Odložené spisy 0.19-dev Field 08
date: 2026-12-17
tags: [vyvoj, windows, v0-19]
---

# Stav · 0.19-dev Field 08

Soukromá zkouška `019-F08-e12024b7-8e19532a`. [Protokol s výsledky a limity](overeni-field08.md) · [Manifest](../../CURRENT.json) · [Obrazová kontrola](../../docs/atlas-0.19/field08/README.md) · [Připravenost k vydání](../../STEAM_READINESS.md)

Přibyly časové osy všech osob a oddělená kontrola odpovědí. Testy zahrnují průchody na všech čtyřech mapách a čtyřech obtížnostech. Veřejný Windows zůstává Ledger 05. K vydání je třeba prověřit zejména dvojznačnost, nezávislé hraní, práci s profily a oprávnění k obsahu.

Nové spisy N9 používají vydání scény 4. Rozložení se odvíjí od kódu a fyzicky dostupných míst. Při načtení starého uložení se respektuje jeho verze scény. [Původní zkoušky směn](overeni-field07.md).

<!-- history -->

## Historie · Field 06 a starší, do 17. 12. 2026

### Stav · 0.19-dev Field 06

17. 12. 2026 · [[overeni-field06|Ověření Windows]] · [[denik-vyvoje|Deník]] · [Atlas](../../docs/atlas-0.19/field06/README.md)

`019-F06-41642f0e-fec7d602` je soukromý vývojový export. Opravený záznam v nemocnici už po stisku E nesahá na uvolněný klíč. V kině lze číst obě položky v pravém horním rohu i při výběru nástroje. Přibylo porovnání cest a časů přes půlnoc. Hra stále čeká na nezávislé zkoušky a schválení práv.

<!-- history -->

## Historie · stav před Field 06, 17. 12. 2026

### Stav · 0.19-dev Field 05

17. 12. 2026 · [[overeni-field05|Přejímka sestavení 019-F05-13c0542f-a0189c76]] · [[denik-vyvoje|Deník]] · [Atlas](../../docs/atlas-0.19/field05/README.md)

Pracovní verze pro Windows se čtyřmi adresami. 48 automatických průchodů do archivu, tři samostatné obrazové zkoušky v nemocnici a samostatná kontrola obnovy po chybě zápisu. Pád grafické zkoušky 0xC0000005 blokuje vydání. Tři opakování byla bez pádu. Otevřená je zejména návaznost všech přesunů, nezávislé hraní, hlasové výkony, práva a přejímka na Steamu. High H beze změny.

<!-- history -->

## Historie · před Field 05

### Stav · 0.19-dev Field 04

16. 12. 2026 · **Vývojová zkouška, vydání pozastavené.** Služební průkaz zobrazuje stav účtu. Nové případy N8 propojují původní záznam, čas, vlastní poznámku a protokol. Zápis potvrzení odměny používá platný identifikátor i při pomlčce v ID výjezdu. Pozdější export 04c nahrazuje první zkoušku Field 04.

[[overeni-field04|Co bylo přezkoušeno a co chybí]] · [[denik-vyvoje]] · [Snímky](../../docs/atlas-0.19/field04/README.md)

V 04c zkontroluje placená příprava číslo spisu na dvou přečtených dokumentech. Označí přitom zdroje, které použila.

Oprava 04c přidává obnovu při přerušeném zápisu historie. Při použití dočasné kopie ověřuje návaznost na předchozí spisy.

<!-- history -->

## Historie · před Field 04

### Odložené spisy · 0.19-dev Field 03

**Soukromá zkušební verze pro Windows x64** · 16. 12. 2026 · [Herní zdroj 4307ccdd](https://github.com/Rhazux/3D-Horror-Game/commit/4307ccdda80723d570770b449c0605bcce170f30) · [[vyvoj/overeni-field03|Průchody a omezení]] · [[hra/navod-pro-hrace|Návod]]

> [!important] Zatím bez komerčního vydání
> Hraj z rozbalené složky Windows-0.19-dev-Field-03. Pro úpravy otevři v Godotu 4.7.2 soubor `src/project.godot`. Veřejná verze Windows zůstává na 0.18-dev Ledger 05. Číslo úrovně v rohu označuje kariéru.

**První výjezd.** Ve služebně zvol adresu a obtížnost. U prvního záznamu si přečti obě strany, ověř ho proti jinému dokladu a pokračuj za fyzickou stopou. U každé odpovědi v protokolu označ původní zdroje, odevzdej ho u východu a otevři archiv. Vlastní snímky a poznámky pomáhají s rekonstrukcí. Samy neprokazují vinu.

**Postup.** Výsledek účtuje doložené odpovědi. Zavření celého spisu se počítá samostatně. Při opravě dřívějšího pokusu může hráč získat jen kladný rozdíl proti už přiznané nejlepší odměně. Mince za službu se odečtou až po potvrzení. V K najdeš výstroj a dílnu. B otevírá stěnu, ze které vede cesta ke kartám a dopisům.

**Odezva hráčů.** Dosud žádný nezávislý účastník. Technické průchody nehodnotí zábavnost ani srozumitelnost. [[vyvoj/prvni-vecer-field03|Prázdný pozorovací protokol]]

**Před Steamem.** Zbývají práva k obsahu, lidské hraní a poslech, reálné zkoušky na dalším hardwaru, dokončení všech pracovních nástrojů a kontrola účtu vlastníkem. [Stav distribuce](../../STEAM_READINESS.md) · [Manifest](../../CURRENT.json) · [Galerie](../../docs/atlas-0.19/field03/index.html)

<!-- history -->

## Historie · před Field 03

### Odložené spisy · 0.19-dev Field 02

[[povrchy-field-02|Povrchy, pohyb a zvuk při otočce · High H]] · [[vykon-field-02|Předchozí srovnání D]]

**Stav k 16. 12. 2026 · neveřejný kandidát pro Windows x64. Komerční vydání pozastaveno.**

**Kde spustit hru** · Pro místní hraní použij zástupce Odlozene spisy. Ke změnám otevři `src/project.godot` v Godotu 4.7.2. V menu ověř verzi i označení Field 02. Ke stažení pro veřejnost zůstává [Ledger 05 High R5](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/0f78794e9fd43f3817e4a9dece07e6fe07f00c31).

**Jak probíhá případ** · Ve služebně zvol přes Space místo a obtížnost. V knize pod J si přečti výchozí otázku. Na místě zkontroluj líc i rub, porovnej záznamy a zapiš vlastní závěr. U protokolu vyber odpovědi a připoj původní listiny, které je dokládají. Odevzdej u východu a otevři hodnocení v archivu. [[hra/navod-pro-hrace|Návod pro hráče]]

**Jak poznat postup** · XP zvyšují úroveň, mincemi platíš ve výdejně. Pod K vyber konkrétní nástroj. Před platbou vidíš přesnou cenu a očekávaný zůstatek. Změnu povrchu stejného nástroje vlastníš trvale. Číslo v posledním sloupci počítá, kolik z osmi nástrojů už daný povrch má. [Nákup a restart](../../docs/atlas-0.19/README.md)

**Co ukázali hráči** · Žádná nová lidská pozorování. Úspěch automatizace nedokládá srozumitelnost, obtížnost ani zábavnost. [Formuláře zůstávají prázdné](../../docs/atlas-0.19/playtest/README.md).

**Co brání vydání** · Chybí nezávislé hraní, úplná dlouhodobá a grafická přejímka, ověření práv, kontrola v účtu vydavatele a rozhodnutí vlastníka. [Stav distribuce](../../STEAM_READINESS.md)

## Ověřené identity

| Položka | Hodnota |
|---|---|
| Zdroj testu H | `412eb407d9d286f6baf0b58e433e856326dec1a7` · samostatný soukromý ZIP |
| Zdroj Field 02 R5 | `1f3ac852ca08e68bb2b5268164758144a5fe91ea` na `development/astra-0.19` |
| Strom src | `b16eb3233cfcc1a2a0ab85694d2bc9d691828ce0` |
| Pravidla, formát spisu a kariéra | N6, schéma 1, účet 2 |
| Editor a vykreslování | 4.7.2.stable.official.ed1daf0bf, Vulkan Forward+, vlastní šablona High R5 |
| PCK SHA-256 | `b05fe9f2a22a9ae27cdc2b6a502fbd1829c7c0a0c96d8937770985f9293b004f` |
| ZIP SHA-256 | `ef8db6bf4ebe7534ef337930ab3bf6a3fe8e1cb197a26002984866c1ea82bfff` |
| Steam BuildID | Nepřiděleno v tomto předání |

[Manifest 26 souborů](../../CURRENT.json) uchovává oddělené verze. SHA předání se ukládá až mimo commit. Vlastní EXE je shodná dřívější šablona, verzi hry udává projekt v PCK. V čisté složce s diakritikou prošlo rozbalení, CRC, SHA souborů i spuštění přes Vulkan s izolovanými daty. Herní zástupci míří do stabilní složky Field 02. Kopie jejich parametrů uspěly ve dvou samostatných procesech.

## Kontroly a odpovědnost

| Oblast | Stav | Doklad nebo další kontrola |
|---|---|---|
| Windows a načtení knihy | Splněno pro místní spuštění | [Kontrolní program](../../tools/latency/field_019/verify.py). Zálohy starších verzí zůstávají oddělené. |
| Nákup a vybavení | Splněno v kontrolovaných průchodech | Cena 25 z 40 mincí. Na druhém profilu nákupy za 25 a 55 z 80. Uložení, restart, výdejna, výjezd a stav vybavení. [Snímky](../../docs/atlas-0.19/journal/README.md) |
| Generování, průchod a archiv | Splněno v rozsahu 10 000 datových případů, 48 průchodů a tří negativních kontrol | [Souhrn Field 02](../../docs/atlas-0.19/investigation02.md) a [původní Field 01](../../docs/atlas-0.19/investigation.md). Čtení listin a porovnání řeší automat. |
| Migrace a účet | Splněno v rozsahu kontrol | [61 kontrol kariéry](../../docs/atlas-0.19/history-career.md), [převod starších případů](../../docs/atlas-0.19/legacy.md). Úplná zkouška všech systémových selhání zůstává otevřená. |
| Obměna případů | Nesplněno v plném rozsahu | [Blízké dvojice](../../docs/atlas-0.19/history-pairs.md) se shodují v postupu. Návrhář má rozdělit výchozí místo a metodu a znovu porovnat 16 historií i ruční průchody. |
| Otočení a důkazy | Nesplněno pro stabilních 120 FPS. V chodbě A při otočení 1% low 101,6 FPS | [Srovnání stejné grafické kvality](../../docs/atlas-0.19/performance.md). Výsledky nelze přenést na jiné počítače. |
| Prostor a modely | Nesplněno v plném rozsahu | [Kontrola Field 01](../../docs/atlas-0.19/space.md) označila přesný spoj posuvného vstupu v nemocnici. Prověřit kolmost i šikmý pohled v exportu. [Rejstřík](../../docs/atlas-0.19/models.html) rozlišuje archivní a nové snímky. Všechny položky neprošly novým výtvarným zpracováním. |
| Stabilita a obraz | Neověřeno v plném rozsahu | Ověřit [hlášení Vulkan v kině](../../docs/atlas-0.19/vulkan.md), restart po delší hře a nejméně 128 návratů za 3 hodiny. Další cílové stroje a dlouhodobý růst VRAM nejsou potvrzené. |
| Srozumitelnost, zvuk a přístupnost | Neověřeno | Výzkumník s osmi hráči, samostatné první hraní, poslech, čitelnost a opakování po úpravách. [Plán](../../docs/atlas-0.19/playtest/README.md) |
| Licence a obchodní stránka | Nesplněno | Vlastník ověří každý sporný podklad i odvozeniny a schválí prodejní materiály. [Registr práv](../../docs/steam-019/rights.md) |
| Upload, kontrola Valve a souhlas vlastníka | Neověřeno | [Příprava a pořadí](../../docs/steam-019/README.md). Identifikátory jsou zástupné, žádný obsah nebyl odeslán do služby Steam. |
| Skutečné peněžní transakce | Nevztahuje se | Herní měna pochází z postupu v případech. |

## Závady, které sledovat

- **Editor.** Při prvním automatickém zavření po 145 snímcích proces editoru skončil kódem 0xC0000005. Editor přitom přeimportoval texturu výbavy. Příčinná souvislost není prokázána. Zafixovali jsme bezeztrátové nastavení a opravili typ podmínky výhradně pro vývojový test odměny. Další kontrola po 700 snímcích včetně otevření scény a spuštění z projektu skončila standardně. Vývojář má zopakovat otevření v čistém importu a sledovat výpis při ukončení.
- **Rub a připnutí.** Při proměnlivém kroku jeden ovladač po pořízení první listiny přešel dál, přestože ještě nebyl zaznamenaný rub. Kontrola poznámky skončila neúspěchem. Se stejným pevným krokem jako při referenční zkoušce prošla trasa 49,44 m včetně otočení, poznámky, připnutí, srovnání a návratu. Vývojář má oddělit čekání ovladače od reakce aplikace při pomalém snímku.
- **Třídírna.** Jeden Expert hlásil nedostatek místa u zdi v sektoru R před obnovením i po něm. Průchod šel dokončit. Prověřit pohled na umístění výbavy a předměty v daném rohu před grafickou přejímkou.

[[vyvoj/denik-vyvoje|Vývojový deník]] · [[technika/graphify|Graphify]] · [Atlas](../../docs/atlas-0.19/index.html)
