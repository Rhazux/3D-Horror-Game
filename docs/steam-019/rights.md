# Původ souborů a pracovní Content Survey

## 0.19-dev Field 09 · 18. 12. 2026

Soupis obsahuje 645 zdrojů, z toho 629 se podařilo spojit s PCK a 16 nemá přímou vazbu. Proti Ledger 05 R5 přibylo 76 položek. Šest modelů a šest jejich dokumentačních snímků této etapy vzniklo v Blenderu. Hlasy, portréty a odvozeniny včetně unit16/directory.png vyžadují kontrolu před distribucí. [Protokol](../../wiki/vyvoj/overeni-field09.md)

## 0.19-dev Field 08 · 17. 12. 2026

Soupis obsahuje 633 položek zdrojů. U 617 je vazba na PCK, u 16 přímý odkaz chybí. Oproti Ledger 05 R5 je 64 nových. Šest vlastních modelů a šest jejich dokumentačních snímků vzniklo v Blenderu 5.3 bez cizích fotografií. Před distribucí zbývá prověřit zejména hlasy, portréty a odvozeniny včetně unit16/directory.png. [Protokol](../../wiki/vyvoj/overeni-field08.md)

## 0.19-dev Field 07 · 17. 12. 2026

Soukromý soupis obsahuje 621 zdrojů, 605 s vazbou na balíček a 16 bez přímého spojení. Proti základu R5 přibylo 52 položek. Nutná ruční kontrola odvozenin včetně unit16/directory.png, portrétů a všech pracovních hlasů. Výsledek technické kontroly nenahrazuje souhlas s komerčním užitím. [Stav](../../STEAM_READINESS.md).

## 0.19-dev Field 06 · 17. 12. 2026

Místní register.py porovnal 621 zdrojových položek s 569 ve verzi R5. Z toho je 52 nových. U 605 lze spojit cestu s daty balíčku, u 16 přímá vazba chybí. Kontrola názvu souboru neschvaluje odvozené dílo. Ručně ověř i původ grafiky unit16/directory.png, nahrávek, tváří a licencí nástrojů. Soupis a zvukové pracovní podklady zůstávají neveřejné.

## 0.19-dev Field 04 · 16. 12. 2026

