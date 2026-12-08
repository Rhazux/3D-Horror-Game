# Načítání tří adres

Čisté fotografie používají stejnou pěší trasu, kameru hráče, zorné pole, baterku a směr od vstupu jako původní snímky. Všechny tři vznikly ve hře při 1600 × 900. Kontrola Windows PCK při novém výjezdu i pokračování ověřila zvolenou texturu a vykreslila načítací obrazovku. V kapli má každé z deseti oken jeden společný obrys pro zapuštěné sklo a kamenné ostění.

| Adresa | Výjezd | Pokračování |
| --- | --- | --- |
| Kaple | [Snímek](hudba-new.jpg) | [Snímek](hudba-resume.jpg) |
| Třídírna | [Snímek](zasobovani-new.jpg) | [Snímek](zasobovani-resume.jpg) |
| Kino | [Snímek](provoz-new.jpg) | [Snímek](provoz-resume.jpg) |

## Stejný úhel před přestavbou a po ní

![Porovnání původních fotografií s novými](stejny-uhel.jpg)

| Adresa | Původní fotografie | Současná fotografie |
| --- | --- | --- |
| Blackthorn Chapel | [0.13.3](hudba-0133.jpg) | [0.13.4](hudba-0134.jpg) |
| North Quay Sorting Office | [0.13.3](zasobovani-0133.jpg) | [0.13.4](zasobovani-0134.jpg) |
| Greywick Picture House | [0.13.3](provoz-0133.jpg) | [0.13.4](provoz-0134.jpg) |

## Obnova po dalších změnách mapy

Spusť Windows export na dočasném profilu s argumenty `-- --verify-address --address=hudba --first-evidence --capture=<existující_složka> --data-dir=<testovací_profil>`. Pro třídírnu použij `zasobovani`, pro kino `provoz`. Godot projde od služebny na mapu, vyfotografuje pohled od vstupu s baterkou a uloží fotografii bez HUD do souboru `<adresa>-card.jpg`. Zachovej rozlišení 1600 × 900.

Fotografie patří do `src/assets/ui/pavilon_<adresa>.jpg`. Po importu a novém exportu zkontroluj zvolenou adresu při výjezdu i při pokračování a nahraď oba snímky v galerii. [Trasa kamery](../../../src/scripts/dev/verify_address_route.gd) · [Načítací obrazovka](../../../src/scripts/ui/loading_screen.gd)
