---
title: Odložené spisy 0.15 · výbava a vyšetřování
tags: [vyvoj, hratelnost, testovani]
---

# Výbava a vyšetřování

## Windows sestavení 12. prosince

Ve výchozím nastavení jednička vytáhne baterku. Další kapsy obsahují odběrovou tyčinku, štětec, fotoaparát, pinzetu a pásku. F ovládá světlo, Tab otevře přehled a kolečko přepíná nástroje ve stejném pořadí. Vlastní klávesy staršího profilu mají přednost. Ikony vznikly vyfotografováním skutečných modelů v Godotu.

Ruce a nástroje používají perspektivu hráčovy kamery. Baterka osvětluje scénu ze svého předního skla, u zdi se sklopí. U fotoaparátu míří ukazováček na spoušť a u baterky palec na vypínač. Přehled ověření obsahuje i záběry za chůze a v dalších poměrech stran. [Galerie](../../docs/atlas-0.15/README.md)

### První samostatný agentní průchod nemocnicí

Na čistém profilu v kandidátovi s PCK začínajícím `3fafdbf44168cb02` vyřešil testující nemocnici **N113-AAAD8-A** na první obvinění. Našel 12 z 18 záznamů, doložil obě odpovědi a v archivu přečetl výsledek **Closed, 135 XP**. Před odevzdáním sám popsal význam zpětně datovaných fotografií, hlídkové knihy a protokolu o nalezeném majetku. Přiložil šest podkladů. Číselné zkratky v této hráčské relaci odpovídají prvnímu rozložení 0.15. [Výsledek v archivu](../../docs/atlas-0.15/images/case-hospital.jpg)

Testující zaznamenal tři další stisky interakce u dvou překrývajících se dokumentů či po nepřesném namíření, dva kliky při hledání nápovědy a jeden klik z příliš velké vzdálenosti u archivní skříně. Zmínil také chybějící výpis pinzety a pásky na výjezdové tabuli. V aktualizovaném přehledu výbavy lze obě pomůcky vidět a vybrat.

### První samostatný agentní průchod kinem

V **N213-AAAE3-A** dovedly hráče k prvnímu záznamu vyčnívající proužek na pracovním stole, plán a cedule u dveří. Našel deset z osmnácti záznamů a přiložil šest příloh. Určil správnou osobu i předmět. V archivu zůstalo hodnocení **Correct accusation, insufficient evidence**, protože plnou oporu měla jedna ze dvou odpovědí. Testující zaznamenal nejméně pět stisků E mimo dosah, dva kliky na dřívější polohu tlačítka a jeden návrat od zamčeného skladu. [Výsledek](../../docs/atlas-0.15/images/cinema-assessment.jpg) · [Otevření z archivu](../../docs/atlas-0.15/images/cinema-archive-report.jpg)

Zelený údaj o vyplnění a počet příloh působily na testujícího přesvědčivěji než upozornění na neověřenou hypotézu. Nyní pracovní protokol u otázky uvádí už otevřené a přiložené prameny. U osoby počítá, kolika aktivním profilům odpovídají přiložené porovnané charakteristiky. Každou charakteristiku lze zkontrolovat proti konkrétnímu citovanému záznamu, který ji spojuje s incidentem. Předběžná kontrola používá hráčovy přílohy a jméno chybějícího nenalezeného záznamu neprozrazuje.

### Samostatné vyšetřování kaple

Případ **N413-AAAEG-A** skončil na první odevzdání plně doloženým obviněním. Agent našel 15 ze 17 záznamů, přiložil 12, získal 135 XP a otevřel uzavřený spis znovu ze služebny. Hráčská relace běžela v kandidátu `56c0b5b`. [Obvinění v archivu](../../docs/atlas-0.15/images/case-chapel.jpg)

Mezi podezřelými zůstala po prozkoumání šňůry i Grace. Její pracovní výkaz však pokryl celé rozhodné období. Druhý a třetí fyzický znak pak zúžily výběr na jediný profil. Kontrola příloh přiměla hráče vrátit se k varhanám pro dobovou evidenční knihu, která s incidentem spojila i inkoust. Rekonstrukce potvrdila osobu i předmět. [První kontrola](../../docs/atlas-0.15/images/chapel-missing-link.jpg) · [Doplněné přílohy](../../docs/atlas-0.15/images/chapel-dated-ink.jpg) · [Předmět](../../docs/atlas-0.15/images/chapel-weapon.jpg)

Testující zaznamenal nejméně sedm stisků E mimo dosah, jednu cestu zpět pro klíč a jednu záměrnou cestu za další oporou obvinění. Nejhůře se mu ve tmě rozlišovaly skříňky za notovými stojany a drobné štítky. Na šňůru se po E připravila pinzeta, u vláken vybral sám šestý slot a stiskl E.

