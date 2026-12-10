# Jak daleko se podařilo dojít

[Obrazový atlas](README.md) · [Měření](VYKON.md) · [Úplná tabulka](data/matice.csv)

## Hledání podle displeje

Čtyři samostatně rozehrané spisy na obtížnosti Beginner. Úplné odevzdání podle obrazovky **0 ze 4**. Žádnou odpověď jsem nedoplnil z řešiče. Záznamy vznikly během vývoje, v nemocnici ve verzi D před opravou titulku, na zbývajících adresách v G po opravě staršího archivu. Tato část neprokazuje samostatnou dohratelnost finálního balíčku.

Externí ovladač posílal klávesy, pohyb a kliknutí myši, otáčel pohled a procházel výzvy E viditelné na obrazovce. Při nalezení dokumentu uměl stisknout E a otočit list. Rozhodování vycházelo ze snímků, textu zobrazeného rozhraní a titulků. Bez čtení interních poloh, seznamů klíčových stop nebo odpovědi případu. Vstupy a přepisy jsou ve [složce vstupů](data/vstupy/). Čas stisků závisí na aktuálním snímku. Záznam nelze pokládat za nezávislý test začátečníka. Autor kontroly zná projekt a zvuk nebyl hodnocen sluchem.

### Nemocnice · N113-HQHN6-A

Z [úvodního spisu](obrazovka/nemocnice/0003.jpg) vedly dvě cesty do chodby A a do pokoje 104. Podle předmětů na stole a výzvy E jsem našel [karty otisků](obrazovka/nemocnice/0012-found-00-front.jpg), [docházku](obrazovka/nemocnice/0014-found-01-front.jpg), [knihu návštěv](obrazovka/nemocnice/0014-found-02-front.jpg) a [fotografický záznam](obrazovka/nemocnice/0015.jpg). Od recepce jsem došel přes dveře do [pokoje](obrazovka/nemocnice/0028.jpg). Čtyři záznamy v deníku. Překryv úvodního titulku a cíle je v další revizi opraven. Viditelné nápisy na smaltovaných tabulkách se přepínají do angličtiny.

Kniha návštěv má vytrženou stránku, a tak nedokládá nepřítomnost během útoku. [Rub fotografie](obrazovka/nemocnice/reverse.jpg) spojuje předměty s časem události, nedokládá konkrétního člověka. Otevřel jsem [laboratoř](obrazovka/nemocnice/0034.jpg) ještě bez vzorku. Neověřil jsem odběr, shodu s referencí, vyřazení osoby, časovou osu, přílohy obvinění, cestu zpět ani výsledek.

### Kino · N213-PNHWS-A

[Zadání](obrazovka/kino/0000.jpg) zmiňuje kancelář vedoucího a docházku v pokladně. U podpisu na inspekčním listu není doloženo, kdo byl s obětí. Ověřil jsem [průvodce](obrazovka/kino/0001.jpg), přístup do hlediště, prohlídku prostoru u pokladny a [místnost s cívkami](obrazovka/kino/0016.jpg). [Nápověda](obrazovka/kino/location.jpg) zopakovala první cíl. U kasy a filmových krabic jsem nezískal čitelný důkaz. Nedoloženo je nalezení první stopy, použití nástrojů, porovnání a vyřazení osoby, časová osa, sestavení protokolu, návrat a archiv.

### Třídírna · N313-DGYX6-A

[Úvod](obrazovka/tridirna/0000.jpg) odkazuje na příjem a třídicí halu. Rukopis na prohozených štítcích sám o sobě neurčuje, kdo měl pytle v době útoku. Prošel jsem [k přepážce](obrazovka/tridirna/0013.jpg), k pytlům, do haly a k [váze](obrazovka/tridirna/0027.jpg). Bílé papíry pod světlem se někdy jeví jako aktivní stopa, ale výzva E chybí. Otevřel jsem deník, laboratoř a formulář. Neověřeno zůstalo získání první stopy, práce s nástroji, porovnání, časová osa, vyřazení osob, správná důkazní podpora, cesta k odevzdání a archiv.

### Kaple · N413-3M6KN-A

Z [úvodního zadání](obrazovka/kaple/0000.jpg) jsem šel podél lavic. Na [místě nálezu](obrazovka/kaple/0007-found-00-world.jpg) se zpřístupnila [docházka](obrazovka/kaple/0007-found-00-front.jpg). Našel jsem kartu, otevřel [šest zúčastněných profilů](obrazovka/kaple/0026.jpg) a [časovou osu](obrazovka/kaple/timeline.jpg). Vložil jsem docházku do protokolu. [Po vložení](obrazovka/kaple/cited.jpg) hlásí jednu přílohu a dvě nevyřešené otázky. Po odebrání se [počet snížil](obrazovka/kaple/removed.jpg). Klíč od věže ani samotný seznam nedokládají přítomnost přímo u oběti. Neověřil jsem rozpoznání charakteristické stopy, zpracování vzorku, vyřazení osoby, sestavení úplné časové osy, vlastní obvinění, cestu k východu ani výklad výsledku.

