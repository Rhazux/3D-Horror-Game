---
title: Návod pro hráče (bez rozuzlení)
date: 2026-12-06
tags: [hra, navod, hrac, v0-11]
aliases: [Návod, Jak hrát]
---

# Návod pro hráče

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

## Nový případ (v0.11)

1. **Nový případ** → vyber **mapu** (čtyři pavilony, každý má dva půdorysy a orientační bod) → **Dál – obtížnost**.
2. Vyber **obtížnost**: Začátečník (6 jmen), Vyšetřovatel (8), Specialista (12), Expert (20). Karta řekne, jestli bude čas činu úředně známý, nebo jen čas nálezu, a jestli se místo činu může lišit od místa nálezu. *Zpět na mapy* volbu nezapomene.
3. **Vstoupit do nemocnice.** Načítání ukazuje jen pavilon – o případu nic.

## Kdy se poprvé dozvíš, o co jde

Až **po vstupu do mapy** se otevřou **úvodní desky**: oběť, hlášení, datum, známé časy, převzatá fakta a první otázka, a seznam jmen ve službě. *Převzít spis* (nebo E) je zavře. Kdykoli je znovu otevřeš klávesou **J** – je to první strana deníku. Při pokračování v uložené hře se desky znovu neukazují a případ se nemění.

## První vzorek nebo otisk

- **Krev** (kód K-01, K-02…): podívej se na stopu a stiskni **E** – vzorek se odebere a zapíše jako *pozorováno – nezpracováno*. Druhý odběr ze stejného místa nic nepřidá.
- **Otisk** (O-01…): na přenosném předmětu (např. pouzdro klíče) stiskni **E** – otisk se sejme.
- Dojdi k **laboratornímu terminálu**, vyber stopu (tlačítko s kódem), **Zpracovat stopu** (přečtou se znaky) a **Porovnat** s referenčními kartami, které jsi našel. Výsledek je *shoda*, *rozpor*, nebo *nedostatek údajů* (kartu té osoby ještě nemáš).
- Shoda krve říká, **čí krev to je**, ne kdo je vinen. Shoda otisku říká, že **osoba předmětu se dotkla** – ne kdy. Stejné znaky můžou mít dva lidé.
- **Otevřít oba podklady** ukáže stopu a kartu vedle sebe v deníku.

## Jak připnout podklad ke jménu

Deník (J) → **Podezřelí** → klikni na jméno → vyber podklad, napiš důvod (např. „alibi od 21.30“) → **Připnout podklad k tomuto jménu**. U připnutého podkladu je **Zdroj** (otevře originál) a **Odepnout**. Značky ○ otevřené / ? prověřuji / ✕ vyřadit jdou kdykoli vrátit. Při 20 lidech pomůže **filtr**, **seskupení** (oddělení odemkne soupis na vrátnici, směny rozpis směn) a **Porovnat vedle sebe s…**.

## Záznamy a přehrávač

Videopásky a nahrávky se pouštějí na **archivním přehrávači** (E u pásku, nebo *Přehrávač* v detailu podkladu). Ukáže hodiny zařízení, co je v záběru, umí posun ±1/±10 s, rychlost a *Zapsat čas na časovou osu*. Hodiny různých zařízení nemusí jít stejně. Zvuky se dají ukazovat i textem (přepínač v přehrávači a v menu) – text říká, co je slyšet, ne co to znamená.

## Protokol a odevzdání

Na terminálu je **koncept protokolu**: hlavní otázka **Koho obviňuješ?**, u nových spisů i **Čím** a podle obtížnosti **kde** a **kdy**. Fakta, která úvodní spis už uvádí, jsou předvyplněná jako *převzaté*. Přilož podklady (nebo *Přiložit vše připnuté k obviněnému*). Nic se zatím nevyhodnocuje. Odevzdáš u **venkovních dveří vestibulu**.

Výsledek ukáže hledanou osobu, 2–3 souvislosti, které případ rozhodly, a u chyb **konkrétní** podklad, alibi nebo rozpor a kde ležel. Správný tip bez dostatečné opory dopadne jinak než dobře doložené obvinění.

## Kariéra a první odměna

Profil (úroveň, zkušenosti, výbava) je jen v tomto počítači. Výsledek vypíše, za co jsi kolik dostal. Po **prvním dobře doloženém případu** dostaneš **vylepšený přehrávač**: úsek A–B ve smyčce a druhý záznam vedle prvního (tlačítka Začátek A, Konec B, Smyčka A–B, ▶ 2). Použiješ ho v dalším spisu – nic neposuzuje, jen usnadní porovnání. Stejný kód lze hrát znovu jako samostatný pokus, bonus za první dokončení kódu je ale jen jednou.

## Rady

- Kdo lže, nemusel vraždit. Neúplná kniha (vytržené listy) není alibi.
- Dva opisy jednoho záznamu nejsou dvě potvrzení.
- Předmět vedený jen na oddělení ještě neurčuje člověka – hledej výdejku a kódy.
- Každý spis má kód (např. `N121-AAAAB-A`). Stejný kód otevře stejný případ i na jiném počítači (Archiv → Otevřít podle kódu).

Related: [Přehled hry](prehled-hry.md), [Obtížnosti a pavilony](obtiznosti-a-knihovna.md), [Nové spisy – autorská řešení (SPOILER)](nove-spisy-reseni-spoiler.md)
