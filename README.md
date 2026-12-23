# Road Rage

![A rival flying over the bridge: Wall Takedown](docs/hero.jpg)

**Pedal to the medal and meddle on the metal!** Set a marker anywhere on the map and race to it against five rivals who want you off the road. Take out enough of them before the finish for bronze, silver or gold.

It starts from an app on your phone, and the race clock, map route and big titles are the game's own.
*Offline single player. Tested with GTA VI 1.0.2.1 and VISE 0.9.8.*

## Start a race

Get in a car, set a marker on your map and open **Road Rage** on your phone.

| The app | Your race | Drift handling |
| :---: | :---: | :---: |
| ![The Road Rage icon on the phone](docs/app_tile.jpg) | ![Distance, lives and takedown targets](docs/app.jpg) | ![Choosing the drift handling](docs/app_drift.jpg) |
| Last icon on the home screen. | Distance, lives, targets and your best result on this route. | Press up to reach it, then left or right. |

![Get ready](docs/get_ready.jpg)

The race follows the GPS route. Stray too far and you're put back on it. Traffic, police and weapons are off until it's over, and your fuel doesn't drop.

To quit, press **Cancel event** in the app or get out of the car.

## Race

![Rivals on the highway](docs/race.jpg)

White dots are rivals, the pink one is the next checkpoint. Some race ahead and block you, the others hunt you from behind. At the bottom right: how far along the route you are, your takedowns and the next medal's target, and your time.

| Slam! | Rubbin' |
| :---: | :---: |
| ![Slamming a rival](docs/slam.jpg) | ![Rubbing against a rival](docs/rubbin.jpg) |

Slam, ram and grind rivals until they break, or push them into something solid. They do the same to you: **Critical Damage** means the next hit could be the last.

## Takedowns

| Into the wall | Keep going |
| :---: | :---: |
| ![Wall Takedown](docs/wall_takedown.jpg) | ![Takedown 2 In A Row](docs/in_a_row.jpg) |
| The camera follows the wreck while your car holds its lane. Nothing can hurt you meanwhile. | Another one within 8 seconds makes it 2, then 3 in a row, then a **Hot Streak**. |

## Wrecked? Aim.

![Steering your own wreck, with arrows and a timer](docs/wrecked.jpg)

Your wreck isn't out of the fight. **Steer left or right** to throw it at a rival while the pink line runs out.

![Wrecking Ball](docs/wrecking_ball.jpg)

Hit one and it's a **Wrecking Ball**. It counts towards your medal, once per wreck, but you don't get the life back.

Every wreck costs a life, and longer routes give you more of them. **Lose the last one and your car blows up for real, with you in it.** Don't bring a car you'd miss.

## Finish

![Bronze](docs/finish.jpg)

The app keeps your best result for every route: medal first, then takedowns, then time.

## Drifting

At speed, **brake and steer together** to break the tail loose, then hold the slide with gas and steering. Flick the other way to swing straight into the next one.

| Setting | What it does |
| --- | --- |
| **Road Rage** | Arcade handling and drifts in races only |
| **Always** | The same steering and drifts in any car you drive |
| **Off** | No drifts |

## Install

1. Download `Road-Rage-1.0.zip` from Releases.
2. Close the game.
3. Unzip it into your `vodka-win64` folder, so that `scripts` merges with yours. VISE's own `scripts\lib` has to be there.
4. Start the game and load your save.

| File | Description |
| --- | --- |
| `scripts\road_rage.luau` | The mod. The list at the top has every setting, with a note on each |
| `scripts\road_rage\` | Pictures for the banners and the phone app |
| `scripts\road_rage\sounds\` | Empty, for your own sounds |

**To remove the mod,** close the game and delete `road_rage.luau` and the `road_rage` folder. Your results are in `scripts\.data\road_rage.json`.

## Add your own sounds

The mod comes without sounds and works fine without them. To hear a ding on every takedown, put WAV files with these names in `scripts\road_rage\sounds`:

| File | When it plays |
| --- | --- |
| `takedown1.wav` to `takedown4.wav` | A takedown, the second and third in a row, a Hot Streak |
| `hit.wav` | You hit a rival |
| `hurt.wav` | A rival hits you, or Critical Damage |
| `light.wav` | Air, Near Miss, Crash Escape |
| `wrecked.wav` | Your own wreck |

You don't need all of them. Whatever is missing stays silent.

**The easy way:** `make_sounds.bat` cuts your files to length, makes them equally loud and turns one takedown sound into four rising ones.

1. Get [ffmpeg](https://ffmpeg.org) and put `ffmpeg.exe` in the `sounds` folder.
2. Put your sounds or videos in a folder of their own and name them `takedown`, `hit`, `hurt`, `light` and `wrecked`.
3. Drag that folder onto `make_sounds.bat`, then start the game.

Too loud or too quiet? Change `sound_v` near the top of `road_rage.luau`.

## Known limits

- The race takes whatever route the GPS picks, so a dirt track can turn up on the way.
- Some cars slide much better than others.
- The marker has to be at least 450 m away.

## Credits

How the app gets onto the phone comes from [OberDriver](https://github.com/armaku-mods/OberDriver) by armaku (MIT). The app's letters are [Inter](https://github.com/rsms/inter), the banners' are [Barlow Condensed](https://github.com/jpt/barlow) (both SIL Open Font License). The licences are in `scripts\road_rage`.

A free fan mod, not affiliated with Rockstar Games or Take-Two.
