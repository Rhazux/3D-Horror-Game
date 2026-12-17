# Shelved Files • pracovní text obchodu

## 0.19-dev Field 06 · 17. 12. 2026

Interní náhledy pro ověření očekávání před zveřejněním. Pro ukázky vyber samostatné záběry bez závěru. Vlastníci materiálů musí před použitím schválit každý zveřejňovaný prvek. Soukromá videa s řešením a provizorním dabingem zůstanou v interním testu.

| Námět | Otázka pro anglické publikum | Co ukázat |
|---|---|---|
| Noční příjem | Which day does the night entry belong to? | Dva původní zápisy, přechod přes půlnoc a odhad chůze |
| Uzavřený sál | What could the second key open? | Hledání přístupové karty a volbu nástroje v kině |
| Návrat ke zdroji | Was that a promise or a sighting? | Větu v deníku a přehrání zdroje v AP‑2 |

Po zhlédnutí se nejprve zeptej, co měl podle diváka hráč zjistit. Úspěch ukázky neposuzuj podle samotného přehrání. Pro veřejný test schval zvlášť jazyk, právní stav, odkazy a měřené období. Žádné výsledky zatím nejsou zaznamenané.

[Stav vydání](../../STEAM_READINESS.md) · [Skutečné snímky](../atlas-0.19/field06/README.md)

## 0.19-dev Field 04 · 16. 12. 2026

Interní ukázka má průkaz a přehrávač AP-2. Veřejný popis neslibuje finální dabing. Nové soukromé video s přepisem, hlasové testy a fotografie účastníků nesmějí do obchodu před vypořádáním práv. Snímky pro stránku pořiď z odsouhlaseného balíčku bez řešení, vývojových překryvů a ovladače QA. [Rozhodnutí](../../STEAM_READINESS.md)

<!-- history -->

## Historie · před Field 04

16. 12. 2026 • Odložené spisy je český název stejného projektu. Zde jsou textové návrhy, výrobní plán a postup pro kontrolora. Publikaci i označení vlastností musí potvrdit vlastník nad sestavením pro Steam.

## Short description

A cinema ticket was stamped after the last show was cancelled. What does it really prove? Reopen old cases in four deserted buildings, check conflicting records against the scene and back every claim in your final report.

## About this game

The lights are out in the auditorium. The ticket in your hand says someone was still using the machine. Start with the stamp. Find the ledger that belongs to it. Then ask whose clock you’ve been trusting.

**Work the night shift.** Choose a file at the station and follow its paper trail through St. Anne’s Hospital, Greywick Picture House, North Quay Sorting Office or Blackthorn Chapel. A return slip may send you across the building. A name on a receipt may only tell you who signed it.

**Check the original.** Turn a document over, listen to a recording or examine a mark under your flashlight. Use the field computer to compare samples and keep notes. When two sources agree, check whether one was copied from the other.

**Put your reasoning on record.** Decide who to accuse and attach the records that support each answer. Submit your report at the exit. Reopen it in the archive to see which claims held up and where the evidence ran short.

Play solo in first person. Choose from four difficulty levels or revisit a specific case by its code.

## Krátký český návrh

Na lístku z kina je razítko z doby, kdy už bylo poslední představení zrušené. Co tím můžeš dokázat? Vrať se k odloženým případům ve čtyřech prázdných budovách, ověř rozporné záznamy přímo na místě a dolož každou odpověď v závěrečném protokolu.

## O hře

V sále je tma. Podle lístku v ruce někdo ještě používal strojek v pokladně. Začni razítkem. Najdi příslušnou knihu a zjisti, podle kterých hodin vlastně postupuješ.

**Noční služba.** Na služebně si vyber spis. Čeká tě nemocnice sv. Anny, kino Greywick, třídírna North Quay nebo kaple Blackthorn. Vratka tě může zavést na opačný konec budovy. Podpis někdy dokládá jen to, kdo papír podepsal.

**Prověř originál.** Otoč list, poslechni si záznam nebo si posviť na značku. V přenosném počítači můžeš porovnávat vzorky a vést si poznámky. Když se dva záznamy shodují, ověř, zda jeden nevznikl opisem druhého.

**Obhaj své závěry.** Vyber, koho obviníš. Ke každé odpovědi přilož podklady a protokol odevzdej u východu. V archivu uvidíš, které závěry obstály a kde důkazy nestačily.

Detektivní hra pro jednoho hráče z pohledu první osoby. Vyber si ze čtyř obtížností nebo se ke konkrétnímu případu vrať pomocí jeho kódu.

## Údaje ke kontrole

