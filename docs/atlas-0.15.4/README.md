# Odložené spisy · 0.15.4-dev

[Windows x64](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/4ac137b02cfde318948a9ba20146ceddc20e412b/Odlozene-spisy-0.15.4-dev-Windows.zip) · [Galerie k otevření po stažení](index.html) · [Měření obou verzí](vykon.md) · [Obsah a otisky](package.json)

![Chodba A](B-0-corrA-a.jpg)

| Mapa | Průměr FPS | 1% low | První protokol | Po doplnění |
|---|---:|---:|---:|---:|
| Nemocnice sv. Anny | 132,35 | 81,46 | 1/2 | 2/2 |
| Greywick Picture House | 140,49 | 87,49 | 2/3 | 3/3 |
| North Quay Sorting Office | 145,00 | 92,67 | 3/4 | 4/4 |
| Blackthorn Chapel | 133,62 | 84,92 | 3/3 | nebylo třeba |

RTX 4060 Laptop, 1080p High. Počty v protokolech znamenají doložené odpovědi. [Video 0.15.3](walk-A.mp4) · [Video 0.15.4](walk-B.mp4)

## Průchody podle stop

Na izolovaných profilech jsem ovládal export přes [externí ovladač](../../tools/latency/visible_154.gd) v režimu headless. Po zadání kódu následují pohyb, zamíření a běžné interakce. Četl jsem viditelné texty, polohu na mapě v deníku a výzvy pod zaměřovačem. Při hledání pomáhaly série otočení a výpis výzev. Když není k dispozici kurzor, ovladač nahrazuje pohyb myši relativním otočením. Názvy odpovědí a přílohy jsem vybíral podle podkladů. Nešlo o test s lidským hráčem ani o kontrolu vizuální rozpoznatelnosti stop bez této pomoci.

Po přerušení jsem obnovil postup opakováním kláves a pohybů. Čtyři různá zadání přinesla správné jméno ve všech případech, ale jen 9/12 odpovědí mělo hned dostatečnou oporu. Tři opravy vycházejí ze zpětné vazby po odevzdání a využívají zopakování části cesty na čistém profilu. Nejsou to další nezávislé pokusy. Všech sedm uzavřených protokolů jsem ověřil v archivu.

| Kód a obtížnost | Co rozhodlo bez vyzrazení jména | Archiv |
|---|---|---|
| N111-AAFRA-A · Beginner | Dva čitelné krevní znaky odpovídaly dvěma kartám. Rozhodla nezávislá evidence pohybu. Druhý pokus přidal lékařskou zprávu vysvětlující význam cizí krve. | [první](data/public-5.json) · [oprava](data/public-6.json) |
| N223-AAG6R-A · Investigator | Časy jsem srovnal přes dvojí zabzučení a zápis o relé. Tvrzení o přítomnosti u stolu nesedělo. K doložení jména chyběl provázek a dobové fotografie. | [první](data/public-2.json) · [oprava](data/public-8.json) |
| N333-AAG6W-A · Specialist | Porovnání originálu výdejní knihy s přepsanou kopií a seznamem průkazů. Pro místo útoku bylo třeba přiložit zpracovaný vzorek a lékařskou zprávu. | [první](data/public-3.json) · [oprava](data/public-7.json) |
| N443-AAG63-A · Expert | Provázek odebraný pinzetou, páska a pozměněný zápis měly společnou kombinaci znaků. Fotografie a protokol doložily souvislost s událostí. | [první](data/public-4.json) |

## Technické kontroly

- [Matice](data/matrix.csv) obsahuje 16 kombinací a N223-AD5JS-A. Automatický ovladač splnil 17/17 případů a 47/47 odpovědí. Testy prázdného, chybného a slabého protokolu skončily 0/2, 1/2 a 0/2. Testy spouštíme vedle exportu přes dočasný override mimo distribuční složku.
- [Historické kódy](data/source-nc_v1_codes_test.txt) 262/262, [starý archiv po restartu](data/source-legacy_archive_restart.txt), [kariéra](data/source-nc_career_test.txt) včetně záměrně poškozeného JSON a obnovy ze zálohy, [deník](data/source-casebook_015.txt) 118 kontrol. Tyto kontroly běžely ze zdrojů. V exportu prošlo [pokračování](data/qa-continue.txt), [přerušený odběr](data/qa-sample.txt), otisk, páska, pinzeta, stěna, snížená poloha, sklo a [telefon ve Vulkanu](data/qa-receiver-gpu.txt). První test telefonu bez vykreslení nedošel k výsledku, čekal na vykreslený snímek.
- [12 přechodů mezi výjezdy, služebnou a archivem](data/soak.txt) zahrnovalo šest návštěv kaple. Po návratu vždy 905 uzlů, 0 osiřelých uzlů a žádný přeživší sledovaný přehrávač. Jeden zdroj chapel_air.wav se využíval opakovaně. Počty prostředků se ustálily na 517. Špičky [pracovní sady](data/soak-rss.csv) v druhé polovině 466–489 MiB. Test sleduje životnost uzlů, není úplným sčítáním všech nativních objektů AudioStreamPlaybackWAV.
- [80 měření křídel dveří](data/source-door_audit.txt) hlásí volnou dráhu. [Rozmístění pro různé kódy](data/source-nc_placement_test.txt), [okna](data/source-glass_audit.txt) a [světla](data/source-light_audit.txt). Kontaktní listy [1](kontrola-0.jpg), [2](kontrola-1.jpg), [3](kontrola-2.jpg), [4](kontrola-3.jpg) zahrnují 322 obrazů ze čtyř map a 10 ze služebny. 321 [pozic kamery](data/poses.json) je shodných pro A i B, blesk je zvlášť. Některé diagnostické záběry zasahují do nábytku nebo notových stojanů. Z těchto pohledů nelze zaručit absenci všech drobných kolizí.
- Otevřené potíže jsou české výzvy původního výtahu, rozvaděče a klávesnice, předčasná nabídka odběru u skříňky a obtížný výběr po posunu dlouhého protokolu v headless ovladači. Pro další test ověřit skutečnou myš a scroll. Dosažitelnost všech stop pod nábytkem a ve všech rozích ještě není prokázána.

### Poznámka k ovladači průchodu

Při ukončování čekal původní pomocný skript po dvou sekundách znovu na povel, když hra ještě uvolňovala zvuky. Všechny relace jsem nechal doběhnout dalším intervalem snímků. Ve zveřejněném pomocném skriptu už při ukončování běží snímky až do odpojení. Tato změna testovacího ovladače po měření nemění EXE ani PCK.
