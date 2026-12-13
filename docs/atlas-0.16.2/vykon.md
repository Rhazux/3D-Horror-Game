# High v 0.16.2-dev

Ryzen 9 7845HX · RTX 4060 Laptop · Windows · nativní 1920 × 1080 · Forward+ · MSAA 2× · SDFGI · SSR · volumetrická mlha. Bez změny napájení, škálování nebo kvality stínů. Srovnávám stejný EXE s balíky 0.16.1-dev a 0.16.2-dev. Výchozí verzi jsem přeměřil na témže notebooku.

Tři samostatné starty každé trasy a verze s čistými profily. Tabulka uvádí medián tří výsledků pro každou metriku. Ve sloupci maximum je nejhorší jednotlivý snímek ze všech tří opakování. FPS je 1000 děleno průměrnou délkou snímku v ms. Pro 1 % a 0,1 % používám průměr nejpomalejšího podílu snímků každého běhu. P99 je percentil délky snímku. První časová značka po spuštění počítadla slouží k ustavení intervalu.

## Trasy a otáčení v místě nálezu

| Lokalita | Běhy | FPS | 1 % | 0,1 % | P99 ms | Maximum ms |
|---|---:|---:|---:|---:|---:|---:|
| Nemocnice · 0.16.1 | 3 | 142,7 | 88,8 | 76,4 | 10,3 | 53,9 |
| Nemocnice · 0.16.2 | 3 | 139,2 | 77,3 | 39,8 | 10,7 | 137,8 |
| Nemocnice · nález | 3 | 124,4 | 95,4 | 72,0 | 9,8 | 14,0 |
| Kaple · 0.16.1 | 3 | 145,6 | 95,3 | 75,7 | 9,5 | 16,7 |
| Kaple · 0.16.2 | 3 | 141,6 | 92,0 | 74,3 | 9,9 | 34,7 |
| Kaple · nález | 3 | 156,4 | 117,2 | 90,8 | 8,0 | 11,3 |
| Třídírna · 0.16.1 | 3 | 158,3 | 102,0 | 84,8 | 8,9 | 22,0 |
| Třídírna · 0.16.2 | 3 | 150,7 | 102,5 | 85,0 | 9,0 | 22,3 |
| Třídírna · nález | 3 | 152,7 | 109,6 | 95,8 | 8,3 | 10,6 |
| Kino · 0.16.1 | 3 | 152,9 | 98,7 | 73,3 | 8,8 | 17,3 |
| Kino · 0.16.2 | 3 | 150,2 | 101,4 | 73,6 | 8,9 | 30,5 |
| Kino · nález | 3 | 156,2 | 123,7 | 121,2 | 7,9 | 15,3 |
| Služebna · 0.16.1 | 3 | 324,9 | 237,0 | 209,2 | 4,0 | 16,6 |
| Služebna · 0.16.2 | 3 | 309,5 | 211,0 | 178,0 | 4,5 | 8,2 |

Na hlavní trase ovladač opakuje pohyb, otevření dveří, úkony, změny pohledu a blesk. Samostatný šestisekundový průzkum místa nálezu měří otáčení od vstupu do místnosti. Dvanáctisekundový test kanceláře měří otáčení před výběrem adresy. Přesná data jednotlivých snímků jsou v komprimovaných CSV. Měření z enginu sleduje dobu mezi snímky v aplikaci, nikoliv fyzické obnovování displeje.

## Cena vykreslování a paměť

