# Projekt Odložené spisy v Graphify

## Kam se podívat pro 0.17

Začni u [[../vyvoj/stav-0-17|spisů V4]]. V grafu vyhledej `nc_gen_v4.gd` pro losování a historii, `case_game.gd` pro průchod, `workshop.gd` pro vybavení a `docs/atlas-0.17/README.md` pro měření a vizuální kontrolu. Graf se obnovuje po přípravě souborů v indexu Git. Neobsahuje osobní hráčské profily.

Místní graf propojuje adresáře a soubory hry s jejich revizemi v Gitu, GDScriptem, scénami, modely, zvukem, dokumentací a výsledky kontrol. Názvy tříd, deklarace funkcí a signálů, doslovné cesty `res://` a cíle odkazů pocházejí ze zdrojů. Dynamicky sestavované cesty mohou vyžadovat dohledání v kódu. Obrázky, zvuk a objemné herní assety mají uzel s cestou a identifikátorem konkrétního obsahu. Originál otevři na uvedené cestě.

## Rozhodnutí pro další vývoj

Odložené spisy a Shelved Files jsou český a anglický název jedné hry. Vývoj pokračuje v `Rhazux/3D-Horror-Game`. První výjezd i pokračování nemocničního spisu patří do původní nemocnice sv. Anny s kostkovanou recepcí, chodbou A a pokojem 104. Orientační tabulky jsou malé, vedle dveří, s bílým podkladem, černým textem a černým rámem. Nápisy nad dveřmi se mají vynechat.

Kaple, třídírna a kino mají mít s nemocnicí srovnatelné měřítko, propracování a osvětlení, vlastní půdorysy a rozpoznatelné vybavení. Při změnách map se obnovují fotografie pro výběr a loading ze srovnatelného úhlu. Herní důkazy se mají dát najít v prostoru, přečíst s běžnou výbavou a obhájit v závěrečném protokolu. Ve zkoušce podle hráčských podkladů rozhoduje obsah dokumentů a výsledky porovnání v deníku. Ověření končí otevřením vlastního odevzdaného případu v archivu.

Služebna propojuje fyzickou korkovou nástěnku čtyř adres, výjezdový rozkaz, kufr, knihu a archiv. Při optimalizaci se zachovává vzhled objektů. Cenu sestavování vybavení a plynulost chůze vykazujeme zvlášť. Historické spisy a poznámky mají zůstat čitelné. Nová rozhodnutí a opravy patří do vývojového deníku spolu s verzí sestavení, měřením nebo snímkem, který jejich stav dokládá.

## Práce s grafem

V kořeni projektu lze vyhledat vazby mezi služebnou, plánovací tabulí a výjezdem.

```powershell
graphify explain "src/scripts/cases/records_office.gd" --graph graphify-out/graph.json
graphify section "Rozhodnutí pro další vývoj" --graph graphify-out/graph.json
graphify path "src/project.godot" "src/scripts/cases/field_dispatch_board.gd" --graph graphify-out/graph.json
```

Po změně připrav zdrojové soubory, galerii a zápisy do Git indexu. Příkaz `python tools/graphify/refresh.py` z nich vytvoří nový graf pomocí místního Graphify. Podporované formáty zpracuje vlastní extraktor Graphify, další vrstva doplní vazby Godotu a soupis všech verzovaných souborů včetně médií. Vygenerovaný graf přidej do stejného commitu. Pro instalaci na dalším počítači slouží `uv tool install --python 3.12 graphifyy==0.9.129`.

[Datový soubor grafu](../../graphify-out/graph.json) · [Vývojový deník](../vyvoj/denik-vyvoje.md) · [Galerie 0.14.1](../../docs/atlas-0.14.1/README.md)
