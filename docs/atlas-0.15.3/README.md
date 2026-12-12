# Odložené spisy · 0.15.3-dev

[**Windows ZIP**](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/f464bd2fd01b4ad6c84a96dfdff81843b0426497/Odlozene-spisy-0.15.3-dev-Windows.zip) · [Souvislé video](prace-v-nemocnici.mp4) · [Výkon](vykon.md) · [Kontrolní součty](package.json) · [Vývojový deník](../../wiki/vyvoj/stav-0-15-3.md)

Pro místní prohlížení otevři [index.html](index.html) se složkami obrázků a videem ve stejném adresáři. Šipky mění předmět, posuvník odkrývá obě verze. GitHub zobrazuje níže statické srovnání.

## Tři zkoušky baterky

| A · Výchozí | B · Sevřenější ukazovák | C · Nižší poloha |
|---|---|---|
| ![A](images/carry0.jpg) | ![B](images/carry1.jpg) | ![C](images/carry2.jpg) |

Každá varianta má vlastní kontakt dlaně a článků prstů. A ponechává prostor pro ukazovák a vede předloktí dolů doprava. Porovnej [chůzi](images/walk42.jpg), [sklopení](images/lower.jpg) a dva poměry stran [4:3](images/wall-1024x768.jpg) a [20:9](images/wall-1600x720.jpg). Největší rozdíl mezi vypočteným středem čočky a počátkem světla v [záznamu](data/review.txt) je pod 0,001 mm. Poloha palce vůči středu vypínače se měří zvlášť. Na výchozím snímku je vzdálenost sledovaného bodu 6,5 mm.

## Stejné místo v nemocnici

Snímky z Windows exportů při 1280 × 720, stejný start v recepci a stejné nastavení kamery. Nástroje pro porovnání vybírá testovací ovladač. Kolísání světla a fáze animace se mohou lišit. [Starý ovladač](../../tools/latency/grip_152.gd) · [Nový ovladač](../../tools/latency/grip_153.gd)

| Předmět | 0.15.2-dev | 0.15.3-dev |
|---|---|---|
| Baterka | [![Před](images/before-torch.jpg)](images/before-torch.jpg) | [![Po](images/after-torch.jpg)](images/after-torch.jpg) |
| Odběrový tampon | [![Před](images/before-sample.jpg)](images/before-sample.jpg) | [![Po](images/after-sample.jpg)](images/after-sample.jpg) |
| Štětec na otisky | [![Před](images/before-print.jpg)](images/before-print.jpg) | [![Po](images/after-print.jpg)](images/after-print.jpg) |
| Fotoaparát | [![Před](images/before-camera.jpg)](images/before-camera.jpg) | [![Po](images/after-camera.jpg)](images/after-camera.jpg) |
| Pinzeta | [![Před](images/before-tweezers.jpg)](images/before-tweezers.jpg) | [![Po](images/after-tweezers.jpg)](images/after-tweezers.jpg) |
| Snímací páska | [![Před](images/before-lift_tape.jpg)](images/before-lift_tape.jpg) | [![Po](images/after-lift_tape.jpg)](images/after-lift_tape.jpg) |
| Klíč | [![Před](images/before-key.jpg)](images/before-key.jpg) | [![Po](images/after-key.jpg)](images/after-key.jpg) |
| Sluchátko | [![Před](images/before-handset.jpg)](images/before-handset.jpg) | [![Po](images/after-handset.jpg)](images/after-handset.jpg) |
| Fotografie | [![Před](images/before-photo.jpg)](images/before-photo.jpg) | [![Po](images/after-photo.jpg)](images/after-photo.jpg) |
| Desky se spisem | [![Před](images/before-folio.jpg)](images/before-folio.jpg) | [![Po](images/after-folio.jpg)](images/after-folio.jpg) |
| Kazeta | [![Před](images/before-cassette.jpg)](images/before-cassette.jpg) | [![Po](images/after-cassette.jpg)](images/after-cassette.jpg) |
| Polní terminál J | [![Před](images/before-terminal.jpg)](images/before-terminal.jpg) | [![Po](images/after-terminal.jpg)](images/after-terminal.jpg) |

## Záběr z vyšetřovny

[38,13 s se zvukem](prace-v-nemocnici.mp4) · [Průběh záznamu](data/film.txt) · [Technické údaje a hash](data/film.json) · [Ovladač záznamu](../../tools/latency/film_153.gd)

Jediný záběr z rozbaleného Windows ZIPu při 1600 × 900 a pevných 30 FPS. Úvodní a závěrečné čekání je oříznuté. V případu N111-AAFRA-A ovladač před záběrem umístil hráče do vyšetřovny, dodal klíč a zamkl její jinak odemčené dveře. Od té chvíle používá skutečnou chůzi s kolizemi, sběr ve hře a původní dokument. V tomto záběru nejsou vložené cvičné stopy. Celé řešení jiného případu je doložené zvlášť.

| Čas | Co zkontrolovat |
|---|---|
| 00:00–00:06 | Baterka, pohled dolů, vytažení fotoaparátu a uložení snímku |
| 00:06–00:12 | Sklon ke krvi, odběr, zapsání do deníku a návrat |
| 00:12–00:18 | Natočení k originálu lékařské zprávy a její čtení |
| 00:18–00:26 | Přístup ke dveřím, otočení klíče a průchod |
| 00:26–00:38 | Sprint téměř pět metrů, návrat ke stěně, sklopení a otočení |

## Odběr pod kontrolou

