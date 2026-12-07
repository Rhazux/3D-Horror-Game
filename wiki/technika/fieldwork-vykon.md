# Výkon Windows 0.15 Fieldwork a výchozího 0.14

Ryzen 9 7845HX, NVIDIA GeForce RTX 4060 Laptop GPU, Windows 11 Home x64 (10.0.26300), ovladač NVIDIA 32.0.16.1742, Godot 4.7.2, Vulkan Forward+. Každý řádek vznikl v procesu dodaného Windows EXE s vlastním profilem. Měření 0.14 běželo přímo ve složce původního balíku. Cache ovladače zůstala zachována. Napájení ze sítě zaznamenalo Windows v 16/16 bězích.

Stejné nastavení pro obě verze: High, GI, odrazy, MSAA 4×, VSync vypnutá, bez limitu FPS. Rozměry renderu měří sonda po vykreslení neprůhledné geometrie. V každé místnosti měří dva úseky chůze a otáčení po 1,6 s. Přesun mezi měřicími místy, načítání a překreslení UI se evidují zvlášť.

## Střídavé měření stejného scénáře

Údaje představují čas od vstupu do dokončení kreslení v milisekundách. První otevření v každém novém procesu je samostatný vzorek. Opakování probíhá ve stejném procesu. Výchozí předání samostatně zaznamenalo 38,4 ms pro první tabuli.

| Akce | Build | První otevření ve všech bězích (ms) | Medián prvního sestavení / vykreslení (ms) | Medián opakování (ms) |
|---|---|---|---|---|
| Planning Board | 0.14 | 41.6, 42.6, 42.5 | 32.9 / 42.5 | 29.6 |
| Planning Board | 0.15 | 33.0, 34.9, 35.2 | 24.9 / 34.9 | 22.0 |
| Evidence & Suspects | 0.14 | 15.8, 14.3 | 8.6 / 15.0 | 8.3 |
| Evidence & Suspects | 0.15 | 13.1, 14.3 | 7.9 / 13.7 | 8.6 |
| Return to office | 0.14 | 20.2, 20.1 | 13.6 / 20.2 | — |
| Return to office | 0.15 | 20.7, 19.9 | 13.6 / 20.3 | — |
| Open updated archive | 0.14 | 6.2, 5.7 | 3.5 / 6.0 | — |
| Open updated archive | 0.15 | 5.8, 6.2 | 3.4 / 6.0 | — |

## Jednotlivé adresy na 0.15

Časy odpovídají mediánu, 95. a 99. percentilu. 1 % a 0,1 % low FPS se počítá převrácením průměrného času nejpomalejšího příslušného podílu snímků.

| Adresa | Úsek | Snímky | Medián / p95 / p99 ms | 1 % / 0,1 % low FPS | Nad 25 ms | Nejhorší snímek a prostor |
|---|---:|---:|---|---|---:|---|
| County Records Office | 1 | 392 | 4.12 / 4.52 / 4.78 | 182.0 / 161.4 | 0 | 6.2 ms · County Records Office |
| County Records Office | 2 | 387 | 4.16 / 4.59 / 4.95 | 186.7 / 159.7 | 0 | 6.3 ms · County Records Office |
| St. Anne’s Hospital | 1 | 1655 | 5.68 / 6.97 / 7.72 | 115.1 / 100.3 | 0 | 10.6 ms · Admissions Hall |
| St. Anne’s Hospital | 2 | 1613 | 5.90 / 6.99 / 7.86 | 107.9 / 80.1 | 0 | 14.9 ms · Switchboard |
| Blackthorn Chapel | 1 | 1787 | 5.38 / 6.14 / 6.57 | 135.2 / 119.6 | 0 | 8.5 ms · Sacristy |
| Blackthorn Chapel | 2 | 1686 | 5.69 / 6.53 / 8.40 | 100.7 / 65.8 | 0 | 18.3 ms · Chapel Nave |
| North Quay Sorting Office | 1 | 1902 | 5.04 / 6.08 / 6.84 | 126.6 / 106.7 | 0 | 9.5 ms · Parcel passage |
| North Quay Sorting Office | 2 | 1815 | 5.34 / 6.17 / 6.49 | 130.3 / 76.9 | 0 | 17.4 ms · Sorting Hall |
| Cinder Beck Pumping Station | 1 | 1880 | 5.14 / 5.92 / 7.04 | 125.1 / 110.4 | 0 | 9.7 ms · Control Room |
| Cinder Beck Pumping Station | 2 | 1826 | 5.31 / 6.01 / 6.38 | 120.6 / 67.7 | 0 | 17.2 ms · Pump Hall |
| Greywick Picture House | 1 | 1920 | 5.01 / 5.89 / 6.75 | 129.3 / 116.6 | 0 | 8.6 ms · Service passage |
| Greywick Picture House | 2 | 1890 | 5.04 / 5.96 / 6.68 | 113.5 / 68.3 | 0 | 16.8 ms · Auditorium Stage |
| Greywick Picture House · nativní, velké písmo | 1 | 1927 | 5.04 / 5.85 / 6.21 | 140.3 / 124.3 | 0 | 8.1 ms · Foyer |
| Greywick Picture House · nativní, velké písmo | 2 | 1892 | 5.08 / 6.07 / 7.23 | 106.0 / 65.2 | 0 | 18.3 ms · Auditorium Stage |

