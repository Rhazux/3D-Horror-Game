# St. Anne’s Case Files · vývojové předání 0.13-beta-dev

## První spuštění

Rozbal celý Windows ZIP do jedné složky a spusť `Odlozene-spisy.exe`. Sousední soubor `Odlozene-spisy.pck` obsahuje hru. Anglické ovládání a práci se spisem popisuje přiložený `START_HERE.txt`. Pro návrat k referenčnímu případu otevři **Case Archive**, zadej **N222-AAAAB-A** a otevři jej. V Operations Pavilion vyhledej telefonní ústřednu. Ze stejné výšky očí je na ní nejlépe vidět rozdíl proti 0.12. Ve spisu sleduj originály dokladů o vydání a vrácení klíče, jejich časy a to, kdo každý doklad vystavil. Výsledek ani jméno pachatele zde neuvádíme.

Ve Windows ZIP je spustitelná vývojová verze. K samostatnému hraní člověkem bez znalosti češtiny zatím chybí dokončení lokalizace starších spisů a vedlejších obrazovek. Formulář pro první hraní je `FIRST_PLAY.txt`.

## Zdroj a reprodukovatelnost

| Revize | Co zachycuje |
|---|---|
| `5deff49` | Veřejné předání 0.12. Měřil se existující rozbalený export v adresáři builds/windows. Původní distribuční ZIP nebyl přílohou. |
| `b42737c` | Výchozí místní změny metadat scén po propojení s historií projektu. |
| `a888030` | První anglické rozhraní vyšetřování, ústředna a orientační prvky čtyř pavilonů. |
| `b6af523` | Záznamy, význam příloh, rekonstrukce odevzdaných odpovědí a vysvětlení výsledku. |
| `c6c576c` | Časová osa, interakce se světem a vysvětlení postupu při vyšetřování. |
| `29d738a` | Benchmark vypisuje velikost klienta a renderovacího cíle odděleně. |
| `8c32d4102f758f63f05af94759d6252a4f3a3cc3` | Překlad vydaných spisů N, kontrola neměnnosti podkladů a první úplný cyklus měření. |
| `e906e070f74b1046648f613764abdfb4616d56a6` | Přesná revize dodaného Windows PCK. Opravené texty přímo zachycené v referenčním průchodu, doplněné regrese rozhraní. |

Balíček používá původní Godot Windows x64 runtime 4.7.2 a nový exportovaný PCK ze stejné verze enginu. Obsah a SHA-256 obou souborů uvádí `BUILD.json`. Identita uživatelského adresáře zůstává `Odlozene-spisy`. Osobní profily se při testech nepoužily. Archiv zdrojů obsahuje celý sledovaný strom Git včetně nastavení Obsidianu, editovatelných aktiv a starší školní dokumentace. Pro verzi 0.13 použij samostatný Windows ZIP. Zdroj hry otevři přes `src/project.godot`, pro Obsidian zvol kořen rozbaleného zdrojového archivu.

## Co je ve hře

- **Admissions Pavilion** má otevřenou příjmovou přepážku, prosklený otvor a značení. **Operations Pavilion** dostal model telefonní ústředny s kabely, zdířkami a pracovní deskou. **Supply Pavilion** má výdejní okno s roletou a označením. **Music Pavilion** má v kapli tabuli pro čísla písní. Každý pavilon získal vlastní osmivteřinovou prostorovou smyčku. Dokumenty, razítka a výběrové karty mají nové zdroje, fotografie na kartách vycházejí ze hry.
- V nových případech se anglický úvod skládá ze zaznamenaných údajů. Podklady rozlišují, co svědek skutečně viděl, co pouze uvedl a zda spolu dva opisy souvisejí. U synchronizace musí hráč zachovat znaménko odchylky hodin. U krevních skupin samotná slučitelnost neurčí člověka. Vlastní hypotéza a přiložené podklady se vyhodnocují zvlášť.
- Grafické volby obsahují čtyři předvolby, vlastní nastavení, rozlišení, limit FPS a stupně MSAA. Monitorovací nástroj odděluje první otevření dokumentu, seznamu lidí, laboratoře a výsledku od pohybu po mapě.

## Co prokázaly testy

