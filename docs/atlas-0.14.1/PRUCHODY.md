# Od nálezu po archiv · technická přejímka

[Atlas](README.md) · [Matice CSV](data/matice.csv) · [Výpisy průchodů](data/pruchody/) · [Další kontroly](data/kontroly/) · [Reprodukce](REPRODUKCE.md)

**16 ze 16 současných kombinací prošlo.** Na každé ze čtyř adres vznikl jeden případ pro každou obtížnost. Postava během těchto 16 výjezdů urazila souhrnně přibližně 6,48 km a ve spisech se zobrazilo 314 položek. Počty zahrnují také výchozí podklady. Všechny výsledky odpovídají rozbalenému balíku 0.14.1-dev a herním zdrojům `22e21f7`.

Pohyb zajišťuje hledání cesty přes kolizní svět. Ovladač zná cílové souřadnice, získává důkazy interakcí ve scéně, pracuje se zjištěními v J a při návrhu odpovědí využívá `known_for_solver()`. Připojí oporu, dojde k východu, odevzdá spis a po návratu otevře výsledek v archivu. Ověřuje shodu run_id s odevzdaným spisem a úplnost bodů při odevzdání. Záznam BLOCK ukazuje neúspěšný pokus o pohyb, po kterém mohl ovladač zvolit jinou cestu. Nelze z toho odvodit, zda hráč bez nápovědy všude pochopí další krok. Výpisy v odkazech obsahují názvy nalezených stop.

| Mapa | Obtížnost | Výpis | Osob | Položek | m | Body | Archiv |
|---|---|---|---|---|---|---|---|
| St. Anne’s Hospital | Beginner | [N113-AAG6L-A](data/pruchody/check-N113-AAG6L-A.txt) | 6 | 18 | 513.2 | 2/2 | PASS |
| St. Anne’s Hospital | Investigator | [N123-AAG6M-A](data/pruchody/check-N123-AAG6M-A.txt) | 8 | 19 | 442.1 | 2/2 | PASS |
| St. Anne’s Hospital | Specialist | [N133-AAG6N-A](data/pruchody/check-N133-AAG6N-A.txt) | 12 | 22 | 534.4 | 3/3 | PASS |
| St. Anne’s Hospital | Expert | [N143-AAG6P-A](data/pruchody/check-N143-AAG6P-A.txt) | 20 | 24 | 512.7 | 3/3 | PASS |
| Greywick Picture House | Beginner | [N213-AAG6Q-A](data/pruchody/check-N213-AAG6Q-A.txt) | 6 | 16 | 349.0 | 2/2 | PASS |
| Greywick Picture House | Investigator | [N223-AAG6R-A](data/pruchody/check-N223-AAG6R-A.txt) | 8 | 18 | 314.6 | 3/3 | PASS |
| Greywick Picture House | Specialist | [N233-AAG6S-A](data/pruchody/check-N233-AAG6S-A.txt) | 12 | 19 | 329.0 | 3/3 | PASS |
| Greywick Picture House | Expert | [N243-AAG6T-A](data/pruchody/check-N243-AAG6T-A.txt) | 20 | 21 | 295.0 | 4/4 | PASS |
| North Quay Sorting Office | Beginner | [N313-AAG6U-A](data/pruchody/check-N313-AAG6U-A.txt) | 6 | 19 | 411.4 | 2/2 | PASS |
| North Quay Sorting Office | Investigator | [N323-AAG6V-A](data/pruchody/check-N323-AAG6V-A.txt) | 8 | 17 | 342.3 | 2/2 | PASS |
| North Quay Sorting Office | Specialist | [N333-AAG6W-A](data/pruchody/check-N333-AAG6W-A.txt) | 12 | 21 | 428.0 | 4/4 | PASS |
| North Quay Sorting Office | Expert | [N343-AAG6X-A](data/pruchody/check-N343-AAG6X-A.txt) | 20 | 23 | 449.3 | 3/3 | PASS |
| Blackthorn Chapel | Beginner | [N413-AAG6Y-A](data/pruchody/check-N413-AAG6Y-A.txt) | 6 | 17 | 314.6 | 3/3 | PASS |
| Blackthorn Chapel | Investigator | [N423-AAG6Z-A](data/pruchody/check-N423-AAG6Z-A.txt) | 8 | 19 | 359.9 | 2/2 | PASS |
| Blackthorn Chapel | Specialist | [N433-AAG62-A](data/pruchody/check-N433-AAG62-A.txt) | 12 | 20 | 490.4 | 4/4 | PASS |
| Blackthorn Chapel | Expert | [N443-AAG63-A](data/pruchody/check-N443-AAG63-A.txt) | 20 | 21 | 398.2 | 3/3 | PASS |

