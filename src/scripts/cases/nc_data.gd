extends RefCounted
## Data nových spisů (generátor N): jména, role, místnosti pavilonů, místa stop,
## šablony alibi a předmětů. Vše je fiktivní a ručně navržené.

const GEN_VERSION := 2   # 1 = 0.11 (zmrazeno v nc_gen_v1.gd), 2 = 0.12

const DIFFS := [
	{"name": "Začátečník", "people": 6, "mechs": ["krev", "otisk", "synchronizace"], "time": "exact", "place_split": false, "groups": false,
		"rules": "Šest jmen. Čas činu je úředně doložený hned v úvodním spisu. Jedno rozhodující porovnání v laboratoři a jasná alibi.",
		"est": "20–30 min"},
	{"name": "Vyšetřovatel", "people": 8, "mechs": ["synchronizace", "cislo", "otisk", "krev"], "time": "exact", "place_split": false, "groups": false,
		"rules": "Osm jmen. Čas je známý, ale jeden záznam nebo předmět je třeba propojit s jiným dokladem.",
		"est": "30–45 min"},
	{"name": "Specialista", "people": 12, "mechs": ["synchronizace", "cislo", "otisk", "krev"], "time": "found", "place_split": true, "groups": false,
		"rules": "Dvanáct jmen. Známý je jen čas nálezu – skutečné okno činu odvodíš. Místo nálezu a místo činu se mohou lišit.",
		"est": "45–60 min"},
	{"name": "Expert", "people": 20, "mechs": ["cislo", "krev", "otisk", "synchronizace"], "time": "found", "place_split": true, "groups": true,
		"rules": "Dvacet jmen. Celé směny se prověřují podle rozpisu, víc časových údajů a mezi posledními dvěma je třeba doložit konkrétní vztah k činu.",
		"est": "60–90 min"},
]

const MAPS := [
	{"id": "prijem", "name": "Příjmový pavilon", "plans": ["vystavni", "cekarna"],
		"layout": "Vestibul, recepce za skleněnou přepážkou a dvě křídla vyšetřoven.", "landmark": "skleněná přepážka recepce a výstava starých fotografií",
		"rooms": {"V": "Služební vestibul", "R": "Recepce příjmu", "O": "Vyšetřovna", "S": "Sesterna příjmu", "L": "Laboratoř", "A": "Archiv chorobopisů", "T": "Sklad prádla", "X": "Čekárna"}},
	{"id": "provoz", "name": "Provozní pavilon", "plans": ["ustredna", "spojovaci"],
		"layout": "Křižovatka chodeb kolem telefonní ústředny, dílny a kanceláře provozu.", "landmark": "telefonní ústředna a kabelové lávky pod stropem",
		"rooms": {"V": "Služební vestibul", "R": "Vrátnice", "O": "Zasedací sál", "S": "Telefonní ústředna", "L": "Laboratoř", "A": "Provozní archiv", "T": "Rozvodna a výdejna nářadí", "X": "Kancelář provozu"}},
	{"id": "zasobovani", "name": "Zásobovací pavilon", "plans": ["expedice", "predavaci"],
		"layout": "Expediční okruh se značenými trasami a předávací síň s výdejním oknem.", "landmark": "výdejní okno a žluté a modré trasy na podlaze",
		"rooms": {"V": "Služební vestibul", "R": "Příjem zásilek", "O": "Expediční sklad", "S": "Kancelář skladu", "L": "Laboratoř", "A": "Kartotéka dodávek", "T": "Výdejna nářadí", "X": "Předávací síň"}},
	{"id": "hudba", "name": "Hudební pavilon", "plans": ["lode", "kur"],
		"layout": "Kaple s kůrem uprostřed, postranní lodě a zkušebny kolem.", "landmark": "kůr, lavice a sloupy kaple",
		"rooms": {"V": "Služební vestibul", "R": "Recepce pavilonu", "O": "Zkušebna", "S": "Šatna sboru", "L": "Laboratoř", "A": "Notový archiv", "T": "Zvuková režie", "X": "Kaple"}},
]

const ROLES := ["V", "R", "S", "O", "L", "A", "T", "X"]

# ------------------------------------------------------------ jména
const MALE := ["Pavel", "Jan", "Tomáš", "Martin", "Petr", "Jiří", "Lukáš", "Ondřej", "Michal", "Radek", "Vojtěch", "Karel",
	"Josef", "Zdeněk", "Milan", "Aleš", "Stanislav", "Libor", "Roman", "Vít", "Bohumil", "Dušan", "Igor", "Matěj", "Šimon",
	"Hynek", "Leoš", "Otakar", "Přemysl", "Rudolf", "Svatopluk", "Viktor"]