### Samostatné vyšetřování poštovní třídírny

Případ **N313-AAAD6-A** pokračoval ze skutečného uloženého spisu. Zachoval polohu, obě dříve nalezené karty i oba klíče. První obvinění bylo plně doložené, obě odpovědi správné. Agent našel 15 z 18 záznamů, připojil deset příloh a v archivu znovu otevřel hodnocení s 135 XP. [Podklady před odevzdáním](../../docs/atlas-0.15/images/sorting-cited-sources.jpg) · [Uzavřený spis](../../docs/atlas-0.15/images/case-sorting.jpg)

Čtyři alibi vyloučila původně podezřelou osobu a tři další. Dva lidé odpovídali dvěma stopám. Teprve otočení a porovnání původního vážního lístku spolu s dobovými fotografiemi určilo jediný profil. Předmět doložil protokol o nálezu. Testující zaznamenal nejméně tři nadbytečná kliknutí v deníku či mapě, korekce míření a dva dotazy se stejnou obecnou odpovědí. [Originál na skříňce](../../docs/atlas-0.15/images/sorting-weighbill.jpg) · [Vyhodnocení předmětu](../../docs/atlas-0.15/images/sorting-weapon.jpg)

Nejvíc času zabrala záměna místa původní fotografie s dnešním uložením vážního lístku. Lístek ležel ve skladu nářadí. Po tomto testu jsme odstranili statický pokyn hledat u váhy. V novém Windows exportu má přečtená fotografie či evidenční záznam na Beginner dobrovolné tlačítko **Check current filing locations**. Ukáže místnost pouze pro předměty, které tento pramen skutečně jmenuje. Identifikaci charakteristiky, nalezení předmětu i obvinění provádí hráč. Kontrola přímo na kódu třídírny ověřila prázdný výsledek před přečtením, při vypnutých radách i na vyšší obtížnosti. [Lístek ve hře](../../docs/atlas-0.15/images/sorting-filing-slip.jpg) · [Kontrola](../../docs/atlas-0.15/data/filing-locations.log)

### Nový případ kina po úpravě protokolu

Agent v nové partii **N213-AAAFG-A** na Beginner už znal ovládání. Případ hrál v revizi `9b56e92` a řešení předem neznal. Při prvním odevzdání měl 16 z 18 nálezů a 12 příloh. Obě odpovědi byly správné a doložené, za uzavření získal 135 XP. Archiv znovu otevřel s týmž verdiktem. [Znovu otevřený spis](../../docs/atlas-0.15/images/cinema-second-archive.jpg)

Původní podezření vyvrátil směnový výkaz z promítací kabiny. Šňůra a inkoust spolu s datujícími záznamy odpovídaly jedinému profilu ze šesti, pracovní výkaz oprav sedadel navíc umístil dva zbývající alternativní podezřelé mimo místo činu po celý rozhodný interval. Zbraň samostatně doložil protokol o jejím nalezení. Testující prověřil i falešnou stopu, kterou nakonec necitoval. Třemi služebními místnostmi prošel opakovaně. Nejvíc ho zpomalovaly úzké otevřené dveře a podobnost běžných papírů s důkazy. [Porovnání v deníku](../../docs/atlas-0.15/images/cinema-compared-profiles.jpg) · [Pracovní výkaz](../../docs/atlas-0.15/images/cinema-work-record.jpg) · [Vyhodnocení opory](../../docs/atlas-0.15/images/cinema-second-reasoning.jpg)

Šlo o agentní zkoušky na izolovaných profilech přes obraz, běžné vstupy, vlastní hypotézy a potvrzení ve služebně. Nezávislé lidské hraní na těchto sestaveních zatím neproběhlo. Úplná přejímka všech obtížností v ZIPu je samostatný automatický test.

### Návrat kamery a deníku při načtení

Po rozdělení navigace na čtyři hlavní oblasti zůstaly ve startu mapy a ve vestavěném benchmarku dva odkazy na starý seznam záložek. Diagnostický Godot v nemocnici ukončil přípravu příliš brzy a nechal aktivní kameru otočenou od hráče. Vydaný renderer se stejnými staršími daty používal při čtyřech kontrolních bodech hráčovu kameru.

Od revize `56c0b5b` se před vstupem za načítací obrazovkou vykreslí všech osm stránek knihy, laboratoř a protokol. Rozečtený záznam si zachová výběr i stav otevření. Opravený Windows kandidát ověřil hráčův pohled při příchodu, převzetí spisu, otočení a návratu z laboratoře v diagnostickém Godotu i vydávaném rendereru. Diagnostický Godot při ukončení stále uvedl sedm neuvolněných textur. Oba procesy skončily s návratovým kódem nula. [Opakovatelná kontrola](../../tools/latency/frame_stability/README.md)

