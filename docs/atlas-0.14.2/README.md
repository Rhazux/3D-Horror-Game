# Odložené spisy · 0.14.2-dev

[Stáhnout Windows x64](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/2975274267797ca0ffeb995f7f32f7d0164d9aaa/Odlozene-spisy-0.14.2-dev-Windows.zip) · [Zdroj hry](https://github.com/Rhazux/3D-Horror-Game/tree/80dc0b64b75d205606bd4476cf1dafe5208504d0) · [Kontrola stažení](data/download.txt)

**Prohlížení offline**　Po rozbalení celého atlasu otevřete [ATLAS.html](ATLAS.html). Přepínač u každého místa ukáže původní a nové provedení, dvojici s kontrolní lampou nebo protější pohled. Kliknutí zvětšuje, šipky listují. GitHub HTML zobrazuje jako zdrojový kód. Odkazy v této stránce fungují i jednotlivě.

[Průchody a hranice ověření](PRUCHODY.md) · [Měření](VYKON.md) · [Audit dveří a oken](data/audit.txt) · [Zvuk](ZVUK.md) · [Služebna](sluzebna/) · [Hraní podle displeje](obrazovka/)

## Čtyři souvislé trasy

Videa pocházejí z rozbaleného ZIPu na revizi `80dc0b6`. Vlastní záznam začíná při načítání spisu. Ovladač přehrál chůzi, otevření dveří, dva nálezy a J bez přesouvání postavy mezi stanovišti. Jde o reprodukovatelné testovací vstupy, takže nezastupují samostatné řešení příběhu. Bouřka a pokus o pád předmětu mají pevné okamžiky. Záznam z Godot Movie Makeru zachovává originální zvuk. Rychlost vykreslování během nahrávání se nepoužívá pro měření výkonu.

| Adresa | Video | Stejná fotografie na nástěnce a při načítání |
|---|---|---|
| St. Anne’s Hospital | [00:51 · MP4](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/development/astra-0.14.2/docs/atlas-0.14.2/video/nemocnice.mp4) | [Fotografie](mapy/pavilon_prijem.jpg) |
| Greywick Picture House | [01:15 · MP4](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/development/astra-0.14.2/docs/atlas-0.14.2/video/kino.mp4) | [Fotografie](mapy/pavilon_provoz.jpg) |
| North Quay Sorting Office | [01:50 · MP4](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/development/astra-0.14.2/docs/atlas-0.14.2/video/tridirna.mp4) | [Fotografie](mapy/pavilon_zasobovani.jpg) |
| Blackthorn Chapel | [01:27 · MP4](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/development/astra-0.14.2/docs/atlas-0.14.2/video/kaple.mp4) | [Fotografie](mapy/pavilon_hudba.jpg) |

## Osm sledovaných místností

Všechny dvojice základních kamer, 122 záběrů ze 61 místností, se shodují ve výšce, pozici, cíli, zorném poli a stavu baterky. Celkem odpovídá [267 pozic](data/porovnani.csv) včetně detailů. Blikání a expozice se mohou lišit. Při kontrolním světle je baterka vypnutá a navíc svítí lampa se stínem. Záznamy s omezeným výhledem zůstávají v atlasu.

| Místnost | 0.14.1 | 0.14.2 | Kontrolní lampa |
|---|---|---|---|
| Sacristy | ![Před](pred/3-L-a.jpg) | ![Po](po/3-L-a.jpg) | ![Kontrola](po/3-L-inspection.jpg) |
| Vestry | ![Před](pred/3-R-b.jpg) | ![Po](po/3-R-b.jpg) | ![Kontrola](po/3-R-inspection.jpg) |
| Choir room | ![Před](pred/3-S-a.jpg) | ![Po](po/3-S-a.jpg) | ![Kontrola](po/3-S-inspection.jpg) |
| Projection booth | ![Před](pred/1-S-a.jpg) | ![Po](po/1-S-a.jpg) | ![Kontrola](po/1-S-inspection.jpg) |
| Cloakroom | ![Před](pred/1-coat-a.jpg) | ![Po](po/1-coat-a.jpg) | ![Kontrola](po/1-coat-inspection.jpg) |
| Plant room | ![Před](pred/1-T-a.jpg) | ![Po](po/1-T-a.jpg) | ![Kontrola](po/1-T-inspection.jpg) |
| Loading bay | ![Před](pred/2-X-a.jpg) | ![Po](po/2-X-a.jpg) | ![Kontrola](po/2-X-inspection.jpg) |
| Supervisor’s office | ![Před](pred/2-S-a.jpg) | ![Po](po/2-S-a.jpg) | ![Kontrola](po/2-S-inspection.jpg) |

## Všechny místnosti

### St. Anne’s Hospital

- Recepce　[starší](pred/0-lobby-a.jpg) · [nová](po/0-lobby-a.jpg) · [protější](po/0-lobby-b.jpg) · [lampa](po/0-lobby-inspection.jpg) · [lampa z opačné strany](po/0-lobby-reverse.jpg)
- Chodba A　[starší](pred/0-corrA-a.jpg) · [nová](po/0-corrA-a.jpg) · [protější](po/0-corrA-b.jpg) · [lampa](po/0-corrA-inspection.jpg) · [lampa z opačné strany](po/0-corrA-reverse.jpg)
- Pokoj 104　[starší](pred/0-r104-a.jpg) · [nová](po/0-r104-a.jpg) · [protější](po/0-r104-b.jpg) · [lampa](po/0-r104-inspection.jpg) · [lampa z opačné strany](po/0-r104-reverse.jpg)
- Pokoj 103　[starší](pred/0-r103-a.jpg) · [nová](po/0-r103-a.jpg) · [protější](po/0-r103-b.jpg) · [lampa](po/0-r103-inspection.jpg) · [lampa z opačné strany](po/0-r103-reverse.jpg)
- Denní místnost　[starší](pred/0-staff-a.jpg) · [nová](po/0-staff-a.jpg) · [protější](po/0-staff-b.jpg) · [lampa](po/0-staff-inspection.jpg) · [lampa z opačné strany](po/0-staff-reverse.jpg)
- Sesterna　[starší](pred/0-nurse-a.jpg) · [nová](po/0-nurse-a.jpg) · [protější](po/0-nurse-b.jpg) · [lampa](po/0-nurse-inspection.jpg) · [lampa z opačné strany](po/0-nurse-reverse.jpg)
- Vyšetřovna　[starší](pred/0-exam-a.jpg) · [nová](po/0-exam-a.jpg) · [protější](po/0-exam-b.jpg) · [lampa](po/0-exam-inspection.jpg) · [lampa z opačné strany](po/0-exam-reverse.jpg)
- Údržba　[starší](pred/0-janitor-a.jpg) · [nová](po/0-janitor-a.jpg) · [protější](po/0-janitor-b.jpg) · [lampa](po/0-janitor-inspection.jpg) · [lampa z opačné strany](po/0-janitor-reverse.jpg)
- Kancelář primáře　[starší](pred/0-office-a.jpg) · [nová](po/0-office-a.jpg) · [protější](po/0-office-b.jpg) · [lampa](po/0-office-inspection.jpg) · [lampa z opačné strany](po/0-office-reverse.jpg)
- Chodba B　[starší](pred/0-corrB-a.jpg) · [nová](po/0-corrB-a.jpg) · [protější](po/0-corrB-b.jpg) · [lampa](po/0-corrB-inspection.jpg) · [lampa z opačné strany](po/0-corrB-reverse.jpg)
- Kartotéka　[starší](pred/0-records-a.jpg) · [nová](po/0-records-a.jpg) · [protější](po/0-records-b.jpg) · [lampa](po/0-records-inspection.jpg) · [lampa z opačné strany](po/0-records-reverse.jpg)
- Operační sál　[starší](pred/0-or-a.jpg) · [nová](po/0-or-a.jpg) · [protější](po/0-or-b.jpg) · [lampa](po/0-or-inspection.jpg) · [lampa z opačné strany](po/0-or-reverse.jpg)
- Technická místnost　[starší](pred/0-tech-a.jpg) · [nová](po/0-tech-a.jpg) · [protější](po/0-tech-b.jpg) · [lampa](po/0-tech-inspection.jpg) · [lampa z opačné strany](po/0-tech-reverse.jpg)
- Sklad　[starší](pred/0-storage-a.jpg) · [nová](po/0-storage-a.jpg) · [protější](po/0-storage-b.jpg) · [lampa](po/0-storage-inspection.jpg) · [lampa z opačné strany](po/0-storage-reverse.jpg)
- Márnice　[starší](pred/0-morgue-a.jpg) · [nová](po/0-morgue-a.jpg) · [protější](po/0-morgue-b.jpg) · [lampa](po/0-morgue-inspection.jpg) · [lampa z opačné strany](po/0-morgue-reverse.jpg)

### Greywick Picture House

- Auditorium　[starší](pred/1-hall-a.jpg) · [nová](po/1-hall-a.jpg) · [protější](po/1-hall-b.jpg) · [lampa](po/1-hall-inspection.jpg) · [lampa z opačné strany](po/1-hall-reverse.jpg)
- Foyer　[starší](pred/1-foyer-a.jpg) · [nová](po/1-foyer-a.jpg) · [protější](po/1-foyer-b.jpg) · [lampa](po/1-foyer-inspection.jpg) · [lampa z opačné strany](po/1-foyer-reverse.jpg)
- Cloakroom　[starší](pred/1-coat-a.jpg) · [nová](po/1-coat-a.jpg) · [protější](po/1-coat-b.jpg) · [lampa](po/1-coat-inspection.jpg) · [lampa z opačné strany](po/1-coat-reverse.jpg)
- Ticket lobby　[starší](pred/1-ticket-a.jpg) · [nová](po/1-ticket-a.jpg) · [protější](po/1-ticket-b.jpg) · [lampa](po/1-ticket-inspection.jpg) · [lampa z opačné strany](po/1-ticket-reverse.jpg)
- Interval lounge　[starší](pred/1-lounge-a.jpg) · [nová](po/1-lounge-a.jpg) · [protější](po/1-lounge-b.jpg) · [lampa](po/1-lounge-inspection.jpg) · [lampa z opačné strany](po/1-lounge-reverse.jpg)
- Film store　[starší](pred/1-cans-a.jpg) · [nová](po/1-cans-a.jpg) · [protější](po/1-cans-b.jpg) · [lampa](po/1-cans-inspection.jpg) · [lampa z opačné strany](po/1-cans-reverse.jpg)
- Rewind room　[starší](pred/1-rewind-a.jpg) · [nová](po/1-rewind-a.jpg) · [protější](po/1-rewind-b.jpg) · [lampa](po/1-rewind-inspection.jpg) · [lampa z opačné strany](po/1-rewind-reverse.jpg)
- Usher's office　[starší](pred/1-ushers-a.jpg) · [nová](po/1-ushers-a.jpg) · [protější](po/1-ushers-b.jpg) · [lampa](po/1-ushers-inspection.jpg) · [lampa z opačné strany](po/1-ushers-reverse.jpg)
- Staff entrance　[starší](pred/1-V-a.jpg) · [nová](po/1-V-a.jpg) · [protější](po/1-V-b.jpg) · [lampa](po/1-V-inspection.jpg) · [lampa z opačné strany](po/1-V-reverse.jpg)
- Box office　[starší](pred/1-R-a.jpg) · [nová](po/1-R-a.jpg) · [protější](po/1-R-b.jpg) · [lampa](po/1-R-inspection.jpg) · [lampa z opačné strany](po/1-R-reverse.jpg)
- Projection booth　[starší](pred/1-S-a.jpg) · [nová](po/1-S-a.jpg) · [protější](po/1-S-b.jpg) · [lampa](po/1-S-inspection.jpg) · [lampa z opačné strany](po/1-S-reverse.jpg)
- Manager’s office　[starší](pred/1-O-a.jpg) · [nová](po/1-O-a.jpg) · [protější](po/1-O-b.jpg) · [lampa](po/1-O-inspection.jpg) · [lampa z opačné strany](po/1-O-reverse.jpg)
- Rewind room　[starší](pred/1-L-a.jpg) · [nová](po/1-L-a.jpg) · [protější](po/1-L-b.jpg) · [lampa](po/1-L-inspection.jpg) · [lampa z opačné strany](po/1-L-reverse.jpg)
- Film store　[starší](pred/1-A-a.jpg) · [nová](po/1-A-a.jpg) · [protější](po/1-A-b.jpg) · [lampa](po/1-A-inspection.jpg) · [lampa z opačné strany](po/1-A-reverse.jpg)
- Plant room　[starší](pred/1-T-a.jpg) · [nová](po/1-T-a.jpg) · [protější](po/1-T-b.jpg) · [lampa](po/1-T-inspection.jpg) · [lampa z opačné strany](po/1-T-reverse.jpg)
- Auditorium　[starší](pred/1-X-a.jpg) · [nová](po/1-X-a.jpg) · [protější](po/1-X-b.jpg) · [lampa](po/1-X-inspection.jpg) · [lampa z opačné strany](po/1-X-reverse.jpg)

### North Quay Sorting Office

- Sorting floor　[starší](pred/2-hall-a.jpg) · [nová](po/2-hall-a.jpg) · [protější](po/2-hall-b.jpg) · [lampa](po/2-hall-inspection.jpg) · [lampa z opačné strany](po/2-hall-reverse.jpg)
- Parcel acceptance　[starší](pred/2-counter-a.jpg) · [nová](po/2-counter-a.jpg) · [protější](po/2-counter-b.jpg) · [lampa](po/2-counter-inspection.jpg) · [lampa z opačné strany](po/2-counter-reverse.jpg)
- Lost mail　[starší](pred/2-pigeon-a.jpg) · [nová](po/2-pigeon-a.jpg) · [protější](po/2-pigeon-b.jpg) · [lampa](po/2-pigeon-inspection.jpg) · [lampa z opačné strany](po/2-pigeon-reverse.jpg)
- Claims office　[starší](pred/2-claims-a.jpg) · [nová](po/2-claims-a.jpg) · [protější](po/2-claims-b.jpg) · [lampa](po/2-claims-inspection.jpg) · [lampa z opačné strany](po/2-claims-reverse.jpg)
- Secure store　[starší](pred/2-cage-a.jpg) · [nová](po/2-cage-a.jpg) · [protější](po/2-cage-b.jpg) · [lampa](po/2-cage-inspection.jpg) · [lampa z opačné strany](po/2-cage-reverse.jpg)
- Weighing bay　[starší](pred/2-pallet-a.jpg) · [nová](po/2-pallet-a.jpg) · [protější](po/2-pallet-b.jpg) · [lampa](po/2-pallet-inspection.jpg) · [lampa z opačné strany](po/2-pallet-reverse.jpg)
- Staff entrance　[starší](pred/2-lockers-a.jpg) · [nová](po/2-lockers-a.jpg) · [protější](po/2-lockers-b.jpg) · [lampa](po/2-lockers-inspection.jpg) · [lampa z opačné strany](po/2-lockers-reverse.jpg)
- Staff entrance　[starší](pred/2-V-a.jpg) · [nová](po/2-V-a.jpg) · [protější](po/2-V-b.jpg) · [lampa](po/2-V-inspection.jpg) · [lampa z opačné strany](po/2-V-reverse.jpg)
- Goods reception　[starší](pred/2-R-a.jpg) · [nová](po/2-R-a.jpg) · [protější](po/2-R-b.jpg) · [lampa](po/2-R-inspection.jpg) · [lampa z opačné strany](po/2-R-reverse.jpg)
- Supervisor’s office　[starší](pred/2-S-a.jpg) · [nová](po/2-S-a.jpg) · [protější](po/2-S-b.jpg) · [lampa](po/2-S-inspection.jpg) · [lampa z opačné strany](po/2-S-reverse.jpg)
- Sorting hall　[starší](pred/2-O-a.jpg) · [nová](po/2-O-a.jpg) · [protější](po/2-O-b.jpg) · [lampa](po/2-O-inspection.jpg) · [lampa z opačné strany](po/2-O-reverse.jpg)
- Registered-mail cage　[starší](pred/2-L-a.jpg) · [nová](po/2-L-a.jpg) · [protější](po/2-L-b.jpg) · [lampa](po/2-L-inspection.jpg) · [lampa z opačné strany](po/2-L-reverse.jpg)
- Delivery records　[starší](pred/2-A-a.jpg) · [nová](po/2-A-a.jpg) · [protější](po/2-A-b.jpg) · [lampa](po/2-A-inspection.jpg) · [lampa z opačné strany](po/2-A-reverse.jpg)
- Tool store　[starší](pred/2-T-a.jpg) · [nová](po/2-T-a.jpg) · [protější](po/2-T-b.jpg) · [lampa](po/2-T-inspection.jpg) · [lampa z opačné strany](po/2-T-reverse.jpg)
- Loading bay　[starší](pred/2-X-a.jpg) · [nová](po/2-X-a.jpg) · [protější](po/2-X-b.jpg) · [lampa](po/2-X-inspection.jpg) · [lampa z opačné strany](po/2-X-reverse.jpg)

### Blackthorn Chapel

- Chapel nave　[starší](pred/3-hall-a.jpg) · [nová](po/3-hall-a.jpg) · [protější](po/3-hall-b.jpg) · [lampa](po/3-hall-inspection.jpg) · [lampa z opačné strany](po/3-hall-reverse.jpg)
- Narthex　[starší](pred/3-porch-a.jpg) · [nová](po/3-porch-a.jpg) · [protější](po/3-porch-b.jpg) · [lampa](po/3-porch-inspection.jpg) · [lampa z opačné strany](po/3-porch-reverse.jpg)
- Baptistery　[starší](pred/3-font-a.jpg) · [nová](po/3-font-a.jpg) · [protější](po/3-font-b.jpg) · [lampa](po/3-font-inspection.jpg) · [lampa z opačné strany](po/3-font-reverse.jpg)
- Choir room　[starší](pred/3-choir-a.jpg) · [nová](po/3-choir-a.jpg) · [protější](po/3-choir-b.jpg) · [lampa](po/3-choir-inspection.jpg) · [lampa z opačné strany](po/3-choir-reverse.jpg)
- Parish registry　[starší](pred/3-register-a.jpg) · [nová](po/3-register-a.jpg) · [protější](po/3-register-b.jpg) · [lampa](po/3-register-inspection.jpg) · [lampa z opačné strany](po/3-register-reverse.jpg)
- West porch　[starší](pred/3-entry-a.jpg) · [nová](po/3-entry-a.jpg) · [protější](po/3-entry-b.jpg) · [lampa](po/3-entry-inspection.jpg) · [lampa z opačné strany](po/3-entry-reverse.jpg)
- Robing room　[starší](pred/3-robes-a.jpg) · [nová](po/3-robes-a.jpg) · [protější](po/3-robes-b.jpg) · [lampa](po/3-robes-inspection.jpg) · [lampa z opačné strany](po/3-robes-reverse.jpg)
- Porch　[starší](pred/3-V-a.jpg) · [nová](po/3-V-a.jpg) · [protější](po/3-V-b.jpg) · [lampa](po/3-V-inspection.jpg) · [lampa z opačné strany](po/3-V-reverse.jpg)
- Vestry　[starší](pred/3-R-a.jpg) · [nová](po/3-R-a.jpg) · [protější](po/3-R-b.jpg) · [lampa](po/3-R-inspection.jpg) · [lampa z opačné strany](po/3-R-reverse.jpg)
- Choir room　[starší](pred/3-S-a.jpg) · [nová](po/3-S-a.jpg) · [protější](po/3-S-b.jpg) · [lampa](po/3-S-inspection.jpg) · [lampa z opačné strany](po/3-S-reverse.jpg)
- Side chapel　[starší](pred/3-O-a.jpg) · [nová](po/3-O-a.jpg) · [protější](po/3-O-b.jpg) · [lampa](po/3-O-inspection.jpg) · [lampa z opačné strany](po/3-O-reverse.jpg)
- Sacristy　[starší](pred/3-L-a.jpg) · [nová](po/3-L-a.jpg) · [protější](po/3-L-b.jpg) · [lampa](po/3-L-inspection.jpg) · [lampa z opačné strany](po/3-L-reverse.jpg)
- Parish archive　[starší](pred/3-A-a.jpg) · [nová](po/3-A-a.jpg) · [protější](po/3-A-b.jpg) · [lampa](po/3-A-inspection.jpg) · [lampa z opačné strany](po/3-A-reverse.jpg)
- Organ loft　[starší](pred/3-T-a.jpg) · [nová](po/3-T-a.jpg) · [protější](po/3-T-b.jpg) · [lampa](po/3-T-inspection.jpg) · [lampa z opačné strany](po/3-T-reverse.jpg)
- Nave　[starší](pred/3-X-a.jpg) · [nová](po/3-X-a.jpg) · [protější](po/3-X-b.jpg) · [lampa](po/3-X-inspection.jpg) · [lampa z opačné strany](po/3-X-reverse.jpg)
