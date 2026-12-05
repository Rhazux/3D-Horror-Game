# Ideový plán hry

[Zpět na hlavní stránku projektu](../README.md)

## Formální název projektu

**Explore Abandoned Hospital**. Daniel Verner, 2026, VOŠ, SPŠ a SOŠ Varnsdorf. Hlavní režim **Nový případ** nabízí opakovaně hratelné vyšetřování, kapitola **Poslední služba** sleduje pevný případ pokoje 104.

## Marketingový úvodník

Každou noc v této budově skončil něčí život jinak. Převezmi spis, vyber si, jak těžkou službu zvládneš, a vstup do opuštěné nemocnice, kde na tebe čeká fotografie, která neukazuje tvář, hlas, který zazněl pozdě, nebo svědek, který ze svého místa nemohl vidět to, co přísahal. Nikdo ti neřekne, kdo lže. Řeknou ti to papíry, pásky a tvoje vlastní oči. A až spis podepíšeš, někdo konečně dostane dopis, jméno nebo omluvu, na kterou čekal léta.

V 03:10 měl pacient Josef Novák odjet z interny. O sedm minut později někdo na jeho lůžku stiskl tlačítko hovoru. Dnes je nemocnice sv. Anny prázdná. Rodina má ráno převzít úmrtní spis a požádala tě, abys zjistil, co se na pokoji 104 skutečně stalo. V přítmí recepce najdeš lístek s iniciálami sestry. Jenže někdo už před tebou rozhodl, kam máš jít a koho máš podezírat.

Vezmi baterku a odběrovou sadu. Za dveřmi oddělení B leží původní rozpis noční služby. Jestli ho vyneseš ven, může po letech změnit víc než jediný úmrtní list.

## Popis hry

**Nový případ (od verze 0.8).** Hráč vybere jednu ze čtyř obtížností (3–6 podezřelých, 4–7 místností, 0–2 zavádějící linie). Hra sestaví spis z knihovny šesti dramatických rodin, ověří, že je z dosažitelných stop řešitelný jediným způsobem, a postaví pro něj nemocnici v jedné ze čtyř dispozic. Hráč čte briefing, vstoupí do vestibulu a vyšetřuje: obrací listy, poslouchá záznamy, odebírá vzorek, ověřuje výhled z místa svědka, vyslýchá přes služební linku a na terminálu podepíše závěr se dvěma nezávislými podklady. Další spis je jiná vražda s jiným rozhodným rozporem a jiným způsobem usvědčení.

**Příběhový případ – Poslední služba:**

V 3D hororu pro jednoho hráče budu spojovat průzkum, vyšetřování a návrat do známých míst za změněného světla. V nemocnici hráč řeší dvě konkrétní věci. Obnovuje proud, aby mohl otevřít východ, a shromažďuje důkazy o poslední noci bývalého vrátného Josefa Nováka. Odchodu s vyřešeným případem předchází podepsání závěru v počítači vyšetřovny.

| Místo | Co v něm hráč dělá |
| --- | --- |
| Recepce, pokoje interny | Porovná první verzi událostí se stopami u lůžka a najde klíč od sesterny. |
| Sesterna a vyšetřovna | Získá přepis posledního hovoru, rozluští kód, opraví napájení a na terminálu porovná vzorky. |
| Kancelář primáře a údržba | Prohlédne pracovní podklady k převozu a otevře si přístup na oddělení B. |
| Kartotéka oddělení B, márnice a technická místnost | Zajistí další vzorek, spojí výpověď se starším případem a ověří pohyb noční směny. Spuštěním generátoru zprovozní východ. |

Hráč ovládá pohyb přes WASD, sprint přes Shift, baterku přes F a světové interakce přes E. Zápisník s důkazy otevře klávesou J. Pro každý závěr v rekonstrukci vybere dva různé nálezy. Chybný pokus umožní přehodnotit teorii bez ztráty důkazů. U východu si může zvolit i dřívější konec s neuzavřeným případem.

Říjnový návrh začínal čtyřmi propojenými prostory, klíčem a pojistkou. V betaverzi je mapa rozdělena do patnácti prostorů včetně obou chodeb. Rozšíření příběhu využívá dosavadní místnosti. Nové průchody s lidmi změří čas potřebný pro přečtení, porovnání a vlastní úsudek.

## Popis audiovizuálu

Přes dveře a zašlý nemocniční nábytek povedou hráče čitelné názvy místností. Zelenošedé stěny a studené světlo oddělení doplní papír průpisových formulářů, modrý inkoust a světlo starého laboratorního terminálu. Důkazy mají v zápisníku plný čitelný přepis. Hráč může identifikovat profil i bez spoléhání na barvu.

Ústředním zvukem je pacientský zvonek. Podle jeho směru hráč hledá lůžko. Později ho prostorové kroky, déšť u oken a rozbíhající se generátor vedou přes stejné místo za jiných podmínek. Přepis posledního hovoru nese přesný čas i obě repliky potřebné k řešení.

## Chystané použité technologie

| Technologie | Využití |
| --- | --- |
| Godot 4, GDScript | Hra pro Windows, pohyb a kolize, světla, zvuk, evidence, laboratorní rozhraní a závěry, generátor a řešič případů, stavba mapy podle spisu. |
| Blender a Python | Modely nábytku, ducha a vyšetřovacích rekvizit. |
| Python s Pillow, NumPy a SciPy | Tvorba tiskovin a materiálů prostředí, příprava zvuků. |
| Git a GitHub | Historie projektu, verzování zdrojů a školní dokumentace. |

## Dvě hypotézy

Test proběhne s deseti lidmi, kteří tuto verzi ještě nehráli, na exportované hře pro Windows se zapnutým zvukem. Pozorovatel zapisuje čas od převzetí ovládání po podepsání závěru (čtení se počítá), použité nápovědy a odpovědi na otázky níže.

| Hypotéza | Jak ji po vydání ověřím |
| --- | --- |
| **1. Alespoň 7 z 10 hráčů při prvním průchodu ohodnotí napětí známkou 4 nebo 5 na pětibodové škále.** | Po skončení otázka „Jak silné napětí jsi při hraní cítil?“ (1 = žádné, 5 = velmi silné). Spočítám odpovědi 4 a 5. |
| **2. Alespoň 7 z 10 hráčů na obtížnosti Vyšetřovatel uzavře dva po sobě jdoucí nové případy a u druhého vlastními slovy vysvětlí, proč by postup, který fungoval u prvního, vedl k chybnému závěru.** | Hráč odehraje dva spisy za sebou. Po druhém odpoví na otázku „Co bylo u druhého případu jinak než u prvního?“. Uznám odpověď, která jmenuje rozhodný rozpor (např. „tady hlas pocházel z přehrávky“, „tady svědek ze židle neviděl“). Hra kód obou spisů zaznamená v archivu. |

Hypotéza platí při dosažení uvedeného počtu. Výsledky lidských testů zatím čekají na vyplnění.

[Kritéria a výsledky](../docs/09-zaver.md)
