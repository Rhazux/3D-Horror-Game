# Kariéra a obnova dat • 0.19

16. 12. 2026 • lokální zdroje, Godot 4.7.2 stable ed1daf0bf, Windows, režim bez grafiky. Izolované složky APPDATA a samostatný argument `--data-dir`. Výsledky popisují účetní a datovou vrstvu, délku samostatného hraní člověkem dosud neznáme.

[Tabulka všech 36 měření](history-career.csv) · [Test kariéry](../../src/tests/nc_career_test.gd) · [Nákup a nový proces](../../tools/latency/purchase_test.gd)

## První vlastní předmět

Nová kariéra po plně doloženém úvodním spisu získala 150 XP a 40 mincí. Jedna platba 25 za Night Shift na svítilnu ponechala 15 mincí. Rezervace Prepared reference přechodně snížila volný zůstatek na nulu. Po zrušení rezervace, spuštění druhého procesu, přepnutí na základní povrch a opětovném nasazení zůstalo 150 XP, 15 mincí, svítilna Night Shift i sbalená výbava. Původní druhý přehrávač AP-2 zůstává dřívějším kupujícím. Nově je dostupný při 120 XP bez druhé platby.

## Šest průběhů po 100 pokusech

Všechny modely při první příležitosti kupují trvalý vzhled Night Shift za 25. První nákup a první trvalá změna tak připadají na stejný pokus. Hodnota −1 na prvním řádku chybujícího hráče znamená dosud nedostupný nákup. Výsledky nevycházejí z odhadu délky průchodu. Stav každého profilu se ověřuje i po uložení a opětovném načtení.

| Model | První nákup po pokusu | XP po 100 | Úroveň | Zůstatek po 100 | Průměr volných mincí |
| --- | ---: | ---: | ---: | ---: | ---: |
| Začátečník, každý třetí závěr bez dostatečné opory | 1 | 12 030 | 25 | 2 820 | 1 417,50 |
| Pečlivý, plně doloženo | 1 | 15 000 | 30 | 3 975 | 1 995,00 |
| S přípravou reference za 15, kdykoli je dostupná | 1 | 15 000 | 30 | 2 490 | 1 252,50 |
| Nesprávná osoba, jiná otázka doložena | 5 | 3 000 | 9 | 475 | 228,50 |
| Starý profil po převodu 320 XP a 50 utracených kreditů | 1 | 15 320 | 30 | 4 245 | 2 265,00 |
| Expert, plně doloženo | 1 | 15 000 | 30 | 6 975 | 3 510,00 |

Křivka je záměrně zkoušena na odlišných kódech a pevně zadaných výsledcích. U starého profilu jsou mince k dispozici už při převodu. Simulace nakupuje až po první evidované nové hře. Po jediné útratě 25 se u pečlivých hráčů hromadí značný zůstatek. Pravidelná pomoc ho snižuje o 1 485 mincí za 99 použití. Při omylech musí hráč na první vzhled čekat pět pokusů, pokud při každém doloží jinou otázku. Ověřit s hráči, zda čekání při jejich skutečném tempu dává smysl. Prázdný spis tento model nepředstavuje a test prázdného protokolu kontroluje nulovou odměnu.

## Co bylo zkontrolováno

- 61 automatických kontrol včetně šesti simulací. Ověřeno jednorázové převedení starých kreditů, dorovnání přerušené starší výplaty, případ se stejným kódem pod novým identifikátorem, výplata jen rozdílu, trénink, 32 vzhledů, osm výchozích variant, dvojklik, čtyři služby, rezervace a odmítnutí zastaralého zápisu.
- Obnova po přerušení mezi archivem a profilem, zkráceném JSON a neúspěšném zápisu do dočasného souboru. Test chybu zápisu vyvolal nedostupným cílem na cestě dočasného souboru. Fyzické zaplnění jednotky, výpadek napájení ve všech fázích a všechny kombinace práv zůstávají neověřené.
- Dva souběžné procesy nad stejným testovacím adresářem. První skončil kódem 0. Druhý se při aktivním držiteli zápisu zastavil kódem 17. Kontrola se týká této verze pod Windows. Stará hra o zámku neví, proto mezi různými verzemi nezapisovat souběžně do stejného profilu.

## Jak test zopakovat bez osobního profilu

Spustit v novém PowerShellu v kořeni projektu. Proměnná `$godot` označuje Godot 4.7.2 stable pro Windows.

```powershell
$qa = Join-Path $env:TEMP ("career-" + [guid]::NewGuid())
$env:APPDATA = Join-Path $qa "app"
$env:LOCALAPPDATA = Join-Path $qa "local"
New-Item -ItemType Directory -Path $env:APPDATA,$env:LOCALAPPDATA | Out-Null
& $godot --headless --path src res://tests/nc_career_test.tscn -- "--data-dir=$qa/simulation"
$purchase = (Resolve-Path tools/latency/purchase_test.gd).Path
& $godot --headless --path src --script $purchase -- "--data-dir=$qa/shop"
& $godot --headless --path src --script $purchase -- "--data-dir=$qa/shop" --restart
```

Při chybě zastavit posloupnost a uchovat výpis i izolované podklady. Pro souběh spustit dvě instance testovací scény se shodným novým `--data-dir`, první také s `--hold-writer` po oddělovači `--`. Druhou spustit ihned po vzniku souboru `ready` v pracovní podsložce první instance.
