# První snímek a nejpomalejší snímek při práci

[Hlavní trasy](vykon.md) · [Výpočty po jednotlivých bězích](data/interakce/summary.json) · [Časy všech snímků včetně přechodů](data/interakce/) · [Příprava ovladačů](https://github.com/Rhazux/3D-Horror-Game/blob/feccc0adb66b70ecdaa1d3baa86e4a29a65f9774/tools/latency/field_017/instruments.py)

Na stejném notebooku jako při hlavním měření, nativních 1920 × 1080 High. Tři dvojice na síti, střídavě v pořadí A→B, B→A, A→B. V každém páru je A stažená 0.16.2-dev a B stažená 0.17-dev I. Každý běh otevřel vlastní prázdný profil. Všechny časy jsou v milisekundách. První sloupec s časy porovnává interval končící prvním dokončeným snímkem po odeslání vstupu. Druhý porovnává nejdelší snímky v celém úseku. V obou případech se bere prostřední hodnota ze tří spuštění. Poslední sloupec obsahuje všechna tři maxima nové hry v časovém pořadí. Měření mezi dvěma signály frame_post_draw zahrnuje i část času před vstupem a neříká, kdy se rozsvítil skutečný displej.

| Úkon | První snímek A → B | Maximum A → B | Maxima B v jednotlivých bězích |
|---|---:|---:|---:|
| Baterka | 6,76 → 6,88 | 8,77 → 8,20 | 8,16 / 8,20 / 9,04 |
| Fotoaparát do ruky | 6,84 → 6,84 | 7,10 → 7,14 | 7,22 / 7,14 / 7,11 |
| Pořízení snímku | 6,94 → 6,90 | 42,65 → 16,20 | 15,24 / 17,20 / 16,20 |
| Stěrová tyčinka do ruky | 6,71 → 6,80 | 6,95 → 7,00 | 7,21 / 6,93 / 7,00 |
| Odběr krve | 6,76 → 6,81 | 8,63 → 8,86 | 8,86 / 8,61 / 8,89 |
| Štětec do ruky | 7,14 → 7,17 | 10,25 → 9,63 | 10,24 / 9,63 / 7,57 |
| Sejmutí otisku | 7,28 → 7,14 | 9,16 → 9,06 | 9,06 / 8,62 / 10,50 |
| Pinzeta do ruky | 6,76 → 6,76 | 7,02 → 7,03 | 7,03 / 7,24 / 7,03 |
| Odběr šňůry | 6,75 → 6,83 | 8,52 → 8,70 | 8,70 / 8,49 / 8,71 |
| Páska do ruky | 6,90 → 6,87 | 7,09 → 7,18 | 7,18 / 6,97 / 7,24 |
| Odběr vlákna | 6,85 → 6,84 | 10,20 → 10,40 | 10,53 / 10,40 / 10,39 |
| Otevření plánování | 3,42 → 3,65 | 3,90 → 3,90 | 3,89 / 3,90 / 4,02 |
| Výběr adresy | 2,81 → 2,74 | 3,21 → 3,10 | 3,10 / 2,98 / 3,38 |
| Druhá tabule | 2,73 → 2,78 | 3,00 → 3,06 | 3,14 / 3,06 / 2,97 |
| Volba obtížnosti | 2,69 → 2,76 | 3,66 → 3,61 | 3,61 / 3,75 / 3,09 |
| Příručka na služebně | 155,24 → 13,72 | 155,24 → 13,72 | 13,72 / 12,38 / 14,05 |


## Proč se změnilo první otevření a fotografování

Při prvním měření [pracovní verze H](data/verze-H/interakce.md) měla příručka medián nejdelšího snímku 151,32 ms a fotografování 45,20 ms. Hlavní trasy po budovách tak dlouhé snímky neukázaly. Proto je potřeba hodnotit práci s předměty zvlášť.

Ve zkušebním exportu aa33864f [s časovými značkami](data/PP-tools.txt) zabralo převzetí obrazu z GPU 14,879 ms, komprese a uložení JPEG 19,998 ms a zápis záznamu 1,581 ms. [První sestavení přístroje s rukama](data/PP-office.txt) samo o sobě trvalo 22,791 ms. Zbývající čas prvního zobrazení nelze jen z těchto údajů přiřadit konkrétnímu shaderu.

Ve verzi I se přístroj připraví už při načtení kanceláře. Mimo otevřenou příručku se jeho obraz po úvodním vykreslení nepřepočítává. Spotřebuje [více videopaměti na služebně](stabilita.md). JPEG nyní ukládá oddělené vlákno, na hlavním zůstala práce se scénou, převzetí obrazu a záznam do případu. Profil hry se uloží až po dokončení souboru. [Událost zavření během zápisu](data/closeI-run.txt) byla vyvolaná při aktivní kompresi. Následně se načetl JPEG 1920 × 1080 a jeho název se v uloženém spisu objevil jednou. [Ovladač zkoušky](https://github.com/Rhazux/3D-Horror-Game/blob/feccc0adb66b70ecdaa1d3baa86e4a29a65f9774/tools/latency/field_017/shutter_close.gd) používá izolovaný profil.

V opakování proti 0.16.2-dev vyšel medián maximálního času snímku u příručky o 91 % nižší a u fotografie o 62 % nižší. U fotografie zůstává snímek přes 8,33 ms ve všech třech pokusech. Otevření tabule zůstalo na 3,90 ms. U odběrů jsou rozdíly v desetinách milisekundy. Jde o čas jednotlivého snímku při akci, délku celé animace hráč vnímá zvlášť.

## Průběh zkoušky

- N113-AFUXB-A v nemocnici, aby obě verze dostaly stejný spis. Ovladač postavil postavu k jednotlivým očíslovaným stopám a před přepnutím výbavy ověřil skutečnou výzvu. Tato změna pozice je v datech oddělená jako frame_evidence. Ovladač použil klávesy nástrojů, tlačítko myši a E. Každé spuštění uložilo jednu fotografii a získalo všechny čtyři fyzické stopy. Měření odběru zahrnuje i následující animaci a případné automatické otevření obrazovky. Test přístupu chůzí má samostatné záznamy.
- Na služebně otevřel ovladač nástěnku akcí Space, klikl na fotografii třídírny v promítnutém prostoru a přešel k přípravě výjezdu. Ověřil uchování zvolené obtížnosti, uzavření tabule a otevření příručky. Štítek journal zahrnuje i její zavření.
- Snímky pro galerii se během zkoušky neukládaly. Zůstává plná funkce herního fotoaparátu. Zápis měřicích dat proběhl až po odpojení čítače. Časy krátkých úseků závisejí na okamžiku v rámci snímku. Jediný pomalý snímek není důkaz soustavného problému ani jeho příčiny.
