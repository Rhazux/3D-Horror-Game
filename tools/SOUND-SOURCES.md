# Odložené spisy · Field recordings

The 44 mono foley clips in this update use [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) material. Each row links to the creator's page and the exact input, including HQ previews for Freesound. The SHA-256 is for that input. Keep the local filenames literally as written. The game has no dependency on the network.

| Author and sound | Input | SHA-256 |
|---|---|---|
| [rubberduck · 100 CC0 metal and wood SFX](https://opengameart.org/content/100-cc0-metal-and-wood-sfx) | [`rubberduck.zip`](https://opengameart.org/sites/default/files/100-CC0-wood-metal-SFX.zip) | `be6eba63b03409ac0c77787a956b1503a7c186403d04aef9725c52644a4b7878` |
| [VincentBikeRider · Drop Metal](https://freesound.org/people/VincentBikeRider/sounds/362453/) | [`steel.mp3`](https://cdn.freesound.org/previews/362/362453_6654940-hq.mp3) | `bd3bda2eb3a6c931054d06a4f7c97481d02ffaabbaf68608d90268cbcc224184` |
| [laleksic · Various Sound Effects](https://opengameart.org/content/various-sound-effects) | [`sounds_8.zip`](https://opengameart.org/sites/default/files/sounds_8.zip) | `82c945e5f3c97e4d38dbf18fa27bcea78dbed73b4078c5bbafc04ad89b4096db` |
| [mikeask · Steps in wood floor](https://opengameart.org/content/steps-in-wood-floor) | [`steps%20in%20wood%20floor.wav`](https://opengameart.org/sites/default/files/steps%20in%20wood%20floor.wav) | `aae50329e6b702c23a2e6e21f0eb673a0bca5aa9386fb9eb4ea6e9acdcb05536` |
| [sturmankin · concrete boots](https://freesound.org/people/sturmankin/sounds/272253/) | [`272253.mp3`](https://cdn.freesound.org/previews/272/272253_4181170-hq.mp3) | `5e50e3b32143287b5483c45d912398a6b1d8f5e78cf503021f3cbf6cc6ff79f3` |
| [sturmankin · concrete light shoes](https://freesound.org/people/sturmankin/sounds/272260/) | [`272260.mp3`](https://cdn.freesound.org/previews/272/272260_4181170-hq.mp3) | `1dbd9bb9dafe8825d70fa5523563906101e7cace2301905215a13aedeccd5e99` |
| [sturmankin · carpet light shoes](https://freesound.org/people/sturmankin/sounds/271929/) | [`271929.mp3`](https://cdn.freesound.org/previews/271/271929_4181170-hq.mp3) | `e30a30b64c7158cd02d821ac003f61d4241f92980b1611cb53bfb503eb0eb164` |
| [BlueSiren · indistinctwhispering](https://freesound.org/people/BlueSiren/sounds/377743/) | [`377743.mp3`](https://cdn.freesound.org/previews/377/377743_6769439-hq.mp3) | `b41ad0a0ab0d9a8b473056c6448771f8b95289984f2afb62f8500b78bc6ba8a4` |

From the checkout root run `python tools/prepare_field_foley.py INPUT_DIR src/assets/sounds ffmpeg`. This revision used FFmpeg 7.1. The script decodes into mono PCM, trims individual strikes and spoken textures, offsets layers, adjusts pitch, removes DC and shapes transients. Reverb and occlusion are applied at runtime. Import WAV assets in Godot 4.7.2 before export. The two source ZIPs are read directly, without unpacking their contents onto disk.

Concrete recordings also stand in for footsteps on other hard surfaces. A softer pitched strike is used on linoleum. The cinema runner uses the carpet recording. Distant voices are indistinct by design and supply no case information. Existing evidence tapes and the ambient weather and lighting beds are separate.
