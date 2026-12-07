# English localization

Pracovní název je **St. Anne’s Case Files**. Prostředí zůstává české. Piš britskou angličtinou, používej 24hodinový čas a zachovávej diakritiku ve jménech. Úřední záznam má uvést pozorování, místo, čas a původ. Výpověď může vyjadřovat pochybnost. Nepřidávej svědkovi výhled, který neměl.

## Kde jednotlivé texty vznikají

| Oblast | Zdroj hry | Kontrola |
|---|---|---|
| Menu, nastavení, přístupnost, načítání | `src/scripts/ui`, `case_menu.gd`, `case_intro.gd` | Nový profil s `--language cs`, volba všech čtyř map a obtížností. Před vstupem sledovat každé snímkování přechodu na výskyt jména oběti. |
| Generátor, uložený případ | `nc_generator.gd`, zmrazené `nc_gen_v1.gd`, `case_generator.gd` | Kontrolní součty vydaných kódů. Porovnat JSON před a po zobrazení. |
| Úvod, osoby, profese, názvy místností | `case_brief.gd`, `case_terms.gd` | Porovnat jméno oběti, místo nálezu, interval a poslední ověřené spatření. |
| Podklady a laboratoř | `evidence_text.gd`, `case_file.gd`, `case_journal.gd` | Otevřít přední i zadní stranu, sejmout stopu, porovnat i neslučitelnou kartu a dvě slučitelné osoby. |
| Přepisy, časová osa | `case_player.gd`, `evidence_text.gd`, `case_journal.gd` | Zachovat sekundu i směr posunu. Poznámku hráče zobrazit v původním znění. |
| Protokol, výsledek, archiv, kariéra | `case_file.gd`, `result_text.gd`, `case_result.gd`, `case_session.gd`, `career.gd` | Odevzdat prázdný, chybný a doložený protokol. Porovnat archiv s odevzdanými odpověďmi a skutečnými přílohami. |
| Cedule, dokumenty ve světě | `case_level.gd`, `case_evidence.gd`, `assets-raw/graphics/investigation_prints.py`, `generate_ui.py` | Prohlédnout fyzický předmět z výšky očí. Přegenerovat odpovídající PNG a zopakovat export. |
| Zvuk a titulky | `case_game.gd`, `case_player.gd`, `src/assets/sounds`, `assets-raw/sounds` | Samostatně zkontrolovat význam titulku, zdroj v prostoru, výpadek obrazu a srozumitelnost bez zvuku. |

Katalog je `src/locale/en.po`. Identifikátor skládá oblast a význam, například `doc.vraceni.front`, `claim.denied` nebo `result.state.weak`. Pro celý výrok používej jeden překlad a pojmenované parametry jako `{person}`, `{room}` a `{time}`. `tr_n` vybírá jednotné a množné číslo. Test ověřuje nulu, jednu a dvě položky. Ve starších UI zůstávají i formátovací řetězce s %s a %d.

## Přidání obsahu

Nový důkaz dostane stabilní ID a věcná pole. Přidej jeho přední a zadní stranu do katalogu a namapuj pouze fakta pocházející z daného dokumentu. Pohlídej negativní formulace, pořadí vydání, vrácení a odlišnost původu opisů. Nová výpověď má uchovat přesnou míru jistoty. Nahrávka nese vlastní hodiny a čas každé události. Textový přepis a popisek zvuku můžeš změnit bez přesunu události. Vytvoř fyzickou ceduli ze sdíleného klíče, potištěný dokument z editovatelné sazby. Před přidáním dalšího veřejného jazyka budou potištěným obrazovým prostředkům potřeba jazykové remapy.

`CaseFile.display_ev` drží mezipaměť zobrazených záznamů pro aktivní jazyk. `CaseFile.ev`, generátor a solver stále čtou původní fakta. Nový výsledek ukládá i skutečné možnosti připuštěné přílohami a ID rozporujícího záznamu. Staré hodnocení se čte ze zachovaného pokusu. Regenerovaná pravidla lze použít k překladu známého podkladu až po shodě uloženého názvu a identity případu. U starých formátů přetrvávají nepřevedené systémové věty. Probíhající a dokončené pokusy, poznámky, připnutí a kódy jsou různá data.

