# Shelved Files • příprava Steamworks

## 0.19-dev Field 09 · 18. 12. 2026

Soukromá zkouška 019-F09-1caff925-b1237da5. Prověřeno 27 souborů, 1 541 položek PCK a šest neplatných konfigurací. Steamworks ID jsou zástupná. Nic nebylo nahráno do obchodu. [Protokol](../../wiki/vyvoj/overeni-field09.md)

## 0.19-dev Field 08 · 17. 12. 2026

Soukromý 019-F08-e12024b7-8e19532a. Kontrola 27 souborů a 1 515 položek PCK. Identifikátory jsou stále zástupné. Nenahráno do obchodu. [Protokol](../../wiki/vyvoj/overeni-field08.md)

## 0.19-dev Field 07 · 17. 12. 2026

[Stav příprav](../../STEAM_READINESS.md) · [Výsledky](../../wiki/vyvoj/overeni-field07.md). Soukromý kandidát 019-F07-2977a36e-ec18c40c. Místní rozpis má 27 souborů a 1 491 položek PCK. Žádné skutečné Steam BuildID, nahrání ani schválení.

## 0.19-dev Field 06 · 17. 12. 2026

Soukromý export `019-F06-41642f0e-fec7d602` má 27 souborů. Z kořene ověř vyhrazenou kopii příkazem `python docs/steam-019/check.py C:/QA/rozbaleno --reference C:/QA/manifest.json --self-test`. Uchovej Preview 1 a zástupná ID. Bez přístupu k účtu a samostatného schválení zůstává nahrání vypnuté. [Stav hry](../../STEAM_READINESS.md)

## 0.19-dev Field 04 · 16. 12. 2026

Windows x64 `019-F04c-20c64cd8-e93b301c` je interní export. Ověření spusť z kořene pomocí `python docs/steam-019/check.py <adresář-04c> --self-test --manifest <soukromá-cesta.json>`. Zkontroluj [registr](inventory.json) a [stav práv](rights.md). Preview je lokální, AppID a DepotID jsou zástupné. Nepoužívej SteamCMD ani zveřejnění. Před odesláním vyžádat rozhodnutí vlastníka, schválenou zvukovou sadu a novou kontrolu přesně toho obsahu, který má dostat hráč.

<!-- history -->

## Historie · před Field 04

**Kontrola veřejné dokumentace 16. 12. 2026. Stav je místní vývojová zkouška.** Účet, partner, daňové údaje, skutečné AppID, DepotID, BuildID, cena, termín, stránka, nahrání i schválení zůstávají bez ověření. Ve Steamworks neproběhla žádná akce. K externím krokům je nutný samostatný souhlas vlastníka.

[Obchod a poznámky pro kontrolu](store.md) · [Původ a Content Survey](rights.md) · [Test obnovy](../atlas-0.19/history-career.md) · [Staré spisy](../atlas-0.19/legacy.md) · [Šablona aplikace](app_build.vdf) · [Šablona depotu](depot_build.vdf) · [Seznam povolených cest](files.txt)

## Kontrolní seznam 0.19-dev Field 03

- [x] [Obnovené srovnání s R5 a Field 02, fyzické průchody a jejich meze](../../wiki/vyvoj/overeni-field03.md). Soubory a místní testovací profil jsou oddělené.
- [x] Připraveny místní podklady k obchodu včetně zdrojové grafiky a videa. Přehled v [poznámkách k médiím](store.md).

