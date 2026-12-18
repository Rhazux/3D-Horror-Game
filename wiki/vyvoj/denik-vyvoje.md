---
title: Deník vývoje
date: 2026-12-18
tags: [vyvoj, changelog]
aliases: [Changelog, Historie verzí]
---

# Deník vývoje

## 0.19-dev Field 09 · 18. 12. 2026

Přibylo šest modelů textilních stop, posouzení výhledu a slyšitelnosti a srovnání v archivu. Opravena obnova číselných údajů i příprava pomoci N9. Testy byly zopakovány po přerušení. [[overeni-field09|Podrobnosti zkoušek]] [Protokol](overeni-field09.md)

## 0.19-dev Field 08 · 17. 12. 2026

Útržky šesti typů vznikly v Blenderu. Odstranili jsme řazení drobných stop na společnou plochu. Skutečná poloha se ukáže až u nalezeného záznamu. U nových materiálů jsme ověřili přenos barev pod baterkou a stejný pohled po vrácení z rubu. [Protokol](../vyvoj/overeni-field08.md)

## 0.19-dev Field 07 · 17. 12. 2026

Přibyly směny všech postav po odevzdání, záznam na rubu docházky a kontrola předání. Oddělený čtenář stop formuloval 181 odpovědí v 49 průchodech. [Zkoušky a známá omezení](overeni-field07.md) · [Galerie](../../docs/atlas-0.19/field07/README.md)

## 0.19-dev Field 06 · 17. 12. 2026

Kontrolní F5 spustilo v izolaci služebnu. K obrazovému záznamu kina přibyly dvě úplné trasy bez natáčení a ověření sektoru R v třídírně. Všechny tři skončily v archivu. Pro soukromý poslech vznikl list s přesným ohraničením nejasného místa pro oba mixy každého záznamu.

Opravené snímání klíčů prošlo původní nemocniční trasou. Přístupová karta a klíč mají v pravém horním rohu samostatné popisky. Přidaná kontrola cest vyřadila 17 časových konfliktů. Deník přehraje označenou citaci a porovná záznamy kolem půlnoci. Všechny čtyři adresy mají po dvanácti automaticky dokončených případech. [[overeni-field06|Výsledky a omezení]] · [Snímky](../../docs/atlas-0.19/field06/README.md)

## 17. 12. 2026 · 0.19-dev Field 05

Začali jsme zkouškou zablokovaného zápisu. Po chybě při odkládání se původně měnil archiv. Dnes musí pracovní soubor i archiv projít zpětným čtením. Uzavření okna nebo odchod přes pauzu lze při neúspěchu zrušit.

V druhém exportu jsem oddělil rezervaci střepů od skutečné překážky. Všech 48 spisů skončilo v archivu. V jednom dalším grafickém testu proces spadl. Tři opakování bez chyby nestačí k uzavření příčiny.

První kontrola nových směn ukázala, že se po půlnoci ztrácejí platná alibi. Po opravě výpočtu projdou obě verze návratu vozíku. Ze záběru z pokoje 104 vyplynula ještě změna umístění výzvy, aby zůstalo vidět zařízení. Při běžném startu si přehrávač přečte ověřená jména ze štítku i bez zapnutého zvuku. [[overeni-field05|Přesné výsledky a limity]] · [Galerie](../../docs/atlas-0.19/field05/README.md)

## 16. 12. 2026 · 0.19-dev Field 04

