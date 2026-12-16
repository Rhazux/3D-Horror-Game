# Odložené spisy · původ grafiky a kontrola výstroje 0.19

Záznam ze zdrojové pracovní kopie nad `69d93ac3`. Windows, Godot 4.7.2, Forward+, Vulkan, RTX 4060 Laptop GPU. Test používá dočasnou kariéru. Snímky vznikly před finálním exportem.

## Výstroj a služebna

[Volba provedení, 1280 × 720](kit/shop-720.jpg) · [Karta úrovně, 1280 × 720](kit/card-720.jpg) · [Otevřený kufr, 1920 × 1080](kit/counter.jpg) · [Korek tabule, 1920 × 1080](kit/cork.jpg)

1. `assets-raw/graphics/desk_cork.gd` vytváří 1600 × 900 pixelů z buněčného šumu, zkreslení vláken, pórů a vpichů špendlíků. Pracuje pouze se zadanými semeny. Nevstupuje do něj žádná fotografie. Výstup `src/assets/ui/pressed_cork.webp` používají `unit_wall.gd`, `field_dispatch_board.gd` a `office_interior.gd`.
2. `src/tests/kit_plates.tscn` vykreslí 30 políček inventáře přímo z herní geometrie a materiálů. Výstup je `src/assets/ui/skin_plates.png`. Každý ze šesti sloupců patří jednomu slotu. Řádky odpovídají výchozímu provedení a čtyřem kolekcím. Oba nové importy mají mipmapy.
3. Přenosné přístroje AP-2 a LS-3 mají vlastní 3D náhledy. Herní modely včetně ruky a předmětů pocházejí ze stávajícího projektu. Přehled zdrojů ruky, textur a licencí je v [předchozí evidenci](../atlas-0.18/puvod.md). `kit_finish.gdshader` vrství materiály v lokálních souřadnicích dílů. `kit_finishes.gd` mění povrchy jen na vybrané instanci.
4. U `src/assets/unit16/directory.png` označuje [původní záznam](../../assets-raw/blender/unit16/NightDesk.md) dvacet portrétů za fiktivní osoby vytvořené nástrojem OpenAI pro hru. Používají se v `unit_wall.gd` a `case_journal.gd`. Jde o podklad pro přiznání použití AI. Původní relace, podmínky účtu a samostatná kontrola práv z těchto zdrojů doložené nejsou.
5. U starých `field_grips.png`, `workstation_ls3.png`, `sorting_pigeonholes.jpg`, `county_survey.svg`, osmi obrázků z `ui/field_kit` a `office_cork.jpg` zůstává původ podle předchozí evidence nedoložený. Nové zdroje je nevyžadují. Ponechat je mimo distribuční balíček a skutečný PCK ověřit odděleně.

## Opakování kontroly

Z kořene repozitáře s Godotem v PATH, pouze s prázdným lokálním adresářem určeným k testování. Testovací snímky vyžadují grafický režim. Druhý běh kanceláře používá bezpečný režim hry pro fyzické okno 1280 × 720. Kontakt modelů vyžaduje soubor CSV z repozitáře.

```powershell
$qa = Join-Path $env:TEMP ("spisy-kit-" + [guid]::NewGuid())
New-Item -ItemType Directory -Path $qa
godot --headless --script assets-raw/graphics/desk_cork.gd -- "--dest=$qa"
foreach ($test in "kit_plates","kit_check","kit_office","kit_models","kit_finishes") {
  godot --path src "res://tests/$test.tscn" -- "--data-dir=$qa" "--dest=$qa"
}
godot --path src res://tests/kit_office.tscn -- --safe-video --kit-720 "--data-dir=$qa" "--dest=$qa"
```

