# Ideový plán hry

[Zpět na hlavní stránku projektu](../README.md)

## Formální název projektu

**Odložené spisy**. Daniel Verner, 2026, VOŠ, SPŠ a SOŠ Varnsdorf. Do verze 0.8 vznikal projekt pod pracovním názvem *Explore Abandoned Hospital* s jediným pevným příběhem. Od verze 0.9 je hra celá postavená na opakovaně hratelných, generovaných případech.

## Marketingový úvodník

Každou noc v této budově skončil něčí život jinak. Na oddělení znovuotevřených spisů leží desky, které nikdo nedořešil: redaktor, který zemřel večer před vydáním, vedoucí příjmu, jejíž hlas zazněl ze špatné linky, nebo svědek, který přísahal, že ze své židle všechno viděl. Převezmi spis, vyber si, jak těžkou službu zvládneš, a vstup do opuštěné nemocnice sv. Anny.

Nikdo ti neřekne, kdo lže. Řeknou ti to papíry, pásky, vzorky a tvoje vlastní oči. Každá fotka podezřelého ve tvém deníku čeká na razítko. Až závěr podepíšeš, někdo po letech konečně dostane jméno, dopis nebo omluvu. A na stole už leží další spis, který bude úplně jiný.

## Popis hry

Hráč v menu zvolí **Nový případ** a jednu ze čtyř obtížností (3–6 podezřelých, 4–7 místností, 0–2 zavádějící linie). Hra sestaví spis z knihovny šesti dramatických rodin, každá má dvě dějové varianty. Ověří, že je spis z dosažitelných stop řešitelný jediným způsobem, a postaví pro něj nemocnici v jedné ze čtyř dispozic s místnostmi zařízenými podle příběhu.

| Fáze | Co hráč dělá |
| --- | --- |
| Spisová složka | Přečte oběť, hlášení služby, důvod znovuotevření a otevřenou otázku a uvidí nákres známých místností. |
| Nemocnice | S baterkou prohledává recepci, místo činu, sesternu, laboratoř a podle obtížnosti i archiv, technické zázemí a konzultační sál. Obrací listy, pouští záznamy, odebírá vzorky a ověřuje výhled z místa svědka. |
| Výslechy | Přes služební linku vyslýchá pamětníky a předkládá jim nalezené podklady. |
| Vyšetřovací deník | Třídí podezřelé (razítka PODEZŘELÝ / VYLOUČEN), důkazy, časovou osu a souvislosti. Může si vzít třístupňovou nápovědu. |
| Laboratorní terminál | Porovná vzorky s kartotékou a podepíše závěr: kdo, kde, kdy a o jaký spor šlo, doložený aspoň dvěma podklady z různých pramenů. |

Hráč ovládá pohyb přes WASD, sprint přes Shift, baterku přes F a interakce přes E. Deník otevře klávesou J. Chybný závěr hra vrátí s odkazem na podklad, kterému odporuje, a důkazy zůstávají. Spis jde kdykoli odložit do archivu a později dohrát, případně zahrát znovu podle kódu.

## Popis audiovizuálu

Zašlá nemocnice se zelenošedými stěnami, studeným světlem zářivek a baterkou je kontrastem k teplému papíru spisů. Rozhraní působí jako fyzické předměty na stole vyšetřovatele: manilová spisová složka, kožený deník s barevnými záložkami, polaroidy s lepicí páskou, razítka a strojopis, zelený CRT terminál v laboratoři. Nadpisy jsou výrazné (Anton), text čitelný (Crimson Text), důkazy mají plný přepis a nic nespoléhá jen na barvu.

Zvuk drží napětí bez lekaček na každém kroku: prostorové kroky, praskání zářivek, déšť u oken, telefonní linka, zvonek. Kdo chce klidnější hru, zapne v přístupnosti klidný režim (méně blikání a lekaček).

## Chystané použité technologie

| Technologie | Využití |
| --- | --- |
| Godot 4, GDScript | Hra pro Windows, generátor a řešič případů, stavba mapy podle spisu, pohyb, světla, zvuk, deník, terminál, ukládání. |
| Blender a Python | Modely nemocnice, nábytku a důkazů. |
| Python s Pillow, NumPy a SciPy | Textury, tiskoviny, grafika deníku a spisové složky, zvuky a hudba. |
| Git a GitHub | Historie projektu, verzování zdrojů a školní dokumentace. |

## Dvě hypotézy

Test proběhne s deseti lidmi, kteří hru ještě nehráli, na exportované hře pro Windows se zapnutým zvukem. Pozorovatel zapisuje čas od převzetí spisu po podepsání závěru (čtení se počítá), použité nápovědy a odpovědi na otázky níže.

| Hypotéza | Jak ji po vydání ověřím |
| --- | --- |
| **1. Alespoň 7 z 10 hráčů při prvním průchodu ohodnotí napětí známkou 4 nebo 5 na pětibodové škále.** | Po skončení otázka „Jak silné napětí jsi při hraní cítil?“ (1 = žádné, 5 = velmi silné). Spočítám odpovědi 4 a 5. |
| **2. Alespoň 7 z 10 hráčů na obtížnosti Vyšetřovatel uzavře dva po sobě jdoucí spisy a u druhého vlastními slovy vysvětlí, proč by postup, který fungoval u prvního, vedl k chybnému závěru.** | Hráč odehraje dva spisy za sebou. Po druhém odpoví na otázku „Co bylo u druhého případu jinak než u prvního?“. Uznám odpověď, která jmenuje rozhodný rozpor (např. „tady hlas pocházel z přehrávky“, „tady svědek ze židle neviděl“). Kódy obou spisů hra zaznamená v archivu. |

Hypotéza platí při dosažení uvedeného počtu. Výsledky lidských testů zatím čekají na vyplnění.

[Kritéria a výsledky](../docs/09-zaver.md)
