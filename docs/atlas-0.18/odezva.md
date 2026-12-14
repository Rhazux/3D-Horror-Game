# Odezva během interakcí

Měřeno odděleně od hlavních tras na stejném notebooku, High 1920 × 1080. V každé sadě běží nový proces a izolovaný profil. A (before) je 0.17-dev I. B (after) je Ledger 02. Jde o tři páry pro služebnu a tři pro výbavu v N114-AFUXB-A. Ovladače vzniknou příkazem `python tools/latency/field_018/instrument.py VYSTUP` mimo src. Časy jsou intervaly mezi snímky při frame_post_draw v Godotu. První znamená první takto pozorovaný snímek po značce akce. Nejhorší znamená celé okno označené akce, nikoli délku animace. U prvních dvou časů je uveden medián tří běhů. Poslední sloupec bere maximum ze všech opakování. Paměť je celková alokace videa hlášená hrou v MiB.

| Kde | Sestava | Úkon | První ms | Nejhorší ms | VRAM na začátku | VRAM vrchol | Max ms |
| --- | --- | --- | --- | --- | --- | --- | --- |
| office | before | open_board | 3.627 | 4.066 | 730.028 | 730.029 | 4.7 |
| office | before | map | 2.926 | 3.196 | 730.029 | 730.033 | 3.3 |
| office | before | order | 2.921 | 3.224 | 730.029 | 730.04 | 3.226 |
| office | before | difficulty | 2.793 | 3.629 | 730.038 | 730.049 | 3.658 |
| office | before | close_board | 2.797 | 3.587 | 730.038 | 730.038 | 3.604 |
| office | before | journal | 11.842 | 11.842 | 730.038 | 731.17 | 13.023 |
| office | after | open_board | 3.471 | 3.953 | 724.626 | 724.627 | 4.022 |
| office | after | map | 2.858 | 3.211 | 724.627 | 724.631 | 3.448 |
| office | after | order | 2.869 | 3.113 | 724.627 | 724.637 | 3.226 |
| office | after | difficulty | 2.771 | 3.511 | 724.635 | 724.646 | 3.879 |
| office | after | close_board | 2.769 | 3.568 | 724.635 | 724.635 | 3.576 |
| office | after | journal | 12.15 | 12.15 | 724.635 | 725.768 | 13.001 |
| tools | before | light | 6.851 | 11.363 | 2161.367 | 2161.53 | 12.0 |
| tools | before | select_camera | 6.93 | 7.371 | 2161.367 | 2161.584 | 7.792 |
| tools | before | photograph | 7.087 | 17.895 | 2161.367 | 2161.57 | 18.253 |
| tools | before | select_5 | 7.011 | 7.544 | 2161.367 | 2161.584 | 17.492 |
| tools | before | sample_5 | 7.01 | 10.373 | 2161.367 | 2161.538 | 11.749 |
| tools | before | journal | 6.812 | 9.696 | 2161.478 | 2162.145 | 10.141 |
| tools | before | select_2 | 6.233 | 6.553 | 2161.484 | 2161.674 | 6.842 |
| tools | before | sample_2 | 6.282 | 8.416 | 2161.556 | 2161.836 | 8.619 |
| tools | before | select_3 | 7.616 | 8.554 | 2161.713 | 2161.903 | 10.93 |
| tools | before | sample_3 | 7.592 | 10.205 | 2161.713 | 2161.838 | 10.949 |
| tools | before | select_6 | 7.717 | 8.795 | 2161.963 | 2162.153 | 9.408 |
| tools | before | sample_6 | 8.51 | 10.999 | 2161.968 | 2162.004 | 11.214 |
| tools | after | light | 6.945 | 11.354 | 2176.96 | 2177.123 | 11.616 |
| tools | after | select_camera | 7.072 | 7.459 | 2176.96 | 2177.177 | 7.484 |
| tools | after | photograph | 7.116 | 18.354 | 2176.96 | 2177.172 | 19.447 |
| tools | after | select_5 | 7.085 | 7.366 | 2176.96 | 2177.177 | 7.536 |
| tools | after | sample_5 | 7.21 | 11.669 | 2176.96 | 2177.42 | 11.873 |
| tools | after | journal | 6.893 | 10.328 | 2177.367 | 2177.91 | 10.566 |
| tools | after | select_2 | 6.522 | 6.859 | 2177.369 | 2177.559 | 7.34 |
| tools | after | sample_2 | 6.47 | 9.06 | 2177.44 | 2177.776 | 9.948 |
| tools | after | select_3 | 7.66 | 8.123 | 2177.597 | 2177.788 | 13.939 |
| tools | after | sample_3 | 7.829 | 11.704 | 2177.595 | 2177.696 | 13.267 |
| tools | after | select_6 | 7.685 | 9.371 | 2177.727 | 2177.917 | 11.634 |
| tools | after | sample_6 | 8.642 | 11.05 | 2177.732 | 2177.792 | 11.335 |

[Čísla jednotlivých pokusů](data/events.json) · [Snímky a záznamy](data/events/). V kanceláři se rám a držení LS-3 připraví před zobrazením příručky a skryjí se. Protokol OFFICE_MEM ověřuje existenci připravené instance a velikost celkové alokace. Rozdíl od prvního J měří dodatečnou paměť po přípravě. Samotnou cenu přípravy nelze z celého viewportu přesně odečíst.

Ovladač vybere místo u stop pro srovnatelné podmínky, během měření výměny předmětu a odběru používá vstupní události. Zůstává oddělený od průchodů a záznamu celého případu. Vybavení v pořadí kláves je svítilna, tampon, štětec, fotoaparát, pinzeta a páska. Vyžádání obrázku z GPU je stále synchronní. Ukládání JPEG se dokončuje na pozadí s čekáním při zavírání. [Kontrola zavření při fotografování](data/checks/shutterY.txt.gz).
