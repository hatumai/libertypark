<p align="center">
  <a href="docs/media/trailer.mp4"><img src="docs/media/cover.jpg" alt="Liberty Park: a summer Sunday in Salt Lake City, July 16, 2000"></a>
</p>

<p align="center">
  <b>It's Sunday, July 16, 2000, and you have nowhere to be.</b><br>
  A 3D game about one afternoon in Liberty Park, Salt Lake City.
</p>

<p align="center">
  <a href="https://github.com/hatumai/libertypark/releases/latest"><b>Download for Linux, Windows or Mac</b></a>
  &nbsp;·&nbsp;
  <a href="docs/media/trailer.mp4"><b>Watch the trailer</b></a>
  &nbsp;·&nbsp;
  <a href="#how-to-run-it"><b>How to run it</b></a>
</p>

<p align="center">
  <a href="docs/media/trailer.mp4"><img src="docs/media/preview.webp" alt="Clips from the trailer: the ferris wheel, the drum circle, a paddleboat, and then something stranger" width="720"></a>
</p>

## Your afternoon

- **Follow the drums.** The circle is at the foot of the hill, and there's an open pair of bongos.
- **Ride everything.** Ferris wheel, carousel, chain swings, and paddleboats on the pond.
- **Talk to anybody.** Everyone in the park has something to say, and some of them need a hand.
- **Visit the birds.** The aviary has 28 exhibits and 81 kinds of birds.
- **Open every door.** You can walk into every building in the park. The staff rooms take a key.
- **Put your headphones on.** The Discman has original songs, and it plays your own music too. Jog too long and the CD skips.
- **Film it.** Press C for the camcorder.
- **Take the book.** Somebody in a black trench coat, over on the lawn, has one for you.
- **Check the time.** It's ten past five. It has been for a very long time. Ask around at the drum circle.

<table>
  <tr>
    <td><img src="docs/media/drum-circle.jpg" alt="People dancing in the middle of the drum circle"></td>
    <td><img src="docs/media/ferris-wheel.jpg" alt="The ferris wheel against a blue sky"></td>
  </tr>
  <tr>
    <td><img src="docs/media/paddleboat.jpg" alt="A paddleboat out on the pond"></td>
    <td><img src="docs/media/talking.jpg" alt="Asking someone on the path for bus money"></td>
  </tr>
  <tr>
    <td><img src="docs/media/bongos.jpg" alt="Playing the bongos at the drum circle"></td>
    <td><img src="docs/media/camcorder.jpg" alt="The promenade through the camcorder"></td>
  </tr>
</table>

## How to run it

Get the zip for your computer from the [latest release](https://github.com/hatumai/libertypark/releases/latest) and unzip it.

| | |
|---|---|
| **Linux** | Run `LibertyPark.x86_64`. |
| **Windows** | Run `LibertyPark.exe`. Windows may warn that the publisher is unknown. |
| **Mac** | Open "Liberty Park 2000". The first time, macOS will refuse. Go to System Settings, Privacy & Security, scroll down and choose Open Anyway. |

**Older or slower computer?** Set Graphics to Low on the first screen. If it's still slow, run `older-laptop.sh` on Linux or `older-laptop.command` on a Mac.

The game saves by itself. "Carry on" on the first screen picks up where you left off.

## Controls

| Key | What it does |
|---|---|
| `W` `A` `S` `D`, mouse | Walk, pedal, steer, look around |
| `E` | Use, talk, get on, get off |
| `Shift` / `Space` | Jog / jump |
| `Q` / `R` | Discman on or off / next track |
| `C` / `P` | Camcorder / save a photo |
| `V` | First or third person |
| `F` | Toss popcorn |
| `B` | Read what's in your pocket |
| `N` | Open the notebook |
| `T` | Talk while you're on a ride or a boat |
| `Esc` | Pause |

At the bongos: left click low, right click high, `Space` slap, `F` bass. Gamepads work too.

<details>
<summary><b>For developers</b></summary>

Made in [Godot 4.8](https://godotengine.org) with GDScript. Open this folder in Godot and press F5.

- `scripts/`, `shaders/`, `assets/`: the game.
- `tools_dev/`: scripted play tests. Example: `godot --headless --path . -- --play --only=walk,ferris,boat,bongo`
- `asset_tools/`: the scripts that made the people, trees, map, sounds and animals. Their paths point at the machine they ran on (`/home/user/...`) and need editing before you rerun them.
- `docs/SOURCES.md`: where everything came from, and the licenses.

</details>

## License

Copyright (c) 2026 hatumai. Free for noncommercial use: play it, share it, change it, but don't sell it.

- **Code** (`scripts/`, `shaders/`, `scenes/`, `tools_dev/`, `asset_tools/`): [PolyForm Noncommercial 1.0.0](LICENSE.md)
- **Original art, music, sound and writing**: [CC BY-NC 4.0](LICENSE-ART.txt)
- **Made by others**, under their own terms: map data (`assets/data/park.json`, `assets/data/town.json` and `docs/layout.json`, [ODbL](https://opendatacommons.org/licenses/odbl/1-0/)), fonts (OFL 1.1), Godot, ez-tree and the instrument samples (MIT), MakeHuman and bark pictures (CC0), and CMU motion capture. See [CREDITS.txt](CREDITS.txt) and [docs/SOURCES.md](docs/SOURCES.md).

## Credits

The park is modelled on the real one, using map data © [OpenStreetMap](https://www.openstreetmap.org/copyright) contributors and terrain from the U.S. Geological Survey. The people are invented. The full list of credits is in [CREDITS.txt](CREDITS.txt).

This game is not affiliated with Salt Lake City, any real aviary, or any ride or product maker.
