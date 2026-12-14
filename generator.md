# Dvě otázky nad jedním spisem

0.18-dev Ledger 02 • pravidla V5 • zdroj 537c2498fb44b7e9b1498a151bc2ee3ab654deb3.

Pět postupů původního registru se dá kombinovat se samostatnou úvahou o předmětu. Nové větvení zasahuje pravidla N??5. Kódy N??4 ani jejich soubor historie se při vydání nepřepisují. Stejná čtveřice map funguje i pro starší spisy.

## Co musí hráč rozlišit

| Rodina | Rozhodující krok | Co nestačí |
| --- | --- | --- |
| chain | Sledovat průkaz nebo položku přes evidenci vydání a držení v rozhodný interval. Zohlednit vrácení. | Jméno na jednom řádku bez konce platnosti. |
| clock | Odvodit posun hodin ze společné události a teprve poté porovnat záznamy. | Odečíst čas z jediných hodin bez kontroly. |
| copy | Rozlišit pozdější přepis, originál a navazující záznam. | Dvě kopie téhož tvrzení. |
| witness | Porovnat tvrzení s tím, co mohlo být z místa svědka pozorovatelné a co dosvědčí další prameny. | Přijmout výpověď v plném rozsahu. |
| blood | Odlišit místo události od pozdějšího nálezu, vztáhnout vzorek k referenci a dalším listinám. | Automaticky předpokládat shodu obou míst. |
| order | Ze dvou mezí a souvislého sledu událostí odvodit jedinou položku mezi nimi. | Pouhá blízkost položek nebo tip přesného času. |
| revision | Porovnat účinnost opravy podle příjmu s okamžikem uzavření. | Vybrat nejnověji sepsanou variantu. |
| sources | Rozlišit převzatou zprávu od dvou nezávislých pozorování a najít průnik. | Sečíst počet kopií verze. |

Jde o osm typů úvah ve dvou vrstvách. Rozdíly v nezávislém herním chování lidí zatím neznáme. Případ s přepisem nedostává současně novou úlohu, pokud již obsahuje přímé určení předmětu. Provozní slovník se mění od směn v nemocnici přes výměny cívek v kině, výjezdy dodávek v třídírně až po farní události v kapli. Důkaz o kontaktu, o vlastnictví a o čase odpovídá na jiné otázky.

## Co bylo skutečně losováno

[Zdrojová čísla](data/diversity.json) pokrývají 625 případů v každé ze 16 buněk mapy a obtížnosti. Rozložení doplňkových pramenů je revision 1348, relay 1492, dated 1570, unverified 1484, sources 1269, order 1327, receipt 1510. Z 10 000 výjezdů mělo 9992 odlišný významový podpis a 4185 kombinací v užší klasifikaci. To je méně jedinečných podpisů než 9 998 v doložené sadě I. Odmítnuto bylo 35 pokusů o umístění a výběr pokračoval jiným kandidátem. Medián generování byl 22.17 ms a maximum 156.14 ms v datové dávce. Čas sestavení scény a vlastní FPS jsou jiné metriky.

Nové losování posuzuje nejvýše 24 pokusů. Posledních 16 spisů ovlivňuje váhu opakování. Přímá reprodukce kódu tuto historii nepoužívá. Pro každou mapu proběhlo dalších sto po sobě jdoucích výjezdů Specialist se stejnou historií. Při další zkoušce se po padesátém výběru proces ukončil a navazující proces načetl tentýž profil. Kódy i významové podpisy byly znovu porovnány s nepřerušeným během. Při uměle vyčerpaných možnostech se kontrolovala platnost opakované volby.

## Ověření a hranice

- Samostatný Pythonový řešitel dostal obráceně seřazené doklady s fakty, množiny možností a identifikátory. Nemá přístup ke klíči při hledání řešení. Po odvození kombinace kontroluje osobu, předmět a interval a zpětně počítá podpis včetně místa události. [Výstup](data/checks/verifyScenes.txt.gz) pro 10 400 řádků. To nepředstavuje nezávislé čtení všech vět na líci a rubu člověkem ani všechny možné obměny jazyka.
- Pro tři nové rodiny [53 058 kontrol](data/checks/mutY.txt.gz) zahrnuje odebrání, rozpory, záměny a kopie. Plnou matici mutací každé možné kombinace historických mechanismů tento počet nevyjadřuje.
- [55 odevzdání](data/cases.csv) kontroluje na fyzických trasách i úplné příklady všech tří nových postupů. Analytický test 10 400 řádků v paměti nenahrazuje návštěvu každého místa v 3D.
- U starých případů se porovnal [obsah a význam](data/legacy-signatures.txt) ze dvou zdrojových stromů, včetně 10 100 V4 a 160 V2 i 160 V3. Doplňují je testy [262 kódů V1](data/checks/v1Y.txt.gz) a [registru V3](data/checks/v3Y.txt.gz).

### Reprodukce se spoilery

V samostatné kopii rozbal data/spoilers/handouts.jsonl.gz a rows.txt.gz. Z kořene repozitáře spusť `python tools/latency/field_018/independent.py C:/test/handouts.jsonl C:/test/rows.txt`. Nepoužívej přepínač -O, kontrolní podmínky Pythonu musí být aktivní. Kromě odpovědí jsou v této složce podrobné záznamy průchodů a záměrné negativní příklady. Před prvním samostatným pokusem ji neotvírej.
