---
title: Ukládání, archiv a kódy spisů
date: 2026-12-18
tags: [system, ukladani]
aliases: [Save, Archiv]
---

# Ukládání, archiv a kódy spisů

## 0.19-dev Field 09 · 18. 12. 2026

Kód -P1 zachovává pořadí směny, test stanoviště a polohu nálezu v páté verzi rozmístění. Poznámky o výhledu a slyšitelnosti se vracejí v rekonstrukci. Porovnáno 144 původních kódů a 32 restartů. [Protokol](../vyvoj/overeni-field09.md)

## 0.19-dev Field 08 · 17. 12. 2026

Vydání scény 4 platí pro nově rozehrané N9. Při obnově se použije uložené scene_edition. Starší varianty si zachovávají tehdejší pravidla pro dodatečné stopy. Účet i verze ukládání zůstaly stejné. [Protokol](../vyvoj/overeni-field08.md)

## 0.19-dev Field 07 · 17. 12. 2026

Schéma spisu 1 a účtu 2. Při obnově se nepřelosuje řešení. Historie směny je doplněk. Starší rozporný spis může zůstat bez podrobné osy. Při selhání zápisu se musí dát pokus zopakovat. [Obnova a přehrání citace](../vyvoj/overeni-field07.md).

## 0.19-dev Field 06 · 17. 12. 2026

[[../vyvoj/overeni-field06|Test obnovení]] · Po načtení karty se znovu sestaví seznam přístupů, i když získání předcházelo inicializaci HUD. Poznámka, otočená strana, citace a zdroj v AP‑2 zůstaly dostupné i po opětovném spuštění. Při selhání zápisu vyčkej na hlášení a použij opakování. Předchozí kopii zachovej.

## 0.19-dev Field 05 · 17. 12. 2026

Při odložení, návratu nebo zavření okna vyčkej na zápis. Hra zkontroluje dočasnou kopii a návaznost na archiv. Při chybě zůstaň ve spisu, obnov možnost zápisu a opakuj uložení. Volba zahodit změny vyžaduje další potvrzení. Do předchozího vydání se vracej s odpovídající zálohou profilu. Otevření N9 ve starší verzi není podporované.

Test `field_exit_guard.tscn` spouštěj výhradně v prázdném zkušebním úložišti. Při druhém spuštění použij stejná data a přepínač `--resume-save`. [[overeni-field05|Výsledek a přesné meze testu]]

<!-- history -->

## Historie · před Field 05

## 0.19-dev Field 04 · 16. 12. 2026

Při obnovení musí sedět výjezd, zdroj, verze stopy, vybraný úsek a vlastní poznámka. Záznam výplaty zůstává svázaný s původním výjezdem. Dočasná značka animace v SceneTree používá SHA-256 z ID, aby byla platným názvem metadat. Při návratu z archivu se znovu nevyplácí. [[overeni-field04]]

Změna v nc_gen_v6.gd se týká i současných výjezdů. Platnou historii zachová při selhání přesunu, ověří obsah a rozpozná pouze přímé pokračování historie. Tahle evidence je oddělená od účtu, rozehraného spisu a jeho fotografií.

<!-- history -->

## Historie · před Field 04

## 0.19-dev Field 03

Formát spisu 1 a profil 2 zůstávají. Účetní sazba 2 se připíná při převzetí. Výplata se ověřuje proti otázkám spisu. Úplná uzavření jsou v closures. Doklad služby se obnoví pod původním run_id. Před návratem ke starší aplikaci obnov také odpovídající kopii celého profilu. Ve staré hře neukládej nový případ N7.

[[vyvoj/overeni-field03|Podrobný protokol]]

<!-- history -->

## Historie · před Field 03

## 0.19-dev Field 02 · 16. 12. 2026

Formát spisu 1, kariéra 2 a vydání pravidel 6 mají odlišné účely. Před změnou verze si při zavřené hře zazálohuj celé `%APPDATA%/Odlozene-spisy`. Při návratu k R5 vrať také odpovídající zálohu profilu. [Kontroly obnovy](../../docs/atlas-0.19/history-career.md).

[[vyvoj/stav-0-19|Stav vydání a otevřené kontroly]]

<!-- current-field-02 -->
<!-- history -->

## Historie do 15. 12. 2026

| Soubor (`user://`) | Obsah | Kdo zapisuje |
|---|---|---|
| `case_save.json` | rozehraný spis: nalezené stopy, přečtené, analýzy, výslechy, souvislosti, poznámky, razítka, nápovědy, **koncept protokolu (`draft`)**, **číslo pokusu (`run_id`)**, odemčené a **otevřené dveře s úhlem křídla (`door_open`)**, poloha a natočení hráče, herní čas | `case_file.gd` (schéma 1), automaticky každých 20 s a po zavření deníku |
| `case_archive.json` | pokusy: kód, číslo pokusu, obtížnost, stav, datum, počet podkladů, poznámky, u uzavřených **celý výsledek protokolu** | `case_session.gd → archive_put` |
| `case_history.json` | podpisy posledních spisů pro hlídání podobnosti | `case_generator.gd` |
| `settings.cfg` | nastavení obrazu, zvuku, přístupnosti | `game_state.gd` |

## Složka uživatelských dat

Od verze 0.9 má projekt vlastní složku `%APPDATA%\Odlozene-spisy\` (`use_custom_user_dir`). `GameState._migrate_user_data()` při prvním spuštění zkopíruje soubory ze staré složky `Godot/app_userdata/Explore Abandoned Hospital`, pokud v nové ještě nejsou.

## Archiv pokusů (v0.10)

- Každé hraní spisu má `run_id`. Stejný kód hraný znovu je **nový pokus** s vlastním záznamem (`attempt_no`), starší výsledek se nepřepíše.
- Při odevzdání se výsledek nejdřív zapíše a ověří zpětným čtením; teprve pak se maže `case_save.json`. Když zápis selže, pozice zůstane ve stavu před odevzdáním a hráč dostane zprávu.
- Záznamy ze starších verzí (bez `run_id` a bez výsledku) zůstávají beze změny; archiv u nich píše, že podrobný protokol se tehdy neukládal. Rozpracovaný starý záznam se při obnovení spáruje přes `legacy-<kód>`.
- Uzavřené pokusy se nemažou, rozpracovaných se drží 30 nejnovějších.

## Pokračovat

Menu ukáže **Pokračovat**, když existuje `case_save.json`. Obnova vrátí inventář, odebere sebrané předměty, odemkne odemčené dveře, **otevřené dveře znovu otevře** (i s kolizí křídla, stejným směrem) a postaví hráče na uložené místo (nebo nejbližší volné, viz `_near_free`). Uložené místo je vždy tam, kam hráč došel, takže nemůže být za zámkem.

Related: [Závěrečný protokol](zaverecny-protokol.md), [Generátor a řešič případů](generator-a-resic.md), [Architektura kódu](../technika/architektura.md)