| Nástroj | Případ | Snímky dotyku | Kontrola |
|---|---|---:|---|
| [Tampon](images/contact-sample.jpg) | N111-AAFRA-A | 49 | [Krev na podlaze](data/motion-sample.txt) |
| [Štětec](images/contact-print.jpg) | N113-AAFRD-A | 63 | [Otisk](data/motion-print.txt) |
| [Pinzeta](images/contact-tweezers.jpg) | N413-AED43-A | 43 | [Šňůra](data/motion-tweezers.txt) |
| [Páska](images/contact-lift_tape.jpg) | N413-AED43-A | 43 | [Vlákna](data/motion-lift_tape.txt) |

Každá série má 169 snímků včetně přípravy a návratu. [Kontrola](../../tools/latency/contact_153.gd) porovnává pracovní bod nástroje s animovaným bodem stopy ve 3D při plném dosahu. [Největší rozdíl](data/contacts.json) byl přibližně 0,00002 mm. U krve se pohled snížil zhruba o 1,06 m. Jde o shodu dvou bodů modelu, nelze z ní vyvozovat přesnost celé plochy štětin nebo kůže. Všechny čtyři odběry přidaly po jednom důkazu a vrátily pohled. [Přerušení otočením, překážka, příliš velká vzdálenost a závěrečná zkouška s omezeným pohybem](data/abort.txt) proběhly zvlášť.

[Klíč v zámku](images/unlock.jpg) · [Zvednutí telefonu](images/answer.jpg) · [Log obou interakcí](data/receiver.txt) · [Výbava na Tab](images/kit.jpg)

## Případy a kompatibilita

[Řešení podle hráčských informací v pracovním exportu, obsahuje spoilery](samostatny-pripad/README.md)

Finální distribuční revize `f464bd2fd01b4ad6c84a96dfdff81843b0426497` byla stažena z GitHubu, rozbalena a zkontrolována po jednotlivých souborech. SHA-256 ZIPu `4a59957ead27f333ed8feb465ab90e0f37a4275528792bfa85ad092bff097ba6`. Ovladače běžely pouze v testovacích kopiích s vlastními daty.

- [Technické průchody](data/matrix.json) používají [automatizované hledání cesty a řešič](../../tools/latency/matrix_153.gd). Na konci kontrolují i znovuotevření správného záznamu v archivu. Na první pokus se navigátor zastavil u recepce. Po zjemnění jeho sítě z 22 na 20 cm prošel i N143-AAG6P-A. Herní kolize se neměnily.
- [Pokračování v případu](data/continue.txt), [trénink](data/practice.txt), [protokol](data/report.txt), [vlastní klávesy](data/oldslots.txt), [zaměření](data/target.txt), [4 392 poloh paže](data/wrist.txt) a [2 475 kontrol zadní hrany rukávu](data/sleeve.txt) patří ke staženému sestavení.
- V Godotu nad stejnými zdroji prošlo [262 historických kódů](data/nc_v1_codes_test.txt), [160 případů registru](data/nc_v3_registry_test.txt), [obnova archivu](data/legacy_archive_restart.txt), [historické výsledky](data/legacy_outcomes.txt), [kariéra](data/nc_career_test.txt), [118 kontrol deníku](data/casebook.txt) a [dveře a okna](data/fitted.txt). Test obnovy kariéry záměrně poškodí testovací JSON a ověří načtení zálohy. Z toho pocházejí tři hlášení parseru.

| Kód | Skóre | Ušlá vzdálenost v metrech |
|---|---:|---:|
| N113-AAG6L-A | 2/2 | 558.9 |
| N123-AAG6M-A | 2/2 | 379.1 |
| N133-AAG6N-A | 3/3 | 513.7 |
| N143-AAG6P-A | 3/3 | 509.7 |
| N213-AAG6Q-A | 2/2 | 350.9 |
| N223-AAG6R-A | 3/3 | 316.2 |
| N223-AD5JS-A | 2/2 | 353.7 |
| N233-AAG6S-A | 3/3 | 321.1 |
| N243-AAG6T-A | 4/4 | 315.1 |
| N313-AAG6U-A | 2/2 | 421.1 |
| N323-AAG6V-A | 2/2 | 332.5 |
| N333-AAG6W-A | 4/4 | 388.6 |
| N343-AAG6X-A | 3/3 | 402.0 |
| N413-AAG6Y-A | 3/3 | 307.6 |
| N423-AAG6Z-A | 2/2 | 346.4 |
| N433-AAG62-A | 4/4 | 470.9 |
| N443-AAG63-A | 3/3 | 396.2 |

## Doplňkové zkoušky polohy

Ve dvou izolovaných kopiích téhož případu jsme pro kontrolu výšky přemístili pouze testovanou stopu. Na nízké ploše ve výšce 44 cm zvolil hráčův model [přikrčení](data/rendered-crouch.txt), na svislé ploše ve výšce 116 cm [práci u stěny](data/rendered-wall.txt). Obě zkoušky měřily po vykreslení a přidaly po jednom důkazu. [Zkouška průhledu sklem](data/glass-case.txt) proběhla odděleně.

Spouštěj ovladač s parametry `--windowed --fixed-fps 60` a uživatelskými přepínači `--task=sample --motion --fixture=wall` nebo `--fixture=crouch`. První pokus bez vykreslení vykázal 44 a 45 chybných snímků. V tomto režimu chybí synchronizace s dokončením animace před snímkem. Ovladač jej pro měření kontaktu výslovně odmítne. Pro čtyři běžné odběry výše nebyla poloha důkazů upravena.
