# Odložené spisy · výbava v ruce a kontrola map

[Windows ZIP](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/35abcd9d8b55cfe41298b9433e15b189daafccc0/Odlozene-spisy-0.14.4.4-dev-Windows.zip) · [Přehled testů](../../wiki/vyvoj/stav-0-14-4-4.md) · [Blender zdroje](../../assets-raw/blender/field_equipment/README.md)

![Vyšetřovací terminál ve hře](use-terminal.jpg)

## V pohybu

Videa pocházejí z vykreslených snímků Windows exportu s pevnou simulací 60 Hz. Každý klip zachovává pořadí snímků včetně přechodu mezi nástroji. Pro blízké záběry test postavil hráče ke skutečné stopě a spustil interakci. Čtrnáct klipů dohromady obsahuje 2154 snímků. Pro šest odběrových a pohybových testů máme také polohy 15 článků prstů. Ve 856 trojicích snímků v okolí palce překročilo práh izolovaného výkyvu jasu 1 vzorků. Tento ukazatel nepostihuje všechny povrchy nástrojů ani všechny kombinace osvětlení.

- [Sběrná páska · video](use-lift_tape.mp4) · [snímek](use-lift_tape.jpg)

- [Pinzeta · video](use-tweezers.mp4) · [snímek](use-tweezers.jpg)

- [Daktyloskopický štětec · video](use-print.mp4) · [snímek](use-print.jpg)

- [Odběrový tampon · video](use-sample.mp4) · [snímek](use-sample.jpg)

- [Chůze a přepínání výbavy · video](use-walk.mp4) · [snímek](use-walk.jpg)

- [Rychlé otočení s páskou · video](use-turn.mp4) · [snímek](use-turn.jpg)

- [Baterka při sprintu a otočení · video](use-torch.mp4) · [snímek](use-torch.jpg)

- [Dokument v deskách · video](use-doc.mp4) · [snímek](use-doc.jpg)

- [Fotografie · video](use-photo.mp4) · [snímek](use-photo.jpg)

- [Telefonní sluchátko · video](use-phone.mp4) · [snímek](use-phone.jpg)

- [Klíč · video](use-key.mp4) · [snímek](use-key.jpg)

- [Fotoaparát · video](use-camera.mp4) · [snímek](use-camera.jpg)

- [Přehrávač AP-2 · video](use-ap2.mp4) · [snímek](use-ap2.jpg)

- [Terminál LS-3 · video](use-terminal.mp4) · [snímek](use-terminal.jpg)

[Přehrávač se zvukem zachyceným ve hře](ap2-sound.mp4)

## Stejná kamera před a po úpravě

| Pohled | 0.14.4.3 | 0.14.4.4 |
|---|---|---|
| Páska | [Před](before-lift_tape.jpg) | [Po](after-lift_tape.jpg) |
| Pinzeta | [Před](before-tweezers.jpg) | [Po](after-tweezers.jpg) |
| Štětec | [Před](before-print.jpg) | [Po](after-print.jpg) |
| Tampon | [Před](before-sample.jpg) | [Po](after-sample.jpg) |
| Deník | [Před](before-book.jpg) | [Po](after-book.jpg) |
| Laboratoř | [Před](before-terminal.jpg) | [Po](after-terminal.jpg) |
| Nemocnice · stolek a radiátor | [Před](before-N113-AAA8T-A.jpg) | [Po](after-N113-AAA8T-A.jpg) |
| Nemocnice · stolek a krabice | [Před](before-N113-AAG6L-A.jpg) | [Po](after-N113-AAG6L-A.jpg) |
| Kino · radiátor a kartotéka | [Před](before-N213-AAG6Q-A.jpg) | [Po](after-N213-AAG6Q-A.jpg) |

Ve 13 rozloženích jsme zkontrolovali průniky trojúhelníků viditelného nábytku. V nemocnici se stolek křížil s radiátorem a v jiném spisu s krabicí. V kině radiátor zasahoval do kartotéky. Generátor nyní vyhrazuje místo podle rozměrů modelu, včetně otevřených chlopní krabic. V původní nemocnici se při umísťování počítá také s již stojícím vybavením. Po opravě těchto tří dvojic nezůstal v testovaných sadách sledovaného nábytku žádný průnik. Srovnávací záběry nábytku mají pevnou kameru a kontrolní přisvícení. Ve 12 rozloženích všech čtyř map prošlo 173 dveřních křídel a 185 oken. Dveřní křídla se kontrolovala po pěti stupních otevření. Přesné hashe testovaných balíků jsou v datech. Po těchto kontrolách se měnila výbava v ruce. Měření nepokrývá všechny možné náhodné dispozice a každý drobný dekorativní povrch.

