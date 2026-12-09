# Výkon Windows 0.13.5-dev

Stejný spis N112-6UUPW-A. Vulkan Forward+, RTX 4060 Laptop, skutečných 1920 × 1080, 3D 1,0, High, VSync vypnutý a FPS bez omezení. Notebook byl na síti, baterie 100 %, úspora baterie vypnutá a napájecí profil Silent. Na ploše běžely i další grafické aplikace včetně jiné hry. Frekvence a vytížení tedy kolísaly. Jednotlivé páry byly postupné, každý start použil nový proces a izolovaný profil. Cache ovladače a systému se mezi starty nemazaly.

## Chůze od recepce do chodby A

| Pár/verze | Snímky | FPS | p50 ms | p95 | p99 | max | >25 ms | >50 ms | GPU p50 ms | Volání p50 | Objekty p50 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 / 0.13.4 | 646 | 56.45 | 17.71 | 23.61 | 26.95 | 31.5 | 17 | 0 | 16.48 | 2594.5 | 4857.0 |
| 1 / 0.13.5 | 544 | 47.07 | 21.57 | 27.1 | 29.53 | 33.25 | 70 | 0 | 19.43 | 2545.0 | 4641.5 |
| 2 / 0.13.4 | 567 | 49.09 | 20.08 | 25.81 | 28.07 | 31.79 | 47 | 0 | 18.59 | 2600.0 | 4857.0 |
| 2 / 0.13.5 | 633 | 54.98 | 18.29 | 22.81 | 26.62 | 68.87 | 13 | 2 | 16.83 | 2608.0 | 4624.0 |
| 3 / 0.13.4 | 636 | 55.72 | 17.85 | 23.74 | 26.25 | 27.54 | 14 | 0 | 16.78 | 2542.0 | 4811.5 |
| 3 / 0.13.5 | 575 | 50.2 | 20.06 | 26.35 | 29.91 | 32.3 | 65 | 0 | 18.23 | 2601.0 | 4711.0 |

## Čas do obrazu a načtení

Interakce mají dva sloupce v každém poli, nejprve CPU obsluhy a poté dobu do prvního vykreslení v ms. Čas tabule zachycuje začátek přiblížení. Pohyb kamery trvá dalších přibližně 320 ms.

| Pár/verze | Tabule | Znovu | Kufr | Dokument | Znovu | Deník | Znovu | Dveře | Znovu | Služebna od spuštění ms | Mapa do úvodu ms |
|---|---|---|---|---|---|---|---|---|---|---:|---:|
| 1 / 0.13.4 | 17.701 / 29.501 | 13.417 / 17.751 | 10.05 / 15.894 | 12.697 / 21.045 | 10.487 / 18.438 | 12.77 / 23.085 | 11.5 / 21.964 | 4.318 / 16.786 | 0.131 / 15.628 | 2992 | 7817.748 |
| 1 / 0.13.5 | 1.503 / 6.452 | 1.711 / 5.45 | 10.532 / 18.206 | 14.863 / 22.276 | 6.461 / 20.251 | 6.097 / 21.226 | 5.364 / 19.59 | 0.12 / 18.071 | 0.113 / 16.777 | 3192 | 10322.97 |
| 2 / 0.13.4 | 19.704 / 35.026 | 12.879 / 17.637 | 12.319 / 18.111 | 15.347 / 24.232 | 10.033 / 16.524 | 8.859 / 17.913 | 10.268 / 17.989 | 3.041 / 15.575 | 0.14 / 10.17 | 3260 | 7807.0 |
| 2 / 0.13.5 | 1.788 / 4.799 | 1.71 / 5.212 | 12.815 / 21.676 | 13.891 / 21.674 | 6.646 / 17.209 | 6.527 / 19.236 | 6.59 / 21.901 | 0.112 / 20.361 | 0.111 / 16.029 | 3085 | 8001.619 |
| 3 / 0.13.4 | 13.917 / 24.941 | 12.788 / 17.575 | 7.363 / 12.568 | 16.975 / 26.826 | 9.129 / 20.892 | 9.992 / 21.716 | 10.003 / 16.796 | 1.434 / 19.029 | 0.11 / 18.053 | 2921 | 8020.559 |
| 3 / 0.13.5 | 2.025 / 4.115 | 1.745 / 5.301 | 9.667 / 17.339 | 14.151 / 23.414 | 6.293 / 20.618 | 5.528 / 22.095 | 5.182 / 20.686 | 0.107 / 20.308 | 0.109 / 19.297 | 2756 | 7575.436 |

## Fáze