**17. 12. 2026 · Doplnění k 20c64cd8.** Na stejném balíčku vznikl záznam celého kina včetně výplaty a výsledku po návratu do archivu. Přímý zvuk určuje čas každého snímku. N218 i dvě dílčí kontroly N216 proběhly bez hlášení Vulkanu. Původní příčina zůstává otevřená. [Galerie výdejny](../../docs/atlas-0.19/field04/index.html#povrchy) ukazuje oba placené povrchy z aktuálního exportu po restartu. [[overeni-field04]]

Po přerušení zůstaly stará data, ZIP a rozepsané podklady zachované. Revize 8bfe732d uzavírá předání Field 03. Nové zdroje 5a07a6da přidaly průkaz, záznamy AP-2, generaci N8 a technické zkoušky. Při prvním grafickém průchodu zařízením skončilo kino 3/3, ale pomlčka v identifikátoru běhu porušila pravidla metadat při zobrazení výplaty. Revize a6830498 používá pro značku přehrané animace otisk ID. Uložené ID, účet a dřívější spisy se nepřevádějí. Na opraveném exportu 04a bylo po návratu z archivu zaúčtováno právě 165 XP a 45 mincí.

[[overeni-field04|Výsledky, neúspěšné pokusy a hranice zkoušek]] · [[stav-0-19]]

V 04a první pokus s placenou přípravou N8 odhalil, že služba rozpoznávala jen staré formulace. Oprava dc8d8b5d páruje dvě přečtené listiny podle čísla spisu. V režimu bez obrazu používá synchronní načítání modelů na vyžádání, protože fond geometrie v RendererDummy nemá vlastní zámek. Vulkan nadále používá původní přednačtení.

Delší zkouška v 04b našla v hlavním souboru osm záznamů, zatímco úplný devátý čekal v dočasné kopii. Revize 20c64cd8 ověří zápis i poslední platnou zálohu. Při načítání smí čekající historie přidat jediný nový výjezd k předchozímu pořadí. Regresní test zahrnuje i starou dočasnou kopii a poškozený hlavní soubor.

<!-- history -->

## Historie · před Field 04

## 0.19-dev Field 03 · 16. 12. 2026

[[vyvoj/stav-0-19|Kde hrát]] · [[hra/navod-pro-hrace|První výjezd]] · [[vyvoj/overeni-field03|Rozsah ověření a vady]] · [[vyvoj/prvni-vecer-field03|Pozorování hráčů]] · [[technika/graphify|Graf]]

Zdroj 574dd133 přinesl dílnu, karty, vlastní pracovní listy a N7. Při kontrole obrazu byl prázdný vnitřek obálky. Oprava kotvení a test viditelné velikosti dopisu prošly. U posuvných dveří je překryv přes styk rámů. Paprsek nyní narazí i přesně na středu.

První balík neobstál u přípravy pro průpis. Zdroj 4307ccdd čte nepodepsanou kancelářskou kopii a odlišuje délku noční směny od chyby hodin. Tentýž scénář nyní prošel. Původní neúspěchy zůstaly v soukromých protokolech. Přibylo 48 průchodů, z toho 16 s platbou i restartem. Při jednom samostatném opakování se chybu pomocného rendereru nepodařilo vyvolat.

<!-- history -->

## Historie · před Field 03

## 16. 12. 2026 · Field 02 High H · otočka v nemocnici

V šesti bězích nemocnice se medián 1% low při otočce změnil z 102,46 na 106,37 FPS a průměr z 132,25 na 131,11 FPS. Ve dvou ze tří dvojic se 1% low zlepšilo. Nejdelší snímek třetího běhu H při otevření deníku v kartotéce trval 14,247 ms. Na celé trase proto neplatí slib stabilních 120 FPS.

V H se středy atlasu měkkých stínů počítají mimo smyčky. Tyč a plechovka při pádu neukládají letící polohu do statického osvětlení. Při posunu ve zvukových smyčkách se neprovádí plná syntéza bloků, které předcházejí cílovému vzorku. [Výsledky všech 24 průchodů](../../docs/atlas-0.19/opaque/README.md) · [[povrchy-field-02|Rozbor a pokračování]]

## 16. 12. 2026 · Field 02 · otočka v chodbě A a kaple

Při 24 průchodech se stejnými herními daty dosáhl pokus D v otočce 133,94 FPS a 106,10 FPS v 1% low. Původní R5 měl v 1% low 106,06 FPS. Kaple dosáhla 125,85 FPS v 1% low při vyšším taktu GPU. Změnu ponecháváme samostatně, protože cíl 120 FPS v kritických úsecích zatím nesplňuje. Dřívější úpravu okluze vyřadilo porovnání hodnot na GPU.

[[vykon-field-02|Výsledky a rozhodnutí]] · [Galerie s grafem](../../docs/atlas-0.19/high-r6/index.html)

## 16. 12. 2026 · 0.19-dev Field 02

Ve Field 01 (`76f373b4`) přibyly případy N6, čtení rubů, poznámky, porovnání, volitelné služby a výstroj. Uložení zachovává čísla značek po průchodu přes JSON. U kina jsme opravili rozpor mezi zrušeným představením a přítomností servisní směny. Doložení správné odpovědi a samotný tip se vyhodnocují zvlášť.

Field 02 (`1f3ac852`) zasadil výstroj do knížky s živým 3D náhledem a přesnou cenou. Vlevo se otáčí model, vpravo se vybírá povrch. Potvrzení ukazuje předmět, povrch a zůstatek. Změna záložky má zvuk listu. Import textury výbavy zůstal bezeztrátový i po otevření 3D editoru. Testovací simulace přerušení odměny funguje pouze v izolovaném editoru.

Zkouška přes tlačítka ověřila nákup za 25 ze 40 mincí. Po restartu bylo k dispozici 15 a svítilna měla povrch Night Shift ve služebně i při výjezdu. Jiný účet koupil dva různé povrchy za 25 a 55 z 80 mincí. Žádné skutečné platby. [Snímky výstroje](../../docs/atlas-0.19/README.md) · [[stav-0-19]] · [[../technika/graphify]]

Na RTX 4060 Laptop jsme na 1080p High porovnali 24 jízd, tři na každé mapě pro obě verze. [Medián 1% low](../../docs/atlas-0.19/performance.md) v nemocnici stoupl ze 113,0 na 114,6 FPS, při samotné otočce klesl ze 104,6 na 101,6. V kapli vyšlo 118,4, ve třídírně 123,9 a v kině 134,8 FPS. Stabilních 120 až 144 FPS zatím hra nedrží. Do výsledků jsme zahrnuli i výkyv 109,86 ms u vstupu do třídírny.

Veřejná verze Ledger 05 High R5 zůstala dostupná. Načtení z GitHubu vrátilo HTTP 200, stejných 26 souborů a SHA-256 archivu `4155aa92117258b6c9cc65cc185c91691872dcfed6a5d60dadcf56aebc3b72f0`. Nové sestavení Field 02 zůstalo místní.

<!-- current-field-02 -->
<!-- history -->

## Historie do 15. 12. 2026

## 0.18-dev Ledger 05 · High R5 · 15. 12. 2026

Při otevření terénního nálezu přebírá kopii spisu fond pracovních vláken. Deník se připraví po stranách. Přehrávač má připravené ovládací prvky už během načítání. Při otočkách v chodbě A se sdílí část výpočtů nepřímého osvětlení beze změny nastavení High.

Při otočce za běhu v chodbě A vyšel průměr 126,7 → 127,0 FPS a 1% low 102,3 → 100,4 FPS. Do 8,33 ms se v R5 vešlo 72,6 % snímků otočky. Stabilních 120–144 FPS se zatím nepodařilo dosáhnout. Při otevření prvního dokumentu v nemocnici se nejdelší snímek změnil z 10,58 na 7,75 ms. V kapli vyšlo 10,22 → 7,72 ms a u přehrávače AP-2 na sesterně 11,34 → 9,45 ms. Jde o mediány tří jízd na každé verzi.

[Windows ZIP](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/0f78794e9fd43f3817e4a9dece07e6fe07f00c31) · [Galerie](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/94cdb59a607dda3029635ffa2030fbaade1a9274) · [Data a postup](../../docs/atlas-0.18/high-r5/README.md)

[[vyvoj/stav-0-18-r5|High R5 · deník a otočka v chodbě]]

## 0.18-dev Ledger 05 · High R4 · 15. 12. 2026

Při otočce v chodbě se změnilo rozhodování o stínech za zdí a o přípravě nepřímého osvětlení při pohybu. V kapli vyvolal skok počítadla hlavně nový směr stínů. Písmo výzvy se nyní připravuje už při čtení úvodního spisu. Zdroj [f042c900d](https://github.com/Rhazux/3D-Horror-Game/tree/f042c900d67e25da190cbaadc19aaccdca9c0c61/tools/engine).

V chodbě A se 1% low změnilo z 100,4 na 104,2 FPS. Při otočce za běhu se průměr změnil z 123,4 na 127,5 FPS a 1% low z 99,9 na 102,2 FPS. Do 8,33 ms se při otočce vešlo 74,8 % snímků. Cíl stabilních 120–144 FPS zůstává otevřený.

V kroku 775 při prvním zaměření dokumentu klesl medián nejdelšího snímku z 10,86 na 7,45 ms. Ve zvlášť měřeném rozkladu se špička změnila z 2 024 na 1 651 položek. Část skoku zůstává, protože záběr potřebuje nové stíny a výzvu k interakci.

[Windows ZIP](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/86041bd23d22dbd7ae071bbee4b181adb9bca0dc) · [Galerie](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/7b05fb30485dcff632dcf323c1effc381774a76b) · [Data a postup](../../docs/atlas-0.18/high-r4/README.md)

[[vyvoj/stav-0-18-r4|High R4 · stíny a otočky]]

## 0.18-dev Ledger 05 · High R3 · 15. 12. 2026

Při otočce v chodbě A se pohybující rekvizita dvakrát dostala mimo polohu, pro kterou byla připravena část osvětlení. Kontrola polohy zůstala zachovaná. Zrychlil se skutečný přepočet, práce se stíny a přesun historie. Zdroj [4b82943b9](https://github.com/Rhazux/3D-Horror-Game/tree/4b82943b9e4ed8ba8857588d565c3a79c29f3a1d/tools/engine).

V chodbě A se 1% low změnilo z 96,7 na 99,3 FPS. Při otočce za běhu se průměr zvýšil z 121,2 na 125,0 FPS a 1% low z 93,1 na 98,0 FPS. Do 8,33 ms se při otočce vešlo 66,5 % snímků. Cíl stabilních 120–144 FPS zůstává otevřený.

Ve starším průchodu kaplí trval snímek 48,308 ms. Hra zrovna zpracovávala chůzi před první interakcí. Při třech nových průchodech trval nejdelší snímek v krocích 755–762 6,948 ms. Původní záznam nestačí k určení přesného místa čekání.

[Windows ZIP](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/f9572706c6575c6e147e06e259b5a7e055b47038) · [Galerie](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/0dcfb4166f1e27c366c895f548b47b2393323467) · [Data a postup](../../docs/atlas-0.18/high-r3/README.md)

[[vyvoj/stav-0-18-r3|High R3 · chodba A a kaple]]

## 0.18-dev Ledger 05 · High R2.1 · 15. 12. 2026

[[stav-0-18-r2|Stav a limity]] · [Windows](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/660812740757d0ba120479968f05a60bb044cc22) · [Měření a limity](../../docs/atlas-0.18/high-r2/README.md)

High R2.1 připravuje část nepřímého světla před posunem světelné mřížky. Při změně polohy předmětu se světlo přepočítá. Měkké stíny mají plný počet vzorků. Herní data jsou totožná s Ledger 05. V chodbě A se průměr změnil z 113,8 na 130,3 FPS a 1% low z 88,7 na 95,3 FPS. Při otočce za běhu dosahuje 1% low 95,2 FPS. Stabilních 120–144 FPS se v nemocnici dosáhnout nepodařilo.

V šesti střídavých jízdách na zahřáté grafice bylo 1% low v chodbě A 86,7 → 93,4 FPS a při otočce 84,1 → 91,9 FPS. Tato měření jsou samostatná. Při průchodu se zapnutými stíny zůstal nejpomalejší úsek pod cílem.

Obě verze prošly na RTX 4060 Laptop třikrát stejnou trasu na každé mapě při 1920 × 1080 High. V dalších třech dvojicích jízd jsme přímo vystřídali obě verze v nemocnici. Zvlášť proběhlo srovnání 24 dvojic záběrů. Po stažení prošla kontrola všech 23 souborů, čtyři automatická vyšetřování s výsledkem 2/2 a archivem, snímek za pohybu, ukládání a zavření při zápisu fotky. Zdroj vykreslování je [`a062a5577`](https://github.com/Rhazux/3D-Horror-Game/tree/a062a5577148c0c5927e48ba894f9da1f918eea3).

## 0.18-dev Ledger 05 · 14. 12. 2026

[[stav-0-18-5|Stav, výsledky a limity]] · [Windows](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/b5d743d5d3a8625646e2a5ea2aca29e0121453d3) · [Galerie](../../docs/atlas-0.18/ledger05/README.md)

Zdroj sestavení je [`6e6fc47c6`](https://github.com/Rhazux/3D-Horror-Game/tree/6e6fc47c6c7bbe1ce2165d2b21e224f9658f796f). U snímků se rozložil přenos z GPU a ukládání běží na pozadí. Při zavírání a odevzdání hra čeká na potřebné zápisy. Špička u spouště klesla v mediánu z 18,00 na 8,46 ms. Úpravy atlasu stínů, mřížky SDFGI a pauzy pomohly zejména sesterně. V chodbě A se nejpomalejší procento zhoršilo, stabilních 120 FPS není dosaženo.

Tři páry měření ve čtyřech budovách a na služebně, 24 dvojic záběrů a čtyři automatická přehrání s archivem. Po souběžné údržbě Gitu jsme zopakovali celé první kolo obou verzí a druhou dvojici nemocnice. Původní běhy jsou dostupné odděleně.

<!-- history -->

## Historie · Ledger 04 · 14. 12. 2026

[[stav-0-18|Předání, galerie a výsledky]] · [Přehled požadavků a kontrol](../../docs/atlas-0.18/prehled.md). Výchozí main zaostávala o 14 změn. Po kontrole historie jsme ji posunuli na d846561, který drží stejný strom src jako vydaná I. Při prvním samostatném pokusu v kině měl testovací agent správné dvě odpovědi, ale doložil jen jednu. Při hledání také zápolil se sousedními stopami.

Ledger 01 (b7a0950) zavedl výběr Q a přílohy podle tvrzení, chráněný odchod a nový postup ukládání. Ledger 02 (537c249) přidal spisy V5, kontrolu dosažitelných stanovišť, tři režimy čtení, povrchy, zařízení a prostorový dozvuk. První kontrola ještě nechávala sedm vedlejších podkladů bez sebrání. V opakování opraveného umístění i ovladače byly k dosažení. V nové sadě se prošlo 55 spisů a 150 hodnocených odpovědí.

Ledger 03 (41385b0) doplnil [tabule a skříňku](../../docs/atlas-0.18/sluzebna.md). Původní reprodukce na výjezdu nahradily snímky z aktuálních míst bez ruky a HUD. Zkušební případ N215 byl znovu natočen včetně zvuku a archivu. Bezobrazový ovladač umí pomocí --serial-kit oddělit test výběru a ukládání od souběžného načítání modelů. Tento přepínač se týká pouze testu resume.gd.

Ledger 04 (50f4973) odstraňuje druhou korekci zápěstí při kontaktu. V [kontrole odběrů](../../docs/atlas-0.18/odbery.md) jsou průběhy souřadnic ze dvou verzí. Po úpravě se měřila také asistovaná výměna nástrojů a režim se sníženým pohybem.

[Nezávislost pozorování](../../docs/atlas-0.18/playtest.md) · [Vývoj obrazu](../../docs/atlas-0.18/vytvarno.md) · [Meze ověření](../../docs/atlas-0.18/meze.md).

### Starší záznamy

## 13.–14. 12. 2026 · Spisy V4 a první samostatná vyšetřování

[[stav-0-17|0.17-dev]] pokračuje z uložené 0.16.2. Po opravě polohy úvodních textů a kontrole barevných záložek jsem oddělil výběr nových spisů od přehrávání historických kódů. Kontrola 10 000 kombinací ukázala dva opakované podpisy, proto se při novém výjezdu zohledňuje i nedávná historie. Do Blenderu přibyla sada nábytku a pracovišť. Kontrola dveří v kroku 1° odhalila další kontakty u těsnění. Po úpravě pohybu čepu a výšky pásky prošla i rozšířená zkouška.

První samostatné hry ukázaly rozpor v docházce i problém s přikládáním dokladů. Upravené znění počítá také s pochůzkami. Vznikla zkratka k plánu a přesnější informace o klíčích. Dva z osmi prvních protokolů agentů byly celé doložené. Všechny jejich kódy prošly závěrečnou technickou kontrolou, z níž nelze odvodit úspěch nových hráčů.

[Windows](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/a09ff830407ef81e1347dd9d3371b8e1bd7ebf44) prošel zpětným stažením, ověřením souborů, startem a obnovou obrazu. Dvě samostatné zkoušky před úpravou a po ní sledovaly vždy 32 návratů do kanceláře v jednom procesu. Po prvním měření jsem přesunul kompresi fotografie na pracovní vlákno a nechal připravit přístroj před prvním otevřením příručky. [Měření](../../docs/atlas-0.17/vykon.md) porovnává třicet jízd a zachovává i pomalé snímky. [Galerie](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/2aeeaff52b14e3ee4cd2382456776a1bba30384f) obsahuje srovnání, důkazy i video s herním zvukem.

## 13. 12. 2026 · uzavření měření 0.16.2

[[stav-0-16-2|Před přechodem na 0.17]] jsem zopakoval překrytí v třídírně a ověřil rozložení se zvukovými titulky na všech čtyřech adresách. V kartotéce zůstává v datech snímek 137,8 ms. Medián 1% low nemocnice je po třech spuštěních 77,3 FPS. Jeden první běh s 88 FPS vystihoval jen část problému.

## 13. 12. 2026 · 0.16.2-dev

Při prvním průchodu kaplí se podařilo zopakovat zablokování u židle i po obnovení uložené pozice. Oprava opakuje pohyb s menší rezervou pouze po sérii kontaktů s podlahou. Hráč odešel, odevzdal protokol a zkontroloval archiv. Opravený balíček d56f625 prošel znovu 17 technickými případy a kontrolou souborů po stažení.

Druhá úprava 0.16.2-dev přidala nový dvousloupcový pohled na laboratorní stopy a karty, kontrastnější knihu a protokol, jednotné portréty osob a rychlou volbu výbavy. Při kontrole 720p s velkým písmem se lámaly názvy filtrů. Po úpravě se zalamuje celá volba. Technická zkouška původně hledala jen kód vzorku. Po rozšíření popisku o druh stopy bylo nutné změnit hledaný text. Požadavek na výběr vzorku i porovnání zůstal stejný. Na balíčku c036b2b prošlo všech 17 scénářů. V samostatném pátém spisu jsem chybně vyvodil totožnost z otisku a neúplné knihy výdeje. Poučení a záznamy jsou v [rozboru se spoilery](../../docs/atlas-0.16.2/data/hrani.md).

[[vyvoj/stav-0-16-2|Místo nálezu a noční služba]] · Zrušeny společné podložky v terénu. Volné plochy na stole se rezervují před přidáním dekorací. Po první obrazové kontrole jsme přesunuli značky dvou stolních stop z podlahy na stejný kus nábytku. V laboratoři lze porovnat otisk z mosazného štítku s indexem pracovníků. Na korku jsme vedli provázky po okrajích textu. Blender obsahuje 19 nových editovatelných sestav. Ověření zahrnuje 17 technických vyšetřování, 48 scén a tři měření tras v obou verzích. Podrobnosti jsou v [[technika/vykon|měření]] a [galerii](../../docs/atlas-0.16.2/README.md).

## 13. 12. 2026 · 0.16.1-dev

[[vyvoj/stav-0-16-1|Dveře, dosah a plynulost]] · V kapli 4/4 průchodů a 32/32 shod výzvy s dosahem. Připravené filtry a postupné otevření spisu i magnetofonu. V nemocnici klesl nejdelší snímek při E z 26,7 na 12,4 ms.

## 2026-12-13 · 0.16-dev

[[stav-0-16|Noční služba]] přidává 27 modelů z Blenderu, spisy a archivní fotografie na nástěnce, kresbu uloženou podle pokusu a výjezdy k označenému místu nálezu. V nemocnici se při samostatném průchodu minuly dvě kazety na stole sesterny. Na druhém stupni nápovědy je proto skutečný nábytek i část místnosti. Deník a verdikt nyní používají stejné počítadlo. V kině a třídírně jsme opravili rekonstrukci převzetí klíče, která chybně předpokládala odpolední vznik otisku.

[Galerie](../../docs/atlas-0.16/README.md) · [Výkon](../../docs/atlas-0.16/vykon.md) · [Měření a testy](../../docs/atlas-0.16/data/)

## 2026-12-13 · 0.15.4-dev

[[stav-0-15-4|Výkon, světlo a čtyři vyšetřování]] · [Galerie](../../docs/atlas-0.15.4/README.md) · [Výsledky](../../docs/atlas-0.15.4/vykon.md)

Přehrávač AP-2 se připravuje už při zvedání. Menší dávky geometrie pomohly na třech mapách za cenu delšího načtení. V sesterně zmizely v měřených jízdách snímky nad 33 ms. První protokoly měly 9/12 odpovědí doložených, po třech opravách 12/12.

## 2026-12-12 · 0.15.3-dev

V [[stav-0-15-3|0.15.3]] jsme změnili způsob, jakým hráč dosáhne na stopu. U krve na podlaze dříve stačilo, že špička na obraze překrývá stopu, i když prostorově chybělo 59,3 cm. Teď se nejdřív sníží pohled a vpřed se posune rameno. Při otočení během přiblížení se nález předčasně nezapíše. Změnu ukazuje [film z vyšetřovny](../../docs/atlas-0.15.3/prace-v-nemocnici.mp4).

Pracovní Windows export jsem prošel podle viditelných stop a po návratu otevřel uzavřený případ v archivu. Finální ZIP prošel 17 technickými případy. Při jednom dřívějším ukončení testu deníku zůstala v paměti zvuková smyčka kaple. Při posledním opakování se hlášení neobjevilo. [Kontroly a jejich omezení](../../docs/atlas-0.15.3/README.md)

## 2026-12-12 · 0.15.2-dev

V [[stav-0-15-2|0.15.2]] jsme opravili směr rukávu podle předloktí na 3D modelu. Po první změně úchopů zůstávalo zápěstí zalomené, protože se manžeta stáčela zvlášť. Teď se při míření nejdřív otočí ruka společně s předmětem. Baterka si přitom drží směr kuželu. Při čtení spisu, zvednutí telefonu a stisku pinzety má každý prst svou polohu. [Porovnání s předchozí verzí](../../docs/atlas-0.15.2/README.md) ukazuje stejnou recepci a stejné nástroje.

## 2026-12-12 · 0.15.1-dev

V [[stav-0-15-1|0.15.1]] má hráč při zamíření název konkrétního spisu a informaci o dosahu. V J lze navázat přímo dalším porovnáním a vyzkoušet znak na profilech. Samostatné hraní vedlo k opravě dosahu přes sklo, k oddělení otisku od okamžiku předání klíče a k jednorázovému použití kódu při přímém startu. V kině jsou širší dveře a ústředna hledá volný úsek zdi i mimo plnou místnost. V nemocnici se vrátil správný popis místa. Karta svědka už netvrdí, že dvoje vzdálené dveře ústí do stejného rohu.

**Přejímka** proběhla na rozbaleném staženém balíčku. Automatický řešič prošel všech 17 technických případů. Oba další agentní průchody proběhly bez přístupu k řešení. V kapli byly podložené 3 ze 3 odpovědí a v kině 2 ze 2. Oba agenti znovu otevřeli zprávu v archivu. [Film, detaily i přetrvávající potíže s orientací](../../docs/atlas-0.15.1/prvni-hrani.md)

Při měření jsme oddělili výpočet trasy od hraní. Záznamy obsahují všechny intervaly, včetně nejpomalejších interakcí. Na RTX 4060 Laptop se stabilních 120 FPS dosáhnout nepodařilo. Zůstávají diagnostická hlášení fyziky v nemocnici, vykreslování kaple při pevných 20 FPS a uvolnění prostředků při ukončení přímého startu. [Reprodukce a telemetrie](../../docs/atlas-0.15.1/vykon.md) · [Galerie výbavy](../../docs/atlas-0.15.1/README.md)

## 2026-12-12 · 0.15.0-dev

Hráč může mít baterku v první kapse, kolečkem vybírat nástroje a pod Tab prohlédnout celou výbavu. Pohyb ruky teď odpovídá perspektivě hráče. Odběr na Beginner přímo připraví správný nástroj. Deník propojuje porovnanou stopu, konkrétní profily a záznamy přiložené k obvinění. První samostatné agentní hraní kina ukázalo, že správné jméno a předmět ještě nezaručí úplný důkazní spis. Podle toho jsme doplnili zpětnou vazbu v návrhu protokolu. [[stav-0-15|Vyšetřování, přílohy a záznam prvního hraní]]

Na RTX 4060 Laptop jsme ověřili nový renderer pro světla a přípravu prvního dokumentu při načítání. Změny jsme srovnali v obou pořadích a obraz prověřili také při pohybu, otevření dveří a blesku. [Popis, trasy a měření](../../docs/atlas-0.14.4.8/README.md)

## 2026-12-12 · 0.14.4.7-dev

Ve Windows exportu jsme porovnali pomalé snímky při dvojité otočce, záblesku a chůzi kolem recepce. Galerie zachycuje obě verze v šesti odpovídajících pohledech. [[stav-0-14-4-7|Výsledky, změny a ověření hry]]

## 2026-12-12 · 0.14.4.6-dev

U recepce jsme změřili cenu měkkých stínů, rozdělili statické stínové sítě a zapojili plné stěny nábytku do zakrývání vzdálenější geometrie. První dvojice průchodů nemocnicí dosáhla 1% low 74,8 → 78,7 FPS. [[stav-0-14-4-6|Oba průchody nemocnicí, čtyři mapy a kontrola obrazu]]

## 2026-12-11 · 0.14.4.5-dev

Při náběhu mapy se sdružují neprůhledné statické plochy se stejnou odezvou na světlo. Rovné, osově orientované texturované plochy používají původní textury s předpočítanými souřadnicemi. Sdílená síť pro stíny uchovává vrcholy siluety. Godot při sestavení přeuspořádá indexy pro opakované využití vrcholů na grafice. V nemocnici se navíc pro pevné měsíční světlo vynechají zastíněné předměty, jejichž celý průmět bezpečně zakrývá pevná střecha. Baterka a místní světla dál používají jejich stíny. Výkon a 1% low jsou změřené na všech čtyřech mapách v exportu pro Windows. [[stav-0-14-4-5|Výsledky a kontrola vzhledu]]

## 2026-12-11 · 0.14.4.4-dev

Terminál i přehrávač mají prostorové tělo a obě ruce při práci drží boční úchyty. Baterka, dokumenty, klíč, fotoaparát i telefon sdílejí kůži a rukáv s odběrovými nástroji. Upravili jsme umístění nábytku ve třech doložených případech. Všech 17 automatických průchodů finálního balíčku získalo plný počet bodů. Výkon závisí na mapě a nesplnil cílových stabilních 120 FPS.

[[stav-0-14-4-4|Celé ověření a výkon podle mapy]] · [Galerie](../../docs/atlas-0.14.4.4/README.md)

## 2026-12-11 · 0.14.4.3-dev

[[stav-0-14-4-3|Skutečné 3D ruce]] · [Srovnání a video](../../docs/atlas-0.14.4.3/README.md)

Každý prst se při zvednutí a použití nástroje ohýbá ve třech kloubech. Obě ruce terminálu se sevřou kolem bočních držadel. Záznam ověřil pohyb jednotlivých článků i jediný zápis za odběr. Na kontrolní trase kleslo průměrné FPS přibližně o 2,4 %.

## 2026-12-11 · 0.14.4.2-dev

[[stav-0-14-4-2|Odběry, dosednutí nábytku a spáry oken]] · [Galerie, šest videí a zvuk nemocnice](../../docs/atlas-0.14.4.2/README.md)

Na čtyřech mapách prošlo všech 16 kombinací a další případ v kině. Odběry chrání společný zámek proti druhému stisku. U průchodů jsme ověřili dráhu dveří a zopakovali měření po sloučení geometrie. Nově se odkládá tvorba části povrchových detailů. Výsledky dvou tras jsou v zápisu včetně pomalejších běhů.

## 2026-12-11 · 0.14.4.1-dev

[[stav-0-14-4-1|Úchop, terminál a kontrola průchodů]] · [Osm dvojic snímků](../../docs/atlas-0.14.4.1/README.md). V nemocnici mají sudy i květináč víc prostoru.

## 2026-12-11 · návrat do knihy ve verzi 0.14.4-dev

[[stav-0-14-4|Ovládání, cvičení a ověření]] · [Snímky Windows](../../docs/atlas-0.14.4/README.md). Laboratoř i protokol mají vlastní návrat do knihy. AP-2 umožňuje zastavit změnu obrazu a zapsat časy z obou pásek.

## 2026-12-10 · stažený Windows 0.14.3.7-dev

[[prejimka-v0-14-3-7|Ověření exportu b276e55]]. 17 technických vyšetřování, 19 kontrol po stažení, navíc samostatné testy obou pomůcek a důvodů návštěvy. Digitální stopa doložila deset zvukových událostí. [Osm průchodů](../../docs/atlas-0.14.3/VYKON.md) ukázalo zhoršení ve druhé sérii, cíl 120 FPS zůstává otevřený. Offline fotografie a zvuk mají vlastní archiv se 141 soubory.

## 2026-12-10 · kaple a dvě pomůcky pro drobné stopy

V kapli N413-JN2GJ-A (Q) testující agent podle obrazovky podložil všechny tři odpovědi. Celkem čtyři podané protokoly a čtyři ověření v archivu. Ve verzi 0.14.3.7 (V) se u šňůrky připraví pinzeta a u vláken lepicí páska. První export neprošel kontrolou typu v GDScriptu. Po explicitním určení typu prošla opravená kopie [kontrolou obou nástrojů](../../docs/atlas-0.14.3/PRUCHODY.md#technická-kontrola-nástrojů-ve-windows--n413-aaedm-a).

## 2026-12-10 · návštěvy v kapli a v kině

Při čtení kartotéky v kapli se u dispečera objevil text o vracení filmových kotoučů. Pole důvodů návštěvy používalo jiné pořadí než výběr míst. Verze 0.14.3.6 používá stálý identifikátor budovy. Ověřeno 80 kombinací osob a budov. Změnilo se 38 popisů. [Kontrolní součty 17 spisů](../../docs/atlas-0.14.3/data/shoda-spisu.csv) před a po opravě se shodují po vynechání popisu návštěvy a jeho doslovného zopakování ve výpovědi. Zůstávají stejné osoby, stopy, alibi i vyhodnocení.

## 2026-12-10 · ověření staženého sestavení a0204f4

[[prejimka-v0-14-3-5|Windows 0.14.3.5-dev]]. V technické matici 47/47 podložených odpovědí. Dalších 19 kontrol po stažení. Opakovaný audit dveří a oken skončil bez závad. Špička prvního pádu za zdí −12,9 dBFS.

## 2026-12-10 · projekční kabina při přímém světle

V R kontrola kolize neviděla tenkou nástěnku. Místní meziverze S (0.14.3.4) vyhradila místo pro oba směry montáže. V T (0.14.3.5) regulace světla reaguje i na vzdálenost od tabulky. [Srovnání v kině a na poště](../../docs/atlas-0.14.3/PRUCHODY.md#kontrola-ze-stejných-míst--samostatná-technická-zkouška). Kamera se při kontrole posunula také o 42 cm do strany.

## 2026-12-10 · archiv třídírny a kontrola stažené hry

[[prejimka-v0-14-3-3|Stažená verze 0.14.3.3-dev]] prošla 19 kontrolami. V dřívějším N agent podle obrazovky opravil původní podezření po porovnání dvou časů. V archivu ověřil 3/3 s doklady a 145 XP. [Průchod včetně snímků](../../docs/atlas-0.14.3/PRUCHODY.md). Přímá kontrola snímku v kině odhalila překryv cedulky tenkou nástěnkou.

## 2026-12-10 · průchod přes příjem zboží

V N313-K6DSZ-A hráč obešel regál úzkou mezerou. Rozmístění nově chrání trasu od středu místnosti k prahu a ponechá místo před cedulkou. [Porovnání pěti spisů](../../docs/atlas-0.14.3/data/pruchody-regaly.csv) zaznamenává 18 přístupů, z toho v R 16 přímých a dva mírně ze strany. Přesun se týká regálů bez stop. Generátor důkazů ani uložené pozice jsme neupravovali.

## 2026-12-10 · 0.14.3.2-dev, bouřka a průchody

[[zvuky-a-hudba|Déšť a vítr od konkrétních oken, hrom při čtení spisu, nahrané zářivky]]. [Poslech](../../docs/atlas-0.14.3/zvuk/POSLECH.html). V třídírně při samostatném hraní zůstávala přes malou tabulku Goods Reception starší směrovka. Původní šipka se na třech rozšířených adresách už nepřidává. Samostatné kontroly vstupních tabulek a načasování hromu prošly na čtyřech mapách.

## Kino Greywick · první samostatný pokus

[Průchod N213-CLMUB-A](../../docs/atlas-0.14.3/PRUCHODY.md) ve Windows K skončil 3/3 s podklady. V archivu se znovu zobrazilo 12 nálezů a 10 příloh. Opravu zakryté cedulky jsme porovnali ve stejném spisu v K a P. [[prejimka-v0-14-3-1|Windows ZIP 0.14.3.1-dev]]

## 2026-12-10 · 0.14.3.1-dev, zvuk za dveřmi

[[zvuky-a-hudba|Původ nahrávek a měření]] · [Přímé srovnání](../../docs/atlas-0.14.3/zvuk/POSLECH.html). Nově hrají nahrané dopady, panty, kroky a šepot. Povrch běhounu v kině se liší od dřeva po stranách. Vedle dveří se po rozmístění nábytku kontroluje, zda se před tabulku nedostal vysoký regál.

## 2026-12-10 · Windows K, 0.14.3-dev

[[prejimka-v0-14-3|Výsledky a ověřený ZIP]], [75 snímků](../../docs/atlas-0.14.3/README.md), [technické kontroly](../../docs/atlas-0.14.3/data/matice.csv) a [průchody agenta](../../docs/atlas-0.14.3/PRUCHODY.md). Opravené protokoly, AP-2, čitelnost, počty a archiv. Výkonnostní cíl zůstává otevřený.

## 2026-12-10 · AP-2 a závěrečný protokol

[[stav-0-14-3|X zavírá přehrávač, odpovědi a přílohy mají vlastní kroky]]. [Obrazová kontrola](../../docs/atlas-0.14.3/README.md) zachycuje export s velkým písmem.

## 2026-12-10 · 0.14.3-dev · od nálezu k odevzdání

[[stav-0-14-3|Záznam změn, původní čtyři případy a oddělené testy]] · [Praktické zaučení](../../docs/atlas-0.14.3/README.md)

## 2026-12-10 · Windows 0.14.2-dev

Hra 80dc0b6, distribuce 2975274. [Ověření a otevřené body](../technika/prejimka-v0-14-2.md). U všech 61 místností jsou oba směry kamery i celkové nasvícení. Dlouhé trasy a původní stereo zvuk jsou v [atlasu](../../docs/atlas-0.14.2/README.md).

Nejnovější nahoře. Podrobná tabulka verzí je i v [docs/06-implementace.md](../../docs/06-implementace.md).


## 2026-12-10 · 0.14.2-dev · kontrolní světlo, terminál a odrazy

[Průběh a konkrétní opravy](stav-0-14-2.md) · [Oprava vykreslovače](../../tools/engine/README.md). Výchozí větev a ověřený balíček 0.14.1 zůstávají beze změny.

## 2026-12-10 · 0.14.2-dev · interiéry a měření

[Stav vývoje](stav-0-14-2.md) zachycuje změny architektury vedlejších prostor, původní audit, opakování technických tras a omezení měření.

## 2026-12-10 · 0.14.1-dev · návrat do budov

- Z ověřeného předání Opuse vznikla větev `development/astra-0.14.1`. Starší export a historii lze stále otevřít. Zdroje současné hry jsou na `22e21f7`. [Windows a stav](stav-0-14-1.md).
- Zavřená křídla B se po obnovení chybně otevírala. Záznam výslovného zavření má proto přednost před výchozím průchodem. Opraveno dosednutí u operačního traktu, vstupu, předsíně kaple a skříňky. U lomených oken se sklo i déšť řídí tvarem ostění.
- Po vyhrazení prostoru pro stopy se doplňují místní pracoviště. V obraze z rampy byla odhalena venkovní plocha uvnitř budovy. Její výchozí poloha se nyní řídí skutečným obvodem. Starší pokus byl nahrazen novým balíkem a znovu se pořídily pohledy i měření.
- Opraven návrat fokusu z odjezdu, přechod při ukončování rozehraného případu, ozvěna, dopad a poloha předmětu. Ovladač přejímky už nevolá zrušený průchod Night Shift a vyhodnocuje současné řádky osob.
- [Přejímka](../technika/prejimka-v0-14-1.md) dokumentuje 16 současných průchodů, pět doplňkových a kontrolu starého příznaku. [Atlas](../../docs/atlas-0.14.1/README.md) obsahuje i neupravené diagnostické pohledy. [Výkon](../../docs/atlas-0.14.1/VYKON.md) uvádí časy jednotlivých snímků i omezení porovnání.

## 2026-12-09 · 0.14.0-dev: výjezdový rozkaz, Continue Case, jedna temná atmosféra

- **Výjezdový rozkaz** na pravé tabuli služebny: okrová složka se dvěma listy, čtyři velké barevné karty obtížnosti (zelená, modrá, okrová, tmavě červená), vybraná karta má barevný okraj, tónované pozadí a text „✓ SELECTED“, fokus klávesnice je samostatný tmavý rámeček. Detail vpravo popisuje pravidla generátoru v3 (lidé, čas, místo, postup, vedení, výbava) bez spoilerů a bez slibů délky. Souhrn před odjezdem, přepínače *Subtitles* a *Large text*, jediný *Depart* (dvojklik nezaloží dva spisy).
- **Continue Case** je přímo na tabuli adres s kódem spisu i v Esc menu služebny. Ověřeno na Windows reálnou myší a klávesnicí: spis → Save & Return → služebna → Continue Case → stejný spis, i po ukončení a novém spuštění hry. Nový odjezd rozehraný spis odloží do archivu; když archiv nejde zapsat, nic se nenahradí.
- **Esc o úroveň zpět**: rozkaz → adresy → místnost; Nastavení z menu → menu. Mezerník na tabuli stiskne zaostřený ovládací prvek, tabuli nezavře.
- **Esc menu** ve spisu i ve služebně v papírovém vzhledu složky.
- **J**: bez interního ID osoby, Case Overview ukazuje *To establish* a *Current lead*, Final Report vypisuje, co ještě chybí. Hlášené „kliknutí funguje až po kliknutí na titulek“: diagnostická sonda na Windows ukázala, že kliknutí v pravé horní části obrazovky vůbec nedorazila do okna hry (systém hlásil odchod myši z okna, přestože kurzor byl uvnitř). Po posunutí okna fungovalo první kliknutí na záložku hned. Příčinou bylo neviditelné okno jiné aplikace během dálkového ovládání, ne hra. Navíc hra po uvolnění kurzoru posune ukazatel o pixel zpět, aby Windows spolehlivě ohlásil vstup myši do okna.
- **Herní režimy zrušeny.** Všechny čtyři mapy a obtížnosti mají jednu temnou atmosféru: tlumená a vadná svítidla s nepravidelným problikáváním, mrtvá svítidla mimo záznamy, nižší okolní světlo, baterka má význam. Prostorové zvuky (potrubí, konstrukce, vadné zářivky, dveře, jednotlivé kroky, šepot) se střídají ve fázích klidu a napětí, mají více variant a přicházejí z věrohodných míst za zdmi a dveřmi. Ozvěny příběhu vycházejí jen z oběti a místa nálezu. Viz [Jednotná hororová atmosféra](../systemy/atmosfera.md).

## 2026-12-09 · 0.14.0-dev: stálí lidé, charakteristiky a vyšetřování přes J

Nové spisy používají pravidla v3: dvacet stálých lidí z registru, šest charakteristik A–F a šestnáct premis pro čtyři budovy. Ve spisu je aktivních 6, 8, 12 nebo 20 lidí; ostatní jsou na stránce People šedě v části *Not involved in this case*. Stopu charakteristiky hráč vyfotí, odebere nebo otočí a porovná s referencí v příručce. Do filtru profilu ji zařadí sám; nesoulad je hypotéza, ne vyloučení. Vina se dokládá záznamem, který stopu spojuje s útokem, a strukturou spisu (klíč, hodiny, kopie, svědek, krev).

Esc v budově nabízí Resume, Settings, Save & Return to Office, Credits a Quit to Desktop. Staré hlavní menu není z hry dosažitelné. Výpovědi a doplňující otázky jsou v zařízení na J. Staré spisy mají označení Legacy Case. [Stav práce](stav-0-14.md) · [Registr osob](../systemy/registr-osob-a-charakteristiky.md) · [Premisy](../systemy/premisy-a-struktury.md)

## 2026-12-09 · Čtyři uzavřené případy a projekt v Graphify

Ve finálním Windows ZIPu se po restartu otevřely čtyři vlastní archivní zprávy. Nemocnice N112-NTHHV-A a kaple N422-HAQZC-A měly po dvou správně doložených odpovědích, třídírna N332-CQKGB-A a kino N242-JL3QW-A po čtyřech. Samostatná technická zkouška pokryla čtyři mapy, čtyři obtížnosti a oba režimy s výsledkem 101 ze 101. Výběr na fyzické tabuli prošel všemi 32 kombinacemi.

Dvojí návrat do hlavní nabídky během stmívání mohl odpojit rozestavěnou scénu nemocnice. Hra nyní vyřídí jeden přechod a ukončí práci na odpojené scéně. Ve třech opakováních se nabídka otevřela vždy jednou a proces skončil s kódem 0. Při ukončení některých automatických kontrol Godot hlásil neuvolněné prostředky.

Místní Graphify propojuje verzované scény, skripty, modely, média a výsledky. Při další úpravě se používá pro vyhledání podkladů a aktualizuje se se změnou. [Postup pro Graphify](../technika/graphify.md) · [Galerie případů se spoilery](../../docs/atlas-0.13.5/hrani-spoilery/README.md) · [Přejímka a stažení](../technika/prejimka-v0-13-5.md)

## 2026-12-09 · Dvě nástěnky pro přípravu výjezdu

Vlevo na kovovém stojanu jsou čtyři korkem podložené fotografie, vpravo na stěně výjezdový rozkaz. Space přiblíží fotografie, E obslouží přímo tu nástěnku, u které hráč stojí. Sponu výběru zastupuje čitelné razítko. Při změně adresy zůstává obtížnost a režim, seznam výbavy přebírá skutečný stav kufru. Karta třídírny ukazuje adresní přihrádky. Fotografie pro načítání třídírny zůstává širokým pohledem přes zpracování zásilek. Původní recepce a její dveře jsou součástí aktuálního vyšetřování.

Čisté měření na RTX 4060 Laptop na baterii při 1080p High dalo v nemocnici 76,8–77,9 FPS. První snímek po stisku mezerníku se vykreslil za 4,2–6,3 ms. Přiblížení kamery má vlastní změřenou délku. [Fotografie a záznam ze hry](../../docs/atlas-0.13.5/README.md) · [Jednotlivé snímky a metodika](../../docs/atlas-0.13.5/VYKON.md) · [Dohraný nemocniční spis se spoilery](../../docs/atlas-0.13.5/hrani-spoilery/README.md)

## 2026-12-09 · Windows sestavení 0.13.5-dev

Ve služebně se mezerníkem přibližuje skutečná plánovací tabule. Na výdejním pultě je otevřený kufr, vlevo kartotéka a pracovní kniha. Pro tabuli používá hra jediný obraz v prostoru i při kliknutí. Kniha a katalog znovu využívají už sestavené rozhraní. Čtyři fotografie se připravují asynchronně. V případu se používá poslední platná stránka deníku a první zvuk dveří již má připravený zdroj. Služebna i adresy uchovávají importované modely po dobu scény a opakované kusy sdílejí kolizní tvary přesně stejné velikosti.

Testovací ovladač prošel 32 spisů pomocí kolizní navigace a výběru odpovědí ze získaných podkladů. Všech 101 otázek dostalo úplně doloženou odpověď. Každý pokus se vrátil k vlastnímu výsledku v archivu. Tato metoda používá interní polohy. Herní kontroly pouze podle obrazu mají samostatný protokol. [Galerie](../../docs/atlas-0.13.5/README.md) · [Měření](../../docs/atlas-0.13.5/VYKON.md)

## 2026-12-08 · Windows sestavení 0.13.4-dev

V kapli, třídírně a kině se při výjezdu i obnovení spisu zobrazí současná podoba mapy z původního úhlu. Oprava také řeší oporu dokumentů, vybavení tří pracovišť, prostorový zvuk dveří a první otevření tabule. Na izolovaných profilech prošlo 32 případů se 101 doloženými odpověďmi.

[Windows ZIP](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/distribution/windows-0.13.4-dev/Odlozene-spisy-0.13.4-dev-Windows.zip) · [Obrazový atlas](../../docs/atlas-0.13.4/README.md) · [Výsledky a rozsah ověření](../../docs/atlas-0.13.4/KONTROLY.md)

U složky ve služebním vestibulu třídírny podpírala stará podložka 24 % obalu. Nové umístění využívá 100 % půdorysu. Ve všech pěti návratech do služebny se paměť textur na GPU vrátila na stejnou hodnotu. [Fotografie, záznamy z Windows a naměřené hodnoty](../technika/prejimka-v0-13-4.md).

## 2026-12-08 · Ověřené Windows sestavení 0.13.3-dev

Původní nemocnice sv. Anny zůstává první adresou. V kapli, třídírně a kině jsou zásadní opravy otvorů ve stěnách, průchodů dveří a vybavení pracovišť. Ve služebně mají okna hloubku zdi, výdej otevírá nabídku vybavení a metadata archivu se vejdou na levou stránku. Čtyři adresy, čtyři obtížnosti a oba režimy daly 32 dokončených spisů. U všech 101 požadovaných odpovědí stačily získané přílohy k doložení závěru. Všech 32 výsledků se znovu otevřelo v archivu.

[Stáhnout hru](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/distribution/windows-0.13.3-dev/Odlozene-spisy-0.13.3-dev-Windows.zip) · [Přejímka a známé nedostatky](../technika/prejimka-v0-13-3.md) · [65 srovnání a čtyři videa](../../docs/atlas-0.13.3/README.md)

## 2026-12-08 · Kaple, třídírna, kino a obrazový atlas 0.13.2-dev

Plocha původní nemocnice měří 1 009,5 m². Kaple má 1 048,1 m², třídírna 1 055,4 m² a kino 1 084,0 m². Každá adresa má vlastní vstup a jiné návaznosti vedlejších místností. Hráč projde od plánovací tabule až ke konkrétní listině v hlavním prostoru a může odtud pokračovat do zbytku případu. Světlo používá nemocniční zářivky a baterku. Povrchy zahrnují skenované kamenné zdivo, cihly, dub, beton, kov a textil.

Při testu se upravilo umístění přepážky a zaměstnaneckých skříněk třídírny. Dekorace určené souřadnicemi původní nemocnice se už nevkládají do jiných budov. Měření šířky textu při prvním otevření příručky opravilo nečitelný panel. Na testované obrazovce má nyní 530 × 259 px.

[Obrazový atlas a souhrn](../../docs/atlas-0.13.2/SOUHRN.md) · [65 fotografií a čtyři videa v ZIPu](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/distribution/windows-0.13.2-dev/Odlozene-spisy-0.13.2-dev-Obrazovy-atlas.zip) · [Přesné výsledky a kontrolní součet Windows ZIPu](../../docs/atlas-0.13.2/PROTOKOL.txt)

## 2026-12-08 · Smaltované tabulky vedle nemocničních dveří

Dvanáct hlavních místností původní nemocnice má český název na bílém smaltovaném plechu v černě lakovaném rámečku. Tabulka měří 32 × 11,5 cm a její střed je ve výšce 1,55 m. Černá obruba je široká 5 mm. U dveří do chodby A se orientace změnila z nápisů v nadpraží na malé boční tabulky. Pult recepce a vývěsky na stěnách si zachovaly vlastní označení.

[Tabulka zblízka](../../docs/images/puvodni-nemocnice/pokoj-104-detail.jpg) · [Příchod chodbou](../../docs/images/puvodni-nemocnice/pokoj-104-chodba.jpg) · [Video z Windows exportu](../../docs/images/puvodni-nemocnice/Sluzebna-recepce-chodba-A.mp4)

V nahraném výjezdu N112-557YH-A hráč přešel ze služebny přes recepci k pokoji 104 a otevřel důkaz na vozíku. Samostatné EXE spuštěné z čerstvě rozbaleného ZIPu prošlo stejnou trasu v dalším případu N112-HVSNU-A. ZIP má SHA-256 `c4f548c89bf91ee1eb7b249c736b32b4451a135ec40b204410cdb42701bed4c6`.

Na distribučních datech prošlo všech 32 kombinací adresy, obtížnosti a režimu přes výběr na tabuli, převzetí spisu, záměrně prázdné odevzdání a nové otevření výsledku v archivu. Noční varianty navíc ověřily přepnutí napájení a přečtení uloženého stavu. Samostatnou úlohou zůstává prověřit dosažitelnost všech stop. Při některých rozvrženích generátor ohlásil málo místa nebo nedosažitelné stanoviště. Záznam s vykreslováním při ukončení ohlásil sedm neuvolněných textur a uložil celé video.

## 2026-12-08 · Ověřený start Windows a průchod ze služebny

Vývojové sestavení 0.13.1-dev startuje v okresní spisovně. Mezerník otevírá tabuli se čtyřmi adresami, J příručku a Esc kancelářskou nabídku. V nočním režimu napájí volič u vstupu buď orientační osvětlení, nebo terminál. Stav voliče má vlastní pole v uloženém spisu. Pro výjezd do nemocnice obě volby používají původní 3D nemocnici.

První testovací export při otevření okna zobrazil černou plochu. Skript kanceláře při načítání závisel na ověřovacím skriptu s neplatným typovým výrazem. Běžné spuštění nyní načítá pouze služebnu. Ověřovací ovladač se načte výslovným argumentem na odděleném profilu. Opravené Windows EXE spuštěné bez argumentů vykreslilo služebnu na RTX 4060 Laptop přes Vulkan. Automatizovaný průchod v exportu otevřel na vozíku v chodbě A dokument případu N112-FRG3P-A. Záznam obsahuje 756 po sobě jdoucích snímků při 30 snímcích za sekundu a zvuk hry.

[Spuštěné Windows EXE](../../docs/images/puvodni-nemocnice/Opravena-sluzebna.jpg) · [Nepřerušené video tohoto dřívějšího sestavení](https://github.com/Rhazux/3D-Horror-Game/blob/0aa21bf9634a90c52fed0fd9bbcdfab72f0dc7aa/docs/images/puvodni-nemocnice/Sluzebna-recepce-chodba-A.mp4)

## 2026-12-08 · Z tabule do původní nemocnice

V Godotu 4.7.2 prošel případ `N112-SQB88-A` z výběru adresy přes recepci do chodby A. Test vedl hráče běžnými pohybovými akcemi kolem dřevěného pultu, zamířil na dokument na vozíku a otevřel jej akcí interakce. Nález `soupis` se zapsal do spisu. Druhý případ `N112-DSCZR-A` stejnou cestou zaregistroval jiný důkaz. První běh vykreslovala RTX 4060 Laptop, druhý běžel bez vykreslování. Ověření Windows exportu zůstává samostatným krokem.

[Editor](../../docs/images/puvodni-nemocnice/Godot-editor.jpg) · [Recepce](../../docs/images/puvodni-nemocnice/reception.jpg) · [Chodba A](../../docs/images/puvodni-nemocnice/corridor-a.jpg) · [Otevřený dokument](../../docs/images/puvodni-nemocnice/record.jpg)

## 2026-12-08 · Návrat k původním Odloženým spisům

Vývoj pokračuje z české větve 0.13-beta, revize `cfc6bdb`. Shelved Files je anglický název téže hry. Referencí pro St. Anne’s je skutečný HospitalLevel z původní 3D recepce. Předání další verze vyžaduje průchod z tabule přes dlažbu a kolem pultu do chodby A k důkazu. Toto je záznam výchozího bodu.

## 2026-12-06 (pozdě v noci) – v0.12-beta „důkazy mění průběh“

- **Pravidla v2** (`N…2-…`): každý spis má teorii, obrat a ověření. Otisk na klíči ukáže držitele z výdejky, vrácení klíče teorii zboří, předávací sešit nebo kontrola tabule ji nahradí. Staré kódy `N…1-…` zmrazené a bajtově stejné (262 ověřeno).
- **Dva záznamy** se společnou poznatelnou událostí (ústředna, relé) a otázkou na směr posunu; 53 z 240 spisů, vždy mění závěr.
- **Krev**: přítomnost × čin. **Příběh**: důvody znovuotevření, původní hypotézy, vztahy; opakovaná mapa = jiný případ.
- **Deník**: filtr Nové, přečteno až po otevření, návrat z originálu k osobě, poznámky k laboratoři, tři časy na ose. **Výsledek**: co přílohy dokazují, otázka po otázce.
- **Oddělený profil** `--profil=` / `--data-dir=` pro testy a slepý test; atomický zápis kariéry.
- Všech 16 kombinací prošlo chůzí až po archiv; Windows export změřen proti 0.11 na RTX 4060 Laptop. Viz [testovací protokol v0.12](../technika/testovaci-protokol-v0-12.md), [předání v0.12](predani-v0-12.md).

## 2026-12-06 (noc) – v0.11-beta „mapa, obtížnost a důkazy“

- **Nový případ = mapa → obtížnost** (Začátečník 6, Vyšetřovatel 8, Specialista 12, Expert 20 jmen) na všech 4 mapách. Nový generátor (kódy `N…`): časová osa první, čtyři mechanismy (synchronizace dvou záznamů, číslo předmětu, otisk na přenosném předmětu, krev), převzatá fakta podle obtížnosti. Staré kódy `S…` beze změny.
- **Případ se ukáže až po vstupu** do mapy (úvodní desky, J). Načítání ukazuje jen pavilon.
- **Krev a otisky** ve třech stavech (pozorováno → porovnáno v laboratoři → úsudek hráče), referenční karty, „Otevřít oba podklady“.
- **Deník pro 20 jmen**: filtr, seskupení (oddělení po soupisu, směny po rozpisu), porovnání dvou osob, připnutí podkladu s důvodem, vrácení vyškrtnutých, zachovaná poloha. Časová osa se zdrojem a přesností + vlastní hypotézy.
- **Archivní přehrávač** (posun, rychlost, zápis času, zvuky textem); vylepšení A–B a druhý pult jako odměna.
- **Protokol podle schématu**: *Koho obviňuješ?*, *Čím*, kde/kdy jen pokud nejsou převzaté. Výsledek se souvislostmi a vysvětlením chyb.
- **Kariéra** s odměnou jednou na pokus (`run_id`), dorovnáním po pádu a zálohou profilu.
- Rozmístění stop se mezi novými případy na mapě mění; validátor s kontrolou záměny jmen. Viz [Nové spisy](../systemy/nove-spisy.md), [testovací protokol v0.11](../technika/testovaci-protokol-v0-11.md), [předání v0.11](predani-v0-11.md).

## 2026-12-06 (večer) – v0.10-beta „dohratelná detektivka“

- **Konec hry přepracován**: terminál už neprozradí příběh, jen ukládá koncept protokolu. Odchod venkovními dveřmi s volbou Zůstat / Upravit protokol / Odložit na později / Odevzdat a odejít. Viz [Závěrečný protokol](../systemy/zaverecny-protokol.md).
- **Vyhodnocení po otázkách** ve 4 stavech s konkrétními podklady, rozhodujícími stopami (s místností a úryvkem) a rekonstrukcí. Krev sama osobu nedoloží; alternativní platné kombinace se uznávají.
- **Archiv pokusů**: stejný kód = nový pokus, výsledek se ukládá a jde znovu otevřít; zápis před smazáním pozice.
- **4 pavilony × 2 půdorysy** (generátor v4), 4 nové varianty, poznávací znaky ve 3D, karty obtížností se snímky. Kódy v3 se otevírají beze změny.
- **Hratelnost ověřená chůzí**: playtest už neteleportuje. Našel a opravilo se: dveře, které hráče vtlačily do kouta (teď se otevírají od hráče), půdorys s kaplí sousedící jen přes roh, uličky zablokované lavicemi a křídlem dveří, stopa na podlaze pod krabicí, když chyběla deska, desky bez přístupu. Nová **kontrola průchodnosti** při stavbě mapy.
- Otevřené dveře se po načtení obnoví otevřené (i úhel).
- Wiki: [návod pro hráče](../hra/navod-pro-hrace.md), [rozuzlení (spoiler)](../hra/pribehy-spoiler.md), [testovací protokol](../technika/testovaci-protokol.md), [slepý test](../technika/slepy-test.md), [předání v0.10](predani-v0-10.md).

## 2026-12-06 – plynulost, bohatší místnosti, wiki

- **Sekání vyřešeno u kořene:** fyzika tiká podle obnovovací frekvence displeje, kamera je interpolovaná, shadery a deník se zahřejí za načítací obrazovkou. Viz [Výkon a optimalizace](../technika/vykon.md).
- **Slučování sítí opraveno**: dřív se kvůli výchozí cestě ke kostře neslučovaly sítě vytvořené kódem. Teď ~3× méně objektů na mapě.
- **Automatické rozlišení (FSR 2)** pro slabší PC, nová volba v Nastavení → Obraz.
- **Spisy už nelevitují**: výška desky se čte z trojúhelníků modelu přímo pod stopou a hledá se holá deska (ne vestavěný pořadač nebo hrnek).
- **Bohatší místnosti**: doplňkový nábytek podle role, výzdoba zdí (hodiny, tabule, nástěnky, obrázky, televize), drobnosti na volných stolech, místa před stopami zůstávají volná.
- **Větší mapy**: místnosti 8,25 m místo 7,5 m.
- **Deník**: přehled na stránce Spis (počitadla, místnosti s ● nalezeno / ○ chybí, stav podezřelých) a *Záznam služby* na časové ose.
- **Modely bez děr**: 40 modelů mělo díly naruby a byly z jedné strany průhledné. Opraveno orientací podle objemu.
- Založena tato **wiki** (Obsidian vault).

## 2026-12-09 a 10 – 0.14.0-dev (Opus)

- Výjezdový rozkaz, Continue Case, Esc, J; odstranění Cold Case / Night Shift; jedna temná atmosféra.
- Světla po místnostech ze skutečných svítidel, bouřka za okny (blesk bodovými světly za sklem), prostorové zvuky s okluzí a dozvukem, padající železná tyč, vzácné leknutí, fokus karet obtížnosti.
- Optimalizace bez ztráty kvality, benchmark a A/B cena efektů ve Windows, video s herním zvukem.
- Audit dveří a zárubní na 4 mapách: křídla v zárubních bez průhledných spár, doraz, panty na ose, otevírání bez průniku, venkovní dveře adres ve skutečném otvoru, zatopené schodiště, opona v kině.
- Předáno Astře: [Předání pro Astru](PREDANI-PRO-ASTRU.md).

## 2026-12-05 – v0.9-beta „Odložené spisy“

- Hra jen o případech, nový název, vlastní složka uložených her s přenosem.
- Kožený vyšetřovací deník ve stylu Phasmophobie, spisová složka, čisté menu a načítání bez doplňujících textů.
- Kontrola prolínání map a oprava rostlin, dveří, předmětů v deskách.

## 2026-12-04 – v0.8-beta „Nový případ“

- Generátor a řešič spisů, 6 rodin × 2 varianty, 4 obtížnosti, 4 dispozice.
- Výslechy, místo svědka, laboratorní terminál, archiv a kódy spisů, přístupnost.

## Do v0.7 – pevný příběh

Průzkum nemocnice a případ pokoje 104 (Josef Novák). Popis v [docs/02-game-design.md](../../docs/02-game-design.md).

Related: [Otevřené úkoly](otevrene-ukoly.md)
