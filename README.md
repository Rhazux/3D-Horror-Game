# Noční služba · Odložené spisy 0.16.2-dev

[**Windows ZIP**](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/c036b2bdec2e5ae66050815f7784363254e4cd4a/Odlozene-spisy-0.16.2-dev-UI-Windows.zip) · [Video s herním zvukem](sluzba.mp4) · [Výkon](vykon.md) · [Technické případy](data/technical.json) · [Průchody se spoilery](data/hrani.md)

Po rozbalení galerie otevři **index.html**. Při prohlížení na GitHubu najdeš vybrané snímky přímo zde. Snímky pocházejí z vykreslené hry ve Windows. Vlevo od posuvníku je starší stav. Scény ukazují stejné kódy, při změně polohy stopy se přesunul také detailní záběr. Karty osob a nástroje mají stejný výchozí spis i nastavení jako před změnou rozhraní. Snímky verdiktů jsou v samostatné sekci se spoilery.

## Co prokazuje otisk

![Karta vzorku, čitelné znaky a výsledky na kartách osob](images/ls3-lab2.jpg)

Vlevo je připravený otisk ze štítku nebo pouzdra, vpravo jsou záznamy získané hráčem. U každé osoby lze provést vlastní porovnání. Výsledek se dá otevřít znovu tlačítkem Review. Pozdější vrácení a předání předmětu může případ obrátit. V čase útoku ho mohl mít někdo jiný.

[Stejný vzorek před změnou](images/old-ls3-lab2.jpg) · [Krev](images/ls3-lab1.jpg) · [Portréty](images/ls3-vyslech.jpg) · [Přehled osob](images/ls3-podezreli.jpg) · [Přílohy](images/ls3-step02.jpg) · [Velké písmo v 720p](images/ls3-lg-lab2.jpg)

| Výbava na dosah | Kniha a záznamy |
|---|---|
| ![Rozložená výbava](images/ls3-inventory.jpg) | ![Deník](images/ls3-dukazy.jpg) |
| ![Nasazený štětec](images/ls3-tool3.jpg) | ![Tři kroky závěrečného protokolu](images/ls3-zaver.jpg) |

## Zázemí jednotky

![Pohled do čekárny a na obě tabule](images/hq-08-reverse.jpg)

| Nástěnka s ukázkovým případem | Pult s vybavením |
|---|---|
| ![Korek s fotografiemi a podklady](images/hq-10-cork.jpg) | ![Kufr a spotřební materiál](images/hq-04-kit.jpg) |

**B** zpřístupní vyšetřovací zeď. Vyzkoušej také přímou interakci u pracovní plochy. Na **Space** je příprava výjezdu, v terénu na **Tab** výbava a na **J** spis. Na služebně se obrázek s nápisem Training liší od záznamu uzavřeného spisu.

## Pokoj 104

| Příchod od chodby A | Místo odběru |
|---|---|
| ![Páska u dveří](images/site0-0-tape.jpg) | ![Stopa na skutečném povrchu](images/site0-0-d2.jpg) |
| ![Zaměření stopy](images/film-find.jpg) | ![Porovnání v terénu](images/film-finding.jpg) |

[Souvislý záběr](sluzba.mp4) prochází služebnou, výběrem nemocnice, příjmem, chodbou A a pokojem 104. Po přečtení docházky následuje odběr štětcem, příprava v laboratoři, dvě porovnání, profil a uložení rozehrané směny. Záběr končí návratem na služebnu. Je to reprodukovaný průchod s řízenými vstupy v exportu. Neobsahuje podání obvinění. Záznam 1600 × 900 při 30 snímcích za sekundu slouží k posouzení návaznosti. Rychlost vykreslování se měřila odděleně bez nahrávání. [Technické údaje a kontrolní součet videa](data/video.txt)

## Kontroly a jejich hranice

