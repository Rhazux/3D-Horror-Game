# Odezva během interakcí

Měřeno odděleně od hlavních tras na stejném notebooku, High 1920 × 1080. V každé sadě běží nový proces a izolovaný profil. A (before) je 0.17-dev I. B (after) je Ledger 04. Jde o tři páry pro služebnu a tři pro výbavu v N114-AFUXB-A. Ovladače vzniknou příkazem `python tools/latency/field_018/instrument.py VYSTUP` mimo src. Časy jsou intervaly mezi snímky při frame_post_draw v Godotu. První znamená první takto pozorovaný snímek po značce akce. Nejhorší znamená celé okno označené akce, nikoli délku animace. U prvních dvou časů je uveden medián tří běhů. Poslední sloupec bere maximum ze všech opakování. Paměť je celková alokace videa hlášená hrou v MiB.

| Kde | Sestava | Úkon | První ms | Nejhorší ms | VRAM na začátku | VRAM vrchol | Max ms |
| --- | --- | --- | --- | --- | --- | --- | --- |
| office | before | open_board | 3.402 | 4.111 | 730.028 | 730.029 | 4.19 |
| office | before | map | 3.049 | 3.338 | 730.029 | 730.033 | 3.352 |
| office | before | order | 2.803 | 3.282 | 730.029 | 730.04 | 3.304 |
| office | before | difficulty | 2.906 | 3.607 | 730.038 | 730.049 | 3.782 |
| office | before | close_board | 2.934 | 3.527 | 730.038 | 730.038 | 3.737 |
| office | before | journal | 13.308 | 13.308 | 730.038 | 731.17 | 13.649 |
| office | after | open_board | 3.335 | 4.09 | 750.309 | 750.31 | 4.676 |
| office | after | map | 2.81 | 3.717 | 750.31 | 750.332 | 4.143 |
| office | after | order | 3.111 | 3.236 | 750.328 | 750.355 | 3.294 |
| office | after | difficulty | 2.634 | 3.014 | 750.336 | 750.356 | 3.211 |
| office | after | close_board | 2.674 | 3.596 | 750.336 | 750.336 | 3.665 |
| office | after | journal | 11.932 | 11.932 | 750.336 | 751.844 | 12.389 |
| tools | before | light | 6.947 | 11.2 | 2167.434 | 2167.597 | 11.573 |
| tools | before | select_camera | 6.971 | 7.315 | 2167.434 | 2167.652 | 7.336 |
| tools | before | photograph | 6.982 | 16.144 | 2167.434 | 2167.638 | 17.122 |
| tools | before | select_5 | 7.046 | 7.237 | 2167.434 | 2167.652 | 7.31 |
| tools | before | sample_5 | 6.955 | 10.822 | 2167.434 | 2167.605 | 11.048 |
| tools | before | journal | 6.84 | 8.199 | 2167.545 | 2168.213 | 8.214 |
| tools | before | select_2 | 6.293 | 6.486 | 2167.552 | 2167.742 | 6.579 |
| tools | before | sample_2 | 6.263 | 8.4 | 2167.623 | 2167.903 | 9.215 |
| tools | before | select_3 | 7.768 | 7.943 | 2167.78 | 2167.971 | 8.198 |
| tools | before | sample_3 | 7.863 | 10.139 | 2167.78 | 2167.905 | 11.509 |
| tools | before | select_6 | 7.733 | 8.895 | 2168.03 | 2168.221 | 8.915 |
| tools | before | sample_6 | 8.633 | 11.156 | 2168.036 | 2168.071 | 11.242 |
| tools | after | light | 7.008 | 10.991 | 2192.054 | 2192.217 | 12.611 |
| tools | after | select_camera | 7.077 | 7.375 | 2192.054 | 2192.271 | 7.382 |
| tools | after | photograph | 7.115 | 17.994 | 2192.054 | 2192.266 | 18.383 |
| tools | after | select_5 | 7.092 | 7.235 | 2192.054 | 2192.271 | 7.262 |
| tools | after | sample_5 | 7.027 | 11.323 | 2192.054 | 2192.514 | 12.219 |
| tools | after | journal | 6.97 | 9.898 | 2192.461 | 2193.004 | 10.369 |
| tools | after | select_2 | 6.518 | 6.979 | 2192.463 | 2192.653 | 8.094 |
| tools | after | sample_2 | 6.58 | 8.677 | 2192.534 | 2192.87 | 9.636 |
| tools | after | select_3 | 7.792 | 8.174 | 2192.692 | 2192.882 | 10.925 |
| tools | after | sample_3 | 7.898 | 10.068 | 2192.692 | 2192.79 | 11.394 |
| tools | after | select_6 | 8.579 | 8.793 | 2192.821 | 2193.011 | 9.363 |
| tools | after | sample_6 | 7.918 | 10.112 | 2192.826 | 2192.886 | 10.856 |

[Čísla jednotlivých pokusů](data/final/events.json) · [Snímky a záznamy](data/final/events/). V kanceláři se rám a držení LS-3 připraví před zobrazením příručky a skryjí se. Protokol OFFICE_MEM ověřuje existenci připravené instance a velikost celkové alokace. Rozdíl od prvního J měří dodatečnou paměť po přípravě. Samotnou cenu přípravy nelze z celého viewportu přesně odečíst.

Ovladač vybere místo u stop pro srovnatelné podmínky, během měření výměny předmětu a odběru používá vstupní události. Zůstává oddělený od průchodů a záznamu celého případu. Vybavení v pořadí kláves je svítilna, tampon, štětec, fotoaparát, pinzeta a páska. Vyžádání obrázku z GPU je stále synchronní. Ukládání JPEG se dokončuje na pozadí s čekáním při zavírání. [Kontrola zavření při fotografování](data/checks/shutterY.txt.gz).

## Čtyři odběry

Ve třech spuštěních při odběru krve byl medián nejdelšího snímku 8,677 ms, jednotlivé maximum 9,636 ms. U štětce bylo maximum 11,394 ms, u pinzety 12,219 ms a u pásky 10,856 ms. To neověřuje pohyb kloubů. Ten je vidět v [samostatném porovnání 03 a 04](odbery.md).

Při fotografování byl nejdelší interval 18,383 ms oproti 17,122 ms v I. Medián maxim narostl z 16,144 na 17,994 ms. Tato operace nadále přesahuje 16,67 ms a vyžaduje samostatné profilování práce při čtení snímku z grafické karty. U prvního otevření J ve služebně byl medián maxima 11,932 ms oproti 13,308 ms. V terénu stoupl z 8,199 na 9,898 ms.