## Slovník

| Pojem | Anglicky | Použití |
|---|---|---|
| Čtyři mapy | Admissions Pavilion, Operations Pavilion, Supply Pavilion, Music Pavilion | Menu i hráčská dokumentace |
| Služebna / vrátnice | duty office / porter’s lodge | Konkrétní místnost určuje role a pavilon |
| Sebrat vzorek / sejmout otisk | Collect Sample / Lift Fingerprint | Rozliš krev a otisk |
| Shoda / rozpor / neprůkazné | Match / No Match / Inconclusive | Částečný krevní profil může odpovídat více lidem |
| Připnout / vyřadit | Pin Evidence / Rule Out | Hráčova značka, nezávislá na závěrech solveru |
| Odevzdat | Submit Report and Leave | Výsledek se odhalí až po potvrzení |
| Stav výsledku | Correct and Supported / Correct, Insufficient Evidence / Incorrect / Unanswered | Hodnotí se jednotlivé otázky |
| Hodiny kamer | ahead of / behind reception | Uváděj oba časy a časovou základnu |

## Přidání druhého jazyka

Doplň celý katalog, volby souborových zdrojů, sazbu a přepisy. Přidej ho do seznamu v `project.godot`. Ve veřejném menu teprve poté nabídni platné jazyky a perzistuj zvolený kód v nastavení. Dosavadní výchozí nastavení v `GameState._ready` nastavuje angličtinu i na českém systému. Test `res://tests/english_case_test.tscn` dočasně přidá interní katalog, zkontroluje otevřený deník, volbu pavilonu, dynamickou výpověď, ceduli a archiv a vrátí angličtinu. Tento postup zatím nepokrývá každou starou uloženou obrazovku ani všechny obrazové zdroje.

Podrobnosti regrese a otevřené závady jsou v [předání vývojové verze](../vyvoj/predani-v0-13-dev.md).


## Záznam skutečně zobrazených textů

Při průchodu N222-AAAAB-A se každých osm procesních snímků četly texty viditelných Godot ovládacích prvků a uzlů Label3D. Na revizi 8c32d41 se tak objevily skutečné české štítky aktuálního úkolu, hasicího přístroje, vybavení, přehledu, obtížnosti a rozepsaného výsledku. Revize e906e07 je opravila v místech vykreslení. Opakování prošlo od úvodních desek přes fyzickou stopu, porovnání a odevzdání až do archivu. Zachytilo 355 rozdílných textů. Kontrola přímo viděla „Samples to Compare“, „FIRE EXTINGUISHER“, anglickou hlavičku spisu a měnící se počet příloh. Vlastní česká poznámka testovacího hráče zůstala zachována.

Zachycený Label3D může stát mimo zorné pole a ovládací prvek může zakrývat další okno. Sběr navíc nečte písmena z obrázků a nemusí zachytit jednotlivé krátké snímky. Při dalším průchodu zopakovat samostatnou kontrolu textur, výslechu a nestandardních výsledků. Technické přílohy SPOILER-ui-before.jsonl a SPOILER-ui-after.jsonl obsahují jména a řešení.

[Inventura historických spisů řady S](stare-spisy-s-013.md)

## Přejímka 0.13-beta

Historické podklady řady S překládá LegacyText podle celé uložené formulace. Vzory dosazují jména, čas a místo z původního záznamu. CaseFile zpřístupňuje původní i zobrazovanou verzi. Vlastní poznámky, prázdné odpovědi a důvody připnutí se přenášejí doslova. Pozorování každého snímku a události draw, otevřené fyzické listy i samostatné anglické závěry jsou v [přejímce finální hry](prejimka-v0-13-beta.md).
