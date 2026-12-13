# Noční trasy · 0.17-dev I

[Interaktivní grafy](vykon.html) · [Data všech běhů](data/metrics.json) · [Časy jednotlivých snímků, vstupy a senzory](data/frames/) · [Výpočet](https://github.com/Rhazux/3D-Horror-Game/blob/feccc0adb66b70ecdaa1d3baa86e4a29a65f9774/tools/latency/field_017/report.py)

**Notebook, RTX 4060 Laptop, Windows, Vulkan Forward+, nativní 1920 × 1080 High.** Starší balíček c036b2b a nový a09ff83. Tři samostatná spuštění pro každou kombinaci. Pořadí starší → nová, nová → starší, starší → nová. Uvádím medián tří hodnot. Max je nejdelší snímek ze všech tří měření. Sloupce s jednou hodnotou ukazují novou verzi.

| Trasa | FPS před → po | 1% low před → po | 0,1% low | P95 / P99 (ms) | Max. (ms) | Do 8,33 ms | Do 6,94 ms |
|---|---:|---:|---:|---:|---:|---:|---:|
| Nemocnice | 144,6 → 144,7 | 92,9 → 93,0 | 76,8 | 9,02 / 10,00 | 126,91 | 86,4 % | 57,4 % |
| Kaple | 146,4 → 144,9 | 99,2 → 98,8 | 82,8 | 8,15 / 9,34 | 14,33 | 95,7 % | 56,8 % |
| Třídírna | 158,6 → 158,8 | 106,1 → 105,8 | 89,4 | 7,49 / 8,64 | 111,56 | 98,4 % | 83,9 % |
| Kino | 154,8 → 154,7 | 103,9 → 105,6 | 81,3 | 7,49 / 8,69 | 14,59 | 98,5 % | 77,2 % |
| Služebna | 317,8 → 317,4 | 238,6 → 244,8 | 176,4 | 3,74 / 3,85 | 8,75 | 100,0 % | 100,0 % |

**Cíl 120–144 FPS není splněný ve všech situacích.** Nemocnice je v limitu 8,33 ms u 86,4 % snímků, kaple u 95,7 %. V budovách má nejvyšší 1% low třídírna s 105,8 FPS. Průměrný výkon v kapli klesl proti společně měřené 0.16.2-dev o 1 %. Služebna má rezervu, ale nově drží připravenou příručku v paměti. [Odezva fotografie, příručky a odběrů](interakce.md) ukazuje důvod změny. [První měření z verze H](data/verze-H/vykon.md) před opravou je uložené odděleně.

## Co se změnilo

| Trasa | Změna průměru | Změna 1% low | Rozsah tří 1% low po změně | Snímky nad 16,67 ms před → po | Nad 33,33 ms před → po |
|---|---:|---:|---:|---:|---:|
| Nemocnice | +0,1 % | +0,1 % | 79,9 až 94,1 | 1 → 2 | 0 → 1 |
| Kaple | -1,0 % | -0,4 % | 98,8 až 99,6 | 0 → 0 | 0 → 0 |
| Třídírna | +0,1 % | -0,3 % | 84,0 až 106,9 | 1 → 1 | 1 → 1 |
| Kino | ≈ 0 % | +1,7 % | 103,8 až 106,5 | 1 → 0 | 0 → 0 |
| Služebna | -0,1 % | +2,6 % | 240,7 až 250,7 | 0 → 0 | 0 → 0 |

Změna je poměr mediánů. Počty dlouhých snímků jsou součty všech tří jízd. Délka tras se mezi mapami liší. Tři průchody ukazují opakovatelnost na tomto notebooku, nikoli statistickou jistotu malých rozdílů.

### Dva snímky nad 100 ms ve verzi I

V nemocnici přišel ve třetím běhu po 29,67 m v Medical records snímek 126,91 ms. Záznam jej označuje jako chůzi. V třídírně šlo ve třetím běhu o 111,56 ms při značce deníku v Parcel concourse. Nejsou z výpočtu vyřazené. Na starším sestavení nastalo v třídírně při značce dveří ve druhém běhu i 210,22 ms. U obou nových extrémů se počet vytvořených grafických pipeline mezi sousedními odečty nezvýšil. Čas GPU hlavního viewportu v těchto řádcích byl 5,60 a 5,18 ms. Oba ukazatele mohou být vůči fyzickému snímku posunuté. Údaje samy neurčují příčinu čekání.

**Kontrolní opakování mimo původní trojici.** Nejdelší snímky v okně ±15 fyzikálních kroků a maximum z celé dodatečné jízdy jsou v ms. [CSV a senzory](data/kontrolni/).

| Místo a krok | Pokus 1 | Pokus 2 | Pokus 3 | Samostatná kontrola | Maximum celé kontroly |
|---|---:|---:|---:|---:|---:|
| Nemocnice 1581 | 16,50 | 15,58 | 126,91 | 13,74 | 13,74 |
| Třídírna 1020 | 11,86 | 12,84 | 111,56 | 12,26 | 12,26 |

Při dalším profilování zachytit časovou osu hlavního a vykreslovacího vlákna současně se zpožděním prezentace a s časy ovladače. I mimo dva extrémy zůstává těžká trasa kolem sesterny a chodby A. V těchto úsecích je medián 1% low 86,9 a 87,0 FPS.

## Co se dělo při pohybu

Hodnoty v jednotlivých situacích jsou v FPS, vždy 1% low před a po. Krátká událost má malý vzorek a může ji určit jediný snímek. Úsek po blesku odpovídá značce post_storm. Samostatnou značku pro prudké otočení a úsek po blesku měla jen nemocnice. Pomlčka označuje chybějící vzorek. Do interakcí patří stisky hráče, deník i dveře. Kód místnosti v záznamu může při průchodu prahem označovat sousední prostor.

| Trasa | 1% low při otočení | Po blesku | Dveře | Interakce a deník | Nejdelší snímek nové trasy |
|---|---:|---:|---:|---:|---|
| Nemocnice | 121,6 → 121,9 | 115,5 → 115,1 | 105,2 → 104,9 | 96,8 → 95,7 | Medical records · walk · — · 126,91 ms |
| Kaple | — → — | — → — | 111,2 → 113,0 | 97,3 → 102,2 | Public sanctuary · input_journal · — · 14,33 ms |
| Třídírna | — → — | — → — | 115,3 → 116,4 | 109,0 → 109,3 | Parcel concourse · input_journal · — · 111,56 ms |
| Kino | — → — | — → — | 119,9 → 120,2 | 103,8 → 106,7 | Public cinema · input_journal · — · 14,59 ms |

## Zátěž při stejných vstupech

| Trasa v 0.17 | CPU render / GPU ms | Proces / fyzika ms | Volání | Primitiva | RAM / VRAM MiB | Příprava s | W | MHz | °C |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Nemocnice | 1,07 / 5,80 | 8,68 / 0,78 | 742 | 983132 | 2602 / 2168 | 9,16 | 88,3 | 2345,6 | 86,4 |
| Kaple | 1,06 / 6,28 | 8,90 / 1,14 | 740 | 827410 | 2557 / 1482 | 11,93 | 90,4 | 2349,0 | 86,4 |
| Třídírna | 1,03 / 5,53 | 8,54 / 0,79 | 614 | 765921 | 2550 / 1534 | 10,26 | 89,4 | 2353,3 | 86,5 |
| Kino | 1,09 / 5,84 | 8,56 / 0,76 | 726 | 1086736 | 2503 / 1515 | 10,77 | 90,9 | 2356,7 | 86,5 |
| Služebna | 0,71 / 2,87 | 3,65 / 0,61 | 879 | 367988 | 1177 / 730 | 4,49 | 86,9 | 2430,0 | 85,5 |

**Napájení a teplota.** Před úpravou 15/15 AC, nejvýš 87,8 °C, příznak hardwarového teplotního omezení v 0 odečtech. Po úpravě 15/15 AC, nejvýš 87,5 °C, příznak hardwarového teplotního omezení v 0 odečtech. Odečty NVIDIA pokrývají celou GPU, včetně jiných aplikací. Výkonový limit, BIOS ani systémový profil se neměnily. Měřidlo CPU vykreslení a GPU patří hlavnímu viewportu, čas procesu obsahuje i jiné činnosti. Nelze je sčítat. RAM je špička rezidentní části procesu, VRAM je údaj enginu. Doba přípravy READY je podle hodin ovladače od zahájení přípravy scény, v kanceláři od startu procesu.

## Odezva přenosného terminálu

Tři skutečné první stisky v uloženém spisu na každé verzi. Vstup ovladače až k odpovídajícímu vykreslení, bez zpoždění fyzického displeje.

| První stisk | 0.16.2 (ms) | 0.17 (ms) |
|---|---:|---:|
| Field tools | 8,53 / 8,06 / 8,91 | 8,19 / 8,35 / 8,92 |
| Laboratory | 15,68 / 15,15 / 13,92 | 13,93 / 15,65 / 14,78 |
| 02 | 15,98 / 16,05 / 15,45 | 16,04 / 14,92 / 16,99 |
| Compare | 17,09 / 18,20 / 17,17 | 17,05 / 16,36 / 17,26 |
| Review | 14,74 / 16,46 / 17,63 | 15,72 / 15,72 / 16,26 |
| Cite pair | 14,39 / 14,05 / 15,77 | 15,10 / 15,02 / 14,60 |
| Open Both Records | 19,35 / 21,34 / 21,90 | 18,91 / 19,48 / 20,27 |
| Final Report | 10,27 / 10,73 / 10,85 | 10,52 / 10,72 / 11,16 |

## Jak zopakovat porovnání

- [Ovladač trasy](https://github.com/Rhazux/3D-Horror-Game/blob/feccc0adb66b70ecdaa1d3baa86e4a29a65f9774/tools/latency/frame_stability/routes_154.gd) bere uložené vstupy na fyzikálním taktu. Žádný synchronní navigátor nevyhledává trasu během měření. Kódy a hodnoty jsou ve složce frames. Čtyři mapy používají totožné starší kódy, aby změny rozložení nových spisů nezkreslovaly srovnání.
- [Služebna](https://github.com/Rhazux/3D-Horror-Game/blob/feccc0adb66b70ecdaa1d3baa86e4a29a65f9774/tools/latency/field_0162/office.gd) používá otáčení před tabulemi. Samostatně se vyhodnocuje [vstup do laboratoře](https://github.com/Rhazux/3D-Horror-Game/blob/feccc0adb66b70ecdaa1d3baa86e4a29a65f9774/tools/latency/field_0162/clicks.gd). Odběry jednotlivými nástroji, fotografování a práci s nástěnkami měří [samostatný ovladač](interakce.md). Kamera pro inspekci a nahrávání videa jsou při měření vypnuté.
- Průměr FPS je 1000 děleno průměrným časem snímku v ms. 1% a 0,1% low používají nejpomalejší procento nebo promile, počet zaokrouhlený nahoru. P95 a P99 jsou pořadové hodnoty. Každý pomalý snímek zůstává. První čas od založení čítače uprostřed snímku nemá předchozí hranici snímku. V surovém CSV je zachován a v JSON je i výpočet včetně něj v poli inclusive. Souhrn používá kompletní intervaly. Žádná mez pro vyhození extrémů se nepoužívá.
- Samotný počet vykreslovacích volání nedokládá zrychlení. [Diagnostika](vykreslovani.md) ukazuje úsporu viditelných objektů v konkrétních pohledech a hranice závěru.
