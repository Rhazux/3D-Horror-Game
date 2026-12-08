---
title: Návod pro hráče (bez rozuzlení)
date: 2026-12-06
tags: [hra, navod, hrac, v0-12]
aliases: [Návod, Jak hrát]
---

# Návod pro hráče

**Shelved Files 0.16** · [Současné ovládání, volba směny a první výjezd](../vyvoj/0.16.md)

Odložené spisy jsou detektivka v opuštěné nemocnici. Každý spis je starý případ, který se otevírá znovu. Nikdo tě nehoní – pracuješ s papíry, záznamy, krví a otisky a na konci odevzdáš protokol u venkovních dveří.

## Ovládání

| Klávesa | Akce |
|---|---|
| W A S D, myš | chůze a rozhlížení |
| Shift | rychlejší chůze |
| E | vzít, prohlédnout, odebrat vzorek, sejmout otisk, otevřít dveře |
| J | vyšetřovací deník (úvodní spis je jeho první strana) |
| F | baterka |
| Esc | zavřít okno / pauza |

## Nový případ (0.12)

1. **Nový případ** → vyber **mapu** (čtyři pavilony, každý má dva půdorysy a orientační bod) → **Dál – obtížnost**.
2. Vyber **obtížnost**: Začátečník (6 jmen), Vyšetřovatel (8), Specialista (12), Expert (20). Karta řekne, jestli bude čas činu úředně známý, nebo jen čas nálezu, a jestli se místo činu může lišit od místa nálezu. *Zpět na mapy* volbu nezapomene.
3. **Vstoupit do nemocnice.** Načítání ukazuje fotografii pavilonu, obtížnost a počet jmen – o případu nic.

## Kdy se poprvé dozvíš, o co jde

Až **po vstupu do mapy** (když je scéna připravená) se otevřou **úvodní desky**: oběť, hlášení, datum, kdo oběť naposledy spolehlivě viděl, proč se spis znovu otevírá, k čemu došlo původní vyšetřování, známé časy (čas nálezu je vždy psaný jako čas nálezu), převzatá fakta, první otázka a seznam jmen ve službě. *Převzít spis* (nebo E) je zavře. Kdykoli je znovu otevřeš klávesou **J** – je to první strana deníku. Při pokračování v uložené hře se desky znovu neukazují a případ se nemění.

## První vzorek nebo otisk

- **Krev** (kód K-01, K-02…): podívej se na stopu a stiskni **E** – vzorek se odebere a zapíše jako *pozorováno – nezpracováno*. Druhý odběr ze stejného místa nic nepřidá.
- **Otisk** (O-01…): na přenosném předmětu (např. pouzdro klíče) stiskni **E** – otisk se sejme.
- Dojdi k **laboratornímu terminálu**, vyber stopu (tlačítko s kódem), **Zpracovat stopu** (přečtou se znaky) a **Porovnat** s referenčními kartami, které jsi našel. Výsledek je *shoda*, *rozpor*, nebo *nedostatek údajů* (kartu té osoby ještě nemáš).
- Shoda krve říká, **čí krev to je**, ne kdo je vinen. Shoda otisku říká, že **osoba předmětu se dotkla** – ne kdy. Stejné znaky můžou mít dva lidé.
- **Otevřít oba podklady** ukáže stopu a kartu vedle sebe v deníku.

## Jak připnout podklad ke jménu

Deník (J) → **Podezřelí** → klikni na jméno (při 20 lidech pomůže filtr; oddělení odemkne soupis na vrátnici) → vyber podklad, napiš důvod (např. „alibi od 21.30“) → **Připnout podklad k tomuto jménu**. U připnutého podkladu je **Otevřít originál** (a odtud **◀ Zpět k osobě** na stejné místo v seznamu) a **Odepnout**. Připnutí je tvoje spojení – hra ho neověřuje. Značky ○ otevřené / ? prověřuji / ✕ vyřadit jdou kdykoli vrátit. Při 20 lidech pomůže **filtr**, **seskupení** (oddělení odemkne soupis na vrátnici, směny rozpis směn) a **Porovnat vedle sebe s…**.

