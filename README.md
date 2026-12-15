# Odložené spisy · Shelved Files

**0.18-dev Ledger 05 · High R3** · vývojové sestavení pro Windows x64

[**Stáhnout hru pro Windows x64**](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/f9572706c6575c6e147e06e259b5a7e055b47038) · [Galerie před a po](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/0dcfb4166f1e27c366c895f548b47b2393323467) · [Čtyři adresy za 48 sekund · video 04](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/0dcfb4166f1e27c366c895f548b47b2393323467/adresy04.mp4)

Rozbal celý ZIP a ve vzniklé složce spusť `Odlozene-spisy.exe`. Ve služebně stiskni **Space**, na korku vyber fotografii a na vedlejší tabuli **Beginner → Depart**. Hra je v angličtině. V nabídce pod **Esc** uvidíš `0.18-dev · Ledger 05`.

[První případ](wiki/hra/navod-pro-hrace.md) · [Změny a omezení](wiki/vyvoj/stav-0-18-r3.md) · [Měření](docs/atlas-0.18/high-r3/README.md) · [Vývojový deník](wiki/vyvoj/denik-vyvoje.md)

![Služebna s archivem vlevo a tabulemi výjezdu v čele](docs/atlas-0.18/images/panels03/01-spawn.jpg)

**High R3** zachovává nativní 1080p, MSAA 4×, odrazy, mlhu i měkkost stínů. V chodbě A se 1% low změnilo z 96,7 na 99,3 FPS. Při otočce za běhu se průměr zvýšil z 121,2 na 125,0 FPS a 1% low z 93,1 na 98,0 FPS. Do 8,33 ms se při otočce vešlo 66,5 % snímků. Cíl stabilních 120–144 FPS zůstává otevřený.

![Výhled při otočce v chodbě A](docs/atlas-0.18/high-r3/images/R3-2521.jpg)

[24 pohledů a graf propadů](docs/atlas-0.18/high-r3/index.html) · [Časy snímků na čtyřech mapách](docs/atlas-0.18/high-r3/README.md)

**Od verze 04** se zápěstí při dotyku se stopou dopočítá jednou. [Odběry před změnou a po ní, 60 FPS](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/0dcfb4166f1e27c366c895f548b47b2393323467/odbery.mp4) · [Dráha ruky po snímcích](docs/atlas-0.18/odbery.md)

Na výdejně vpravo uvidíš svých šest nástrojů v pořadí kláves 1 až 6. Na tabuli adres vyber snímek, na druhé si ověř, co už vyšetřovatelé vědí. Označený výběr poznáš i podle razítka.

| Výbava na služebně | Výběr adresy |
| --- | --- |
| ![Svítilna, tampon, štětec, fotoaparát, pinzeta a páska](docs/atlas-0.18/images/panels03/stock.jpg) | ![Nové tisky ze čtyř adres](docs/atlas-0.18/images/panels03/02-board.jpg) |

[Úpravy služebny ve verzi 04](docs/atlas-0.18/sluzebna.md) · [Podmínky výjezdu](docs/atlas-0.18/images/panels03/02-order.jpg)

## Co se tehdy stalo

Na stole leží dvě verze stejné listiny. Platila oprava už ve chvíli, kdy někdo zapečetil zásilku? Datum sepsání ti samo nestačí. Najdi i druhou polovinu příběhu a rozhodni, kterou listinu přiložíš ke svému tvrzení.

- **E** prohlédne nález. Když se dva doklady překrývají, **Q** změní výběr. Svítilna má první pozici. **F** ovládá světlo.
- **J** otevře spis, porovnání a protokol. V záznamech vybíráš pramen pro konkrétní odpověď. **M** ukáže plán a **Backspace** tě vrátí z laboratoře k deníku.
- U východu lze spis uložit a vrátit se k němu později. Teprve potvrzením **Submit final report** rozhodneš o výsledku. V archivu si můžeš zkontrolovat svou argumentaci.
- Na menším displeji zkus **Settings → Close reading**. Větší sklo LS-3 ponechá ovládací prvky na dosah.

| Nemocnice sv. Anny • pokoj 104 | North Quay • třídírna |
| --- | --- |
| ![Lůžko u okna](docs/atlas-0.18/images/roomsZ/0-r104-a.jpg) | ![Pracoviště u přihrádek](docs/atlas-0.18/images/roomsZ/2-pigeon-a.jpg) |

## Co jsme ověřili

Na RTX 4060 Laptop proběhly tři nové jízdy R3 v každé mapě na 1920 × 1080 High. V nemocnici se mezi nimi vystřídaly i tři kontrolní jízdy R2.1. Ostatní srovnání vycházejí ze starších měření R2.1. Zvlášť jsme porovnali 24 stejných pohledů. Po stažení prošla kontrola 24 souborů, čtyři automatická vyšetřování s výsledkem 2/2 včetně archivu a tři kontroly focení a zápisu.

Ve starším průchodu kaplí trval snímek 48,308 ms. Hra zrovna zpracovávala chůzi před první interakcí. Při třech nových průchodech trval nejdelší snímek v krocích 755–762 6,948 ms. Původní záznam nestačí k určení přesného místa čekání. [Rozbor špičky a průběh snímků](docs/atlas-0.18/high-r3/README.md#zásek-v-kapli)

**Ledger 04** měl širší kontrolu zahrnující technický průchod 55 spisů s archivem, 10 000 nových zadání a dalších 400 výjezdů se zapojenou historií. Uvedené průchody jsou automatizované. Zkušenost nového hráče se teprve ověřuje. Na jediném měřeném notebooku nejsou stabilní minima 120 FPS pro všechny budovy potvrzena. Podrobnosti jsou v [kontrolním protokolu](docs/atlas-0.18/README.md).

<details>
<summary>Obsahuje řešení jednoho případu v kině</summary>

[Video 04 · průchod se zvukem od tabule po archiv](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/0dcfb4166f1e27c366c895f548b47b2393323467/pripad04.mp4) · 4 min 12 s, nácvik se známým řešením, záznam s pevným krokem.

</details>

## Zdroj a kontrola balíčku

[Zdroj vykreslování 4b82943b9](https://github.com/Rhazux/3D-Horror-Game/tree/4b82943b9e4ed8ba8857588d565c3a79c29f3a1d) · [Kontrolní součty všech souborů](CURRENT.json) · [Příprava Windows exportu](wiki/technika/export-a-synchronizace.md) · [Předchozí verze](HISTORIE.md)

Godot 4.7.2 otevře `src/project.godot`. F5 spustí služebnu, vývojový náhled je v `src/tests/field_review_018.tscn`. Vývojové testy používej v odděleném profilu. Pro distribuční EXE je potřeba [vlastní šablona](tools/engine/README.md).

Windows ZIP má SHA-256 `7a536efd395412fd8bb1c2d71286ad060b76d0e10f8500dd6bb39171420184a9`. GitHub může změnit obal archivů. Porovnej také rozbalené soubory příkazem `python tools/verify_distribution.py C:/cesta/hra.zip --self-test`.

[Licence](LICENSE) · [Zdroje a oznámení](docs/distribution/THIRD_PARTY.txt) · [Podmínky dalšího vydání](STEAM_READINESS.md)
