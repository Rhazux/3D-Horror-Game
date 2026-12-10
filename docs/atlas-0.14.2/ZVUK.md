# Prostorový zvuk a fyzické události

[Atlas](README.md) · [Záznam měření](data/zvuk.csv) · [Zkouška překážek](data/kontroly/acousticI.txt) · [Čtyři adresy](data/kontroly/dreadI.txt)

Revize 80dc0b6. Technická kontrola ověřila originální stereofonní stopu v každém MP4. Přehrávač FFmpeg dekódoval všechna videa i zvuk až do konce. Všechna videa mají 1600 × 900, 30 snímků/s a AAC se dvěma kanály při 48 kHz. Měření se týká hotových souborů. Nikdo zatím neposoudil srozumitelnost, přirozenost ani polohu zvuku sluchem.

| Trasa | Délka | Průměrná hladina | Špička |
|---|---:|---:|---:|
| [St. Anne’s Hospital](video/nemocnice.mp4) | 00:00:51.43 | -27.4 dBFS | -9.7 dBFS |
| [Greywick Picture House](video/kino.mp4) | 00:01:15.17 | -27.5 dBFS | -11.5 dBFS |
| [North Quay Sorting Office](video/tridirna.mp4) | 00:01:50.70 | -26.5 dBFS | -9.9 dBFS |
| [Blackthorn Chapel](video/kaple.mp4) | 00:01:27.17 | -26.8 dBFS | -9.9 dBFS |

## Za dveřmi

V exportu byl zdroj 6 m od kamery. Překážka ve vzdálenosti tří metrů postupně zakryla část paprsků, všechny paprsky za zavřeným křídlem a nakonec celou cestu pevnou stěnou. Toto jsou parametry přehrávače před prostorovým mixem. Základní útlum podle vzdálenosti se přičítá samostatně.

| Překážka | Změna od volného zvuku | Mezní frekvence |
|---|---:|---:|
| Žádná | 0 dB | 12 000 Hz |
| Hrana dveří | −2,6 dB | 6 119 Hz |
| Zavřené dveře | −7,8 dB | 1 591 Hz |
| Pevná stěna | −10 dB | 900 Hz |

Zvuková událost vybírá z promíchané sady ukázek a vyhne se opakování na hraně dvou sad. Kroky se posouvají za dveřmi. Hmotný pád spouští zvuk při skutečném nárazu. Dveře smějí zaklapnout jen otevřené, odemčené a ve vzdálenosti 4,1 až 8 metrů. Test po doběhnutí pohybu kontroluje nulový úhel a vznik zvuku. Klidný pohyb tuto událost vynechává. Atmosférický test ověřil na každé adrese 11 typů událostí, pád s kontaktem, bouřku, pauzu a dostupnost funkčního svítidla. Jednotlivá videa nemusejí obsahovat každý typ události.

## List k poslechu

| Video | Od mm:ss,sss | Do mm:ss,sss | Co se ztrácí nebo působí nepřirozeně | Sluchátka / repro |
|---|---|---|---|---|
| Nemocnice | | | | |
| Kino | | | | |
| Třídírna | | | | |
| Kaple | | | | |
