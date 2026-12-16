# Odložené spisy 0.19 · Výjezd do kina

[Otevřít místní galerii](index.html) · 16. 12. 2026 · Windows · Beginner

## Field 02 · Kniha výbavy a dva různé nástroje

Ve Windows exportu z `1f3ac852` jsme na samostatném testovacím profilu s 80 již získanými Coins ověřili oba nákupy, restart a výjezd `N216-AAAAU-A` s nulovým zůstatkem. Výbavu jsme vybrali v rozhraní hry klávesou **K**. Před každým potvrzením zůstal zůstatek beze změny. V profilu přibyly dvě odpovídající účtenky.

| Snímek 1280 × 720 | Pozorování |
|---|---|
| [Dvě úpravy v jednom kufru](duo-counter.jpg) | Po restartu je vlevo černá svítilna Night Shift a uprostřed tyrkysový fotoaparát County Rescue. Oba zůstaly ve stejné sadě. |
| [Svítilna za 25 Coins](duo-confirmation.jpg) | Před potvrzením má testovací profil 80 Coins. Nabídka ukazuje budoucí zůstatek 55. |
| [První účtenka](duo-paid.jpg) | Po potvrzení svítilny se objeví Saved a částka klesne z 80 na 55 Coins. |
| [Fotoaparát za 55 Coins](duo-second-confirm.jpg) | Před druhým nákupem hra ukáže, že za vzhled fotoaparátu utratíme celý zbytek. |
| [Druhá účtenka](duo-second-paid.jpg) | Po potvrzení už profil nemá volné mince. U fotoaparátu nyní svítí Equipped. |
| [Svítilna po restartu](duo-restart.jpg) | Nové spuštění zachovalo Night Shift na svítilně. Přepnutí na již vlastněný vzhled je zdarma. |
| [Fotoaparát po restartu](duo-restart-camera.jpg) | Ve stejné knize rozklikneme Field camera. County Rescue zůstává aktivní a svítilna má stále svoji vlastní úpravu. |
| [Výstroj na stěně](duo-cabinet.jpg) | Pořadí i vzhled na panelu odpovídají inventáři. Svítilna je v první pozici, fotoaparát ve čtvrté. |
| [Jiný výjezd do stejného kina](duo-case.jpg) | Spis N216-AAAAU-A začíná jinou otázkou než N216-AAAAA-A. V obou případech má hráč při otevření nula nálezů. |
| [První pozice v ruce](duo-view.jpg) | Vlevo od ostatních nástrojů je vidět ikona svítilny. V terénu má na těle stejný jantarový kroužek jako v kufru. |
| [Čtvrtá pozice v ruce](duo-field-camera.jpg) | Po přepnutí se objeví oranžové okraje a tyrkysové tělo fotoaparátu z náhledu. |

### Co ověřil druhý proces

1. Otevřel **K** a zkontroloval oba nezávislé výběry **Equipped**. Stav obou nástrojů odpovídal záznamům v profilu i čtyřem fyzickým instancím ve služebně. Pro snímky kufru a panelu test přemístil inspekční kameru, potom vrátil pohled postavě.
2. Vyjel bez placené služby. V deníku zůstala k dispozici úvodní otázka i při nule Coins. Po zavření deníku test přepnul ze svítilny na fotoaparát a zpět.
3. Postava ušla 65,61 m. První nalezená listina směřovala k registru v jiné místnosti než u `N216-AAAAA-A`. Skript měl předem dané dva typy listin. K oběma došel přes průchozí části scény a použil běžnou interakci. Otevřel jejich ruby, připnul vlastní dvouřádkovou otázku, otevřel mapu a vrátil se k porovnání. Tady kratší test končí. Obsah listin a další trasa zůstávají neveřejné.

### Technický záznam Field 02

