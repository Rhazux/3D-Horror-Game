# Ověření N9 · 0.19-dev Field 08

Používej oddělený pracovní adresář mimo veřejný projekt. Výstupy čtenáře obsahují řešení. Neodesílej je do repozitáře. Pro Python použij 3.12 a UTF-8. Hru otevři v Godotu 4.7.2. V čistém prostředí přesměruj APPDATA, LOCALAPPDATA, TEMP a TMP do samostatných prázdných složek a nastav explicitní `--data-dir` do jiné prázdné složky pro každý pokus.

- `python tools/latency/field_019/verify.py --self-test --package <zip>` kontroluje aktuální archiv, manifest a atlas.
- Spusť `godot --headless --path src res://tests/field_ledger.tscn -- --data-dir=<data>` pro kontrolu časových os a pečetí. Při zkoušce přístupů musí být před otočením listu vrácen prázdný seznam.
- Pro oddělený test nastav PAPER_ROOT na existující soukromou složku, PAPER_COUNT na 16 a PAPER_SEED na 7021000. Stejným způsobem spusť scénu `res://tests/field_public.tscn`. Tato scéna zpřístupní všechny podklady. Nepředstavuje chůzi hráče.
- Čtenáři předej jen obsah papers.ndjson na standardním vstupu. `python -I -X utf8 tools/latency/field_019/paper_reader.py` vytiskne pro každý řádek jeden objekt. Ještě před hodnocením ulož jejich pole ve formátu JSON pod názvem locked.json do PAPER_ROOT a zaznamenej SHA-256 vstupu, čtenáře i odpovědí. Žádná data z codes.json, profilu ani výsledků čtenáři nepředávej.
- `python -I -X utf8 tools/latency/field_019/paper_controls.py` čte stejná data ze standardního vstupu. Ověřuje změnu pořadí, chybějící zdroj, kopii přepisu, stejné jméno a nadbytečné pole. Při neúplném vstupu musí čtenář odmítnout rozhodnutí.
- Se stejným počtem a seedem spusť scénu field_public podruhé v novém profilu, v uživatelských argumentech přidej `--judge`. Porovnej výsledky v results.ndjson. Zkouška čtenáře má pevná pravidla pro současné formulace a vyžaduje místní podklady. Vydání vyžaduje nezávislé hraní.
