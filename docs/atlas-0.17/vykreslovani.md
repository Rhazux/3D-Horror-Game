# Viditelnost a vykreslování · 0.17-dev

Jde o kontrolu funkce zakrytí ve Windows 9047fbe3. Vždy stejný pohled v témže běhu, mění se pouze příznak vykreslení zakrytých objektů. Hodnoty ukazují viditelné objekty a volání v hlavním viewportu, první sloupec bez ořezu podle zakrytí. Ořez zorným polem stále platí. Srovnání neurčuje přírůstek FPS proti minulé verzi, která už tento mechanismus měla.

| Adresa | Stav | Objekty bez → se zakrytím | Volání bez → se zakrytím | Primitiva bez → se zakrytím |
|---|---|---:|---:|---:|
| Nemocnice | [Zavřeno](images/depth-0-shut-on.jpg) | 714 → 105 | 642 → 103 | 736234 → 195486 |
| Nemocnice | [Otevřeno](images/depth-0-open-on.jpg) | 714 → 105 | 642 → 103 | 736234 → 195486 |
| Nemocnice | [Otočka](images/depth-0-turn-on.jpg) | 415 → 75 | 381 → 75 | 437276 → 107744 |
| Nemocnice | [Zpět](images/depth-0-back-on.jpg) | 714 → 105 | 642 → 103 | 736234 → 195486 |
| Kino | [Zavřeno](images/depth-1-shut-on.jpg) | 603 → 202 | 565 → 201 | 478430 → 210594 |
| Kino | [Otevřeno](images/depth-1-open-on.jpg) | 603 → 202 | 565 → 201 | 478430 → 210594 |
| Kino | [Otočka](images/depth-1-turn-on.jpg) | 53 → 51 | 53 → 51 | 77666 → 77324 |
| Kino | [Zpět](images/depth-1-back-on.jpg) | 603 → 202 | 565 → 201 | 478430 → 210594 |
| Třídírna | [Zavřeno](images/depth-2-shut-on.jpg) | 550 → 156 | 502 → 153 | 416862 → 203326 |
| Třídírna | [Otevřeno](images/depth-2-open-on.jpg) | 550 → 156 | 502 → 153 | 416862 → 203326 |
| Třídírna | [Otočka](images/depth-2-turn-on.jpg) | 64 → 55 | 64 → 55 | 62682 → 62380 |
| Třídírna | [Zpět](images/depth-2-back-on.jpg) | 550 → 156 | 502 → 153 | 416862 → 203326 |
| Kaple | [Zavřeno](images/depth-3-shut-on.jpg) | 629 → 160 | 539 → 159 | 510682 → 199800 |
| Kaple | [Otevřeno](images/depth-3-open-on.jpg) | 629 → 161 | 539 → 160 | 510682 → 199802 |
| Kaple | [Otočka](images/depth-3-turn-on.jpg) | 209 → 80 | 200 → 80 | 186494 → 86362 |
| Kaple | [Zpět](images/depth-3-back-on.jpg) | 629 → 160 | 539 → 159 | 510682 → 199800 |

Ve čtyřech pohledech jsem zkontroloval otevřené a zavřené dveře. Průhled funguje i v případech, kdy se počet odeslaných objektů skoro nezměnil. Například u dveří nemocnice se nepoužívá slib, že by se celá sousední místnost vypnula při dovření. Zakrývají hlavně pevné části budovy a velké neprůhledné kusy vybavení. Bezpečné je ponechat viditelné i něco navíc. Vypínání logiky podle otočení pohledu by narušilo zvuk, pohyblivé stíny a trvání stop.

[Ovladač kontroly](https://github.com/Rhazux/3D-Horror-Game/blob/feccc0adb66b70ecdaa1d3baa86e4a29a65f9774/tools/latency/field_017/diagnostic.gd) používá 4 staré kódy pro stálé pohledy. [Log opakování](data/ocH-run.txt) obsahuje hodnoty těsně po otočce i po ustálení. Šedá diagnostická mapa zobrazuje krycí geometrii bez kostry celé scény. Na sestaveních c036b2b a 54440de8 po osmi snímcích s DEBUG_DRAW_OCCLUDERS při vypnutí Godot hlásil 8 neuvolněných textur. [Starý běh](data/spec16-run.txt) a [nový běh s diagnostikou](data/oc17-run.txt) jsou přiložené. Stejná sekvence na 9047fbe3 bez volby depth skončila bez chyby. Podezření směřuje k ladicímu režimu. Příčina uvnitř vykreslovače není potvrzená.

## Co se mění v produkčním pohledu

- Sdílené modely, atlas potisků a materiálové mapy omezují opakovanou práci. Řady sedadel a lavice se dávkují po prostorových skupinách. Stopy, klíče a dveře zůstávají nezávislé. Společný nábytek se začíná načítat již při přechodu, jednotlivá křídla podle použití. Případ se při novém výjezdu sestavuje na pracovním vlákně.
- Na High zůstaly v měřené trase nativní měřítko, stíny, volumetrie, SSR i SDFGI. Ke změnám detailů, filtrování, lokálních stínů, mlhy a renderovaného rozlišení slouží uživatelské volby. Doporučení podle grafiky je výchozí odhad. Nevypovídá o výkonu neotestovaných karet.
- [LightmapGI v Godotu](https://docs.godotengine.org/en/stable/tutorials/3d/global_illumination/using_lightmap_gi.html) vyžaduje přípravu statické geometrie. Stěny jsou tu sestavované za běhu. Část světel mění intenzitu a scéna reaguje na blesk. Kombinace dvou zdrojů nepřímého světla by vyžadovala zvlášť ověřit expozici a pohyblivé stíny. Do High proto nepřibyla další zapečená vrstva. [Přehled rendererů](https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html) uvádí rozdíly v podpoře efektů. Přepnutí na Mobile nebo Compatibility se stejnou kvalitou zde není ověřeno.
- Úspory viditelnosti nelze připsat celé nové verzi. U každého zdroje světla nebyl proveden nový izolovaný časový profil. Změny stínů podle výhledu, které by mohly rozsvítit předměty v průhledu, v této verzi nejsou nasazeny.
