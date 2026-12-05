extends RefCounted
## Spis pokoje 104. Rozhraní obsluhuje vstup, svět rozhoduje o dostupnosti terminálu.

signal changed

const TERMINAL_ID := "terminal"
const PEOPLE := {
	"novak": {"name": "Josef Novák", "role": "Pacient • pokoj 104", "text": "81 let. Bývalý noční vrátný této nemocnice. Přijat 2. listopadu, lůžko u okna. Úmrtní list uvádí 13. listopadu, 03:17."},
	"mala": {"name": "Eva Malá", "role": "Noční sestra", "text": "Přebírala přesuny mezi odděleními. Na recepci po její poslední směně zůstal převozní lístek s iniciálami E. M."},
	"kral": {"name": "Pavel Král", "role": "Technik", "text": "Měl přístup do uzamčené části B. Tu noc měl otestovat spojení strojovny s operačním sálem. V osobním spise zůstal i jeho starší spor s vedením."},
	"havel": {"name": "Viktor Havel", "role": "Primář", "text": "Podepisoval noční rozpisy i hlášení závažných událostí. Po uzavření oddělení jeho kancelář nikdo nevyklidil."}
}

# Fiktivní identifikátory slouží pouze jako porovnávací mechanika hry.
const PROFILES := {"novak": "07 / 42 / 18", "mala": "07 / 24 / 18", "kral": "11 / 24 / 68", "havel": "11 / 42 / 68"}
const SAMPLES := {
	"blood_room": {"title": "A • bočnice lůžka", "code": "07 / 42 / 18"},
	"blood_archive": {"title": "B • vnitřní úchyt B/17", "code": "11 / 42 / 68"}
}
const REPORTS := {"blood_room": "report_room", "blood_archive": "report_archive"}
const EVIDENCE := {
	"transfer": {
		"title": "Převozní lístek č. 061", "room": "Recepce", "kind": "listina",
		"text": "Pod držákem klíčů je přeložený lístek. „13. 11., 03:10. Novák Josef, 104 → oddělení B. Doprovod E. M.“ Místo podpisu příjemce je na rubu rukou připsáno: „Ptejte se u výtahu.“ Dolní roh protíná modrá šikmá čára. Ve sloupci číslo převozu stojí 061.",
		"pickup": "Lístek 061 tvrdí, že sestra odvezla Nováka už ve 03:10. Vezmi ho ke srovnání s pracovní kopií."
	},
	"blood_room": {
		"title": "Vzorek A z lůžka 104", "room": "Pokoj 104", "kind": "vzorek",
		"text": "Pod sklopeným okrajem bočnice lůžka u okna zůstala tmavá stopa. Svou odběrovou sadou jsi zajistil vzorek A a na obálku zapsal místo nálezu. Jméno dárce i čas vzniku jsou zatím neznámé.",
		"pickup": "Vzorek A je v označené obálce. Ve vyšetřovně porovnej jeho profil s osobní kartotékou."
	},
	"carbon": {
		"title": "Průklep pod savákem", "room": "Kancelář primáře", "kind": "listina",
		"text": "Pod savákem leží průklep převozu 061. Stejná modrá čára pokračuje přes rožek, ale kolonka doprovod je prázdná. K průklepu je sponkou připnutý Havelův podepsaný pokyn: „E. M. doplním na vrchní list sám. Položit pod klíče. Kdo se zeptá, toho poslat k výtahu.“",
		"pickup": "Našel jsi průklep formuláře 061 a Havelův pokyn. Stejné číslo hledej na recepci."
	},
	"blood_archive": {
		"title": "Vzorek B ze zásuvky B/17", "room": "Kartotéka oddělení B", "kind": "vzorek",
		"text": "Uvnitř prohnutého úchytu kartotéční zásuvky B/17 je zaschlá krev. Zajistil jsi druhý vzorek. Štítek na zásuvce někdo obrátil bílou stranou ven. Na jeho rubu zůstal původní nápis „Noční služby B“.",
		"pickup": "Vzorek B pochází z vnitřku zásuvky B/17. Profil porovnej na terminálu ve vyšetřovně."
	},
	"statement": {
		"title": "Novákova obálka B/17", "room": "Kartotéka oddělení B", "kind": "výpověď",
		"text": "„Když tehdy zemřel ten člověk na béčku, zanesl jsem primáři noční rozpis. V kolonce služba nebyl nikdo. V hlášení pro rodinu pak stálo, že dozor byl zajištěn. Ten originál mám dodnes. Třináctého ráno ho předám komisi. Josef Novák.“ Uvnitř obálky je původní prázdný rozpis a kopie hlášení, které podepsal Viktor Havel.",
		"pickup": "Novák měl ráno před komisí doložit starou lež. Zásuvka B/17 může objasnit, kdo jeho obálku držel."
	},
	"recording": {
		"title": "Poslední volání ze 104", "room": "Sesterna", "kind": "přepis nahrávky",
		"text": "13. 11. • 03:16:52 • pevná linka 104. Novák: „Tu obálku vám nedám, pane primáři. Ráno přijde komise.“ Druhý hlas: „Vy ji tam nedonesete.“ Novák: „Pusťte mě!“ Ozve se náraz. Ve 03:17 spojení končí. Příloha spisu: lékařská revize později potvrdila násilné úmrtí. Přesný čas hovoru uchovala ústředna.",
		"pickup": "Ve 03:17 někdo přerušil poslední hovor ze 104. Ověř, kdo byl tou dobou u pevných stanic."
	},
	"ledger": {
		"title": "Výpis zkoušky spojení", "room": "Technická místnost", "kind": "provozní výpis",
		"text": "13. 11., společný čas nemocniční ústředny. Dispečink pořídil souvislý záznam zkoušky od 03:16 do 03:19. Eva Malá četla kontrolní slova z pevného mikrofonu na operačním sále. Ze stanice v technické místnosti jí odpovídal Pavel Král. V 03:17 jsou oba hlasy slyšet současně. Dispečer ráno oba osobně identifikoval.",
		"pickup": "Výpis zachycuje Malou i Krále v 03:17. Čas porovnej s přepisem ze sesterny."
	},
	"report_room": {
		"title": "Shoda A • Josef Novák", "room": "Vyšetřovna", "kind": "protokol",
		"text": "Vzorek A z lůžka u okna má v herní kartotéce stejný profil jako Josef Novák. Samotný vzorek neposkytuje čas. Ten lze ověřit v záznamu pevné linky pokoje 104."
	},
	"report_archive": {
		"title": "Shoda B • Viktor Havel", "room": "Vyšetřovna", "kind": "protokol",
		"text": "Vzorek B z vnitřního úchytu B/17 se shoduje s archivním profilem Viktora Havla. Záznam spojuje primáře se zásuvkou. Obsah Novákovy obálky vysvětluje, proč ji hledal."
	}
}
const LINKS := {
	"room": {"title": "Poslední místo oběti", "question": "Které dvě stopy spojují Josefa Nováka s pokojem 104 až do posledního hovoru?", "answer": "Krev na lůžku patřila Novákovi. V telefonním záznamu z téže místnosti mluví ještě po údajném převozu a před koncem spojení osloví primáře."},
	"forgery": {"title": "Falešný převoz", "question": "Které dva předměty ukazují, že někdo nastražil stopu vedoucí k sestře?", "answer": "Číslo 061 i modrá čára sedí. Havel si na originál sám dopsal iniciály Evy Malé a nasměroval pátrání k výtahu."},
	"motive": {"title": "Důvod umlčet svědka", "question": "Čím propojíš muže, který manipuloval se zásuvkou B/17, s obsahem ukryté výpovědi?", "answer": "Havlova krev byla na úchytu B/17. Uvnitř ležel původní rozpis usvědčující Havla z nepravdivého hlášení o smrti pacienta na oddělení B."},
	"alibi": {"title": "Alibi noční směny", "question": "Které dva časované záznamy vyloučí sestru a technika v okamžiku napadení?", "answer": "V témže okamžiku zachytila telefonní ústředna útok v pokoji 104 a dva další zaměstnance u pevných stanic v jiných místnostech."}
}
const LINK_PAIRS := {
	"room": ["recording", "report_room"], "forgery": ["transfer", "carbon"],
	"motive": ["statement", "report_archive"], "alibi": ["recording", "ledger"]
}
const FINAL_TEXT := "Spis podepsán. Viktor Havel zabil Josefa Nováka ve 03:17 na pokoji 104. Novák chtěl ráno předat komisi původní noční rozpis. Havel vzal jeho výpověď, ukryl ji v B/17 a nechal na recepci lístek s iniciálami nevinné sestry. Kopie výpovědi i protokoly jsou nyní součástí spisu. Na ústředně naposledy cvakne relé pokoje 104."