| Adresa | Spawn / výjezd (s) | Špička pracovní paměti / koncová VRAM (MiB) | Nejpomalejší první UI (sestavení / vykreslení v ms) |
|---|---|---|---|
| County Records Office | 1.78 / — | 1408 / 769 | Equipment Counter · 16.2 / 269.9 |
| St. Anne’s Hospital | 2.04 / 0.33 | 1450 / 786 | Field kit · 6.7 / 232.5 |
| Blackthorn Chapel | 1.92 / 0.28 | 1465 / 779 | Field kit · 6.4 / 226.9 |
| North Quay Sorting Office | 1.84 / 0.26 | 1435 / 777 | Field kit · 6.1 / 220.0 |
| Cinder Beck Pumping Station | 1.86 / 0.28 | 1368 / 780 | Submit and archive · 15.5 / 22.8 |
| Greywick Picture House | 1.83 / 0.45 | 1382 / 777 | Submit and archive · 16.9 / 24.7 |
| Greywick Picture House · nativní | 1.86 / 0.47 | 1324 / 758 | Submit and archive · 16.5 / 21.7 |

V hlavním měření má okno 1920 × 1080 a logické plátno 1600 × 900. Kontrola s nativním plátnem a velkým písmem vypíná přepočet plátna. Krátké úseky chůze umožňují srovnat místnosti. Počet měření prvního otevření je příliš malý pro závěr o jednotlivých milisekundách.

## Historická nemocnice N222-AAAAB-A

Každá verze nejprve prošla původním exportovaným případem a hned poté po stejné trase zopakovala zahřátý průchod. Oba výpisy zachovávají zvlášť grafiku, vstup do hry a otevření deníku.

Historický 0.14 po dokončení dvou průchodů a uzavření datového souboru vrátil na Windows kód 0xC0000374. Trasa a časování jsou z úplného zapsaného výsledku. Konečný export společně s výsledkem ukládá i skutečný návratový kód jeho procesu. Pro tuto měřicí cestu nyní používá stejný postup vypnutí jako běžné Quit.

Windows 0.15 ukončil tento běh kódem 3221226356 (0xc0000374).

### 0.14 Field Preview

```text
chůze: snímků 14730 | medián 8.20 ms | p95 10.01 | p99 11.27 | p99.9 12.69 | nad 25 ms: 0 | nad 50 ms: 0 | max 14.4 | průměr FPS 120.9
slowest 1.0% mean: 84.0 FPS (148 frames)
slowest 0.1% mean: 75.8 FPS (15 frames)
  1. průchod (první po spuštění): snímků 7384 | medián 8.19 | p95 9.99 | p99 11.37 | max 14.4 ms
  2. průchod (zahřátý): snímků 7346 | medián 8.21 | p95 10.04 | p99 11.22 | max 14.0 ms
  deník – podezřelí (8 jmen)           31.5 ms /   31.5 ms
  otevření nalezeného dokumentu        27.5 ms /   27.5 ms
  laboratoř – porovnání se všemi kartami   34.1 ms /   34.1 ms
 126.2 s    31.5 ms  rozhraní – deník – podezřelí (8 jmen) (gpu 6.0 ms, objekty 1843)
 126.3 s    27.5 ms  rozhraní – otevření nalezeného dokumentu (gpu 6.2 ms, objekty 1885)
 126.4 s    34.1 ms  rozhraní – laboratoř – porovnání se všemi kartami (gpu 6.2 ms, objekty 3457)
```

