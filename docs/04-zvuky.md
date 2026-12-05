# 4. Zvuky

[← Předchozí](03-grafika.md) · [README](../README.md) · [Další →](05-hudba.md)

## Pravidla pro zvuky

- Zvuky jsou **prostorové** (AudioStreamPlayer3D), aby hráč poznal směr, odkud přicházejí.
- Pokud je mezi hráčem a zdrojem zeď, zvuk se ztiší a ztlumí se výšky (jednoduchá **okluze** – `scripts/events/occluded_audio.gd`). Kroky nebo zvonek z jiné místnosti tak opravdu zní „zpoza zdi“.
- Sběrnice (Audio bus): `Master` (kompresor), `SFX` (dozvuk místnosti), `Ambient`, `Music`.
- Výrazným motivem je **nemocniční zvonek**: dávno odpojená linka, která zazvoní, když hráč najde rozhodné porovnání.
- Hlášení, záznamy a výslechy mají vždy čitelný přepis, s titulky se zobrazí i zdroj zvuku.
- Celkovou hlasitost lze upravit v nastavení.

## Tvorba

Všechny zvuky jsou **syntetizované** skriptem `assets-raw/sounds/generate_sounds.py` (Python, numpy, scipy, ffmpeg). Nepoužívají se žádné cizí nahrávky, takže nejsou potřeba licence.

| Zvuk | Jak vzniká |
|---|---|
| kroky (4 varianty) | filtrovaný šum + nízký „dopad“ + odraz špičky boty |
| vrzání dveří | sled impulzů s proměnnou frekvencí (stick-slip) přes rezonanční filtry |
| zabouchnutí dveří | nízký úder + praskot + chrastění + dlouhý dozvuk |
| zamčené dveře, odemčení | kovová cvaknutí s krátkým doznívání |
| posuvné dveře | motor (pila s rostoucí frekvencí) + hukot + doraz |
| zvonek | dvoutónové „ding-dong“ (784 Hz a 622 Hz) s mírným kolísáním jako u slabé baterie |
| kovová rána | neharmonické alikvóty + úder šumu + dozvuk |
| kapání vody | sinus s rostoucí výškou + šplouchnutí |
| baterka, sebrání předmětu, papír | krátká cvaknutí, cinkot klíčů, šustění |
| rozvaděč, pojistka, jistič | skřípění plechu, cvaknutí, těžké „klap“ + zapraskání + náběh brumu 50 Hz |
| zářivky | cinknutí startéru, bzučení 100 Hz, prasknutí |
| stinger, dech, klepání, kroky duchů | efekty pro hororové události |
| smyčky | vítr za okny, hluboký drone, brum rozvaděče, bzučení zářivky |

### Další zvuky

| Zvuk | Jak vzniká |
|---|---|
| kroky po dlažbě (4 varianty) | ostré klapnutí podpatku + krátký kovový dozvuk; hra pozná povrch podlahy (dlažba, linoleum, beton, dřevo) |
| šepot | neznělý šum přes měnící se formanty samohlásek (slabiky) |
| tlukot srdce, zrychlený dech | smyčky, jejich hlasitost řídí „úroveň strachu“ |
| terminál | pípnutí kláves, potvrzení a chyba při porovnání vzorků |
| telefon | starý zvonkový telefon služební linky (kladívko + dva zvonky) |
| bouřka (v0.6) | tři hromy – blízký s ostrým práskem a dva vzdálené dunivé s ozvěnami; přichází se zpožděním po blesku |
| déšť (v0.6) | smyčka deště bubnujícího do oken (šum + jednotlivé kapky + voda v okapu), u každého okna prostorově |
| jiskření (v0.6) | praskavé elektrické výboje z utržených a rozbitých zářivek |
| další | zhasnutí baterky, poryv větru, zvuk menu |

### Zvuky vyšetřování

| Situace | Zvuk |
| --- | --- |
| odběr vzorku | šelest obálky a cvaknutí uzávěru (`sample_seal.wav`) |
| záznam / diktafon | rozběh pásku, šum a mechanismus (`tape_start.wav`), text v deníku |
| obrácení listu, deník | šustění papíru (`paper`, `sheet_rustle`) |
| služební linka | zvonění telefonu (`phone_ring`) |
| laboratorní terminál | pípnutí, shoda, neshoda (`keypad_beep`, `keypad_ok`, `keypad_err`) |
| strašidelné situace | zvonek z místa činu (`nurse_bell`), bouchnutí dveří a šepot (`door_slam`, `whisper`) |

Zvuky vyšetřování vytváří `assets-raw/sounds/investigation_sounds.py`. Generátor obsahuje i zvuky z dřívějšího pevného příběhu (generátor, řetěz, márnice, křik), které se v případech nepoužívají.

Hrubé (nekomprimované) verze smyček se ukládají do `assets-raw/sounds/wav/` (není v Gitu – lze znovu vygenerovat), finální assety do `src/assets/sounds/` (krátké efekty WAV, smyčky OGG Vorbis).