Volba **K → Flashlight → Night Shift → Buy & equip → Confirm** odečetla 25 Coins. Následně **Field camera → County Rescue → Buy & equip → Confirm** odečetla dalších 55. Po novém spuštění se oba nákupy zachovaly. Hra i test mají samostatný datový adresář. Test načetl pouze kopii určeného zkušebního profilu.

| Běh | Délka podle vzorků | Zachycené obrázky | Dekódované snímky | Ztracené vzorky zvuku | Kód ukončení |
|---|---:|---:|---:|---:|---:|
| Dva nákupy | 20,693 s | 421 | 497 | 0 | 0 |
| Restart a druhá trasa | 126,997 s | 2 583 | 3 048 | 0 | 0 |

FFmpeg oba soubory celé dekódoval. Obraz H.264 má 1280 × 720 při 24 snímcích za sekundu. Přímý zvuk herní sběrnice Master má 48 kHz, dva kanály a kodek AAC. Obraz trvá o 15,0 a 2,67 ms déle než původní zvuk. Delší načítání se v záznamu projeví podržením posledního dostupného obrazu. Herní čas jsme neurychlili.

| Soubor | SHA-256 |
|---|---|
| `Odlozene-spisy.exe` | `e2c48fe71eea0350ce56ac6816978121aa4f06516c791a4b08dc11e32e348530` |
| `Odlozene-spisy.pck` | `b05fe9f2a22a9ae27cdc2b6a502fbd1829c7c0a0c96d8937770985f9293b004f` |
| [Nákup ve výdejně](../book/volba.mp4) | `13785a24bf2c2a0dee14e66c7d9b5468bf1923b8a57ac6b0cd96cbbef1b9de1f` |
| Soukromý klip `duo02/restart/restart.mp4` | `89080bd9fc033e9f4c2b3c649b3e4124d1fa3c975a641dcc2851a190b5ea2244` |

### Celý průchod N216-AAAAA-A a chyba vykreslování

**Případ se podařilo uzavřít. Kontrola chyb vykreslování neprošla.** Stejný export Field 02 z `1f3ac852` jsme spustili na čistém odděleném profilu v okně 1280 × 720. Automatický průchod využil geometrii scény k plánování cesty a získané údaje k sestavení odpovědí. Postava ušla 593,38 m, získala všech 29 důkazů a přiložila 11 k protokolu. Hra uznala obě odpovědi a po návratu do služebny se výsledek znovu otevřel v archivu. Zkouška nevypovídá o výkonu při 1080p High ani o prvním dojmu nezávislého hráče.

Při průchodu pokladnou kina a po zavření listiny Godot 4.7.2 na RTX 4060 Laptop GPU zaznamenal **34 chyb** `Parameter "uniform_set" is null` ve funkci `RenderingDevice::draw_list_bind_uniform_set`. Podle časových značek připadlo pět hlášení na 85,5–90,75 s a dalších 29 na 90,75–95,75 s. V tomto rozmezí jsme při dekódování nezjistili černý obraz, nehybný obraz delší než půl sekundy ani ticho. Na 14 kontrolních snímcích z 84.–97. sekundy nebyla vidět zjevně chybějící část scény. Krátkou vadu mezi snímky nelze vyloučit. Příčina zůstává otevřená.

Hra skončila s kódem 0. Kontrolní skript kvůli hlášením vykreslovače skončil s kódem 1. FFmpeg spojil obě zachované celé stopy bez střihu a překódování. Soukromý záznam `film04/walk/walk.mp4` má 129 040 686 bajtů a SHA-256 `18f6733765860b642fe1e34e8c3e688dd8387f319b81fc50e1696a806f8ba67b`.

