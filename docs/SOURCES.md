# Sources and licenses

Everything here can be used in a game that is sold. Nothing was bought.

| What | Source | License | What it asks of us |
|---|---|---|---|
| Engine | Godot 4.8 | MIT | Notice in credits (done) |
| Bodies, clothes, hair, skins | MakeHuman and MPFB assets | CC0 | Nothing; credited anyway |
| Some walk, dance, sit and frisbee moves | CMU motion capture database, BVH conversion by B. Hahne | Free for commercial products | Do not resell the raw data; acknowledgement in credits (done) |
| Drumming, bongo, bike, pedal, hula, hacky sack moves | Made here | Ours | |
| Trees | ez-tree by Daniel Greenheck | MIT | Notice in credits (done) |
| Bark | Poly Haven; TextureCan | CC0 | Nothing |
| Map shapes | OpenStreetMap through Overture Maps | ODbL | Credit (done); `park.json` must stay under ODbL |
| Terrain | USGS 3DEP | Public domain | Credited |
| Mountain skyline | Terrain Tiles on AWS (USGS, SRTM) | Open, attribution | Credited |
| Fonts | Shrikhand, VT323, Barlow | OFL 1.1 | License files ship with the game (done) |
| Six Discman songs (State Street Skank to Hill North of the Pond) | Composed here, played with MuseScore General and FluidR3 SoundFont samples | Songs ours; samples MIT | Notice in credits (done) |
| Four more Discman songs, drums, bongos, all sounds | Made here | Ours | |
| Logo and icon | Drawn for this game (lettering in Shrikhand) | Ours | |
| Rides, boats, horses, animals, buildings, ground textures | Made here | Ours | |

## Check before the Steam release
- The leaf pictures and two of the bark pictures arrive inside ez-tree. The leaf pictures' original photographer is not stated. Replace them or get confirmation.
- (Checked 23 Dec 2026: TextureCan terms say CC0, commercial use allowed.)
- "Tracy Aviary" and "The Chase Mill" are names of real places. The game does not show them on signs.

## Guesses in this version
- The drum circle's exact spot, and the seat plan of the rides on the plaza.
- Ride colors, sizes and prices ($2 rides, $4 boats, $1.25 popcorn, $1.50 snow cone).
- The ferris wheel had eight carriages according to a 2002 report; the rest of its look is invented.
- The mountains are drawn 1.75 times taller than life so they show above the trees.
- What people say.

## Graphics pass, 2026-12-24
- `assets/tex/*_m.png` and `assets/tex/d_*.png` (occlusion, roughness, height and small bumps): made here by `asset_tools/maps.py` from our own textures and noise.
- `assets/trees/bark_*_m.png`: made the same way from the bark pictures already listed above, same license as those.
- Caustics, pool, water and mirror code: written for this game.

## Neighborhood, store, Raven and the rest, 2026-12-24
- Streets, buildings and sidewalks outside the park: OpenStreetMap and Overture Maps (ODbL). `town.json` must stay under ODbL, like `park.json`. Ground heights: Terrain Tiles on AWS.
- House styles and share of brick follow the Liberty Wells historic survey. Building ages for single houses are unknown (the county parcel server could not be reached), so which house gets which style is a guess.
- A real chain store stood at 510 East 1300 South. "Lucky Penny Food Mart", its look, its goods and its people are invented; no chain's name, colors or product names are used.
- Four lines from The Interpretation of Dreams, A. A. Brill's 1913 translation (public domain in the US), checked against Project Gutenberg ebook 66048. The later Strachey translation is still protected; do not quote it. Copyright runs longer in some countries, and Brill died in 1948.
- "Brother Bear" is also the title of a 2003 Disney film. The character here is unrelated; worth a thought before the store page uses the name.
- The families, their goods, all sayings, thoughts and conversations: written for this game.
- Store bell, car, horn and the deep hum: made here.

## Version 0.5: buildings, aviary, sounds
- Room plans, staff rooms and the furniture in every park building are our own design. Which buildings stood there, their size and use come from the map and the research notes (research/interiors.md); no floor plans were found.
- The aviary's list of birds comes from published accounts named in research/aviary.json. Where most cages stood in July 2000, the shape of the round pavilion inside, and the exact kinds of some hornbills, owls and pond ducks are guesses. Do not present them as fact on the store page.
- All keepers, volunteers and presenters are made up. No real staff are named or shown.
- "Tracy Aviary" is a real organization with its own name and signs. Ask it for permission, or rename it, before selling on Steam.
- Bird models: asset_tools/birds.py. Bird voices: asset_tools/birdsong.py. Paddleboat, playground, pool, tennis, pond and carnival waltz sounds: asset_tools/places_audio.py. All made by our own scripts, no recordings used.

## Version 0.6: "Ten past five", evening and night
- The Sunday Club, its six members, the big drum, the notebook, the tape, the 1969 gathering and the photograph are invented. The photograph (`assets/tex/sunday_club.jpg`) is a picture of our own game models. No real person is shown.
- True: July 20, 1969, the day of the moon landing, was a Sunday.
- Sunset about 8:55 pm and moonrise about 9:15 pm on July 16, 2000 are our own calculations for the park. The moon was full, with a total eclipse that day (over before the evening here): https://eclipse.gsfc.nasa.gov/LEmono/TLE2000Jul16/TLE2000Jul16.html
- A strong solar storm on July 14 to 16, 2000 pushed northern lights far south: https://en.wikipedia.org/wiki/Bastille_Day_solar_storm . That they were seen from Salt Lake City is NOT established; the faint glow in the game is a liberty.
- Liberty: the moon stands further south than it really rose, so that it clears the trees.
- Evening music, the drum called Grandmother and the crickets: asset_tools/sunset.py, with samples from the MuseScore General and FluidR3 SoundFonts (MIT, notice in the credits). Checked by measurement only.