## Pět dalších spisů

| Mapa | Výpis | Položek | m | Body | Archiv |
|---|---|---|---|---|---|
| St. Anne’s Hospital | [N113-AAA8T-A](data/pruchody/check-N113-AAA8T-A.txt) | 17 | 388.8 | 3/3 | PASS |
| Greywick Picture House | [N213-AD4CK-A](data/pruchody/check-N213-AD4CK-A.txt) | 19 | 488.4 | 2/2 | PASS |
| North Quay Sorting Office | [N313-AD885-A](data/pruchody/check-N313-AD885-A.txt) | 20 | 389.3 | 2/2 | PASS |
| Blackthorn Chapel | [N413-AED43-A](data/pruchody/check-N413-AED43-A.txt) | 17 | 288.5 | 2/2 | PASS |
| Greywick Picture House | [N223-AD5JS-A](data/pruchody/check-N223-AD5JS-A.txt) | 21 | 340.5 | 2/2 | PASS |

## Kontroly hranic

- dalších 16 průchodů nastavilo dřívější příznak field_mode=night. Stejné adresy používají sjednocenou atmosféru. Jde o kontrolu příznaku na připravených případech. Staré hráčské profily zůstaly stranou.
- V nemocnici u spisu N113-AAA8T-A dal [prázdný protokol](data/kontroly/neg-empty-N113-AAA8T-A.txt) 0/3, [chybná odpověď](data/kontroly/neg-wrong-N113-AAA8T-A.txt) 2/3 a [chybějící podpora](data/kontroly/neg-weak-N113-AAA8T-A.txt) 0/3. Hra rozlišila vysvětlení.
- [N323-AAG6V-A](data/pruchody/check-N323-AAG6V-A.txt) skončil 2/2 i při chybě `Parameter "t" is null` v bezgrafickém vykreslování. [Opakování](data/kontroly/retest-N323-AAG6V-A.txt) opět skončilo 2/2, bez této chyby. Příčina je otevřená.
- [Rozvržení J a archivu](data/kontroly/read6.txt) prošlo při 20 osobách a velkém písmu v 720p, 1080p i 1440p. [Služebna 720p](data/kontroly/office720.txt) a [1080p](data/kontroly/office1080.txt) prošly výběrem adresy, rozkazem a knihou.
- [Opakované návraty](data/kontroly/loops4.txt) testují zatížení scén, J a autosave v jednom procesu. Po čtvrtém návratu vykazovala služebna 819 uzlů, 340 prostředků, 0 osiřelých uzlů a 1 244 107 408 bajtů videopaměti až do dvanáctého návratu. Při ukončení zůstává upozornění na 7 texturových RID a jednu instanci ObjectDB. Delší zátěž se tím nevylučuje.
- Ve složce kontrol jsou zvlášť vývojové testy starších kódů, historického archivu, registru, lokalizace a ukládání. Vznikaly v průběhu oprav ještě před poslední změnou venkovního pozadí. Bez grafiky se při úklidu některých testů objevují další hlášení o prostředcích. Hodnocení průchodu je oddělené od čistého ukončení procesu.
