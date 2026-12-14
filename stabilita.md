# Návraty do služebny a obnova vyšetřování

Ve 122. z 127 návratů dlouhé série se při souběhu několika grafických kontrol nehlásil aktivní přehrávač. Od dalšího návratu jsou opět dva. Z této sondy nelze zjistit délku ani slyšitelnost případného výpadku. Počet uzlů a prostředků ve služebně zůstal od 32. návratu stabilní. U delšího běhu se alokace VRAM mírně zvýšila. Tento jednorázový nárůst sám o sobě nedokazuje trvalý únik ani jeho absenci.

Windows x64, 0.18-dev Ledger 02, zdroj 537c249. Každá řada má vlastní adresář a jeden proces. Ovladač soak.gd střídá všech 16 variant V4. Po prohlídce tabulí a vložení spisu otevře jednotlivé stránky J, udělá fotografii, odevzdá rozpracovaný spis a vrátí se k dalšímu výjezdu. Počet uložených řádků archivu musí přesně odpovídat číslu návratu. Kroky zde obsluhuje skript. Nejde o nové vyřešené případy.

**cyclesY** · 32 návratů, 32 fotografií, čas 0 h 7 min 48.3 s, špička pracovní sady 3150.9 MiB. Od návratu č. 32 leží počet uzlů v rozmezí 1151 až 1151, zdroje 648 až 648, alokace VRAM 1648.82 až 1648.82 MiB. [Návraty](data/cyclesY.csv) · [Výstup](data/checks/cyclesY.txt.gz) · [Pracovní sada](data/checks/cyclesY-rss.csv.gz) · [GPU](data/checks/cyclesY-nvidia.csv.gz)

**soakY** · 127 návratů, 127 fotografií, čas 2 h 1 min 9.9 s, špička pracovní sady 3146.5 MiB. Od návratu č. 32 leží počet uzlů v rozmezí 1151 až 1151, zdroje 648 až 648, alokace VRAM 1648.57 až 1665.23 MiB. [Návraty](data/soakY.csv) · [Výstup](data/checks/soakY.txt.gz) · [Pracovní sada](data/checks/soakY-rss.csv.gz) · [GPU](data/checks/soakY-nvidia.csv.gz)

| Běh | Archiv | Uplynulo ms | Zvuky | Uzly | Zdroje | Viewporty | VRAM MiB | Textury MiB | RSS MiB |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| cyclesY | 0 | 1150 | 2 | 1180 | 461 | 3 | 728.13 | 578.02 | 2519.0 |
| cyclesY | 5 | 76647 | 2 | 1151 | 648 | 3 | 1648.41 | 1355.92 | 3053.8 |
| cyclesY | 16 | 233785 | 2 | 1151 | 648 | 3 | 1648.73 | 1355.92 | 3104.2 |
| cyclesY | 32 | 468276 | 2 | 1151 | 648 | 3 | 1648.82 | 1355.92 | — |
| soakY | 0 | 1162 | 2 | 1180 | 461 | 3 | 728.13 | 578.02 | 2467.7 |
| soakY | 5 | 77598 | 2 | 1151 | 647 | 3 | 1648.16 | 1355.92 | 3030.8 |
| soakY | 16 | 237859 | 2 | 1151 | 647 | 3 | 1648.48 | 1355.92 | 3043.3 |
| soakY | 32 | 469027 | 2 | 1151 | 648 | 3 | 1648.57 | 1355.92 | 2993.8 |
| soakY | 48 | 1542692 | 2 | 1151 | 648 | 3 | 1648.66 | 1355.92 | 2569.8 |
| soakY | 64 | 2716084 | 2 | 1151 | 648 | 3 | 1656.75 | 1355.92 | 1075.3 |
| soakY | 80 | 3793235 | 2 | 1151 | 648 | 3 | 1656.84 | 1355.92 | 1124.6 |
| soakY | 96 | 4916872 | 2 | 1151 | 648 | 3 | 1656.93 | 1355.92 | 1276.3 |
| soakY | 112 | 6042368 | 2 | 1151 | 648 | 3 | 1657.02 | 1355.92 | 1051.9 |
| soakY | 127 | 7269889 | 2 | 1151 | 648 | 3 | 1665.23 | 1355.92 | 976.8 |

V dlouhém běhu se po 32 rychlých cyklech přidává odstup mezi výjezdy, zásadní je skutečný uplynulý čas. V obou bězích je limit 36 FPS. Jde o kontrolu životního cyklu na Vulkanu. Během části dlouhé relace běžely samostatné procesy pro galerii a doplňkovou diagnostiku. Nemají přístup k těmto uloženým datům. Udávaný počet zvuků je počet současně hrajících uzlů s přiřazeným zdrojem ve služebně. VRAM a velikost textur hlásí renderer hry. Údaj o paměti z nvidia-smi patří celému systému.

Pracovní sada je medián půlsekundových odečtů Windows od příslušného návratu do dalšího, včetně načítání. Windows může část stránek odsunout z RAM. VRAM po prvním načtení dalších map a paměť pracovního adresáře mohou růst. Uvolnění části pracovní sady samo neprokazuje, že objekt zanikl. Počty při návratu odlišují jednorázové zahřátí od opakovaného přibývání položek ve stromu. Sledovaný interval nevylučuje únik v jiné trase nebo v nesledovaném fondu paměti.

## Uložit, ukončit, znovu načíst a uzavřít

Čtyři samostatné profily ze stažené distribuce. V každém první proces uložil kompletní návrh u východu a vrátil se do služebny. Druhý proces převzal stejné ID běhu, nálezy a přiřazení podkladů, provedl konečné odevzdání a zobrazil výsledek v archivu. Ovladač resume.gd porovnal zobrazení výsledku i pole archivu. Záznamy obsahují řešení.

- N115-AF3FC-A · [před ukončením](data/spoilers/N115-AF3FC-A-one.txt.gz) · [po restartu](data/spoilers/N115-AF3FC-A-two.txt.gz)
- N215-AF7BQ-A · [před ukončením](data/spoilers/N215-AF7BQ-A-one.txt.gz) · [po restartu](data/spoilers/N215-AF7BQ-A-two.txt.gz)
- N315-AFZVL-A · [před ukončením](data/spoilers/N315-AFZVL-A-one.txt.gz) · [po restartu](data/spoilers/N315-AFZVL-A-two.txt.gz)
- N415-AFUFG-A · [před ukončením](data/spoilers/N415-AFUFG-A-one.txt.gz) · [po restartu](data/spoilers/N415-AFUFG-A-two.txt.gz)

Samostatně proběhla [obnova z předchozího zápisu](data/checks/reloadY.txt.gz), uzavření při [ukládání fotografie](data/checks/shutterY.txt.gz) a záměrně poškozený testovací vstup kariéry. Přetrvávající diagnostické výjimky jsou v [mezích kontroly](meze.md). Ukládání se testovalo výhradně v oddělených datech.