[Kontrola nákupu](kit/preview_c.log) prošla náhledy 8 × 4, potvrzení koupě, opakovaný požadavek bez druhé útraty, hromadné vybavení vlastněných kusů, návrat na výchozí vzhled, šest doplňků a zavření. [Služebna](kit/office2.log) a [720p](kit/office720c.log) prošly přes 14 vystavených kusů a tři cesty k obchodu pomocí přímých volání. Zůstatek na snímcích je testovací. Tyto kontroly nepokrývají samostatnou hru člověka ani plynulost při prvním použití na mapě.

## Modely a zdroje úchopů

[Registr jednotlivých položek](../atlas-0.18/data/models.csv) · [Log vykreslení](kit/models_final.log)

[001–036](kit/models-01.jpg) · [037–072](kit/models-02.jpg) · [073–108](kit/models-03.jpg) · [109–144](kit/models-04.jpg) · [145–180](kit/models-05.jpg) · [181–189](kit/models-06.jpg)

Godot načetl a samostatně vykreslil 184 GLB a 5 RES. Přehled používá jedno světelné prostředí, automatické rámování a u RES neutrální materiál. Rozměry mezi poli nejsou ve stejném měřítku. Interakční vzdálenosti, kolize a viditelnost ve scénách vyžadují samostatný průchod.

- 003–005 jsou tři blízké varianty lůžka. 047 a 058–061 ukazují zdrojové sítě ruky. Kontrolovat siluetu úchopu spolu s příslušným nástrojem.
- 025 má jednoduchou siluetu. Odkazy na `crucifix` jsou v `hospital_level.gd`, `details.gd` a `case_level.gd`. Samotný odkaz nedokazuje jeho viditelnost při konkrétním výjezdu.
- 057 načítá `events/ghost.gd` v historickém režimu. Hlavní scéna verze 0.19 je `records_office.tscn`. Zpět do současných případů se model nepřidával.
- 152–154 a 187–189 jsou dvě skupiny pásek s podobnou siluetou. 159–186 zahrnují novější provedení vybavení. Při další kontrole odlišit varianty umístěné skriptem od historických souborů.

## Viditelnost povrchů v ruce

[Čtyři nástroje v ruce](kit/finish1.jpg) · [Pinzeta, páska, AP-2, LS-3](kit/finish2.jpg) · [Vystavená výstroj](kit/cabinet.jpg) · [Pult před úpravou](kit/before.jpg) · [Pult po úpravě](kit/counter.jpg)

Každý řádek představuje jediný nástroj. Sloupce zleva odpovídají výchozímu provedení, Night Shift, County Rescue, Archive Brass a Blackwood. Jde o výřezy 3D náhledu při stejném světle. Ovládací prvky obchodu do výpočtu nevstupují.

V [prvním průchodu](kit/proof.log) se dvě provedení pinzety lišila pouze ve dvou vzorkovaných bodech. U tamponu jich bylo šest. Přidal jsem objímku mimo sterilní část, rozlišil povrch ramen pinzety a upravil horní hranu úchopu pásky. U AP-2 má rám variant detail mřížky reproduktoru mimo displej. Nová ikona každého kusu vychází opět ze stejné geometrie.

[Opakovaný test](kit/proof2.log) porovnal všech 80 dvojic. Na náhledu 352 × 248 kontroluje každý druhý pixel v obou osách, celkem 21 824 bodů. Započítá bod, pokud součet absolutních změn tří složek RGB přesáhne 0,16 při rozsahu 0–1. U pinzety se dvojice Brass / Blackwood liší ve 114 bodech a u tamponu v 95. Nejmenší rozdíl ze všech dvojic činí 77 bodů. Je to ochrana proti shodnému materiálu, nikoli lidské hodnocení při pohybu.

[Zkouška služebny po úpravě](kit/office4.log) zahrnula pult a skříň. Pouzdro teď leží na desce stolu a fotoaparát dosedá zadní stěnou do vložky. Levá plechovka obsahuje tři filmy místo tří otevřených plechovek poskládaných přes víka. V záběru zbývá zkontrolovat jemné odlesky ve všech polohách a pohyb prstů během skutečného odběru.
