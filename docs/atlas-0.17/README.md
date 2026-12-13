# Noční služba · 0.17-dev I

[**Windows x64**](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/a09ff830407ef81e1347dd9d3371b8e1bd7ebf44) · [Video s herním zvukem](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/0c8651f5dda5637accd149b8c824aad0f1b2a303/docs/atlas-0.17/sluzba.mp4) · [Zdroj hry](https://github.com/Rhazux/3D-Horror-Game/commit/8a9e70a0e3dd10b7d7798b25c23e328740e38357) · [Spuštění galerie](index.html) · [Výsledky](vykon.md) · [Interaktivní grafy](vykon.html) · [Odběry a nástěnky](interakce.md)

Pro offline prohlížení rozbal celý atlas a otevři `index.html`. Posuvník porovnává 193 dvojic. Mezi snímky lze přecházet šipkami, detail zavírá Esc. Názvy osob a důkazy se na obrazovkách hry objevují. Výsledky obvinění jsou v oddělené části.

![Nástěnka](images/hq-10-cork.jpg)

## Co vyzkoušet

- **Nový výjezd.** Ve služebně použij Space. Vyber adresu a obtížnost. První mapa je původní nemocnice sv. Anny. Plán otevře M a terminál J. Vykreslený snímek ze čtyř míst slouží i při načítání. [Pokyny pro první hraní](playtest.md).
- **Dvě různé otázky.** Zvaž, čeho se člověk dotkl a co měl prokazatelně u sebe v rozhodném čase. Pro porovnání sleduj reference na lístcích, rub listiny, datum fotografie i záznamy o pohybu. Seznam lidí v případu nezaručuje, že všichni zůstali uvnitř.
- **Práce po návratu.** Ve spisu zůstávají nalezené doklady. Vlastní obvinění se odevzdává až u východu. Volba pro uložení a návrat na služebnu dovolí pokračovat později. V archivu zkontroluj zvlášť správnost odpovědí a úplnost příloh.

## Proč vzniklo sestavení I

Při prvním otevření na služebně se přístroj připravoval až po stisku J. Ve verzi I je už připravený. Při fotografování se komprese JPEG přesunula na samostatné vlákno. [Porovnání jednotlivých úkonů](interakce.md) ukazuje zlepšení i zbývající prodlevu. Soubor zůstal čitelný také při zavření během zápisu. [Archiv měření před změnou](data/verze-H/vykon.md).

## Před změnou a po ní

| Před | Po |
|---|---|
| ![Pohovka před](images/old-specimen-sofa.jpg) | ![Pohovka po](images/specimen-sofa.jpg) |
| ![Čekárna před](images/old-audit-1-R-a.jpg) | ![Čekárna po](images/audit-1-R-a.jpg) |
| ![Před výjezdem](images/old-hud-arrival.jpg) | ![Po opravě lišty](images/hud-arrival.jpg) |

[Skutečné modely včetně zdrojů](modely-0.17.md) · [Inventura před změnou](modely.md) · [Konstrukce dveří a oken](data/swingE.txt) · [Krytí a osazení](vykreslovani.md) · [Seznam snímků po skupinách](data/gallery.json)

**Původ obrazů.** Kancelář, výbavu a HUD jsem zachytil znovu po opravě první příručky a fotografování ve Windows PCK 3b02e5e6. Místnosti, ostatní stránky, 48 scén a video pocházejí z 9047fbe3 před touto opravou. Pozdější úprava neměnila mapy ani modely. Nový výjezd na videu N114-3W55F-E používá nacvičené běžné vstupy, bez přenášení aktéra a doplňování důkazů. Obsahuje docházku, její druhou stranu, pokoj 104, práci štětcem, dvě laboratorní karty a návrat. Video končí uložením. Na fotografiích místností se kamera pohybuje nezávisle na hráči. Ukázkové kusy nábytku jsou pro kontrolu vložené do stejné recepce. Pohledy před změnou využívají archivní materiály vývojové řady 0.16.2. Šedá diagnostická vrstva je z 54440de8. Samostatné hry vyšly z dřívějších pracovních verzí uvedených v [zápisu se spoilery](hrani.md).

## Rozsah kontrol

| Kontrola | Výsledek a meze |
|---|---|
| [Stažený archiv](data/windows.json) | Všech 17 souborů včetně licencí souhlasilo. [Start](data/startI.txt) a [režim obnovy](data/recoveryI.txt) proběhly bez přidaného ovladače. |
| [39 unikátních technických vyšetřování](data/casesI.csv) | 16 nových kombinací, 17 dřívějších zkoušek včetně N223-AD5JS-A a šest dalších kódů. Automatický průchod bez zobrazení, včetně ověření zápisu výsledku, 1 588 údajů o umístění a bodů v profilu. Úplný [log pro vývojáře obsahuje řešení](data/spoilery/casesI.log.gz). Nuly ve sloupci save_checks se týkají oddělené zkoušky dveří. |
| [Generátor](generator.md) | 10 000 případů a dalších 100 v historii jednoho hráče. [262 kódů](data/codesH.txt) a [160 kontrol registru](data/peopleH.txt). Samostatné testy v Godotu. |
| [Windows, 48 scén](data/sitesH.csv) | Tři sady 4 × 4, celkem 336 evidovaných značek a 48 úspěšných vyvolání zvukové události. Nejde o 48 vyřešených případů ani poslech člověkem. |
| [Samostatné průchody](hrani.md) | Dva z osmi prvních protokolů agentů byly celé doložené. Všechny odpovídající kódy jsou i v technické sadě. Člověk zatím nehrál. |
| [Dveře, změna monitoru a 32 návratů](stabilita.md) | Fyzický průchod oběma směry u 32 dveří v simulaci, kontrola stavu po obnovení. Ve Windows proběhla smyčka 32 návratů před i po úpravě příručky. Několikahodinová hra s rostoucím archivem zůstává otevřená. |
| [Nástroje](data/kitI-run.txt) a [služebna](data/officeI-run.txt) | Svítilna, fotoaparát, stěr, otisk, vlákna a šňůra, obě tabule, uložení poznámek. [14 kontrol HUD](data/welcomeI-run.txt). [Předvolby](data/displayH.txt) jsou ověřené funkčně na jednom zařízení. |
| [Původ souborů](data/provenance.csv) | U 13 starších grafických zdrojů zbývá dohledat původ. Před veřejnou betou je potřeba dokončit kontrolu práv a kompatibility. |

## Co přesně lze v atlasu zkontrolovat

Pohyb po trase se měří při skutečném vykreslování na notebooku. Zkoušky výbavy mají vlastní záznam, který odděluje nastavení výchozí pozice od práce hráče. Snímky pro porovnání místností, časované průchody a přehrání videa používají odlišné postupy. [Technický popis s odkazy na ovladače](vykon.md). Galerie a grafy fungují lokálně. Odkazy na zdrojové soubory vedou do repozitáře.

## Otevřená místa

Některé menší provozní místnosti mají stále podobné vybavení. Na kontrolním pohledu B v pokoji 104 stíní zástěna. Rozpoznání více listin na stejném stole a orientaci v nedatovaných záznamech je potřeba ověřit s novými hráči. Kontrolní kamera nenahrazuje detailní ruční prohlídku všech variant. Samostatné měření výkonu každé varianty světel, skutečná změna DPI, Alt+Tab při hraní a starší grafiky nejsou doložené. Tato verze je vývojová, není vydaná na Steamu.

SHA-256 staženého ZIPu `1c0f9db8d4f6f8118a89f896781f0cfb0a6d6ccf489994ff51752d982433098f`

SHA-256 PCK `3b02e5e61b2afdf3b856330f7efdecb7c79eb7592eb224130ed6174126a44525`
