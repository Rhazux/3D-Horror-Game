# Poslechová trasa a obrazové záznamy

## Aktuální záznamy • Ledger 04

[Krátká ukázka bez řešení](adresy04.mp4) · [Celý případ včetně řešení](pripad04.mp4) · [Odběry vedle sebe](odbery.md)

Průchod v N215-AF7BQ-A začíná ve služebně. Přes mapu a nálezy přejde na začátku čtvrté minuty do deníku. V čase 3:11 jsou vidět zdroje pro první odpověď, v 3:15 pro druhou. Ve 3:58 se zobrazí výsledek, ve 4:04 archiv. Záznam je bez střihu. Ve zkušební kopii Windows exportu s vlastním datovým adresářem ovládá hru připravená posloupnost vstupů. Zpětné otevření ukázalo obě odpovědi jako podložené. V krátké ukázce jsou čtyři výjezdy sestříhány za sebou.

| Video 04 | Snímky | Délka | Průměr / špička |
| --- | ---: | ---: | ---: |
| [Čtyři adresy](adresy04.mp4) | 1428 | 47,60 s | -35,4 / -15,0 dBFS |
| [Případ v kině](pripad04.mp4) | 7558 | 251,93 s | -33,3 / -8,0 dBFS |

Pevný záznam Godotu 30 FPS, H.264, 1280 × 720, zvuk hry v AAC stereo. Proběhlo dekódování celých souborů a kontrola vybraných záběrů. Ve zvukové ukázce průchodu mezi 38. a 42. sekundou jsou slyšet tlumené kroky nad tichým pozadím. Nezávislý poslech na reproduktorech a na sluchátkách chybí. Samostatný sestřih odběrů je němý a používá krok 60 FPS. Frekvence při hraní se vyhodnocuje zvlášť.

[Kontrola krátkého videa](data/checks/shortK.txt.gz) · [Kontrola celého případu](data/checks/filmK.txt.gz) · [Přesné události a řešení](data/spoilers/final04/movieK.txt.gz)

## Dřívější záznamy • Ledger 03

[Čtyři výjezdy bez řešení](adresy03.mp4) · [Průchod obsahující řešení a archiv](pripad03.mp4). Verze pro Windows stažená z GitHubu, vlastní šablona Godotu. Jeden průchod kinem od vstupu do služby, bez střihu. Nacvičená trasa a připravené herní vstupy v oddělené kopii, včetně přiřazení pramenů ke dvěma odpovědím. Krátký střih zahrnuje úvod každého místa, pohyb rukou a spis pod J. První kroky v kině a na poště jsou hodně tmavé.

| Video 03 | Snímky | Délka | Průměr / špička |
| --- | --- | --- | --- |
| Čtyři adresy | 1 428 | 47,60 s | −35,6 / −16,5 dBFS |
| Případ v kině | 7 556 | 251,87 s | −33,0 / −9,9 dBFS |

U obou proběhlo dekódování obrazu a zvuku, výběrová kontrola obrazu a u průchodu také poslech úseku 38–42 s. Obě videa mají 1280 × 720, pevný krok 30 FPS a zvuk hry ve stereu. Nepoužívejte je jako test výkonu nebo lidský test poslechu.

## Srovnávací záznamy • Ledger 02

Záznamy používají zpětně stažený obsah Windows 0.18-dev Ledger 02. Do hry vstupuje testovací ovladač jen v oddělené pracovní složce. V distribučním ZIPu není. Oba hlavní filmy jsou z interního záznamu Godotu s pevným krokem a zvukem hry. Jejich rychlost nevyjadřuje výkon počítače.

| Záznam | Délka | Zvuk | Průměr / špička |
| --- | --- | --- | --- |
| [Čtyři adresy](adresy.mp4) | 47,60 s | sestřih 4 × výjezd, 30 fps | −35,5 / −15,9 dBFS |
| [Případ s řešením](pripad.mp4) | 251,93 s | jeden průchod, 7 558 snímků, 30 fps | −33,1 / −8,6 dBFS |
| [Dveře 104](room104.flac) | 40,13 s | bezeztrátová stopa z 60fps záznamu | −30,2 / −9,7 dBFS |

Údaje z FFmpeg volumedetect platí pro digitální signál. Odstup od nuly není měřítkem srozumitelnosti. Vzorek u pokoje 104 jsem zkontroloval ve čtyřech návazných úsecích převedených na mono 16 kHz. Tato kontrola obsahu nezachovává směrovost. Ve filmu jsem posuzoval i úsek od 31. do 41. sekundy a závěrečných dvacet sekund.

## Co hledat při přehrávání

- 00:00–00:12,7. Jemný podklad a ostré krátké cvaknutí, následované nízkým taženým zvukem a kroky. Všímejte si přechodu mezi ruchem a tichem.
- 00:12,7–00:28,1. Hráč projde u pokoje 104 tam a zpátky. V tichém podkladu jsou zřetelné kroky, vyšší vrznutí a závěrečný tupý dopad. Druhé vrznutí kolem 26. sekundy vystupuje nad podklad. Na skutečných sluchátkách ověřit, zda není únavné.
- Od 00:28,1 proběhne výměna nástrojů. Okolo 00:34,7 je krátký zvuk závěrky. V 00:37,25 začíná úkon J, na konci je slyšitelná změna podkladu. Žádné zesílení podle normalizovaného videa nebylo převzato do hry.
- V delším filmu při odevzdání výrazně ustoupí ruch místnosti. Následuje znělka výsledku a po kliknutí nový ruch služebny. Přechod do ticha je podstatně výraznější než rozdíl mezi sousedními místnostmi.

Dokončený mix interpoluje parametry dozvuku mezi místnostmi. Tato stopa ověřuje konkrétní situaci. Neověřuje automaticky každou náhodnou událost, bezchybnou smyčku každého podkladu nebo shodu všech titulků. Poslech člověkem na reproduktorech a na sluchátkách dosud neproběhl.

### Protokol budoucího poslechu

| Zařízení | Soubor | Od min:s,ms | Do min:s,ms | Co bylo nejasné nebo přehlušené | Směr / vzdálenost |
| --- | --- | --- | --- | --- | --- |
| | | | | | |
| | | | | | |
| | | | | | |
