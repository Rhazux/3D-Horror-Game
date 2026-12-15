# Odložené spisy · Shelved Files • 0.18-dev Ledger 05 · High R5

[**High R5 · otočka v chodbě a práce s důkazy**](high-r5/index.html) · [Výsledky R5](high-r5/README.md) · [48 dvojic](high-r5/index.html#views) · [Windows x64](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/0f78794e9fd43f3817e4a9dece07e6fe07f00c31) · [Soubory R5](data/windows-r5.json)

[**High R4 · stíny v chodbě a rozbor kaple**](high-r4/index.html) · [Výsledky R4](high-r4/README.md) · [48 dvojic](high-r4/index.html#views) · [Windows x64](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/86041bd23d22dbd7ae071bbee4b181adb9bca0dc) · [Soubory R4](data/windows-r4.json)

[**High R3 · otočka v chodbě a kaple**](high-r3/index.html) · [Výsledky R3](high-r3/README.md) · [Průběh 48 ms](high-r3/index.html#chapel) · [Windows x64](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/f9572706c6575c6e147e06e259b5a7e055b47038)

[**High R2.1 · chodba A a stíny**](high-r2/index.html) · [24 jízd na čtyřech mapách](high-r2/README.md) · [Soubory R2.1](data/windows-r2.json) · [Windows x64](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/660812740757d0ba120479968f05a60bb044cc22)

[Nemocnice a výkon 05](ledger05/index.html) · [Výsledky a kontrola spouště](ledger05/README.md) · [Windows 05](data/windows05.json) · [Kontrolní součty 04](data/windows04.json)

V Ledger 05 přibylo 24 dvojic záběrů. Původní videa, záznamy průchodů a ukázky výbavy zachycují dřívější sestavení uvedená u materiálů.

[Měření 04](vykon04.md) · [Odezva ovládání 04](odezva04.md) · [Opakování 55 spisů v 04](data/cases04.csv)

Dlouhá relace, zkoušky všech místností, sazba LS-3 a vlastnosti generátoru jsou doložené na 02. Při čtení srovnávacího měření výkonu 02 používej starší manifest windows02.json. Poslední Windows export, výběr adres a výdejnu ověř podle prvních odkazů.

[Stáhnout hru pro Windows x64](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/b5d743d5d3a8625646e2a5ea2aca29e0121453d3) · [Skutečný zdroj hry](https://github.com/Rhazux/3D-Horror-Game/tree/6e6fc47c6c7bbe1ce2165d2b21e224f9658f796f) · [Archiv 0.17](https://github.com/Rhazux/3D-Horror-Game/tree/d846561b882dc8730a43c2b682e99f6ba5428741/docs/atlas-0.17)

## Co prošlo na 04

Po opravě zápěstí proběhlo na Windows 55 úplných technických průchodů od výjezdu po archiv. Celkem 21 919,2 m, 1 329 nasbíraných položek a 150 podložených odpovědí ze 150. Sada obsahuje původních 39 spisů a 16 nových. Ovladač chodí po mapě se znalostí geometrie. Odpovědi vycházejí ze získaných podkladů. Čtyři samostatné obnovy rozehraného spisu z jiného procesu navíc potvrdily stejné identifikátory a přiřazení podkladů na všech mapách. Tyto obnovy do délky trasy ani do počtu případů nepočítám.

- Při prvním běhu N135-AHTSS-A se objevil problém s identifikátorem sítě v RendererDummy. Do tabulky šlo první čisté opakování. Další dvě i zkouška s Vulkanem skončily 3/3 bez stejné chyby. Původní příčina zůstává otevřená.
- [Výsledky, včetně řešení](data/spoilers/final04/) · [Druhé spuštění](data/spoilers/final04/resume/) · [Vulkan na stejné trase](data/spoilers/final04/vulkan04/N135-AHTSS-A.txt.gz)
- [Čistý import](data/checks/cleanimport04.txt.gz) · [Export](data/checks/export-k18.txt.gz) · [Editor a F5](data/checks/F5d-editor.txt.gz) · [F5 ve hře](data/checks/F5d-godot.txt.gz) · [Zástupce v testovacím profilu](data/checks/startup04.txt.gz)
- F5 v editoru Godot 4.7.2 otevřelo služebnu s výdejnou napravo. V nabídce pod Esc bylo vidět „0.18-dev · Ledger 04“. Po ukončení přes Quit to Desktop nezůstala chyba v logu. Editor při otevření sám přeřadil řádek verze a zapnul mipmapy jedné textury. Obojí je oddělené od čistého exportu.
- Windows export spustil služebnu třikrát v pořadí [běžný](data/checks/direct04_0.txt.gz), [bezpečný](data/checks/direct04_1.txt.gz), [běžný](data/checks/direct04_2.txt.gz). [Opakování ovládání tabulí a výdejny ve Full HD](data/checks/checksHQ04.txt.gz). Předchozí exporty mají samostatné identifikátory v tabulce.

## Začni tady

**Odběry v 04.** [Čtyři pohyby před změnou a po ní](odbery.mp4) · [Dráha zápěstí a hrotu](odbery.md) · [Naměřená data](data/hands/) · [Porovnávací export 03](data/windows03.json) · [Výsledky 03](data/cases03.csv)

Ukázka odběrů prozrazuje umístění předmětů. Pokud hru neznáš, podívej se nejdřív na [krátký sestřih bez řešení](adresy04.mp4).

[Nová služebna, výbava a výsledky 03](sluzebna.md) · [Předchozí balíček pro kontrolu měření](data/windows02.json)

Po rozbalení otevři **[index.html](index.html)**. Funguje z místního disku. U každé dvojice posuň předěl, šipkami přejdi na další detail a kliknutím zvětši obrázek. Před prvním hraním doporučuji [krátkou ukázku](adresy04.mp4). Základní výběr skrývá místa a rozhraní se stopami. Podrobné záznamy, důkazní strany, archiv a dlouhý film mohou prozradit děj.

V první službě stiskni Space, vyber adresu, zkus Beginner a zkontroluj výjezdový rozkaz. V místě nálezu si nejdřív přečti pokyny. Na stole s více listinami použij Q. Když je písmo drobné, zapni v nastavení Close reading. V protokolu přiřaď podpůrné podklady zvlášť ke každému tvrzení. Potvrzením u východu se pokus uzavře.

- [Přehled požadavků a kontrol](prehled.md) · [Otevřené otázky](meze.md) · [Původ grafiky a zvuku](puvod.md)
- [Hodnocení jednotlivých oblastí](vytvarno.md) · [Místnosti](mistnosti.md) · [Typografie](pismo.md) · [Herní zvuk](zvuk.md)
- [První samostatný pokus](playtest.md) · [Stručné zadání pro hráče](player.txt) · [Prázdný list pozorovatele](pozorovatel.md)
- [Generátor](generator.md) · [Seznam 55 odevzdání](data/cases.csv) · [Výkon 02](vykon.md) · [První reakce 02](odezva.md) · [Dlouhá relace](stabilita.md) · [Test na jiném zařízení](hardware/README.md)
- [Soupis modelů](data/models.csv) · [Zdrojové vazby](data/graph-links.json) · [Windows manifest](data/windows.json) · [Výstupy kontrol](data/checks/)

## Co bylo porovnáno

| Účel | Identita |
| --- | --- |
| Původní stav main před opravou | 54493ce31e91c59ab6c52ba968be20992354483e • 0.15.3-dev, starší předek |
| Herní zdroj I | 8a9e70a0e3dd10b7d7798b25c23e328740e38357 |
| Úplné předání I | d846561b882dc8730a43c2b682e99f6ba5428741 • stejný strom src jako sestavení I |
| První posun main | Doložený předek, posun vpřed o 14 commitů na předání I. Původní lokální main byla ještě starší. |
| Výchozí distribuce Windows I | a09ff830407ef81e1347dd9d3371b8e1bd7ebf44 |
| První vývojová meziverze | b7a09502b96eb0cbfa63d0946271124b84376f4e • Ledger 01, pouze data v data/preliminary a starší srovnávací protokoly se Z |
| **Aktuální zdroj Ledger 04** | 50f49733d9414fccfa9394ecde5492bdb4bf21ac |
| Strom src při exportu 04 | d4cf961716113e22665b8cf32c71f44cd944653c |
| Windows ZIP Ledger 04 | 880505adc43cc78646717b8316d7ee9658529d70 • 111,909,233 bajtů |
| SHA-256 ZIPu 04 | be93b886713b7705d4f3da9501e7cd6319ff04234179a00ab7d3db03a02edb77 |
| SHA-256 PCK 04 | f40442bce2af7bff39887c42eef7cdda1180fd5ebfdf19ecbbd8d217eacdfd1a |
| Herní zdroj Ledger 03 | 41385b0a19f3d6efe0246f049b7d3d6114fb7094 |
| Strom src při exportu 03 | d09fac317f8ab65f9cc97e15f0e8669e3f13e78c |
| Windows ZIP Ledger 03 | b7a91628398254610994dc1660e19c5baab4ca50 • 111,908,231 bajtů |
| SHA-256 ZIPu 03 | 138101def3f4de28c064a049f3d8b75bdc32e8e6fd6721f64c02e109fc4d965f |
| SHA-256 PCK 03 | f2efbbe625ce1b3c220caf2d58a7c1d1c2620a6a6c1bc59f8192f2dc0a6fd061 |
| Herní zdroj Ledger 02 | 537c2498fb44b7e9b1498a151bc2ee3ab654deb3 |
| Strom src při exportu | 321bc9743e1d72cbf6bfe6a02ecc594327272da2 |
| Windows ZIP Ledger 02 | 47adf6775a55b2dd028d95dc8f399491b3afb696 • 109,487,086 bajtů |
| SHA-256 ZIPu 02 při ověření | d3facb30eac7ce34138c6d62118b3b5c8a5e0fda50a59160d2da4f33921bab94 |
| SHA-256 PCK 02 | e356ec3036277d0bd2680df015680e5c55aa690edbdbb1c4e86fb110e73269ab |

V okamžiku výběru základu nebyl nalezen novější ověřený potomek I. Původní projekt a hlavní scéna zůstávají stejné. Nový zdroj se vyvíjel ve větvi development/astra-0.18. Windows ZIP byl ověřen po samostatném stažení a extrakci. Ověřená revize kódu je odlišná od revize galerie a závěrečné dokumentace. Vazby mezi neměnnými revizemi obsahuje [CURRENT.json ve zdrojovém repozitáři](https://github.com/Rhazux/3D-Horror-Game/blob/main/CURRENT.json). Vstup na výchozí větev ověř čerstvým dotazem na vzdálený HEAD. Odkaz na samotný atlas nelze uložit do jeho vlastního obsahu bez kruhové závislosti.

## Jak číst podklady

První oddíl s cestou images/panels03 pochází z Ledger 03. U něj porovnáváme stejná místa s 02. Ostatní oddíly dokládají dřívější úpravy v Ledger 02. Část adresářů obrázků má pracovní příponu Z po ranější iteraci. Rozhoduje index a obsah souboru. Předchozí srovnávací snímky vycházejí z atlasu I a z nových záběrů stejných modelů ve starším exportu. Přípona Y u protokolů značí Ledger 02, Z původní mezikrok. Protokoly X odpovídají verzi 03, protokoly Y verzi 02. Veřejný test 03 používá stejnou dvojici EXE a PCK jako technické testy X. Ty spouštějí ovladače mimo běžnou složku pro hráče. Přednastavené polohy kamery u kontrolních fotografií se nezapočítávají jako vyřešené případy.

[Upozornění, obsahuje řešení • průchod kinem až do archivu](pripad04.mp4). Předem připravená posloupnost vstupů do hry, verze N215-AF7BQ-A. Kamera se pohybuje po trase a volba odpovědí je nacvičená. Ovladač zná postup. [Podklady a úplné protokoly se spoilery](data/spoilers/) jsou určeny až po prvním pokusu.

Skripty v tools/latency/field_018 ve zdrojovém projektu zahrnují oddělené režimy. matrix.gd je technická chůze a vyhledávání podle geometrie a získaných dat. resume.gd kontroluje opětovné načtení. film.gd a tour.gd posílají herní vstupy. rooms.gd a portfolio.gd slouží snímkování. soak.gd přímo otevírá vstupní body, přidává snímek a ukládá úmyslně nevyplněný protokol. Režimy mají samostatné cíle a jejich počty nelze sčítat jako lidská vítězství.
