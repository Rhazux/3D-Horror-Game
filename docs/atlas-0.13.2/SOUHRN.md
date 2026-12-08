# Odložené spisy · přehled od posledního zadání

## Od posledního zadání

Výchozím bodem je opravené předání v souboru **Přepracovat detektivní hru.html**. Požadovalo návrat do původní 3D nemocnice, obdobně propracovanou kapli, poštu a kino a zachování způsobu vyšetřování. Následující změny patří do jedné české hry **Odložené spisy**. Na fotografiích je zapnuté její anglické rozhraní **Shelved Files**.

### Návrat do původní hry a služebny

- Vývoj navázal na českou větev 0.13-beta a revizi `cfc6bdb`. Běžný výjezd na St. Anne’s i načtení nemocničního spisu používají původní scénu nemocnice. Výchozím bodem je kostkovaná recepce. Pult lze obejít a pokračovat přes práh do chodby A.
- Hra začíná v okresní spisovně. Na plánovací tabuli jsou čtyři adresy s fotografiemi. Mezerník otevře tabuli, J příručku a Esc kancelářskou nabídku. Archiv je přístupný ze služebny.
- První kancelářský export otevíral černé okno. Ověřovací skript se nyní načítá na vyžádání v odděleném testovacím profilu. Běžný start služebny byl samostatně prověřen.
- V nemocnici dostalo dvanáct hlavních místností boční tabulku o velikosti 32 × 11,5 cm se středem 1,55 m nad podlahou. Na bílém smaltovaném podkladu je černé písmo a černý lem. U dveří do chodby A byly odstraněny nápisy v nadpraží.
- Výjezd podporuje klidný režim a noční směnu. V noční směně se u vstupu přepíná napájení mezi orientačním osvětlením a terminálem. Spis ukládá polohu voliče spolu s postupem případu.
- V posledním sestavení byla opravena také příručka. Zalamování textu nyní používá šířku sloupce při prvním otevření, takže nadpis, pokyny i návratové tlačítko zůstávají na obrazovce.

### Tři nové dispozice

Čísla jsou součty vnitřních podlahových obdélníků před odečtením nábytku. Počet zahrnuje také haly a komunikační prostory. Venkovní kulisy za okny se do výměry nepočítají.

| Adresa | Podlahová plocha | Počet prostor | Rozdíl proti nemocnici |
| --- | ---: | ---: | ---: |
| St. Anne’s Hospital | 1 009,5 m² | 15 | výchozí mapa |
| Blackthorn Chapel | 1 048,1 m² | 15 | +3,8 % |
| North Quay Sorting Office | 1 055,4 m² | 15 | +4,5 % |
| Greywick Picture House | 1 084,0 m² | 16 | +7,4 % |

**Kaple.** Západní předsíň navazuje na hlavní loď. Křtitelnice, sborovna, šatna a farní registratura tvoří boční prostory. Loď má vaznicový krov, kamenné ostění, olověné členění skel, lavice a oltář. U pracovního lisu leží jedna z listin konkrétního spisu.

**Třídírna.** Veřejný příjem, reklamace, místnost ztracené pošty, uzamykatelný sklad a vstup zaměstnanců mají jiné vazby než místnosti kaple. V hale jsou rámečky s adresami, pracovní stoly s balíky, vozíky, roleta, dorazy a expediční váha. Po zkoušce chůze se přepážka i zaměstnanecké skříňky přesunuly mimo cestu do sousedních místností.

**Kino.** Od pokladny se pokračuje do foyer a dále do hlediště. Navazují šatna, salonek, sklad filmů, převíjárna a kancelář uvaděče. V hlavním sále je jedno plátno, devět stoupajících řad se 108 číslovanými místy, boční světla, textilní závěs a zadní promítací průzory. Vedle místa kontroly filmu je deska pro spisovou listinu.

### Světlo, povrchy a důkazy

Všechny tři adresy používají prostředí původní nemocnice, hráčovu baterku a její systém stárnoucích zářivek. Vybraná svítidla mají kolísání, bzukot a stín, část světel je vypnutá. Za okny kaple a třídírny jsou dvory s více hloubkovými rovinami. Kinosál má vlastní osvětlení uličky a bočních stěn. Při chůzi zůstávají mezi zdroji tmavé úseky.

Devět sad skenů pokrývá omítku, kamenné zdivo, cihly, kamennou podlahu, dub, beton, koberec, lakovaný kov a látku. Vykreslovač používá barvu, mapu nerovností a drsnost. Zmenšené úrovně textur omezují třpyt ve vzdálených pohledech. Zdrojové adresy a licence jsou v souboru ZDROJE.txt.

Nové prostory vedou do původních místností téhož případu. Předmět na pracovním stole nese ID důkazu z právě vytvořeného spisu. Při interakci přes zaměřovací kříž se zapisuje do deníku. Ostatní zdroje, deník, laboratorní terminál, protokol, kariéra a archiv zůstávají součástí herního průchodu.

### Co přesně bylo vyzkoušeno

- Windows ZIP byl rozbalen do samostatné složky a obsah porovnán se sestavením. Geometrie, materiály, rozhraní i fotografie pocházejí z tohoto projektu. Verze hry je **0.13.2-dev**, Godot **4.7.2**, Windows, Vulkan Forward+, NVIDIA GeForce RTX 4060 Laptop.
- Ve třech přestavěných budovách proběhl ověřovací výjezd z tabule, průchod všemi novými veřejnými místnostmi, otevření listiny přes běžnou interakci, zápis nálezu a přechod do starších místností i zpět. V nemocnici se kontroloval průchod od recepce kolem pultu k dokumentu v chodbě A.
- Matice obsahuje čtyři vyšetřovací adresy × čtyři obtížnosti × dva režimy, tedy **32 kombinací**. Každý běh otevřel tabuli, převzal spis, odevzdal záměrně prázdný protokol a znovu otevřel výsledek z archivu. Noční varianty navíc zkusily přepnutí napájení a jeho uložený stav. Služebna je výchozí prostředí společné všem adresám.
- Fotografie pro atlas vznikly v herních datech rozbaleného Windows sestavení. Fotografický skript nastavoval skutečného hráče do popsaných stanovišť v úrovni očí. Záznamy tras vznikly samostatně při pohybu postavy s kolizemi a otevření důkazu. Některé obrazovky UI byly otevřeny přímo pro fotografii. Ukázkový výsledek v archivu patří automatickému testu.
- Jednotlivé typy předání a jejich důkazy zachycuje PROTOKOL.txt. Matice neprokazuje správné vyřešení všech případů ani dosažitelnost všech jednotlivých stop ve všech náhodných dispozicích. U starších místností se při některých bězích objevila upozornění na přístup k nábytku. Nezávislé první hraní člověkem bez znalosti češtiny je dosud neověřené.