## Teorie a obrat

Případy jsou stavěné tak, aby sis nejdřív udělal/a uvěřitelnou teorii (často z podkladů ve volně přístupných místnostech) a pak našel/našla důkaz, který ji zpochybní (často za zamčenými dveřmi – karta, opis). Vyškrtnutí jména, připnutí podkladu i vlastní hypotézu na ose jde kdykoli vrátit.

## Záznamy a přehrávač

Videopásky a nahrávky se pouštějí na **archivním přehrávači** (E u pásku, nebo *Přehrávač* v detailu podkladu). Ukáže hodiny zařízení, co je v záběru, umí posun ±1/±10 s, rychlost a *Zapsat čas na časovou osu*. Hodiny různých zařízení nemusí jít stejně. Najdi **stejnou událost na obou záznamech** (třeba zvuk ústředny) – rozdíl časů je posun. Ověř, že ta událost byla jen jedna, a zjisti, které hodiny jdou správně. U takových spisů se protokol ptá i na to, **jak jdou hodiny kamery proti recepci**. Zvuky se dají ukazovat i textem (přepínač v přehrávači a v menu) – text říká, co je slyšet, ne co to znamená.

## Protokol a odevzdání

Na terminálu je **koncept protokolu**: hlavní otázka **Koho obviňuješ?**, u nových spisů i **Čím** a podle obtížnosti **kde** a **kdy**. Fakta, která úvodní spis už uvádí, jsou předvyplněná jako *převzaté*. Přilož podklady (nebo *Přiložit vše připnuté k obviněnému*). Nic se zatím nevyhodnocuje. Odevzdáš u **venkovních dveří vestibulu**.

Výsledek ukáže hledanou osobu, 2–3 souvislosti, které případ rozhodly, a u chyb **konkrétní** podklad, alibi nebo rozpor a kde ležel. Správný tip bez dostatečné opory dopadne jinak než dobře doložené obvinění.

## Nové podklady

Na záložce Důkazy je počítadlo a filtr **● Nové**. Podklad se počítá jako přečtený až ve chvíli, kdy jeho kartu otevřeš.

## Kariéra a první odměna

Profil (úroveň, zkušenosti, výbava) je jen v tomto počítači. Výsledek vypíše, za co jsi kolik dostal. Po **prvním dobře doloženém případu** dostaneš **vylepšený přehrávač**: úsek A–B ve smyčce a druhý záznam vedle prvního (tlačítka Začátek A, Konec B, Smyčka A–B, ▶ 2). Použiješ ho v dalším spisu – nic neposuzuje, jen usnadní porovnání. Stejný kód lze hrát znovu jako samostatný pokus, bonus za první dokončení kódu je ale jen jednou.

## Rady

- Kdo lže, nemusel vraždit. Neúplná kniha (vytržené listy) není alibi.
- Dva opisy jednoho záznamu nejsou dvě potvrzení.
- Předmět vedený jen na oddělení ještě neurčuje člověka – hledej výdejku a kódy.
- Chceš hrát „načisto“ (třeba pro kamaráda)? Spusť `Odlozene-spisy.exe -- --profil=jmeno` – hra pak ukládá do samostatné složky a tvoje kariéra, archiv ani rozehraný spis se nezmění.
- Každý spis má kód (např. `N222-AAAAB-A`). Kódy z 0.11 (`N??1-…`) otevírají i v 0.12 přesně tentýž případ. Stejný kód otevře stejný případ i na jiném počítači (Archiv → Otevřít podle kódu).

Related: [Přehled hry](prehled-hry.md), [Obtížnosti a pavilony](obtiznosti-a-knihovna.md), [Nové spisy – autorská řešení (SPOILER)](nove-spisy-reseni-spoiler.md)
