# Odložené spisy / Shelved Files · 0.15.4-dev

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
