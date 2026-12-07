# Přejímka Windows 0.13-beta

Godot 4.7.2, Windows x64, Ryzen 9 7845HX, RTX 4060 Laptop, Vulkan Forward+, High, GI, odrazy, prach, MSAA 4×, VSync vypnutá, neomezené FPS. EXE i PCK z místního ZIPu byly znovu porovnány s manifestem SHA-256. Herní revize je `86f6e418e8195e5e8ac3aff9df1be87fa402366c`. Každý běh otevřel vlastní profil. Disková cache ovladače zůstala zachována.

## Trasa v nativním Windows EXE

| Běh | People ms | Dokument ms | Laboratoř ms | Načtení s | Průměr FPS | 1 % low | 0,1 % low |
|---|---:|---:|---:|---:|---:|---:|---:|
| [long-base](mereni-013-beta/long-base.txt) | 49.7 | 44.5 | 43.3 | 4.4 | 151.1 | 134.9 | 109.2 |
| [delivery-expert](mereni-013-beta/delivery-expert.txt) | 25.2 | 18.9 | 31.4 | 4.8 | 151.8 | 104.8 | 96.2 |
| [delivery-expert2](mereni-013-beta/delivery-expert2.txt) | 25.7 | 20.5 | 31.8 | 4.9 | 145.0 | 95.8 | 77.4 |
| [delivery-expert3](mereni-013-beta/delivery-expert3.txt) | 25.2 | 18.7 | 32.2 | 5.4 | 131.0 | 88.9 | 75.1 |
| [delivery-reference2passes](mereni-013-beta/delivery-reference2passes.txt) | 22.8 | 19.3 | 25.0 | 5.2 | 127.0 | 85.3 | 67.8 |

První čtyři řádky měří N242-AAAA4-A s dvaceti lidmi. Poslední měří osm osob v N222-AAAAB-A a dva průchody stejně jako původní reference 132,2 FPS / 120,2 FPS 1% low. Nový výsledek má nižší 1% low. Expertní trasa zahrnuje otevření deníku a přechod na People. Opravený ovladač trasy před převzetím desek vyčká na odemčení ovládání. Textové protokoly u každého běhu obsahují medián, p95, p99, špičky a VRAM.

## Přímé otevření stránky na N242

Tři zahřátá opakování po prvním výběru ve stejném procesu. Čas začíná obsluhou volby v otevřeném deníku a končí signálem frame_post_draw. Délka celého snímku je samostatný sloupec. Každý řádek spouští nový proces. Dílčí profilování může kolísat s ostatní prací na notebooku.

| Běh | People první ms | Celý snímek ms | People zahřáté ms | Dokument první ms | Lab první ms | Načtení ms | RAM do převzetí MiB |
|---|---:|---:|---|---:|---:|---:|---:|
| [baseline-real](mereni-013-beta/ui-baseline-real.log) | 26.7 | 27.0 | 23.8 / 23.0 / 22.6 | 46.8 | 45.7 | 4759 | 1709.1 |
| [repeat1](mereni-013-beta/ui-repeat1.log) | 21.1 | 21.7 | 17.1 / 15.4 / 16.2 | 23.6 | 33.0 | 5801 | 1710.3 |
| [repeat2](mereni-013-beta/ui-repeat2.log) | 20.5 | 20.9 | 14.4 / 14.2 / 13.5 | 20.9 | 31.9 | 5838 | 1694.0 |
| [repeat3](mereni-013-beta/ui-repeat3.log) | 19.5 | 20.0 | 14.1 / 14.3 / 13.7 | 18.9 | 27.0 | 5483 | 1695.2 |
| [repeatlarge](mereni-013-beta/ui-repeatlarge.log) | 20.3 | 20.7 | 15.6 / 14.7 / 13.3 | 21.2 | 29.2 | 5276 | 1712.3 |
| [repeatnative](mereni-013-beta/ui-repeatnative.log) | 22.0 | 22.5 | 14.2 / 13.4 / 13.5 | 21.2 | 34.1 | 5490 | 1683.1 |

CompositorEffect přímo na kameře změřil 3D internal i target 1920 × 1080 při měřítku 1. Windows GetClientRect vykázal 1920 × 1082, 96 DPI, Godot 1920 × 1080, logické plátno 1600 × 900. Textura kořenového viewportu měla 2304 × 1296. Režim repeatnative vypnul škálování plátna a všechny tři vykreslovací rozměry se sjednotily na 1920 × 1080. Samotné frame_post_draw nezahrnuje dobu dosvitu displeje.

Před opravou zabíralo opakované sestavení 20 tlačítek 9–11 ms. Měření po zavedení využití připravených řádků oddělilo výběr a překlad podkladů 0,037 ms, přeložené popisky 0,144 ms a styl písma řádků 0,021 ms. Seznam používá textové řádky. Ve vzorku následovalo 3,85 ms do frame_pre_draw a 2,48 ms do frame_post_draw. První načtení papíru dokumentu stálo 17,16 ms. Finální verze připravuje texturu při otevírání spisu. Návrat od přílohy obnovil jméno i posun na 160 px u obou velikostí písma.

## Případy, obraz a zvuk

Šest rodin, 16 historických variant, 141 spisů S. Audit 278 spisů N zaznamenal shodu původních údajů, 262 známých kódů N prošlo kontrolními součty. Všech 16 kombinací prošlo exportovanou scénou včetně N222, N322 a N422 (3 637 metrů, 1 717 kliknutí). Oddělený test odpovídal podle anglických veřejných podkladů v S23-AAADL-A (4/4) i N222-AAAAB-A (2/2). Dva oddělené restarty zachovaly původní nevyplněné odpovědi, přílohy, poznámky, dva historické pokusy a u profilu 0.12 jeho 20 XP.

WASAPI zachytil čtyři prostorové smyčky při průchodu a obě stopy společné události. A–B prošlo včetně značek 21:54:32 a 21:49:40. Tři návraty do menu stabilizovaly počet prostředků na 229. Původní běžný Quit hlásil 15 živých instancí / 4 prostředky, nový žádné. Vynucený rychlý konec procesu v nové verzi hlásil 13 / 3. Slepý průchod člověkem a subjektivní poslech jsou otevřené. Šest lokálních WAV obsahuje skutečný herní mix. Návrat po vydání by měl zahrnout další měření nízkých percentilů.

[Etapy a podmínky testů](../vyvoj/dokonceni-v0-13.md) · [13 srovnání ze čtyř pavilonů](../grafika-a-zvuk/pavilony-v0-13-beta.md)
