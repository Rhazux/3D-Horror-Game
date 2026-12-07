# Ověření Windows buildu 0.13-beta-dev

Spustitelnému balíčku odpovídá zdrojová revize `e906e070f74b1046648f613764abdfb4616d56a6`. Měření a testy proběhly 7. prosince 2026.

## Chůze a časování rozhraní

Windows 11 Home, AMD Ryzen 9 7845HX, 12 jader a 24 vláken, 15,21 GiB paměti dostupné systému, NVIDIA GeForce RTX 4060 Laptop GPU, ovladač 32.0.16.1742, Vulkan Forward+. Notebook byl připojen do sítě a používal režim Silent. Na všech trasách se používá vysoká kvalita, GI, odrazy a prach. Měření 0.13 má MSAA 4×, vypnutou VSync, neomezené FPS a pevné měřítko 3D 1,00. Každý řádek začíná novým procesem a odděleným profilem. Stav diskové mezipaměti ovladače nebyl resetován. B až E patří vývojovému mezikroku 8c32d41, F až H přímo předávanému ZIP e906e07. C a D měly celoobrazovkového klienta 1920×1080 a větší renderovací cíl. V E se použilo bezrámečkové okno s explicitním rozlišením v konfiguraci, které také vykázalo větší renderovací cíl. V G a H fungovala celá obrazovka s klientem 1080p.

Trasa vede přes místnosti, ve středu každé následuje otočka. Kód N222-AAAAB-A má osm osob. D a H používají expertní N242-AAAA4-A s dvaceti lidmi. Program odděluje tři sekundy po načtení, chůzi a UI. Průměr FPS je počet vykreslených snímků dělený dobou chůze. Pro 1% a 0,1% low se vezme odpovídající počet nejpomalejších snímků zaokrouhlený nahoru a vypočte se jejich skutečný průměr FPS. Špička RAM je největší zjištěný pracovní soubor procesu při vzorkování jednou za 750 ms. VRAM uvádí Godot na konci trasy. Release runtime pro vlastní statickou paměť vracel nulu, a proto ji tabulka neuvádí.

| Běh | Klient | Renderovací cíl | FPS | 1% low | 0,1% low | Medián ms | p95 ms | p99 ms | Max ms | >25 / >50 ms | Načtení s | RAM MiB | VRAM MiB |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---|---:|---:|---:|
| A1 · 0.12 | 1600x900* | — | 190.4 | — | — | 5.30 | 5.73 | 5.84 | 16.3 | 0 / 0 | 4.8 | — | — |
| A2 · 0.12 | 1600x900* | — | 174.8 | — | — | 5.78 | 6.28 | 6.40 | 16.3 | 0 / 0 | 4.9 | 1450 | — |
| B1 · 0.13 | 1600x900 | 1600x900 | 187.6 | 96.2 | 21.8 | 5.30 | 5.72 | 5.81 | 54.9 | 13 / 2 | 5.0 | 1434 | 878.8 |
| B2 · 0.13 | 1600x900 | 1600x900 | 177.4 | 150.2 | 117.1 | 5.58 | 6.22 | 6.37 | 14.4 | 0 / 0 | 5.0 | 1486 | 878.4 |
| C · 0.13 | 1920x1080 | 2304x1296 | 137.6 | 114.1 | 71.4 | 7.03 | 7.81 | 7.96 | 37.2 | 1 / 0 | 5.2 | 1606 | 1058.9 |
| D · 0.13, 20 lidí | 1920x1080 | 2304x1296 | 132.6 | 109.9 | 64.2 | 7.72 | 7.94 | 8.17 | 49.2 | 1 / 0 | 5.4 | 1636 | 1064.2 |
| E · 0.13, dva průchody | 1920x1080 | 2304x1296 | 130.1 | 117.3 | 99.7 | 7.63 | 8.11 | 8.24 | 16.2 | 0 / 0 | 5.2 | 1599 | 1059.3 |
| F · dodaný ZIP | 1600x900 | 1600x900 | 183.0 | 161.8 | 133.1 | 5.39 | 5.82 | 5.94 | 8.3 | 0 / 0 | 5.0 | 1463 | 878.8 |
| G · dodaný ZIP, 2 průchody | 1920x1080 | 2304x1296 | 132.2 | 120.2 | 97.1 | 7.59 | 7.81 | 7.95 | 26.0 | 1 / 0 | 5.0 | 1609 | 1057.9 |
| H · dodaný ZIP, 20 lidí | 1920x1080 | 2304x1296 | 132.0 | 118.2 | 90.9 | 7.70 | 7.90 | 8.01 | 16.3 | 0 / 0 | 5.3 | 1636 | 1061.6 |