var found: Dictionary = {}
var matches: Dictionary = {}
var links: Dictionary = {}
var solved := false

func has_evidence(id: String) -> bool:
	return found.has(id)

func collect(id: String) -> Dictionary:
	if not EVIDENCE.has(id) or not EVIDENCE[id].has("pickup"):
		return {"ok": false, "text": "Tato položka není volná stopa."}
	if found.has(id):
		return {"ok": true, "text": "Už máš ve spise: " + str(EVIDENCE[id].title)}
	found[id] = true
	changed.emit()
	return {"ok": true, "text": EVIDENCE[id].pickup}

func compare(sample_id: String, person_id: String) -> Dictionary:
	if not SAMPLES.has(sample_id) or not found.has(sample_id):
		return {"ok": false, "text": "Nejdřív zajisti vzorek na místě nálezu."}
	if not PROFILES.has(person_id):
		return {"ok": false, "text": "Vyber osobní kartu pro porovnání."}
	if SAMPLES[sample_id].code != PROFILES[person_id]:
		return {"ok": false, "text": "Bez shody. Zkontroluj všechny tři části profilu a vyber jinou kartu."}
	var report_id: String = REPORTS[sample_id]
	if not matches.has(sample_id):
		matches[sample_id] = person_id
		found[report_id] = true
		changed.emit()
	return {"ok": true, "text": EVIDENCE[report_id].text}

