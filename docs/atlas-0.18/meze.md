# Otevřené body a způsob ověření

Na 04 se [odběry](odbery.md) ověřovaly na čtyřech nálezech v nemocnici, se zvoleným nástrojem, při jeho výměně i při omezení pohybu. Ze změny souřadnic zápěstí nelze odvodit plynulost na jiných počítačích. Při změně nástroje pod záběrem přechází měření na druhý model. Při rychlém přerušení nebo jiné výšce podkladu zůstává vhodná vizuální kontrola. [Nové průchody](data/cases04.csv) · [Měření 04](vykon04.md) · [Odezva 04](odezva04.md)

U Ledger 03 viz také [ověření služebny](sluzebna.md). Uvedená měření a opakování na Vulkanu níže patří k 02, pokud není v řádku jiné označení.

## Devět skupin rizik

1. **Plynulost High.** V žádné ze čtyř budov nemá měřený notebook 1% low alespoň 120. [Kde se tráví čas](vykon.md).
2. **Vzácné prodlevy.** Při fotografování na 04 zůstává špička 18,383 ms. V chodbě A překročilo P99 v každém opakování 11 ms. Historická maxima 126,91 a 111,56 ms a jediná prodleva 460,206 ms v meziverzi nemají prokázanou příčinu. Ve třech párech na sestavení 02 se tak velká špička neopakovala.
3. **Výtvarná přejímka po kusech.** U některých sítí zbývá potvrzení v běžném světle a ze všech stran. Přepočet crucifix.glb nepřinesl doložitelnou vizuální změnu. Starý ghost.glb nemá novou geometrii. Z 35 cest chybějících v původních devíti vzorcích se devět objevilo během dalších průchodů. Zůstává 26 cest, z toho 12 přesměrovaných a šest bez doložené vazby. [Rozsah kontroly](vytvarno.md).
4. **Ruce, papír a páska.** Záběry dokládají konkrétní situace. Kontaktní body všech kloubů, extrémní úhly u zdi a upevnění každé pásky ve všech stupních pohybu křídla nejsou individuálně schválené.
5. **Čtení a přístupnost.** Zůstávají malé pomocné popisky při 720p. Test obrazových rozměrů nezastupuje kompletní jazykovou kontrolu všech dřívějších spisů, pohyb, současné titulky a uživatelské přemapování všech ovládacích prvků.
6. **Porozumění.** Formální jedinečnost řešení a průchod se známou mapou neříkají, jak rychle nezávislý hráč pochopí citaci pramenů. Chybí také plná sada mutací pro každou kombinaci starších postupů a přepis každé věty podle skutečně zobrazených pixelů.
7. **Diagnostické režimy.** V 04 zůstává otevřený první výskyt chyby RendererDummy u N135-AHTSS-A. Po třech čistých opakováních a průchodu na Vulkanu se nevrátila. [Původní log s řešením](data/spoilers/final04/first-N135-AHTSS-A.txt.gz). [Podrobnosti z verze 03](sluzebna.md) zahrnují selhání jednoho syntetického kliknutí, chybně zvolený test staré skříňky, dvě hlášení RendererDummy i vyčerpání prostředků při souběhu instancí. V bezobrazové zkoušce N343-AAG6X-A a při doplňkovém průchodu N424-AFUXQ-A s měřením přítomnosti modelů se objevil chybný RID. U obou prošla tři bezobrazová opakování. Obě trasy jsou dohrané i na Vulkanu, v kapli po opravě časování ovladače popsané níže. V režimu ladění hloubky byly při ukončení hlášeny zbytky RID. U vynuceného ukončení --quit-after v bezpečném režimu zůstaly zvukové zdroje, při řádném ukončení stejným režimem ne. Žádný z těchto výsledků nelze zobecnit na každou platformu. Chybný zápis byl simulován odmítnutím přístupu k dočasnému souboru, skutečný disk nebyl zaplněn.
8. **Import editoru.** Interaktivní Godot dokáže při otevření modelů automaticky zapnout mipmapy a kompresi jedné sdílené textury. Podkladem Windows je čistý import zdroje 50f4973 pro 04, 41385b0 pro 03 a 537c249 pro 02. Běžící editor nemá vlastní úpravy Windows rendereru. Ověřit znovu po každém dalším importu a nemíchat změny importérů s hotovým balíčkem.
9. **Původ.** Třináct položek z dřívějšího grafického seznamu stále nemá samostatně doložená práva. [Rozlišení položek](puvod.md). Před komerčním vydáním je nutná kontrola práv a obsahu.

