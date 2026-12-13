---
title: Noční služba · 0.16-dev
date: 2026-12-13
tags: [vyvoj, hratelnost, sluzebna, vykon]
---
# Noční služba

[Stáhnout Windows ZIP](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/c9f61d63ce9b9c0124eec2e8f2b1326819cf703e/Odlozene-spisy-0.16-dev-Windows.zip) · [Galerie](../../docs/atlas-0.16/README.md) · [Video](../../docs/atlas-0.16/vyjezd.mp4) · [Výkonnostní protokol](../../docs/atlas-0.16/vykon.md) · [[navod-pro-hrace|Návod pro hráče]]

Odložené spisy a Shelved Files jsou tatáž hra. První adresa zůstává původní nemocnice sv. Anny. Výchozí zdrojová revize `1e49bb5324d9100cbebb16fa2a1215fdac131845`. Ověřený distribuční commit `c9f61d63ce9b9c0124eec2e8f2b1326819cf703e`, PCK `14f79e503eea6811bebe8c5e4552cd1c2f0240e639007afd5bf7894f9db8bda7`, ZIP `fc17005686442b6636b8f4fa22668ac0a9cf4c4536f17a360e1b467ab0707b99`. Balíček má 101,715,558 bajtů a 17 souborů. Po stažení prošel SHA-256, CRC, kontrolou jednotlivých souborů i spuštěním. Původní verze 0.15.4 zůstává k dispozici. Ve Windows má zástupce parametry `--screen 0 --windowed --borderless --position 0,0`. Na notebooku byla dvakrát ověřena hranice [0,0,1920,1080]. Vynucené `--fullscreen` dávalo 1082 řádků.

## Služebna

![Služebna](../../docs/atlas-0.16/images/office-12-west.jpg)

Na prázdné stěně za stolem jsou nyní knihovny, zásuvky s kartotékou, plán okrsku a snímky čtyř lokalit. Stůl, telefon, větrák, lampy a kartotéka tvoří jedno pracoviště. Čekárna dostala čalouněnou lavici, obrazy, obklady a stojací lampu. Okno se žaluziemi přivádí studené světlo. Směr výjezdu se stále volí na původních fyzických tabulích.

**B** otevírá zeď s historií případů. Korková nástěnka vybírá část podkladů z archivu, nejvýš tři terénní snímky a dvě vyslechnuté osoby. Červená vlákna organizují výběr. Hráčovy závěry zůstávají v protokolu. Bez uzavřeného spisu slouží ukázková složka. Na vedlejší bílé tabuli můžeš kreslit, psát, přidávat šipky, kroužky a údaje ze spisu. Vzniká samostatný soubor pro každý pokus.

Konstrukce a povrchy jsou v [Blenderu](../../assets-raw/blender/unit16/README.md) a v 27 herních modelech. Pět sdílených textur, atlas čísel a obnova povrchu při editaci snižují duplicitu. U pěti povrchů byla při exportu použita ztrátová komprese JPEG. Stíny, rozlišení a High zůstaly při porovnání zapnuté podle stejného profilu.

## Terén

[[generator-a-resic|Generátor a řešič]] popisuje oddělení nálezů od řešení. Páska u dveří ukazuje místo nálezu. Číslo stojánku se propisuje do Evidence. Čtyři druhy kontrolního materiálu dovolují procvičit odběr i v případu postaveném na výpovědích. Kontroly nemají důkazní váhu pro totožnost pachatele. Vlastní snímky se ukládají do profilu. Časová osa umí porovnat dva známé údaje. V úvodním režimu pomáhá plán budovy.

## Samostatné pokusy podle stop

Čtyři samostatní agenti měli vykreslenou hru, běžné vstupy, viditelné popisky a plán. Spouštěli připravený kód případu. Nepoužívali řešič, skryté souřadnice ani vnitřní pravdu případu. První tři běhy proběhly na průběžné verzi, kaple na prvním kandidátovi ZIPu. Všechny před poslední úpravou nápovědy. Pochopení služebny novým člověkem tím není ověřeno. Samostatný vstupní scénář ověřil výjezd od nástěnky.