\* Původní EXE vypisovalo jen logický viewport. U 0.12 nejsou skutečné průměry nejhorších 1 % a 0,1 % snímků ani VRAM. Procentily jsou zachované v původních protokolech. V pracovním průběhu se střídaly obě verze také před finální revizí. Předběžná měření revize b6af523 mají ve jménu souboru její hash.

První a opakovaná trasa G v témže procesu podle herního záznamu:

    1. průchod (první po spuštění): snímků 8104 | medián 7.60 | p95 7.83 | p99 8.04 | max 26.0 ms
    2. průchod (zahřátý): snímků 8010 | medián 7.59 | p95 7.79 | p99 7.91 | max 8.4 ms

### První vykreslený snímek po otevření, ms

| Běh | Desky | Deník | Osoby | Dokument | Laboratoř | Protokol | Dveře | Výsledek | Volba pavilonu |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| A1 · 0.12 | 7.4 | 12.0 | 33.1 | — | 32.3 | 10.6 | 5.8 | 12.7 | 46.1 |
| A2 · 0.12 | 7.4 | 13.7 | 35.7 | — | 33.8 | 10.1 | 5.9 | 12.0 | 49.9 |
| B1 · 0.13 | 6.6 | 12.8 | 38.9 | 45.3 | 31.7 | 12.6 | 6.1 | 13.4 | 33.6 |
| B2 · 0.13 | 8.0 | 12.4 | 39.9 | 46.8 | 33.6 | 11.9 | 6.6 | 15.0 | 36.2 |
| C · 0.13 | 8.4 | 11.5 | 35.5 | 40.8 | 28.5 | 10.8 | 6.4 | 15.1 | 37.8 |
| D · 0.13, 20 lidí | 7.9 | 12.1 | 49.5 | 44.8 | 42.0 | 14.3 | 6.5 | 22.7 | 37.4 |
| E · 0.13, dva průchody | 9.3 | 12.2 | 39.9 | 46.7 | 31.3 | 11.8 | 7.5 | 14.9 | 37.3 |
| F · dodaný ZIP | 8.0 | 11.3 | 35.1 | 42.1 | 30.9 | 10.9 | 6.0 | 13.3 | 33.7 |
| G · dodaný ZIP, 2 průchody | 9.2 | 11.6 | 37.9 | 43.9 | 30.0 | 15.3 | 6.4 | 14.2 | 40.6 |
| H · dodaný ZIP, 20 lidí | 8.3 | 14.2 | 50.1 | 44.0 | 46.4 | 14.5 | 6.6 | 22.5 | 35.7 |

Karty pavilonů sdílejí načtené textury. V A1 a A2 první otevření karet trvalo 46,1 a 49,9 ms. Při B1 to bylo 33,6 ms. U dvaceti lidí v D trval první snímek seznamu 49,5 ms, dokumentu 44,8 ms a porovnání 42,0 ms. Měřené GPU bylo během některých těchto záseků kolem 6 ms. Čas zbývající do dokončení snímku tento vzorek nepřiřazuje jednotlivým funkcím. Dalším krokem je změřit stavbu uzlů deníku, počítání rozvržení a první vykreslení jednotlivě.

