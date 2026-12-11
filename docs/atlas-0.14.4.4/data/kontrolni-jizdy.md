## Co přinesly jednotlivé změny

Pět krátkých jízd po téže nemocniční trase izoluje šířku obrazu ruky, přípravu detailů a zakrytí částí mapy zavřenými dveřmi. Obě krajní jízdy použily dodané nastavení. Každá změněná volba se měřila jednou. Malý rozdíl uvnitř rozpětí krajních jízd nelze připsat dané volbě.

| Stejná trasa v nemocnici | FPS | 1% low | P99 (ms) | GPU (ms) |
|---|---|---|---|---|
| Finální nastavení A | 72,7 | 50,5 | 18,0 | 12,8 |
| Původní širší obraz ruky | 72,2 | 47,3 | 18,6 | 12,8 |
| Bez průběžné přípravy detailů v okolí | 72,3 | 52,8 | 17,8 | 12,8 |
| Bez zakrytí plnými částmi dveří | 72,4 | 52,0 | 18,6 | 12,8 |
| Finální nastavení B | 71,6 | 49,0 | 18,9 | 13,0 |

Při samostatném testu kostry se v Godotu opakoval výpočet skutečné pózy. Čísla uvádějí medián měření pro jednotlivé úchopy. Zahrnují pouze tento výpočet na CPU.

| Výpočet kostry (µs) | 0.14.4.3 | 0.14.4.4 |
|---|---|---|
| Sběrná páska | 46,5 | 46,7 |
| Pinzeta | 46,4 | 45,0 |
| Daktyloskopický štětec | 48,5 | 43,9 |
| Odběrový tampon | 45,8 | 43,3 |
