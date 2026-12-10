# Dlouhé průchody · Windows x64

[Atlas](README.md) · [Dvanáct běhů](data/vykon.csv) · [Interakce](data/akce.csv) · [Snímky, vstupy a logy](data/benchmark/)

Ryzen 9 7845HX, GeForce RTX 4060 Laptop, Vulkan Forward+, nativní 1920 × 1080, High, automatické škálování a VSync vypnuté, bez omezení FPS. Vždy jedna grafická instance. Výpočet navigační mřížky proběhl při přípravě vstupů mimo měřenou trasu. V měřených snímcích se přehrávají jen zaznamenané úhly, chůze a tlačítka. Všechny běhy prošly dvěma záznamy a přenosným terminálem, včetně otevření dveří, práce se světlem, záblesků a požadavku na fyzickou událost. Videa byla pořízena samostatně.

| Mapa a verze | s | m | FPS | 1 % low | 0,1 % low | P95 ms | P99 ms | max ms | načtení s |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| St. Anne’s Hospital · 0.14.1 | 45.8 | 48.1 | 107.5 | 72.0 | 61.3 | 11.81 | 13.05 | 18.88 | 6.89 |
| St. Anne’s Hospital · 0.14.2 | 45.8 | 48.1 | 110.4 | 71.5 | 53.2 | 11.43 | 12.53 | 30.33 | 6.97 |
| Greywick Picture House · 0.14.1 | 69.8 | 98.8 | 123.8 | 84.8 | 59.0 | 9.39 | 10.57 | 28.31 | 6.73 |
| Greywick Picture House · 0.14.2 | 69.5 | 98.3 | 109.7 | 76.2 | 59.4 | 10.66 | 12.18 | 26.85 | 8.25 |
| North Quay Sorting Office · 0.14.1 | 107.5 | 158.7 | 127.2 | 86.0 | 70.1 | 9.48 | 10.75 | 21.87 | 6.98 |
| North Quay Sorting Office · 0.14.2 | 105.2 | 157.5 | 120.1 | 82.4 | 69.2 | 9.89 | 11.32 | 23.31 | 7.77 |
| Blackthorn Chapel · 0.14.1 | 80.1 | 118.1 | 115.5 | 77.8 | 62.7 | 10.41 | 11.99 | 24.99 | 7.34 |
| Blackthorn Chapel · 0.14.2 | 81.6 | 119.0 | 110.4 | 74.7 | 62.4 | 10.93 | 12.55 | 27.97 | 8.27 |

## Co se změnilo

Nemocnice na nové verzi zrychlila v průměru, ale nejpomalejší část snímků zůstává citlivá na první dokument. V průběžném běhu se během chůze objevil rámec 109,6 ms. Ve finálním se neopakoval. Z jediného výskytu nelze určit příčinu. Kino po doplnění vybavení a architektury vykresluje více objektů a jeho průměr i 1 % low klesly. Výjezd do kina je pomalejší. Oproti původním krátkým měřením se jedná o odlišnou zátěž.

Při stavbě místností se překážky rasterizují jen v jejich ohraničení, průchodnost používá přímé sousedy bez vytváření pole v každé buňce. Slučování statické geometrie znovu používá rozhodnutí o materiálu a počítá obal jednou na síť. Dveřní a pracovní zvuky se objednají na pozadí. Kvalita stínů, modelů, textur ani rozlišení se pro měření nesnižovala. Jde o souhrn všech změn a rozdílů šablony enginu. Z dat nelze izolovat cenu jedné konkrétní úpravy.

## Jak číst data

- **orig** označuje ověřenou 0.14.1, **final** je průběžný kandidát F, **ship** je doručený balíček 80dc0b6. Čísla 0 až 3 označují nemocnici, kino, třídírnu a kapli.
- V nemocnici jsou vstupy totožné. Po změně nábytku se ve třech dalších mapách původní trasa rozcházela s novými překážkami. Znovu jsem zaznamenal stejný úkol na stejném spisu. Souřadnice ani plánovač se do přehrávání nepřenášejí. Délky i doby jsou uvedené výše, rozdíly nelze vykládat jako přesné A/B jednotlivých snímků.
- FPS je počet snímků dělený dobou. Low je 1000 děleno průměrnou dobou nejpomalejšího 1 nebo 0,1 procenta snímků. Percentily jsou časy snímků podle pořadí. Načtení se měří od vytvoření případu po odemčení úvodního listu, spuštění aplikace v něm není.
- Tabulka interakcí udává nejdelší snímek v okně od jednoho fyzikálního kroku před vstupem do 36 kroků po něm při 144 Hz. Nejde o přímou latenci myši ani hardwarové měření zvuku. Běhy ve finálním balíčku jsou po jednom na adresu. Počítač s RTX 5070 Ti a Ryzen 7 9800X3D nebyl dostupný.
- Závěrečné logy byly kontrolovány i na ObjectDB, RID a `Parameter "t" is null`. Příčinu posledního sporadického hlášení se nepodařilo reprodukovat. Absence v této sadě nevylučuje další výskyt.

## Konečný rozsah

Při čtyřech výjezdech z vydaného ZIPu žádný ze zachycených snímků nepřekročil 33,33 ms. V kině klesl průměr proti 0.14.1 o 14,1 FPS a načtení trvalo o 1,52 s déle. Ve třídírně klesl průměr o 7,1 FPS a v kapli o 5,1 FPS. Načtení je u všech tří rozšířených adres pomalejší. Počet volání vykreslovače i čas GPU jsou na těchto adresách vyšší. Další práce má na totožných kamerách oddělit cenu viditelnosti, materiálů a světel. Nejdřív je třeba prokázat, co mění GPU čas, a změny znovu porovnat při kontrolním světle.
