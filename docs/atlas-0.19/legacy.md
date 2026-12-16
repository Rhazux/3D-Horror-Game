# Kompatibilita V1–V5 • 16. 12. 2026

[Souhrn porovnání](legacy.json) · [Ovladač](../../tools/latency/field_019/legacy.py) · [Sběr otisků a hodnocení](../../tools/latency/field_019/legacy.gd)

**Výsledek** • 21 121 různých vstupů, žádný odmítnutý, žádný rozdíl v obsahu. Obě verze uznaly všech 150 ze 150 rekonstruovaných odpovědí v sadě 55 spisů a po dvou otázkách u všech deseti zvláštních regresí. Starší proces skončil po 450,2 s, aktuální po 452,6 s. Běžely současně a časy slouží jen k plánování kontroly.

**Předmětem je opakovatelnost dat.** Původní verzi představuje distribuovaný [Ledger 05 High R5](../atlas-0.18/data/windows-r5.json) s ověřeným EXE a PCK. Použil se zkompilovaný kód ze skutečného původního PCK spuštěný v Godotu 4.7.2 stable ed1daf0bf přes `--main-pack`. Druhý proces četl aktuální zdrojový projekt 0.19. Oba běžely bez grafiky, se samostatnými prázdnými datovými složkami a stejným externím skriptem. První pokus přímo s R5 EXE a `--script` nedodal výsledek do časového limitu. Tento test proto nepotvrzuje spuštění pomocného skriptu v EXE ani vykreslení či průchod budovou.

| Pravidla | Jedinečné vstupní kódy | Původ |
| --- | ---: | --- |
| V1 | 262 | [Otisky z 0.11](../../src/tests/fixtures/nc_v1_codes.json) a kontrola původní serializace V1 |
| V2 | 160 | Historický soupis referenčního běhu |
| V3 | 160 | Historický běh ve všech 16 skupinách po deseti, viz [původní skript](../../tools/latency/field_018/legacy.gd) |
| V4 | 10 100 | Stejný referenční běh jako V2 a V3 |
| V5 | 10 400 | Zmrazená sada z protokolu samplesZ, [způsob prvotního vytvoření](../../tools/latency/field_018/samples.gd) |

V2–V4 byly porovnány i proti dříve uloženým výstupům. Původní soubor refZ a kontrolní newZ mají společný [publikovaný otisk](../atlas-0.18/data/legacy-signatures.txt). Pro V5 se nekonalo nové losování. Všech 10 400 různých kódů pochází z původního samplesZ. Přesné hashe zdrojových logů jsou v souhrnu. Starší nedokončený soubor old_digests s přerušením u V3 není použitý jako autorita.

## Odevzdání a jednotlivé regrese

[Tabulka 0.18](../atlas-0.18/data/cases.csv) obsahuje 55 různých kódů, z toho 17 V3, 22 V4 a 16 V5. Počet odpovědí je 150. Sady kódů i počty otázek souhlasí rovněž s běhy [03](../atlas-0.18/data/cases03.csv) a [04](../atlas-0.18/data/cases04.csv).

Pro každé z těchto odevzdání a pro deset zadaných regresí skript znovu načte spis, označí záznamy, připraví vzorky, porovná reference, sestaví odpovědi podle kontrolního klíče a přiloží konkrétní podklady k jednotlivým otázkám. Pro posun hodin dokládá oba záznamy a společnou referenci. Porovnává klíč otázky, hodnocení, zvolené zdroje a odpověď. Dříve zveřejněná tabulka neobsahuje původní přesný výběr hráčových příloh. Tato rekonstrukce prověřuje platnost a shodu znovu odvozených odpovědí, původní kliknutí z ní nelze obnovit.

## Opakování kontroly

V soukromé složce držet původní `refZ.log`, `samplesZ.log` a rozbalený R5 s ověřeným PCK. V čistém PowerShellu nastavit cesty ke Godotu, R5, složce s protokoly a nové neveřejné výstupní složce mimo repozitář.

```powershell
python -B tools/latency/field_019/legacy.py "$godot" "$r5" "$logs" "$out" --main-pack --parallel
```

Soukromý výstup `baseline.tsv` uchovává seřazené otisky starého spustitelného kódu pro každý jedinečný vstup. Veřejný souhrn zachovává otisk celé této sady bez jednotlivých odpovědí. Test zahrnuje každý kód jednou i při překryvu skupin. Ověření po přidání `--smoke` používá omezenou podmnožinu a nemůže nahradit celý běh.