- Z 10 242 zachycených obrázků vzniklo 11 159 dekódovatelných snímků při 24 fps. Při čekání na další obraz se poslední snímek opakuje podle hodin zvuku. Jeden zcela černý snímek byl při odjezdu a čtyři na konci. Při návratu do služebny obraz téměř zčernal v čase 458,75–459,38 s.
- Záznam Master má 22 317 056 dvojic vzorků při 48 kHz, tedy 464,939 s. Záchyt nehlásil vynechané vzorky. Rozdíl délek stop činí 19,67 ms.
- Úroveň pod −80 dB po dobu alespoň 80 ms jsme zachytili během načítání (5,18–12,26 s), úvodu (21,49–25,41 s), práce s přílohami a kontrolou protokolu (417,80–424,15 s), potvrzení odchodu (453,62–454,67 s) a při ukončení (464,79–464,94 s). Samotné měření nerozliší záměrnou pauzu od chybějícího zvuku ve hře.

## Field 01 · Dřívější provedení a profil se 40 Coins

Při dvou spuštěních stejného exportu se vzhled svítilny uložil po jediném odečtení **25 Coins**. Po novém spuštění i po návratu z deníku zůstalo **15 Coins**.

| Krok | Co je vidět na snímku |
|---|---|
| [Služebna před nákupem](office.jpg) | Původní testovací profil hlásí úroveň 2, 150 XP a 40 Coins. Klávesou K se otevírají úpravy výbavy. |
| [Potvrzení částky](confirmation.jpg) | Svítilna Night Shift stojí 25 Coins. Před potvrzením pořád zbývá celých 40. Hra dopředu uvádí, kolik po nákupu zůstane. |
| [Jeden odpis](paid.jpg) | Po potvrzení se u svítilny objeví Equipped. Hra uložila změnu z 40 na 15 Coins a vystavené svítilny ve služebně dostaly stejnou úpravu. |
| [Po novém spuštění](restart.jpg) | Druhý proces načetl stejný profil s 15 Coins. Night Shift zůstává na svítilně a ostatní nástroje mají původní povrch. |
| [Volitelná konzultace](aid.jpg) | Výjezd z archivu umožní prohlédnout čtyři služby. Konzultace by stála 10 Coins. Před výjezdem jsme volbu přepnuli zpět na None a zůstalo všech 15. |
| [Úvodní spis v kině](intro.jpg) | Zadání pro začátečníka uvádí známá fakta, otázku a místo, kde začít. Snímek zachycuje okamžik před převzetím spisu. |
| [Svítilna v terénu](hand.jpg) | Na první pozici je svítilna. Jantarový kroužek z náhledu je vidět i na drženém nástroji a na jeho ikoně. |
| [První otevření deníku](case.jpg) | Klávesa J otevře spis. Ještě před prvním nálezem jsou vidět úvodní otázka, první vodítko, postup kariéry a nulový počet důkazů. Obě stránky lze posouvat. |
| [Zpět ve foyer](release.jpg) | Po zavření deníku se vrátí pohyb i ovládání nástrojů. Úvodní pokyny zůstávají nad inventářem. |

### Rozsah kontroly

- Automatizovaný průchod v kopii exportu s externím testovacím skriptem přes `override.cfg`. Soubory EXE a PCK měly před spuštěním shodný SHA-256 s exportem `field01`.
- Test dostal pouze kopii herního testovacího profilu s již vydělanými 40 Coins. Oba procesy používaly shodný oddělený datový adresář. Test prohlédl položku v historii transakcí i dostupný zůstatek.
- Po restartu byla úprava aktivní v nabídce, na obou modelech svítilny ve služebně i v ruce postavy. Test prošel čtyři možnosti asistence a před výjezdem volbu zrušil. Placenou službu v tomto průchodu nečerpal.
- Po zavření deníku postava ušla 49,44 m. Automatizace pro navigaci četla geometrii úrovně. Nálezy získala interakcí ve scéně. Otevřela rub dvou listin, napsala dvouřádkovou poznámku klávesami, připnula ji, otevřela mapu a vrátila se k poznámce. V porovnání zvolila druhou listinu přes výběrové pole. Po zavření porovnání se vrátilo ovládání pohybu.
- Oba procesy skončily s kódem 0. Obrázky přímo z herního okna mají 1920 × 1080. Snímky získaných důkazů a poznámky zůstávají soukromé.
- Jde o kontrolu rozhraní a profilu. Případ v tomto běhu končí při porovnání listin. Samostatnou hru člověka, výsledek obvinění ani výkon tento průchod neposuzuje.

