# Přejímka 0.13.3-dev

Herní revize [18d33e5](https://github.com/Rhazux/3D-Horror-Game/commit/18d33e5d0aa3d4a373f790216f5988be4b72a72d). Výchozí obrazový audit 0.13.2-dev odpovídá revizi d647f31.

[Windows ZIP](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/distribution/windows-0.13.3-dev/Odlozene-spisy-0.13.3-dev-Windows.zip) · [Obrazový atlas](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/distribution/windows-0.13.3-dev/Odlozene-spisy-0.13.3-dev-Obrazovy-atlas.zip) · [Rozpis rozhodujících příloh](PRIPADY.md)

SHA-256 herního ZIPu je 80ea35a3e28db1e17ba6d9b683ce52a9a2356f23d2af1da5549ac7316f4d97c1. Rozbalený EXE a PCK odpovídají souborům v ověřeném adresáři.

## Průchody a archiv

Stejných 32 kódů jako v původním auditu. Každý průchod používá základní výbavu a samostatný profil. Automat spustil spis jeho kódem a pohyboval postavou přes kolize. Pro naplánování trasy znal polohy předmětů. Stopy získal zamířením a interakcí, vzorky zpracoval na terminálu. Odvození vycházelo ze získaných podkladů. Automat vybral odpovědi přes ovládací prvky protokolu, přiložil důkazy a znovu otevřel stejné odevzdání v archivu. U rozbalovací nabídky použil signál vybrané viditelné položky. Průchody běžely nad distribuovaným PCK v odpovídajícím konzolovém Godotu pro Windows bez vykreslování. Čtyři samostatné záznamy cesty z tabule byly pořízeny z distribuovaného Windows EXE. Samostatné objevování stop člověkem zůstává neověřené.

| Adresa | Obtížnost (1–4) | Režim | Kód | Získané podklady | Chůze v m | Doložené odpovědi |
| --- | ---: | --- | --- | ---: | ---: | ---: |
| Nemocnice | 1 | Cold Case | N112-YEZDR-A | 10 | 205.4 | 3/3 |
| Nemocnice | 2 | Cold Case | N122-YY4ZF-A | 10 | 385.5 | 2/2 |
| Nemocnice | 3 | Cold Case | N132-XPDSV-A | 12 | 331.3 | 3/3 |
| Nemocnice | 4 | Cold Case | N142-7MK3V-D | 23 | 453.1 | 4/4 |
| Kaple | 1 | Cold Case | N412-3XBEG-A | 14 | 314.4 | 2/2 |
| Kaple | 2 | Cold Case | N422-CDJVX-E | 13 | 343.6 | 3/3 |
| Kaple | 3 | Cold Case | N432-LXRBP-B | 13 | 469.8 | 4/4 |
| Kaple | 4 | Cold Case | N442-VPARY-G | 19 | 304.9 | 4/4 |
| Třídírna | 1 | Cold Case | N312-9PGUE-A | 10 | 216.8 | 2/2 |
| Třídírna | 2 | Cold Case | N322-NXED8-G | 10 | 267.3 | 2/2 |
| Třídírna | 3 | Cold Case | N332-Z3SGW-A | 19 | 365.9 | 4/4 |
| Třídírna | 4 | Cold Case | N342-YGTDR-B | 19 | 391.1 | 4/4 |
| Kino | 1 | Cold Case | N212-UX23S-A | 13 | 430.8 | 2/2 |
| Kino | 2 | Cold Case | N222-7SLEL-D | 9 | 348.5 | 2/2 |
| Kino | 3 | Cold Case | N232-4MKLV-C | 15 | 244.3 | 5/5 |
| Kino | 4 | Cold Case | N242-TXEXG-B | 22 | 595.9 | 4/4 |
| Nemocnice | 1 | Night Shift | N112-4TAXX-H | 9 | 278.0 | 2/2 |
| Nemocnice | 2 | Night Shift | N122-6SJNZ-B | 9 | 196.4 | 2/2 |
| Nemocnice | 3 | Night Shift | N132-4PG4M-B | 14 | 339.7 | 5/5 |
| Nemocnice | 4 | Night Shift | N142-KLWGK-B | 22 | 513.9 | 4/4 |
| Kaple | 1 | Night Shift | N412-3CR95-C | 10 | 280.0 | 3/3 |
| Kaple | 2 | Night Shift | N422-5QCP2-B | 11 | 319.7 | 2/2 |
| Kaple | 3 | Night Shift | N432-MQ8QV-C | 20 | 342.0 | 4/4 |
| Kaple | 4 | Night Shift | N442-V3C2T-D | 19 | 502.7 | 4/4 |
| Třídírna | 1 | Night Shift | N312-6UKHW-N | 13 | 280.9 | 2/2 |
| Třídírna | 2 | Night Shift | N322-XMSQ7-C | 11 | 221.1 | 2/2 |
| Třídírna | 3 | Night Shift | N332-JUZLS-B | 14 | 343.7 | 4/4 |
| Třídírna | 4 | Night Shift | N342-NUDA6-C | 25 | 415.9 | 4/4 |
| Kino | 1 | Night Shift | N212-YXYJZ-C | 9 | 219.4 | 2/2 |
| Kino | 2 | Night Shift | N222-VFG57-D | 12 | 301.8 | 2/2 |
| Kino | 3 | Night Shift | N232-VXM2Q-B | 14 | 322.5 | 5/5 |
| Kino | 4 | Night Shift | N242-4QQFQ-D | 23 | 438.6 | 4/4 |

Celkem 101 z 101 požadovaných odpovědí, délka automatických průchodů 10.98 km. Při prvním běhu N442-V3C2T-D automat nenašel postoj u dveří. Po rozšíření výběru sousedního postoje dokončil stejný spis nad totožným PCK.

## Záporné kontroly

Tři oddělené pokusy s N412-3XBEG-A. Každý se uložil do archivu.

| Odevzdání | Stav odpovědi na pachatele | Celkové skóre |
| --- | --- | --- |
| Prázdný protokol | Bez odpovědi | 0/2 |
| Jiná osoba | Chybný závěr | 1/2 |
| Správná osoba bez příloh | Správně, chybí opora | 0/2 |

## Průchody dveřmi a uložení

Samostatné trasy v kapli, třídírně a kině vstoupily do všech veřejných místností, rozsvítily a zhasly baterku, otevřely důkaz a vrátily se provozními dveřmi. Další test zavřel a otevřel dveře z obou stran a po automatickém uložení obnovil stav i směr otevření.

| Adresa | Obousměrně vyzkoušené dveře | Obnovení |
| --- | ---: | --- |
| Kaple | 5 | Prošlo |
| Třídírna | 6 | Prošlo |
| Kino | 6 | Prošlo |

## Staré spisy a rozhraní

Profil vytvořený ve 0.13.2 obsahoval dva archivované pokusy a jeden rozehraný spis. Po restartu v 0.13.3 zůstaly přístupné staré výsledky a obnovený spis včetně poznámek a připnutí. Geometrie CRT a seznamu osob prošla při 1280 × 720, 1920 × 1080 a 2560 × 1440 ve velkém písmu. Test vybral Gabrielu Charvátovou mezi 20 osobami a zkontroloval čtyři volby. V 21řádkovém archivu se obsah o šířce 632 vešel do sloupce šířky 640. Šlo o kontrolu rozměrů ovládacích prvků.

## Měření výkonu

Godot 4.7.2, Forward+, Vulkan, RTX 4060 Laptop GPU. Tři střídavé páry nezávislých startů. Skutečné vykreslované rozlišení bylo 1024 × 576, měřítko 3D 1,0. Ve služebně hráč ušel 2,30 m dopředu a vrátil se ke startu. V rámci každého startu se jednou otevřela tabule, výdej a deník případu N142-7MK3V-D. Čas zahrnuje první vykreslený snímek. Hodnoty jsou v milisekundách.

| Verze a běh | Snímky | p50 | p95 | p99 | Tabule | Kufr | Deník |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 0.13.2 · 1 | 359 | 6.961 | 7.257 | 7.403 | 98.153 | 14.254 | 29.996 |
| 0.13.2 · 2 | 358 | 6.961 | 7.252 | 7.372 | 90.739 | 12.710 | 25.920 |
| 0.13.2 · 3 | 359 | 6.970 | 7.255 | 7.384 | 94.300 | 14.135 | 27.075 |
| 0.13.3 · 1 | 358 | 6.963 | 7.261 | 7.415 | 102.885 | 12.270 | 24.897 |
| 0.13.3 · 2 | 358 | 6.972 | 7.236 | 7.365 | 91.689 | 11.156 | 25.068 |
| 0.13.3 · 3 | 358 | 6.959 | 7.274 | 7.425 | 90.448 | 10.362 | 24.888 |

Mediány tří běhů

| Verze | p50 | p95 | p99 | Tabule | Kufr | Deník |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 0.13.2 | 6.961 | 7.255 | 7.384 | 94.3 | 14.135 | 27.075 |
| 0.13.3 | 6.963 | 7.261 | 7.415 | 91.689 | 11.156 | 24.897 |

Plynulost této trasy je prakticky stejná. Výdej a deník se v mediánu otevřely rychleji. Výsledky nelze přenést na jiné rozlišení ani na dlouhou relaci. Při normálním ukončení měření Godot v obou verzích ohlásil sedm neuvolněných textur. Procesy skončily s kódem 0.

## Obrazové ověření

[65 dvojic a další pohledy](README.md) zachycují původní úhly. Přímý kužel baterky stále přesvětluje některé listiny, část mapy okresu a světlé pořadače. Kufr má pěnové přepážky, jednotlivé fyzicky vyjímatelné nástroje chybí. Personální skříňky jsou statické. Tabulka 104 nemá vlastní interaktivní překlad. První samostatné hraní anglicky mluvícího člověka ani jeho poslechové hodnocení se neuskutečnily.

## Opakování

Testovací skript src/tests/field_acceptance.gd je ve zdrojové revizi sestavení. Spouští se externě proti exportovanému PCK. Vyber pro každý pokus nový adresář a přesměruj APPDATA na zvláštní prázdný adresář. Pro Night Shift přidej --night, pro zápornou kontrolu --negative=empty, --negative=wrong nebo --negative=weak. Parametr --door-test spouští samostatný průchod dveřmi.

    Godot_console.exe --headless --fixed-fps 60 --main-pack Odlozene-spisy.pck --script C:/test/field_acceptance.gd -- --data-dir=C:/test/profil-01 --solve=N412-3XBEG-A

Skript [frame_times.gd](testy/frame_times.gd) vyžaduje vykreslování. Použij stejné nastavení okna, GPU a samostatný profil pro obě porovnávané verze.
