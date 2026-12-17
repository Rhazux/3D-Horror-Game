---
title: Ověření Windows · 0.19-dev Field 06
date: 2026-12-17
tags: [vyvoj, windows, testy]
---

# Noční služba · Field 06 r3

[Obrazová galerie](../../docs/atlas-0.19/field06/README.md) · [Manifest](../../CURRENT.json) · [Stav vydání](../../STEAM_READINESS.md)

**17. 12. 2026 · pracovní Windows x64** · `019-F06-41642f0e-fec7d602` · Godot 4.7.2, Forward+ Vulkan High H. V soukromé verzi jsou zkušební syntetické hlasy. Veřejný Windows balíček zůstává Ledger 05. Úspěch zde znamená výsledek uvedeného testu. Žádné nové hodnocení od nezávislého hráče.

## Co se stalo v nemocnici

Ve Field 05 r2 se záznam přerušil po dveřích vyšetřovny. Původní běh neměl výpis paměti. Při oddělené reprodukci stejné chyby dvakrát skončil proces kódem 0xC0000005. Ladicí záznam ukázal neplatný uzel po sebrání klíče. Starý záznamový skript si po čekání na vstup vyžádal identifikátor objektu, který už hra odstranila. Nelze zpětně určit každý detail prvního pádu.

[Ovladač záznamu](../../tools/latency/field_019/walk.gd) si nyní uloží textový identifikátor před akcí. Po návratu kontroluje scénu, přijetí klíče a platnost uzlu. Odstranění klíče v samotné hře zůstalo zachováno. Na 05 r2 proběhla po opravě tři kontrolní opakování. V r3 prošlo dalších 1 536 odebrání uzlu v zátěžové kontrole. Tři grafické návštěvy nemocnice skončily kódem 0, každá ověřila oba klíče. Celkem 36 snímků, v atlasu je výběr bez závěru. V původní problémové trase N119-ACY2B-A vzniklo 11 snímků.

## Hraní a data

| Zkouška | Výsledek | Co ověření pokrývá |
|---|---|---|
| Automat v rozbaleném Windows exportu bez kreslení | 48/48, 175/175 polí | Tři případy na každou kombinaci. Vstup ze služebny, chůze, důkazy, protokol, odevzdání a nové načtení archivu. Automat zná data případu. |
| Kino na RTX 4060 Laptop | 2× 3/3 s obrazem i bez něj | N217-AAPYM-A a N217-AAPZM-A. Při snímání 382,60 a 372,95 m. Bez snímání 379,88 a 375,98 m. Každý běh zvlášť. |
| Průchod ze sektoru R | 4/4 | N349-ACZC9-C. Jemnější hledání volného úseku stěny přesunulo výdejní místo mimo střed průchodu. Trasa 436,58 m. |
| Dva profily a návrat | shoda | N119-ACY2B-A. Shodné odpovědi, podklady, citace, známé údaje a závěr. V jiném běhu po obnovení zůstala připnutá poznámka na rubu, čtyři nálezy a poté osm vazeb v časové ose. |
| Tichá varianta a noční režim | 3/3 a 3/3 | Automat, 25 376 snímků s vypnutou hlavní zvukovou sběrnicí. První pokus bez potvrzeného ztlumení vynechán. Samostatný běh v nočním režimu. |
| Odměny | 45, 5, 0 a 0 mincí | Plný výsledek 3/3, chybné obvinění 2/3, nedoložené a prázdné podání. Zisk 165, 40, 0 a 0 XP na čistých profilech. |
| Bezpečné ukončení | prošlo | Chyba zápisu ponechala spis otevřený. Po opravě zápisu a restartu byly spis i archiv dostupné. |
| Přístupové předměty | 90 kontrol | Zdrojový test ve třech velikostech textu. Ve Windows dvě trasy se sebranou kartou, klíčem, páskou a otevřenou výbavou. |
| Staré kódy | 128 shod | Pro řady N1–N8 zůstal shodný srovnávací soubor. Nejde o 128 dohraných případů. |

## Kontrola cest a opakování

Na 10 000 přijatých případech bylo 625 na kombinaci. Konstrukce a základní validace odmítly 1 816 pokusů, dalších 17 vyřadila časová kontrola. Samostatný přepočet mimo hru prošel 126 200 osobních rozvrhů a 375 654 přesunů. V předaných intervalech nenašel mezeru ani překryv. V souboru bylo 10 000 různých kódů a 10 000 různých otisků. Tato kontrola používá data generátoru. Sama nedokazuje, že hráč z viditelných důkazů jednoznačně vyloučí každou jinou odpověď.

Odhad vychází z propojení místností, rychlosti 1,4 m/s a přirážky za dveře. Práce mimo budovu používá vstup s časovou rezervou. Historická povolení jednotlivých pracovníků, nábytek a přesná poloha osob u předání dosud nejsou plně doložené. Doplněná kontrola filtruje nové výjezdy. Ručně zadané staré kódy si uchovají význam.

