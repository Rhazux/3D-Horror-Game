---
title: Field 09 · Co mohl svědek poznat
date: 2026-12-18
tags: [vyvoj, zkousky, v0-19]
---

# Co bylo ze stanoviště vidět a slyšet?

[Galerie sedmi návštěv](../../docs/atlas-0.19/field09/README.md) · [Návod](../hra/navod-pro-hrace.md) · [Manifest](../../CURRENT.json) · [Předchozí kontrola](overeni-field08.md)

Spusť soukromé sestavení `019-F09-1caff925-b1237da5` pro Windows x64, Godot 4.7.2, Forward+ High H. Ověřený zdroj `1caff925a9e203387a2d4ce44681aa58e6d1936d`. Veřejné stažení zůstává u 0.18-dev Ledger 05. Předběžné zvukové nahrávky jsou určeny jen pro interní zkoušky.

## Dvě strany příběhu

Zápis už obsahoval jméno pracovníka, když ho svědek podepisoval. Poznal by vůbec člověka za přepážkou? V novém spisu s koncovkou **-P1** otoč služební záznam a najdi na místě kus látky. Páskou v šestém slotu odeber stopu. V **J → Evidence** obrať list s měřítkem. Ověř shodu času, vzdálenost, výhled a ruch v místnosti. **Inspect the station test** otevře výsledky zkoušky zařízení. Zvlášť poznamenej, co šlo vidět a co slyšet. Porovnej svůj odhad po odevzdání ve **Show full reconstruction** a v rekonstrukci konkrétní směny.

Při stejném výhledu může sklo nebo motor zakrýt význam slov. Člověk, který je k otvoru otočený zády, přitom může zaslechnout celé sdělení. Hra rozlišuje čtrnáct sestav prostředí, čtyři činnosti při obchůzce a dvanáct typů materiálu. Nově vznikly zip, poutko na klíče, popruh s přezkou, tkanice, lem s průchodkami a připnutá stuha. [Blender 5.3](../../assets-raw/blender/fittings19.py) vytváří 3D nález i podklad ke snímku s měřítkem. Více druhů stop se vrací v různých budovách.

Tento úsudek je dobrovolný. Ukládá se s případem, nemění výplatu a sám neurčuje pachatele. Kódy N9 bez přípony zachovávají původní směnu. Hráč si může vyžádat srovnání prvních řádků dvou přečtených dokladů. Opravena byla větev **Prepared reference**, která dříve nepoznala nový formát dokladů N9. Před potvrzením se mince jen rezervují.

## Jak se odhaduje výpověď

[Simulace](../../src/scripts/cases/night_senses.gd) používá časové osy z [historie směny](../../src/scripts/cases/night_history.gd). Při rozhodné události vezme polohu pozorovatele v místnosti nebo na úseku chůze, směr, průchod, typ překážky, vzdálenost, světlo a znalost osoby. Zvuk má vlastní útlum podle trasy, překážky a pozadí. Ruch sám neposkytne slova. Zaznamenaný zvuk u monitoru nedokazuje přítomnost řečníka. U oběti se pozdější podněty vyřadí. Rekonstrukce odlišuje průběh směny od možnosti něco postřehnout. Poznámku hráče porovnává až po uzavření spisu.

Čas se vyhodnocuje u událostí. Stanoviště je popsané dobovým záznamem a modelem průchodů. Osvětlení a hluk mají herní stupnice. Přesná geometrie každého kusu tehdejšího nábytku, úplná akustika budovy, průběžná simulace pohledu mezi událostmi a psychologie každého tvrzení zůstávají otevřené. Hlavní hádanky nadále vycházejí z dvanácti rodin záznamů a jejich dvou variant.

## Výsledky

