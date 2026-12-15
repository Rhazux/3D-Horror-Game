---
title: Chodba A a stínové mapy v kapli · High R4
date: 2026-12-15
tags: [vykon, testy, vyvoj]
---
# Odložené spisy · 0.18-dev Ledger 05 · High R4

[Windows ZIP](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/86041bd23d22dbd7ae071bbee4b181adb9bca0dc) · [Galerie](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/7b05fb30485dcff632dcf323c1effc381774a76b) · [Data a postup](../../docs/atlas-0.18/high-r4/README.md)

V chodbě A se 1% low změnilo z 100,4 na 104,2 FPS. Při otočce za běhu se průměr změnil z 123,4 na 127,5 FPS a 1% low z 99,9 na 102,2 FPS. Do 8,33 ms se při otočce vešlo 74,8 % snímků. Cíl stabilních 120–144 FPS zůstává otevřený.

![Otočka v nemocnici](../../docs/atlas-0.18/high-r4/images/hospital-R4-2521.jpg)

## Chodba A

Pro stíny smíme vynechat objekt jen tehdy, když se celý jeho obal při pohledu ze světla promítne s rezervou do jedné plné zdi. Při pohybu kontrolujeme i prostor mezi oběma polohami. Dveřní otvory zůstávají volné. V kontrolním kroku 2500 se počet prvků ve stínech změnil z 1 758 na 901, přímý obraz zůstal na 323 prvcích. Vzorkování měkkých stínů, jejich rozlišení a předvolba High se nemění.

V SDFGI zůstává přepočet podle skutečných povrchů. Pokud se povrch hýbe, přeskočíme přípravnou fázi, která by se po ověření polohy musela zopakovat. Při hledání nejbližšího bodu se sdílejí části výpočtu vzdálenosti. Zůstává stejné rozhodování při shodě. Nadále sleduj zejména kroky 2522, 2568 a 2600 a porovnávej časovou osu GPU s čekáním hlavního vlákna.

### Čtyři opakovaná zpomalení v chodbě A

Pro každé okno dvou kroků uvádíme nejpomalejší interval hry a čas hlavního pohledu na GPU ve stejném řádku, obojí v milisekundách. Hodnoty GPU mohou být posunuté vůči aktuálnímu snímku. Rozdíl mezi oběma sloupci nelze přímo vykládat jako čas CPU.

| Kroky | Jízda 1 · hra / GPU | Jízda 2 · hra / GPU | Jízda 3 · hra / GPU |
| --- | ---: | ---: | ---: |
| 2521–2522 | 9,454 / 9,074 | 10,011 / 8,915 | 9,073 / 8,941 |
| 2554–2555 | 10,119 / 6,763 | 9,649 / 6,950 | 9,812 / 6,878 |
| 2568–2569 | 10,347 / 6,679 | 9,347 / 6,799 | 9,770 / 7,035 |
| 2599–2600 | 9,451 / 8,457 | 9,661 / 8,439 | 9,767 / 8,613 |

Na 2522 a 2600 čas samotného hlavního pohledu na GPU přesahoval 8,33 ms. V oknech 2554–2555 a 2568–2569 se čas hlavního pohledu pohyboval od 6,68 do 7,04 ms, interval hry byl delší. Pro další analýzu zachyť v jednom běhu také práci dalších pohledů, hlavní smyčku a čekání na prezentaci. V každé jízdě je v samotné otočce jen kolem 240 intervalů. Na výsledku 1% low se tak podílejí tři nejdelší snímky. [Podklady](../../docs/atlas-0.18/high-r4/data/focus.json)

## Kaple

V kroku 775 při prvním zaměření dokumentu klesl medián nejdelšího snímku z 10,86 na 7,45 ms. Ve zvlášť měřeném rozkladu se špička změnila z 2 024 na 1 651 položek. Část skoku zůstává, protože záběr potřebuje nové stíny a výzvu k interakci.

V R3 nastal skok ze zhruba 910 na 2 030 při změně směru o 109,5°. V detailním záznamu 910 → 2 024 přidaly dvě oblasti směrového stínu 504 položek, aktualizace bodového světla 352 a baterka 132. Hlavní obraz klesl ze 107 na 54. Část rozdílu vytváří rozhraní. V R4 je výsledek 878 → 1 651 včetně světel a rozhraní. Příprava znaků nápovědy probíhá po částech během úvodu.

![První zaměření v kapli](../../docs/atlas-0.18/high-r4/images/chapel-R4-775.jpg)

