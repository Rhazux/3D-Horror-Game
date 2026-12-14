---
title: Zvuky a hudba
date: 2026-12-10
tags: [zvuk, hudba, synteza]
aliases: [Audio]
---

# Zvuky a hudba

## 0.18-dev Ledger 04 · 14. 12. 2026

[Skutečný průchod u pokoje 104](../../docs/atlas-0.18/room104.flac) · [Zvukové podklady](../../tools/SOUND-SOURCES.md) · [Záznam a poslech](../../docs/atlas-0.18/zvuk.md)

DreadAtmosphere nyní přechází mezi nastaveními dozvuku podle prostoru. Kontroluj také vyprázdnění přehrávačů po přechodu na služebnu. Klidná mezera nebo titulky samy nedokládají slyšitelnost.

### Starší záznamy

<!-- history -->

## 0.14.3.2-dev · zvuky prostředí ve Windows

[Před a po v prohlížeči](../../docs/atlas-0.14.3/zvuk/POSLECH.html) · [První pád v nemocnici](../../docs/atlas-0.14.3/zvuk/nemocnice-po.wav) · [Tabulka](../../docs/atlas-0.14.3/zvuk/mereni.csv) · [Licence a příprava](../../tools/SOUND-SOURCES.md)

56 zvukových souborů z patnácti zdrojů s licencí CC0 doplňuje původní syntézu v `assets-raw/sounds/` a `assets-raw/music/`. Hra obsahuje zpracovaný zvuk v `src/assets/sounds/`. Hlas je nesrozumitelný šepot. Titulek už netvrdí, že vyslovil jméno oběti. Obsah důkazních pásek a jejich časování zůstaly zachované.

### Proč hráč četl titulek a neslyšel pád

V N113-AAA8T-A byl krátký úder za zdí 13,81 m od kamery. Původní dosah s jednotkovou vzdáleností 4 m, ztráta 10 dB za zdí a filtr na 900 Hz překryly podstatnou část zvuku. Titulek pak zůstával šest sekund. Na začátku jiných map systém někdy volil střed místnosti až 35,7 m daleko.

Nově se pro pád volí sousední prostor, případně bod za skutečnými dveřmi. V nové sadě se střídá materiál a rozestup odrazů. Přes plnou překážku má jednorázový zvuk útlum 4 dB a mezní frekvenci 2,4 kHz. Původní chování ostatních zdrojů zůstává. Trvalý podkres klesl o 6,5 dB a vítr a déšť o 3,5 dB. Nastavení Master a SFX zůstává hráči. U fyzického předmětu se titulek přidá až k prvnímu platnému nárazu. Kroky ho dostanou při prvním došlapu. Titulek ruchu zůstává 2,8 s.

### Podlahy a dveře

Pohyb hráče používá povrch pod nohama. Pohyb za dveřmi ho vzorkuje u daného došlapu. Běhoun ve středové uličce kina tlumí krok bez další kolizní hrany. Podesty jsou dřevěné, veřejné zázemí kina má koberec a třídírna beton. Nahrávky lehké obuvi na betonu zastupují i dlažbu a linoleum, u linolea s nižší hlasitostí a výškou. Jednotlivé kroky na dřevě a koberci pocházejí z chůze po těchto površích. Vrzání otevíraných dveří vychází z pohyblivého pantu a končí se zastavením křídla.

### Bouřka a světlo

[Záznam z recepce](../../docs/atlas-0.14.3/zvuk/bourka.wav) · [Ovladač testu](../../tools/latency/weather_143.gd). Při výjezdu získá zvuk stejné polohy skel jako systém deště a blesků. Sousední tabulky skla do 1,5 m sdílejí jeden zdroj. Hra má nejvýše čtyři dvojice pro vítr a déšť. Po odchodu zvuk zvolna utichne, teprve potom se může přesunout. Smyčky střídají fázi podle polohy v seznamu a odehraného času. Vítr má 43 s a déšť 44 s. Jedna závada zářivky používá jeden nahraný startér, nezávislé prasknutí stejného světla se na tři sekundy potlačí.

Hrom dostane polohu vybraného okna v okamžiku blesku. Čas do zaznění se při otevření spisu zastaví. Už se zároveň nepouští druhá kopie do středu sluchátek. Zkouška s intenzitou 1 a pozastavením na 1,9 s ukázala po odečtení pauzy 1 397 ms v nemocnici, 1 071 ms v kině, 1 328 ms v třídírně a 798 ms v kapli. Vždy jeden zdroj ve správné poloze. Zkouška přímo u skla přesunula testovací kameru, neslouží jako vyšetřování.

### Metoda

V technickém exportu spuštěném s externím ovladačem [sound_mix_143.gd](../../tools/latency/sound_mix_143.gd) se po převzetí spisu zachytí dvě sběrnice přímo v enginu. Poslech poskytuje Master. Dread měří prostorové události s dozvukem a může obsahovat i svítidla. Měření používá prvních 550 ms od času 1,25 s v souboru. Ve srovnání se při Master 0,8 a SFX 1,0 změnila špička Dread v nemocnici z −42,1 na −12,9 dBFS. Na výstupu Master ve stejném úseku z −13,8 na −11,1 dBFS. Jde o změnu poměru efektu k pozadí. Důkaz o slyšitelnosti na konkrétní zvukové kartě poskytne až lidský poslech.

Soubory jsou původní stereo PCM 44,1 kHz z Windows exportu s virtuálním ovladačem Dummy. Čas v logu je čas hry, počet zaznamenaných vzorků závisí na běhu zvukového vlákna. U delší série proto z logu neodvozujeme časové značky v souboru. Součástí hry není nahrávání zvuku uživatele. [Zkouška došlapů](../../tools/latency/walk_sound_143.gd) sleduje výběr vzorků při běžném vstupu na izolovaném profilu.

## Prostorový zvuk

`AudioStreamPlayer3D` s útlumem a okluzí (`scripts/events/occluded_audio.gd`): zvuk za zdí je tlumený, takže zvonek z jiné místnosti opravdu zní „zpoza zdi“. Ambience (`ambience.gd`): déšť u oken, bzučení zářivek, vzdálené rány.

## Zvuky vyšetřování

| Situace | Zvuk |
|---|---|
| odběr vzorku | `sample_seal` |
| záznam | `tape_start` |
| list, deník | `paper`, `sheet_rustle` |
| služební linka | `phone_ring` |
| terminál | `keypad_beep`, `keypad_ok`, `keypad_err` |
| okolní zvuky | `foley_tray`, `foley_slam`, `foley_voice1` až `foley_voice4` |

## Hudba

`menu_theme.ogg` v hlavním menu. `end_theme` a `chase_theme` zůstaly z pevného příběhu a v případech se nepoužívají.

Related: [Napětí a strašidelné situace](../systemy/napeti.md)