| Místo | GPU ms | Render CPU ms | Volání | Trojúhelníky | RAM MiB | VRAM MiB | Start ms | °C | W | MHz |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Nemocnice · 0.16.1 | 6,1 | 1,2 | 744,0 | 949556,0 | 2536,6 | 2112,8 | 10024,0 | 85,5 | 91,1 | 2412,6 |
| Nemocnice · 0.16.2 | 6,1 | 1,3 | 707,0 | 948874,0 | 2547,5 | 2115,9 | 9697,0 | 86,5 | 85,7 | 2331,2 |
| Nemocnice · nález | 7,3 | 1,2 | 487,0 | 596669,0 | 2514,1 | 2114,1 | 9688,0 | 86,2 | 88,6 | 2373,8 |
| Kaple · 0.16.1 | 6,1 | 1,1 | 671,0 | 696565,0 | 2487,4 | 1426,3 | 13314,0 | 85,2 | 95,0 | 2430,0 |
| Kaple · 0.16.2 | 6,3 | 1,2 | 688,0 | 707674,0 | 2488,9 | 1427,8 | 13738,0 | 86,5 | 88,5 | 2346,0 |
| Kaple · nález | 5,7 | 1,3 | 799,0 | 850131,0 | 2475,0 | 1429,3 | 12152,0 | 86,2 | 93,7 | 2417,5 |
| Třídírna · 0.16.1 | 5,6 | 1,1 | 614,0 | 713205,0 | 2486,7 | 1477,5 | 11107,0 | 84,8 | 94,4 | 2430,0 |
| Třídírna · 0.16.2 | 5,9 | 1,1 | 612,0 | 717701,0 | 2476,6 | 1478,7 | 11764,0 | 86,5 | 87,1 | 2344,0 |
| Třídírna · nález | 5,9 | 1,2 | 661,0 | 745848,0 | 2453,6 | 1455,8 | 10354,0 | 86,0 | 92,3 | 2430,0 |
| Kino · 0.16.1 | 5,9 | 1,1 | 736,0 | 1250249,0 | 2444,1 | 1466,2 | 11835,0 | 85,0 | 94,7 | 2430,0 |
| Kino · 0.16.2 | 6,0 | 1,3 | 740,0 | 1263957,0 | 2456,9 | 1466,8 | 11354,0 | 86,5 | 89,0 | 2357,3 |
| Kino · nález | 5,7 | 1,2 | 744,0 | 1118341,0 | 2449,5 | 1465,2 | 11249,0 | 85,6 | 93,5 | 2430,0 |
| Služebna · 0.16.1 | 2,8 | 0,7 | 753,0 | 305272,0 | 1097,3 | 505,6 | 4232,0 | 84,6 | 85,7 | 2430,0 |
| Služebna · 0.16.2 | 2,9 | 0,7 | 891,0 | 350886,0 | 1104,8 | 510,9 | 4148,0 | 85,8 | 85,2 | 2430,0 |

GPU a renderovací vlákno se týkají hlavního viewportu. Proces a fyzika jsou v [JSON](data/metrics.json). Počet volání a primitiv je údaj z RenderingServeru pro všechny průchody včetně stínů. RAM je nejvyšší pracovní sada procesu v intervalu sondy 500 ms včetně startu, VRAM je nejvyšší alokace uváděná Godotem v úseku. Teplota, příkon a frekvence jsou průměry vzorků nvidia-smi z úseku. Start je čas hlášený testem při připravenosti scény, v kanceláři zahrnuje ustálení okna.

## Kde zůstávají propady

| Nemocnice | FPS | 1 % | P99 ms | GPU ms | CPU ms | Volání | Trojúhelníky |
|---|---:|---:|---:|---:|---:|---:|---:|
| Corridor A · before | 114,9 | 83,4 | 11,6 | 7,9 | 1,7 | 1037,0 | 1722841,0 |
| Corridor A · high | 109,5 | 82,7 | 11,6 | 8,2 | 1,9 | 1376,5 | 2118555,0 |
| Nurses’ station · before | 120,8 | 89,4 | 10,6 | 7,5 | 1,3 | 1160,0 | 1447699,0 |
| Nurses’ station · high | 116,5 | 81,2 | 11,2 | 7,7 | 1,5 | 1278,5 | 1453585,0 |
| Reception · before | 135,7 | 89,6 | 10,1 | 6,7 | 1,2 | 703,0 | 1037599,0 |
| Reception · high | 133,7 | 90,9 | 10,3 | 6,9 | 1,3 | 701,0 | 1042527,0 |
| Medical records · before | 164,1 | 102,8 | 8,2 | 5,5 | 1,1 | 829,0 | 933386,0 |
| Medical records · high | 155,5 | 66,9 | 8,3 | 5,6 | 1,2 | 828,0 | 935008,0 |

