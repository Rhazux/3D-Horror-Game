---
title: Noční služba · 0.17-dev
date: 2026-12-14
tags: [vyvoj, vydani, testy, v0-17]
aliases: [Spisy V4, Výjezd 0.17]
---

# Noční služba · 0.17-dev

[Hra pro Windows x64](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/a09ff830407ef81e1347dd9d3371b8e1bd7ebf44) · [Galerie s grafy](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/2aeeaff52b14e3ee4cd2382456776a1bba30384f) · [Video s herním zvukem](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/2aeeaff52b14e3ee4cd2382456776a1bba30384f/sluzba.mp4) · [Zdroj sestavení](https://github.com/Rhazux/3D-Horror-Game/commit/8a9e70a0e3dd10b7d7798b25c23e328740e38357) · [[../hra/navod-pro-hrace|První výjezd]] · [[stav-0-16-2|Předchozí stav]]

> [!important] Vývojové sestavení pro hraní a připomínky
> Ověřené na jednom notebooku. Otevřený zůstává cíl stabilních 120 FPS ve všech budovách, srozumitelnost prvního protokolu a ověření práv ke starším podkladům před distribucí na Steamu.

## Co se hráči mění

- **Nový spis.** Námět, osoby, čas, místo, předmět a potřebné záznamy se kombinují při výjezdu ze služebny. Minulé případy ovlivňují další výběr. Hraní podle konkrétního kódu si zachovává původní zadání. Návrat do starého spisu se řídí jeho původní verzí.
- **Práce s listinami.** Nedatovaný otisk může vypovídat o dřívějším kontaktu. V případu s vratkou je potřeba dohledat stejnou značku v dalším záznamu. U nových docházek patří k prověřovaným lidem i ti, kdo mohli být na pochůzce. To odstraňuje rozpor, na který narazil první průchod v kapli. Čas a přítomnost prokazuje další záznam.
- **Orientace.** Plán otevře M. Další stisk se vrátí na původní stránku. Při hledání dveří pomůže označení klíče a části mapy. Barevné záložky neztrácejí barvu po přepnutí. Lišta výbavy, úvodní pokyny a titulky mají společně vymezený prostor.
- **Místo nálezu.** Na čtyřech adresách se mění plochy a místa uložení stop. Jinak působí zásuvky s adresami v třídírně, lavice v kapli a čalouněné řady v kině. Nemocnice si ponechává kostkovanou recepci a chodbu A. Na služebně přibylo vybavení pracovního místa. Místní ruchy používají prostorové zdroje u skutečného vybavení. Vzorky zvuku jsou z existující knihovny.
- **Grafika.** Příprava spisu běží na pracovním vlákně. Statické díly lze sloučit v rámci místnosti, stejné sedačky sdílejí geometrii. Volby pro mlhu, lokální stíny, rozlišení a detaily jsou oddělené. Přepínač `--safe-video` nabízí dočasný návrat k použitelnému obrazu.

## Co se ověřilo

| Zkouška | Rozsah |
|---|---|
| [Generátor a historie](../../docs/atlas-0.17/generator.md) | 625 vzorků na každou mapu a obtížnost. Z 10 000 případů mělo všech 10 000 jediné řešení podle dat. Dva opakované podpisy při nezávislém losování. 100 dalších případů v témže profilu bez bezprostředního opakování sledovaných prvků. |
| [Kompatibilita](../../docs/atlas-0.17/data/codesH.txt) | 262 starších kódů a samostatná [sada 160 případů](../../docs/atlas-0.17/data/peopleH.txt) pro registr dvaceti osob. |
| [Technické odevzdání a kariéra](../../docs/atlas-0.17/data/casesI.csv) | 39 různých vyřešených spisů v oddělených profilech včetně 16 nových kombinací, všech osmi kódů z her s agenty a N223-AD5JS-A. Kontrola příloh, XP a uložených údajů. |
| [První hry se spoilery](../../docs/atlas-0.17/hrani.md) | Osm průchodů agentů ve vykreslené hře před posledními opravami. Pouze dva plně doložené první protokoly. U obou návštěv kina byly odpovědi správně, důkaz k jedné z nich chyběl. [List pro lidské testování](../../docs/atlas-0.17/playtest.md) je prázdný. |
| [Konstrukce a Blender](../../docs/atlas-0.17/modely-0.17.md) | 27 nových modelů. Kontrola rozsahu pohybu u 56 dveří a otvorů 59 oken na čtyřech kódech. Po opravě při testu po jednom stupni žádný další hlášený střet. Funkční zkouška průchodu a obnovy zvlášť na 32 dveřích. |
| [Windows a vykreslení](../../docs/atlas-0.17/README.md) | 61 místností ze dvou úhlů. 48 scén ve 3 sadách po 16 kombinacích. Snímky nástěnek, archivu, terminálu a skutečných odběrů. Překryvy HUD, větší písmo a návrat na hlavní monitor. |
| [Stabilita](../../docs/atlas-0.17/stabilita.md) | 32 návratů v jednom procesu. Počet zvukových přehrávačů, zdrojů, uzlů a spotřeba paměti jsou v protokolu po jednotlivých krocích. Několikahodinová stabilita tím prokázána není. |

## Notebook, 1920 × 1080 High

[Úplný protokol](../../docs/atlas-0.17/vykon.md) · [Časy nástrojů a přípravy výjezdu](../../docs/atlas-0.17/interakce.md) · [Viditelnost](../../docs/atlas-0.17/vykreslovani.md)

Medián tří jízd na každé verzi, RTX 4060 Laptop, Vulkan, nativní obraz. Maximum je nejdelší snímek všech tří jízd nové hry. První sloupec s dvojicí srovnává 0.16.2-dev s 0.17-dev.

| Trasa | FPS před → po | 1% low před → po | 0,1% low | P95 / P99 (ms) | Max. (ms) | Do 8,33 ms | Do 6,94 ms |
|---|---:|---:|---:|---:|---:|---:|---:|
| Nemocnice | 144,6 → 144,7 | 92,9 → 93,0 | 76,8 | 9,02 / 10,00 | 126,91 | 86,4 % | 57,4 % |
| Kaple | 146,4 → 144,9 | 99,2 → 98,8 | 82,8 | 8,15 / 9,34 | 14,33 | 95,7 % | 56,8 % |
| Třídírna | 158,6 → 158,8 | 106,1 → 105,8 | 89,4 | 7,49 / 8,64 | 111,56 | 98,4 % | 83,9 % |
| Kino | 154,8 → 154,7 | 103,9 → 105,6 | 81,3 | 7,49 / 8,69 | 14,59 | 98,5 % | 77,2 % |
| Služebna | 317,8 → 317,4 | 238,6 → 244,8 | 176,4 | 3,74 / 3,85 | 8,75 | 100,0 % | 100,0 % |


Při prvním otevření příručky se medián nejdelšího snímku snížil ze 155,24 na 13,72 ms. U fotografie ze 42,65 na 16,20 ms. Dvě jiné prodlevy ve třetím běhu přetrvávají v datech. V nemocnici šlo o 126,91 ms, v třídírně o 111,56 ms. Samostatná kontrola stejných míst je nezopakovala. Příčina není prokázaná.

### Co odhalil časový záznam

Při otevření příručky se čekalo na vytvoření a první zobrazení přístroje. Sestavení I připravuje LS-3 při vstupu do kanceláře. Za připravený přístroj se platí další pamětí na služebně. Přenos fotografie zůstává na hlavním vlákně, zápis JPEG se zpracovává na pozadí. Při události zavření se zápis dokončí před uložením spisu. [Kontrola během zápisu](../../docs/atlas-0.17/data/closeI-run.txt) ověřila právě jeden čitelný snímek.

## Bezpečný návrat a další práce

Windows ZIP se stáhl zpět z distribuční revize `a09ff830407ef81e1347dd9d3371b8e1bd7ebf44`. Kontrolní součty všech 17 souborů souhlasily. Ověřený start i režim obnovy proběhly před přesměrováním zástupce. Předchozí sestavení zůstalo v samostatné složce. Pro testy se používaly soukromé zkušební profily.

- [Zdroj hry](https://github.com/Rhazux/3D-Horror-Game/commit/8a9e70a0e3dd10b7d7798b25c23e328740e38357) ve větvi `development/astra-0.17`. Samostatné distribuční revize obsahují stažitelné soubory. Záznam atlasu je `2aeeaff52b14e3ee4cd2382456776a1bba30384f`. Záznam s herním zvukem a místnosti pocházejí z H. Ve verzi I vznikly znovu snímky příručky, služebny, HUD a výbavy.
- [Manifest sestavení](../../docs/atlas-0.17/data/windows.json). SHA-256 staženého ZIPu `1c0f9db8d4f6f8118a89f896781f0cfb0a6d6ccf489994ff51752d982433098f`.
- Zpětné stažení galerie ověřilo všech 1 627 souborů proti revizi atlasu. SHA-256 galerijního ZIPu `13798a97596cf839b6ea537726a2c8a0a98682ef1d57970272e7f767eae484f8`.
- Při další úpravě začít prvním výjezdem do kina s novým hráčem. Zaznamenat, z čeho pozná, že k odpovědi potřebuje dvojici listin. Pak zkontrolovat zaměřování listin u klíčů, nedatované doklady, další doporučení v laboratoři a text archivu.
- Znovu porovnat nejpomalejší úseky při otočení a bouři. Ověřit starší hardware, skutečné DPI nad 96, přepnutí oken při hraní a delší běh se zvětšujícím se archivem. Některá provozní zázemí stále potřebují vlastní vybavení. [Příprava na Steam](../../STEAM_READINESS.md) včetně kontroly původu starších obrázků zůstává otevřená.

[[../technika/graphify|Mapa závislostí]] · [[denik-vyvoje|Vývojový deník]]
