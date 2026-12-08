# Přejímka 0.13.4-dev

Distribuovaný Windows ZIP má 95 714 697 bajtů. Po stažení z GitHubu odpovídal jeho SHA-256 hodnotě `efc0642950b789b4f6c936265726193a53508e2e75f2e809bcde20d1a6d48f37`. Herní zdroje odpovídají revizi `8cf3b8d`.

## Hratelnost a fyzické stopy

- 32 případů na izolovaných profilech od získávání důkazů po vyhodnocení a otevření archivu. Celkem 101 ze 101 požadovaných odpovědí. Test pohybu používá známé polohy předmětů. [Výsledky jednotlivých obvinění se spoilery](pripady.json).
- Prázdné, chybné a slabě podložené obvinění prošlo samostatnými kontrolami. Ověřen zůstal archiv načtený z předchozí verze i otevření dveří z obou stran a zachování jejich stavu.
- 320 vygenerovaných spisů pokrylo deset seedů na každou kombinaci. Kontrola zahrnovala 4 049 interaktivních dokumentů, fotografií a překryvů a 15 201 dekorativních listů. Kontrola poloh a opory na prověřených modelech zaznamenala nulu neshod a nulu chybějících povinných předmětů.
- Na nábytku se ověřuje celý půdorys listu. Vozík má vlastní oporu pro psaní. Nové vybavení zahrnuje matriky u písaře, odkládání vrácených balíků a police na filmové plechovky. U pokoje 104 lze prohlédnout štítek. Sadu na stopy lze přepnout mezi stěrem a štětcem.
- Šest zachycených načítacích obrazovek pokrývá nový a obnovený případ v kapli, třídírně a kině. Záběry mají původní pozici kamery, výšku i směr. Boční záběr z kaple v galerii ukazuje opravené ostění oken.

## Výkon

Jednotkou je milisekunda. Hodnota tabule zahrnuje stisk až po první vykreslený snímek. High používá skutečných 1920 × 1080, druhá série 1024 × 576. Obě běží na RTX 4060 Laptop s Vulkan Forward+ při měřítku 1.0. „before“ označuje 0.13.3, „after“ 0.13.4. Průchod zahrnuje ovládnutí služebny, tabuli, výbavu, nemocnici, baterku, první dokument, dveře a deník. Nástup na mapu zahrnuje čekání ovladače průchodu. Vedlejší procesy nebyly při každém běhu izolované.

| Rozlišení a běh | Tabule poprvé | Tabule znovu | Chůze p50 / p95 / p99 / max |
| --- | ---: | ---: | --- |
| performance-high-1-after | 86.696 | 47.448 | 33.083, 53.363, 73.233, 132.152 |
| performance-high-1-before | 189.262 | 35.181 | 21.378, 31.23, 33.989, 42.946 |
| performance-high-2-after | 74.438 | 54.536 | 30.539, 41.328, 46.21, 56.443 |
| performance-high-2-before | 367.567 | 71.034 | 33.404, 41.29, 45.502, 67.675 |
| performance-small-0-after | 150.85 | 125.543 | 33.664, 51.902, 59.485, 85.969 |
| performance-small-0-before | 571.212 | 56.995 | 31.227, 40.481, 52.363, 70.203 |
| performance-small-1-after | 146.362 | 133.534 | 31.135, 38.222, 45.012, 56.812 |
| performance-small-1-before | 519.416 | 76.141 | 35.687, 47.426, 68.568, 134.23 |

[Úplný výpis měření včetně časů obsluhy, nejhoršího snímku a prvních otevření](mereni.txt).

[Cena prostorového útlumu, prvního spuštění pásky, pantu a západky](zvuk/mereni.txt).

## Rozsah ověření

Čtyři samostatné průchody řešené jen z hráčských informací zůstávají otevřené. Zveřejněné trasy používají automatické ovládání. Nezávislé hraní anglicky mluvícího člověka zatím neproběhlo. Krátké řízené zvukové ukázky a souvislý poslech v kapli dokládají zvuk z mixéru hry. Četnost šepotu při skutečném dvacetiminutovém pátrání ani srozumitelnost lidským posluchačem zatím nemají výsledek. Renderer při ukončení stále hlásí sedm textur. V pěti samostatně měřených návratech do služebny se paměť textur pokaždé vrátila na 263 079 424 bajtů a počet zdrojů na 280. Delší relaci tento vzorek nepokrývá.

U spisu N412-3XBEG-A byla při skutečném natočení podpora v úrovni obalu 69,5 % viditelného půdorysu. V 0.13.4 je na souvislé ploše 100 %. Čtyři řízené zvukové ukázky mají měřitelný rozdíl pravého a levého kanálu. V souvislém klidném úseku kaple trvajícím 78,59 s byly oba kanály při zaokrouhlení rozdílového RMS na čtyři desetinná místa shodné.


## Další měření

V pěti samostatných simulacích dvaceti minut herního času na výchozí intenzitě se šepot ozval jednou, vůbec, jednou, jednou a dvakrát. Časy od začátku v sekundách byly 513, žádný, 604, 574 a dvojice 549 a 946. Simulace urychlila časování ve scéně kaple a každých šest sekund uvolnila případný hlas v popředí. Souvislý zvukový záznam v galerii pochází ze skutečného mixéru.

### Vulkan a návraty do služebny

Pětkrát se načetla stejná kaple a pak stejná služebna. V následujících řádcích je počet načtených zdrojů a paměť textur v bajtech.

```text
MAP 0 resources 257.0 textures bytes 625747968
OFFICE 0 resources 280.0 textures bytes 263079424
MAP 1 resources 266.0 textures bytes 637383680
OFFICE 1 resources 280.0 textures bytes 263079424
MAP 2 resources 266.0 textures bytes 637383680
OFFICE 2 resources 280.0 textures bytes 263079424
MAP 3 resources 266.0 textures bytes 637383680
OFFICE 3 resources 280.0 textures bytes 263079424
MAP 4 resources 266.0 textures bytes 637383680
OFFICE 4 resources 280.0 textures bytes 263079424
WARNING: 5 ObjectDB instances were leaked at exit (run with `--verbose` for details).
```

### Původ dokumentů · spoilery

Ve spisu N422-CDJVX-E má jízdní výkaz anglický název „Ambulance trip sheet“. Dokládá výjezd mimo budovu v době 21:39–22:33 se členkou posádky Blankou Linhartovou. Na rubu je uveden dispečink. V N412-3XBEG-A lékař dokládá stav zámku kaple. K určení osoby přijímá výsledek vedle lékařské zprávy také zápis z ranní porady. V N212-UX23S-A dokládá držitele klíče mimo běžnou dobu záznam vrátného. [Úplný hráčský text tří spisů](spoilery-anglicke-dokumenty.json).

[Rozpis 320 seedů s počty fyzických dokumentů a dekorativních listů](kontrola-320-seedu.json).