### Co by měl otestovat hráč

U dosud nenavštívených míst je největší nejistota v cestě od veřejného sálu do provozní části. Sledujte, podle čeho hráč pozná první aktivní záznam mezi běžnými papíry, který doklad změní jeho názor a jak vlastními slovy obhájí obvinění. V tomto protokolu žádný takový lidský výsledek není.

## Automatická regrese finálního ZIPu

Herní revize [80dc0b6](https://github.com/Rhazux/3D-Horror-Game/commit/80dc0b64b75d205606bd4476cf1dafe5208504d0). Izolované profily, skutečné EXE a PCK. Externí testovací ovladač odvozený z v3_acceptance používá interní polohy a řešič. Provede vyšetřování, kontroluje hodnocení a vrací se přes služebnu do výsledku podle identifikátoru běhu. **16/16 a navíc kontrolní kino N223-AD5JS-A**. Záznamy obsahují spoilery. Počty odpovídají seznamům z protokolu včetně úvodu. Vzdálenost udává trasa automatu.

| Spis | Doložené odpovědi | Záznamy | Trasa | Archiv |
|---|---:|---:|---:|---|
| [N113-AAG6L-A](data/regrese/N113-AAG6L-A.log) | 2/2 | 18 | 513 m | PASS |
| [N123-AAG6M-A](data/regrese/N123-AAG6M-A.log) | 2/2 | 19 | 442 m | PASS |
| [N133-AAG6N-A](data/regrese/N133-AAG6N-A.log) | 3/3 | 22 | 534 m | PASS |
| [N143-AAG6P-A](data/regrese/N143-AAG6P-A.log) | 3/3 | 24 | 512 m | PASS |
| [N213-AAG6Q-A](data/regrese/N213-AAG6Q-A.log) | 2/2 | 16 | 358 m | PASS |
| [N223-AAG6R-A](data/regrese/N223-AAG6R-A.log) | 3/3 | 18 | 335 m | PASS |
| [N233-AAG6S-A](data/regrese/N233-AAG6S-A.log) | 3/3 | 19 | 341 m | PASS |
| [N243-AAG6T-A](data/regrese/N243-AAG6T-A.log) | 4/4 | 21 | 304 m | PASS |
| [N313-AAG6U-A](data/regrese/N313-AAG6U-A.log) | 2/2 | 19 | 420 m | PASS |
| [N323-AAG6V-A](data/regrese/N323-AAG6V-A.log) | 2/2 | 17 | 352 m | PASS |
| [N333-AAG6W-A](data/regrese/N333-AAG6W-A.log) | 4/4 | 21 | 381 m | PASS |
| [N343-AAG6X-A](data/regrese/N343-AAG6X-A.log) | 3/3 | 23 | 478 m | PASS |
| [N413-AAG6Y-A](data/regrese/N413-AAG6Y-A.log) | 3/3 | 17 | 308 m | PASS |
| [N423-AAG6Z-A](data/regrese/N423-AAG6Z-A.log) | 2/2 | 19 | 355 m | PASS |
| [N433-AAG62-A](data/regrese/N433-AAG62-A.log) | 4/4 | 20 | 492 m | PASS |
| [N443-AAG63-A](data/regrese/N443-AAG63-A.log) | 3/3 | 21 | 404 m | PASS |
| [N223-AD5JS-A](data/regrese/N223-AD5JS-A.log) | 2/2 | 21 | 351 m | PASS |

Rozložení CRT, seznamu osob, velkého textu a archivu se kontrolovalo na krajních případech N113 a N443 při 1280 × 720, 1920 × 1080 a 2560 × 1440. [Kontrola fyzických nástěnek](data/kontroly/officeIextra.txt) zahrnula klávesy E a Space, myš, návrat fokusu k potvrzené obtížnosti a přerušené přiblížení.

## Starší spisy a ukládání

Na zdrojích stejné revize v editoru Godotu 4.7.2 prošly kontrolní otisky 262 starších kódů, [12 historických spisů](data/kontroly/oldI.txt) se 72 nápovědami a 24 porovnáními, [obnova spisu se stejným ID, poznámkou a nálezem](data/kontroly/saveI.txt) i [archiv po restartu](data/kontroly/archiveI.txt). Starý archiv byl nejprve naplněn dvěma výsledky a jedním rozehraným případem v testovacím profilu. Při vývoji se rozlišily dva významy čísla generátoru 3 ve starších a nových datech. Osobní uložené hry se nepoužívaly.