B1 obsahoval shluk delších snímků při otáčení ve služebním vestibulu a ve vrátnici. Při B2 na stejné trase nebyl snímek nad 25 ms. Během prvního měření končil starší diagnostický proces, což omezuje srovnatelnost nejhorších hodnot B1. Příčinu nelze s jistotou připsat hře ani tomuto procesu. Průměrné FPS se mezi opakováními liší i u původního EXE, takže tyto běhy samy nedokládají změnu celkové rychlosti.

### Samostatné vzorkování scén

Kamera se na pevných stanovištích šest sekund otáčí. Následují skutečné řádky z měření revize 8c32d41 před posledními opravami popisků. CSV obsahuje časy snímku, CPU, fyziky, GPU, počet vykreslovacích volání, počet primitiv a objektů. Přiřazení času konkrétním GPU průchodům, snímek v RenderDoc, stav termálního omezení ani příčiny jednotlivých kompilací shaderů se v této verzi neměřily.

```text
Benchmark pripad – 2026-12-07T15:03:52 spis N222-AAAAB-A
okno 1600x900, renderer forward_plus, GPU NVIDIA GeForce RTX 4060 Laptop GPU
client 1920x1080 px, render target 2304x1296 px, 3D scale 1.00, MSAA 2, FPS cap 0
vysoká kvalita true, GI true, odrazy true, prach true
snímků 6364 | medián 7.62 ms | p95 8.15 ms | p99 8.33 ms | nad 33,3 ms: 1 | nejhorší 38.93 ms (Telefonní ústředna) | průměr FPS 132.5
místo; ms snímek; ms GPU; ms skripty; draw calls; primitiva
Služební vestibul; 7.08; 6.69; 7.94; 535; 1183520
Vrátnice; 7.05; 6.66; 7.89; 535; 1183520
Telefonní ústředna; 7.38; 6.98; 12.40; 535; 1183520
Zasedací sál; 7.80; 7.38; 8.25; 535; 1183520
Laboratoř; 7.80; 7.38; 8.28; 535; 1183520
Provozní archiv; 7.81; 7.40; 8.38; 535; 1183520
Rozvodna a výdejna nářadí; 7.80; 7.38; 8.40; 535; 1183520
Kancelář provozu; 7.78; 7.37; 8.37; 534; 1182681
```

## Hratelnost, regresní testy a angličtina

| Pavilon | 1 | 2 | 3 | 4 |
|---|---|---|---|---|
| Admissions | N112-AAAAW-A | N122-AAAA4-A | N132-AAABF-A | N142-AAAA8-A |
| Operations | N212-AAAAX-A | N222-AAAAB-A | N232-AAAA7-A | N242-AAAA4-A |
| Supply | N312-AAAAW-A | N322-AAABE-A | N332-AAAA4-A | N342-AAABD-A |
| Music | N412-AAAAX-A | N422-AAABD-A | N432-AAAAW-A | N442-AAAA6-A |

Každý kód prošel herní scénou. Celkem 3 631 m po fyzikální podlaze a 1 717 kliknutí. Zkoušely se sběr předmětů, přechod do laboratoře, práce s osobou, podložení hypotézy, výsledek, archiv a načtení uloženého případu. Jednotlivé varianty zakončení používají i přímé volání a protokol toto uvádí. Výběr ze čtyř map a čtyř obtížností měl samostatný test, 112 kliknutí a kontrolu zobrazení oběti až po vstupu. Jména a odpovědi v surovém technickém logu prozrazují řešení.