- [x] Odlišen veřejný R5 a soukromý kandidát. [Rozcestník vydání](../../STEAM_READINESS.md) uvádí důkazy i omezení.
- [x] Zkontrolovány soubory testovacího sestavení, vazby na předchozí registr a přímé importy 13 historických zdrojů. Podrobnosti jsou v [registru](inventory.json).
- [x] Porovnána kompatibilita V1–V5 a [historie N6 s restartem](../atlas-0.19/history.md). [Doplněna kontrola nejpodobnějších případů](../atlas-0.19/history-pairs.md).
- [ ] Ověřit konkrétní zvolený export včetně aktuálního průvodce, názvu, ikony, výsledného hashe po rozbalení, licencí a vypnutí vývojových parametrů. Zvlášť prověřit, že nejde vyvolat simulované přeskočení zápisu odměny.
- [ ] Doplnit automatické průchody o samostatný test anglicky mluvícího člověka. U sledovaných dvojic zaznamenat, zda druhý případ vyžadoval stejný postup. Minima odvodit z více skutečně ověřených sestav.
- [ ] Uzavřít [původ podkladů](rights.md), zkontrolovat finální obchodní grafiku a zvuk, připravit soukromou ukázku řešení a doplnit kontakty do [poznámek pro kontrolora](store.md).
- [ ] Po odděleném souhlasu projít účet vlastníka a soukromý test v klientu. Předložený plán neznamená souhlas s platbou, změnou účtu, nahráním dat, žádostí o kontrolu ani vydáním.

## Kontrola oddělené distribuce

Vývojové [R5 lze stáhnout z GitHubu](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/0f78794e9fd43f3817e4a9dece07e6fe07f00c31). Zdrojový projekt je veřejný, staré artefakty mohou být dál dostupné. Vlastník před prodejem rozhodne, jak bude vysvětlovat rozdíl mezi dostupnou vývojovou verzí a placeným produktem. Nový kandidát patří do soukromé distribuce. Marketing, doklady, řešení, logy a testovací profily patří mimo ni.

V soukromém pracovním prostoru ponechat vedle sebe složky `scripts` pro dvojici VDF, `content` pro přesnou kopii čistého sestavení a `output` pro výstup SteamPipe. Vzory počítají s těmito relativními cestami. Katalog povoluje samostatně každý soubor. Do `content` patří EXE, PCK, průvodce, dvě oznámení a 22 licenčních souborů včetně patchů. Při změně výstupu ručně posoudit novou položku i důvod přibalení, pak upravit seznam a depot shodně.

Z kořene repozitáře s Pythonem 3.10+ a proměnnými ukazujícími na soukromé cesty lze spustit

```powershell
python -B docs/steam-019/check.py "$r5" --self-test --reference docs/atlas-0.18/data/windows-r5.json
python -B docs/steam-019/check.py "$candidate" --self-test --manifest "$qa/pack.json"
```

Druhý příkaz vytvoří nový neveřejný JSON s SHA-256 každé položky v PCK a celé složky. Pro srovnání rozbaleného ZIPu či kopie depotu přidat `--reference "$qa/pack.json"`. Při změně zdroje, EXE, PCK nebo oznámení zopakovat od začátku. Do Gitu neukládat interní seznam položek.