func connect_evidence(link_id: String, a: String, b: String) -> Dictionary:
	if not LINKS.has(link_id):
		return {"ok": false, "text": "Vyber otázku ve spise."}
	if a == b or not found.has(a) or not found.has(b):
		return {"ok": false, "text": "Vyber dva různé zajištěné důkazy."}
	var pair: Array = LINK_PAIRS[link_id]
	if not (pair.has(a) and pair.has(b)):
		return {"ok": false, "text": "Tyto dvě stopy společně závěr nedokládají. Porovnej jejich místo, čas nebo původ."}
	if not links.has(link_id):
		links[link_id] = true
		changed.emit()
	return {"ok": true, "text": LINKS[link_id].answer}

func accuse(person_id: String) -> Dictionary:
	if solved:
		return {"ok": true, "text": FINAL_TEXT}
	if links.size() < LINKS.size():
		return {"ok": false, "text": "Ve spise ještě chybí odůvodnění. Uzavři všechny čtyři otázky v rekonstrukci."}
	if not PEOPLE.has(person_id) or person_id == "novak":
		return {"ok": false, "text": "Vyber jednoho ze tří členů noční směny."}
	if person_id != "havel":
		return {"ok": false, "text": "Výpověď dispečera dává této osobě alibi. Spis zůstává otevřený."}
	solved = true
	changed.emit()
	return {"ok": true, "text": FINAL_TEXT}

func next_hint() -> String:
	if solved:
		return "Spis je podepsaný. Najdi cestu ven z nemocnice."
	for entry in [
		["transfer", "Prohlédni držák klíčů na recepci. Zůstal tam převozní lístek."],
		["blood_room", "Zkontroluj bočnici lůžka u okna v pokoji 104."],
		["recording", "V sesterně zůstal záznam posledního volání."],
		["carbon", "V kanceláři primáře prohlédni savák na stole."],
		["blood_archive", "V kartotéce oddělení B si posviť na vnitřní úchyt zásuvky B/17."],
		["statement", "Prohlédni složku u zásuvky B/17 v kartotéce oddělení B."],
		["ledger", "Výpis z noční zkoušky najdeš v technické místnosti."]
	]:
		if not found.has(entry[0]):
			return entry[1]
	if matches.size() < SAMPLES.size():
		return "Ve vyšetřovně porovnej oba odebrané vzorky s osobními kartami."
	if links.size() < LINKS.size():
		return "Ve spise otevři rekonstrukci. Ke každé otázce přilož dva důkazy."
	return "Na terminálu ve vyšetřovně vyber pachatele a podepiš spis."
