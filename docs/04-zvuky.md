# 4. Zvuky

[← Předchozí](03-grafika.md) · [README](../README.md) · [Další →](05-hudba.md)

## Pravidla pro zvuky

- Zvuky jsou **prostorové** (AudioStreamPlayer3D), aby hráč poznal směr, odkud přicházejí.
- Pokud je mezi hráčem a zdrojem zeď, zvuk se ztiší a ztlumí se výšky (jednoduchá **okluze** – `scripts/events/occluded_audio.gd`). Kroky ze sesterny tak opravdu zní „zpoza zdi“.
- Sběrnice (Audio bus): `Master` (kompresor), `SFX` (dozvuk místnosti), `Ambient`, `Music`.
- Výrazným motivem je **nemocniční zvonek** s vlastním bateriovým napájením.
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

### Nové zvuky ve verzi 2

| Zvuk | Jak vzniká |
|---|---|
| kroky po dlažbě (4 varianty) | ostré klapnutí podpatku + krátký kovový dozvuk; hra pozná povrch podlahy (dlažba, linoleum, beton, dřevo) |
| křik (jumpscare) | pilovitý signál s rychle stoupající výškou přes 4 formantové rezonátory, zkreslení `tanh` |
| úder (jumpscare) | velmi hluboký sinus (42 Hz) + šum + „whoosh“ |
| šepot | neznělý šum přes měnící se formanty samohlásek (slabiky) |
| tlukot srdce, zrychlený dech | smyčky, jejich hlasitost řídí „úroveň strachu“ |
| generátor | zatažení za šňůru, kašlání motoru, start a běh (impulzy válců + brum 50 Hz) |
| řetěz | prasknutí ocele, padající články |
| číselný zámek | pípnutí, potvrzení, chyba |
| márnice | vysouvání boxu (kolečka + skřípění), šustění prostěradla |
| telefon | starý zvonkový telefon (kladívko + dva zvonky) |
| bouřka (v0.6) | tři hromy – blízký s ostrým práskem a dva vzdálené dunivé s ozvěnami; přichází se zpožděním po blesku |
| déšť (v0.6) | smyčka deště bubnujícího do oken (šum + jednotlivé kapky + voda v okapu), u každého okna prostorově |
| jiskření (v0.6) | praskavé elektrické výboje z utržených a rozbitých zářivek |
| další | invalidní vozík, vrzání operační lampy, zhasnutí baterky, poryv větru, zvuk menu |

### Zvuky případu Poslední služba

Při odběru zazní šelest obálky a cvaknutí uzávěru (`sample_seal.wav`). Záznamník v sesterně při prvním prohlédnutí přehraje rozběh pásku, šum a zvuk mechanismu (`tape_start.wav`). Novákův rozhovor je zpřístupněn textovým přepisem v zápisníku. Obě zvukové stopy reprodukuje generátor `assets-raw/sounds/investigation_sounds.py`.

Hrubé (nekomprimované) verze smyček se ukládají do `assets-raw/sounds/wav/` (není v Gitu – lze znovu vygenerovat), finální assety do `src/assets/sounds/` (krátké efekty WAV, smyčky OGG Vorbis).
