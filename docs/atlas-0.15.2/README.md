# Ruce při vyšetřování · 0.15.2-dev

[**Windows ZIP**](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/3a7b21c4eeaac222968a75595245ad23b9409922/Odlozene-spisy-0.15.2-dev-Windows.zip) · [Video se zvukem](prace-v-nemocnici.mp4) · [Výkon](vykon.md) · [Poznámky k modelu](../../wiki/vyvoj/stav-0-15-2.md) · [Otisky balíčku](package.json)

Na záběrech z recepce nemocnice sv. Anny sleduj hlavně linii od kloubů přes manžetu k dolnímu okraji obrazu. V obou verzích běžel [stejný scénář](../../tools/latency/grip_152.gd) v samostatných Windows sestaveních. První sloupec je 0.15.1-dev z revize `7daa22f`, druhý 0.15.2-dev z [balíčku `3a7b21c`](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/3a7b21c4eeaac222968a75595245ad23b9409922/Odlozene-spisy-0.15.2-dev-Windows.zip). Fáze dýchání a světla se mohou lišit. Pro pohyblivou dělicí čáru otevři lokálně [index.html](index.html) se složkou images.

| 0.15.1 | 0.15.2 |
|---|---|
| **Baterka** <br>![Baterka dříve](images/before-torch.jpg) | Prsty obepínají tubus. Palec je u vypínače na odvrácené straně. Sleduj také přechod zápěstí do manžety. <br>![Baterka nyní](images/after-torch.jpg) |
| **Odběrový tampon** <br>![Odběrový tampon dříve](images/before-sample.jpg) | Lehká špetka blízko zesílené části dříku. Při dotyku se pracovní konec pohybuje po stopě. <br>![Odběrový tampon nyní](images/after-sample.jpg) |
| **Štětec na otisky** <br>![Štětec na otisky dříve](images/before-print.jpg) | Silnější násadka mění opozici palce. Při oprašování se k pohybu po povrchu přidává natočení zápěstí. <br>![Štětec na otisky nyní](images/after-print.jpg) |
| **Fotoaparát** <br>![Fotoaparát dříve](images/before-camera.jpg) | Ukazováček se stáčí nad spoušť a palec zůstává u zadní stěny. Přístroj se před expozicí zvedne. <br>![Fotoaparát nyní](images/after-camera.jpg) |
| **Pinzeta** <br>![Pinzeta dříve](images/before-tweezers.jpg) | Otevřená poloha určuje začátek stisku. Stejná hodnota tlaku řídí prsty i obě čelisti. <br>![Pinzeta nyní](images/after-tweezers.jpg) |
| **Snímací páska** <br>![Snímací páska dříve](images/before-lift_tape.jpg) | Úchop na potištěné části uvolňuje průhledný konec k přitisknutí na vlákna. <br>![Snímací páska nyní](images/after-lift_tape.jpg) |
| **Klíč** <br>![Klíč dříve](images/before-key.jpg) | Prsty svírají očko. Při odemykání se ruka natáčí okolo osy klíče u konkrétních dveří. Tady je vidět vytažení. <br>![Klíč nyní](images/after-key.jpg) |
| **Sluchátko** <br>![Sluchátko dříve](images/before-handset.jpg) | Prsty obepínají můstek mezi oběma konci. Při poslechu se horní část zvedá k pravému okraji. <br>![Sluchátko nyní](images/after-handset.jpg) |
| **Fotografie** <br>![Fotografie dříve](images/before-photo.jpg) | Palec je na přivrácené straně a prsty za fotografií. Rub je natočený popisem k hráči. <br>![Fotografie nyní](images/after-photo.jpg) |
| **Desky se spisem** <br>![Desky se spisem dříve](images/before-folio.jpg) | Podpora širší plochy vychází z pravého dolního okraje. Sleduj prsty pod deskami. <br>![Desky se spisem nyní](images/after-folio.jpg) |
| **Kazeta** <br>![Kazeta dříve](images/before-cassette.jpg) | Prsty počítají s větší tloušťkou plastového pouzdra. Při vytažení se štítek srovná. <br>![Kazeta nyní](images/after-cassette.jpg) |
| **Polní terminál J** <br>![Polní terminál J dříve](images/before-terminal.jpg) | Zrcadlená dvojice rukou svírá boční madla. V popředí zůstávají palce a uprostřed živé ovládání deníku. <br>![Polní terminál J nyní](images/after-terminal.jpg) |

## Výběr baterky

| A · Ve hře | B · Do strany | C · Větší náklon |
|---|---|---|
| ![A](images/carry0.jpg) | ![B](images/carry1.jpg) | ![C](images/carry2.jpg) |

