# Pravidla předání Shelved Files

Při každém dokončeném vylepšení aktualizuj v tomtéž předání kód, odpovídající poznámku v Obsidian vaultu a vývojový deník. Vše synchronizuj do Rhazux/3D-Horror-Game. Zapiš co se změnilo, proč, jak to bylo ověřeno a co zůstává otevřené. Změny ovládání promítni do návodu. Po změně vzhledu nebo pohybu obnov dotčené snímky nebo klipy z aktuální hry a jejich popisky v README a galerii.

Aktuální vydání je v `wiki/vyvoj/aktualni-vydani.json`. Při vydání aktualizuj verzi, revizi zdrojů, URL, SHA-256, měření, první stránku repozitáře a index vaultu. Ověř ZIP stažením z GitHubu, ověř vzdálený commit a spusť `python tools/check_release_handoff.py`. Do deníku piš skutečné výsledky a limity měření. Dřívější protokoly se zachovávají v historii vydání.

GitHub Actions kontroluje veřejnou přílohu a při změně hry vyžaduje zápis v deníku. U nových modelů, textur a shaderů ověřuje i změnu obrázku nebo klipu v galerii. Režii snímků u změn prostředí a UI ve skriptech kontroluj při předání ručně.
