# Světla a stíny při pohybu · 0.15.4-dev High

[Stáhnout testovací ZIP pro Windows x64](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/ed3fc64d5b0e3e4fbd857d8ee7d1bb54b086dbe2/Odlozene-spisy-0.15.4-High-Windows.zip) · [Původní verze a ověření hry](../atlas-0.15.4/README.md) · [Interaktivní galerie](index.html)

**Cílových 120–144 FPS se stabilními otočkami test nedosáhl.** Obě změny ušetřily část práce při vykreslování, průměrná frekvence se na všech mapách změnila o méně než 1 FPS. V nemocnici se 1% low zhoršilo, ve třídírně se zlepšilo. Původní vydání zůstává hlavním stažením.

| Mapa | Průměr FPS | 1% low | FPS při otočkách | 1% low při otočkách | Snímky nad 8,33 ms |
|---|---:|---:|---:|---:|---:|
| Nemocnice | 130,1 → 129,4 | 80,4 → 78,9 | 128,4 → 127,8 | 83,2 → 81,7 | 29,6 → 30,7 % |
| Kaple | 131,5 → 131,5 | 82,5 → 82,5 | 128,1 → 127,9 | 82,5 → 84,4 | 16,9 → 17,2 % |
| Třídírna | 142,6 → 142,9 | 88,0 → 89,7 | 140,0 → 140,3 | 88,8 → 89,9 | 7,2 → 7,0 % |
| Kino | 138,5 → 138,0 | 88,2 → 86,7 | 138,9 → 138,7 | 91,3 → 88,8 | 8,6 → 9,2 % |

Šipky porovnávají původní 0.15.4-dev (A) s testem High (high). Každý sloupec vychází ze všech tří opakování. Čas 8,33 ms odpovídá 120 FPS.

## Kde se snímky zdržely

- V chodbě A při otevírání dveří (40.–48. sekunda) klesl medián příkazů k vykreslení z 1 176,5 na 931 a počet vykreslených trojúhelníků z 1 724 241 na 1 480 469. Čas GPU hlavní kamery přesto vyšel na 8,79 ms oproti původním 8,70 ms. Celý úsek má 103,7 FPS a 1% low 77,3 FPS. V sesterně dosáhlo 1% low jen 73,2 FPS.
- Při návratu k pultu (34.–40. sekunda) vzrostlo 1% low z 84,5 na 86,4 FPS. Při samotném blesku v recepci (4.–8. sekunda) kleslo z 92,3 na 90,2 FPS.
- V kapli poklesl medián počtu trojúhelníků za celou trasu ze 763 756 na 698 955. Medián času GPU zůstal 6,83 ms. U zářivky a oken vychází 121,8 FPS a 1% low 86,2 FPS.
- Na všech mapách se nejdelší snímky v obou sestaveních pojí s akcí input_interact a aktivním deníkem. V kapli zaznamenal test jeden snímek 36,247 ms v kroku 822. Hlavní kamera má ve stejném řádku 6,416 ms na GPU. Samotná data neurčují příčinu. Čas GPU může pocházet z dřívějšího odeslaného snímku.
- V nemocnici vítězí v průměru jednou A a dvakrát test. První běh A měl průměrnou teplotu GPU 83,85 °C a takt 2 427 MHz. Při dalších průchodech se teplota blížila 86,5 °C a takt v jednom běhu klesl v průměru na 2 306 MHz. Drobné rozdíly nelze bezpečně připsat kódu.

## Ověření

Na společných krocích odpovídala zaznamenaná poloha i úhel kamery první jízdě A se stejnou mapou. Stav deníku se lišil nejvýše v jednom kroku na jízdu. Godot 4.7.2 prošel [8 testy střechy](../../tools/latency/roof_visibility_1445.gd) a [17 kontrolami zakrytí](../../tools/latency/moon_cover_154.gd). Z 4 096 náhodně natočených situací vyhodnotil 304 objektů jako zakryté. Paprsek ze všech 2 432 rohů skutečně zasáhl překážku. [Záznam testů](checks.txt)

