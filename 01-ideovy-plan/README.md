# Ideový plán hry

[Zpět na hlavní stránku projektu](../README.md)

## Formální název projektu

**Explore Abandoned Hospital**. Daniel Verner, 2026, VOŠ, SPŠ a SOŠ Varnsdorf. Kapitola **Poslední služba** sleduje případ pokoje 104.

## Marketingový úvodník

V 03:10 měl pacient Josef Novák odjet z interny. O sedm minut později někdo na jeho lůžku stiskl tlačítko hovoru. Dnes je nemocnice sv. Anny prázdná. Rodina má ráno převzít úmrtní spis a požádala tě, abys zjistil, co se na pokoji 104 skutečně stalo. V přítmí recepce najdeš lístek s iniciálami sestry. Jenže někdo už před tebou rozhodl, kam máš jít a koho máš podezírat.

Vezmi baterku a odběrovou sadu. Za dveřmi oddělení B leží původní rozpis noční služby. Jestli ho vyneseš ven, může po letech změnit víc než jediný úmrtní list.

## Popis hry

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
| Godot 4, GDScript | Hra pro Windows, pohyb a kolize, světla, zvuk, evidence, laboratorní rozhraní a závěry. |
| Blender a Python | Modely nábytku, ducha a vyšetřovacích rekvizit. |
| Python s Pillow, NumPy a SciPy | Tvorba tiskovin a materiálů prostředí, příprava zvuků. |
| Git a GitHub | Historie projektu, verzování zdrojů a školní dokumentace. |

## Dvě hypotézy

Test proběhne s deseti lidmi, kteří tuto verzi ještě nehráli. Každý dostane stejnou sestavu hry, zapnutý zvuk a pokyn zjistit, co se stalo na pokoji 104. Může používat všechny nápovědy hry. Pozorovatel změří stopkami čas od začátku ovládání postavy po odchod z budovy včetně času stráveného čtením a vyšetřováním. Zapíše druh zakončení a případnou pomoc zvlášť.

| Hypotéza | Jak ji vyhodnotím |
| --- | --- |
| **1. Alespoň 7 z 10 hráčů při prvním průchodu ohodnotí napětí známkou 4 nebo 5 na pětibodové škále.** | Po skončení se zeptám „Jak silné napětí jsi při hraní cítil?“ Jednička znamená žádné napětí, pětka velmi silné. Spočítám odpovědi 4 a 5. |
| **2. Alespoň 8 z 10 hráčů samostatně odejde s uzavřeným spisem a vlastními slovy vysvětlí jeden rozpor v převozním lístku.** | U každého zapíšu zakončení a odpověď na otázku, co se s lístkem neshodovalo. Uznám například čas posledního volání nebo rozdíl mezi originálem a průklepem. |

Hypotéza platí při dosažení uvedeného počtu. U druhé se dokončení a vysvětlení počítají společně za každého hráče. Původní říjnová hypotéza sledovala samostatný útěk do deseti minut. Pro verzi s vyšetřováním se čas zaznamenává jako samostatný naměřený údaj. Výsledky lidských testů zatím čekají na vyplnění.

[Kritéria a výsledky](../docs/09-zaver.md)
