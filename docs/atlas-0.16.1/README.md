# Odložené spisy 0.16.1-dev · Blíž ke stopě

[Windows x64 · 97 MiB](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/912bda0f80f8a48c51c898576b0459e834370555/Odlozene-spisy-0.16.1-dev-Windows.zip) · [Měření na čtyřech mapách](vykon.md) · [Testy případů](data/cases.csv) · [Deník](../../wiki/vyvoj/stav-0-16-1.md)

## Návrat do boční kaple

Případ `N413-AFUXP-A`. Při návratu podél stěny hráče zastavilo křídlo otevřené do pravého úhlu. Teď se otevře ke stěně. Pohledy z obou stran pocházejí ze stejných výchozích stanovišť.

| 0.16-dev · 90° | 0.16.1-dev · 171° |
|---|---|
| ![Původní návrat](images/before-east-return.jpg) | ![Uvolněný průchod](images/after-east-return.jpg) |
| ![Opačná strana](images/before-west-return.jpg) | ![Pohled z druhé strany](images/after-west-return.jpg) |
| ![Původní načtení úhlu](images/before-west-restored.jpg) | ![Načtení starého úhlu](images/after-west-restored.jpg) |

Po nastavení výchozí pozice test používá E a chůzi s aktivními kolizemi. Kontrola obnovení předala dveřím úhly +90° a −90°. Průchody včetně návratu se zlepšily ze 2/4 na 4/4. [Před](data/before-chapel.txt) · [Po](data/after-chapel.txt)

## Kdy má smysl použít nástroj

Ve vzdálenosti 1,71 m od stopy na podlaze původní hra nabízela stěr, který paže nedokončila. Nově uvidíš **Move closer**. Po přiblížení se zobrazí číslo stopy a akce. Místo se v rámci stejného případu posunulo kvůli rezervě pro otevřené dveře. Snímky porovnávají stejnou vzdálenost od stopy.

| 0.16-dev | 0.16.1-dev |
|---|---|
| ![Předčasná výzva](images/before-unit16_sample-far.jpg) | ![Výzva k přiblížení](images/after-unit16_sample-far.jpg) |

| V dosahu | Během odběru | Otevřený záznam |
|---|---|---|
| ![Stěr](images/ready2.jpg) | ![Odběr](images/handling2.jpg) | ![Deník](images/page2.jpg) |
| ![Otisk](images/ready3.jpg) | ![Odběr](images/handling3.jpg) | ![Deník](images/page3.jpg) |
| ![Šňůra](images/ready5.jpg) | ![Odběr](images/handling5.jpg) | ![Deník](images/page5.jpg) |
| ![Vlákna](images/ready6.jpg) | ![Odběr](images/handling6.jpg) | ![Deník](images/page6.jpg) |

Výzva se před opravou rozcházela s plánem pohybu u 20 z 32 poloh. Po opravě odpovídalo všech 32 poloh. Samostatný test provedl čtyři odběry v [kapli](data/tools-0.txt) a čtyři v [kině](data/tools-1.txt). V kapli také po každém odběru zavřel a otevřel deník a zkontroloval výběr karty a opětovné použití filtrů.

## Nemocnice sv. Anny · pokoj 104

Výjezd ze služebny, chůze ke stopě, stěr, zpracování v laboratoři, uložení a návrat do kanceláře. Ve služebně se po návratu objevil rozehraný spis `N113-AAAD6-A`.

| Nález | Záznam |
|---|---|
| ![Pokoj 104](images/104-find.jpg) | ![Stěr ve spise](images/104-checked.jpg) |
| ![Zpracování stěru](images/104-lab.jpg) | ![Návrat k tabuli](images/104-back.jpg) |

Všechny obrázky jsou snímky z Windows exportů. Ovládání v testech zajišťovaly skripty. [Kontroly scén a návratů](data/checks.txt) · [Předchozí galerie](../atlas-0.16/README.md)
