# Odložené spisy · 0.14.3.7-dev

[**Hra pro Windows**](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/fd647069c8d1d5abae9aedcd0b33ee18b39377a2/Odlozene-spisy-0.14.3.7-dev-Windows.zip) · [**Offline galerie a poslech**](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/fdaf5e50fe7f442287c22395cf2cfce32bf429c4/Odlozene-spisy-0.14.3.7-Atlas-a-poslech.zip) · [Testy finálního ZIPu](../../wiki/technika/prejimka-v0-14-3-7.md) · [17 případů](data/matice-odbery.csv) · [Zvuk staženého sestavení](data/zvuk-export-v.csv)

Snímky zahrnují postup vývoje. Popisek každé série upřesňuje, zda jde o hráčský průchod nebo technickou zkoušku. Po rozbalení galerie otevři `ATLAS.html`.

[Atlas pro prohlížeč](ATLAS.html) · [Vyšetřování podle obrazovky](PRUCHODY.md) · [Výkon](VYKON.md) · [Technická přejímka](../../wiki/technika/prejimka-v0-14-3.md) · [Obsidian](../../wiki/vyvoj/stav-0-14-3.md) · [61 místností](../atlas-0.14.2/README.md)

## Vyšetřování podle obrazovky

[Čtyři výsledky z archivu](PRUCHODY.md#výsledky-prvního-pokusu) · [Kaple](PRUCHODY.md#kaple--n413-jn2gj-a--beginner) · [Odběr šňůrky a vláken](PRUCHODY.md#technická-kontrola-nástrojů-ve-windows--n413-aaedm-a)

## Důvody návštěvy v kartotéce

Při zkoušce kaple měl dispečer vracet filmové kotouče. Oprava 0.14.3.6 přiřazuje důvody podle budovy, takže v kapli domlouvá odvoz starých lavic. [Porovnání případů](data/shoda-spisu.csv) obsahuje SHA-256 dat vygenerovaných v T a U po odebrání pole detail a nahrazení případné věty opakující právě tento údaj. U všech 17 kódů se zbývající obsah shoduje.

## Ověřený Windows export 0.14.3.5-dev

[Stáhnout ZIP](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/0bb4a2b160b59282d81c0ac1d867ffa38b00de1c/Odlozene-spisy-0.14.3.5-dev-Windows.zip) · [Přejímka](../../wiki/technika/prejimka-v0-14-3-5.md) · [17 technických případů](data/matice-final.csv) · [Časy zvuků a titulků](data/zvuk-export-t.csv)

## Tabulky ve světle baterky

[Před a po ve stejném záběru](PRUCHODY.md#kontrola-ze-stejných-míst--samostatná-technická-zkouška) · [Čelo](pristupy/litt-booth0.jpg) · [Boční úhel](pristupy/litt-booth42.jpg)

## Třídírna · 0.14.3.3-dev

[Ověření po stažení](../../wiki/technika/prejimka-v0-14-3-3.md) · [Výsledky 17 případů](data/matice-pruchody.csv) · [Kontrola zvuku z exportu](data/zvuk-export-r.csv) · [První pokus ve třídírně v N](PRUCHODY.md#třídírna--n313-k6dsz-a--beginner)

## Poslech před a po · 0.14.3.2-dev

[Windows a výsledky po stažení](../../wiki/technika/prejimka-v0-14-3-2.md) · [Technická matice](data/matice-weather.csv) · [Tabulky u dveří v P](data/cedule.csv)

[Zvuková galerie pro prohlížeč](zvuk/POSLECH.html) · [Měření](zvuk/mereni.csv) · [Metoda a omezení](../../wiki/grafika-a-zvuk/zvuky-a-hudba.md) · [Původ nahrávek](../../tools/SOUND-SOURCES.md)

V nemocnici je pád za stejnou stěnou na stejném místě. Na zbývajících mapách je stejná pozice hráče, ale změnil se výběr místnosti se zdrojem. Ukázky obsahují celý stereo mix hry při stejné hlasitosti bez dodatečné normalizace. Pro přehrání offline rozbal celý atlas a otevři `ATLAS.html`.

| Mapa | Před úpravou | Po úpravě |
|---|---|---|
| Nemocnice | [Úder](zvuk/nemocnice-pred.wav) | [Kovový tác](zvuk/nemocnice-po.wav) |
| Kino | [Úder](zvuk/kino-pred.wav) | [Ocel](zvuk/kino-po.wav) |
| Třídírna | [Plech](zvuk/tridirna-pred.wav) | [Rachot plechu](zvuk/tridirna-po.wav) |
| Kaple | [Úder](zvuk/kaple-pred.wav) | [Prkna](zvuk/kaple-po.wav) |

[Déšť, vítr a hrom na recepci](zvuk/bourka.wav) · [Deset vyvolaných událostí za sebou](zvuk/nemocnice-sekvence.wav). Krátké mezery patří poslechové kontrole. Běžné rozestupy řídí hra.

## Přenosný počítač

[Odpovědi](terminal/report.jpg) · [Výběr](terminal/objects.jpg) · [Přílohy](terminal/exhibits.jpg) · [Kontrola](terminal/review.jpg) · [AP-2](terminal/deck.jpg) · [Velké písmo](velke/objects.jpg)

![Volba odpovědi v protokolu](terminal/objects.jpg)

Záznamy v této části jsou obrazová kontrola Windows exportu. Testovací ovladač zvolí dostupné položky bez posuzování správnosti. Samostatné vyšetřování s vlastním rozhodováním je uvedeno odděleně.

## Čtyři původní problémové spisy

|Adresa|Úvod|Plán|Dveře|Důkaz|Časová osa|Osoby|
|---|---|---|---|---|---|---|
|Nemocnice|[Spis](zabery/nemocnice/intro.jpg)|[Půdorys](zabery/nemocnice/plan.jpg)|[Trasa](zabery/nemocnice/route.jpg)|[Karta](zabery/nemocnice/evidence.jpg)|[Události](zabery/nemocnice/timeline.jpg)|[Profily](zabery/nemocnice/people.jpg)|
|Kino|[Spis](zabery/kino/intro.jpg)|[Půdorys](zabery/kino/plan.jpg)|[Trasa](zabery/kino/route.jpg)|[Karta](zabery/kino/evidence.jpg)|[Události](zabery/kino/timeline.jpg)|[Profily](zabery/kino/people.jpg)|
|Třídírna|[Spis](zabery/tridirna/intro.jpg)|[Půdorys](zabery/tridirna/plan.jpg)|[Trasa](zabery/tridirna/route.jpg)|[Karta](zabery/tridirna/evidence.jpg)|[Události](zabery/tridirna/timeline.jpg)|[Profily](zabery/tridirna/people.jpg)|
|Kaple|[Spis](zabery/kaple/intro.jpg)|[Půdorys](zabery/kaple/plan.jpg)|[Trasa](zabery/kaple/route.jpg)|[Karta](zabery/kaple/evidence.jpg)|[Události](zabery/kaple/timeline.jpg)|[Profily](zabery/kaple/people.jpg)|

[Laboratoř před opravou](laborator/pred.jpg) · [Po opravě](laborator/po.jpg) · [Zvětšené písmo](laborator/velke.jpg)

## Cvičný spis ve služebně · J

J ve služebně otevře příručku. Nácvik používá vlastní dočasná data. Esc vrátí hráče do kanceláře.

[Začátek](cviceni/handbook.jpg) · [Stůl](cviceni/tray.jpg) · [Dokument](cviceni/document.jpg) · [Srovnání](cviceni/compare.jpg) · [Přílohy](cviceni/report.jpg) · [Vysvětlení](cviceni/receipt.jpg)

![Praktický spis](cviceni/document.jpg)

## Třídírna · volný přístup do skladu a k rampě

[Pět měření před změnou a po ní](data/pruchody-regaly.csv) · [Kontrolní scénář](../../tools/latency/rack_143.gd)

Při hraní šlo otevřít dveře přes regál, ale cesta ke klice vedla oklikou. V N313-K6DSZ-A stály dva vysoké regály v ose dveří. Nové rozmístění chrání trasu od středu příjmu ke každému prahu. Druhý stojan se v této místnosti nevešel mimo průchozí pás a předměty s důkazy. V jiném rozložení se podařilo osadit dva místo jednoho.

| Kontrola z Goods Reception | Q · 0.14.3.2 | R · 0.14.3.3 |
|---|---:|---:|
| Testované dveře v pěti případech | 18 | 18 |
| Regály zasahující do uličky | 5 | 0 |
| Zakryté paprsky ke jmenovce při zavřených dveřích | 30 ze 162 | 0 ze 162 |
| Přímý průchod kolizním tvarem hráče | 12 | 16 |
| Bez průchodu po kterékoli ze sedmi zkoušených tras | 5 | 0 |

V R ve dvou případech stačil začátek o 36 cm stranou. Zkouška pracuje se skutečným tvarem 60 × 175 cm ve dvou navazujících úsecích od 2,62 m před prahem po 71 cm za ním. Dveře při této kontrole otevře ovladač. Neprokazuje tím dostupnost klíčů ani vyřešení spisu. Zcela otevřené křídlo může z některého úhlu zakrýt boční štítek.
