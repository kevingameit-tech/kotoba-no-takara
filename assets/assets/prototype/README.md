# assets/prototype/

Art and sound exported from the team's browser prototype **proto-22** (`~/projects/kt-play/index.html`, live at
https://kevingameit-tech.github.io/kotoba-no-takara-play/, sha256 `acc25717…539d0`, exported 2026-11-05).
In the prototype nothing is a file: every sprite, tile, building, backdrop and sound is drawn or synthesised by code.
These files are those drawings, rendered once by the prototype's own functions (Playwright + a local copy), so the
Godot port can look and sound exactly the same.

Origin and licence: made by the Kotoba no Takara team (the prototype's code draws them), same licence as the repo
(MIT, see `LICENSE`). Nothing here comes from a third party. CREDITS.md needs one row for this folder (owner: David).

The full spec of chapter 1 (flow, rules, timings, which Godot owner does what): `docs/prototype/spec_cap1.md`.

## Import settings in Godot

- Textures: the project default is already Nearest (`default_texture_filter=0`). Keep mipmaps off. Never scale by
  a non-integer factor on the map (camera zoom 2 = the prototype's 320x180 view in the 640x360 base size).
- Music WAVs: set **Loop Mode = Forward** on import (each file is exactly one seamless loop). SFX: no loop.
  QOA compression on import is fine.

## What is where

| Path | What | Size |
|---|---|---|
| `sprites/<name>.png` | every `SPRITES` entry in its **map form**: 1 px per art pixel, transparent, with the dark outline the map adds (every empty pixel touching a solid, not dark colour gets that colour darkened by 58 %; `bubble` has none) | 16x16 (heart 7x6, bubble 10x9, torii 16x11, scroll 16x9) |
| `sprites/raw/<name>.png` | the same without the outline | same |
| `sprites/hd/<name>.png` | the **big form** used in dialogues, battles, the title, menus: Scale2x + light top-left, shade bottom-right, outline. `tengu` and `kyuubi` are hand-drawn 32x32 (`HD_ART`). Shown at 4x (battle/dialogue actors) | 32x32 (heart 14x12) |
| `sprites/sprites.json` | every sprite: size, palette, pixel rows, meaning, chapter 1 flag, how it animates; the hero builder data (`HERO_BASE`, `HERO_LEGS`, `HERO_HAIR`, colours) | |
| `sprites/p_<dir>_<f>.png`, `hero.png` | the hero with the default look (short hair, colour 1, skin 1, outfit 0): 4 directions x 3 frames (`f0` = standing) | 16x16 |
| `sprites/hero_variants/hair_<style>/`, `gear_<id>/` | the same 12 frames + `hero_hd.png` for each hair style and for each piece of gear worn alone | 16x16, 32x32 |
| `sprites/extra/train.png` | the Tokyo commuter train (5 cars of 32x28, 2 px apart) | 170x30 |
| `maps/<id>.png` | each map exactly as the game draws its ground layer (tiles + buildings/objects, baked together, signs with all letters) | 16 px per tile |
| `maps/tokyo_letters_stolen.png` | Tokyo at the start of chapter 1: every hiragana on the shop signs drawn as a grey dot `・` | 960x704 |
| `maps/<id>.json` | rows, `blocked` grid (`#` = blocked, after objects), doors, objects (tile boxes), people/signs/chests (`places`), story stations, room exits, town gates/exits, crowd spots, pigeons, vending machines, signboards | |
| `maps/layers/<id>_ground.png`, `<id>_objects.png` | the same map split in two layers (tiles only; objects only, transparent). `ground` + `objects` = `<id>.png` (checked: 0 pixels differ) | |
| `maps/layers/tokyo_objects_letters_stolen.png` | objects layer with the stolen letters | |
| `maps/layers/tokyo_crossings_*.png` | the level-crossing posts and barriers (open; closed with lamp A lit; closed with lamp B lit). Drawn over the map, under people | 960x704 |
| `maps/x4/tokyo.png`, `x4/terakoya.png` | 4x renders (the signboard kana are drawn with a font at screen scale; read them here) | |
| `scenes/<name>.png` | the side-view backdrops of dialogues and battles at native size; `scenes/x4/` = exactly the game's canvas (drawn at 4x) | 192x112, 768x448 |
| `scenes/scenes.json` | which scene is used where, their tile rows and objects | |
| `ui/icons/<name>.png`, `icons.json` | the 8x8 pixel icons of buttons and menu tabs (white, tint them) | 8x8 |
| `ui/speaker.svg` | the prototype's `SPEAKER_SVG` (index.html), the speaker of "Ascultă" and of a Japanese line; imported at scale 0.5 (12 px) | 24x24 |
| `ui/goal_arrow_1x.png`, `_4x.png` | the gold arrow that points to the next goal on the map | 16x16, 64x64 |
| `audio/sfx/<name>.wav` | all 56 sound effects, rendered offline with the prototype's synth | 44.1 kHz mono |
| `audio/music/<name>.wav` | the 7 music loops (title, town, school, field, battle, boss, boss2) | 32 kHz mono |
| `audio/audio.json` | the synth parameters of every sound and loop, which music plays where | |

Chapter 2 (Kyoto) and 3 (Nara) maps and scenes are included too (`kyoto*`, `nara`, `kyoto_*`/`bamboo`/`inari`/`nara_*`
scenes): the JSON files say `"chapter"`.

## Not files (drawn live in the prototype, see the spec)

Water glints, the train's position, crossing lamps blinking, the day/night tint, rain and cherry petals, street-lamp
glows at night, the foe bobbing, the "!" bubble bobbing, the gold goal arrow's position, every battle effect (the
letter shot, sparks, flashes, claw marks, the yokai moves' full-screen pictures), the notebook paper and all windows
(CSS). Their exact rules and numbers are in `docs/prototype/spec_cap1.md`.
