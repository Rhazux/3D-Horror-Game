# Dvě samostatná vyšetřování ve Windows 0.15.1-dev

> **Obsahuje řešení obou případů.** [Galerie bez výsledků](README.md) · [Film se zvukem](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/f2795817948ed73f0f423a62109a745ed127f8f0/Odlozene-spisy-0.15.1-Blackthorn-Chapel.mp4)

Dva nezávislí agenti dostali každý čistý profil, ovládání přes klávesnici a myš a snímky výsledného okna. Neměli přístup ke zdrojům, stavu případu ani internímu řešení. Každý začal přímo úvodním spisem přes parametr `--case-code`. Ověření služebny, nácviku a tabulí před výjezdem proběhlo zvlášť. Oba prošli přes východ, výsledek, služebnu a archiv až k opětovnému otevření zprávy. Nejde o uživatelskou studii s lidskými hráči.

| Pozorování | Blackthorn Chapel | Greywick Picture House |
|---|---|---|
| Kód | N413-AAAD4-A | N213-AAAE3-A |
| První nález podle údajů hry | 4. minuta, docházka v sakristii | 3. minuta, deník požární hlídky |
| Vstupy | [34 stisků E](data/chapel-input.json) | [31 stisků E](data/cinema-input.json) |
| Potíže podle testujícího | 8 minutí a 1 možný vstup při zavírání J | 6 minutí nebo příliš velká vzdálenost, 1 vedlejší spis místo klíče |
| Nalezeno / celkem | 13 / 17 | 11 / 18 |
| Přílohy | 11 | 8 |
| První pokus | 3/3, 145 XP | 2/2, 135 XP |

Časy z karet ve hře popisují herní minuty. Čekání na snímek i rozhodování agenta ovlivňují čas strávený u počítače. Počty stisků vycházejí ze vstupních dávek, klasifikaci neúspěchu odhadl každý agent samostatně. Vstupy nejsou bez časových prodlev deterministickým záznamem fyziky.

## Kaple

Agent nejdřív hledal v hlavní lodi. Mapa ho dovedla k docházce v sakristii. Na obou záznamech našel stejné dvojí zabzučení. Čas 21:52:18 v lodi odpovídal 21:54:57 u ověřených hodin. Rozdíl 2 minuty a 39 sekund posunul událost z 21:58:42 na 22:01:21. U stolu tehdy byla Lucy, takže Jamesovo tvrzení neobstálo. Vlákna odpovídala Jamesovi i Amelii. Při cestě k východu našel rozpis koncertní služby dokládající Ameliino alibi. Lékařská zpráva a soupis zajištěných věcí podpořily volbu mosazného svícnu.

![Protokol ještě během přípravy příloh](images/chapel-draft.jpg)
![Tři doložené odpovědi](images/chapel-result.jpg)
[Rozhodné záznamy](images/chapel-decisive.jpg) · [Odměna](images/chapel-xp.jpg) · [Archiv](images/chapel-archive.jpg) · [Opětovné otevření](images/chapel-reopen.jpg)

## Kino

Úvodní popis vedl k sedadlům. Testující šel podél světel a všiml si světlého sešitu u převíjecího stolu. Fotografie spojily s činem modrou vlnu a voskovanou šňůru. Ze tří profilů se shodou vlny měly Sophie a Charlotte mezi 22:33 a 22:43 doložené alibi. James Parker odpovídal také šňůře. Výpověď sama nedokládala, do kterých dveří Henry vešel. Soupis zajištěných věcí potvrdil mosazný sloupek.

![Kontrola u východu](images/cinema-exit.jpg)
![Dvě doložené odpovědi](images/cinema-result.jpg)
[Odměna](images/cinema-xp.jpg) · [Archiv](images/cinema-archive.jpg) · [Opětovné otevření](images/cinema-reopen.jpg)

## Co bylo stále matoucí

- Shodou okolností oba kódy vedly ke stejnému člověku. Ve hře jde o stálý registr 20 osob. Samostatný test 160 kódů pokryl všech 20 v roli pachatele.
- **Main nave / Nave** a **Main auditorium / Auditorium** se pletly. Mapa a záznamy o umístění předmětů pomohly. Přesné názvy a účel vedlejších prostor si zaslouží další sjednocení.
- Archiv u obou pokusů zobrazil jiný název než titulní strana. Kód i znovu otevřený protokol souhlasily.
- Hlásitelná tření zůstávají při výběru klíče mezi papíry a při reakci u dveří. Při dřívějším pokusu v pokoji 104 omezila pohyb i židle s lůžkem. Z toho důvodu výsledky automatické průchodnosti nepovažujeme za záruku pohodlí ve všech místech.

## Co odhalily předběžné pokusy

V nemocnici N113-AAAD6-A byla první docházka v chodbě A nalezena v první minutě bez minutí. V třídírně N313-AAAEA-A našel agent fotografie ve čtvrté minutě po třech neúspěšných pokusech. Tyto průchody skončily před podáním protokolu. Dřívější kino N213-AAB2R-A skončilo chybným obviněním při 1/2 odpovědí. Zaměnilo otisk a podpis při výdeji za držení klíče v rozhodný okamžik. [Regresní zkouška ve finálním exportu](data/return-slip-spoilers.txt) kontroluje opravené vysvětlení vrácení ve 20:55 a dalšího převzetí ve 21:49. Tyto případy nepočítáme do dvou samostatných výsledků finálního balíčku.
