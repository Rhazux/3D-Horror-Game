# Odložené spisy · Shelved Files

**0.18-dev Ledger 05 · High R2.1** · vývojové sestavení pro Windows x64

[**Stáhnout hru pro Windows x64**](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/660812740757d0ba120479968f05a60bb044cc22) · [Galerie před a po](https://codeload.github.com/Rhazux/3D-Horror-Game/zip/9ef513f9099fa860cb7d4859deb59b831ebfb3c7) · [Čtyři adresy za 48 sekund · video 04](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/9ef513f9099fa860cb7d4859deb59b831ebfb3c7/adresy04.mp4)

Rozbal celý ZIP a ve vzniklé složce spusť `Odlozene-spisy.exe`. Ve služebně stiskni **Space**, na korku vyber fotografii a na vedlejší tabuli **Beginner → Depart**. Hra je v angličtině. V nabídce pod **Esc** uvidíš `0.18-dev · Ledger 05`.

[První případ](wiki/hra/navod-pro-hrace.md) · [Změny a omezení](wiki/vyvoj/stav-0-18-r2.md) · [Měření](docs/atlas-0.18/high-r2/README.md) · [Vývojový deník](wiki/vyvoj/denik-vyvoje.md)

![Služebna s archivem vlevo a tabulemi výjezdu v čele](docs/atlas-0.18/images/panels03/01-spawn.jpg)

**High R2.1** zachovává nativní 1080p, MSAA 4×, odrazy, mlhu i měkkost stínů. V chodbě A se průměr změnil z 113,8 na 130,3 FPS a 1% low z 88,7 na 95,3 FPS. Při otočce za běhu dosahuje 1% low 95,2 FPS. Stabilních 120–144 FPS se v nemocnici dosáhnout nepodařilo.

[24 pohledů a graf propadů](docs/atlas-0.18/high-r2/index.html) · [Časy snímků na čtyřech mapách](docs/atlas-0.18/high-r2/README.md)

**Od verze 04** se zápěstí při dotyku se stopou dopočítá jednou. [Odběry před změnou a po ní, 60 FPS](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/9ef513f9099fa860cb7d4859deb59b831ebfb3c7/odbery.mp4) · [Dráha ruky po snímcích](docs/atlas-0.18/odbery.md)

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

Obě verze prošly na RTX 4060 Laptop třikrát stejnou trasu na každé mapě při 1920 × 1080 High. V dalších třech dvojicích jízd jsme přímo vystřídali obě verze v nemocnici. Zvlášť proběhlo srovnání 24 dvojic záběrů. Po stažení prošla kontrola všech 23 souborů, čtyři automatická vyšetřování s výsledkem 2/2 a archivem, snímek za pohybu, ukládání a zavření při zápisu fotky.

V kapli ve stejném úseku první interakce kleslo maximum ze tří jízd z 27,616 / 25,678 / 18,931 ms v meziverzi R2 na 8,368 / 6,611 / 6,740 ms v R2.1. V první jízdě R2.1 se jinde při chůzi objevil snímek 48,308 ms. Zůstal ve výsledcích.

**Ledger 04** měl širší kontrolu zahrnující technický průchod 55 spisů s archivem, 10 000 nových zadání a dalších 400 výjezdů se zapojenou historií. Uvedené průchody jsou automatizované. Zkušenost nového hráče se teprve ověřuje. Na jediném měřeném notebooku nejsou stabilní minima 120 FPS pro všechny budovy potvrzena. Podrobnosti jsou v [kontrolním protokolu](docs/atlas-0.18/README.md).

<details>
<summary>Obsahuje řešení jednoho případu v kině</summary>

[Video 04 · průchod se zvukem od tabule po archiv](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/9ef513f9099fa860cb7d4859deb59b831ebfb3c7/pripad04.mp4) · 4 min 12 s, nácvik se známým řešením, záznam s pevným krokem.

</details>

## Zdroj a kontrola balíčku

[Zdroj vykreslování a062a5577](https://github.com/Rhazux/3D-Horror-Game/tree/a062a5577148c0c5927e48ba894f9da1f918eea3) · [Kontrolní součty všech souborů](CURRENT.json) · [Příprava Windows exportu](wiki/technika/export-a-synchronizace.md) · [Předchozí verze](HISTORIE.md)

Godot 4.7.2 otevře `src/project.godot`. F5 spustí služebnu, vývojový náhled je v `src/tests/field_review_018.tscn`. Vývojové testy používej v odděleném profilu. Pro distribuční EXE je potřeba [vlastní šablona](tools/engine/README.md).

Windows ZIP má SHA-256 `1c2994d30d168382fe8633390dded55df44e10f706f68b6e5a4827b8c34f613c`. GitHub může změnit obal archivů. Porovnej také rozbalené soubory příkazem `python tools/verify_distribution.py C:/cesta/hra.zip --self-test`.

[Licence](LICENSE) · [Zdroje a oznámení](docs/distribution/THIRD_PARTY.txt) · [Podmínky dalšího vydání](STEAM_READINESS.md)
