---
title: Návod pro hráče
date: 2026-12-12
tags: [hra, navod, hrac, v0-15-1]
aliases: [Návod, Jak hrát]
---

# První výjezd bez vyzrazení řešení

Ve služebně stiskni **Mezerník**, vyber fotografii místa a na sousední tabuli zvol **Beginner** a **Depart**. V prvním spisu stačí zjistit, koho obviníš a jaký předmět byl použit. Poznamenej si čas a místnost z úvodního spisu. Úvodní vodítko tě nasměruje k prvnímu místu, které stojí za to prohledat.

Chceš si nejdřív vyzkoušet odběr? Ve služebně otevři **J** a zvol praktický nácvik. Na stole rozsviť baterku, přečti služební list, vyzkoušej tyčinku a štětec a porovnej vzorky. Cvičení můžeš přeskočit.

## Co máš u sebe

| Výchozí klávesa | Co dělá |
|---|---|
| WASD, myš, Shift | Chůze, rozhlížení a běh |
| E | Použije zaměřenou věc, otevře dveře, vezme klíč či přečte dokument |
| Tab, kolečko | Přehled výbavy, předchozí nebo další nástroj |
| 1, F | Vytáhnout baterku, rozsvítit nebo zhasnout |
| 2 | Odběrová tyčinka na krev |
| 3 | Štětec na otisky prstů |
| 4, levé tlačítko myši | Vytáhnout fotoaparát a pořídit vlastní snímek |
| 5 | Pinzeta na kousek šňůry |
| 6 | Lepicí páska na vlákna |
| J | V terénu otevře nebo zavře přenosný počítač |
| Backspace | Z laboratoře či protokolu zpět do knihy |
| X | Zavře přehrávač záznamů |
| Esc | Nabídka služebny nebo pauza v terénu |

Pokud sis klávesy dříve přenastavil, řiď se údajem vedle nástroje. Přehled všech šesti kapes se otevírá stejnou klávesou, kterou ho zavřeš. [Výbava z Windows sestavení](../../docs/atlas-0.15.1/images/open-tray.jpg)

## Najdi první stopu

1. **J → Case** připomene zadání. V **Field tools → Field Guide** klepni na cílovou místnost. Plán ukáže průchody a u zamčených dveří pomůže hledat klíč. V nemocnici hledej za kostkovanou recepcí chodbu A.
2. Prohlédni stoly, vozíky, police a podlahu. U použitelných záznamů hledej malý papírový štítek. Zamiř doprostřed předmětu. U nápisu **Move closer** ještě popojdi. Když se objeví kroužek s klávesou a úkonem, použij **E**.
3. Na Beginner může hra připravit nástroj za tebe. Pokud se pouze nachystal, zamiř na tutéž stopu a stiskni **E** znovu. Volný snímek z fotoaparátu se ukládá do složky field_photos. Detail požadovaný spisem zajistíš přímo u předmětu přes **E**.
4. V **Evidence** otoč list nebo fotografii pomocí **Turn Over**. U vybraných přečtených pramenů na Beginner otevře **Check current filing locations** seznam místností, kde teď leží popsané předměty. Najdi je a porovnej s původním popisem.

## Od znaku ke jménu

- Filtr **To analyse** soustředí neporovnané znaky, krev a otisky. **Next check** v Evidence nebo People otevře další podklad. U krve a otisků otevře příslušný vzorek přímo v laboratoři. Připrav vzorek a porovnej ho s nalezenou referenční kartou stejného typu. Lze narazit i na případ, kde laboratoř vůbec nepotřebuješ.
- U charakteristického znaku prohlédni obě strany nebo porovnej předlohu s kopií. Použij **Compare with the Field Guide reference**. **Test this trait in People** zapne znak a otevře profily. Znovu zvolený znak z filtru vyřadíš.
- Počet shod ukazuje, kolik lidí vyhovuje tvé pracovní hypotéze. Symbol **≠** značí rozpor s filtrem. Přeškrtnuté jméno vyřazují přečtené záznamy, vlastní značka je tvoje poznámka. Otevři profil a dohledávej původní záznamy. Pokud nikdo nevyhovuje, zkus postupně ubírat znaky.
- Příklad z praxe. Vlákno na stole dokládá kontakt. Datovaná fotografie ukáže, jestli tam bylo už během události. Pracovní výkaz může pro celou rozhodnou dobu umístit jednu z osob jinam. Ověř začátek i konec směny.
- Pod **Field tools** jsou také **Statements** pro výpovědi, **Connections** pro dvě listiny vedle sebe a **Timeline** pro časy. U nahrávky si označ rozhodný okamžik. Zkontroluj, zda hodiny obou zdrojů běžely stejně. Vylepšený přehrávač dovolí opakovat úsek A–B a srovnat dvě stopy.

## Uzavření a další směna

**Use in report** přidá podklad do návrhu. V **Final Report** vyber osobu a odpověz na otevřené otázky. Ke každé odpovědi zkontroluj zdroje, spojení s událostí i doklady vyřazující jiné možnosti. Počet příloh sám o sobě nezaručuje doložené obvinění.

U venkovních dveří odevzdej protokol. Pokud chceš pokračovat později, vyber uložení a návrat. Rozehraný spis otevřeš ve služebně přes **Continue Case**. Po odevzdání si přečti vysvětlení, podporu jednotlivých odpovědí a získané XP. **Return to office** vede do služebny, **New Case** rovnou k výběru výjezdu. Archiv uchovává uzavřené pokusy a nejlepší výsledek pro stejný kód.

Ve všech nových spisech je stejných dvacet profilů. Beginner pracuje se šesti lidmi, Investigator s osmi, Specialist s dvanácti a Expert se všemi dvaceti. Na vyšších obtížnostech je potřeba odvodit také čas a místo. Kód si poznamenej, pokud chceš později zkusit stejný případ znovu. Pro samostatný místní profil použij při spuštění `Odlozene-spisy.exe -- --profil=jmeno`.
