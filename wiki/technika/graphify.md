# Projekt Odložené spisy v Graphify

## 0.19-dev Field 09 · 18. 12. 2026

Začni u night_senses.gd a jeho funkcí prepare, resolve a detail. Dále sleduj night_history.gd, case_file.gd, case_journal.gd a case_result.gd. Ověř nové i původní spisy přes field_senses.gd. [Protokol](../vyvoj/overeni-field09.md)

## 0.19-dev Field 08 · 17. 12. 2026

K místu nálezu vedou recovery_scene.gd, scene_manifest.gd, case_evidence.gd, case_file.gd a case_journal.gd. Zdroj modelů najdeš v assets-raw/blender/traces19.py. Snímky pro deník vytváří examination19.py. [Protokol](../vyvoj/overeni-field08.md)

## 0.19-dev Field 07 · 17. 12. 2026

Začni v [night_history.gd](../../src/scripts/cases/night_history.gd). Navazují nc_gen_v9.gd, case_file.gd, case_result.gd, case_journal.gd, field_ledger.gd a field_public.gd. Oddělený proces paper_reader.py pracuje s údaji dostupnými hráči. [Zkoušky](../vyvoj/overeni-field07.md). Graf sestav po přidání zdrojů a dokumentace do indexu.

## 0.19-dev Field 06 · 17. 12. 2026

V grafu hledej night_travel.gd, access_hud.gd, field_clocks.gd a overeni-field06.md. Vstupy zahrnují zdrojový strom, [atlas](../../docs/atlas-0.19/field06/README.md) a tento vault. Profil, soukromý ZIP a výpis pádu zůstávají mimo graf. Po změně připravených vstupů spusť z kořene `python tools/graphify/refresh.py`.

## 0.19-dev Field 05 · 17. 12. 2026

Začni uzlem `src/scripts/cases/nc_gen_v9.gd` a otevři `night_catalogue.gd`, `ap2_field05.gd` a `case_level.gd`. Cesta od výjezdu k uloženému případu vede přes `case_game.gd` a `case_file.gd`. Pro kontrolu přidej `field_nights.gd`, `field_exit_guard.gd`, [[overeni-field05]] a [galerii](../../docs/atlas-0.19/field05/README.md).

Po připravení zamýšlených souborů do indexu spusť z kořene `python tools/graphify/refresh.py`. V [grafu](../../graphify-out/graph.json) srovnej git_blob s výstupem `git rev-parse :src/scripts/cases/nc_gen_v9.gd`, ověř odkazy a přidej graf do stejného předání. V grafu nejsou pracovní mixy, osobní účty, uložené odpovědi ani kontrolní formuláře hráčů.

<!-- history -->

## Historie · před Field 05

## 0.19-dev Field 04 · 16. 12. 2026

[Graf](../../graphify-out/graph.json) vychází z indexu repozitáře. Výchozí dotazy jsou `service_badge.gd`, `career.gd`, `case_journal.gd`, `ap2_tape.gd`, `dread_atmosphere.gd`, `nc_gen_v8.gd`, `field_series.gd` a `overeni-field04.md`. Přesný postup obnovy je v [pokynech repozitáře](../../AGENTS.md). Po zařazení záměrných změn spusť z kořene `python tools/graphify/refresh.py`. Zkontroluj přítomnost uzlů i odkazů, poté zařaď graf do téhož předání. Vynech soukromé hlasy, zkušební profily a záznamy odpovědí.

<!-- history -->

## Historie · před Field 04

## 0.19-dev Field 03

Použij lokální graf v kořeni. Ověř zejména `src/scripts/cases/nc_gen_v7.gd`, `career.gd`, `field_service.gd`, `field_sheets.gd`, `case_letters.gd` a [[vyvoj/overeni-field03|protokol]]. Pro dotaz spusť `graphify explain "src/scripts/cases/case_letters.gd" --graph graphify-out/graph.json`. Graf pracuje s připravenými soubory v indexu. V náhledu ověř řádky funkcí proti zdroji. Podrobnosti o soukromém profilu a správná obvinění do grafu nepatří.

<!-- history -->

## Historie · před Field 03

## 16. 12. 2026 · 0.19-dev Field 02

Graf `graphify-out/graph.json` vzniká ze souborů v indexu Gitu. Pro nové funkce začni dotazem `graphify explain "src/scripts/cases/field_shop.gd" --graph graphify-out/graph.json`. Stejně najdeš `nc_gen_v6.gd`, `career.gd`, `case_journal.gd`, `src/scripts/events/dread_atmosphere.gd` a `tools/latency/field_019/verify.py`. Výklad vždy zkontroluj v odkazovaném souboru.

