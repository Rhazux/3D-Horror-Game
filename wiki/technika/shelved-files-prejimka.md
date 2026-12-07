# Shelved Files · Windows Field Preview

Herní verze 0.14-field-preview, 7. prosince 2026. Godot 4.7.2, Windows x64, Vulkan Forward+. Herní zdroje v balíčku odpovídají revizi `77f62e2a0a2c2ff8c327fe97915a33f3373c1419` na větvi `development/shelved-files`. Balíček má 92 768 890 bajtů. Při kontrole prošla CRC každé položky a oba otisky EXE a PCK odpovídaly manifestu.

## První výjezd bez vyzrazení řešení

Rozbal celý ZIP a spusť **Shelved-Files.exe**. Ve služebně zkus Space pro okresní tabuli nebo J pro Field Manual. Na tabuli otevři Case Archive a zadej kód. Při dalším spuštění použij stejný profil.

- **SF1-11-00000** otevře St. Anne’s Hospital se šesti lidmi. Na první výjezd stačí vydaná výbava. Otevři první nalezený originál a podívej se i na jeho rub.
- **SF1-52-00000** otevře Greywick Picture House s osmi lidmi. Pokud chceš vyzkoušet rámeček, po doloženém prvním případu ho kup u Equipment Counter a zaškrtni Packed. V kině otevři skutečný kufr až s pracovní kopií a jejím originálem.

V deníku otevři **Evidence & Suspects**. Pod **Compare collected sources** vyber nalezené podklady a vyslov konkrétní tvrzení. Po jeho ověření lze zapnout nebo vypnout dopad na seznam. U zesvětleného jména zobrazí **Why?** důvod a konkrétní listiny. **My Theory** označí tvůj tip. Čtyři odpovědi a přílohy zadáváš sám, k odevzdání dojde až potvrzením u východu.

## Jak byl průchod ověřen

Každá kombinace níže začala v novém místním profilu bez peněz a koupených nástrojů. Automatický hráč prošel exportovaná herní data ve shodné verzi Godotu. Pohyb posílal přes fyziku postavy, dosahoval na předměty paprskem kamery a aktivoval dohledaná tlačítka rozhraní. Četl obsah fyzicky otevřených listin. Pro výběr odpovědi nepoužíval uloženou totožnost pachatele. Po výběru čtyř odpovědí a příloh odešel k východu a otevřel vlastní dokončený pokus v archivu. Sloupec metrů uvádí délku pohybu při sledovaných krocích.

| Kód | Místo | Osob | Příběhová premisa | Důkazní sada | Chůze m | Archiv |
|---|---|---:|---|---|---:|---:|
| SF1-11-48192 | St. Anne’s Hospital | 6 | The last extension | A | 166 | 4/4 |
| SF1-12-50332 | St. Anne’s Hospital | 8 | The last extension | A | 166 | 4/4 |
| SF1-13-75105 | St. Anne’s Hospital | 12 | The second issue | B | 166 | 4/4 |
| SF1-14-28601 | St. Anne’s Hospital | 20 | The second issue | B | 166 | 4/4 |
| SF1-21-51412 | Blackthorn Chapel | 6 | The kneeler by the screen | A | 184 | 4/4 |
| SF1-22-12864 | Blackthorn Chapel | 8 | The kneeler by the screen | A | 184 | 4/4 |
| SF1-23-73160 | Blackthorn Chapel | 12 | The kneeler by the screen | A | 184 | 4/4 |
| SF1-24-43631 | Blackthorn Chapel | 20 | A broken seal | B | 184 | 4/4 |
| SF1-31-90261 | North Quay Sorting Office | 6 | Two signatures for one bag | B | 201 | 4/4 |
| SF1-32-01667 | North Quay Sorting Office | 8 | Two signatures for one bag | B | 201 | 4/4 |
| SF1-33-86795 | North Quay Sorting Office | 12 | Two signatures for one bag | B | 201 | 4/4 |
| SF1-34-10803 | North Quay Sorting Office | 20 | Two signatures for one bag | B | 201 | 4/4 |
| SF1-41-82561 | Cinder Beck Pumping Station | 6 | The bypass order | B | 212 | 4/4 |
| SF1-42-30176 | Cinder Beck Pumping Station | 8 | Four minutes of headwater | A | 212 | 4/4 |
| SF1-43-94047 | Cinder Beck Pumping Station | 12 | The bypass order | B | 212 | 4/4 |
| SF1-44-80450 | Cinder Beck Pumping Station | 20 | Four minutes of headwater | A | 212 | 4/4 |
| SF1-51-51744 | Greywick Picture House | 6 | The missing edge | A | 213 | 4/4 |
| SF1-52-62862 | Greywick Picture House | 8 | The missing edge | A | 213 | 4/4 |
| SF1-53-80536 | Greywick Picture House | 12 | The missing edge | A | 213 | 4/4 |
| SF1-54-84434 | Greywick Picture House | 20 | The missing edge | A | 213 | 4/4 |