| Co se měřilo | Výsledek | Podklady |
|---|---|---|
| Windows · balíček c036b2b | 17 souborů. Stažení, CRC a porovnání obsahu se zabaleným zdrojem | [Kontrola](data/windows.txt) |
| Výjezd až do archivu | 17/17 automatických dokončení včetně N223-AD5JS-A. Kontrolní ovladač má přístup k interním datům | [Kódy a skóre](data/technical.json) |
| Ruční volby agenta podle informací pro hráče | Ze čtyř prvních pokusů dvě plně doložená podání a tři prokázaná obvinění. V pátém spisu chybné obvinění | [Podrobně se spoilery](data/hrani.md) |
| Generování | 1 024 kódů přes 16 kombinací, 1 023 odlišných klíčů rozmístění, 48 načtených scén bez chybějících značek | [Scény](data/layout.log) |
| Dřívější spisy | 262/262 historických kódů a 160 případů stálých osob | [Historie](data/qa-nc_v1_codes_test.log) · [Registr](data/qa-nc_v3_registry_test.log) · [Hraniční případy](data/scene-legacy_outcomes.log) |
| Záznamy po restartu | Dva pokusy v archivu, kariéra, pět tahů na tabuli při změně rozlišení | [Archiv](data/archive181.log) · [Kariéra](data/scene-nc_career_test.log) · [Tabule](data/reopen-run.log) |
| Funkce terénní výbavy | 4 různé odběry na každé mapě. Samostatná kontrola fotoaparátu a svítilny. Test nastavuje polohu kamery | [Nemocnice](data/glasskit0-run.log) · [Kaple](data/glasskit3-run.log) · [Třídírna](data/glasskit2-run.log) · [Kino](data/glasskit1-run.log) |
| Čitelnost rozhraní | Stejný uložený případ v obou velikostech. Při přepínání se kontrolovaly i přesahy textu | [1080p](data/screenE2-run.log) · [720p](data/screenE-run.log) · [Rozhraní](data/ui-check.log) |
| Návraty ze čtyř map | 12 cyklů za zhruba tři minuty. Po zahřátí 2 viewporty, 2 hrající zdroje, 1 180 uzlů a 660 prostředků v kanceláři | [Průběh](data/cyclesFinal-run.log) · [Paměť procesu](data/cyclesFinal-rss.csv.gz) |
| Prostorová kontrola | 61 místností, technické úhly, detaily i obtížně čitelné tmavé pohledy | [Průběh](data/roomsFinal-run.log) · [Pohyb u židle po opravě](data/probeFix.log) |
| Výkon | Tři běhy na lokalitu, zvlášť trasa a místo činu. Vyšší průměr sám o sobě nezaručuje stabilní minimum | [Výsledky](vykon.md) · [Podrobná data](data/metrics.json) |

### Původ jednotlivých zkoušek

- 6b6ff3d byl první kandidát. Odtud pocházejí kontroly generátoru, historických scénářů, druhé a třetí varianty míst činu a první vyšetřování.
- d56f625 opravil zablokování u židle. Z tohoto sestavení je prostorová série včetně služebny, restart kresby, průchod kaplí po načtení, doplňkový spis a opakované návraty do kanceláře. Měření paměti se částečně překrývalo s dalšími testy. Stabilní počty prostředků při návratu nemohou vyloučit dlouhodobý únik.
- c036b2b mění uživatelské rozhraní. Z tohoto sestavení jsou první varianta každého místa činu, ověření odběrů, opakování 17 technických případů a výsledné výkonové trasy. První pokusy o technické ověření po změně popisků zastavil test hledající starý text. Upravili jsme hledání na celé nové označení vzorku. Přípravu, porovnání i skóre test stále vyžaduje.

- Z následného pracovního sestavení 1fc9f112 jsou stránky deníku se stálými barvami a měření kliknutí. Z pracovního sestavení 59ffac96 pochází video, nový výjezd, souběh s titulky a druhé ověření 17 technických příběhů včetně archivu. Krátká čísla pracovních sestavení označují začátky SHA-256 souborů PCK. Odkaz na distribuční ZIP nahoře stále vede na dřívější c036b2b.

[Inventář před opravou](images/hud-before.jpg) · [Po opravě](images/hud2arrival.jpg) · [Velké písmo a titulky](images/hud3stack.jpg)

### Co zůstává otevřené

Kontrola nezaručuje správný boční pohled na každý předmět. Většina stop používá podlahy a volné vodorovné plochy nábytku. Obecné přichycení na svislé plochy, kliky a členité textilie zůstává otevřené. Některé cedulky jsou vidět šikmo a v temných rozích je nutné posvítit. Fyzicky provedený Alt+Tab, jiné kombinace DPI, mnohahodinový test, úplná série latencí každého úkonu, druhý úspěšný případ rozhodnutý laboratorním porovnáním, lidská přejímka a měření na RTX 5070 Ti nejsou doložené.