Ve starším průchodu kaplí trval snímek 48,308 ms. Hra zrovna zpracovávala chůzi před první interakcí. Při třech nových průchodech trval nejdelší snímek v krocích 755–762 celkem 6,639 ms. Původní záznam nestačí k určení přesného místa čekání. Na otevření dokumentu kolem kroku 820 navazuje samostatná špička. Ve druhé jízdě R4 to bylo 16,424 ms. Ve třetí nastaly při chůzi v kroku 144 a při běhu v kroku 1283 delší intervaly 19,525 ms a 17,432 ms mimo práci s dokumentem. [Časy úseků](../../docs/atlas-0.18/high-r4/data/focus.json)

## Nejdelší snímky

V 11 z 12 jízd R4 připadl nejdelší snímek na vstup pro interakci. V třídírně šlo třikrát o krok 939 a v kině o krok 1166 nebo 1167. V nemocnici se maximum objevilo v archivu zdravotnické dokumentace v krocích 1372 a 1588. V kapli vyšlo dvakrát na otevření dokumentu, naposledy na chůzi v předsíni. Při dalším měření odděl pozastavení světa od přípravy deníku a změny režimu kurzoru. [Záznam maxim](../../docs/atlas-0.18/high-r4/data/maxima.csv)

## Výsledky

| Místo | Ø FPS R3 → R4 | 1% low R3 → R4 | P99 R4 (ms) | Maximum R4 (ms) | Do 8,33 ms | Do 6,94 ms |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Nemocnice sv. Anny | 155,5 → 158,1 | 106,4 → 109,8 | 8,69 | 13,25 | 98,1 % | 76,8 % |
| ↳ Chodba A | 128,8 → 133,3 | 100,4 → 104,2 | 9,21 | 10,35 | 86,8 % | 24,2 % |
| ↳ Otočka za běhu | 123,4 → 127,5 | 99,9 → 102,2 | 9,66 | 10,35 | 74,8 % | 8,4 % |
| ↳ Sesterna | 136,0 → 138,1 | 102,8 → 103,5 | 8,81 | 11,30 | 97,6 % | 37,9 % |
| ↳ Dveře v chodbě | 135,6 → 140,5 | 111,0 → 112,7 | 8,37 | 9,60 | 98,7 % | 43,3 % |
| Kaple | 158,5 → 160,4 | 107,7 → 107,8 | 8,01 | 19,53 | 99,3 % | 90,1 % |
| Třídírna | 171,8 → 174,0 | 116,2 → 121,1 | 7,30 | 17,76 | 99,7 % | 97,4 % |
| Kino | 164,1 → 167,8 | 115,1 → 126,4 | 7,36 | 13,38 | 99,9 % | 96,9 % |

Na RTX 4060 Laptop proběhlo 24 měření na 1920 × 1080 High. Každou ze čtyř map jsme projeli třikrát v R3 a třikrát v R4. Zvlášť jsme porovnali 48 pohledů ze stejných kamer. Po stažení prošla kontrola 25 souborů, čtyři automatická vyšetřování s výsledkem 2/2 včetně archivu a tři kontroly focení a zápisu. Maximum zahrnuje nejdelší snímek ze všech tří jízd. Ostatní hodnoty jsou mediány. Izolované diagnostické běhy do těchto hodnot nevstupují. SSIM jasu v mediánu vychází 0,99828 v nemocnici a 0,99978 v kapli. Porovnání je omezené na zachycené pohledy.

## Zdroj a kontrola

- Změny rendereru [f042c900d](https://github.com/Rhazux/3D-Horror-Game/tree/f042c900d67e25da190cbaadc19aaccdca9c0c61/tools/engine). F5 používá vlastní renderer editoru. Měřené chování je ve Windows EXE R4.
- Při běžném exportu editor znovu zapsal i jiné assety. Aby se obrazové srovnání týkalo rendereru a nápovědy, balíček R4 používá stejná data jako R3 kromě skriptu HUD. Zkontrolováno všech 1 362 položek. Zachována původní nemocnice, případy i formát profilů.
- SHA-256 staženého ZIPu je `41f2c871ad7d7c9a6129c93bcd6bf4a401ff75a1208ce49774f49a30ba68510a`.
- Výsledky přepočítá `python -B tools/latency/field_01808/verify.py`. Pro kontrolu projekcí a bodů SDFGI spusť `grid_checks.py` ve stejné složce.

[[technika/vykon|Výkon]] · [[technika/testy|Testy]] · [[technika/graphify|Graphify]] · [[vyvoj/denik-vyvoje|Vývojový deník]] · [[vyvoj/stav-0-18-r3|Předchozí srovnání]]