Větší společné bloky pro stínovou geometrii (7 200 trojúhelníků / 3,25 m místo 2 800 / 1,8 m, se změnou pořadí indexů) snížily počet volání, ale v chodbě se vykreslovalo více trojúhelníků. V testu před úpravou měla celá trasa 142,2 / 89,7 FPS, po změně 140,8 / 88,2 a 141,5 / 90,5. Pokus zůstal mimo distribuovaný balík. Dynamické překryvy a více průchodů stínů patří k zátěži. Samostatný čas jednotlivých světel z těchto dat určit nelze.

## Vstup a nejdelší snímky

| Trasa | Nejdelší snímek v úseku interakcí (ms) | Nejdelší snímek trasy (ms) | Úkon | Místnost |
|---|---:|---:|---|---|
| before0-0 | 12,0 | 21,9 | walk | Reception |
| before0-1 | 16,6 | 16,6 | input_journal | Public cinema |
| before0-2 | 22,0 | 22,0 | door | Street entrance |
| before0-3 | 15,8 | 16,7 | walk | Narthex |
| before1-0 | 15,5 | 53,9 | walk | Reception |
| before1-1 | 17,3 | 17,3 | input_journal | Public cinema |
| before1-2 | 11,8 | 11,8 | input_journal | Parcel concourse |
| before1-3 | 15,4 | 15,4 | input_journal | Public sanctuary |
| before2-0 | 13,4 | 13,4 | input_journal | Medical records |
| before2-1 | 14,3 | 15,0 | walk | Foyer |
| before2-2 | 13,4 | 13,4 | input_journal | Parcel concourse |
| before2-3 | 16,5 | 16,5 | input_journal | Public sanctuary |
| high0-0 | 15,6 | 15,6 | input_interact | Medical records |
| high0-1 | 16,6 | 16,6 | input_journal | Public cinema |
| high0-2 | 13,8 | 13,8 | input_journal | Parcel concourse |
| high0-3 | 15,2 | 15,2 | input_journal | Public sanctuary |
| high1-0 | 47,2 | 64,5 | sprint | Medical records |
| high1-1 | 30,5 | 30,5 | door | Foyer |
| high1-2 | 15,3 | 22,3 | walk | Parcel acceptance |
| high1-3 | 14,7 | 14,7 | input_journal | Public sanctuary |
| high2-0 | 43,5 | 137,8 | walk | Medical records |
| high2-1 | 15,4 | 15,4 | input_journal | Public cinema |
| high2-2 | 13,8 | 13,8 | input_journal | Parcel concourse |
| high2-3 | 13,3 | 34,7 | walk | Public sanctuary |

Úsek interakce zahrnuje značky input a door, včetně ovládání deníku. Délka snímku nevypovídá o celkové době animace.

## Stisk klávesy a zobrazení rozhraní

Jeden další průchod nemocnicí v balíčku c036b2b na stejném nastavení. Časy začínají při odeslání vstupu do aplikace. První sloupec zachycuje překreslený snímek s rozhraním po převzetí vstupu. Druhý končí dosednutím přenosného terminálu. Přehrávač nemá druhou fázi. Nejde o měření latence myši ani panelu notebooku.

| Tik na trase | Úkon | První zobrazení (ms) | Ustálení (ms) |
|---|---|---:|---:|
| 1330 | E · nález a deník | 723,3 | 976,3 |
| 1451 | J · deník | 20,2 | 284,3 |
| 1588 | E · nález a deník | 27,7 | 289,0 |
| 3000 | Přehrávač | 717,6 | 717,6 |