Automat prošel všech 16 kombinací, přemístil hráče chůzí po fyzikální podlaze celkem o 3 631 m a provedl 1 717 kliknutí. Samostatná kontrola výběru všech kombinací provedla 112 kliknutí. Test obsahuje i přímo vyvolané kroky uvedené v protokolu. Po načtení kopie profilu vytvořeného v 0.12 zůstaly dva pokusy v archivu, 20 XP, česká poznámka hráče, připnutí s důvodem, dveře, důkazy a rozepsaná odpověď. Kontrola nových a vydaných podkladů prošla 278 spisů N. Rozhraní deníku a terminálu prošlo na dvaceti jménech s velkým písmem při 1280×720, 1920×1080 a 2560×1440. Uložené protokoly fyzických průchodů obsahují řešení.

Srovnávací snímky pocházejí z obou skutečných PCK vykreslených ve stejném Godotu na RTX 4060 Laptop. Samostatný kamerový skript zajistil u devíti dvojic stejnou transformaci i zorný úhel 75°. Čtyři páry zachycují laboratoře a čtyři další ukazují prostor pavilonů. Dvojice Music zachycuje původní místo porovnání, tabule v kapli leží mimo tento záběr. Devátá dvojice Music-hymn-board ukazuje tutéž zeď před doplněním tabule i po něm. K předání patří také menu, výběr, vstupní desky, deník, laboratoř, vyšetřování, odchod a snímek se jménem začínajícím SPOILER.

## Otevřené vady a neověřené podmínky

| Oblast | Stav a další práce |
|---|---|
| Starší angličtina | U spisů řady S se úvod a původní podklady stále mohou zobrazit česky. Starší stránky deníku, část vysvětlení, nápovědy, odměn a chybové větve mají přímé české texty. Zpracovat je nad uloženými fakty, vedle původního znění ověřit zápory a míru jistoty. |
| Úplnost nových spisů | Audit N ověřuje titul a text na obou stranách a vybrané závěry. Samotná odlišnost od českého originálu nedokládá překlad každé věty nebo správnost všech otevřených obrazovek. Projít anglicky všechny typy zakončení včetně archivu a výslechu. |
| Výtvarné zpracování | Nová ústředna je jeden detailně modelovaný předmět. Většina původních modelů zůstává. Kontrola 98 GLB našla 3 345 trojúhelníků s nulovou plochou a 25 shodných v rámci povrchů. Zbývá práce na původních modelech, PBR materiálech, světle a celkové proměně všech čtyř pavilonů. |
| Zvuk a první hráč | Smyčky mají ověřený import a opakování. Kompletní poslech všech nahrávek proti titulkům ani slepé hraní anglicky mluvícího člověka neproběhlo. |
| Prostředí testu | Rozhraní a herní regrese běžely nad exportovaným balíčkem s externím testovacím ovladačem. Výkon se měřil spustitelným EXE rozbaleným z Windows ZIP. Druhý počítač, desktopová RTX 5070 Ti a minimální konfigurace zůstávají neověřené. |
| Diagnostika | Při výběru jednoho generovaného pavilonu se objevilo varování o prostoru u stěny. Historický test po ověření výsledků při ukončení vypsal upozornění enginu při žádosti o fokus odpojeného prvku. V několika krátkých vývojových bězích se při ukončení hlásily dosud živé prostředky. |
| Výkon | První otevření deníku, dokumentu, laboratoře a výběrových karet má měřitelné špičky. V některých bězích se objevil delší snímek i během chůze. Diagnostiku s jednotlivými běhy uvádí protokol. |

## Další vývoj

Nejbližší funkční krok je otevřít kopii starého uloženého případu S, přeložit jeho původní podklady včetně rubů a výpovědí nad zachovanými poli a zopakovat srovnání hodnocení s 0.12. Po opravě přeložit zbývající stránky aktivního deníku, odměny a chybové stavy, připravit export a teprve na něm uspořádat první hraní člověka bez znalosti češtiny.

- [Skutečné obrazovky a porovnání pavilonů](../grafika-a-zvuk/snimky-v0-13.md)
- [Protokol testů a měření](../technika/testovaci-protokol-v0-13-dev.md)
- [Slovník, pravidla překladu a postup pro další jazyk](../technika/english-localization.md)
- [Zvukové zdroje a parametry smyček](../grafika-a-zvuk/zvukovy-audit-v0-13-dev.md)
- [Tabulka všech 98 GLB](../grafika-a-zvuk/audit-glb-013.md)
- [Připravenost pro Steam](../../STEAM_READINESS.md)
- [Licence a původ externích součástí](../../docs/distribution/THIRD_PARTY.txt)
- [Vývojová větev na GitHubu](https://github.com/Rhazux/3D-Horror-Game/tree/development/0.13-beta)

[Finální Windows beta 0.13, výsledky a srovnání](../technika/prejimka-v0-13-beta.md)