Původní Windows balíček odpovídá [výchozí revizi](https://github.com/Rhazux/3D-Horror-Game/commit/1e49bb5324d9100cbebb16fa2a1215fdac131845). SHA-256 testovacího ZIPu staženého zpět z GitHubu je `be7b378547f6a0f49e38416ae7e83374085becd7e0d1c3cbfc4d9a80ea31e086`. EXE i PCK z měření odpovídají obsahu archivu.

## Co se změnilo

U bodových a kuželových světel může Godot po změně velikosti obrazu světla požádat o jiné místo v atlasu stínů. Když není volné, zůstane stará pozice. Oprava si i v této větvi zapamatuje verzi po požadavku na překreslení. Další změna světla nebo objektu vrhajícího stín stále vyvolá aktualizaci. [Změna v Godotu a sestavení](../../tools/engine/README.md)

Při slučování statické geometrie hra promítne celý obal objektu ve směru k měsíci. Pokud ho bezpečně zakrývá jediná pevná neprůhledná deska, například šikmá střecha kaple, vynechá jej z mapy stínů měsíce. Okrajový odstup činí nejméně 60 cm, odstup za deskou 18 cm. Součástí testu jsou všechny rohy. Mezeru dveří nelze přemostit dvojicí stěn. Viditelná geometrie zůstává na místě. Baterka i zářivky mají vlastní stíny. Předpokladem je pevný směr měsíce.

V běžném editoru při F5 pracuje část v GDScriptu. Oprava atlasu vyžaduje upravenou šablonu Windows. Obě sestavení používají stejný High. Nezměnily se dosahy, intenzity, počty vzorků měkkých stínů, materiály, rozlišení ani kvalita efektů.

### Která část světla stojí nejvíc

Medián GPU hlavní kamery v ms při kývání kamery na jednom místě v původním exportu, 81 měřených snímků na variantu. Simulace byla pozastavená. Každý efekt se po zkoušce obnovil. Sloupce se nedají sčítat.

| Výřez | Původní | Bez stínů bodových světel | Bez SDFGI | Bez světla měsíce |
|---|---:|---:|---:|---:|
| Chodba A | 8,14 | 6,07 | 6,91 | 7,62 |
| Loď kaple | 7,01 | 5,33 | 5,82 | 6,58 |

Za největším rozdílem jednotlivých zkoušených efektů jsou měkké stíny bodových světel. Oprava atlasu omezuje opakované kreslení hloubky. Vzorkování měkkých stínů na viditelných plochách zůstává stejně náročné. Pokusy se seskupením vzorků, dělením prostoru pro lokální světla a úpravami výpočtu GI nepřinesly přesvědčivé zrychlení. V ZIPu nejsou.

[Diagnostika](../../tools/latency/frame_stability/diagnostic_high_154.gd) · [Chodba A](samples/diagnostic0.csv.gz) · [Kaple](samples/diagnostic3.csv.gz)

## Obrazová kontrola

[Otevřít galerii po stažení složky](index.html) · [Výsledky všech 52 dvojic](pictures.csv)

Fotografie vznikly v samostatných bězích s pevným krokem 60 Hz. Pro 52 dvojic původních PNG byl průměr SSIM 0,9977 a nejnižší hodnota 0,9894 při otočení v recepci (krok 2113). V kontrolovaných záběrech jsem nenašel zjevně chybějící stín. Žádná dvojice nebyla pixelově totožná. To nevylučuje chybu mimo záběry. V repozitáři je 12 dvojic v JPEG, v interaktivním srovnání lze měnit i mapu a čas.

| Místo | Původní High | Test High |
|---|---|---|
| Blesk nad pultem | ![Původní recepce](images/0-325-A.jpg) | ![Upravená recepce](images/0-325-B.jpg) |
| Otočka v recepci | ![Původní otočení kamery](images/0-2113-A.jpg) | ![Stejný krok po úpravě](images/0-2113-B.jpg) |
| Chodba A | ![Původní chodba](images/0-2514-A.jpg) | ![Upravená chodba](images/0-2514-B.jpg) |
| Kaple | ![Původní loď](images/3-315-A.jpg) | ![Upravená loď](images/3-315-B.jpg) |
| Kino | ![Původní sál](images/1-1013-A.jpg) | ![Upravený sál](images/1-1013-B.jpg) |
| Třídírna | ![Původní stůl](images/2-1192-A.jpg) | ![Upravený stůl](images/2-1192-B.jpg) |

## Jak měření zopakovat

Windows, RTX 4060 Laptop, Ryzen 9 7845HX. Vulkan Forward+, nativní 1920 × 1080, High, FOV 75°, MSAA 4×, SSR, SDFGI a objemová mlha. Bez VSync, limitu FPS a dynamického rozlišení. Měřené jízdy proběhly v okně na samostatné ploše Windows s izolovanými profily. Tři opakování každé kombinace. Pořadí map se měnilo, pořadí A a B se střídalo. Samostatné procesy, šest sekund zahřátí po načtení scény. Zahrnuty jsou pohyb, interakce, otevření deníku a otočky. Měření začíná po úvodu, nezahrnuje načítání. Trasy testují konkrétní části map. Není to nové dohrání čtyř případů.

| ID | Kód | Délka měření |
|---|---|---:|
| 0 | N113-AAA8T-A | 52 s |
| 3 | N413-AED43-A | 23 s |
| 1 | N213-AD4CK-A | 23 s |
| 2 | N313-AD885-A | 23 s |

Po prvním neúplném intervalu každého průchodu se pro danou mapu a sestavení spojí všechny snímky. FPS je 1000 děleno průměrným časem snímku v ms. Pro 1% low se počítá průměr nejpomalejšího procenta časů, počet se zaokrouhluje nahoru. Otočka zahrnuje 15 fyzikálních kroků počínaje změnou směru nejméně o 30° v jediném kroku. Počítají se jen snímky se zavřeným deníkem a překryvy pouze jednou. V takovém okně se může přihodit i jiná událost.

V [datech](samples) má soubor paired za názvem číslo opakování 0–2, ID mapy a variantu A nebo high. Obsahuje anonymní časy snímků a polohu kamery. Metadata zahrnují načítání, paměť a průměry senzorů NVIDIA ze stejného intervalu. Kontrola [trasy](routes.csv) porovnává poslední záznam každého společného fyzikálního kroku s prvním během A stejné mapy. Přepočet z kořene repozitáře vyžaduje jen Python 3.12.

```text
python tools/latency/frame_stability/summarize_high_154.py docs/atlas-0.15.4-high/samples results-high
```

K nové jízdě použij samostatnou kopii rozbaleného exportu a prázdný testovací profil. Rozbal příslušný `walk<ID>.json.gz` jako walk.json do složky výsledků. V testovací kopii nastav v override.cfg pod [autoload] položku AstraTest na hvězdičku a absolutní cestu s lomítky k [routes_154.gd](../../tools/latency/frame_stability/routes_154.gd). Použij stejné izolované APPDATA a LOCALAPPDATA pouze v rámci jednoho běhu. Příklad pro nemocnici po nastavení cest v testovací kopii je níže. Pro záběry místo toho použij [matched_high_154.gd](../../tools/latency/frame_stability/matched_high_154.gd) a před oddělovač přidej --fixed-fps 60.

```text
Odlozene-spisy.exe --windowed -- --data-dir=C:/QA/profile --out=C:/QA/output --solve=N113-AAA8T-A
```

[Souhrn](summary.csv) · [24 jízd](runs.csv) · [Úseky](sections.csv) · [Po sekundách](timeline.csv) · [Kontrolní součty ZIPu a souborů](package.json)
