# 5. Hudba

[← Předchozí](04-zvuky.md) · [README](../README.md) · [Další →](06-implementace.md)

## Pravidla pro hudbu

- Během hraní **nehraje melodická hudba** – atmosféru drží hluboký ambientní drone (`drone_loop.ogg`) na sběrnici `Ambient`, vítr za okny a ruchy budovy. Hudba by přehlušila důležité zvuky (kroky, zvonek).
- **Hlavní menu:** temný ambientní podklad v d moll s řídkými tóny „hrací skříňky“ a dlouhým dozvukem (`menu_theme.ogg`, 64 s, smyčka).
- **Závěrečná obrazovka:** klidnější, ale stále znepokojivý akord (`end_theme.ogg`), doplněný vzdáleným zvoněním zvonku.
- **Honička:** pulzující basový „kopák“ (120 BPM), tikání a disonantní smyčce, které se vlní (`chase_theme.ogg`). Začne s objevením ducha a po doběhnutí do recepce zeslábne.
- Hlasitost hudby lze nastavit zvlášť (sběrnice `Music`).

## Tvorba

Hudba je generovaná stejným skriptem jako zvuky (`assets-raw/sounds/generate_sounds.py`, funkce `music_menu` a `music_end`):

1. Akordy d moll – C# – c – d (pila přes dolní propust, pomalý náběh a doznění každého akordu).
2. Tóny hrací skříňky: sinus s alikvótami 3× a 5,2×, náhodné rozestupy 2,5–6 s.
3. Dozvuk konvolucí s uměle vytvořenou impulzní odezvou (4 s).
4. Stereo rozšíření pomocí malého zpoždění pravého kanálu (13 ms).
5. Převod do OGG Vorbis přes ffmpeg.

## Verze

| Verze | Stav |
|---|---|
| `menu_theme` v1 | použitá ve hře (Alpha) |
| `end_theme` v1 | použitá ve hře (Alpha) |
| `chase_theme` v1 | použitá ve hře (Beta) – honička |
| další varianty | porovnání s testery ve fázi 4 |