### 0.15 Fieldwork

```text
chůze: snímků 15031 | medián 8.03 ms | p95 9.79 | p99 11.05 | p99.9 12.49 | nad 25 ms: 0 | nad 50 ms: 0 | max 14.2 | průměr FPS 123.4
slowest 1.0% mean: 85.7 FPS (151 frames)
slowest 0.1% mean: 77.6 FPS (16 frames)
  1. průchod (první po spuštění): snímků 7530 | medián 8.02 | p95 9.78 | p99 11.10 | max 13.7 ms
  2. průchod (zahřátý): snímků 7501 | medián 8.04 | p95 9.82 | p99 11.00 | max 14.2 ms
  deník – podezřelí (8 jmen)           20.4 ms /   20.4 ms
  otevření nalezeného dokumentu        18.6 ms /   18.6 ms
  laboratoř – porovnání se všemi kartami   25.5 ms /   25.5 ms
 126.4 s    25.5 ms  rozhraní – laboratoř – porovnání se všemi kartami (gpu 6.2 ms, objekty 3457)
```

## Reprodukce

Spusť každý EXE s vlastním prázdným profilem při výše uvedeném nastavení. Pro služebnu použij následující příkaz. Pro kino nahraď číslo místa hodnotou 4. Na novém sestavení přepínač --reference-sf1 zachová stejný starší kód.

```text
Shelved-Files.exe --resolution 1920x1080 -- --profil=measure --district-benchmark --site=-1 --reference-sf1 --json=C:/benchmark/office.json
Shelved-Files.exe --resolution 1920x1080 -- --profil=measure --case-code=N222-AAAAB-A --walk --passes=2
```

## Jednotlivé akce rozhraní v aktuálním exportu

Jeden nový proces na adresu. Tři záběry ukazují první otevření a dvě další otevření téhož pohledu. Návrat do služebny a zápis archivu běží v každém procesu jednou. Čas sestavení zachycuje samotnou akci a čas do vykreslení sahá až k frame_post_draw.