| Kontrola | Výsledek a meze |
|---|---|
| Neměnnost starých případů | 262 ze 262 vydaných kódů N odpovídá referenčním kontrolním součtům. Generátor S dokončil 256 případů bez selhání a 384 přímých sestavení bez vady. Odhalil všech devět úmyslně poškozených vstupů. Regrese S zkontrolovala 12 dřívějších kódů, starou pozici, původní hodnocení a otevření archivu. Při ukončování historického testu se engine pokusil předat fokus prvku mimo strom. |
| Anglické podklady | 278 ze 278 případů N zachovalo stejná kanonická data. Kontrola ověřila titul, přední a zadní stranu proti nezměněnému vstupu, nevyplněné značky a vybrané části zprávy. Částečně přeložená věta může tímto testem projít. |
| Referenční význam | N222 zachovává tři odlišné časy vydání, vrácení a nového vydání. N322 vyžaduje správný směr 4 min 52 s a správnou společnou událost. V N422 existují právě dvě krevně slučitelné osoby. |
| Příběh, rozmístění a kariéra | Samostatné testy prošly pro uložení vzorku, porovnání, poznámky, pořadí stopy a obratu, změnu polohy podkladů a kariérní hodnocení. Test příběhu prošel 29 spisů od každého ze tří mechanismů. |
| Katalog | 836 jedinečných záznamů, 378 různých přímo zapsaných klíčů ve volání tr nebo tr_n bez chybějící definice, žádný prázdný samostatný překlad. Složené dynamické klíče vyžadují běhové ověření. |
| Jazykové prostředí | Běh s českým systémovým jazykem vybral angličtinu. Dočasný druhý jazyk změnil již otevřený deník, výběr pavilonu, ceduli ve 3D, řádek výpovědi a archiv. Ověřené jsou plurály pro 0, 1 a 2. |
| Velké písmo | Expertní spis s dvaceti jmény prošel v 1280×720, 1920×1080 a 2560×1440. Test sleduje mimo jiné návrat na konkrétní místo v seznamu, otevření originálu, přidání na osu, srovnání v laboratoři a odevzdání protokolu. |
| Migrace | V existujícím 0.12 PCK byl vytvořen zkušební profil, včetně české vlastní poznámky, připnutí, důvodu označení a dvou pokusů. Po dvou otevřeních v aktualizovaném projektu a kontrole v novém PCK zůstaly zachované důkazy, otevřené dveře, rozpracovaný formulář, dvě položky v archivu a 20 XP. Samostatný test izolace potvrdil čtyři soubory v pojmenovaném profilu a nezměněné standardní uložení. |
| Snímky | Devět dvojic snímků z obou verzí má přesnou shodu zapsaných transformací a zorného úhlu 75°. Rozhraní, tabule a tiskové podklady vyžadují také ruční jazykovou kontrolu. |

### Opakování měření

Kopii rozbaleného Windows ZIP spusť příkazem `Odlozene-spisy.exe --resolution 1600x900 --language cs -- --case-code=N222-AAAAB-A --walk --profil=mereni`. Parametr `--passes=2` za oddělovačem změří první a zahřátý průchod v jednom procesu. Pro samostatný profil scény nahraď `--walk` parametrem `--benchmark`. Výsledky leží v podsložce profily/mereni uživatelského adresáře hry. Pro opakování v 1080p zkontroluj v logu velikost klienta **i** renderovacího cíle. Technické přílohy předání jsou ve složce QA. Zdrojové testy se spouštějí v Godotu 4.7.2 přes jejich jednotlivé scény v src/tests.


## Výsledek proti cíli na dostupném notebooku

Dodaný ZIP dosáhl v G a H průměru 132,2 a 132,0 FPS. V G byl nejslabší snímek při prvním průchodu 26,0 ms, v zahřátém průchodu 8,4 ms. To při klientovi 1920×1080 spadá do cílového průměru 100–144 FPS. Engine vykázal texturu viewportu 2304×1296, proto výsledek neoznačujeme za měření přesně 1920×1080 vnitřních pixelů. Při dvaceti osobách trvalo první otevření seznamu 50,1 ms, dokumentu 44,0 ms a laboratoře 46,4 ms. Cíl minimálních záseků v uživatelském rozhraní zůstává otevřený. Pro 1440p na RTX 5070 Ti ani pro slabší 60FPS sestavu nebyl k dispozici odpovídající fyzický počítač.
