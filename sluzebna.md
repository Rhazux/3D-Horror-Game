# Služebna • Ledger 03

Herní zdroj [41385b0](https://github.com/Rhazux/3D-Horror-Game/tree/41385b0a19f3d6efe0246f049b7d3d6114fb7094), [Windows](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/b7a91628398254610994dc1660e19c5baab4ca50), [17 souborů](data/windows03.json). Kontrola proběhla na zpětně stažené distribuci. Předchozí export má [samostatný soupis](data/windows02.json).

## Co uvidíš od vstupu

Na první desce si vybereš fotografii. Razítko a název pod kartami ukážou potvrzenou adresu. Šipka vede na druhou desku. Na levém listu nastavíš obtížnost, na pravém zjistíš, co už je doloženo, kolik lidí přichází v úvahu a jaká výbava tě čeká. Samotné přesunutí klávesového fokusu potvrzenou obtížnost nemění. Zpět vede šipka Addresses nebo Esc. Ve služebně se do přípravy dostaneš i přes Space.

Ve skříňce je šest modelů ze stejných zdrojů jako nástroje v terénu. Klíče a názvy dodává field_kit.gd, těla vycházejí ze zdrojů field_hand_rig a pavilion_fittings. Výdejna ukazuje výbavu. Pro výjezd je připravená automaticky. Žádné další odemykání ani povinné klikání.

| Slot | Označení | Poznávací detail |
| --- | --- | --- |
| 1 | Flashlight | Žebrovaný tubus a samostatná objímka |
| 2 | Blood swab | Tenký dřík s bílou hlavicí |
| 3 | Fingerprint brush | Široké štětiny, kovová spojka a rukojeť |
| 4 | Field camera | Objektiv otočený k hráči, vlastní police |
| 5 | Tweezers | Dvě čelisti vedle sebe |
| 6 | Fibre lift tape | Světlá ploška pro zachycení vlákna |

Původní držáky zakrývaly názvy. Nové jsou uvnitř tmavého pole a mají vlastní podpěry. Číslované štítky zůstávají mimo dráhu objímek. S lištami v pracovně se potkává tmavé dřevo, zelená výplň a mosazné linky. Vzadu jsou dvě stojiny a příčné podpěry, dole tři popsané zásuvky. Kovové spony patří na hranu listu. Na korku jsou nové záběry všech čtyř lokací bez modelu v ruce. Karta číslo 01 zůstává původní kostkovanou recepcí. Na stole před skříňkou je i otevřený kufr.

## Stejná kamera v obou sestaveních

V [galerii](index.html) jsou dvojice pod filtrem Služebna. Prvních osm dvojic srovnává 02 a 03 při 1920 × 1080. Další čtyři ukazují list na jednotlivých obtížnostech při 720p s velkým písmem. Ze šikmého pohledu jsou hroty pinzety a tampon pořád drobné. Na štítcích pod fotoaparátem je při pohledu zespodu vidět odlesk. Zkouška čitelnosti u fyzicky malého displeje zbývá.

| Záběr | Před | Po |
| --- | --- | --- |
| Šest nástrojů v pořadí inventáře | [02](images/panels02/stock.jpg) | [03](images/panels03/stock.jpg) |
| Výjezdové tabule | [02](images/panels02/panels.jpg) | [03](images/panels03/panels.jpg) |
| Výběr adresy | [02](images/panels02/02-board.jpg) | [03](images/panels03/02-board.jpg) |
| Příprava výjezdu | [02](images/panels02/02-order.jpg) | [03](images/panels03/02-order.jpg) |
| Profil skříňky | [02](images/panels02/side.jpg) | [03](images/panels03/side.jpg) |
| Pracovní stůl | [02](images/panels02/counter.jpg) | [03](images/panels03/counter.jpg) |
| Po příchodu do služby | [02](images/panels02/01-spawn.jpg) | [03](images/panels03/01-spawn.jpg) |
| Potvrzení adresy | [02](images/panels02/02-selection.jpg) | [03](images/panels03/02-selection.jpg) |

## Ovládání a sestavení

- Ovladač panels.gd ověřil čísla všech šesti držáků, interní ID, názvy a přítomnost modelů. Na každé velikosti vybral dvanáctkrát adresu, přešel na přípravu, osmkrát změnil volbu obtížnosti a ověřil návrat fokusu. [1280 × 720](data/checks/sweepX0.txt.gz) · [1920 × 1080](data/checks/sweepX1.txt.gz) · [2560 × 1440](data/checks/sweepX2.txt.gz). Rozměry jsou velikosti renderu na jednom notebooku.
- První [klik bez předchozího pohybu](data/checks/panelFinal.txt.gz) jednou nepotvrdil třídírnu. [Samostatná zkouška bez pohybu](data/checks/hqX.txt.gz) prošla. Další ovladač nejprve posílá pohyb do středu příslušné karty a teprve poté stisk a uvolnění. Důvod prvního výpadku není prokázaný. První srovnávací běh omylem vyžadoval existenci nové skříňky ve staré verzi, kde tento uzel chybí. Test skončil chybou. Snímky 02 vznikly [z dalšího úspěšného běhu](data/checks/beforeY.txt.gz).
- [Čistý import](data/checks/cleanimport03.txt.gz), [export balíčku](data/checks/export-x18.txt.gz) a [spuštění F5](data/checks/F5c-godot.txt.gz) s vlastním uživatelským adresářem. V okně byla vizuálně ověřena služebna a nabídka s textem 0.18-dev · Ledger 03. Interaktivní Godot přesunul identifikátor sestavení a znovu detekoval typ jedné sdílené textury. Před publikací jsme srovnali zdroje s čistým stromem. Hráčský export má vlastní vykreslovací šablonu.
- [Klasické spuštění](data/checks/direct03-0.txt.gz), [bezpečný obraz](data/checks/direct03-1.txt.gz) a [další start](data/checks/direct03-2.txt.gz) přímo z rozbalené složky. Pro tyto krátké kontroly má každý běh vlastní profil a omezený počet snímků. Do doručeného adresáře se nic nevkládá.

## Případy a starší testy

[Kontrolní přehled 03](data/cases03.csv) zahrnuje 55 technických průchodů, 150 doložených odpovědí a 1329 nalezených položek. Ovladač matrix.gd procházel skutečnou geometrii bez vykreslování, vybíral ze sebraných pramenů a kontroloval historii, uložení odměny a výsledek po odevzdání. Sestava je stejná jako v [02](data/cases.csv), takže nepřičítáme další unikátní spisy. Opakování kvůli diagnostickému hlášení v matici 03 bylo 0. [Protokoly obsahují řešení](data/spoilers/final/). Nezávislé lidské hraní zůstává otevřené.

Herní změna od 537c249 zahrnuje oba skripty tabulí a služebny, čtyři fotografie, čtyři pravidla importu a dvě verze v konfiguraci projektu a exportu. Pravidla, pohyb v terénu, úložiště, rukavice a osvětlení čtyř map zůstávají shodné. Rozsáhlé zkoušky generátoru, archivních verzí, dveří, čitelnosti a [dvouhodinové stability](stabilita.md) patří k 02. [Nové měření po změně skříňky](vykon04.md) · [Odezva ovládání](odezva04.md).

## Diagnostika samostatných procesů

V prvním testu obnovení bez obrazu si RendererDummy na dvou různých adresách stěžoval na identifikátor DummyMesh. Obě obnovení došla k hodnocení, ale takové běhy nepovažujeme za čisté. Pro kontrolní skupinu lze volbou --serial-kit jen u resume.gd předem sériově načíst 21 prostředků, které se jinak připravují asynchronně. Všechny čtyři adresy pak prošly bez této diagnostiky. Jde o izolační pokus, příčina ani oprava uvnitř enginu tím prokázána není.

Při souběhu několika grafických kontrol ukázal ovladač 234 MiB volné VRAM. Krátký zkušební start překročil 140 s a test třídírny hlásil chyby uniform_set. Tento test byl zastaven. Ve stejné době se při jednom odečtu v dlouhé relaci dočasně nehlásily aktivní zvukové přehrávače. Tyto běhy neposkytují údaje o FPS jedné hry. Čisté kontroly následují odděleně. [Záznamy opakovaných návratů s Vulkanem](data/spoilers/final/vulkanSoloX/) obsahují řešení. Při obnově nemocnice i třídírny ve druhém procesu zůstaly stejné identifikátory, nálezy a přiřazení zdrojů. Obě odevzdání mají 2/2. Dopad přetížení více instancemi při vyčerpané paměti zůstává otevřený. Jednotlivé chyby jsou součástí [diagnostických rizik](meze.md).