V B vychází předloktí příliš do strany, v C zakrývají prsty víc rukojeti. V A vede rukáv šikmo dolů a baterka ponechává volný výhled na chodbu. Palec za tubusem z tohoto úhlu není celý vidět. [Kontrola](data/review.txt) porovnává přímo polohu čočky a osu světla i polohy článků u vypínače a spouště.

[FOV 60°](images/angle60.jpg) · [75°](images/angle75.jpg) · [100°](images/angle100.jpg) · [Krok](images/walk8.jpg) · [Otočení](images/walk42.jpg) · [Doběh](images/walk88.jpg) · [Sklopení](images/lower.jpg) · [4∶3](images/wall-1024x768.jpg) · [Široký záběr](images/wall-1600x720.jpg) · [Výbava](images/kit.jpg)

## Souvislý záběr

[44 sekund z nemocnice](prace-v-nemocnici.mp4) · [Průběh](data/film.txt) · [Parametry souboru](data/film.json) · [Scénář](../../tools/latency/film_152.gd)

Windows export, 1 600 × 900, 30 FPS s pevným krokem. V jednom běhu od baterky po příchod ke zdi proběhnou čtyři odběry, zvednutí fotoaparátu, ukázka úchopů předmětů, otevření J, otočení, chůze a sprint. Původní otisk se zapsal do spisu. Tampon, pinzeta a páska pracují v tomto záběru s cvičnými stopami na stejném stole. Klíč, fotografie, desky, kazeta a sluchátko ukazují vytažení a držení. Záznam řídí testovací vstupy.

## Kontrola skutečných nálezů

Čtyři samostatné odběry ve staženém exportu, každý po 89 snímcích. Test během akce zkusí přepnout předmět a znovu aktivovat stopu. U každé přibyl jeden záznam a otevřel se deník. V každém řádku [měření](data/contacts.json) je předmět, snímek, počet měřených poloh v kontaktu, největší prostorová odchylka v mm, obrazová odchylka v pixelech a maximální hloubka v metrech.

| Nemocnice | Kaple |
|---|---|
| [Tampon](data/motion-sample.txt) ![Odběr z podlahy](images/contact-sample.jpg) | [Pinzeta](data/motion-tweezers.txt) ![Pinzeta u stopy](images/contact-tweezers.jpg) |
| [Štětec](data/motion-print.txt) ![Štětec u otisku](images/contact-print.jpg) | [Páska](data/motion-lift_tape.txt) ![Páska u vláken](images/contact-lift_tape.jpg) |

**Mez dosahu.** Na stolech v těchto zkouškách pracovní konec dosedl na pohybující se bod stopy. Tampon nad podlahou v N111-AAFRA-A se ve výhledu kryl s krví, ve 3D zůstal až 59,3 cm před ní. Pro vyšší přesnost by postava musela k zemi pokleknout. Test neprokazuje, že se žádný trojúhelník prstu nikdy nedotkne vnitřku modelu.

[Odemčení](images/unlock.jpg) · [Telefon](images/answer.jpg) · [Průběh zkoušky](data/receiver.txt). Běžně odemčenou sesternu test dočasně zamkl a přidal klíč do izolovaného inventáře. Po otočení klíče se křídlo otevřelo. První vybraný spis N113-AAA8T-A neměl při zkoušce dostupnou linku. V N111-AAFRA-A se po zvednutí sluchátka otevřelo rozhraní hovoru a vrátila se baterka.

## Hratelnost

- [17 protokolů](data/matrix.json) s plným skóre. Čtyři mapy na čtyřech obtížnostech a zvlášť kino N223-AD5JS-A. Použit byl interní řešič. Neproběhlo nové nezávislé lidské hraní.
- Stažená hra prošla zkouškou [pokračování](data/continue.txt), [nácviku](data/practice.txt), [protokolu](data/report.txt), [ovládání](data/oldslots.txt), [zaměření](data/target.txt) a [skla](data/glass-case.txt).
- [4 392 poloh zápěstí](data/wrist.txt) · [2 475 poloh rukávu](data/sleeve.txt). Limit je měřený vůči neutrální ose modelu. Přirozenost posuzuj i podle snímků a videa.
- Samostatně ve zdrojovém projektu Godot 4.7.2 proběhla [kontrola knihy](data/casebook.txt), [starých kódů](data/nc_v1_codes_test.txt), [registru](data/nc_v3_registry_test.txt), [archivu po restartu](data/legacy_archive_restart.txt), [výsledků](data/legacy_outcomes.txt), [kariéry](data/nc_career_test.txt) včetně záměrně poškozeného JSON a [otvorů ve zdech](data/fitted.txt).