První otevření nálezu zahrnuje animaci uchopení. Přibližně 0,72 s do zobrazení není jeden stejně dlouhý snímek. Úkon s deníkem se začal zobrazovat asi za 20 ms, konec pohybu přišel později. Ověření ostatních akcí zachycuje funkčnost a místy délku snímku. Přesný čas do použitelného stavu každého tlačítka laboratoře, fotografie a bílé tabule chybí. Pokusy feedback0 a glassinput0 se překrývaly s jinými herními procesy. Do tabulky vstupuje pouze samostatný inputClear. Zápis nálezu zůstává synchronní.

## Původ dat

- before označuje přeměřenou 0.16.1-dev. Reprodukované trasy skriptu routes_154.gd mají stejná data pohybu, otáčení a úkonů.
- high a detail patří aktuálnímu balíčku c036b2b s novým terminálem a výbavou. Série final a crime patří balíčku d56f625 po opravě zablokování u židle. Původní after a site uchovávám v JSON pro porovnání s kandidátem 6b6ff3d před opravou. Výše uvádím pouze finální běhy a minulou verzi. Samostatná čísla z míst nálezu nemají přesně stejnou kameru jako běžná trasa.
- GPU časy nepředstavují náklad jediné žárovky. Počet překrývajících se světel ani konkrétní procento času PCF nebo GI jednotlivě změřené nejsou. Pouhý rozdíl v počtu dávek není důkaz rychlejšího vykreslování. Hardwarové měření ve 1440p na RTX 5070 Ti nebylo k dispozici.

## Doplnění po návratu k vývoji

Uložené číslo PCK s opraveným sloupcem titulků a nápovědy je `59ffac96e6487d60cf5c3c1cf735de3f7049252ae89584b703519d56cb502714`. Na tomto exportu proběhly čtyři výjezdy, po jedenácti kontrolách. Scénář používá převzetí spisu, otevření a zavření lišty, souběh dlouhé zprávy s titulkem, změny rozlišení a kratší i delší oznámení. Při změnách velikosti jde o velikosti okna. [Původní překrytí](data/prevHUD-run.log) · [Nemocnice](data/start0-run.log) · [Kino](data/start1-run.log) · [Třídírna](data/start2-run.log) · [Kaple](data/start3-run.log).

Odezva terminálu byla měřena v předchozí pracovní revizi se stejným kódem deníku a trvale barevnými záložkami. Mezi verzemi se upravila šířka štítku spisu a dočasné skrytí horního cíle při nedostatku místa. U každého kroku jde o jeden klik z testovacího ovladače a první frame_post_draw s požadovaným textem. Při kontrole opakovaného otevření výsledku se nezvýšil počet porovnání. [1080p](data/tap1-run.log) a [720p se zvětšením](data/tap2-run.log).

| Úkon | 1080p od stisku v ms | 720p od stisku v ms |
|---|---:|---:|
| Terénní nástroje | 8,83 | 10,877 |
| Laboratoř | 12,924 | 21,654 |
| Výběr otisku | 13,323 | 13,726 |
| Porovnání a zobrazení neshody | 15,878 | 15,125 |
| Znovu otevřít | 15,749 | 13,967 |
| Přiložení páru | 17,898 | 13,75 |
| Otevření záznamů | 20,442 | 25,372 |
| Terénní nástroje z důkazu | 7,332 | 7,357 |
| Návrat do laboratoře | 15,557 | 15,136 |
| Protokol | 9,469 | 14,738 |
| Přílohy | 15,972 | 16,435 |

U kroků, kde už cílový řetězec mohl být viditelný, například u jména osoby, údaj potvrzuje vykreslení po kliknutí. Neprokazuje sám dokončení celé animace. Tabulky výkonu výše zůstávají na revizi c036b2b před posledním zásahem. Nejdelší snímky v kartotéce při druhém a třetím startu trvaly 64,525 a 137,803 ms, s hlavním GPU časem 5,424 a 5,762 ms. Příčina z nich samotných určit nejde. Všechny snímky z dokončených běhů zůstaly ve výsledcích. Rozpracovaný běh kina zastavený na přání hráče byl uložen mimo soubor dokončených měření a nahrazen úplným startem.
