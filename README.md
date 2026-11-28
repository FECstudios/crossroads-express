# Crossroads Express

A tiny train trip across Europe, made of even tinier games.

Have some fun while traveling from Berlin to Milan!

**[Play it in your browser](itch link)**
(no download needed)

![gameplay](media/gameplay.gif)

## The games

| Game | What you do |
|---|---|
| PUNCH! | Hole punch the ticket at the correct place |
| SWITCH TRACKS! | Redirect the train to the correct station. Do NOT the cows |
| CATCH THE TRAIN! | Click to jump over bags and catch your train |
| PACK! | Tidy up your suitcase |
| DON'T FALL ASLEEP! | Click fast to keep your eyes open on the train. |
| DODGE THE COWS! (boss) | Ten seconds, three tracks, a lot of cows. Make all cows survive. |

Everything is mouse or touch. One click is usually enough, the hard part is when.


## Contributing

1. Get [Godot 4.4 or newer](https://godotengine.org/download) (we use 4.7).
2. Clone the repo and open `project.godot`.
3. Press F5.

To try just one microgame, open its scene in `games/` and press F6. It runs on
its own, prints the result and restarts.

**Adding a microgame**

Every microgame is a scene in `games/kuzey/` or `games/ozgur/` whose script
`extends Microgame` (see `core/microgame.gd`). Set `prompt` and `duration` in
`_init()`, start your game in `_start()`, and call `end(true)` or `end(false)`.
The hub finds new scenes by itself, nothing else to register.

*This section was written by Claude*

## Credits

Art and fonts from other people, check sources:
[CREDITS.md](CREDITS.md):

- Trains: [Pixel Train](https://kooky.itch.io/pixel-train) by Kooky (CC BY 4.0)
- Hills and sky: [VISTA](https://najjar320.itch.io/vista-parallax-backgrounds) by najjar320 (CC0)
- Hearts: [Pixel Healthbars and Hearts](https://unbreaded.itch.io/pixel-health) by unbreaded (CC0)
- Font: [Public Pixel](https://ggbot.itch.io/public-pixel-font) by GGBotNet (CC0)
- Icons: [1-Bit Pack](https://kenney.nl/assets/1-bit-pack) by Kenney (CC0)
- [Tiny Trains](https://kaawan.itch.io/tiny-trains) by Kaawan (MIT)
- Sounds: retro blip by driken5482, 8-bit power up by chisper, 8-bit fail by make_more_sound, all from [Pixabay](https://pixabay.com/sound-effects/) (Pixabay Content License)

## License

Code is [MIT](LICENSE). The third-party art above keeps its own license.
