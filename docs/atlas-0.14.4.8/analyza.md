# Jak poznat cenu osvětlení při chůzi nemocnicí

Výchozím bodem je Windows export 0.14.4.7-dev z revize `e49bc44a9291c1bfe297c00d432c859230ab7228`. Ve stejné načtené scéně měníme jednu skupinu parametrů, pohybujeme kamerou a opět obnovíme původní hodnoty. Diagnostické zásahy platí jen po dobu měření na soukromém profilu.

## Světla a společné materiály

| Pohled | High | Bez lokálních stínů | Bez statických stínových skupin | Vypnuté normálové a drsnostní mapy | Bez okluze | High na konci |
|---|---:|---:|---:|---:|---:|---:|
| counter | 8.04 | 6.00 | 7.07 | 7.71 | 8.48 | 8.29 |
| corridor | 9.60 | 6.46 | 8.25 | 9.12 | 9.95 | 9.89 |
| ward | 9.39 | 6.70 | 7.87 | 8.76 | 9.69 | 9.42 |
| entry | 7.33 | 6.46 | 6.85 | 6.54 | 7.72 | 7.62 |
| nave | 7.14 | 6.27 | 6.50 | 6.61 | 7.05 | 7.14 |

Hodnoty jsou mediány doby vykreslení hlavního viewportu v milisekundách. První tři pohledy jsou nemocnice, poslední dva kaple. Různé změny mohou zasáhnout stejnou práci GPU, takže jejich náklady nelze sčítat. Při vypnutí stínů se současně změní vykreslování stínových map i čtení těchto map v opaque passu. Ze staršího souboru měření pochází samostatný marker Render Opaque Pass 4,121 ms ve verzi 0.14.4.6. [Původní GPU dotazy](../atlas-0.14.4.7/data/gpu-passes.json)

## Geometrie, překrytí a viditelnost

Nemocnice má v samostatných stínových meshech 999 580 trojúhelníků. U 49 948 má nejméně jedna dvojice vrcholů stejnou pozici. V kapli odpovídají tyto hodnoty 574 632 a 18 946. V živé nemocnici je osm knihoven dohromady na 107 584 zdrojových trojúhelnících, 166 zásuvek na 103 584 a 33 větracích mřížek na 74 316. V kapli vede 13 dveřních křídel s 51 012, větrací mřížky mají 42 788 a regály šanonů 40 620. Skutečné počty za snímek závisí na viditelnosti, dávkách, stínových průchodech a instancích. [Nemocnice](data/audit0.json) · [Kaple](data/audit3.json)

Testovali jsme odstranění nulových ploch, totožných stínových trojúhelníků a sloučení sousedících trojúhelníků ležících přesně ve stejné rovině při zachování orientace a obrysu. Kontrola přesných binárních souřadnic zachovala součet orientovaných ploch po jednotlivých rovinách všech 69 použitých povrchů. Viditelná geometrie zůstala stejná. V párovém testu stejné scény kleslo u pultu množství zpracovaných trojúhelníků z 2 178 272 na 2 136 032 a GPU čas z 10,591 na 10,518 ms. Pořadí v samostatných opakováních ukázalo, že úspora nepřináší spolehlivě vyšší výkon. Toto zjednodušení není součástí herních dat. [Párový pokus](data/cast-paired.json) · [Přehled podle assetu](data/collapse-stats.json)

Ve stávajícím dělení se opakovaně použité předměty slučují podle materiálu a prostoru. Prodloužené skupiny se mohou dotýkat několika místností. Například nemocniční beton má maximální rozměr skupiny 66,3 m, bílý natřený kov 40,4 m. Tyto rozměry jsou kandidátem na další dělení jen tehdy, když menší skupiny skutečně ušetří rasterizaci a nezvýší cenu dalších draw calls. Předešlý test omezení počtu vláken a snížení počtu okluzních paprsků neprokázal celkovou úsporu. [Původní výsledky nastavení](../atlas-0.14.4.7/data/tuning.json)

Plné části stěn zakrývají další scény pouze ve svém skutečném objemu. U dveří se používá neprůhledná spodní plocha. Při pohybu křídla se její okluze vypne. Sklo, pohled otevřenými dveřmi a odrazy vyžadují konzervativní hranice. Zařízení, animované rekvizity a volné části musí poskytovat i stíny mimo přímý pohled kamery. Vzhledem k nákladům samostatných skupin a potřebě těchto příspěvků nebyl zaveden plošný přepínač viditelnosti místností. Objekty se proto při otočení synchronně nenačítají.

## Experimenty ve Windows exportu

