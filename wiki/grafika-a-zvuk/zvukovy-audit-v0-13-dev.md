# Zvukové zdroje a kontrola 0.13

V adresáři src/assets je 63 souborů WAV a 11 OGG včetně hudby. Zdrojové generátory v assets-raw/sounds popisují i efekty dechu, šepotu a výkřiku. Názvy whisper a scream označují syntetizované efekty. Nebyly zjištěny soubory namluveného anglického scénáře. Pro vyšetřování jsou důležité psané přepisy a přesné časy událostí. Úplný poslech pozic ve světě, výpadků, začátků a konců titulků vyžaduje samostatný test.

| Nová smyčka | Pavilon | Formát | Délka | Špička dBFS | RMS dBFS |
|---|---|---|---:|---:|---:|
| admissions_clock | Admissions | PCM 16 bit, mono, 22050 Hz | 8.0 s | -5.7 | -35.4 |
| exchange_fan | Operations | PCM 16 bit, mono, 22050 Hz | 8.0 s | -13.0 | -19.9 |
| stores_vent | Supply | PCM 16 bit, mono, 22050 Hz | 8.0 s | -16.2 | -23.9 |
| chapel_air | Music | PCM 16 bit, mono, 22050 Hz | 8.0 s | -14.8 | -23.9 |

Všechny čtyři soubory se v enginu načetly jako AudioStreamWAV s opakováním LOOP_FORWARD. Následuje úplný seznam zjištěných souborů.

## sounds

admissions_clock.wav · breaker_on.wav · breath.wav · breath_fast_loop.ogg · chain_fall.wav · chain_snap.wav · chapel_air.wav · distant_metal.wav · door_close.wav · door_locked.wav · door_open.wav · door_slam.wav · door_unlock.wav · drawer_slide.wav · drip_1.wav · drip_2.wav · drip_3.wav · drone_loop.ogg · exchange_fan.wav · flashlight_click.wav · flashlight_die.wav · fuse_insert.wav · fusebox_open.wav · generator_loop.ogg · generator_pull.wav · generator_sputter.wav · generator_start.wav · ghost_steps.wav · heartbeat_loop.ogg · impact.wav · keypad_beep.wav · keypad_err.wav · keypad_ok.wav · knock.wav · lamp_creak.wav · light_buzz_loop.ogg · light_on.wav · light_pop.wav · metal_bang.wav · nurse_bell.wav · nurse_buzzer.wav · paper.wav · phone_ring.wav · pickup_item.wav · pickup_key.wav · power_hum_loop.ogg · rain_loop.ogg · sample_seal.wav · scream.wav · sheet_rustle.wav · sliding_door.wav · spark.wav · step_1.wav · step_2.wav · step_3.wav · step_4.wav · step_t_1.wav · step_t_2.wav · step_t_3.wav · step_t_4.wav · stinger.wav · stores_vent.wav · tape_start.wav · thunder_1.wav · thunder_2.wav · thunder_3.wav · ui_hover.wav · wheelchair_roll.wav · whisper.wav · wind_gust.wav · wind_loop.ogg

## music

chase_theme.ogg · end_theme.ogg · menu_theme.ogg