## Nativní 1080p High

| Mapa | Verze | FPS | 1% low (FPS) | P99 (ms) | Nejhorší snímek (ms) |
|---|---|---|---|---|---|
| Nemocnice sv. Anny | .3 | 80,7 | 50,3 | 17,7 | 46,4 |
| Nemocnice sv. Anny | .4 | 79,3 | 51,6 | 17,5 | 38,3 |
| Kino Greywick | .3 | 97,5 | 47,2 | 14,8 | 99,7 |
| Kino Greywick | .4 | 98,8 | 60,3 | 14,5 | 52,8 |
| Třídírna North Quay | .3 | 95,9 | 63,5 | 14,8 | 25,6 |
| Třídírna North Quay | .4 | 95,2 | 63,7 | 14,9 | 26,5 |
| Kaple Blackthorn | .3 | 86,0 | 59,0 | 15,9 | 32,6 |
| Kaple Blackthorn | .4 | 86,5 | 59,6 | 16,0 | 30,0 |

Godot 4.7.2, Forward+ a Vulkan. Notebook byl připojený k síti, použitá byla RTX 4060 Laptop při 1920 × 1080 na High. VSync, limit FPS a dynamické rozlišení byly vypnuté. Na každé mapě jsme přehráli stejné vstupy ve vydáních 0.14.4.3 a 0.14.4.4. Pořadí verzí se mezi mapami střídalo. Trasa zahrnuje chůzi, průchod místnostmi, bouřku, otočku a deník. Odběr má zvláštní měření se skutečným zaměřením stopy. Čas načítání scény se do FPS trasy nezapočítává. Během části tras současně probíhaly bezobrazové kontroly případů. Jeden pár jízd na mapu nedokáže spolehlivě oddělit drobný rozdíl od variability notebooku.

1% low je převrácená průměrná délka nejpomalejšího procenta snímků. P99 je 99. percentil délky snímku. U událostí jsou v tabulce **P99 / maximum v milisekundách**. Pro vstup a otevření deníku jde o prvních 250 ms. Cílových stabilních 120–144 FPS tento export na měřeném notebooku nedosáhl. Stolní RTX 5070 Ti s Ryzenem 7 9800X3D k měření nebyla k dispozici.

| Mapa | Vstup | Odběr | Otevření J | Otočení o 180° |
|---|---|---|---|---|
| Nemocnice sv. Anny · .3 | 18,0 / 18,0 | 16,5 / 16,5 | 46,4 / 46,4 | 19,3 / 19,3 |
| Nemocnice sv. Anny · .4 | 19,8 / 19,8 | 15,8 / 15,8 | 38,3 / 38,3 | 17,5 / 17,5 |
| Kino Greywick · .3 | 17,7 / 17,7 | 11,8 / 11,8 | 42,5 / 42,5 | 16,9 / 16,9 |
| Kino Greywick · .4 | 16,6 / 16,6 | 12,3 / 12,3 | 44,1 / 44,1 | 19,1 / 19,1 |
| Třídírna North Quay · .3 | 16,6 / 16,6 | 11,6 / 11,6 | 25,6 / 25,6 | 16,3 / 16,3 |
| Třídírna North Quay · .4 | 15,9 / 15,9 | 11,1 / 11,1 | 26,5 / 26,5 | 17,3 / 17,3 |
| Kaple Blackthorn · .3 | 15,8 / 15,8 | 13,4 / 13,4 | 32,6 / 32,6 | 14,9 / 14,9 |
| Kaple Blackthorn · .4 | 16,4 / 16,4 | 13,5 / 13,5 | 30,0 / 30,0 | 15,2 / 15,2 |

[Měření po snímcích a vstupy](data) · [Výsledky jednotlivých případů](data/cases.csv) · [Ověření kostry](data/joints.json) · [Kontrola modelů pro Blender](blender.json) · [Manifest Windows balíčku](package.json)

U štětce překročil práh jasu jediný vzorek, snímek 46. Na pěti po sobě jdoucích výřezech je vidět, jak se palec při pohybu dostane pod bílý text pokynu. Silueta i povrch ruky zůstávají souvislé. [Výřezy 44–48](brush-44-48.jpg).

[Kontrolní jízdy a náklady kostry](data/kontrolni-jizdy.md) · [Ruční spoušť a uložení snímku](camera-shutter.mp4)

[Profil GPU na nemocniční trase](data/gpu-stages.json) · [Jak měření zopakovat](data/REPRODUKCE.md)
