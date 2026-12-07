# 0.13 – ověřené etapy

## Angličtina a historické spisy

Výchozí revize a1da046, zabalená hra e906e07. U S23-AAADL-A byly česky úvodní hlášení, první úkol, místnosti, rub fotografie, výpověď klarinetisty, závěr z označené židle i vysvětlení po odchodu. Anglické zobrazení nyní vychází z uložené formulace. Záznam o výhledu popisuje stín a výslovně vylučuje identifikaci tváře i postavy. Hra zachovává vlastní jména, hráčovy poznámky, přiřazení příloh a původní fakta.

Godot 4.7.2 na Windows s parametrem --language cs prošel exportovaný PCK. Kontrola 12 historických vzorků a generovaných spisů pokryla 141 případů, šest rodin a všech 16 variant. S23-AAADL-A skončil výsledkem 4/4 po 196 metrech chůze. N222-AAAAB-A skončil doloženým obviněním po 196 metrech a 24 kliknutích. Zachycení textu na vykreslení a v každém snímku zaznamenalo 278 a 417 různých textů. Historický export vytvořil dva rozdílné uzavřené pokusy a jeden rozehraný. Nový proces otevřel oba výsledky, zachoval prázdnou odpověď, české poznámky i důvod připnutí. Fokus výsledku byl při odebrání obrazovky bez varování.

Automatizovaný průchod používá testovacího řešitele. Samostatné lidské hraní zůstává otevřené.

## Odezva deníku

Etapa angličtiny je v revizi 00a038f. Na N242-AAAA4-A před změnou opakovaně dominovalo vytvoření dvaceti tlačítek jmen (9–11 ms). Expert používá textový seznam, k otevření nenačítá dvacet portrétů. Fonty se načítají při vytvoření deníku. Opakovaně se teď využívají jednotlivé ovládací prvky, dohledané profese a záznamy. Rozečtený dokument již nevyvolá okamžité druhé překreslení.

Windows, RTX 4060 Laptop, Forward+, nezměněné High, N242-AAAA4-A. Z otevřeného deníku uplynulo od volby People po frame_post_draw v původním exportu 26,7 ms. V novém PCK byla první tři měření 20,5 / 19,4 / 21,6 ms a s velkým písmem 20,0 ms. Dokument 46,8 → 36,7–39,2 ms, laboratoř s prvním hromadným porovnáním 45,7 → 27,6–28,9 ms. Původní číslo 50,1 ms z dlouhé procházky zahrnuje zároveň otevření deníku na předchozí stránce a přepnutí na People. Obojí je třeba reportovat samostatně.

CompositorEffect na hráčově kameře odečetl interní 3D rozměr 1920 × 1080 i cílový 1920 × 1080. Win32 GetClientRect hlásil 1920 × 1082 při 96 DPI, Godot velikost okna 1920 × 1080, logické plátno 1600 × 900 a textura kořenového viewportu 2304 × 1296. S vypnutým škálováním plátna byly logický viewport, textura a 3D buffer všechny 1920 × 1080. Načítání a paměť zahrnují celou scénu. Vrchol working set do převzetí spisu byl před změnou 1709 MiB a poté 1663–1685 MiB. Testovací sonda je v src/tests/journal_latency.gd.

## Prostředí, přehrávač a Windows export

Etapa odezvy deníku je v revizi 035e66c. Na příjmu jsou dvě místa pro předání dokumentu, pracovní desky s policemi zezadu, čekací židle a opotřebený běhoun. Operátor má osvětlené zdířky, telefon a polici s provozní knihou. V zásobování vede dvojice tras přes betonovou podlahu mezi regály s bednami k válečkovému výdejnímu pultu. V kapli stojí malý nástroj s píšťalami a klaviaturou, zkušebna má notové stojany. Snímek fyzického dokumentu pochází z hráčovy kamery při aktivní baterce. Otevřený list se čte v deníku.

Při srovnání svědkovy židle v S23-AAADL-A se ukázala chyba předchozího exportu. Stisk E dokázal postavu tentýž okamžik posadit i zvednout, přestože test průsečíku s paravánem vyšel správně. Opravená kamera zůstala v pozici (9,875; 1,180; 6,325) až do dalšího stisku. Stejnou přímku k bodu (14,575; 1,000; 2,125) blokoval paraván před i po úpravách.

Přehrávač přenáší přesah snímku za bod B, zahraje značku přímo na A a titulek časuje podle události. Párová stopa N322-AAABE-A nyní přehrává dvě zabzučení a cvaknutí, které popisuje přepis. Obě časové značky (21:54:32 a 21:49:40) prošly testem. Na Windows byla pořízena šestice skutečných nahrávek herního mixu přes WASAPI. Čtyři prostorové zdroje překročily hranici smyčky při přechodu mezi místnostmi. Subjektivní poslech a slepé hraní člověkem zůstávají otevřené.

Ve zdrojovém exportu e906e07 se při třech návratech do menu drželo osm zvukových uzlů a sedm aktivních zdrojů. Windows přesto při běžném Quit v rychlém testu hlásily 15 živých instancí a 4 prostředky. Úklid před ukončením odstranil hlášení běžného Quit. Vynucený --quit-after obchází obsluhu tlačítka. Přesná měření a obrazové porovnání jsou ve finálním předání.

## První otevření dokumentu

Samostatná sonda naměřila v prvním dokumentu 17,16 ms při načtení textury psacího papíru. Hra nyní připraví přední a zadní stranu listu během načítání případu. Výsledky konečného balíčku jsou v [přejímce](../technika/prejimka-v0-13-beta.md).
