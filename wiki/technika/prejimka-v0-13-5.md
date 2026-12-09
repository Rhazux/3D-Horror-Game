# Převzetí vývojového sestavení 0.13.5

Testovací ovladač prošel 32 spisů pomocí kolizní navigace a výběru odpovědí ze získaných podkladů. Všech 101 otázek dostalo úplně doloženou odpověď. Každý pokus se vrátil k vlastnímu výsledku v archivu. Tato metoda používá interní polohy. Herní kontroly pouze podle obrazu mají samostatný protokol.

Při kliknutí na fyzickou tabuli se výběr shodoval s kartou při 720p s velkým písmem, 1080p i 1440p. Historická data zachovala dvě archivní položky a vlastní české poznámky. Kontrola nákupu doložila jedinou platbu při dvojím stisku a zachování obsahu kufru po restartu.

[Windows ZIP](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/f00a2eb71ef633d9e6d5441c2d607a81a779e84d/Odlozene-spisy-0.13.5-dev-Windows.zip) · [Galerie](../../docs/atlas-0.13.5/README.md) · [Výkon](../../docs/atlas-0.13.5/VYKON.md)

Samostatná matice ověřila také 32 voleb fyzické tabule, napájení, návrat a vlastní položku archivu. [Výpis výjezdů](../../docs/atlas-0.13.5/kontroly/vyjezdy.txt)

## Ověření zveřejněného sestavení

Ve finálním Windows ZIPu se po restartu otevřely čtyři vlastní archivní zprávy. Nemocnice N112-NTHHV-A a kaple N422-HAQZC-A měly po dvou správně doložených odpovědích, třídírna N332-CQKGB-A a kino N242-JL3QW-A po čtyřech. Samostatná technická zkouška pokryla čtyři mapy, čtyři obtížnosti a oba režimy s výsledkem 101 ze 101. Výběr na fyzické tabuli prošel všemi 32 kombinacemi.

Dvojí návrat do hlavní nabídky během stmívání mohl odpojit rozestavěnou scénu nemocnice. Hra nyní vyřídí jeden přechod a ukončí práci na odpojené scéně. Ve třech opakováních se nabídka otevřela vždy jednou a proces skončil s kódem 0. Při ukončení některých automatických kontrol Godot hlásil neuvolněné prostředky.

[Podklady k obviněním](../../docs/atlas-0.13.5/hrani-spoilery/README.md) · [Opakovaný přechod](../../docs/atlas-0.13.5/kontroly/prechod-menu.txt) · [Kontrola stažení](../../docs/atlas-0.13.5/kontroly/stazeni.txt)
