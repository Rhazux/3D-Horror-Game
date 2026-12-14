# Odložené spisy · Shelved Files

**0.18-dev Ledger 04** · vývojové sestavení pro Windows x64

[**Stáhnout hru pro Windows x64**](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/880505adc43cc78646717b8316d7ee9658529d70) · [Galerie před a po](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/4ecadf0530bb731fff60c17a4b8aeb262cc86621) · [Čtyři adresy za 48 sekund](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/4ecadf0530bb731fff60c17a4b8aeb262cc86621/adresy04.mp4)

Rozbal celý ZIP a ve vzniklé složce spusť `Odlozene-spisy.exe`. Ve služebně stiskni **Space**, na korku vyber fotografii a na vedlejší tabuli **Beginner → Depart**. Hra je v angličtině. V nabídce pod **Esc** uvidíš `0.18-dev · Ledger 04`.

[První případ](wiki/hra/navod-pro-hrace.md) · [Změny a omezení](wiki/vyvoj/stav-0-18.md) · [Měření](docs/atlas-0.18/vykon04.md) · [Vývojový deník](wiki/vyvoj/denik-vyvoje.md)

![Služebna s archivem vlevo a tabulemi výjezdu v čele](docs/atlas-0.18/images/panels03/01-spawn.jpg)

**Nově v 04** se zápěstí při dotyku se stopou dopočítá jednou. [Odběry před změnou a po ní, 60 FPS](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/4ecadf0530bb731fff60c17a4b8aeb262cc86621/odbery.mp4) · [Dráha ruky po snímcích](docs/atlas-0.18/odbery.md)

Na výdejně vpravo uvidíš svých šest nástrojů v pořadí kláves 1 až 6. Na tabuli adres vyber snímek, na druhé si ověř, co už vyšetřovatelé vědí. Označený výběr poznáš i podle razítka.

| Výbava na služebně | Výběr adresy |
| --- | --- |
| ![Svítilna, tampon, štětec, fotoaparát, pinzeta a páska](docs/atlas-0.18/images/panels03/stock.jpg) | ![Nové tisky ze čtyř adres](docs/atlas-0.18/images/panels03/02-board.jpg) |

[Změna od minulé verze](docs/atlas-0.18/sluzebna.md) · [Podmínky výjezdu](docs/atlas-0.18/images/panels03/02-order.jpg)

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

Technický průchod 55 spisů s archivem, 10 000 nových zadání a dalších 400 výjezdů se zapojenou historií. Uvedené průchody jsou automatizované. Zkušenost nového hráče se teprve ověřuje. Na jediném měřeném notebooku nejsou stabilní minima 120 FPS pro všechny budovy potvrzena. Podrobnosti jsou v [kontrolním protokolu](docs/atlas-0.18/README.md).

<details>
<summary>Obsahuje řešení jednoho případu v kině</summary>

[Celý průchod se zvukem od tabule po archiv](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/4ecadf0530bb731fff60c17a4b8aeb262cc86621/pripad04.mp4) · 4 min 12 s, nácvik se známým řešením, záznam s pevným krokem.

</details>

## Zdroj a kontrola balíčku

[Zdroj hry 50f49733d](https://github.com/Rhazux/3D-Horror-Game/tree/50f49733d9414fccfa9394ecde5492bdb4bf21ac) · [Kontrolní součty všech souborů](CURRENT.json) · [Příprava Windows exportu](wiki/technika/export-a-synchronizace.md) · [Předchozí verze](HISTORIE.md)

Godot 4.7.2 otevře `src/project.godot`. F5 spustí služebnu, vývojový náhled je v `src/tests/field_review_018.tscn`. Vývojové testy používej v odděleném profilu. Pro distribuční EXE je potřeba [vlastní šablona](tools/engine/README.md).

Windows ZIP má SHA-256 `be93b886713b7705d4f3da9501e7cd6319ff04234179a00ab7d3db03a02edb77`. GitHub může změnit obal archivů. Porovnej také rozbalené soubory příkazem `python tools/verify_distribution.py C:/cesta/hra.zip --self-test`.

[Licence](LICENSE) · [Zdroje a oznámení](docs/distribution/THIRD_PARTY.txt) · [Podmínky dalšího vydání](STEAM_READINESS.md)
