# První snímek a nejpomalejší snímek při práci

[Hlavní trasy](vykon.md) · [Výpočty po jednotlivých bězích](interakce/summary.json) · [Časy všech snímků včetně přechodů](interakce/) · [Příprava ovladačů](https://github.com/Rhazux/3D-Horror-Game/blob/8a9e70a0e3dd10b7d7798b25c23e328740e38357/tools/latency/field_017/instruments.py)

Na stejném notebooku jako při hlavním měření, nativních 1920 × 1080 High. Tři dvojice na síti, střídavě v pořadí A→B, B→A, A→B. V každém páru je A stažená 0.16.2-dev a B stažená 0.17-dev H. Každý běh otevřel vlastní prázdný profil. Všechny časy jsou v milisekundách. První sloupec s časy porovnává interval končící prvním dokončeným snímkem po odeslání vstupu. Druhý porovnává nejdelší snímky v celém úseku. V obou případech se bere prostřední hodnota ze tří spuštění. Poslední sloupec obsahuje všechna tři maxima nové hry v časovém pořadí. Měření mezi dvěma signály frame_post_draw zahrnuje i část času před vstupem a neříká, kdy se rozsvítil skutečný displej.

| Úkon | První snímek A → B | Maximum A → B | Maxima B v jednotlivých bězích |
|---|---:|---:|---:|
| Baterka | 6,83 → 6,77 | 8,62 → 8,81 | 8,80 / 8,81 / 9,01 |
| Fotoaparát do ruky | 6,75 → 6,76 | 7,17 → 7,00 | 7,22 / 7,00 / 6,99 |
| Pořízení snímku | 6,86 → 6,84 | 46,17 → 45,20 | 45,60 / 43,74 / 45,20 |
| Stěrová tyčinka do ruky | 6,91 → 6,91 | 7,12 → 7,03 | 7,03 / 7,27 / 6,99 |
| Odběr krve | 6,79 → 6,92 | 9,85 → 8,67 | 8,64 / 8,84 / 8,67 |
| Štětec do ruky | 7,22 → 7,13 | 7,47 → 7,38 | 7,30 / 10,79 / 7,38 |
| Sejmutí otisku | 7,12 → 7,23 | 9,19 → 10,18 | 10,18 / 9,24 / 10,38 |
| Pinzeta do ruky | 7,11 → 6,96 | 7,24 → 7,21 | 7,31 / 7,21 / 7,13 |
| Odběr šňůry | 6,97 → 6,93 | 8,73 → 8,70 | 8,56 / 8,70 / 8,77 |
| Páska do ruky | 6,98 → 6,98 | 7,13 → 7,04 | 7,12 / 6,98 / 7,04 |
| Odběr vlákna | 6,78 → 6,90 | 10,90 → 11,60 | 11,60 / 12,26 / 10,25 |
| Otevření plánování | 3,71 → 3,44 | 3,82 → 3,93 | 3,93 / 3,93 / 3,91 |
| Výběr adresy | 2,74 → 2,73 | 2,98 → 3,06 | 3,06 / 3,32 / 3,01 |
| Druhá tabule | 2,74 → 2,83 | 3,05 → 3,20 | 3,20 / 3,48 / 2,98 |
| Volba obtížnosti | 2,76 → 2,69 | 3,88 → 4,13 | 4,34 / 3,29 / 4,13 |
| Příručka na služebně | 159,03 → 151,32 | 159,03 → 151,32 | 151,32 / 151,25 / 158,69 |

## Průběh zkoušky

- N113-AFUXB-A v nemocnici, aby obě verze dostaly stejný spis. Ovladač postavil postavu k jednotlivým očíslovaným stopám a před přepnutím výbavy ověřil skutečnou výzvu. Tato změna pozice je v datech oddělená jako frame_evidence. Ovladač použil klávesy nástrojů, tlačítko myši a E. Každé spuštění uložilo jednu fotografii a získalo všechny čtyři fyzické stopy. Měření odběru zahrnuje i následující animaci a případné automatické otevření obrazovky. Test přístupu chůzí má samostatné záznamy.
- Na služebně otevřel ovladač nástěnku akcí Space, klikl na fotografii třídírny v promítnutém prostoru a přešel k přípravě výjezdu. Ověřil uchování zvolené obtížnosti, uzavření tabule a otevření příručky. Štítek journal zahrnuje i její zavření.
- Snímky pro galerii se během zkoušky neukládaly. Zůstává plná funkce herního fotoaparátu. Zápis měřicích dat proběhl až po odpojení čítače. Časy krátkých úseků závisejí na okamžiku v rámci snímku. Jediný pomalý snímek není důkaz soustavného problému ani jeho příčiny.
