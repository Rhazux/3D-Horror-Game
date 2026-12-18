---
title: Generátor a řešič případů
date: 2026-12-18
tags: [system, generator, gdscript]
aliases: [Generátor, Řešič, case_generator]
---

# Generátor a řešič případů

## 0.19-dev Field 09 · 18. 12. 2026

Paměť nových N9 porovnává pět vlastností a při výběru přihlíží i k materiálu a stanovišti. Vjemy vycházejí z událostí a přítomnosti postav. Dvě samostatné volby v deníku jsou dobrovolné. [Protokol](../vyvoj/overeni-field09.md)

## 0.19-dev Field 08 · 17. 12. 2026

Generátor scény používá oddělené pořadí podle kódu a účelu stopy. Rozmístění nemá přístup k odpovědím. Nález vlasů nemůže určit osobu ani čas činu. Vyžaduj doklad z dalších skutečně nalezených zdrojů. [Protokol](../vyvoj/overeni-field08.md)

## 0.19-dev Field 07 · 17. 12. 2026

N9 sestaví směny až ze závazných událostí. Nový kandidát s neslučitelnou přítomností nebo chybným předáním se odmítne. Pro starý kód platí původní fakta. [Historie](../../src/scripts/cases/night_history.gd) drží skutečný děj odděleně od tvrzení. [Nezávislá kontrola](../vyvoj/overeni-field07.md) rozhoduje nad texty po jejich získání.

## 0.19-dev Field 06 · 17. 12. 2026

[[../vyvoj/overeni-field06|Výsledky kontrol]] · N9 před nabídkou nové služby vyhodnotí rozvrh přes night_travel.gd. Výpočet používá průchody původní nemocnice a plány dalších adres. Volba historie omezuje opakování. Rekonstrukce starého kódu si ponechává původní fakta. Odhad chůze neobsahuje odbočky ani čekání na člověka.

## 0.19-dev Field 05 · 17. 12. 2026

Nový výjezd používá pravidla N9. Kód vybírá původní verzi u N1 až N8. V [katalogu](../../src/scripts/cases/night_catalogue.gd) jsou tři druhy událostí na každou adresu. Pro každý existují dva výsledky zkoušky. [Generátor](../../src/scripts/cases/nc_gen_v9.gd) kontroluje překryvy a dostupnost samostatného pozorování. Úplná pohybová simulace včetně všech dveří zatím chybí.

Při srovnání rozmanitosti odfiltruj výměnu jmen, prohození výběru a prostý časový posun. Přepis, rub, záznam služby a stav přístroje testuje `shift_observer.gd`. Ostatní otázky automatických průchodů používají herní řešič. Rozsah a meze jsou v [[overeni-field05]].

<!-- history -->

## Historie · před Field 05

## 0.19-dev Field 04 · 16. 12. 2026

`nc_gen_v8.gd` doplňuje původní doklad, nahrávku a otázku závislou na čase. Východisko určuje kód případu. Nový výběr může využít i větev N7. V jednom konkrétním běhu historie vzniklo 404 zvukových případů z 500. Naproti tomu kontrola 10 000 přímých volání N8 zkoušela výhradně rodinu dated. Nevyvozuj z ní rozmanitost ostatních rodin. [[overeni-field04]]

<!-- history -->

## Historie · před Field 04

## 0.19-dev Field 03

N7 generuje vlastní doménu semen. nc_gen_v7.gd používá podklady V6 a vyhodnocení V3. Losování volí šest pořadí a tři druhy ohledání. Osm oddělených sektorů musí mít platný zdroj. První trénink v kině ponechává známý N216. Starý kód nesmí přejít na nová pravidla.

[[vyvoj/overeni-field03|Podrobný protokol]]

<!-- history -->

## Historie · před Field 03

## 0.19-dev Field 02 · 16. 12. 2026

Nový výjezd používá pravidla 6. `nc_gen_v6.gd` navazuje na V4 a samostatnou evidenci vydání. `from_code` rekonstruuje konkrétní pokus a `generate_new` omezuje nedávná opakování. [Historie 16 × 100](../../docs/atlas-0.19/history.md), [nejbližší dvojice](../../docs/atlas-0.19/history-pairs.md).

[[vyvoj/stav-0-19|Stav vydání a otevřené kontroly]]

<!-- current-field-02 -->
<!-- history -->

## Historie do 15. 12. 2026

## 0.18-dev Ledger 04 · 14. 12. 2026

[[../vyvoj/stav-0-18|Předání Ledger 04]] · [Pravidla, důkazy a omezení](../../docs/atlas-0.18/generator.md)