1. U běžného lokálního světla lze před vyhledáváním hloubky zjistit, zda konečná difuzní i zrcadlová složka přesně vyjdou nulové. Kontrola používá stejný výraz pro normálu, směr a úhlový poloměr jako původní světelný model. Modifikované vlastní osvětlení, průsvitnost, clearcoat, backlight, rim, toon, wrap a zápis stínu do alfy se vykreslují původní cestou.
2. Druhá varianta počítala otočenou bázi stínového filtru jednoho všesměrového světla před jeho vzorkovací smyčkou. Může ovlivnit zaokrouhlení referenční aritmetiky a proti první variantě nepřinesla stejnou úsporu.
3. Zkouška hromadného čtení hloubky v okolí PCF vzorku skončila při startu experimentálního Windows enginu kódem 0xC0000005. Tato varianta byla vyřazena.
4. Výše popsaná úprava triangulace zmenšila objem geometrie odesílané do stínů. V samostatných opakováních nedala konzistentní zrychlení. Všechny pokusy proběhly mimo hráčské profily.

Statistika enginu TIME_PROCESS a TIME_PHYSICS_PROCESS není per-frame profil. Godot aktualizuje tyto monitory periodicky. Ve výstupech patří k doplňujícím údajům. Doby celé smyčky snímku, GPU dotazů, fyzikálních akcí a práce testovacího navigátoru se uchovávají zvlášť. Na testovaném notebooku byla dostupná RTX 4060 Laptop s procesorem Ryzen 9 7845HX. Samostatný počítač s RTX 5070 Ti nebyl v této relaci připojen.

## Jednotlivé materiály, svítidla a ruce

Při průchodu u pultu jsme postupně vyřadili stíny tří konkrétních svítidel, stíny baterky nebo jen normálovou a drsnostní mapu jedné skupiny materiálů. U každé položky jsme bezprostředně před změnou i po ní obnovili celý High. Na současně zatíženém systému připadalo na stíny svítidel u souřadnic (6, 2.55, 7) a (6, 2.55, 1.5) podle rozdílu párových mediánů 2,16 a 2,06 ms. Rozdíl mezi oběma jejich referencemi byl 0,36 a 0,21 ms. Světlému natřenému kovu u pultu odpovídalo 0,96 ms při rozdílu referencí 0,15 ms. U bílého kovu v pokoji se obě reference lišily o 21,34 ms, a proto mu z tohoto běhu nelze připsat předpokládanou úsporu. [Změny jednotlivých skupin](data/named-hospital.json)

Výpočet skutečné kostry ruky, úchopu a pohybu jednotlivých prstů jsme samostatně změřili v datovém balíčku 0.15.0-dev. Každý z 11 nástrojů prošel 120 skupinami osmi pohybů. Medián se podle nástroje vešel do 0,24 ms na volání. Měření zachycuje výpočet pózy na CPU. Vykreslení kůže, materiálů a světla v průhledném MSAA viewportu zůstává součástí herních GPU měření. [Výsledky pro každý nástroj](data/hand-pose-cpu.json)

## Samostatné skupiny v kapli

Každou změnu ohraničuje stejný High stav před vypnutím a po obnovení. Zobrazené jsou nejvýše tři skupiny pro každý pohled, u nichž je přínos větší než posun referencí. Časy popisují pouze zadanou polohu a kameru. Všechny položky včetně záporných a kolísavých výsledků obsahuje přiložený záznam.

| Pohled | Samostatně měřená skupina | Před | Vypnutá skupina | Po obnovení | Rozdíl od středu referencí |
|---|---|---:|---:|---:|---:|
| entry | OmniLight3D_12.4_3.0_55.0 | 7.20 ms | 6.51 ms | 7.44 ms | 0.81 ms |
| entry | oak_wood_planks_color.jpg | 7.54 ms | 7.13 ms | 7.54 ms | 0.41 ms |
| entry | sheet_albedo.png | 7.61 ms | 7.41 ms | 7.69 ms | 0.24 ms |
| nave | OmniLight3D_12.4_3.0_55.0 | 7.97 ms | 7.02 ms | 7.96 ms | 0.95 ms |
| nave | oak_wood_planks_color.jpg | 8.19 ms | 7.94 ms | 8.18 ms | 0.25 ms |
| nave | plaster_stone_wall_02_color.jpg | 8.21 ms | 8.00 ms | 8.20 ms | 0.21 ms |

[Všechny jednotlivé skupiny](data/named-groups.json) · [Diagnostické pohledy na překreslení ploch a okludery](index.html)

## Přesné značky finálních herních dat

Samostatný diagnostický Windows renderer spustil přesná data vydání 0.15. Zaznamenal skutečné značky Vulkan a časové úseky hlavní smyčky bez dalších herních relací na RTX. Přesná dvojice snímku a GPU dotazu je dostupná jen tam, kde se časová okna překryla. Profiler sám přidává práci, proto hlavní tabulka FPS vychází z běžného vydaného EXE.

| Mapa | Spárované intervaly | Opaque GPU | Lokální omni stíny | Paralelní směrové stíny a GI | Další GI | CPU okluze | CPU zvuk | CPU hlavní scéna | GPU celkem |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Nemocnice | 6046 / 6124 | 3.160 ms | 0.000 ms | 0.814 ms | 1.135 ms | 0.119 ms | 0.005 ms | 0.294 ms | 8.643 ms |
| Kaple | 5976 / 6048 | 3.363 ms | 0.000 ms | 0.910 ms | 1.495 ms | 0.142 ms | 0.005 ms | 0.295 ms | 8.936 ms |

