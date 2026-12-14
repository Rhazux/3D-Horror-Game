# Zápěstí při odběru • Ledger 04

[Interaktivní graf pohybu ruky i hrotu](pohyby.html) · [Podívat se na pohyb vedle sebe](odbery.mp4) · [Nová kontrola odezvy](odezva04.md) · [Výkon](vykon04.md)

Vlevo je [03](https://github.com/Rhazux/3D-Horror-Game/tree/41385b0a19f3d6efe0246f049b7d3d6114fb7094), vpravo [04](https://github.com/Rhazux/3D-Horror-Game/tree/50f49733d9414fccfa9394ecde5492bdb4bf21ac). Ukázka odhaluje čtyři nálezy. Kamera i okamžik zahájení úkonu souhlasí. Ve 03 se například dřív otevře záznam v počítači, protože úkon rychleji skončil. Zachoval jsem rychlost každé strany. Střih spojuje čtyři samostatné ukázky z kopií stažených Windows balíčků. Záznam je bez zvuku, 1920 × 606, 60 snímků za sekundu, 11,73 s.

## Proč ruka poskočila

Ve chvíli, kdy se hrot usadil na stopě, počítala funkce _seat_after_tween znovu polohu paže z již natočené ruky. Orientace se jedním krokem změnila, i když hrot zůstal u cíle. Při vstávání se navíc lišily pohyby ruky a kamery. V nové verzi se po přesunu kamery dorovná jen poloha. Paže má jediný výpočet natočení a plynulý přechod k limitu zápěstí. Začátek návratu vychází z dosažené polohy. Ruka už při prvním pohybu zpět nepřeskakuje na jiný bod otáčení.

Tampon udělá dva krátké oblouky a zvedne se. Štětec při změně směru zpomalí. Pinzeta a páska mají vlastní přítlak a návrat. Doba pohybu závisí na vzdálenosti. Například celé gesto při odběru krve včetně okolních tří snímků na každé straně nyní v této zkoušce trvalo asi 2,17 s místo 1,68 s. Hráč si může nástroj připravit předem. Při automatické výměně hra počká na výměnu v ruce.

## Měření na stejných čtyřech nálezech

Největší změny v milimetrech mezi sousedními kroky zahrnují natažení, dotyk i návrat. Druhý číselný sloupec měří skok ve vektoru posunu, tedy velikost rozdílu dvou po sobě jdoucích posunů zápěstí. Porovnávej vždy oba údaje v jedné buňce.

| Předmět | Zápěstí při 120 Hz | Změna posunu při 120 Hz | Hrot při 120 Hz | Zápěstí při 60 Hz |
| --- | ---: | ---: | ---: | ---: |
| Tampon na krev | 56,93 → 6,42 | 60,99 → 1,30 | 20,64 → 4,40 | 55,38 → 12,90 |
| Štětec na otisk | 54,20 → 8,59 | 56,60 → 1,94 | 24,04 → 6,06 | 52,25 → 17,10 |
| Pinzeta | 26,92 → 8,70 | 20,32 → 4,21 | 24,11 → 6,45 | 50,38 → 17,23 |
| Páska na vlákna | 29,88 → 9,15 | 12,43 → 1,33 | 29,58 → 8,50 | 58,20 → 18,07 |

U všech čtyř předsazených nástrojů v 04 byla v okamžiku plného dosahu odchylka výpočetního bodu hrotu od cíle 0,00 mm v přesnosti záznamu. Společný limit úhlu zápěstí byl 11,6°. Sleduji body v místním prostoru kamery po vykreslení. Nejde o měření kolize každého vrcholu prstů. Test proběhl ve spisu N114-AFUXB-A a připravil přesnou polohu hráče u jednotlivých předmětů. Do počtu dohraných případů se nezapočítává.

Simulace má pevný krok kvůli porovnání drah. Skutečná frekvence vykreslení na notebooku a propady při použití předmětu se měří zvlášť. Automatická výměna i omezený pohyb prošly všemi čtyřmi úkony při kroku 1/60 s. U automatické výměny se při sklopení mimo záběr změní i model a místní počátek, proto pro měření dráhy používám vybavení zvolené předem. Rychlé střídání vstupů a jiné vzdálenosti může hráč vnímat odlišně.

- [120 Hz před](data/hands/gBefore.csv.gz) a [po](data/hands/gFinal04.csv.gz)
- [60 Hz před](data/hands/side03.csv.gz) a [po](data/hands/side04.csv.gz)
- [Automatická výměna](data/hands/gAssist04.csv.gz) a [omezený pohyb](data/hands/gCalm04.csv.gz)
- [Windows 03](data/windows03.json) a [Windows 04](data/windows.json)