Po úpravách připrav jen sdílené soubory do indexu, spusť `python tools/graphify/refresh.py` a zahrň `graphify-out/graph.json` do stejného předání. Bez pluginu můžeš v JSON vyhledat `source_file` nebo použít `git grep`. [[vyvoj/stav-0-19|Stav ověření]]

<!-- current-field-02 -->
<!-- history -->

## Historie do 15. 12. 2026

## 0.18-dev Ledger 05 · High R5 · 15. 12. 2026

V grafu začni u `wiki/vyvoj/stav-0-18-r5.md`. Změny rendereru obsahuje `tools/engine/field-frame-stability.patch`. V `tools/latency/field_01809` najdeš výpočty FPS, kontrolu okluze i jednotlivá otevření. Začni u `_open` a `_save_in_background` v `src/scripts/cases/case_game.gd` a u `prime_journal` v `case_journal.gd`.

[[vyvoj/stav-0-18-r5|High R5 · deník a otočka v chodbě]]

## 0.18-dev Ledger 05 · High R4 · 15. 12. 2026

V grafu začni u `wiki/vyvoj/stav-0-18-r4.md`. Změny rendereru obsahuje `tools/engine/wall-shadow-culling.patch`. V `tools/latency/field_01808` najdeš výpočty FPS, kontrolu okluze i diagnostiku stínů a rozhraní. Zobrazení nápovědy patří do `src/scripts/ui/hud.gd`.

[[vyvoj/stav-0-18-r4|High R4 · stíny a otočky]]

## 0.18-dev Ledger 05 · High R3 · 15. 12. 2026

V grafu začni u `wiki/vyvoj/stav-0-18-r3.md`. Výpočty v rendereru popisuje `tools/engine/sdfgi-frame-balance.patch`. V `tools/latency/field_01807` jsou výpočty FPS, kontrola mřížky i diagnostika fází.

[[vyvoj/stav-0-18-r3|High R3 · chodba A a kaple]]

## 0.18-dev Ledger 05 · High R2.1 · 15. 12. 2026

[[../vyvoj/stav-0-18-r2|Stav High R2.1]] · [Měření a limity](../../docs/atlas-0.18/high-r2/README.md) · [Sestavení rendereru](../../tools/engine/README.md)

V kořeni použij `graphify explain wiki/vyvoj/stav-0-18-r2.md --graph graphify-out/graph.json`. Poznámka vede ke třem úpravám vykreslování a k [přepočtu jízd](../../tools/latency/field_01806/report.py). Zdroj světel v mapě zůstává v [ceiling_light.gd](../../src/scripts/level/ceiling_light.gd). Při příští úpravě připrav změny do indexu a spusť `python tools/graphify/refresh.py`.

## 0.18-dev Ledger 05 · 14. 12. 2026

[[../vyvoj/stav-0-18-5|Stav Ledger 05]] · [[testy|Kontroly]]

Z kořene repozitáře použij `graphify explain src/scripts/cases/case_game.gd --graph graphify-out/graph.json`. Ve zdroji pokračuj od `store_photo` přes `_finish_photo` a `_record_photo`. Při ověřování zápisu navazují `_save_in_background`, `_join_save` a `case_file.gd`. Pro odchod z menu zkontroluj i `src/scripts/ui/pause_menu.gd`. Po přípravě zdrojů a dokumentace v indexu se graf obnovuje přes `python tools/graphify/refresh.py`. Výkonnostní výsledky jsou v [samostatném protokolu](../../docs/atlas-0.18/ledger05/README.md).

<!-- history -->

## Historie · Ledger 04 · 14. 12. 2026

Před úpravou vedla cesta grafem od `src/project.godot` přes `records_office.tscn` a `records_office.gd` k fyzické tabuli. V [kontrolních vazbách](../../docs/atlas-0.18/data/graph-links.json) jsou výchozí řádky, vztahy a navazující kontroly. Jde o výpis před změnou, čísla řádků se mohla posunout.

Pro pokračování spusť v kořeni nejprve `graphify explain "src/scripts/cases/nc_gen_v5.gd" --graph graphify-out/graph.json` a `graphify path "src/project.godot" "src/scripts/cases/field_dispatch_board.gd" --graph graphify-out/graph.json`. Vlastníka uložených vazeb hledej v case_file.gd. Doplňující důkazy řeší property_argument.gd. Porovnej výsledek s aktuálními řádky a [regresní maticí](../../docs/atlas-0.18/data/cases04.csv). Po změně všech vstupů připrav konkrétní soubory v indexu, spusť `python tools/graphify/refresh.py` a přidej aktualizovaný JSON do stejného předání.

### Starší záznamy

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