const FEMALE := ["Hana", "Jana", "Eva", "Marie", "Lenka", "Alena", "Věra", "Zdeňka", "Ivana", "Kateřina", "Monika", "Dana",
	"Blanka", "Irena", "Jitka", "Olga", "Renata", "Simona", "Taťána", "Vlasta", "Božena", "Drahomíra", "Ludmila", "Miroslava",
	"Naděžda", "Pavla", "Radka", "Šárka", "Libuše", "Gabriela", "Helena", "Bohdana"]
## [mužský tvar, ženský tvar]
const SURNAMES := [["Vrba", "Vrbová"], ["Kříž", "Křížová"], ["Doležal", "Doležalová"], ["Holub", "Holubová"], ["Šťastný", "Šťastná"],
	["Kolář", "Kolářová"], ["Málek", "Málková"], ["Pokorný", "Pokorná"], ["Beneš", "Benešová"], ["Říha", "Říhová"],
	["Kubát", "Kubátová"], ["Soukup", "Soukupová"], ["Havlík", "Havlíková"], ["Sýkora", "Sýkorová"], ["Bartoš", "Bartošová"],
	["Hrubý", "Hrubá"], ["Vacek", "Vacková"], ["Navrátil", "Navrátilová"], ["Zeman", "Zemanová"], ["Kopecký", "Kopecká"],
	["Linhart", "Linhartová"], ["Mareš", "Marešová"], ["Šindelář", "Šindelářová"], ["Tichý", "Tichá"], ["Matoušek", "Matoušková"],
	["Fiala", "Fialová"], ["Jelínek", "Jelínková"], ["Bureš", "Burešová"], ["Hruška", "Hrušková"], ["Kalina", "Kalinová"],
	["Brabec", "Brabcová"], ["Charvát", "Charvátová"], ["Dvořák", "Dvořáková"], ["Peška", "Pešková"], ["Valenta", "Valentová"],
	["Kratochvíl", "Kratochvílová"], ["Štěpánek", "Štěpánková"], ["Musil", "Musilová"], ["Wagner", "Wagnerová"], ["Řezáč", "Řezáčová"],
	["Hejduk", "Hejduková"], ["Komárek", "Komárková"], ["Láska", "Lásková"], ["Mach", "Machová"], ["Nedvěd", "Nedvědová"],
	["Pospíšil", "Pospíšilová"], ["Roubal", "Roubalová"], ["Trnka", "Trnková"], ["Urban", "Urbanová"], ["Zíka", "Zíková"]]

## Role ve službě: [mužská, ženská, oddělení, krátký detail (rod podle {a})]
const JOBS := [
	["technik ústředny", "technička ústředny", "Ústředna", "spravoval{a} ústřednu"],
	["telefonista", "telefonistka", "Ústředna", "přepojoval{a} noční hovory"],
	["vrátný", "vrátná", "Vrátnice", "hlídal{a} služební vchod"],
	["recepční", "recepční", "Recepce", "vedl{a} recepční knihu"],
	["elektrikář", "elektrikářka", "Údržba", "opravoval{a} osvětlení"],
	["údržbář", "údržbářka", "Údržba", "měl{a} na starosti rozvodnu"],
	["skladník", "skladnice", "Sklad", "vydával{a} nářadí a svítilny"],
	["archivář", "archivářka", "Archiv", "vedl{a} provozní archiv"],
	["sanitář", "sanitářka", "Ošetřovatelé", "převážel{a} pacienty"],
	["zdravotní bratr", "zdravotní sestra", "Ošetřovatelé", "sloužil{a} na sesterně"],
	["laborant", "laborantka", "Laboratoř", "zpracovával{a} vzorky"],
	["uklízeč", "uklízečka", "Úklid", "uklízel{a} chodby"],
	["řidič sanitky", "řidička sanitky", "Doprava", "jezdil{a} noční výjezdy"],
	["topič", "topička", "Údržba", "obsluhoval{a} kotelnu"],
	["zapisovatel", "zapisovatelka", "Vedení", "psal{a} zápisy z porad"],
	["vedoucí směny", "vedoucí směny", "Vedení", "rozděloval{a} práci"],
	["kuchař", "kuchařka", "Kuchyně", "připravoval{a} noční stravu"],
	["správce budovy", "správkyně budovy", "Vedení", "měl{a} klíče od pavilonu"],
	["korepetitor", "korepetitorka", "Hudba", "doprovázel{a} zkoušky"],
	["dobrovolník", "dobrovolnice", "Dobrovolníci", "pomáhal{a} na oddělení"],
]
const SHIFTS := ["odpolední směna", "noční směna", "pohotovost"]

