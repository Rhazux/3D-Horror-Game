# Shelved Files · Fieldwork

Herní revize `7658e14352c9bfa1880396819046280591626c5c`, větev `development/shelved-files-fieldwork`. Výchozí distribuovaná verze byla 77f62e2, navazující testy a wiki 24221be. První hraní doporučujeme na SF2-22-00000 nebo SF2-32-00000.

Podkladem byl celý soukromý balík se 14 referencemi a osmi původními herními snímky. V porovnání jsou použité snímky z projektu. Herní modely, úchopy, texty a dobové podklady vznikly ve zdrojovém projektu. Soukromé reference zůstaly mimo export a veřejný repozitář.

## Hratelné kroky

| Revize | Co v ní lze udělat |
|---|---|
| ca7baa5 | Prozkoumat pět adres, porovnat zdroje, odevzdat vlastní výsledek a číst svůj pokus v archivu. SF2 dovoluje u kaple a pošty alternativní nezávislé doklady. |
| 9ad51a5 | Posvítit z čočky, ustoupit rukou u zdi a výslovně uzavřít označený vzorek. |
| 588087b | Pozorovat horní dveřní kování ze sedadla s volným středem obrazu a přímo přečíst datum na rubu pod rozšířeným kuželem. |
| 1ad5bfd | Sáhnout po stopě u podlahy, na nakloněné podložce, horní polici či přední hraně zásuvky. Po přepnutí z aplikace se uvolní držený vstup. |
| e159630 | Podepřít vzorek druhou rukou, vložit a vyjmout kazetu, otevřít kufr, vložit originály do osvětleného rámu a načíst vybraná políčka i registraci z uloženého pokusu. |
| 7658e14 | Ukázat při práci právě dva úchopy i během opakovaného tažení myší a nasvítit oba namontované originály. |

## Windows export

Použité nástroje jsou Godot 4.7.2 stable pro Windows x64, odpovídající oficiální Windows release template a Blender 5.3.0. Upravitelné generátory pracovních stolů a svítilny jsou v `tools/shelved`. Běžný export obsahuje jejich importované GLB. Při novém importu nejprve nech editor dokončit převod zdrojových assetů.

```powershell
New-Item -ItemType Directory -Force build | Out-Null
$exportPck = Join-Path (Resolve-Path build) "Shelved-Files.pck"
godot --headless --path src --editor --import
godot --headless --path src --export-pack "Windows Desktop" $exportPck
```

Výstupní adresář se vytvoří před exportem. Pro tento ZIP byl vedle PCK přesně zachován ověřený `Shelved-Files.exe` z předaného oficiálního release runtime, SHA-256 `d34d36f3be1a6c49c56525ae86469b92e4f417ddf0b43cf00dd80c385c4b0562`. Při standardním exportu s nainstalovanými šablonami lze použít také `--export-release "Windows Desktop"` s cílovým EXE. Přidej distribuční texty, licence a manifest otisků EXE/PCK. Přejímka pracuje s obsahem znovu rozbaleného ZIPu.

## Stejné zkoušky na dalším počítači

Jednotlivý průchod potřebuje novou pojmenovanou kopii profilu a testovací skript z téže revize. V následujícím příkladu má `--site` rozsah 0–4 a `--level` 0–3. Bez `--one` test prochází všech dvacet kombinací průběžně v jednom profilu. Pro izolovanou matici spusť každý pár v novém procesu. Externí skript používá normální herní scény a fyzické interakce, vedle toho existují samostatné systémové vstupy a nativní zkoušky z EXE.

```powershell
godot --headless --fixed-fps 120 --main-pack build/Shelved-Files.pck --script src/tests/district_walk.gd -- --profil=qa-22 --one --fieldwork --site=1 --level=1 --seed=0
godot --headless --fixed-fps 120 --main-pack build/Shelved-Files.pck --script src/tests/fieldwork_workbench.gd -- --profil=qa-tools
```

Kód z tabulky přejímky určuje seed posledními pěti číslicemi. Pro zopakování právě celé zveřejněné matice lze použít následující smyčku. Zvol nový základ jména profilu pro každý běh.

```powershell
$runId = Get-Date -Format yyyyMMdd-HHmmss
foreach ($site in 0..4) {
    foreach ($level in 0..3) {
        $seed = $site * 200 + $level * 37
        godot --headless --fixed-fps 120 --main-pack build/Shelved-Files.pck --script src/tests/district_walk.gd -- "--profil=matrix-$runId-$site-$level" --one --fieldwork "--site=$site" "--level=$level" "--seed=$seed"
        if ($LASTEXITCODE -ne 0) { throw "Přerušená kombinace $site / $level" }
    }
}
```

Stav s chybným jménem a nepřiloženým dokladem lze reprodukovat skriptem `src/tests/fieldwork_verdicts.gd`. Skript `src/tests/field_focus_aim.gd` zkouší paprsek přes nízkou zásuvku, horní polici, šikmou stopu a vzorek u podlahy při FOV 60° a 95°. Samostatný grafický běh používá dvě skutečná okna Windows.

[Přejímka a migrace](../technika/fieldwork-prejimka.md) · [Měření obou verzí](../technika/fieldwork-vykon.md) · [Fyzická dedukce a archiv](../systemy/fieldwork.md) · [Galerie](../grafika-a-zvuk/fieldwork.md)
