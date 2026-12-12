# Nemocnice a stabilita snímků

[Výkon vydaného Windows buildu a snímky z odběru](#finální-vydání-s-ověřenou-kompozicí)

Nevykreslovat příspěvek světla s nulovou intenzitou zrychlilo vykreslení ve třech ověřených pohledech nemocnice. Přiložené srovnání používá stejnou kameru i zdroj světla. [Otevřít obrazovou galerii](index.html) · [Rozbor geometrie, světel a portálů](analyza.md)

[Srovnání verzí na dlouhých trasách všech map](dlouhe-trasy.md)

## Zahřáté porovnání pěti variant

GeForce RTX 4060 Laptop a Ryzen 9 7845HX. Nativní 1920 × 1080, High, stejné FOV, zapojené napájení. Každý sloupec níže uvádí medián GPU času při prvním a při druhém průchodu v milisekundách. Kamera se opakovaně otáčí. Každá poloha má 320 vzorků na běh. Druhá pětice mění pořadí verzí na opačné. V tomto okně ostatní herní procesy nevykreslovaly. Výkon čipu byl přibližně 55 W a vytížení GPU 99 %.

| Verze nebo zásah | Pult | Chodba A | Pokoj | GPU takt MHz |
|---|---:|---:|---:|---:|
| 0.14.4.6 | 11.181 / 10.860 | 12.354 / 12.087 | 11.209 / 11.355 | 1905 / 1897 |
| 0.14.4.7 | 10.793 / 10.941 | 12.019 / 12.263 | 11.166 / 11.274 | 1920 / 1905 |
| Nulový příspěvek světla | 10.240 / 10.125 | 11.663 / 11.528 | 10.104 / 10.085 | 1920 / 1905 |
| Rotace báze PCSS | 10.658 / 10.715 | 11.864 / 11.881 | 11.040 / 11.153 | 1905 / 1920 |
| Stínová geometrie | 10.866 / 10.904 | 12.056 / 12.220 | 11.003 / 11.439 | 1905 / 1905 |

Nový shader snížil čas u pultu přibližně o 5 až 7 %, v chodbě o 3 až 6 % a v pokoji o 10 až 11 %. Při intenzivním osvětlení jsou i vybrané pevné pohledy nad rozpočtem 8,33 ms pro 120 FPS. [Mediány, P99 a otisky obou souborů](data/five-variants.json)

## Přiřazení pomalých snímků k práci enginu

Přesné časové značky Windows exportu s diagnostickým rendererem dovolují spojit CPU práci konkrétního snímku s původním Vulkan dotazem. Ukládají se i doby předání obrazu, čekání rendereru, průchodu okluzí a aktualizace zvuku. Dva další procesy hry během diagnostiky používaly stejnou grafickou kartu. Tato data slouží k hledání příčin. Srovnání výkonu pěti variant výše proběhlo samostatně.

| Mapa | Přesně spárované snímky | Medián opaque GPU | Medián CPU okluze | Medián CPU aktualizace zvuku | Nejdelší spárovaný snímek |
|---|---:|---:|---:|---:|---:|
| Nemocnice | 3372/3458 | 6.812 ms | 0.134 ms | 0.015 ms | 2634.062 ms |
| Kaple | 3642/3724 | 5.534 ms | 0.161 ms | 0.014 ms | 354.728 ms |

První fyzický dokument **Porter’s book · clock setting** vytvořil při tomto studeném průchodu nemocnicí 18 nových pipeline. V nejslabším snímku trvalo odevzdání a prezentace snímku 2577,8 ms. Z toho CPU marker grafického zařízení naměřil 2574,2 ms, zatímco součet skutečné GPU práce byl 14,4 ms. Aktualizace zvuku zabrala 0,018 ms a hledání viditelných instancí 0,235 ms. Deník se otevřel až poté. Výrazně pomalejší snímky způsobené přepočtem A* cesty jsou v surových datech označené samostatně. V dalších pomalých snímcích můžeme popsat činnost rendereru a změny počtu prostředků. Přesná příčina případného čekání mimo zachycené markery zůstává neurčená. Vykreslení lokálních a směrových stínů v kombinovaném paralelním markeru nelze sčítat s GI. Aktualizace zvuku na hlavním vlákně nezahrnuje časování všech callbacků WASAPI. [Nemocnice, značky a nejpomalejší snímky](data/stage-probe-v1-0.json) · [Kaple](data/stage-probe-v1-3.json)

## První fyzický dokument

Za načítací clonou se do skutečného MSAA viewportu ruky předkreslí folio s oběma vrstvami textu. Před zobrazením hráči se obnoví původní úchop, nástroj i text. Při samotné interakci se použije titul a výňatek konkrétního nalezeného důkazu.

| Pořadí ABBA | Nové pipeline před otevřením karty | Nejpomalejší snímek před otevřením karty |
|---|---:|---:|
| Kontrola A1 | 18 | 20 074,4 ms |
| S přípravou B1 | 0 | 181,3 ms |
| S přípravou B2 | 0 | 165,0 ms |
| Kontrola A2 | 18 | 2 119,1 ms |

Tyto čtyři běhy proběhly s dalšími hráčskými procesy. Přiřazení kompilací k prvnímu uchopení se shoduje v obou pořadích. Absolutní prodlevy se souběžnou zátěží silně kolísaly. Otevření samotné karty ve druhé části interakce nadále přidalo pět pipeline i s opravou. Funkční kontrola v každém běhu porovnala titul a celý výňatek skutečného záznamu, nástroj a počet nově získaných důkazů. První ruka po spawnu držela baterku ve všech bězích. Její silueta měla 44 700–44 748 neprůhledných pixelů. [Měření dokumentu](data/first-folio.json) · [Kontrola první ruky](data/first-hand-check.json) · [Původní obraz ruky](images/original-first-hand.png) · [Po předkreslení](images/warmed-first-hand.png)

## Obrazová kontrola

Stejný PCK verze 0.14.4.7 jsme otevřeli dvakrát s původní šablonou a potřetí se změněným rendererem. Pět snímků zachycuje recepci před bleskem, při něm, po něm a skutečné zavřené a otevřené dveře sesterny. Ve dvou pohybových sekvencích jsme zaznamenali po 40 pozicích kamery nebo křídla. Vlevo ve videích je původní renderer, vpravo vybraná úprava. U všech sedmi porovnání byla podobnost SSIM mezi variantami vyšší než mezi oběma referenčními běhy. Obrazový šum, mlha a časově rozložené vzorkování způsobují přirozený rozdíl mezi opakováními. [Nativní snímky a videa](index.html) · [SSIM všech srovnání](data/quality-same-game.json)

Metodiku a přesné spouštěcí parametry dokumentují reprodukovatelné ovladače měření. [Postup měření](../../tools/latency/frame_stability/README.md) · [Návod pro vytvoření šablony](../../tools/engine/README.md)

## Kandidát 56c0b5b před opravou velikosti panelu

Při použití stejných finálních dat v původní šabloně 0.14.4.7 a při dvou jízdách v upravené šabloně byly výsledky následující. Zdroj hry má revizi `56c0b5b1647fb85c13ed15b44c5abc1ae44e6be0`.

| Nemocnice, 130 sekund | Původní renderer | Nový renderer A | Nový renderer B |
|---|---:|---:|---:|
| Průměr, všechny snímky | 100.96 | 106.50 | 104.75 |
| 1% low, všechny snímky | 55.21 | 59.49 | 57.89 |
| 0,1% low, všechny snímky | 21.27 | 22.38 | 21.15 |
| 1% low bez snímků testovacího plánovače | 65.44 | 69.72 | 68.68 |
| Medián GPU v terénu, ms | 8.89 | 8.45 | 8.75 |
| Snímky do 8,33 ms, % | 25.37 | 29.77 | 27.47 |

Volbu rendereru opíráme také o dvě opačná pořadí identického obsahu a pohledu. V obou se GPU čas snížil u recepce, v chodbě a v pokoji. Ve vydaném High zůstávají zapnuté původní stíny, materiály, odrazy, GI, mlha i ruce. První fyzický dokument se připravuje za načítací clonou. Cíl 120–144 FPS se stabilním 1% low testovaný notebook v dlouhých průchodech nesplnil.

[Všechny čtyři mapy, teploty, paměť a původní trasa k pultu](dlouhe-trasy-ebfe.md) · [Průběh časů snímků](cas-snimku-ebfe.html) · [Snímky a pohyb při blesku a otevření dveří](index.html) · [Srovnání celého finálního exportu](data/quality-release-ebfe.json) · [Jmenovité limity napájení a teplot](data/live/power-ebfe.json)

## Finální vydání s ověřenou kompozicí

Ověřili jsme zdroje 613c789 s datovým balíčkem 12e9bf89 a znovu změřili čtyři mapy v nativním 1080p High. V nemocnici se mezi běhy A a B obrátilo pořadí obou rendererů. Předchozí obsah jsme spustili také se stejnou vydávanou šablonou. Všechna měření zachovávají všechny snímky včetně testovací navigace.
U obsahu ebfe2cd1 mělo ve zvláštním opakování všech 12021 snímků se zapnutou rukou a všech 1764 snímků s otevřeným zařízením panel o nulovém rozměru. Jeho dřívější výsledky proto nejsou měřením kompletního vydaného obrazu s rukama.

| Obsah a šablona v nemocnici | Průměr FPS | 1% low | 0,1% low | Do 8,33 ms | Ruka viditelná / panel 0 | Terminál viditelný / panel 0 |
|---|---:|---:|---:|---:|---:|---:|
| Předchozí obsah ebfe2cd1, vydávaný renderer | 106.90 | 58.97 | 22.45 | 31.3 % | 12021 / 12021 | 1764 / 1764 |
| Původní renderer A | 101.77 | 56.20 | 22.06 | 26.9 % | 11475 / 0 | 1656 / 0 |
| Vydávaný renderer A | 105.40 | 57.96 | 21.50 | 29.0 % | 11842 / 0 | 1750 / 0 |
| Vydávaný renderer B | 106.64 | 57.37 | 19.50 | 32.2 % | 11995 / 0 | 1764 / 0 |
| Původní renderer B | 102.23 | 53.21 | 18.04 | 27.8 % | 11535 / 0 | 1668 / 0 |

Počty rámců v posledních dvou sloupcích rozlišují záměr zobrazit vrstvu od nulového rozměru panelu, který ji skládá do hlavního obrazu. Čítač terminálu sleduje společnou 3D vrstvu šasi a rukou. Vnitřní stránky a ovládací prvky deníku mají vlastní rozhraní. V pokoji 104 skutečná změna pixelů prokázala terénní nástroj u 0 z 2 739 vzorků před opravou a u 1 620 z 2 739 po ní. Plášť otevřeného deníku i laboratoře na témže místě na skrytí vrstvy reagoval už v předchozí verzi i s nulovým rozměrem panelu. Samostatný grafický test u skutečné stopy po startu bez změny rozlišení zaznamenal výsledný snímek před skrytím vrstvy, během něj i po jejím obnovení.

[Kompozice rukou a skutečný odběr](kompozice.html) · [Dlouhé trasy a původní cesta k pultu](dlouhe-trasy.md) · [Graf snímků](cas-snimku.html) · [Předcházející kandidát](dlouhe-trasy-ebfe.md) · [Galerie prostředí](index.html)

Velikost vrstev byla opravena v 9b56e92, finální 613c789 navíc zpřesňuje nápovědu ke skutečnému umístění vážního lístku. Čtyři mapy v tomto přehledu jsme měřili přímo na finálním exportu 12e9bf89. [Otisky a návaznost kandidátů](data/final-package-lineage.json)