const VICTIMS := [["Emil Rada", "m", "korepetitor"], ["Bohuslav Tomek", "m", "vedoucí provozu"], ["Jarmila Svobodová", "f", "staniční sestra"],
	["Arnošt Kafka", "m", "skladník"], ["Věroslava Hájková", "f", "archivářka"], ["Ladislav Koubek", "m", "technik"],
	["Marcela Vondrová", "f", "telefonistka"], ["Ctibor Novotný", "m", "správce budovy"], ["Hedvika Sládková", "f", "laborantka"],
	["Oldřich Mazal", "m", "elektrikář"], ["Ludmila Krausová", "f", "účetní"], ["Prokop Kadlec", "m", "vrátný"]]

const DATES := ["14. října 1996", "3. listopadu 1994", "21. února 1998", "9. prosince 1995", "17. března 1997", "28. září 1993"]

# ------------------------------------------------------------ předměty činu
## [id, název, číslovaný (vydává se pod číslem)]
const ITEMS := [["svitilna", "těžká služební svítilna", true], ["hasak", "hasák z dílny", true], ["klic", "klíč od rozvodny v kovovém pouzdře", true],
	["stojan", "kovový stojan na infuze", false], ["sluchatko", "telefonní sluchátko", false], ["svicen", "mosazný svícen", false]]

# ------------------------------------------------------------ příběh (pravidla v2)
## Proč se spis otevírá znovu: [id, text]. {v} = oběť (1. pád), {v2} = oběť (2. pád).
const REASONS := [
	["dopis", "Do archivu přišel nepodepsaný dopis: „Ten večer nebyl{a_v} {v} v pavilonu sám{a_v2}. Ptejte se, kdo měl klíče.“"],
	["pitva", "Při revizi starých pitevních zpráv si soudní lékař všiml, že zranění neodpovídá pádu, jak stojí v hlášení."],
	["rodina", "Sestra {v2} podala stížnost: hlášení služby si protiřečí a nikdo z nich nebyl nikdy vyslechnut znovu."],
	["inventura", "Při inventuře se v uzavřené skříni našla zapečetěná krabice s podklady, které do původního spisu nikdy nedošly."],
	["pojistovna", "Pojišťovna odmítla vyplatit pojistku: podle ní se čas v hlášení nedá sladit s jinými záznamy té noci."],
	["svedek", "Bývalý zaměstnanec pavilonu se po letech ozval, že tu noc viděl něco, co do hlášení nikdo nezapsal."],
	["audit", "Audit archivu našel u spisu chybějící přílohy – a podpis, který patří někomu, kdo tu noc oficiálně neměl službu."],
]
## Původní závěr, který se teď prověřuje: [id, text]. {alt} = jméno, {alt_rel} = vztah.
const ORIGINAL := [
	["nehoda", "Původní vyšetřování spis uzavřelo jako nešťastnou náhodu."],
	["vetrelec", "Původní vyšetřování skončilo u neznámého vetřelce zvenčí, který se nikdy nenašel."],
	["podezreni", "Původní vyšetřovatel podezíral {alt}, protože {alt_rel}. Nic ale nedoložil a spis odložil."],
	["podezreni", "Už tehdy se na chodbách šeptalo o {alt_loc}: {alt_rel}. Do spisu se to dostalo jen jako poznámka bez důkazu."],
]
## Veřejně známý vztah k oběti (motiv, který hráč zná z výpovědí). {a} = rodová koncovka.
const RELATIONS := [
	"se ten týden s obětí pohádal{a} kvůli rozpisu služeb",
	"dlužil{a} oběti větší částku a odkládal{a} splátky",
	"na {nej_ni} oběť podala stížnost u vedení pavilonu",
	"soupeřil{a} s obětí o místo vedoucího směny",
	"oběť {ho_ji} přistihla u skříně s léky a slíbila to nahlásit",
	"měl{a} s obětí dlouholetý vztah, který oběť krátce předtím ukončila",
	"se s obětí přel{a} o přesčasy, které oběť odmítla podepsat",
	"oběť {ho_ji} veřejně zesměšnila na poradě",
]

