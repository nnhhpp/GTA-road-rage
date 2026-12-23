SOUNDS FOR ROAD RAGE

The mod comes without sounds and works without them. To add your own, put WAV files with these names in this folder
(scripts\road_rage\sounds):

  takedown1.wav   a takedown
  takedown2.wav   the second in a row
  takedown3.wav   the third in a row
  takedown4.wav   Hot Streak
  hit.wav         you hit a rival: Slam, Ram, Rubbin', Great Grindin', Dueling
  hurt.wav        a rival hits you: Nudge, Extreme Shunt, Critical Damage
  light.wav       Air, Near Miss, Crash Escape
  wrecked.wav     your own wreck

Any of them can be missing: that one just stays silent. 16-bit WAV, 48 kHz, under 3 seconds works well.
New files are used the next time the mod loads (start the game, or save road_rage.luau).

THE EASY WAY
make_sounds.bat turns any sound or video into these files: cut to length, equally loud, and the takedown in four rising pitches.

  1. Get ffmpeg from ffmpeg.org and put ffmpeg.exe in this folder (or have it on the PATH).
  2. Put your files in a folder of their own and name them takedown, hit, hurt, light and wrecked (wav, mp3, ogg, flac, m4a, mp4, mkv ...).
  3. Drag that folder onto make_sounds.bat.

Louder or quieter: sound_v near the top of road_rage.luau (0.8 = normal, up to 4). sound = 0 turns them all off.
Please don't share sounds that aren't yours.