### Sestavení

Godot 4.7.2 · Vulkan 1.4.357 · Forward+ · NVIDIA GeForce RTX 4060 Laptop GPU · pevný simulační krok `--fixed-fps 60`.

| Soubor | SHA-256 |
|---|---|
| Odlozene-spisy.exe | `e2c48fe71eea0350ce56ac6816978121aa4f06516c791a4b08dc11e32e348530` |
| Odlozene-spisy.pck | `ff02d801a5e27c71d3b7a9ccfbe0ea22438e2d79e092ed69da7f65a8984cbeba` |


### Jak ověřit výbavu a návrat do hry

1. Na odděleném testovacím profilu se 40 Coins otevřete ve služebně **K**, vyberte **Flashlight → Night Shift → Buy & equip**. Zkontrolujte zůstatek před potvrzením. Teprve po **Confirm** má ukazovat 15 Coins.
2. Ukončete hru a spusťte ji se stejným testovacím profilem. V **K** ověřte **Equipped** a 15 Coins. V archivu zadejte `N216-AAAAA-A` a projděte položky **Optional service**. Před odjezdem nastavte **None**.
3. Po převzetí spisu otevřete **J → Case**. Zkontrolujte počáteční otázku a počet nálezů. Zavřete deník a vyzkoušejte pohyb. [Pohled do foyer po zmizení úvodních pokynů v rozlišení 1280 × 720](field-720.jpg) ukazuje stejný jantarový kroužek na nástroji a na ikoně.
4. Najděte dva záznamy, otočte je a k jednomu přidejte poznámku přes **Add note → Pin**. Otevřete a znovu zavřete mapu klávesou **M**. Přes **Open reverse → Compare** vyberte druhý záznam a ověřte současně oba ruby i text poznámky.

### Samostatné záznamy obrazu a zvuku

Druhý test stejného Windows exportu proběhl v rozlišení 1280 × 720 bez pevného simulačního kroku. Dva samostatné procesy zachycují nákup a stav po restartu. Tyto klipy spojuje tentýž oddělený profil. V druhém klipu je vidět i obsah listin, proto videa zůstávají mimo veřejnou galerii.

| Běh | Délka podle vzorků | Zachycené obrázky | Dekódované snímky | Ztracené vzorky zvuku | Kód ukončení |
|---|---:|---:|---:|---:|---:|
| Potvrzení nákupu | 10,901 s | 233 | 262 | 0 | 0 |
| Restart, výjezd a porovnání | 84,981 s | 1 661 | 2 040 | 0 | 0 |

Záznam začíná ve služebně. Pomocný skript čte obraz po vykreslení a zvuk přes `AudioEffectCapture` na herní sběrnici Master. FFmpeg průběžně kóduje obraz do H.264. Časová osa má 24 snímků za sekundu a řídí se počtem vzorků zvuku. Když není k dispozici nový snímek, například během načítání, zůstává na obrazovce předchozí obraz. Zvuk má dva kanály, 48 kHz a kodek AAC.

FFmpeg dekódoval všechny obrazové i zvukové stopy obou MP4 bez chyby. Počet výstupních snímků odpovídal záznamu. Rozdíl mezi délkou obrazu a délkou původního herního zvuku činil 15,33 ms a 18,67 ms. Tyto údaje popisují délku souborů. Srozumitelnost zvuku a odezvu na jednotlivé akce musí posoudit posluchač.

| Soukromý klip | SHA-256 |
|---|---|
| `purchase.mp4` | `cd7cb0687fea07dd8120daa157c7b7635a5ca3f294cea6e36455f483e562ca2a` |
| `restart.mp4` | `dd53892ff6dcfb8ba355e6818d77c493ec145cc5a58f4e94c5f89417aa3ae42f` |