N??5 odděluje nový výjezd od reprodukce starších kódů. Čti nc_gen_v5.gd spolu s property_argument.gd. Historie penalizuje opakování jednotlivých vlastností. Kód už vybraného případu je nezávislý na dalším losování. Stav V4 slouží jako počáteční kopie, nové záznamy jsou v case_history_v5.json. Dvojice listin se stejnou informací mohou vycházet z jednoho společného zdroje.

### Starší záznamy

<!-- history -->

## 0.16-dev · Vrstva nálezů

`scene_manifest.gd` vytváří pro spisy V3 rejstřík značek podle veřejného místa nálezu a ID původního záznamu. Kód souboru a samostatné pojmenované kanály SHA-256 určují vzhled pásky, úhel rozmístění a volbu syntetické stopy. Rejstřík vzniká znovu i při načtení. Původní výběr osob a výsledky starších verzí zůstávají v generátoru.

`recovery_scene.gd` prochází volné plochy po sestavení vybavení. Kontroluje hranice, rezervace a odstup od dveří. Při nedostatku místa připouští nízké průchozí značky v přístupové zóně. Neumístěnou značku ohlásí v metadatech. `tools/latency/field_016/audit.gd` kontroluje 1 024 kódů a u 32 fyzických místností porovnává počet instancí, odstupy, číslování a vazby.

`unit16_*` doplňují kontrolní odběry. Nemají povinná fakta pro řešič. Rozšiřují počet dostupných nálezů, takže počet nálezů na starém otevřeném spisu může vzrůst. Kód případu ani starý výsledek se nepřepisuje. Poznámky k tabuli a snímky z terénu patří do profilu mimo repozitář.

Soubor `src/scripts/cases/case_generator.gd` (verze generátoru 3).

## Jak vzniká spis

1. `generate_new(level, seed, history)` vybere rodinu a variantu z [knihovny](../hra/obtiznosti-a-knihovna.md) a vylosuje obsazení, místo činu, interval a spor. Losování je deterministické (hash SHA-256 ze semínka), takže stejný kód dá vždy stejný spis.
2. `build_case(level, seed, attempt)` postaví **faktový model**: každá stopa nese fakta typu `circle` (okruh lidí), `place`, `window` (s `refuted_by`), `dispute`, `alibi`, `trait_req`/`traits`, `card_used`/`card_holder`, `named`, `suspicion`/`explains`.
3. Ke stopám vzniknou texty: výpovědi (`_statements`), listy, přepisy. Věty o tom, kde kdo byl, sdílí pachatel i nevinní a doplňující otázky jsou z neutrálních zásob, aby text sám neprozradil vinníka.

## Řešič (`solve`)

Prochází kombinace osoba × místo × interval × spor a vyřazuje ty, které odporují nalezeným faktům (`violation`). Neznámé hodnoty, kde chybí okruh, nechává jako `?`.

## Validace (`validate`), spis projde jen když

- ze všech dosažitelných stop vychází **právě jedno řešení**,
- k usvědčení je potřeba okruh podezřelých (kromě případů se služební kartou),
- usvědčení stojí aspoň na dvou zdrojích s různým původem,
- slepé stopy jsou opravdu slepé (mají vysvětlení),
- každé fakt je čitelné i v textu stopy,
- všechny stopy jsou dosažitelné: BFS přes dveře, zamčené místnosti jen se služební kartou nebo opisem klíče (`reachable_rooms`).

Když spis neprojde, zkusí se další pokus se stejným semínkem a jiným `attempt`.

## Rozmanitost (`signature`, `similarity_reject`)

Historie posledních spisů je v `user://case_history.json`. Generátor odmítne spis příliš podobný předchozím (stejná rodina, varianta, dispozice, pachatelova role) a střídá podoby slepých stop.

## Kódy spisů

Formát `S{obtížnost+1}{verze}-XXXXX-A` (base32), např. `S33-AAAAZ-A`. `from_code(code)` spis zrekonstruuje, takže jde zahrát znovu nebo poslat kamarádovi.

## Hodnocení závěru

`case_file.gd → evaluate(who, place, window, dispute, support)` posuzuje jen podle **nalezených** faktů, ne podle „věštby“ z generátoru. Chybný závěr vrátí odkaz na podklad, kterému odporuje.

Related: [Obtížnosti a obsah knihovny](../hra/obtiznosti-a-knihovna.md), [Stavba mapy spisu](stavba-mapy.md), [Testy a kontroly](../technika/testy.md)