Následující tabulka uvádí nejtěžší zachycený interval při každém průchodu. Čas posledního předání obrazu zahrnuje i čekání. Souběžné časové značky GPU se mohou překrývat.

| Mapa | Stěnový čas | Předání obrazu | GPU práce | Hlavní scéna | Fyzika | Navigátor testu | Přírůstek pipeline | Změna počtu zdrojů |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Nemocnice | 128.69 ms | 8.54 ms | 7.73 ms | 0.27 ms | 119.81 ms | 119.17 ms | +0 | +0 |
| Kaple | 132.47 ms | 9.04 ms | 9.38 ms | 0.18 ms | 123.20 ms | 122.52 ms | +0 | +0 |

V přehledu jsou všechna jednotlivá měření, oblasti u dveří a v dalších pokojích i označení nejpomalejších snímků. Při souběhu více nákladů jejich pořadí samo o sobě neurčuje příčinu. [Data nemocnice](data/stage-shipped-0.json) · [Data kaple](data/stage-shipped-3.json) · [Každý spárovaný snímek nemocnice](data/stage-shipped-0.csv.gz) · [Každý spárovaný snímek kaple](data/stage-shipped-3.csv.gz)

## První otevření deníku po opravě předkreslení

Při prvním otevření papírové karty během dlouhé nemocniční trasy jsme porovnali snímek, kdy se deník stal viditelným, pět předchozích a čtrnáct následujících. Změnu počtu pipeline měří Godot pro celý snímek. U všech běhů šlo o vstup při fyzické interakci v nemocnici.

| Obsah a šablona | První viditelný snímek | Nové pipeline v tomto snímku | Maximum v okolí |
|---|---:|---:|---:|
| 80fd7e35, nový renderer A | 52.40 ms | +3 | 52.40 ms |
| 80fd7e35, nový renderer B | 58.13 ms | +3 | 58.13 ms |
| 80fd7e35, starší renderer | 55.64 ms | +3 | 55.64 ms |
| ebfe2cd1, nový renderer A | 25.14 ms | +0 | 25.14 ms |
| ebfe2cd1, nový renderer B | 32.45 ms | +0 | 32.45 ms |
| ebfe2cd1, starší renderer | 27.84 ms | +0 | 27.84 ms |

[Surová okna všech prvních otevření](data/first-j-after-fix.json) · [Ověření kamery, laboratoře a návratu do deníku v obou šablonách](data/restored-camera.json)

## Přesné značky vydaného exportu s kompozicí

Samostatný diagnostický Windows renderer spustil přesná data vydání 0.15. Zaznamenal skutečné značky Vulkan a časové úseky hlavní smyčky bez dalších herních relací na RTX. Přesná dvojice snímku a GPU dotazu je dostupná jen tam, kde se časová okna překryla. Profiler sám přidává práci, proto hlavní tabulka FPS vychází z běžného vydaného EXE.

| Mapa | Spárované intervaly | Opaque GPU | Lokální omni stíny | Paralelní směrové stíny a GI | Další GI | CPU okluze | CPU zvuk | CPU hlavní scéna | GPU celkem |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Nemocnice | 6011 / 6093 | 3.193 ms | 0.000 ms | 0.867 ms | 1.112 ms | 0.118 ms | 0.005 ms | 0.280 ms | 8.798 ms |
| Kaple | 5996 / 6077 | 3.419 ms | 0.000 ms | 0.920 ms | 1.461 ms | 0.135 ms | 0.005 ms | 0.282 ms | 9.061 ms |

Následující tabulka uvádí nejtěžší zachycený interval při každém průchodu. Čas posledního předání obrazu zahrnuje i čekání. Souběžné časové značky GPU se mohou překrývat.

| Mapa | Stěnový čas | Předání obrazu | GPU práce | Hlavní scéna | Fyzika | Navigátor testu | Přírůstek pipeline | Změna počtu zdrojů |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Nemocnice | 160.65 ms | 8.23 ms | 8.04 ms | 0.19 ms | 152.18 ms | 151.50 ms | +0 | +0 |
| Kaple | 156.24 ms | 9.06 ms | 8.94 ms | 0.38 ms | 146.76 ms | 145.78 ms | +0 | +0 |

V přehledu jsou všechna jednotlivá měření, oblasti u dveří a v dalších pokojích i označení nejpomalejších snímků. Při souběhu více nákladů jejich pořadí samo o sobě neurčuje příčinu. [Data nemocnice](data/stage-composited-0.json) · [Data kaple](data/stage-composited-3.json) · [Každý spárovaný snímek nemocnice](data/stage-composited-0.csv.gz) · [Každý spárovaný snímek kaple](data/stage-composited-3.csv.gz)
