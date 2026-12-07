# Shelved Files · okres, výbava a spisy

## Výjezd

Hlavní scénou je `src/scenes/records_office.tscn`. Skript `records_office.gd` vytváří postavu, kameru, fyzický interakční paprsek a rozhraní služebny. E zasáhne viditelný předmět do 3,1 m. Space využije pozici kamery přímo u plánovací tabule. Po návratu se obnoví hráčův pohled. Klávesnice a myš mají společné herní akce s podporovanými vstupy ovladače. Nastavení zachovává rychlost, inverzi pohledu, větší text a klidný pohyb kamery.

`src/shelved/addresses.json` nese veřejný název, popis místa, půdorys, místnosti, ruch a dvě autorské premisy pro každou z pěti adres. `district_world.gd` staví místnosti na jednotlivých půdorysech, prostupné spoje, zamčenou služební zkratku a předměty s kolizí. Podle adresy přidává např. telefonní ústřednu, klekátko s překážkou ve výhledu, poštovní klec, zvýšený velín nebo promítací kabinu. Služebna má vlastní rozložení. Fotografie na tabuli vznikly ve stejné geometrii bez případových listin.

## Důkazy a vlastní obvinění

Kód `SF1-52-00000` znamená pátou adresu, druhou obtížnost a seed 0. Případ generuje `district_case.gd`. Samostatný pokus má svou identitu, seznam nalezených originálů a jejich provenienci, poznámky, historii, hypotézu, aktivní závěry a čtyři sady příloh. Podoba případu je určena kódem. Opakování téhož kódu vytváří další vyšetřovací pokus.

Prezenční listina určí okruh známých lidí. Závěr o alibi čte pouze vybrané veřejné zdroje, shodu jedinečného signálu, opravu místních hodin, souvislé pokrytí celého intervalu a neslučitelnost míst. O původu otisku rozhoduje shoda s kartou. Zjištění kontaktu se zapíše bez vyloučení pachatele. Identifikace osoby vykonávající čin vyžaduje stejnou zobrazovanou sekvenci a identifikovatelnou roli, navíc podepsaný portrét nebo držbu číslovaného předmětu po celý interval. Zdroj částečného krevního profilu má vlastní počet. Volba My Theory a osobní kříže nemění důkazní závěry.

`district_desk.gd` spojuje fyzické originály s jejich rubem, přepisem, záložkami deníku a odkazy u konkrétních osob. Nezávislý registr opravuje hodiny. `district_deck.gd` připojuje nalezené pásy ke stávajícímu přehrávači. Příručka v `manual.json` obsahuje první kroky, vydanou výbavu, oba nástroje, časovou návaznost, práci se jmény, probíhající případ a návrat do archivu. Přesná technická pravidla závěru mají samostatný test `src/tests/district_rules.gd`.

## Kariéra a archiv

`district_store.gd` ukládá okresní kariéru do nové sekce stávajícího profilu. Nový hráč začíná s nulou. Starší profil získá úvodní kredit podle XP do stropu 65. I při nule obsahuje vydaný kufr základní porovnávání, evidenci, odběr a svítilnu. Rámeček stojí 65 kreditů, porovnávací desky 50. Výdejna rozlišuje vlastnictví, nákup, balení a pojmenované sestavy. Výjezd si pořizuje vlastní kopii zabalené výbavy. Dvacet kreditů se připíše za každou doloženou odpověď. Kontrola identifikátoru vyhodnoceného pokusu chrání před opětovnou výplatou. Změny nákupu se zapisují společně s odečtením částky.

Při odchodu lze pokračovat, spis rozpracovaný odložit, upravit koncept nebo potvrdit odevzdání. Archiv drží odpovědi tohoto pokusu, stav jednotlivých otázek, přiložené a dodatečně odkryté zdroje. Fyzická složka ve služebně otevírá nejnovější výsledek. Staré kódy N a S se spouštějí přes původní nemocniční implementaci. Izolovaný profil se volí za oddělovačem příkazové řádky, například `Shelved-Files.exe -- --profil=first-visit-01`.

## Reprodukce exportu a kontrol

1. Použij Godot 4.7.2 a odpovídající oficiální Windows x64 export template. Importuj projekt příkazem `godot --headless --path src --import`.
2. Připrav cílovou složku a spusť `godot --headless --path src --export-pack "Windows Desktop" <cílová-složka>/Shelved-Files.pck`. Vedle PCK umísti odpovídající Windows release runtime jako Shelved-Files.exe. Vývojové testy jsou mimo exportní filtr. Alternativní plný export přes stejný preset vytváří EXE s odpovídajícími herními daty.
3. Přibal anglický START_HERE, FIRST_PLAY, licenci projektu, oznámení třetích stran a původní licence písem. Uveď skutečnou revizi a otisky EXE/PCK v BUILD.json. Zkontroluj CRC ZIPu a SHA-256 po zabalení.
4. Zdrojové testy spouštěj na izolovaných profilech. Pro jedno odehrání nad zabalenými daty použij odpovídající konzolový Godot s `--headless --fixed-fps 120 --main-pack <PCK> --script <absolutní-cesta-k-district_walk.gd> -- --profil=qa-unique --one --site=4 --level=1 --seed=0`. Čísla site a level v testovacím přepínači začínají nulou. Volby `--inspect-site` a `--second-trip` prověřují konkrétní zkratku, vzorek nebo návaznost výjezdů.
5. Pro měření spusť skutečný Windows EXE s `-- --profil=measure --district-benchmark --site=4 --json=<absolutní-cesta.json>` s profilem High, neomezenými FPS a vypnutou VSync. Hodnota −1 pro site měří služebnu. Volby `--native --large` vypínají škálování plátna a zvětšují text. Zdrojové modely a rekonstrukce generuje Blender skriptem v `tools/shelved`.

[Přejímka a matice](../technika/shelved-files-prejimka.md) · [Výkon](../technika/shelved-files-vykon.md) · [Snímky](../grafika-a-zvuk/shelved-files.md)