### Viditelná ruka při prvním spuštění

Při kontrole videa odběru páskou bylo na stole vidět světlo baterky, ale ruka na několika záběrech chyběla. Snímky ze samotného 3D modelu přitom obsahovaly prsty i nástroj. Příčina byla ve velikosti panelu, který přenáší tuto vrstvu do výsledného obrazu. Při prvním spuštění mohl mít rozměr 0 × 0, dokud se nezměnilo rozlišení.

Od revize `9b56e92` oba panely přebírají rozměr své vykreslovací plochy hned při vytvoření. Kontrola přímo ve Windows porovnává vzorky neprůhledných pixelů ruky s výsledkem v hlavním okně. Po kontrolním snímku obnoví obyčejný materiál a teprve poté zaznamená nepřerušený odběr. Všechny čtyři nástroje přidaly po opakovaném vstupu právě jeden nález. [Zajištění vláken](../../docs/atlas-0.15/video/lift_tape.mp4) · [Odběr krve](../../docs/atlas-0.15/video/sample.mp4)

### Ověření ovládání

Windows export rozlišil jednotlivé fyzické klávesy 1–6, oba přehledy a vlastní uložené klávesy. Odběr krve byl ověřen také na starším kódu **N111-AAFRA-A**. Krev, otisk, vlákna i šňůrka přidaly po opakovaném vstupu právě jeden nález. [Logy](../../docs/atlas-0.15/data/)

Předchozí [[stav-0-14-4-7|vydání 0.14.4.7]].

## Přejímka vydání

Stažený archiv prošel kontrolou SHA-256 a kontrolou obsahu po rozbalení. Z něj běželo šestnáct případů všech map a obtížností a starší případ kina **N223-AD5JS-A**. V každém případě technický průchod zkontroloval skóre obvinění. Další zkouška ve hře provedla uložení a pokračování se stejnou poznámkou i nálezem. [Matice Windows](../../docs/atlas-0.15/data/windows-cases.json) · [Manifest](../../docs/atlas-0.15/package.json)

Obrazová zkouška zachytila baterku, pouzdro výbavy, všech jedenáct držených předmětů a čtyři skutečné odběry. V 2 475 kombinacích úchopu, pohybu, poměru stran a zorného úhlu ležel celý zadní okraj rukávu mimo viditelný obraz. [Galerie](../../docs/atlas-0.15/README.md) · [Kontrola rukávu](../../docs/atlas-0.15/data/sleeve-frustum.log)

Souvislý záznam sleduje první vyšetřování v kině v dřívějším kandidátu 0.15, včetně původního pořadí kláves a později upravené nápovědy v protokolu. Obsahuje herní zvuk a řešení daného případu. [Video od začátku po archiv](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/ee571ee637a77b586e0955b786947f3ba5280128/Odlozene-spisy-0.15-prvni-vysetrovani-kino-720p.mp4).

[Výkon čtyř map, kontrola stínů a průběh pomalých snímků](../../docs/atlas-0.14.4.8/README.md).

### Výkon společného balíčku

Nativních 1920 × 1080, High, na RTX 4060 Laptop s připojeným napájením. Každý řádek zahrnuje skutečné vykreslování hry při chůzi, otáčení, práci s výbavou a otevírání deníku. Surová čísla obsahují i snímky, ve kterých testovací ovladač počítal trasu. Poslední sloupec zvlášť uvádí 1% low po vyloučení těchto označených snímků.

| Mapa | Průměr FPS | 1% low | 0,1% low | 1% low bez výpočtu trasy ovladače |
|---|---:|---:|---:|---:|
| Nemocnice sv. Anny | 105,40 | 57,96 | 21,50 | 68,54 |
| Kino | 104,78 | 29,52 | 4,72 | 71,70 |
| Poštovní třídírna | 116,21 | 52,03 | 12,98 | 78,07 |
| Kaple Blackthorn | 101,68 | 50,65 | 14,17 | 69,15 |

Na tomto notebooku vydání stabilních 120–144 FPS nedosáhlo. V atlasu jsou druhý průchod nemocnicí, stejná trasa se starším rendererem, průběh počasí, doba snímků u pultu, teploty, takty a využití grafiky. [Podrobné měření](../../docs/atlas-0.14.4.8/dlouhe-trasy.md).

Při opakování původní trasy od vchodu k pultu po blesku dosáhlo 1% low na stejném notebooku 67,68 FPS ve verzi 0.14.4.6, 69,59 FPS ve verzi 0.14.4.7 a 74,29 FPS ve vydaném Windows sestavení 0.15. Samostatný úsek měří právě pohyb k pultu. Tabulka výše zahrnuje celý průchod nemocnicí. [Trasy a podmínky měření](../../docs/atlas-0.14.4.8/dlouhe-trasy.md)
