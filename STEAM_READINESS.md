# Odložené spisy / Shelved Files · 0.16-dev

## 0.16.2-dev · Windows evaluation · 2026-12-13

Internal playtest build [c036b2b](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/c036b2bdec2e5ae66050815f7784363254e4cd4a/Odlozene-spisy-0.16.2-dev-UI-Windows.zip), verified after download. The previous 0.16.1-dev build remains available. No Steam submission or public store launch.

- 17 technical cases passed again after the field kit and workstation update. One additional hospital attempt on d56f625 led to a wrong accusation despite a fingerprint match. The new comparison view distinguishes contact from the time of a handover. Four first attempts using only player-visible clues produced three substantiated accusations and two fully supported reports. The first three runs used 6b6ff3d. The chapel resumed from its existing save in d56f625.
- Outstanding checks include a second investigation demonstrably dependent on laboratory comparison, an unaided human test, review of evidence visibility, physical Alt+Tab and mixed DPI, desktop 1440p High and Ultra, and sustained frame pacing. Reported averages do not establish a 120 FPS floor.
- [Windows results and limitations](docs/atlas-0.16.2/README.md) · [Performance](docs/atlas-0.16.2/vykon.md) · [Asset notes and portrait provenance](assets-raw/blender/unit16/NightDesk.md). Review the generated portrait sheet and applicable disclosure requirements before any store submission.

Internal Windows testing. No store upload or submission. Keep 0.15.4 available.

[ZIP](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/c9f61d63ce9b9c0124eec2e8f2b1326819cf703e/Odlozene-spisy-0.16-dev-Windows.zip) · [Gallery](docs/atlas-0.16/README.md) · [Measurements](docs/atlas-0.16/vykon.md) · [QA notes](wiki/vyvoj/stav-0-16.md) · [Art sources and licences](assets-raw/blender/unit16/README.md)

The GitHub download was checked against SHA-256 `fc17005686442b6636b8f4fa22668ac0a9cf4c4536f17a360e1b467ab0707b99`. The CRC and contents of all 17 entries were verified. The downloaded executable started on Windows. The 1080p laptop shortcut uses a borderless window on the primary display. The official editor exported the PCK for the existing custom Windows runtime. Do not silently substitute a different executable for profiling.

17 scripted case completions, 262 historical code checks and a 32-scene placement sample passed. Agent sessions on pre-release candidates informed the last revisions. Still open for release review are human onboarding, a listening session, extended GPU stress, frame pacing, accessibility and full spatial inspection across seeds. No independent 1440p desktop results. No public release recommendation.

## Previous Windows build · 0.15.4-dev

Windows development build only. No Steam release, demo or submission. Store publication requires the owner's separate approval.

[Windows build](https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/4ac137b02cfde318948a9ba20146ceddc20e412b/Odlozene-spisy-0.15.4-dev-Windows.zip) · [Package manifest](docs/atlas-0.15.4/package.json) · [Runtime file list](docs/atlas-0.15.4/data/pack-files.txt) · [Credits and asset links](docs/atlas-0.15.4/THIRD_PARTY.txt)

## Checks completed

- Downloaded the distribution ZIP, checked SHA-256 and ZIP integrity, compared each file to the local release, and launched the extracted executable on a clean Windows profile. The pack inventory contained 1,131 paths. No test directory, player profile, saved game or developer override was found. This is a package inspection, not a penetration test.
- [Technical and player-facing results](docs/atlas-0.15.4/README.md) distinguish the automated matrix, first attempts and attempts made after receiving feedback. These runs did not involve an independent English-speaking player.
- [Hardware coverage](docs/atlas-0.15.4/vykon.md) is limited to the tested laptop. Do not promise stable 120 FPS or extrapolate to desktop hardware.

## Distribution inventory

| Family | Basis and follow-up |
|---|---|
| Game scripts, procedural models and generated content | Keep [project license](LICENSE) and verify ownership of contributions before shipping. |
| Hand mesh and skin | [Build notes](assets-raw/blender/field_hand.md). MakeHuman bundled base and Mindfront Aksel skin, CC0. Source notices included. |
| Materials, fonts and sound | Keep the exact source list in the shipped credits, including Poly Haven and sampled audio. Review [audio ledger](tools/SOUND-SOURCES.md). Retain OFL, GUST and older Liberation font notices including the GPL font exception. |
| Runtime | Modified Godot 4.7.2. Keep the MIT and third-party notices and renderer patches shipped in Licence. |
| Development references | Screenshots and reference photographs kept outside the game have no implied store marketing clearance. |

## Open before beta

Review the complete asset chain and store artwork with the rights holder. Test the final depot on clean machines, controller and focus behavior, saves and rollback, accessibility, English-only prompts, long sessions and a blind first play. Legacy hospital interactions still showed Czech prompts. Check display and audio settings, age rating, privacy and system requirements before deciding on a store submission.