| Adresa | Kód | Doloženo | Co ovlivnilo výsledek |
|---|---|---|---|
| Nemocnice | N113-AFUXB-A | 1/3 | Správná osoba bez podkladů. Přehlédnuté nahrávky a obrácený posun kamer. Podložený předmět. |
| Kino | N213-AFUXF-A | 2/2 | 16 z 24 nálezů, 7 příloh. Otisk přebil pozdější záznam o převzetí klíče a stav zámku. |
| Třídírna | N313-AFUXK-A | 2/2 | 8 z 23 nálezů, 5 příloh. Vrácení klíče před jeho dalším vydáním vyvrátilo popření převzetí. |
| Kaple | N413-AFUXP-A | 1/2 | 11 z 22 nálezů, 7 příloh. Předmět doložený, druhé jméno stále možné. Chyběl roh stránky a záznam z prvního šetření. |

V kapli se při průchodu u dveří lodi muselo couvat. U krve a provázku výzva k odběru předběhla skutečný dosah. Zbývá sladit pojmenování zámku s fyzickou polohou, ověřit pozadí verdiktu a časovou konzistenci výpovědí v nemocnici.

Po testech se odlišil veřejný sál kina od služebního prostoru a přeložila výzva u pojistek. Deník i verdikt počítají kontrolní materiál stejně. Druhá nápověda u dvou nahrávek ukazuje chybějící kazetu podle skutečné polohy. Kontrolní běh v nemocnici potvrdil jihovýchodní stůl v sesterně a celkem 20 stop. Třetí stupeň vysvětluje směr posunu hodin. Rekonstrukce už nedatuje otisk podle odhadu a používá správný tvar zájmena.

## Ověření a otevřená místa

- [Technické průchody](../../docs/atlas-0.16/data/technical.json) pokrývají 16 kombinací a N223-AD5JS-A. Všech 17 uzavřel řešič s plným výsledkem a uložením do archivu. Přístup k interním datům mají pouze technické kontroly.
- [Audit](../../docs/atlas-0.16/data/scene-audit.txt) zkontroloval 1 024 zadání a 32 sestavených scén bez chyby počtu, vazby na předmět nebo testovaného rozestupu. Zjednodušený podpis měl 1 023 různých hodnot. Nezaručuje vizuální jedinečnost ani přístup ke každému předmětu ze všech úhlů.
- [Kompatibilita](../../docs/atlas-0.16/data/compatibility.txt) zahrnuje 262 kódů V1, registr 160 případů V3, 141 starších případů v angličtině, 12 vzácných zadání, kariéru a obnovu archivu v oddělených datech.
- [Windows](../../docs/atlas-0.16/data/windows.txt) zachycuje snímek fotoaparátem, čtyři samostatné odběry, vždy jeden zápis, návraty ze čtyř map s opakovaným otevřením stránek a dva aktivní proudy v každém vzorku služebny. Počet zdrojů po zahřátí rostl z 586 na 601. Krátká série nevylučuje dlouhodobý únik. Test kreslení načetl všech pět prvků po restartu v 720p. Kontrola ovládání tabulí proběhla i v 1080p.
- [Video](../../docs/atlas-0.16/vyjezd.mp4) je souvislý průchod do pokoje 104 včetně práce v laboratoři a uložení. Výsledek jiného, dokončeného případu je v archivu v galerii. Detailní záběry vznikly samostatně řízenou kamerou.
- Souběžné instance dvou předběžných běhů hlásily při vysokém obsazení VRAM chyby Vulkan uniform_set. V samostatných technických průchodech se neopakovaly. Zůstává prověřit dlouhý zátěžový test, úplný audit kolizí, lidskou srozumitelnost výpovědí a zvuku, plynulost při každé interakci a výkon na 1440p. Nový pokus se všemi čtyřmi agenty po úpravě nápovědy neproběhl. Na Steam se nic nenahrávalo.