# ------------------------------------------------------------ místa stop
## Místo = role místnosti + stěna + poloha podél ní (0,2 / 0,8) + kus nábytku s deskou.
## Stejné místo v jiném spisu = stejná místnost, stěna a poloha, ne stejné ID objektu.
const SPOT_POS := [[0, 0.2], [0, 0.8], [1, 0.2], [1, 0.8], [2, 0.2], [2, 0.8], [3, 0.2], [3, 0.8]]
const SIDE_NAME := ["u horní stěny", "u spodní stěny", "u levé stěny", "u pravé stěny"]
## Nábytek pro místa podle role: [model, popis]
const SPOT_FURN := {
	"V": [["sideboard", "nízká skříňka"], ["table_low", "stolek"]],
	"R": [["desk", "psací stůl"], ["sideboard", "šuplíková skříňka"], ["nightstand", "předávací schránka"]],
	"S": [["desk", "pracovní stůl"], ["sideboard", "skříňka se zásuvkami"], ["table_low", "odkládací stolek"]],
	"O": [["sideboard", "skříňka"], ["table_low", "stolek"], ["desk", "stůl"]],
	"L": [["kitchen_counter", "laboratorní linka"], ["instrument_trolley", "instrumentační vozík"], ["desk", "psací stůl"]],
	"A": [["table_dining", "archivní stůl"], ["sideboard", "zásuvková skříň"], ["desk", "psací stůl"]],
	"T": [["workbench", "ponk"], ["sideboard", "skříňka na nářadí"], ["table_low", "stolek"]],
	"X": [["table_dining", "jednací stůl"], ["sideboard", "skříňka"], ["desk", "stůl"]],
}
## Podlahová místa pro krevní stopy: [x, z] jako podíl místnosti a popis.
const FLOOR_POS := [[0.3, 0.3, "v rohu u stěny"], [0.7, 0.3, "u okna"], [0.5, 0.5, "uprostřed místnosti"], [0.3, 0.7, "u skříně"],
	[0.7, 0.7, "pod stolem u zdi"], [0.5, 0.25, "u radiátoru"]]

## Kategorie nosiče → místnosti, kde dává smysl. Pevná: terminál (laboratoř) a služební linka.
const CARRIER_ROOMS := {
	"soupis": ["R"], "rozpis": ["R", "S", "X"], "hovory": ["S", "R"], "obchuzky": ["R", "T"], "osetrovna": ["L", "S"],
	"dilna": ["T", "L"], "vyjezd": ["R", "V"], "porada": ["X", "A", "S"], "inventura": ["T", "A"], "vydejka": ["T", "A"],
	"kody": ["R", "S", "A"], "kody2": ["X", "S", "R"], "pasek": ["S", "A"], "pasek_rec": ["R", "S", "A"], "vypadky": ["T", "S", "A"],
	"vypadky2": ["T", "L"], "serizeni": ["R", "S", "V", "A"], "predani": ["R", "V", "S", "A", "L"], "pozorovani": ["X", "S", "A", "L"], "kontrola_tabule": ["R", "V", "T", "A"], "karty_krev": ["L", "A", "S"], "karty_otisk": ["R", "A", "L"], "vraceni": ["R", "T", "A", "L"], "neuplna": ["S", "L", "R"],
	"protokol": ["*place"], "ohledani": ["*find"], "predmet_obj": ["*place", "T", "A"],
}

## Šablony alibi: [id, kategorie nosiče, název, text ({names}, {from}, {to}), zdroj]
const ALIBI := [
	["hovory", "hovory", "Výpis hovorů ústředny", "Linka 12 byla obsazena od {from} do {to}. Hovor vedl{y}: {names}. Telefonistka potvrzuje hlas podle jména.", "ústředna"],
	["obchuzky", "obchuzky", "Kniha obchůzek", "Obchůzka sklepem a kotelnou od {from} do {to}, se zastávkami u každé čtečky. Podepsán{y}: {names}.", "obchůzková kniha"],
	["osetrovna", "osetrovna", "Záznam ošetřovny", "Od {from} do {to} ošetřen{y} na ošetřovně (řezná rána, převaz): {names}. Podpis lékařky.", "ošetřovna"],
	["dilna", "dilna", "Dílenský deník", "Oprava výtahu ve 3. patře od {from} do {to}. Pracoval{y} bez přestávky: {names}. Kontrola mistra.", "dílna"],
	["vyjezd", "vyjezd", "Jízdní výkaz sanitky", "Výjezd mimo areál od {from} do {to}. Posádka: {names}.", "dispečink"],
	["porada", "porada", "Prezenční listina porady", "Porada provozu od {from} do {to}, místnost zamčena zevnitř. Přítomni: {names}.", "zapisovatelka"],
	["inventura", "inventura", "Podpisový arch inventury", "Inventura ve skladu od {from} do {to}, sklad uzamčen zvenku. Počítali: {names}.", "skladník"],
]
