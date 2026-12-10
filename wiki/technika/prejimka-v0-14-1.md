# Přejímka Windows · 0.14.1-dev

[**Stáhnout pro Windows x64**](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/5d3879151ffe210a662bb763b09d36601f1e60f8/Odlozene-spisy-0.14.1-dev-Windows.zip) · [Zdrojový kód](https://github.com/Rhazux/3D-Horror-Game/tree/22e21f775cddc2940248d0bd9420ad50d1c40632)

SHA-256 `e8307b6c3d87edbd118cc9e6963081a7b7be565557e414e5065caa7b53e42e03`

Distribuce má 95 665 159 bajtů. Po rozbalení se kontrolovaly soubory EXE a PCK. Stejný ZIP z větve `distribution/windows-0.14.1-dev` na revizi `5d38791` byl následně stažen celý přes HTTPS. Velikost i SHA-256 souhlasí s originálem. [Doklad](../../docs/atlas-0.14.1/data/download.txt) · [Postup opakování](../../docs/atlas-0.14.1/REPRODUKCE.md) · [Licence](../../docs/distribution/THIRD_PARTY.txt)

## Co bylo skutečně spuštěno

1. Zdroje hry `22e21f7` a odpovídající rozbalený ZIP. Testovací autoload a oddělená data zůstaly mimo distribuci. Hráčský profil nebyl podkladem testu. [Výsledky se skóre a cestami](../../docs/atlas-0.14.1/PRUCHODY.md) obsahují případ kina N223-AD5JS-A s výsledkem 2/2. Testovací ovladač přímo založí vybraný případ. Průchod služebnou je samostatná kontrola. Průchody využívají Windows EXE bez vykreslování, kontroly obrazu, rozhraní, zvuku a výkonu grafický výstup.
2. Dveře včetně obnovy otevřených i zavřených křídel. [Nemocnice](../../docs/atlas-0.14.1/data/kontroly/swing-N113-AAA8T-A.txt), [kino](../../docs/atlas-0.14.1/data/kontroly/swing-N213-AD4CK-A.txt), [třídírna](../../docs/atlas-0.14.1/data/kontroly/swing-N313-AD885-A.txt) a [kaple](../../docs/atlas-0.14.1/data/kontroly/swing-N413-AED43-A.txt). Zamčené nemocniční schodiště je vynecháno z průchozí trasy. V geometrické sadě zůstává.
3. [Geometrie](../../docs/atlas-0.14.1/data/audit.txt) běžela nad zdroji Godotu. Kontrola 57 pohyblivých křídel včetně skříňky a 61 okenních otvorů skončila PROBLEMS 0. Vzorkování u hran po centimetru, průchody stěnou po 4 cm a otáčení po 5° mají konečné rozlišení. Pro kontrolu okem slouží [diagnostické snímky](../../docs/atlas-0.14.1/kontrola/) a [průřezy](../../docs/atlas-0.14.1/prurezy/). Výsledek platí pro měřené dispozice a neprokazuje bezchybnost všech možných pozic kamery ani všech seedů.
4. [Interakce, paměť, snímky a načítání](../../docs/atlas-0.14.1/VYKON.md) na RTX 4060 Laptop. Na 12 návštěvách služebny se samostatně kontroloval přechod scén a ukládání. Nešlo o dalších dvanáct úplných obvinění.
5. [Vizuální kontrola](../../docs/atlas-0.14.1/README.md) obsahuje 61 místností, služebnu, 185 shodných dvojic kamer a záznamy se zvukem. U dvou poloh byla zaznamenána překážka v popředí. Videa obsahují řízené události a změny stanoviště. Kvalita atmosféry vyžaduje i poslech člověkem.

## Vývojové kontroly před poslední opravou venkovního pozadí

Ve [výpisech](../../docs/atlas-0.14.1/data/kontroly/) jsou i kontroly rozpracované 0.14.1 před exportem poslední varianty. Registr prošel 160 případy, starý formát 262/262 kódy, samostatná regrese 12/12, archiv po restartu dvěma pokusy. Kontrolovalo se pokračování rozehraného případu, anglický text, rozložení předmětů i kliknutí v J. Tyto jednotlivé logy nemají samostatný Git SHA, a proto je nepočítáme do přejímky finálního ZIPu.

## Co má přednost při další opravě

Nejprve spustit opakované návraty s podrobným výpisem vlastníků prostředků, zvlášť při ukončení z menu a ze hry. Pak přehrát chůzi bez výpočtu cesty během měření. Oddělit přípravu materiálů, skládání vybavení a nahrávání na GPU před další optimalizací. Zopakovat stejnou sadu na dostupném desktopu a při delším hraní. [Aktuální stav](../vyvoj/stav-0-14-1.md)