| Pár/verze | Fáze | FPS | p50 | p95 | p99 | max ms | >25 | >50 |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 1 / 0.13.4 | office | 137.66 | 6.48 | 8.7 | 15.89 | 117.72 | 1 | 1 |
| 1 / 0.13.4 | map_loading | 31.59 | 14.75 | 43.75 | 180.19 | 2957.27 | 25 | 11 |
| 1 / 0.13.4 | intro | 56.28 | 17.73 | 21.74 | 22.46 | 27.46 | 1 | 0 |
| 1 / 0.13.4 | walk | 56.45 | 17.71 | 23.61 | 26.95 | 31.5 | 17 | 0 |
| 1 / 0.13.4 | interaction | 52.84 | 18.85 | 21.75 | 22.66 | 22.84 | 0 | 0 |
| 1 / 0.13.5 | office | 185.62 | 5.41 | 7.96 | 8.42 | 9.24 | 0 | 0 |
| 1 / 0.13.5 | map_loading | 29.35 | 11.3 | 44.16 | 172.29 | 5226.07 | 28 | 15 |
| 1 / 0.13.5 | intro | 64.96 | 15.74 | 18.43 | 19.55 | 35.6 | 1 | 0 |
| 1 / 0.13.5 | walk | 47.07 | 21.57 | 27.1 | 29.53 | 33.25 | 70 | 0 |
| 1 / 0.13.5 | interaction | 49.02 | 20.94 | 23.63 | 24.49 | 24.6 | 0 | 0 |
| 2 / 0.13.4 | office | 194.64 | 4.5 | 8.27 | 12.24 | 16.44 | 0 | 0 |
| 2 / 0.13.4 | map_loading | 34.97 | 12.31 | 41.37 | 163.12 | 3171.56 | 24 | 10 |
| 2 / 0.13.4 | intro | 51.51 | 19.12 | 22.17 | 23.14 | 29.43 | 1 | 0 |
| 2 / 0.13.4 | walk | 49.09 | 20.08 | 25.81 | 28.07 | 31.79 | 47 | 0 |
| 2 / 0.13.4 | interaction | 59.33 | 17.44 | 19.97 | 21.66 | 23.39 | 0 | 0 |
| 2 / 0.13.5 | office | 231.76 | 3.75 | 7.47 | 8.28 | 8.61 | 0 | 0 |
| 2 / 0.13.5 | map_loading | 37.36 | 6.94 | 45.53 | 186.94 | 3087.07 | 25 | 11 |
| 2 / 0.13.5 | intro | 50.69 | 19.82 | 21.33 | 23.41 | 28.39 | 1 | 0 |
| 2 / 0.13.5 | walk | 54.98 | 18.29 | 22.81 | 26.62 | 68.87 | 13 | 2 |
| 2 / 0.13.5 | interaction | 54.44 | 18.49 | 21.45 | 22.65 | 22.8 | 0 | 0 |
| 3 / 0.13.4 | office | 150.34 | 6.57 | 9.1 | 13.21 | 15.4 | 0 | 0 |
| 3 / 0.13.4 | map_loading | 31.42 | 13.99 | 42.77 | 189.91 | 3297.79 | 23 | 11 |
| 3 / 0.13.4 | intro | 61.51 | 16.51 | 20.15 | 21.16 | 32.28 | 1 | 0 |
| 3 / 0.13.4 | walk | 55.72 | 17.85 | 23.74 | 26.25 | 27.54 | 14 | 0 |
| 3 / 0.13.4 | interaction | 46.77 | 21.63 | 24.35 | 26.49 | 26.85 | 6 | 0 |
| 3 / 0.13.5 | office | 181.09 | 5.39 | 7.79 | 9.17 | 26.21 | 1 | 0 |
| 3 / 0.13.5 | map_loading | 40.79 | 10.67 | 33.96 | 149.22 | 3062.42 | 20 | 11 |
| 3 / 0.13.5 | intro | 59.54 | 17.2 | 19.34 | 21.04 | 27.22 | 1 | 0 |
| 3 / 0.13.5 | walk | 50.2 | 20.06 | 26.35 | 29.91 | 32.3 | 65 | 0 |
| 3 / 0.13.5 | interaction | 47.78 | 20.85 | 23.85 | 25.43 | 26.89 | 2 | 0 |

## Interpretace

Obsluha první tabule klesla ve všech párech. Stejně tak CPU při prvním pohybu dveří a při otevření deníku. Celkový čas do prvního snímku dále závisí na GPU. Doba dokumentu kolísá a současná měření nepotvrzují spolehlivé zrychlení prvního otevření. Menší skupiny stejných primitiv v nemocnici snížily počet vykazovaných objektů ve všech třech párech. Počet kreslicích volání a čas chůze se konzistentně nezlepšily. Cíl 100–144 FPS v těchto podmínkách dosažen nebyl.

Dřívější kontrolní jízda 0.13.4 bez fotografování naměřila medián 11,116 ms. Ukládání JPEG po každém snímku na stejné trase vedlo k 56,497 ms. Šest běhů v tabulkách proběhlo bez fotografování. Sekce walk v CSV vylučuje krátce přeznačený okamžik zapnutí baterky. V úplné sérii jsou i načítací snímky.

Externí autoload [start.gd](../../tools/latency/start.gd) načítá [route.gd](../../tools/latency/route.gd). Ve vedlejší složce distribučního EXE a PCK vytvoř override.cfg se sekcí [autoload] a položkou LatencyCapture="*D:/cesta/start.gd". Spusť příkaz s vlastními absolutními cestami.

```powershell
./Odlozene-spisy.exe --resolution 1920x1080 -- D:/cesta/route.gd high --csv=D:/izolovane/frames.csv --data-dir=D:/izolovane/data
```