## Chybějící nezávislé zkoušky

- Osm prvních her ve vývojovém sestavení, po dvou různých obtížnostech na každé mapě. Skutečně odehráno lidmi 0.
- Dva způsoby poslechu člověkem, sluchátka a reproduktory.
- Samostatný uživatelský test přístupnosti a únavy očí při delší hře.
- Tři odlišné konfigurace výkonu. Výkonný desktop RTX 5070 Ti s Ryzenem 7 9800X3D v 1080p i 1440p, starší diskrétní GPU a integrovaná grafika.
- Dvě fyzické zkoušky zobrazení. Přechod mezi monitory a odpojení druhého displeje. Vyšší DPI než 96 při skutečném škálování Windows.

Jde o skupiny různě velkých úkolů. Devět skupin neznamená devět prokázaných chyb hratelnosti. Zahrnují i chybějící důkazy. Žádná další konfigurace nebyla odvozena jen ze snížení rozlišení na tomto notebooku.

## Grafické opakování průchodů

Windows 0.18-dev Ledger 02. Série na skutečném Vulkanu je podmnožinou hlavní matice, počty vyřešených případů se nesčítají. Vstupy řídí matrix.gd s přepínačem --assets. Fyzika se přizpůsobila 144Hz displeji. Simulace má pevný krok přes --fixed-fps 60. Počet kontrolních interakcí zahrnuje i předměty pro přístup do dalších místností. Jde o počet záznamů INSPECT. Úplné záznamy obsahují řešení.

| Spis | Metry | Kontrolní interakce | Archiv | Záznam |
| --- | --- | --- | --- | --- |
| N115-AF3FC-A | 457.25 | 24 | 2/2 | [Výstup](data/spoilers/N115-AF3FC-A-vulkan.txt.gz) |
| N215-AF7BQ-A | 380.97 | 26 | 2/2 | [Výstup](data/spoilers/N215-AF7BQ-A-vulkan.txt.gz) |
| N315-AFZVL-A | 330.83 | 25 | 2/2 | [Výstup](data/spoilers/N315-AFZVL-A-vulkan.txt.gz) |
| N415-AFUFG-A | 384.86 | 25 | 2/2 | [Výstup](data/spoilers/N415-AFUFG-A-vulkan.txt.gz) |
| N424-AFUXQ-A | 355.64 | 27 | 2/2 | [Výstup](data/spoilers/N424-AFUXQ-A-vulkan.txt.gz) |

Při sledování modelů v N424-AFUXQ-A zaznamenal [první průchod](data/spoilers/drive-N424-AFUXQ-A.txt.gz) v RendererDummy nesprávnou inicializaci a únik RID. [První](data/spoilers/drive-N424-AFUXQ-A-0.txt.gz), [druhé](data/spoilers/drive-N424-AFUXQ-A-1.txt.gz) a [třetí](data/spoilers/drive-N424-AFUXQ-A-2.txt.gz) opakování v oddělených datech byla čistá. Jednorázovou diagnostiku nelze pokládat za vyřešenou příčinu.

V [prvním průchodu na Vulkanu](data/spoilers/drive-N424-AFUXQ-A-vulkan.txt.gz) řídicí skript nezískal všechny listiny a po 53,41 m zůstalo několik možností. [Hustší síť cesty](data/spoilers/drive-widerGpu.txt.gz) nepomohla. Ovladač vyhradil pro dosažení každého průchozího bodu 32 tiků, tedy při 60 Hz 533 ms a při 144 Hz jen 222 ms. Označoval tak běžné kroky za zablokované a uzavíral volné části cesty. Vrátil jsem původní hustotu a rozpočet na krok přepočítal podle Engine.physics_ticks_per_second. [První opravený průchod](data/spoilers/drive-ticksGpu.txt.gz) i opakování v tabulce skončily na 2/2 bez hlášení zablokovaného kroku. Geometrie, dosah, rychlost hráče i pravidla důkazů byly stejné v obou exportech 02. Úprava se týká výhradně testovacího ovladače mimo distribuované soubory.