| Adresa | Akce | První sestavení / do vykreslení (ms) | Další otevření do vykreslení (ms) | Celý první snímek (ms) |
|---|---|---:|---|---:|
| County Records Office | Planning Board | 23.9 / 33.0 | 25.5 / 22.9 | 33.3 |
| County Records Office | Equipment Counter | 16.2 / 269.9 | 11.0 / 8.9 | 48.8 |
| County Records Office | Case Archive | 4.6 / 7.8 | 6.7 / 7.1 | 10.1 |
| County Records Office | Field Manual | 8.0 / 13.4 | 11.5 / 9.8 | 14.6 |
| St. Anne’s Hospital | Evidence & Suspects | 8.8 / 15.2 | 8.7 / 11.2 | 15.4 |
| St. Anne’s Hospital | Collected | 5.8 / 9.5 | 8.1 / 8.7 | 9.6 |
| St. Anne’s Hospital | Field kit | 6.7 / 232.5 | 7.5 / 7.3 | 45.6 |
| St. Anne’s Hospital | Submit and archive | 17.0 / 25.3 | — | 25.3 |
| St. Anne’s Hospital | Return to office | 13.5 / 19.9 | — | 20.1 |
| St. Anne’s Hospital | Open updated archive | 3.1 / 6.0 | — | 6.1 |
| Blackthorn Chapel | Evidence & Suspects | 7.7 / 13.4 | 8.5 / 7.7 | 13.4 |
| Blackthorn Chapel | Collected | 5.5 / 9.3 | 7.9 / 7.7 | 9.6 |
| Blackthorn Chapel | Field kit | 6.4 / 226.9 | 6.9 / 6.5 | 46.6 |
| Blackthorn Chapel | Submit and archive | 15.7 / 23.9 | — | 24.0 |
| Blackthorn Chapel | Return to office | 16.2 / 22.4 | — | 22.5 |
| Blackthorn Chapel | Open updated archive | 3.2 / 5.7 | — | 5.8 |
| North Quay Sorting Office | Evidence & Suspects | 7.6 / 13.5 | 10.3 / 9.6 | 13.7 |
| North Quay Sorting Office | Collected | 6.0 / 10.2 | 10.2 / 9.6 | 10.6 |
| North Quay Sorting Office | Field kit | 6.1 / 220.0 | 8.3 / 7.9 | 46.9 |
| North Quay Sorting Office | Submit and archive | 17.8 / 26.8 | — | 26.9 |
| North Quay Sorting Office | Return to office | 16.5 / 23.7 | — | 23.8 |
| North Quay Sorting Office | Open updated archive | 3.4 / 6.5 | — | 6.8 |
| Cinder Beck Pumping Station | Evidence & Suspects | 8.0 / 13.5 | 7.8 / 8.3 | 13.5 |
| Cinder Beck Pumping Station | Collected | 5.5 / 9.6 | 7.8 / 7.4 | 10.0 |
| Cinder Beck Pumping Station | Field kit | 5.2 / 8.2 | 6.7 / 7.2 | 8.4 |
| Cinder Beck Pumping Station | Submit and archive | 15.5 / 22.8 | — | 22.9 |
| Cinder Beck Pumping Station | Return to office | 16.1 / 22.5 | — | 22.6 |
| Cinder Beck Pumping Station | Open updated archive | 3.4 / 6.1 | — | 6.2 |
| Greywick Picture House | Evidence & Suspects | 7.6 / 13.8 | 8.7 / 9.0 | 14.1 |
| Greywick Picture House | Collected | 5.4 / 9.6 | 7.2 / 7.6 | 9.7 |
| Greywick Picture House | Field kit | 5.1 / 8.7 | 7.5 / 6.9 | 9.1 |
| Greywick Picture House | Submit and archive | 16.9 / 24.7 | — | 24.8 |
| Greywick Picture House | Return to office | 13.6 / 20.6 | — | 20.7 |
| Greywick Picture House | Open updated archive | 3.3 / 5.6 | — | 5.9 |
| Greywick Picture House · nativní | Evidence & Suspects | 7.8 / 11.8 | 9.0 / 8.7 | 11.8 |
| Greywick Picture House · nativní | Collected | 5.8 / 9.5 | 8.2 / 8.6 | 9.9 |
| Greywick Picture House · nativní | Field kit | 4.6 / 8.2 | 7.7 / 7.5 | 8.6 |
| Greywick Picture House · nativní | Submit and archive | 16.5 / 21.7 | — | 21.7 |
| Greywick Picture House · nativní | Return to office | 14.3 / 21.1 | — | 21.3 |
| Greywick Picture House · nativní | Open updated archive | 3.3 / 5.6 | — | 5.7 |

## Ukončení načtené staré nemocnice

V samostatné kontrole načetl grafický Godot 4.7.2 na Windows s Vulkanem stejný distribuční PCK a kód N222-AAAAB-A. Po převzetí spisu a vstupu do hratelné nemocnice zavolal test produkční GameState.quit_game(). Proces skončil kódem 0. U samostatného dvouprůchodového výkonového režimu se po uložení výsledků na obou EXE projevil 0xC0000374. Příčina ani oprava tohoto diagnostického ukončení nejsou potvrzené.

## Oprava N222 ve Windows 0.15.1

Při přímém otevření historického případu vytvořila služebna sedm uzlů před rozhodnutím o přechodu do nemocnice. Obě kamery, světlo, tělo hráče, dva textové štítky a vrstva HUD zůstaly bez rodiče. Windows při ukončení grafického EXE zjistil poškození haldy (0xC0000374). Regresní test vytvoření a uvolnění samotné služebny zachytil sedm osiřelých uzlů v 0.15 a nulu po opravě. Služebna teď vytváří tyto uzly až při skutečném vstupu.

Dvě spuštění distribuovaného EXE z rozbaleného Windows ZIPu použila čerstvé profily. N222-AAAAB-A běžel na RTX 4060 Laptop s Vulkanem, interně 1920 × 1080, v reálném čase. V obou spuštěních se uložil úplný protokol.

| Spuštění | Snímky prvního průchodu | Snímky zahřátého průchodu | Návratový kód Windows |
| --- | ---: | ---: | ---: |
| 1 | 8220 | 7602 | 0 |
| 2 | 7408 | 7386 | 0 |