U sady **A** pro totožnost slouží pracovní kopie políček 418–422, neoříznutý originál a podepsané portréty. U sady **B** se porovnává pracovní kopie, číslovaná sekvence a výdejní i vratné ústřižky. Pro místo slouží pracovní kopie, pro interval kopie s hlavním časovým registrem, pro důvod zapečetěná korespondence. V obou sadách test také synchronizoval místní hodiny, četl prezenční listinu a srovnal otisk z přenosného předmětu. Přesná jména, odpovědi a přílohy pro každý řádek jsou v odděleném souboru se spoilery.

- Další fyzické průchody ověřily i druhou premisu na poště (SF1-32-00000) a v kině (SF1-52-00001). Společně s maticí tak proběhlo všech deset napsaných premis. Datová kontrola zvlášť přegenerovala 640 případů, zopakovala generování ze stejného kódu a ověřila důkazní pravidla.
- V kině SF1-52-00000 proběhlo porovnání v různém pořadí sběru. Jednotlivé kroky zanechaly 8, 5, 2, po otisku opět 2 a nakonec 1 slučitelnou osobu. Chybné seřízení hodin tvrdé alibi nevytvořilo. Dvě osobní připnutí téhož dokladu, vlastní křížek ani zakroužkování tipu nedodávají nezávislý zdroj. Samostatný test změnil My Theory, vypnul a znovu zapnul ověřený závěr a zkontroloval prázdné pole obvinění před ručním vyplněním.
- Na všech pěti adresách prošel test zamčené zkratky před nalezením služební výdejky a její otevření poté. Základní trasa umožnila dojít k důkazům mezitím. Z klekátka v kapli test ověřil skutečný střet paprsku z výšky očí s dřevěnou překážkou. Krevní vzorek B-09 na každé adrese ukázal dvě slučitelné osoby pro původ vzorku a zachoval počet slučitelných pachatelů.
- Grafický test na notebooku skutečně dokončil nemocnici, získal 80 kreditů, koupil rámeček za 65, zabalil ho a otevřel v kině. Obě vlastní nalezené vrstvy byly na rámečku současně. Kontrola změnila průhlednost na 55 % a posun na +11 / −7, poté případ ručně vyplnila přes rozhraní a znovu otevřela protokol 4/4. Další proces znovuotevřel stejný archivní spis z fyzické složky.
- Úplně nový proces obnovil rozehraný výjezd, českou poznámku, připnutí s důvodem, teorii a koncept s přílohou. Testy rozlišily nevyplněné pole, správný odhad s nedostačující oporou, chybnou odpověď a podloženou odpověď. Opakování již vyhodnoceného pokusu nepřidalo peníze ani druhý záznam. Nákup se uložil odděleně od zabalení.
- Samostatná kontrola načetla starší kódy N i historický S a ověřila jejich archiv. Migrace kopie profilu 0.12 zachovala poznámky, dveře, připnutí, koncept, oba archivované pokusy a 20 XP. Datový audit N prošel pro 278 případů, 262 referenčních kódů v1 zůstalo shodných a historický audit ověřil 141 případů, 16 variant a 6 rodin.
- Space fungoval při pohledu zády k tabuli a zachoval pozici i orientaci pro návrat, J a Esc se vrátily do správné vrstvy detailu. Do textového pole šlo napsat J i mezeru. Ve dvou seedech byla tabule shodná a načítání před otevřením spisu neukázalo titul případu ani jméno oběti. Při 20 jménech šlo dojít na poslední řádek. Pro 720p, 1080p a 1440p proběhlo vykreslení do přesně velkého viewportu, s kontrolou patičky a velkého písma při 720p a 1440p. Výkon byl měřen na skutečném 1080p výstupu. Galerie Low ukazuje skutečnou scénu každého místa při nízké kvalitě.

## Co zůstává otevřené

Pro samostatnou anglickou první hru zatím nebyl k dispozici člověk bez znalosti češtiny. Pozorovací arch FIRST_PLAY.txt čeká na jeho vlastní slova a důkaz, který změnil jeho názor. Šest zachycených ukázek z předchozí bety prošlo technickou kontrolou časování, titulků, smyček a špiček. Zbývá lidský poslech jejich srozumitelnosti a atmosféry. Fyzický gamepad a stolní RTX 5070 Ti nebyly při přejímce k dispozici.

Pět adres má dvě premisy na adresu. Deset příběhů využívá dvě opakované struktury hlavní dedukce. Filmové rekonstrukce a portréty jsou stylizované modely. Část informací v obrazu a nahrávkách zprostředkovávají popisky a přepisy. Některé automatické headless procesy při ukončení testovacího SceneTree hlásily zbylé Godot resources. Nativní měřicí procesy s běžným herním ukončením ukončily zápis bez tohoto hlášení.

[Výkon a surová měření](shelved-files-vykon.md) · [Herní galerie](../grafika-a-zvuk/shelved-files.md) · [SPOILER – odpovědi a přílohy](shelved-mereni/SPOILER-pruchody.json) · [Architektura a export](../systemy/shelved-spisy.md) · [Anglický návod](../../docs/distribution/START_HERE.txt) · [Anglický slepý test](../../docs/distribution/FIRST_PLAY.txt) · [Přeměření původní bety](prejimka-v0-13-beta.md)
