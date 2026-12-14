# Odložené spisy · Field recordings

## 0.18-dev Ledger 04

This build changes the spatial response of existing recordings. No additional sampled library was introduced for this mix. The source group is recorded in [the asset register](../docs/atlas-0.18/data/provenance.csv). [Room 104](../docs/atlas-0.18/room104.flac) is a rendered game capture for review, not a new source sample. The original source list follows.

<!-- history -->

The 46 object, movement and voice clips and ten weather and fixture recordings in this update use [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) material. Each row links to the creator's page and the exact input, including HQ previews for Freesound. The SHA-256 is for that input. Keep the local filenames literally as written. The game has no dependency on the network.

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

Concrete recordings also stand in for footsteps on other hard surfaces. A softer pitched strike is used on linoleum. The cinema runner uses the carpet recording. Distant voices are indistinct by design and supply no case information. The evidence tapes and their timing are unchanged.

## Weather and fluorescent fixtures · 0.14.3.2-dev

Use `python tools/prepare_weather.py INPUT_DIR src/assets/sounds ffmpeg` with the following [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) recordings. Name the inputs as shown. The game uses the Vorbis and PCM files from the project. The Vorbis loops crossfade the last three seconds with the first three. Electrical transients come from the recorded flicker and starter noises. The three different outdoor thunder rolls have independent tails and play once per strike.

| Creator and source | Input | SHA-256 |
|---|---|---|
| [cinnxi · Heavy Rain Indoors](https://freesound.org/people/cinnxi/sounds/854720/) | [`854720.mp3`](https://cdn.freesound.org/previews/854/854720_14328669-hq.mp3) | `14a84fae0ce502228a781e6421fdf7245a5164694b3f075651bdd50783a0c100` |
| [TRP · winter wind from window](https://freesound.org/people/TRP/sounds/567356/) | [`567356.mp3`](https://cdn.freesound.org/previews/567/567356_97550-hq.mp3) | `80f56b6c90b82db1522b23523c1f4e0803a27476e92d71aebaacca34f826dbd0` |
| [TRP · fluorescent light fixture](https://freesound.org/people/TRP/sounds/574100/) | [`574100.mp3`](https://cdn.freesound.org/previews/574/574100_97550-hq.mp3) | `32d98678c552c427c41f2427adbfecfc4e777070abc6205fa087f71d28446942` |
| [gilligan_itm · fluorescent lamps](https://freesound.org/people/gilligan_itm/sounds/145118/) | [`145118.mp3`](https://cdn.freesound.org/previews/145/145118_1803710-hq.mp3) | `1101a83f7ed6767a245fe8f43adecd7e23e69d472c4e65cea3408527be4f6c82` |
| [cognito perceptu · thunder sharp dry crack 2](https://freesound.org/people/cognito%20perceptu/sounds/721072/) | [`721072.mp3`](https://cdn.freesound.org/previews/721/721072_57789-hq.mp3) | `ec5176a575b972a4802a2589296a8474371eeab186a65bb195f53733ea83d5f8` |
| [cognito perceptu · thunder sharp crack approaching](https://freesound.org/people/cognito%20perceptu/sounds/536902/) | [`536902.mp3`](https://cdn.freesound.org/previews/536/536902_57789-hq.mp3) | `a4a6c673311987f0ecb0cbc3233a203b092e34e5522f23f316a6c37bfcacb38e` |
| [cognito perceptu · thunder sharp dry crack](https://freesound.org/people/cognito%20perceptu/sounds/536900/) | [`536900.mp3`](https://cdn.freesound.org/previews/536/536900_57789-hq.mp3) | `59e6cc573a2de967c7d4b6a3315710ae38ba6561796bd51dc868a891ecb5e1b8` |
