# 2. Game Design

[← Předchozí](01-koncepce.md) · [README](../README.md) · [Další →](03-grafika.md)

## Pravidla hry

- Hráč nemůže zemřít a nemá životy – hra je o průzkumu a napětí, ne o boji.
- Cílem je obnovit napájení vstupních dveří a opustit oddělení.
- Předměty (klíč, pojistka) se po sebrání automaticky uloží a na správném místě se použijí.
- Baterka má pro krátký průchod neomezenou kapacitu.
- Každá hororová událost se během jednoho hraní spustí jen jednou.
- Po dokončení lze hru spustit znovu nebo ukončit.

## Ovládání

| Klávesa / zařízení | Akce |
|---|---|
| W, A, S, D | Pohyb |
| Myš | Rozhlížení |
| E | Interakce s předměty, dveřmi a zařízeními |
| F | Zapnutí a vypnutí baterky |
| Esc | Pozastavení hry a otevření nabídky |

Klávesy jsou namapované podle fyzické polohy (`physical_keycode`), takže fungují i na české klávesnici QWERTZ.

## Průběh hry (herní smyčka)

1. Hráč začne v recepci. Ze vzdálené části oddělení slyší zvonek. Po pár krocích se vstupní dveře zabouchnou.
2. Vstupní dveře nereagují – chybí proud. Úkol: obnovit napájení (rozvaděč bývá v sesterně).
3. Sesterna je zamčená. Úkol: najít klíč.
4. Zvonek vede hráče do pokoje 104. Klíč leží na nočním stolku u okna, za závěsem.
5. Hráč odemkne sesternu a otevře rozvodnou skříň – v jedné patici chybí pojistka.
6. Podle vzkazu na stole najde náhradní pojistku ve vyšetřovně.
7. Vrátí se do sesterny, vloží pojistku a zapne hlavní jistič. Rozsvítí se světla.
8. Projde zpět do recepce, otevře vstupní dveře a odejde. Zobrazí se závěrečná obrazovka s časem.

Aktuální úkol se zobrazuje vlevo nahoře a mění se podle toho, co hráč už udělal (`horror_director.gd → _update_objective`).

## Hororové události

Každá se spustí nejvýše jednou za hru:

| # | Událost | Spouštěč | Typ |
|---|---|---|---|
| 1 | Vstupní dveře se zabouchnou | vstup do haly / 10 s | zvuk, světlo |
| 2 | Zvonek na pokoji 104 zvoní | od začátku | zvuk |
| 3 | Kroky ze sesterny | sebrání klíče | zvuk (pohybující se zdroj) |
| 4 | Židle v recepci se přesune | po sebrání klíče, mimo hráčův výhled | přesunutí předmětu |
| 5 | Kovová rána ve vyšetřovně | prohlédnutí rozvaděče | zvuk + zablikání baterky |
| 6 | Dveře vyšetřovny se samy zavřou | sebrání pojistky | pohyb + zvuk |
| 7 | Zářivka na chodbě praskne | první vstup na chodbu po obnovení proudu | změna osvětlení |
| 8 | Poslední zazvonění | návrat do recepce s proudem | zvuk |

Židle se přesune jen tehdy, když hráč není v recepci a kamera nevidí ani původní, ani novou pozici (`Camera3D.is_position_in_frustum`). Hráč tak změnu nikdy "nepřistihne".

## Herní data

- [Předměty, zařízení a události (CSV)](data/predmety_a_udalosti.csv)
- [Parametry hráče a světa (CSV)](data/hrac_a_svet.csv)

## Texty ve hře (lore)

**Vzkaz pro noční službu** (sesterna) – nápověda, kde jsou pojistky, a prosba, ať nikdo nevypíná zvonek na 104.

**Karta pacienta** (pokoj 104) – pacient Josef Novák, lůžko 1 u okna. Poslední záznam 13. 11. ve 3:17. Rukou připsáno: *„Lůžko je prázdné. Kdo tedy zvoní?“*

**Tabule v sesterně** – rozpis služeb a poznámka „POKOJ 104 – ZVONEK ZASE ZVONÍ!“

Všechny nástěnné hodiny v nemocnici stojí na 3:17.

## Měření pro hypotézy

Hra po dokončení zapíše čas průchodu do souboru `user://playtests.csv`
(ve Windows `%APPDATA%\Godot\app_userdata\Explore Abandoned Hospital\playtests.csv`). Čas se měří od získání ovládání postavy po průchod vstupními dveřmi – přesně podle hypotézy 2.