- [x] Pro R5 souhlasilo 26/26 SHA-256 se [starším soupisem](../atlas-0.18/data/windows-r5.json), hlavička EXE odpovídala x64 a prošly interní kontrolní součty všech 1 362 položek PCK. Test odmítl šest změn VDF včetně zrušení Preview, změny ID, zásahu do cesty, zástupných masek a nebezpečného přepnutí větve.
- [x] Pro [místní kandidát Field 03](inventory.json) prošla kontrola složky 27 souborů, x64, interních otisků a 1 367 položek PCK. Tento výsledek se nevztahuje na později přebalené či změněné sestavení.
- [ ] Pro konečný export ověřit stejné údaje, verzi a ikonu souboru, vydavatelská práva i skutečné chování. Kontrola cest a hashů nezjistí skryté argumenty v kódu ani původ odvozených textur.
- [ ] Na čistém Windows x64 jako běžný uživatel spustit z kořene instalace `Odlozene-spisy.exe` bez argumentů s vedlejším PCK, bez editoru a předinstalovaných vývojových nástrojů. Ověřit závislosti, ovladače, zvuk, přístup do profilu, uložení po restartu a konec vláken. Nepřibalovat klienta, SDK, steam_appid.txt, testovací přepínače, override.cfg, logy, profily ani klíče.
- [ ] Ověřit mapování v [SteamPipe](https://partner.steamgames.com/doc/sdk/uploading) až po získání vlastních ID, SDK, samostatného oprávnění a autorizovaného přístupu. Sdílené vzory mají záměrně neplatná ID, `Preview 1`, žádné `SetLive`. Kontrolní skript odmítne jakoukoli změnu těchto hodnot a nevolá SDK. V soukromé kopii by vlastník nahradil pouze ID, ponechal náhled a porovnal výstupní manifest soubor po souboru. Do souborů nedávat hesla. Náhled SDK teprve prověří interpretaci VDF, oprávnění a skutečné mapování. Místní test ho nenahrazuje.

## Pozdější soukromý test

- [ ] Vlastník po schválení nahrání nastaví [chráněnou větev](https://partner.steamgames.com/doc/store/application/builds). Nejdřív zabezpečit přístup a teprve potom přiřadit sestavení. Ověřit Developer Comp a všechny prodejní balíčky, správný Windows depot, jazyk a spuštění z kořene bez argumentů.
- [ ] Na druhém účtu s oprávněním k testu provést čisté stažení z klienta, zkontrolovat BuildID a obsah. Vytvořit rozehraný i uzavřený případ. Aktualizovat ze starší verze, ověřit soubory v klientu, porovnat zápisy před a po načtení.
- [ ] Po prvním úspěšném spuštění zkusit start offline, překryvnou vrstvu při psaní poznámky a po návratu z ní, Alt+Tab, odpojení zařízení, změnu zvukového výstupu. Zkontrolovat poslední uložení, ukončený proces a návrat tlačítka Play.
- [ ] Zopakovat po návratu na starší verzi nad **kopií** profilu. Před předáním Valve ověřit skutečnou výchozí větev Steamworks, depoty, přístup recenzenta, známé problémy, kontaktní údaje a shodu marketingových materiálů s konkrétním BuildID.

[Cloud](https://partner.steamgames.com/doc/features/cloud) a [achievementy](https://partner.steamgames.com/doc/features/achievements) zůstanou v nabídce vypnuté do skutečné integrace. Nepřipojovat plošně adresář profilu. Nejdřív oddělit identity účtů a nechat hráče potvrdit import původních dat. Ukládat souvislou generaci kariéry, nákupů, archivu, otevřených spisů a příloh. Vynechat zámky, dočasné soubory a nastavení monitoru. Ověřit oba směry konfliktu mezi dvěma PC, offline změny, návrat starší generace, vyčerpanou kvótu a ochranu před opakováním výplaty. Při konfliktu uchovat obě kopie a nabídnout výběr. Případné milníky za první doložený spis, správné srovnání hodin a všechny čtyři adresy odvozovat jen z potvrzeného archivu. Vyzkoušet nedostupný klient, opakování přenosu a potvrzení StoreStats bez zásahu do místní výplaty.

## Kalendář po rozhodnutí vlastníka

1. **Týden 1.** Vlastník ověří oprávněnou osobu, smlouvy, původ obsahu, registraci produktu a skutečný stav poplatku v panelu. Pro první tituly uvádí [onboarding](https://partner.steamgames.com/doc/gettingstarted/onboarding) 21 dní od zaplacení do možného vydání. Daňové ověření může samostatně trvat až 30 dní. Předchozí platbu ani výjimku nepředpokládat.
2. **Týdny 2–5.** Po vyřešení práv, obnovy uložených her a ověření minimálního hardware dokončit texty, jazyky, média, kontakt, otázky k obsahu a návrh ceny. Po autorizaci odeslat nejdřív stránku obchodu ke [kontrole](https://partner.steamgames.com/doc/store/review_process). Rezervovat nejméně sedm pracovních dnů do plánovaného zveřejnění a další týden na opravy.
3. **Týdny 6–8.** Po schválení a dalším souhlasu zveřejnit Coming Soon, zaznamenat přesný okamžik. Pro sestavení projít výše uvedený soukromý test a kontrolní seznam, po souhlasu žádat zvlášť o kontrolu sestavení. Počítat s dalším kolem oprav a opakováním testů.
4. **Týden 9 nebo později.** Vlastník srovná skutečné lhůty, potvrzení obou kontrol a nejméně 14 dní veřejné Coming Soon se stavem panelu. O [vydání](https://partner.steamgames.com/doc/store/releasing) rozhodne ručně. Pokud některá podmínka chybí, termín se posouvá. Jde o návrh rezerv, datum vydání není stanovené.