| Pole | Pracovní údaj |
| --- | --- |
| Štítky | Detective, Investigation, Mystery, First-Person, Puzzle, Atmospheric, Horror, Singleplayer |
| Jazyk | Počítat s anglickým rozhraním a texty. Zkontrolovat rozsah titulků a mluveného slova zvlášť. Český návrh stránky nedokládá české rozhraní. |
| Ovládání | Klávesnice a myš. Bez tvrzení o ovladači, VR či kompatibilitě se Steam Deckem. |
| Přístupnost | Před zaškrtnutím otestovat velikosti textu, přepis nahrávek, titulky zvuků, přemapování a průchod se záblesky vypnutými v nabídce, pokud jsou tyto volby v cílové verzi dostupné. |
| Platforma | Windows x64, Godot 4.7.2, Forward+ a Vulkan. Vyzkoušet na minimální podporované verzi systému, zapsat nejnižší ověřené CPU, RAM, GPU, VRAM, ovladač a místo pro instalaci, aktualizaci a největší archiv. Bez výsledků nepřidávat číselné minimum ani příslib FPS. [Požadavky na stránku](https://partner.steamgames.com/doc/store/review_process) vyžadují minima pro nabízené platformy. |

## Reviewer notes • private draft

Launch Odlozene-spisy.exe from the installation root with no extra arguments. Leave the matching PCK next to the executable. Use a fresh Windows test account. The starting office has two boards. Press Space, select a location, choose Beginner and confirm Depart. To try the ticket investigation, choose Greywick Picture House. Repeat from the office to access the three other addresses.

Use WASD and the mouse to move and look. E interacts. Q cycles nearby targets. F toggles the flashlight. Tab shows the field kit. M opens the plan. J opens the field computer. Review Evidence and Final Report there. Use Backspace to return from the lab. Walk to the marked exit, choose Submit final report and confirm. Read the result and inspect the archive in the office.

Blood evidence and descriptions of deaths may appear in the opening records and at incident sites. The buildings feature dark spaces, sudden sounds and changing light. The owner should privately supply exact access routes for each disclosed category, the reviewed BuildID, a clean test profile if needed, a support contact, known issues and a separate reference playthrough. Keep the answer key out of the installation.

## Skutečný stav podkladů Field 03

Soukromá pracovní sada obsahuje deset snímků z exportu 1920 × 1080 z kanceláře a všech čtyř map, upravitelný zdroj motivu spisu, font s licencí, čtyři formáty obchodu, čtyři pro knihovnu a malý kontrolní výřez. Návrh videa z kina trvá přibližně 54 s. Obraz H.264 1920 × 1080, zvuk hry AAC stereo 44,1 kHz. Obraz je časově srovnaný s délkou zvuku. Technik musí před dalším výstupem ověřit přesnost ruchů, zvukový přenos a celou stopu. Editor vybere bezpečné snímky a porovná záběry s návrhem níže. Vlastník potvrdí práva a zkontroluje ořezy přímo v klientu. Žádné médium dosud nebylo odesláno.

## Výroba a kontrola médií

Původní návrh záběrů a kritéria pro finální výběr jsou níže. Pracovní sada používá jiný střih a výběr scén.

- [ ] Pro [obchod](https://partner.steamgames.com/doc/store/assets/standard) připravit různé výřezy téhož nočního stolu s lístkem a jeho stínem. Header 920 × 430 s logem vlevo, Small 462 × 174 s velkým názvem a jedním detailem razítka, Main 1232 × 706 s otevřeným spisem, Vertical 748 × 896 s lístkem pod názvem. Ověřit čitelnost i při 120 × 45 a 184 × 69. Na základní grafice vynechat hodnocení, ceny a slogany dle [pravidel](https://partner.steamgames.com/doc/store/assets/rules).
- [ ] Pro [knihovnu](https://partner.steamgames.com/doc/store/assets/libraryassets) vytvořit Capsule 600 × 900, Header 920 × 430 a Hero 3840 × 1240 bez textu. Hlavní motiv držet ve středové bezpečné oblasti aktuální šablony. Transparentní logo PNG šířky 1280 nebo výšky 720 podle poměru stran vyzkoušet v klientu při více ořezech.
- [ ] Pořídit deset záběrů v poměru 16∶9 od 1920 × 1080 z téhož hratelného kandidáta. Vybrat služebnu s kufrem, nemocniční recepci, lístek v kině, směrovací štítek v třídírně, pohled v kapli, práci se štětcem, dva záznamy, vlastní poznámku bez řešení, chodbu po zhasnutí a archiv bez jmen. Zkontrolovat skutečný obsah při plném rozlišení. Alespoň pět skutečných herních snímků vhodných pro všechny věkové skupiny označit pouze po kontrole, viz [doporučení Valve](https://partner.steamgames.com/doc/store/review_process).
- [ ] [První trailer](https://partner.steamgames.com/doc/store/trailer) plánovat na 60 sekund. V čase 0–6 s ukázat razítko, 6–18 s průchod k pokladně, 18–30 s dva čitelné záznamy, 30–42 s použití nástroje, 42–51 s reakci na zvuk za dveřmi a 51–60 s pohled do poslední místnosti před odhalením. Zachovat skutečné UI a zvuk hry. Export MP4 H.264 1920 × 1080, 30 nebo 60 fps, návrh 20 Mb/s a AAC stereo 48 kHz 192 kb/s. Přehrát celý soubor se zvukem i bez něj. Uchovat projekt střihu, zdroje, verzi hry, časy a SHA-256 výstupů mimo depot.
