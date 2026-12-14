# Odložené spisy · Shelved Files

**0.18-dev Ledger 05** · vývojové sestavení pro Windows x64

[**Stáhnout hru pro Windows x64**](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/b5d743d5d3a8625646e2a5ea2aca29e0121453d3) · [Galerie před a po](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/7db26d5d07879b176611135dcb36f7af72b08edf) · [Čtyři adresy za 48 sekund · video 04](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/7db26d5d07879b176611135dcb36f7af72b08edf/adresy04.mp4)

Rozbal celý ZIP a ve vzniklé složce spusť `Odlozene-spisy.exe`. Ve služebně stiskni **Space**, na korku vyber fotografii a na vedlejší tabuli **Beginner → Depart**. Hra je v angličtině. V nabídce pod **Esc** uvidíš `0.18-dev · Ledger 05`.

[První případ](wiki/hra/navod-pro-hrace.md) · [Změny a omezení](wiki/vyvoj/stav-0-18-5.md) · [Měření](docs/atlas-0.18/ledger05/README.md) · [Vývojový deník](wiki/vyvoj/denik-vyvoje.md)

![Služebna s archivem vlevo a tabulemi výjezdu v čele](docs/atlas-0.18/images/panels03/01-spawn.jpg)

**Ve verzi 05** fotoaparát zachytí celý obraz při stisku spouště a uloží ho na pozadí. Nejdelší snímek při focení na testovaném notebooku klesl z 18,00 na 8,46 ms v mediánu tří pokusů. Při zavírání nahrávky v sesterně klesla špička z 15,12 na 11,18 ms. Chodba A zatím stabilních 120 FPS nedosahuje.

[Časy snímků na cestě k sesterně](docs/atlas-0.18/ledger05/route.svg) · [24 stejných pohledů a měření čtyř map](docs/atlas-0.18/ledger05/README.md)

**Od verze 04** se zápěstí při dotyku se stopou dopočítá jednou. [Odběry před změnou a po ní, 60 FPS](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/7db26d5d07879b176611135dcb36f7af72b08edf/odbery.mp4) · [Dráha ruky po snímcích](docs/atlas-0.18/odbery.md)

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

**Ledger 05** prošel čtyřmi automatickými průchody s kontrolou archivu. Otestovali jsme také snímek při pohybu, zavření okna při ukládání a obnovu zálohy. Na RTX 4060 Laptop při 1080p High stouplo 1% low v celé nemocnici z 88,79 na 90,94 FPS, v sesterně ze 79,30 na 88,39 FPS a v chodbě A kleslo z 83,67 na 81,54 FPS.

**Ledger 04** měl širší kontrolu zahrnující technický průchod 55 spisů s archivem, 10 000 nových zadání a dalších 400 výjezdů se zapojenou historií. Uvedené průchody jsou automatizované. Zkušenost nového hráče se teprve ověřuje. Na jediném měřeném notebooku nejsou stabilní minima 120 FPS pro všechny budovy potvrzena. Podrobnosti jsou v [kontrolním protokolu](docs/atlas-0.18/README.md).

<details>
<summary>Obsahuje řešení jednoho případu v kině</summary>

[Video 04 · průchod se zvukem od tabule po archiv](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/7db26d5d07879b176611135dcb36f7af72b08edf/pripad04.mp4) · 4 min 12 s, nácvik se známým řešením, záznam s pevným krokem.

</details>

## Zdroj a kontrola balíčku

[Zdroj hry 6e6fc47c6](https://github.com/Rhazux/3D-Horror-Game/tree/6e6fc47c6c7bbe1ce2165d2b21e224f9658f796f) · [Kontrolní součty všech souborů](CURRENT.json) · [Příprava Windows exportu](wiki/technika/export-a-synchronizace.md) · [Předchozí verze](HISTORIE.md)

Godot 4.7.2 otevře `src/project.godot`. F5 spustí služebnu, vývojový náhled je v `src/tests/field_review_018.tscn`. Vývojové testy používej v odděleném profilu. Pro distribuční EXE je potřeba [vlastní šablona](tools/engine/README.md).

Windows ZIP má SHA-256 `dd842706eb5f6ac4823b25f444edd887a45d193a5a7289dd4d78ce40a3057977`. GitHub může změnit obal archivů. Porovnej také rozbalené soubory příkazem `python tools/verify_distribution.py C:/cesta/hra.zip --self-test`.

[Licence](LICENSE) · [Zdroje a oznámení](docs/distribution/THIRD_PARTY.txt) · [Podmínky dalšího vydání](STEAM_READINESS.md)