**Zkušební syntetická angličtina je soukromá.** Použité modelové podklady jsou [Kokoro-82M](https://huggingface.co/hexgrad/Kokoro-82M) a [soubory ONNX v1.0](https://github.com/thewh1teagle/kokoro-onnx/releases/tag/model-files-v1.0). Jedenáct hlasových voleb, 66 replik, 12 scén a dovětek. Pro distribuci doložit oprávnění k modelu, hlasovým datům, výstupům i jednotlivým portrétům. Zahrnout předem generovaný obsah do interního přehledu pro Content Survey. Hra nepoužívá síťové generování hlasů.

[Souhrn registru](inventory.json) uvádí 597 zdrojů, 581 přiřazení a 16 položek bez přímého spojení. Zkontrolovat zvlášť `unit16/directory.png`, odvozeniny, zvuky, písma a vlastní šablonu. Všechny položky ve vlastním neveřejném registru mají sloužit ke kontrole původu, pouhá technická shoda neuděluje oprávnění.

<!-- history -->

## Historie · před Field 04

Kontrola zdrojů a distribučních dat 16. 12. 2026. **Komerční přejímka je otevřená.** Tento protokol navazuje na [evidenci 0.18](../atlas-0.18/puvod.md) a [doklady o vytvoření nového korku a náhledů](../atlas-0.19/origin.md). Potvrzuje obsah kontejneru podle dat. K oprávnění vydat podklad vyžaduje samostatný doklad.

## Field 03 · 16. 12. 2026

Ověřený seznam zahrnuje i patch upravené šablony pro neprůhledné povrchy. Zkontrolovat ho spolu s oznámeními a dostupností odpovídajících zdrojových kódů. Pro pracovní odpověď k předem vytvořenému obsahu zohlednit nové anglické dopisy, reakce, vysvětlivky, texty rozhraní a návrhy obchodu připravené s pomocí AI. Vizuální materiály včetně původních portrétů a nového návrhu obchodní grafiky vyžadují kontrolu původu a rozsahu použití. Přímý zvuk ve videu vyžaduje kontrolu i pro propagaci. Vlastník před podáním ověří každý záznam v [aktuálním dotazníku](https://partner.steamgames.com/doc/gettingstarted/contentsurvey).

## Místní registr

[Strojový výsledek](inventory.json) uvádí SHA-256 kontrolovaného PCK, počty a identifikaci sledovaných podkladů. Vstupem je všech 569 řádků [registru 0.18](../atlas-0.18/data/provenance.csv), soubory v `src/assets`, dosavadní R5 a samostatná složka kandidáta. Při změně PCK, EXE, licencí, médií či assetů registr zopakovat. Z kořene repozitáře například

```powershell
python -B docs/steam-019/register.py "$candidate" "$r5" "$qa/registry" --marketing "$media"
```

Složka registru musí být nová a soukromá. Volbu `--marketing` použít jen nad připravenou čistou složkou médií. Bez ní zůstane soupis obchodní grafiky a videí neověřený. `source_register.csv` uvádí jednotlivé cesty, SHA-256, původní skupinu, známou licenci nebo rovnou poznámku k ověření a aktivní importy z PCK. `private.json` obsahuje SHA-256 všech souborů distribuce, všech položek PCK a případně médií. Soukromě k nim připojit originál smlouvy, souhlas přispěvatele, doklad získání a verzi podmínek platnou při získání včetně samostatného rozsahu pro úpravy, zdroj, hru a propagaci.

## Rozsah této kontroly

| Co lze doložit | Co je třeba doplnit před komerčním vydáním |
| --- | --- |
| Registr spojuje 555 z 571 podkladů přímo s kontrolovaným PCK. Z 16 bez přímé vazby jde o tři licenční texty fontů a 13 starých obrázků. | Ověřit skutečný obsah samostatných oznámení ve výsledné složce. Vyžádat doklady k souborům se skupinovým původem, zejména k vizuálním podkladům uvnitř modelů a snímků. |
| Výrobní skripty popisují dvě nové textury. Staré přímé binární importy nebyly v kontrolovaném PCK nalezeny. | Technická náhrada v novém produktu neřeší práva ke zdrojům, veřejným starším sestavením ani případným změněným odvozeninám. Zaznamenat rozhodnutí vlastníka ke každé položce zvlášť. |
| Portréty a text vytvořený s pomocí generativního nástroje mají pracovní záznam do dotazníku. | Archivovat dostupné původní doklady mimo veřejnou větev. Prověřit právo užití, podobu fiktivních osob, obsah překladů a poslední verzi dotazníku. |
| U marketingu je ve strojovém protokolu `marketing_files: 24` pro pracovní složku. | Chybí kontrola finálních kapslí, loga, obrázků knihovny, herního traileru a zdrojové licence každé složky včetně zvuku. Místní ukázky ze zkoušek nelze automaticky převzít jako schválenou propagaci. |

Pro tento soupis platí pouze přesný otisk uvedený v [protokolu](inventory.json). Po každém dalším exportu je třeba znovu provázat zdroje, soubory v PCK, konečnou distribuční složku a marketing. Překonání jedné technické kontroly neuzavírá další položky [seznamu pro vydání](../../STEAM_READINESS.md).

## Třináct otevřených podkladů

Technická zkouška podle názvu zkontrolovala zdroj, přímou položku, metadata importu i skutečné binární cíle popsané v PCK. Navíc porovnala SHA-256 každé položky nového PCK se starými zdroji a všemi jejich dostupnými přímými importy z R5. R5 obsahoval 11 přímých importů a jejich 11 popisů. Kandidát v přiloženém protokolu nemá žádnou z těchto přímých vazeb ani shodnou datovou položku.

| Skupina | R5 | Kontrolovaný kandidát |
| --- | --- | --- |
| `field_grips.png`, `workstation_ls3.png` | Oba mimo | Oba mimo |
| `county_survey.svg`, `sorting_pigeonholes.jpg` | Oba v PCK | Oba mimo |
| `office_cork.jpg` | V PCK | Nahrazen procedurálním `pressed_cork.webp` |
| `camera.png`, `lift_tape.png`, `print.png`, `sample.png`, `torch.png`, `tweezers.png` | V PCK | Náhledy z modelů v `skin_plates.png` |
| `rail.png`, `tray_stock.png` | V PCK | Oba mimo |

**Těchto 13 původních zdrojů je nadále v historii a ve zdrojovém stromu.** Vlastník musí dohledat oprávnění k jejich dosavadní veřejné distribuci nebo rozhodnout o nápravě. Porovnání otisků nezachytí upravený výřez, překreslenou vrstvu, jinak komprimované pixely, zapečení v modelu ani starší screenshot ve hře či marketingu. Vizuálně prověřit zejména výtisky adres, archivní snímky inventáře, starší plakáty a kryty přístrojů. Tyto kontroly nejsou uzavřené.

## Oznámení a zbývající doklady

- [MakeHuman](https://github.com/makehumancommunity/makehuman/blob/master/LICENSE.md) rozlišuje kód a dodané modelové podklady. Pro tuto hru jsou evidovány síť, kostra a váhy pod CC0 1.0. Samostatný [balíček Mindfront](https://static.makehumancommunity.org/assets/assetpacks/skins02.html) uvádí pro Aksel CC0. [Výrobní záznam](../../assets-raw/blender/field_hand.md) identifikuje commit, šest vstupních otisků, převod souřadnic, úpravu vážení a výřezy tří map pro ruku a zápěstí. Registr navazuje pěti RES pro úchopy. Znovu porovnat s původními vstupy před vydáním zdrojových dat.
- U [Poly Haven](https://polyhaven.com/license) je CC0 deklarováno pro samotné materiály. Zkontrolovat seznam devíti použitých povrchů v [THIRD_PARTY](../distribution/THIRD_PARTY.txt). Nepřenášet toto oprávnění na fotografie webu či reference třetích stran.
- [Zvukový soupis](../../tools/SOUND-SOURCES.md) uvádí původ, vstupní hashe, úpravy a konkrétní záznamy CC0 včetně šeptání. Původní oznámení uvádí tři hudební stopy ze zvukového skriptu. Kvalifikovat každý výstup včetně `foley_voice1–4`, ambiencí a nahrávek proti projektu a původním zvukům. Skupinový popis pro 156 položek neprokazuje původ každého vzorku.
- Porovnat přiloženou složku Licence a identitu binárního enginu s [výrobním postupem](../../tools/engine/README.md). Zachovat [Godot MIT a oznámení komponent](https://godotengine.org/license/), příslušné úpravy, Anton, Crimson Text a Liberation Sans a Mono pod SIL OFL 1.1, odlišnou licenci Liberation Sans Narrow včetně fontové výjimky a GUST pro TeX Gyre Cursor. Odděleně ověřit každý přibalený plugin, jeho součásti a případné povinnosti pro zdrojové soubory.
- U 292 položek klasifikovaných v předchozí evidenci jen skupinově jako projektové vyžádat doklady přispěvatelů. Týká se i materiálů v modelu, fotografií v dokumentech, přebalů knih a štítků. Obchodní materiály a trailer vyžadují navíc vlastní kontrolu použitých vrstev a zvuku. Do té doby nelze potvrdit úplný komerční řetězec.

## [Content Survey](https://partner.steamgames.com/doc/gettingstarted/contentsurvey) • pracovní odpovědi v angličtině

**Mature content.** The player investigates past deaths in dark, abandoned buildings. Reports and records describe assaults and fatal injuries. Blood traces may be visible on objects or floors and can be examined as evidence. Sudden sounds, changes in lighting, lightning and flickering fixtures may cause distress. Review each location, old playable cases and any optional scenes for intensity, frequency and additional subject matter before rating.

**Pre-generated content.** The game includes a sheet of fictional portraits produced with an OpenAI tool. Generative tools also assisted with development of player-facing text, including investigation material and interface copy. Cases draw on prepared records, descriptions and templates. Confirm the full scope of artwork, narrative, localization, voice and sound with the original contributors before submitting the form.

**Live generation.** The observed case generator selects and combines records using local rules and a case seed. It does not request content from a live AI service. Verify this again against the shipping configuration and all plug-ins.

V obou kontrolovaných balíčcích je skutečně vložen import `unit16/directory.png`. [Starší výrobní poznámka](../../assets-raw/blender/unit16/NightDesk.md) a THIRD_PARTY jej spojují s OpenAI. U portrétů hledat originální relaci a rozhodné podmínky účtu. U zvuků je nutné rozlišit syntézu naprogramovanou ve skriptu, nahrávku a generativní model. Z technických soupisů nelze odvodit úplné negativní prohlášení o AI, lokalizaci ani právech hlasů. Vlastník doplní všechny odpovědi podle viditelného i skrytého obsahu a potvrdí jejich přesnost. Neposláno.