| Kontrola | Výsledek Field 09 |
|---|---|
| 16 sérií po 100 výjezdech | 1 600 kódů, 597 hodnot základní struktury a 1 545 kombinací rozšířených charakteristik. Přehrání druhé poloviny po obnovení paměti ze souboru se shodovalo. |
| Dva po sobě jdoucí výjezdy | Z 1 584 dvojic se 1 259 lišilo v pěti charakteristikách, 308 ve čtyřech a 17 ve třech. U 37 dvojic se opakoval materiál. |
| Události a vjemy | 160 případů, 2 533 událostí, 37 071 vyhodnocení, 22 857 kontrol bez selhání. V delší sérii se objevilo všech devět kombinací pohledu a sluchu. |
| Sady stop z Windows | 10 000 různých spisů, po 625 v každé kombinaci. Všech 36 678 odpovědí bylo správně doloženo. Všech 10 000 dvojic úsudků o svědkovi souhlasilo. |
| Směny | 293 012 osobních os, 41 969 předání, 27 185 kontaktů. Generátor zaznamenal 946 odmítnutí kandidáta při kontrole, například kolizi dvou činností. Nezapočítává levné předvýběry podle podobnosti. |
| Odebírání podkladů | Oddělený čtenář odmítl 40 000 odebraných opor nahrávek, 40 000 chybějících nebo zdvojených zdrojů stanoviště a 10 000 změn času. Promíchání pořadí zachovalo odpověď. |
| Průchody exportem | 48 plných automatických průchodů bez vykreslení, 181/181 povinných odpovědí, 48 dvojic poznámek znovu otevřeno v archivu a výpis 1 410 směn. V každé kombinaci jeden ztlumený průchod bez pomoci a dva s restartem, z nich jeden s placenou službou. |
| Zůstatek | Při 16 zkouškách se po potvrzení odečetlo 15 z 45 dříve získaných mincí. Po restartu bylo stále 30. Profil se pro jednotlivé testy kopíroval. |
| Obraz | 7 kratších vykreslených návštěv na RTX 4060 Laptop, 49 samostatných snímků přímo z Windows, sběr páskou, měřítko, otočení a volby v knize. |
| Trasy a kontinuita | 4 676 kontrol, 3 607 přechodů, 152 zamčených úseků, 6 směn přes půlnoc. Shodný výstup pro 144 původních kódů N1–N9 mezi Field 08 a 09. |
| Uložení | Po selhání zápisu se případ neuzavřel a opakování a restart uspěly. U staršího kódu fungoval návrat z deníku na AP-2 i návrat k citované replice z archivu v 1 100 ms. |
| Balení | 27 souborů ověřených po rozbalení, 1 541 položek PCK. F5 v izolovaném editoru otevřelo služebnu s označením Field 09. |

Pět změn zahrnuje strukturu a stopu, průběh obchůzky s délkou a přesunem, místo nálezu a pozorovatele, nahrávku s variantou a závěrečný nástroj. Číslo 1 545 měří kombinace znaků. Stejné motivy a nástroje se opakují.

Navigace automatu využívá souřadnice předmětů a fyziku. [Čtenář zpráv](../../tools/latency/field_019/paper_reader.py) a [čtenář svědectví](../../tools/latency/field_019/witness_reader.py) znají strukturu anglických formulací. Dostaly promíchané podklady a nabídky odpovědí bez kódu a řešení. Před odevzdáním se uložil otisk vstupu, čtenářů i rozhodnutí. Datové dávky měly k dispozici celý soubor stop. Nezávislé hraní člověkem, přístupnost, dlouhé relace, všechny alternativní kombinace opor, práva k hlasům a portrétům i vlastní přejímka ve Steamworks zbývají. FPS se neměřily.

## Opakování kontroly

V Godotu použij oddělené prostředí a samostatný adresář dat. V testech [field_senses](../../src/tests/field_senses.gd) a [field_nights](../../src/tests/field_nights.gd) najdeš zkoušky vjemů a generování. Pro plnou sérii přidej za oddělovač uživatelských argumentů `--large`. Pro ověření verze spusť `python tools/latency/field_019/verify.py --self-test` a pro místní balíček přidej `--package` s cestou k ZIPu. Po změně zdroje zopakuj kontrolu nad novým exportem.