Samostatná série 1 600 voleb běžnou cestou pokryla 12 situací a 24 variant. Po odebrání jmen, pořadí nabídky a absolutní hodiny porovnáváme scénu, strukturu, stopu, stav, místo a délku. Uvnitř šestnácti skupin vychází v součtu 1 494 různých podpisů, 106 opakování nad první výskyt a 120 shodných dvojic. Stejná struktura včetně místa a stavu se během posledních pěti losování neopakovala.

| Adresa | Obtížnost | Průchody | Doložená pole | Různé podpisy ze 100 | Shodné dvojice |
|---|---|---:|---:|---:|---:|
| Sv. Anna | Beginner | 3 | 9 | 91 | 10 |
| Sv. Anna | Investigator | 3 | 9 | 93 | 8 |
| Sv. Anna | Specialist | 3 | 13 | 94 | 7 |
| Sv. Anna | Expert | 3 | 12 | 92 | 12 |
| Greywick | Beginner | 3 | 9 | 91 | 12 |
| Greywick | Investigator | 3 | 9 | 88 | 13 |
| Greywick | Specialist | 3 | 13 | 95 | 5 |
| Greywick | Expert | 3 | 13 | 95 | 5 |
| North Quay | Beginner | 3 | 9 | 94 | 6 |
| North Quay | Investigator | 3 | 9 | 95 | 6 |
| North Quay | Specialist | 3 | 13 | 93 | 7 |
| North Quay | Expert | 3 | 13 | 94 | 6 |
| Blackthorn | Beginner | 3 | 9 | 96 | 4 |
| Blackthorn | Investigator | 3 | 9 | 94 | 7 |
| Blackthorn | Specialist | 3 | 12 | 93 | 8 |
| Blackthorn | Expert | 3 | 14 | 96 | 4 |

## Doplňující běhy na stejném exportu

Na NVIDIA GeForce RTX 4060 Laptop s ovladačem 621.47 prošlo také vykreslování bez záznamu videa. Oba průchody kinem od výjezdu do archivu skončily 3/3. V pořadí A a B měřily 381,96 a 374,17 m. Průchod ze sektoru R v třídírně měl 435,90 m a skončil 4/4. Jednotlivé odpovědi v archivu se shodují s odpovídajícími běhy bez vykreslování. Stále jde o řízené testy. [Původní porovnání kina ve Field 04](../../docs/atlas-0.19/field04/README.md) používá dva odlišné snímky a oba kódy jsou dohledatelné v protokolu.

V samostatné místní kopii zdroje s ověřovacím doplňkem spustil vstup F5 v editoru Godot 4.7.2 hlavní scénu records_office.tscn bez kreslení. Test přečetl označení Field 06 a našel model lůžka. Ověření obrazu proběhlo v samostatném exportu. Po rozbalení do nové složky se všech 27 otisků shodovalo a spuštění z kontrolní kopie nastavení zástupce prošlo na odděleném profilu.

Při virtuálním rozměru 1280 × 720, 1920 × 1080, 1440 × 1080 a 2560 × 1080 prošlo pokaždé 90 kontrol. První pomocná zkouška v exportu při okamžitém ukončení hlásila čtyři neukončené prostředky. Všechny rozměry jsme zopakovali běžnou ukončovací cestou hry bez tohoto hlášení.

Soukromý poslechový list pokrývá 25 podkladů, každý ve dvou zvukových variantách. Zkontrolovány délky, otisky, dekódování a časové rozsahy 394 úseků včetně 276 promluv napříč oběma mixy. Nahrávka nemocnice dosáhla 27 600 ms, následný výběr v časové ose otevřel zvuk a zavření vrátilo časovou osu. Potvrzení srozumitelnosti člověkem stále chybí.

## Opakování kontroly

Z kořene repozitáře spusť na vyhrazeném profilu Godot 4.7.2 s argumenty `--headless --path src res://tests/access_hud.tscn -- --data-dir=C:/QA/Field06/Hud`. Použij vlastní prázdné složky APPDATA, LOCALAPPDATA a samostatná data pro každou zkoušku. Stejným způsobem spusť `field_travel.tscn`, `field_nights.tscn`, `field_edition.tscn`, `nc_career_test.tscn` a `field_exit_guard.tscn`. Zdrojové testy prošly, včetně 4 675 kontrol cest a 10 152 kontrol 96 nocí. Kontrolní scény se s hrou nedistribuují. Případy s řešením, lokální testovací ovladače, zvuk, výpis pádu a úplná videa jsou neveřejné.

Zdroj `41642f0e9554e6e9a6f7118fcb567c028d2365ec` · strom src `74dab451ff88b07c3ae721cf5082b934533c54d0`
ZIP `58c36524476b8d868e2a7f3f847ab7d849fd7e4f1d41ac69274a75a28d3d77df`
PCK `fec7d60214c917ea21d616f61e48babb4e13369a86176a9b367dc426d7604eb0`

Připraveno pro další místní vývoj. Chybí delší testy stability, ověření na dalších počítačích, samostatné hraní a poslech, konečné hlasy, potvrzení práv a přejímka ve službě Steam. Videa jsou diagnostická. V průběhu načítání se záběr může zastavit až na 6,56 s. Optimalizace FPS zůstala odložená.
