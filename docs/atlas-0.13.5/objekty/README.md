# Zachování modelů a optimalizace objektů

Ve finálním exportu uchovává načtená scéna původní PackedScene každého použitého typu vybavení. Každý kus si ponechává vlastní uzel, transformaci, materiálová přepsání a kolizní těleso. Shodné rozměry pevných kolizních boxů sdílejí jeden BoxShape3D. Když scéna skončí, může Godot prostředky uvolnit.

## Výsledky

| Test v distribučních datech | 0.13.4 | 0.13.5 |
|---|---:|---:|
| Importované GLB modely | 102 | 102 |
| Sítě / povrchy / vrcholy | 127 / 475 / 311 034 | 127 / 475 / 311 034 |
| Kolizní tělesa u 160 kusů nábytku | 160 | 160 |
| Unikátní tvary těchto kolizí | 160 | 8 |
| Medián součtu časů vytvoření 160 kusů ve třech bězích | 101,919 ms | 29,931 ms |
| Zbývající testované tvary po zrušení scény | 0 | 0 |

U všech 102 GLB je shodný SHA-256 dat sítí a jejich kolizí (f32283a1b01c27d42a44d12f25fa1833d97c6c756849544ba3d3b74926eb3ee6). Kontrola zahrnovala úplná pole povrchů, tedy rovněž UV, normály, tangenty a indexy, pokud je autor vytvořil. Shodný byl otisk nastavení materiálů, názvů a rozměrů textur, stínů, GI a vrstev (1ec8ee8e2792dbfbfd555ae1d038fa484ebf89b0a13b0a043ca8f8b482cdc114). Měření konstrukce probíhalo bez grafického zařízení, mimo čas měření se zpracovávaly kontrolní součty. [Časy před](props-pred.txt) · [Časy po](props-po.txt) · [Všechny modely před](vsechny-modely-pred.txt) · [Všechny modely po](vsechny-modely-po.txt) · [Měřicí skript](../../../tools/latency/props_benchmark.gd)

## Vyřazené ruční instancování

Samostatný experiment kreslil 156 primitiv jako 10 MultiMesh skupin nebo jako samostatné původní sítě v téže zastavené scéně. V každém pohledu proběhla tři střídavá porovnání po 40 snímcích pro každou variantu ve 1080p High. Pořizování obrázků probíhalo mimo měřené úseky. V recepci vyšel medián času GPU 19,39 ms pro jednotlivé sítě a 25,26 ms pro skupiny. V chodbě 27,85 a 29,68 ms. U nemocničního vozíku 26,83 a 25,57 ms. Časy ovlivňovala souběžná GPU zátěž. Tato varianta byla z herní cesty odstraněna. [720 snímků měření](experiment/objects.csv) · [Porovnávací obrazy](experiment) · [Instancování ve Forward+ podle dokumentace Godotu](https://docs.godotengine.org/en/stable/tutorials/performance/optimizing_3d_performance.html)
