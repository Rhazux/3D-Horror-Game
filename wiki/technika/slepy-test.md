---
title: Formulář slepého testu s kamarádem
date: 2026-12-06
tags: [test, hrac, v0-12]
aliases: [Slepý test, Hráčský test, Blind test]
---

# Formulář slepého testu (0.12)

Automatické testy (chůze, kliknutí, vyhodnocení) se vykazují jako **automatická kontrola**. Tenhle list je pro člověka, který hru neviděl. V této relaci žádný nebyl k dispozici, takže **slepý test zatím neproběhl**.

## Příprava (autor)

1. Rozbal ZIP 0.12 do vlastní složky.
2. Spusť s **čistým odděleným profilem**, aby se nepoužila ani nezměnila tvoje data (kariéra, archiv, historie, rozehraný spis):
   `Odlozene-spisy.exe -- --profil=slepy-test`
   Hra pak ukládá jen do `%APPDATA%\Odlozene-spisy\profily\slepy-test\`. Před dalším testem tu složku smaž. Tvůj `profile.json`, `.bak`, archiv ani historie se tím nemění.
3. Titulky nech zapnuté. Nahrávání obrazovky jen se souhlasem.

## Jediná instrukce (doslova)

> „Vyber si mapu a obtížnost, zjisti, co se v nemocnici stalo, a odevzdej vlastní závěr.“

Během vyšetřování nevysvětluj rozhodující rozpor ani smysl laboratoře.

## Záznamový list

| # | Sleduj | Čas | Poznámka |
|---|---|---|---|
| 1 | Jakou mapu a obtížnost zvolil a proč | | |
| 2 | Objevil a přečetl úvodní desky? Řekl, na co se spis ptá? | | |
| 3 | Kdy poprvé sám otevřel deník (J)? | | |
| 4 | Pochopil, co znamená výsledek laboratoře (shoda = kontakt / původ, ne vina ani čas)? | | |
| 5 | Přiložil důkaz ke jménu nebo k protokolu? | | |
| 6 | U záznamů: našel společnou událost? Spočítal posun? | | |
| 7 | Našel cestu ven (venkovní dveře) a pochopil volby? | | |
| 8 | Použil nápovědu? Který stupeň? | | |

Zapiš každé místo, kde váhal déle než 3 minuty.

## Otázky po odchodu (doslova)

1. „Koho jsi podezíral původně?“
2. „Který konkrétní nález ti změnil názor?“
3. „Co bys po přečtení výsledku doložil jinak?“

Volitelně: Co ti přišlo nefér? Kolik minut to podle tebe trvalo?

## Vyhodnocení

Výsledky zapiš do [otevřených úkolů](../vyvoj/otevrene-ukoly.md): skutečný čas proti odhadu v kartě obtížnosti, místa váhání, jestli obrat nastal (odpověď 2) a jestli výsledek u dveří vysvětlil omyl srozumitelně.

Related: [Testovací protokol v0.12](testovaci-protokol-v0-12.md), [Návod pro hráče](../hra/navod-pro-hrace.md)
