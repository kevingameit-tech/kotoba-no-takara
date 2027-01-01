# Chapter 1 as the prototype plays it (spec for the Godot port)

Source: the browser prototype **proto-22** (one file, `~/projects/kt-play/index.html`, a copy is in
`docs/prototype/source/kt-play_proto-22_index.html`; live: https://kevingameit-tech.github.io/kotoba-no-takara-play/;
sha256 `acc25717cc24260fd51a806900c2ef908d2c146f9002109da5746fd4167539d0`, the live page and the local file are identical).
Everything below was read from that code and checked by playing the live page (screenshots in `img/`).
Line numbers `L1234` point into the copy in `source/`. The CSS alone is in `source/prototype_styles.css`.

Owners (from `docs/contracts.md`): **David** = `world/` (maps, player, NPC, DialogueBox, SceneRouter, steps routing),
**Ioana** = `battle/`, **Mariana** = `ui/`, `i18n/`, `fonts/` (title, menus, theme, HUD, screens), **Kevin** = `data/`, `quiz/`
(texts, pools, QuizEngine, pre/post test, telemetry catalog). Each section ends with an owner line.

Companion files:

| File | What |
|---|---|
| `texts_cap1.md` | every chapter 1 text in play order: RO, EN, ja, romaji, set_flag, with **data** (already in `data/`) or **proto** (missing) |
| `data/prototype_ui.csv` | the 719 UI strings (`keys,en,ro`, same columns as `i18n/ui.csv`; keys still need the `MENU_/BATTLE_/WORLD_/UI_` prefixes) |
| `data/prototype_dump.json` | every table of chapter 1 as JSON: steps, stations, enemies, wild yokai, places, quests, items, skills, gear, achievements, words, specials, constants, UI |
| `data/texts_glossary.json` | `ja_tr` (meaning of each Japanese line, 274), `gloss` (tap-a-word dictionary, 467), `terms` (53), `items` (hiragana with mnemonics), `words` (118) |
| `data/prototype_dump_ch2_ch3.json` | the same for chapters 2 and 3 (section 11) |
| `data/layout_1280x720.json` | measured boxes, fonts and colours of every main UI piece at 1280x720 (divide by 2 for 640x360) |
| `data/css_animations.md` | every CSS animation/transition (selector, duration, easing, delay) and every keyframe of the prototype |
| `img/NN_*.png` | 1280x720 screenshots of the live prototype (`50_`/`51_` are a phone held upright, 390x844); index in section 12 |
| `assets/prototype/` | all art and sound (see its `README.md`) |
| `.gdignore` | keeps Godot from importing this folder (screenshots, CSV, HTML) |

---

## 1. The ten numbers to remember

| What | Value |
|---|---|
| Base resolution | the prototype is a 16:9 screen; the map shows **320x180 art pixels** (20 x 11.25 tiles of 16 px) at an integer scale. Godot 640x360 + `Camera2D.zoom = 2` gives exactly this. Phone held upright: 208x240 art px (Godot: rotate-your-phone overlay instead) |
| Tile | 16x16 px, sprites 16x16, big sprites 32x32 (`sprites/hd/`) |
| Walking | **140 ms per tile**, grid movement, 4 directions, 3 walk frames |
| Typewriter | a tick every **30 ms**, **2 visible characters per tick** (spaces are free), a `type` blip every 4th character; a press while typing shows the whole text, the next press goes on |
| Battle damage | every right answer hits for **2** (`HIT`), enemy HP is the table value **x2**; critical **x2** (3+ right in a row, or 8 % luck), fire strike **x3**, after peeking in the notebook **half** |
| Hearts | player has hearts, not HP: **5** + 1 per omamori + 1 at level 3 + 1 at level 5 (+ gear). Every enemy blow = **-1 heart** (15 % chance to dodge) |
| Enemy clock | the enemy attacks when its gauge fills: kappa 12 s, kodama 11 s, tanuki 10 s, kappa (2) 10 s, Tengu 10 s (phase 2: 8 s). Wrong answer = it dodges and hits back at once |
| Tengu | HP 20 x2 = **40**; at **<= 50 %** phase 2: pool `c1_boss_tengu_phase2` (17 look-alike kana), clock 8 s, `boss2` music, red storm tint |
| Losing | out of hearts: you **wake up at the terakoya** (map `terakoya` 5,4), **half your mon is lost**, EXP stays, the yokai stays |
| Save | everything is saved on every change (prototype: `localStorage["kotoba-no-takara-proto-v1"]`, the current step is saved **by id**, not by index) |

---

## 2. The look

### 2.1 Screen and scale

- Wide layout (window wider than 640 px and wider than 1.1 x its height): one 16:9 screen, letterboxed in `#07080f`,
  everything positioned in % of that screen (`cqh` = 1 % of its height). Godot: 640x360, stretch `canvas_items`, `expand`.
- **Map**: a canvas of 320x180 art px drawn at `s = round(canvasWidth * devicePixelRatio / 320)` (4 at 1280x720), nearest
  filter. Camera centred on the player (`x*16+8 - 160`, `y*16+8 - 90`), rounded to whole art pixels, clamped to the map
  (maps smaller than the view are centred; the overworld wraps around, no clamp).
- **Scenes** (dialogue, battle, title, restore, treasure): a 192x112 backdrop drawn at 4x (`scenes/x4/`), stretched with
  CSS `object-fit: cover; object-position: center` to the whole 16:9 screen. At 640x360: scale 3.333 (640/192), 13 px
  cut at top and bottom (each 6.7 px). Godot: `TextureRect` `KEEP_ASPECT_COVERED`, centred.
- **Actors** on a scene: the HD sprite (32x32), anchored bottom-centre at `left: x%`:
  dialogue `bottom 31 %`, `height 42 %` of the screen (302 px at 720 = x9.4); battle foe `bottom 37.5 %`, `height 30 %`;
  title `bottom 5 %`, `height 44 %`. Hero at x = 22 %, speaker at x = 74 % (dialogue, restore); title: Kenji 12 %,
  hero 26 %, Tengu 87 %.

### 2.2 Colours (CSS, `:root`)

| Token | Value | Used for |
|---|---|---|
| `--night` | `#151a2e` | page background, bar troughs |
| `--night-2` | `#1f2645` | stage background, chips |
| `--window` | `#0e1120` | old window colour (now only some buttons) |
| `--dq-bg` | `#04050a` | **every window** (Dragon Quest style, v17): black inside |
| `--dq-line` | `#f7f4ec` | window frame, `.who` speaker tag background |
| window frame | 3 px solid `#f7f4ec` (wide: `max(0.55cqh, 3px)`), radius 10 px, outside `0 0 0 2px rgba(0,0,0,0.9)`, shadow `0 8px 18px rgba(0,0,0,0.35)` | `.win`, `.msg`, HUD |
| `--washi` | `#efe6d2` | text |
| `--muted` | `#a6a2b9` | small/secondary text, romaji |
| `--gold` | `#e6b450` | primary buttons, Japanese lines, banners, rewards |
| `--shu` | `#e2573e` | wrong, HP bar, danger |
| `--matcha` | `#8cc66b` | right, done |
| `--ai` | `#3b4f92` | score bars |
| `--ki` | `#5fa8e8` | ki bar, terms underline, frozen gauge |
| `--letterbox` | `#07080f` | outside the 16:9 screen |
| primary button | background `#e6b450`, text `#0b0a12`, border same gold, a ▶ triangle before the label | "Mai departe", "Luptă!" |
| normal button | background `#04050a`, border 2 px `#f7f4ec` (ghost: `#8a8798`), radius 8 px; hover/focus: gold border; focus ring 3 px gold | |
| gauge bar | `linear-gradient(90deg, #e6b450, #e2573e)`; frozen: `#5fa8e8` | |
| bars | height `max(1.8cqh, 8px)`, 2 px `#efe6d2` border, radius 3, trough `#151a2e`; HP fill `#e2573e` (width transition 0.25 s), ki `#5fa8e8` | |
| notebook | paper `#f6efdc`, ink `#24243a`, red margin line `rgba(226,87,62,.55)` 2 px at x 38-40 px, blue rules `rgba(59,111,176,.22)` every 34 px, black binder holes | |

All values: `source/prototype_styles.css` (lines 5-1027 of the prototype).

### 2.3 Fonts (Google Fonts, all SIL OFL 1.1)

| Role | Family | Where |
|---|---|---|
| UI (every Latin/Romanian text) | **Nunito** 500 / 700 / 800 | `--font-ui`, body text |
| Japanese inside text | **Zen Maru Gothic** 500 / 700 | `[lang=ja]`, the gold Japanese line of a dialogue, sign kana on the map (700) |
| Big kana | **Klee One** 400 / 600 | battle question kana, cards, notebook, title logo 言葉の宝, the letter that flies at the foe |
| (declared, unused) | Pixelify Sans 600 | `--font-title` is never applied |

**Conflict with `contracts.md` section 2** (Pixelify Sans + DotGothic16): the prototype is not a pixel font UI.
Mariana and Kevin decide. Sizes (wide layout, x `--ts`: 0.88 small, 1 medium, 1.18 large):
`--s--1` 2.2 % of the screen height (min 11 px), `--s-0` 2.7 % (12), `--s-1` 3.2 % (14), `--s-2` 4 % (17), `--s-3` 5.6 % (22).
At 720 px high: 15.8 / 19.4 / 23.0 / 28.8 / 40.3 px; at 360: 7.9 / 9.7 / 11.5 / 14.4 / 20.2. Measured boxes of each
screen: `data/layout_1280x720.json`.

### 2.4 Motion and timing that are everywhere

| What | Timing |
|---|---|
| Typewriter | 30 ms tick, 2 chars/tick, `type` blip every 4 chars, buttons inside the text hidden until reached, speaker tag not typed. Off with reduced motion |
| Map change | `door` sfx, the map canvas fades opacity 0.2 → 1 in 260 ms, then a toast with the place name (`PLACE_NAMES`) or the room's kana (`ROOM_NAMES`: `てらこや (terakoya) · Școala de scris`) |
| Notices (toasts) | top-centre lane under the HUD, max 2 at once, 3200 ms (place/word toasts `max(2800, chars*60)` ms, achievements 4200 ms); tap closes; they wait while a battle, lesson or menu is open |
| Window entrance | `fade-up` 0.35 s (opacity 0 → 1, translateY 12 px → 0) |
| Idle animations of actors | `breathe` 2 s scaleY 1 → 1.03 (Kenji, hero, NPCs), `float` 2.4 s translateY 0 → -5 % (Tengu, kodama, kyuubi), `hop` 1.6 s |
| Reduced motion | every animation off (`prefers-reduced-motion`) |

### 2.5 Music and sound

Rendered files: `assets/prototype/audio/` (music loops and 56 SFX; `audio.json` has the synth parameters).

| Screen | Music |
|---|---|
| title, story pages, pre/post test, results | `title` (84 bpm, koto-like) |
| Tokyo map, rooms (and dialogues opened there) | `town` (112 bpm) |
| terakoya map, lesson checks, practice, karuta | `school` (96 bpm) |
| overworld | `field` (132 bpm) |
| battle (story and wild) | `battle` (160 bpm); stops when the battle is over |
| Tengu | `boss` (150), phase 2 `boss2` (178) |

Dialogues and cards keep whatever was playing. Sound starts only after the first key press or touch.
Main SFX: `blip` (talk, A), `bump` (blocked step, max every 250 ms), `door`, `encounter`, `shot` + `impact`/`crit`
(right answer), `wrong`, `hit` (you lose a heart), `evade`, `windup` (gauge > 78 %), `lunge`, `phase`, `roar`, `defeat`,
`win`, `level`, `lose`, `coin`, `chest`, `page`, `type`, `kenji`, `heal`, `skill`, `notebook`, `write`, `kan` (crossing
bell every 650 ms when within 9 tiles), `train`, `flap` (pigeons). Japanese text-to-speech (browser voice ja-JP,
rate 0.7 for one kana, 0.85 for words) reads the kana on cards, right answers and "listen" questions; Godot has
`DisplayServer.tts_speak()`.

Owner: Mariana (theme, fonts, toasts), David (map scale/camera), Ioana (battle layout), all (music/SFX calls).

---

## 3. Screen flow

```
Title ── Joc nou / Continuă ──> [first time] "Înainte să începi" (consent + mode) ──> "Cine ești?" (hero)
   ──> (daily stamp card, from the 2nd day on) ──> the current step:
 0 prologue (story, 3 pages) → 1 pretest (10 kana) → 2 portal (story, 4 pages) → MAP Tokyo
 3 intro (Kenji by the tower) → MAP → 4 lesson1 (terakoya: あ row, か row) → MAP (Kenji follows you)
 5 kappa1 (battle, river bridge) → 6 restore1 → 7 greet → 8 greet_practice (greetings)   [7-8 skipped in the test session]
 → MAP → 9 lesson2 (forest) → 10 kodama → 11 restore2 → MAP → 12 lesson3 (field) → 13 tanuki → 14 restore3
 → MAP → 15 lesson4 (pond) → 16 kappa2 → 17 restore4 → MAP → 18 shrine (Kenji + look-alike pairs + Tengu's taunt)
 → 19 tengu (battle, 2 phases) → 20 tengu_after → 21 treasure → 22 end → 23 posttest → 24 epilogue (4 pages) → Results
```

Rule (`advanceFrom`, L9249): after a step, the next step plays **at once if it has the same station**, otherwise the
player goes back to the map and walks to the next station (gold arrow). A dialogue step plays its dialogue ids one after
the other as one conversation. `@pairs` = the look-alike page. The step list is `steps_ch1` in `prototype_dump.json`
(id, kind, dialogue ids, station, `skipShort`). Proposal: put it in `data/` as `data/story/ch1_steps.json` (Kevin).

Stations (where each step happens; the map shows its sprite there, with a red "!" bubble when it is the current step):

| Station | Map | Tile | Sprite | Scene | Steps |
|---|---|---|---|---|---|
| `start` | none | | | | prologue, pretest, portal |
| `town` | tokyo | 36,34 | kenji | town | intro |
| `school` | terakoya | 6,2 | kenji | school | lesson1 |
| `river` | world | 74,52 | kappa | river | kappa1, restore1, greet, greet_practice |
| `forest` | world | 77,44 | kodama (wanders 1) | forest | lesson2, kodama, restore2 |
| `field` | world | 83,52 | tanuki (wanders 1) | field | lesson3, tanuki, restore3 |
| `pond` | world | 88,49 | kappa (wanders 1) | pond | lesson4, kappa2, restore4 |
| `shrine` | world | 96,41 | tengu | shrine | shrine … epilogue |

Lessons 2-4 have the same station as their yokai: walking into the yokai starts the lesson dialogue (Kenji, by then
your follower, speaks it on that station's scene), and the battle follows at once, then the restore screen.

Owner: David (step routing in SceneRouter / world), Kevin (step data).

### 3.1 Title (img `01_title`)

- Stage: scene `shrine` (dusk) full screen, actors Kenji 12 %, hero 26 % (both breathe), Tengu 87 % (float).
- Top window (centred, top 5 %, width min(64 %, 120cqh)): logo **言葉の宝** in Klee One 600, 9 % of the screen height,
  gold; `Kotoba no Takara · Comoara cuvintelor`; the pitch (`title_pitch`) small and muted.
- Bottom window (bottom 6 %, width min(42 %, 78cqh)): primary **Joc nou** (or **Continuă** when a save exists, `S.step > 0`),
  then a row: RO/EN segmented switch, `Sunet: pornit/oprit`, `Muzică: pornită/oprită`, `Ecran complet`, `Pentru profesori`.
- Footer strip (full width, `rgba(7,8,15,0.82)`): `proto_note` + the key list (`keys`).
- Music `title`. Z/Enter = the primary button.
- **Joc nou**: if consent was never given → consent screen (sfx `open`); else straight on (`beginSession`).
- Owner: Mariana.

### 3.2 "Înainte să începi" / "Before you start" (img `02_consent`)

- Title + RO/EN switch; `consent_intro`; three headed paragraphs (gold heads): what is recorded (`consent_what`),
  where it goes (`consent_where`), what the team keeps (`consent_keep`); `consent_off`; a red-framed line
  `consent_u16` ("Ai sub 16 ani? Întreabă un părinte…").
- **Mode** (only while chapter 1 is not finished): label `Cum joci azi?`, two chips **Sesiune de test (30-40 de minute)**
  and **Jocul întreg** (default: the saved mode, else *Jocul întreg*), note `mode_short_note`.
- Buttons: `Înapoi` (back to title, X), `Joc fără statistici` (consent "no": statistics off, the game is the same),
  **`Sunt de acord, începem`** (consent "yes": statistics on). Both save the mode and start the session
  (`session_start` + `chapter_enter` events; events are recorded only when statistics are on).
- **Test session** (short mode, build tag `proto-22-short`): steps `greet` and `greet_practice` are skipped; no
  scarecrow after the lesson checks; no wild battles; story yokai HP x0.6 (min 3, before x2); Kenji's advice offers
  **"Du-mă acolo"** (teleport next to the next station) when it is on another map or more than 2 tiles away.
- Owner: Mariana (screen), Kevin (consent texts, telemetry rules).

### 3.3 "Cine ești?" / "Who are you?" (img `03_hero`)

- Left: big hero (HD) + three small frames (left, up, right) updating live. Right: name (max 12 chars, placeholder
  `Călătorul`), hair (Scurt / Lung / Coc / Țepos), hair colour (6 swatches), skin (5), clothes (6 two-colour swatches).
  Buttons `La întâmplare` (random), **`Începe aventura`**. Also reached later from Menu → Status ("Schimbă înfățișarea").
- The hero sprite is built from rows (`HERO_BASE`, `HERO_LEGS`, `HERO_HAIR`) and palettes (`HAIR_COLORS`, `SKINS`,
  `OUTFITS`, gear `pal` and `over`): data in `sprites/sprites.json` → `hero_builder`; ready frames for every hair style
  and gear in `sprites/hero_variants/`. Default: short hair, colour 1 `#3a2a20`, skin 1 `#f0c8a0`, outfit 0
  (jacket `#2f8a8a`, scarf `#e2573e`, trousers `#2a2230`).
- Owner: Mariana (screen), David (hero sprite builder, used on the map).

### 3.4 Story pages (img `04_prologue`, `08_portal`, `45_epilogue`)

- Black screen, one window in the middle (width min(70 %, 110cqh)): the page text (typewriter), counter `1 / 3`,
  **Mai departe**. Pages: PROLOGUE (3), PORTAL (4), EPILOGUE (4). Text: `texts_cap1.md` section 1. Music `title`.
- Owner: Mariana (or David with DialogueBox), texts Kevin.

### 3.5 Pre-test (img `05`, `06`, `07`) and post-test (img `44`)

- 10 questions, one hiragana from each row, form **A** (`c1_test_a`) or **B** (`c1_test_b`), the pre-test picks one at
  random, the post-test takes the other. A fresh QuizEngine with an empty state (nothing goes into the Leitner boxes).
- Intro page: title `Cartea: test inițial` / `Cartea: test final`, `Forma A`, intro text, button **Începe testul**.
  Question page: `Cartea: test inițial · Forma A`, `Întrebarea 1 din 10`, 10 dots (filled = answered), `Cum se citește?`,
  the kana (16 % of the screen height), 4 choices (keys 1-4). **No feedback**: `page` sfx, next question at once.
  End of pre-test: `pre_done` + Mai departe. The post-test goes straight on to the epilogue.
- Events: `pretest {form, score, n_items}`, `posttest {form, score, n_items, pre_form, pre_score}`.
- Look: the window is meant to be a cream "book" (`.book`: washi background, dark text, red `#e2573e` primary button,
  `#fbf6ea` choices) on a brown radial background (`#3a2f22 → #0d0b08`). **Bug in proto-22**: the later v17 rule that
  makes every window black also hits the book, so its dark title and intro text are almost invisible (see the
  screenshots). Recommendation: use the intended cream book.
- Owner: Kevin (`quiz/pre_post_screen`).

### 3.6 Tokyo, the start (img `09`, `10`, `12`, `13`)

- The player appears at **tokyo 38,34 facing up** (`TOKYO_START`), next to the red tower; Kenji stands at 36,34 with
  the "!" bubble. HUD: objective `Vorbește cu Kenji-sensei, lângă turnul roșu.`
- The city's signboards show every hiragana as a grey dot `・` (`maps/tokyo_letters_stolen.png`): rows come back with
  restore1-4 (a,k / s,t / n,h,m / y,r,w,ん), so えき is readable after the first kappa, すし after the kodama, みせ after
  the tanuki, the rest after kappa 2.
- Walking into Kenji (or facing him + A) starts step 3 (`c1_intro_kenji` + `p1_intro_letters`, 12 lines).
  After it: objective "go to the terakoya (sign てらこや), west of the tower"; the HUD shows Kenji's advice button.
- The terakoya building is at tokyo 16,26 (6x4 tiles), door 19,29. Inside, Kenji waits at 6,2 (step 4).
- Owner: David.

### 3.7 The map: rules (img `12`, `13`, `22`, `36`, `54`-`57`, `64`, `65`)

- **Movement**: one tile per step, 140 ms, linear. Holding a direction keeps walking; a short tap still moves one tile;
  pressing a direction turns the hero even when the step is blocked (`bump` sfx). Frame: while a step is in its first
  half `p_<dir>_1` or `p_<dir>_2` (alternating every step), otherwise `p_<dir>_0`.
- **Follower**: after lesson 1, Kenji walks one tile behind (he takes the tile the player just left). Facing him + A =
  his advice.
- **Blocking**: tiles `~ _ ^ M T P K R W x b j` (`BLOCKING_TILES`) plus object footprints (`blocked` grid in each map
  JSON; doors are holes in it). People cannot stand where it is blocked.
- **Interact** (A = Z / Enter / Space): the thing on the faced tile; across a shop counter (blocked tile) the NPC
  behind it. Walking into a station yokai or Kenji at his station starts the step directly. A prompt at the bottom
  centre names the action (`A · vorbește`, `luptă`, `rejoacă`, `citește`, `deschide`, `cumpără ceai (8 mon)`, `învață`,
  `trage un bilet`).
- **Doors**: stepping on a building's door tile enters its room at room tile 5,7 facing up; stepping on a room's red
  mat `D` goes back out to the tile under the door, facing down. Walking off the edge of Tokyo (or a village) goes to
  the overworld at its exit (Tokyo → world 66,53 facing down). Stepping on world 66,52 enters Tokyo at 30,42 facing up.
- **Signs** (wooden posts, `sign` sprite): stolen letters → big dots + `sign_stolen`; readable → page 1 the word
  in gold kana + `Poți să citești semnul? Încearcă singur, apoi apasă A.`, page 2 `eki · gară`; the word goes into the
  notebook (toast "new word").
- **Message box** (bottom, 3 % margins, max 50 % high): optional speaker tag, optional big gold kana line, the text or
  a dialogue line (ja + romaji + meaning), typewriter; buttons `Mai departe` / `Închide`, or `Nu` + a confirm label;
  B/X/Esc closes. Reading questions sit inside it on one row (`Cuvântul 1 din 1`, the word, 4 choices, keys 1-4).
- **HUD**: top left the objective (`obj_<station>`, small DQ window) and under it `◎ Azi n/15` with a gold bar (the daily
  goal, from the first lesson on); top right `Meniu [M]`, under it `Sfat [K]` (after the intro) with a red badge = letters
  due for review; the gold goal arrow (section 6.4); notices lane.
- **Kenji's advice** (K, or the Sfat button, or talking to the follower): pages = objective + `Urmează săgeata aurie:
  îți arată drumul.`; letters due; one tip (a quest in progress, an open request, "tap words", "talk to people", "buy an
  onigiri", or tips 0-3 in turn); last page `Mult succes!` / `がんばって！`. Test session: a `Du-mă acolo` button.
- **NPCs**: lines from `PLACES` (`texts_cap1.md` section 3). `wander: n` = a random step every 1.2-3.6 s (slow ones
  1.6-4 s and 280 ms per tile, only on `k . s , : L = t f c n` tiles) within n tiles of home. Dogs (`follow: 5`) trot up
  to you within 5 tiles and go home. Pigeons fly off when you come within 2 tiles (`flap`), come back after 14-24 s.
  The 24 Tokyo passers-by (`CROWD_SPOTS`) cycle the 10 crowd sprites; their lines are in section 4 of `texts_cap1.md`
  (half of them talk about the stolen letters until all 4 restores are done). Every third one greets by the time of day.
- **Day and weather** (outdoors only): an 8-minute day from the clock (`Date.now() % 480000`): morning < 12 %, day < 62 %,
  evening < 74 %, then night; the scene is multiplied by a colour (`SKY_KEYS`: warm morning, white day, orange evening,
  `rgb(142,152,210)` night); at night street lamps glow (radius 48 px) and the hero carries a small light (40 px).
  Weather per half-day slot: 16 % rain (darker x0.84, 80 rain streaks), 26 % cherry petals (24 petals), else clear.
- **Water glints**: on `~` and `_` tiles a white 3x1 px glint now and then (period 2.6 s, visible 30 % of it).
- **Tokyo railway**: a 5-car train crosses map row 17 every 18 s (left to right, `sprites/extra/train.png`); the three
  level crossings close ~2 s before it (barriers down, lamps blink every 450 ms, `kan` bell), nobody can step on a
  closed crossing (toast + the word ふみきり), a player caught on it is pushed off.
- **Wild yokai** (overworld only, after the flag `c1_lesson1_done`, not in the test session): on grass, flowers, reeds,
  paddies, hills, forests and sand, after more than 6 steps each step has a 1/14 chance (x gear `enc`): kasa, chochin,
  kitsune or hitotsume by tile (`wild_by_tile`), backdrop by tile (`scene_by_tile`). Their questions come from the
  letters already taught (box 1 more often) and words you can read.
- Owner: David.

### 3.8 Dialogue screen (img `11`, `15`)

- Full-screen scene of the step's station; hero left (22 %), speaker right (74 %; Kenji breathes, Tengu floats).
- Window at the bottom (3 % margins, min height 27 %): speaker tag (white tag, black text: `Kenji-sensei`, `Tengu`);
  the line (`text[lang]`, 3.2 % font); the Japanese (`ja`) in gold Zen Maru Gothic with a small speaker button;
  romaji (muted, small); `= „meaning”` (from `ja_tr`); the hint `Atinge un cuvânt subliniat ca să vezi ce înseamnă.`;
  counter `1 / 12`; **Mai departe** (click anywhere in the window also goes on). Typewriter on the line and the ja block.
- Every Japanese word is underlined (gold dotted; grammar endings/particles grey dotted `#f3d491`); a tap opens a
  small card (word, reading, meaning, kind, listen). Terms in the RO/EN text (kappa, terakoya, yokai…) are underlined
  in blue (`--ki`) and open a term card. Data: `gloss`, `terms`.
- `set_flag`: set when the line is shown (`c1_intro_done`, `c1_lesson1_done`, … `c1_done`).
- A line whose `ja` is only kana separated by spaces (`あ い う え お`) **opens the lesson cards** of those letters
  (section 3.9) at the next press, then the dialogue goes on.
- Owner: David (DialogueBox), Kevin (data).

### 3.9 Kenji's lessons at the terakoya and on the way (img `14`-`21`)

Each lesson dialogue (`c1_lesson1_kenji` … `c1_lesson4_kenji`) has one kana-row line per row taught
(lesson 1: あ, か; 2: さ, た; 3: な, は, ま; 4: や, ら, わ+ん). For each row:

1. **Cards** (one per letter, img `16`): window `LECȚIA CU KENJI · RÂNDUL あ`, `Litera 1 din 5`; left a cream square
   with the big kana written in ink (stroke animation 1.3 s, then fill 0.5 s; sfx `write`; TTS reads it); right:
   `SE CITEȘTE` romaji (gold), `Ascultă`, `CUVINTE CU ACEASTĂ LITERĂ` (the 2 shortest words with it), `TRUC DE MEMORARE`
   (the mnemonic, gold frame), `NU O CONFUNDA CU` (look-alikes), stamp `Scris în caiet` (fades in at 1.2 s).
   `Înapoi` / `Mai departe`, arrow keys too.
2. **Notebook page** (img `17`): the cream notebook opens (rotateY -60° → 0 in 0.55 s, sfx `notebook`), the row is
   written in ink, one letter every 0.45 s (sfx `write`), romaji under each; foot note `nb_after`; buttons `Înapoi`,
   **`Verifică-te`**.
3. **Check** (img `18`-`20`): `Încearcă acum · rândul あ`, `○ 0 corecte · × 0 greșite`; each new letter once, in random
   order, a missed one comes back at the end; **no hearts, no timer**; feedback in the log (right: `○ Corect: う se
   citește „u”.`; wrong: `× Se citește „u”.` + the mnemonic with a gold bar), wrong locks until `Mai departe`;
   `Sari peste` skips. End: `Gata: ai citit corect toate literele noi! Greșeli pe drum: 1.` + EXP = right answers.
4. **Scarecrow** (img `21`, not in the test session): a training battle (section 3.10) with `kakashi`, pool
   `c1_row_<row>`, HP 3 x2 = 6, it never attacks (no gauge), wrong answers only make it taunt. Win → `Înapoi la lecție`.
5. The dialogue goes on.

Lesson 1 also has `p1_school` before (2 lines) and `p1_lesson1_after` after (2 lines: the kappa at the bridge, "From now
on I'll walk with you"). When you reach the map: Kenji follows you and gives you 2 onigiri (toast `gift_onigiri`).

Owner: Kevin (lesson content, lessonQuiz), Mariana (card and notebook screens), Ioana (check and scarecrow use the
battle screen), David (dialogue hook).

### 3.10 Battle (img `23`-`30`, `37`-`41`, `61`-`63`)

**Layout (16:9)** (boxes in `layout_1280x720.json`):

- Scene full screen; the foe (HD sprite, `bottom 37.5 %`, `height 30 %`) at `foeX %` (starts at 40, moves between 22 and 56).
- Top left `.b-foe` window (3 % margins, width 46 %): name (+ red tag `faza 2`), `HP` bar `20/20`, `Atac` gauge bar.
- Top right column (width 30 %): party window (hero face 2x, `Călătorul · Nivel 1`, `Combo xN` from 2, hearts row,
  `Ki` bar `6/6`; Kenji row `●●● ajutor: 3` after lesson 1); under it the question window: `Cum se citește?` and the
  kana (Klee One, 50 % of that window's height) — `?` during the intro.
- Bottom window (3 % margins, height 31 %): left 54 % = the 4 choices (2x2, key number top-left), right = the log
  (scrolls in pages: a `▼` on `Mai departe` when more) and the actions: `Abilități`, `Obiecte`, `Caiet`, `Kenji`,
  `Fugi` (or only **Mai departe** when locked).

**Start**: `encounter` sfx; a black wipe closes to the middle (0.55 s, 10 steps); the foe drops in (0.6 s, from -70 %
and scale 0.5, delay 0.25 s); banner `Kappa apare!` (gold, pops in 0.5 s). Intro log: the foe's hello line (ja, romaji,
meaning), button **Luptă!** (the clock does not run yet). Boss: `gust` at 450 ms, `roar` at 1350 ms, a 1.4 s entrance,
the gust picture over the screen, banner at 1.1 s.

**Question**: from the encounter's pool through QuizEngine (`pool_id`), 4 choices (the right reading + look-alikes
first, then other letters of the rows met so far). **Story battles always ask kana → reading.** Wild battles and
reviews mix directions by Leitner box: box ≤ 1 read; box 2: 60 % read, 20 % listen (if a voice exists), else write
(reading → pick the kana); box 3: 34 % read, 33 % listen, rest write. Keys 1-4 or click.

**Right answer**: speak the kana; combo +1; ki +1 (max); `shot` sfx: the kana flies from the bottom to the foe
(0.32 s), 10 sparks burst (0.5 s at 0.3 s), `impact` (or `crit`) at 290 ms; the foe blinks white (0.45 s at 0.3 s) and
recoils; pop number `-2` (crit `-4 critic!` in gold, bigger, with a white flash; peeked: `-1` muted); HP bar shrinks
(0.25 s). Log `○ Corect: く se citește „ku”.` (+ `Lovitură mai slabă: te-ai uitat în caiet.` / `Lovitură norocoasă!` / Kenji's
`Bravo! Așa se citește!` on a crit). **No lock**: the next question appears at once.
Damage: `mult = 3` after Fire strike, else `2` when combo ≥ 3 or 8 % luck, else 1; `damage = mult x 2`, halved after
peeking in the notebook for this question (min 1).
Evade: 12 % of non-critical right answers are dodged (never twice in a row, never the scarecrow): no damage, but it
still counts as right (box, combo, ki); log `Dar Kappa s-a ferit! Răspunsul tău rămâne corect.`, the letter flies to
where it was, pop `S-a ferit!`.

**Wrong answer**: `wrong` sfx; the right choice turns green with ○, the chosen one red with × and struck through;
the log: `× Greșit: け se citește „ke”, nu „ku”. Kappa se ferește și lovește! −1 inimă.` + the mnemonic (as
`Kenji-sensei: …` once he is in the party); the foe sidesteps (520 ms) then hits: −1 heart (15 % you dodge: `Te-ai
ferit!`); the screen shakes, red flash, claw marks, the heart breaks; **locked** until **Mai departe**.
Write/listen questions use `× Greșit: … ` with kana in the choices.

**Enemy clock** (Settings → `Timp de răspuns` can switch it off): the `Atac` gauge fills in `gauge` ms (x gear `time`),
paused during the intro, while locked, in a sub-menu or the notebook, while frozen (Focus). Above 78 % the foe
crouches, glows red, trembles faster and shows a red `!` (`windup` sfx). Full → it attacks: −1 heart (15 % dodge),
combo reset, log `Kappa te atacă pentru că ai stat prea mult! −1 inimă.`, gauge back to 0, same question stays.

**Yokai moves** (`specials`): an attack uses the foe's named move 35 % of the time (60 % in Tengu's phase 2): a log
line `Kappa folosește 「みずでっぽう」 (mizudeppou: pistol cu apă)!` and a full-screen picture (splash drops, leaves,
belly-drum rings, gust lines, fox fires, fireball, tongue, glare). Chapter 1: kappa splash, kodama leaves,
tanuki drum, Tengu gust; wild: kasa tongue, chochin fireball, kitsune foxfire, hitotsume stare.

**The foe as a puppet** (L9510-9665): never still. Idle: `float` dy -6·sin(1.8t), rot 4·sin(0.9t); `hop` |sin 3.4t|
bounce (dy -5, squash 0.95-1.04); `breathe` rot 3·sin(1.3t), scaleY 1±0.04. Every 0.45-1.55 s it walks/hops/drifts
6-18 % sideways (480 / 1300 / 900 ms); every 2.4-5.6 s a sidestep, jump or taunt. Attack styles by idle kind:
hop → leap or charge, float → swoop or spin, breathe → charge or spin; the blow lands at 330 ms (move: 620 ms), the foe
comes at the party at 1.45x size. Positions are smoothed (`1 - exp(-dt/40)`). Ioana can copy these functions.

**Commands**:
- `Kenji` (after lesson 1, 3 per battle): **Indiciu** (the mnemonic + one wrong choice removed) or **Vindecare**
  (+2 hearts, `Respiră adânc. Gata, ți-am oblojit rănile!`).
- `Abilități` (cost ki): Ochi ager (level 2, 3 ki, removes 2 wrong choices), Concentrare (level 3, 2 ki, the clock stops
  for 2 questions), Lovitura de foc (level 4, 4 ki, next right answer x3), Rugăciune (taught by the shrine monk, 5 ki,
  +2 hearts).
- `Obiecte`: onigiri (+2 hearts), ceai verde (+4 ki), sul cu indiciu (removes 2 wrong choices).
- `Caiet` (img `29`): the notebook opens over the battle with the letters you wrote; warning `Poți să te uiți, dar
  lovitura la această întrebare va fi mai slabă (pe jumătate). Cât e deschis, timpul stă pe loc.`
- `Fugi`: leaves the battle, back to the map, the step is not done.

**Win** (img `30`): the foe flashes and sinks (1 s), burst, banner **Victorie!**, `defeat` then `win`/`level` sfx;
window (fades in after 0.8 s): `Ai câștigat lupta cu Kappa!`, the foe's bye line, `○ 7 corecte · × 1 greșite`,
`+19 EXP · +15 mon` (EXP = foe exp + right answers; mon = foe mon x (1 + gear)), the drop the first time
(`Ai primit: Onigiri.`), level-ups (`Nivelul 2! Inimi: 5, ki: 8.`, new skills), achievements. Buttons `Hartă` and
**Mai departe** (goes on to the restore screen at the same station). A replay (from the beaten station's flag) gives
EXP and mon but no drop and no step.

**Lose** (img `41`, `61`): the last blow lands, then banner `Totul se întunecă...`; window `Ai rămas fără inimi.`,
`Te trezești la terakoya. Ai pierdut jumătate din bani: −30 mon. EXP-ul câștigat rămâne.`, tally, **Continuă** → map
`terakoya` at 5,4 facing down, toast `Te-ai trezit la terakoya…`. The yokai waits at its station. (`contracts.md` §9
says "return to the same map cell": the prototype rule differs, the team decides.)

**Numbers** (`ENEMIES`, `prototype_dump.json` → `enemies`; HP shown = hp x 2):

| Encounter | Name | Pool (Godot `data/` already) | hp | shown HP | EXP | mon | clock ms | drop | idle | move |
|---|---|---|---|---|---|---|---|---|---|---|
| `c1_kappa_1` | Kappa | `c1_rows_a_k` (10) | 10 | 20 | 12 | 15 | 12000 | onigiri | hop | splash |
| `c1_kodama_1` | Kodama | `c1_rows_s_t` (10) | 10 | 20 | 16 | 18 | 11000 | ocha | float | leaves |
| `c1_tanuki_1` | Tanuki | `c1_rows_n_h_m` (15) | 15 | 30 | 22 | 25 | 10000 | hint | hop | drum |
| `c1_kappa_2` | Kappa (2) | `c1_rows_y_r_w` (11) | 11 | 22 | 24 | 25 | 10000 | onigiri | hop | splash |
| `c1_boss_tengu` | Tengu | `c1_boss_tengu` (46), phase 2 `c1_boss_tengu_phase2` (17) | 20 | 40 | 60 | 60 | 10000 / 8000 | | float | gust |
| `wild_kasa` | Kasa-obake | taught letters + words | 4 | 8 | 5 | 6 | 12000 | | hop | tongue |
| `wild_chochin` | Chōchin-obake | idem | 5 | 10 | 6 | 8 | 12000 | | float | fireball |
| `wild_kitsune` | Kitsune | idem | 5 | 10 | 7 | 9 | 11000 | | hop | foxfire |
| `wild_hitotsume` | Hitotsume-kozō | idem | 6 | 12 | 8 | 10 | 11000 | | breathe | stare |
| `train` | Sperietoarea | `c1_row_<row>` | 3 | 6 | 4 + right | 0 | never | | (still, sways) | |

Hearts at the start: `maxHearts()` (5 + omamori + level 3 + level 5 + gear). Ki: `4 + 2 x level` (+ gear).
Levels at EXP 0 / 15 / 40 / 80 / 130 / 190 (levels 1-6).

**Tengu** (img `38`-`40`): phase 2 starts on the hit that brings HP to ≤ 50 % (20/40): log `Tengu se înfurie! Faza 2:
acum întreabă literele care seamănă între ele.`, `phase` sfx, after 650 ms a roar (it swells x1.22 and glows for
1.1 s), a red flash and the banner `Tengu se înfurie!`, the tag `faza 2`, a dark red storm tint over the scene
(`rgba(70,10,30,.42) → rgba(25,10,50,.5)`, 7 s loop), `boss2` music, clock 8 s.

Events: `answer {encounter_id, qid, item_id, mode, correct, elapsed_ms, chosen}`, `battle_end {encounter_id, outcome,
correct, wrong}`. Owner: Ioana (screen, rules, animations), Kevin (QuizEngine, pools, telemetry), Mariana (notebook
overlay, item/skill lists).

### 3.11 Restore screen (img `31`, `32`)

Same stage as the station (hero + Kenji), window `Literele se întorc!`; page 1: the row's kana as gold-framed chips
flying in one after the other (0.5 s each, 0.06 s apart); Kenji's lines (RESTORE_LINES, 2-3 per restore, typewriter);
last page also: `ACUM SE POT CITI ÎN ORAȘ:` the signs that just became readable (`えき eki · gară`),
`CERERI NOI ÎN JURNAL:` the reading requests just opened, `Prima pagină (hiragana): 10 din 46 de litere s-au întors.`
Then the city's signs on the map show those letters. Owner: David (or Mariana), texts Kevin.

### 3.12 Greetings lesson (steps 7-8, after the first kappa; img `33`, `60_*`)

`p1_greet` (2 lines), then five cards (`Cinci saluturi`, a progress bar, the greeting in ink, reading, meaning,
`CÂND ÎL SPUI`, listen), then nine exercises of four kinds (header and progress `1 / 9`): **reply** (a scene, a person's
line, choose the answer among 3 Japanese choices with romaji), **listen** (hear a greeting, choose its romaji),
**type** (write the romaji; accepted spellings in `accept`; after a miss a hint with the first letters),
**order** (tap tiles to build `わたしは {name} です`, one extra tile as a trap). A wrong answer shows the answer and
`Mai încearcă`. End: Kenji's `CONVO_BYE` + `Lecția de saluturi e gata: n din 9 din prima.` (`convo_score`) + the five words in the
notebook + 15 EXP.
Skipped in the test session. Owner: Mariana (screen), Kevin (data `CONVO`, `GREETINGS`).

### 3.13 The shrine, the end, the results (img `42`, `43`, `44`, `45`, `46`, `47`)

- Step 18: `c1_shrine_kenji` (3 lines), then the **look-alike pairs** page (`Recapitulare: literele care seamănă`,
  12 pairs from `c1_boss_tengu_phase2`: あ≠お, あ≠め, い≠り, き≠さ, け≠は, さ≠ち, ぬ≠め, ね≠れ, ね≠わ, は≠ほ, る≠ろ,
  れ≠わ, each kana with its romaji), then `c1_tengu_before` (Tengu speaks, scene shrine).
- Step 19: Tengu battle. Before it, the shrine monk on the overworld (world 91,47) teaches the **Prayer** skill once.
- Step 20: `c1_tengu_after` (sets `c1_treasure_hiragana`).
- Step 21: **Treasure** (img `43`): stage shrine, hero + the scroll (floating), window `Prima comoară: sulul hiragana`,
  three slots `ひ` (gold) `カ` `?`, `Comori: 1 din 3`, text, Mai departe.
- Step 22: `c1_end_kenji` (sets `c1_done`). Step 23: post-test. Step 24: EPILOGUE (4 pages), then **Results**.
- **Results** (img `46`): a cream certificate `しゅうりょうしょう` / `Certificat · Capitolul 1` / hero name / title /
  `a citit toate cele 46 de hiragana…` / date; the SUS questionnaire card (`Spune-ne ce crezi (2 minute)`,
  `Răspunde aici, în joc` → img `47`: age group + 10 statements, 1-5 each, all required); the files card (`Evenimente
  (.csv)`, `Chestionar (.csv)`); `Capitolul 1 terminat`: before/after bars (x/10), `Câștig: +g puncte`, normalized gain
  `g / (10 - pre)`, forms used; level, rank, mastered letters; the knowledge panel; a teaser for Kyoto; the log panel;
  `Hartă`. The map stays open afterwards (free exploration, chapter 2 gate opens).
- Owner: Mariana (results, survey, certificate), Kevin (scores, SUS, telemetry), Ioana (Tengu).

### 3.14 Side content of chapter 1 (all optional)

| Thing | Where | Rule | Owner |
|---|---|---|---|
| Taro's quiz (img `52`, `53`) | tokyo 24,30 (talk from the north or sides) | after lesson 1: a kana from the taught rows, 4 choices; right = +3 mon, +1 EXP; `Încă una` | David, Kevin |
| Reading requests (img `56`, `57`) | `q_station` (lost tourist 32,21, after restore1: えき, 15 mon), `q_menu` (sushi chef, after restore2: すし たこ いか, 2 onigiri), `q_homework` (kid in house_c, after restore3: いぬ ねこ はな, 1 hint), `q_medicine` (grandma house_a → pharmacy くすりや → back, after restore4: くすり, 1 omamori + 20 mon) | the words one by one, 4 readings each (traps from readable words), a miss shows the answer and asks again; EXP 4 per word; bubble over the person | David, Kevin |
| Shop (img `58`) | Obaa-san in `shop_obaa` (みせ, tokyo door 25,28) | onigiri 10, ceai verde 8, sul cu indiciu 12 mon; gear hachimaki 30 | Mariana |
| Chests | tokyo 0,14 (30 mon), tokyo 59,1 (2 hints), world 79,41 and 99,58 (omamori each), world 30,45 (50 mon), beach of the fishing village 28,14 (omamori), onsen village 24,18 (3 green teas) | once; omamori = +1 max heart | David |
| Vending machines | Tokyo `vending` objects | 8 mon → 1 green tea | David |
| Omikuji | temple room 9,4 | random fortune 大吉 … 凶 | David |
| Daily stamp card (img `59`) | from the second day you play | 7 stamps: 10, 15, 20+onigiri, 25, 30+tea, 35, 50+hint mon | Mariana |
| Daily goal | HUD | 15 right answers a day → +20 mon | Mariana, Kevin |
| Review | Menu → Studiu, the board at the terakoya | 10 questions, box-1 letters 4x more, due letters 3x more, words now and then; EXP 2 per right | Kevin, Ioana |
| Karuta (img `66`) | Hana in the terakoya, Menu → Studiu | 10 rounds, 8 cards of taught kana, Kenji reads one aloud (TTS, 350 ms after the round starts), grab it before Hana (she takes it after max(1.7 s, 3.4 s - 0.14 s x round) + up to 0.9 s); EXP 2/card, mon 2/card + 10 for winning | Mariana |
| Fishing (img `67`) | the river fisherman (tokyo 58,21), sea fisherman (fishing village) | cast, wait 1.5-4.5 s, pull within 1.1 s of the bite, read the fish's name (4 choices): +5 mon | Mariana |
| Achievements, titles, gear | `achievements`, `gear` in the dump | 13 achievements; some give gear (happi, kitsune mask, gakuran); gear changes the hero's look and gives a bonus | Mariana, David |
| Monk's prayer | world 91,47 | first talk teaches Rugăciune | David |

---

## 4. Menu (M or Esc on the map; img `34`, `35_*`)

Dark overlay `rgba(8,10,18,0.72)` over the paused map, left column of tabs (24 %), right the page. Tabs in order:
**Studiu** (daily goal bar, letters due + `Recapitulare (10 întrebări)`, the 3 steps of learning, lessons by row
(`row-cards`), practice by row (no hearts, no clock), karuta, the knowledge panel), **Progres** (record: days, right/
wrong, confusions), **Caiet** (notebook: tabs `Litere 10/46`, `Cuvinte 0/118`, `Termeni 46`, `Yokai 1/19`; letters in
ink on ruled paper, untaught as dots), **Obiecte** (items + key items: the book, omamori, the scroll), **Abilități**,
**Stare** (hero card, `Schimbă înfățișarea`, level, EXP bar, hearts, ki, mon, treasures 0/3, mastered letters, gear,
achievements and titles), **Hartă** (the whole overworld at 3 px per tile, marks for Tokyo, the shrine, villages, the
Kyoto gate, you and the next goal), **Jurnal** (now, the story so far, reading requests, all steps with replay
links), **Cercetare** (section 4.1), **Setări** (RO/EN, sound, music, full screen, text size Mic/Mediu/Mare, answer
timer on/off, Japanese voice on/off, statistics on/off, the key list, the event log, reset with confirmation),
`Închide [X]`. Arrow keys move between buttons, X/Esc/M close. Owner: Mariana.

### 4.1 Cercetare (research) and Pentru profesori (img `35_menu_research`, `48`, `49`)

- Research tab: KPIs (events, answers, % right, median time), quartiles, the funnel (started → pre-test → first battle →
  post-test), pre/post line, learning curve (accuracy at the 1st…5th meeting of the same kana), hardest kana (≥ 5
  answers), confusions (kana → chosen reading), SUS score, `Salvează evenimentele (.csv)` / `Salvează chestionarul (.csv)`
  (`kotoba_evenimente_<sid8>.csv`, columns `v,build,sid,t_ms,platform,lang,event,data`), the raw CSV, privacy text,
  statistics toggle, test-session toggle, links to the teacher pages.
- **Pentru profesori** (from the title or the research tab): tab **Ghidul sesiunii** (how to run a 30-40 minute class
  session, downloadable as `ghid_sesiune_kotoba.md`; "Pregătește pentru următorul jucător" = a new player on the same
  device, with confirmation) and tab **Rezultatele clasei** (load several players' CSV files, demo data, the class
  summary, downloads). All in memory, nothing is sent anywhere.
- Owner: Mariana (screens), Kevin (numbers: same as `tools/analyze_logs.py`, `docs/metrics.md`).

---

## 5. Controls

| Key | Map | Dialogue / pages | Battle | Menu |
|---|---|---|---|---|
| Arrows, WASD | walk / turn | ←/→ turn card pages | | ↑/↓ move focus |
| Z, Enter, Space | interact, next message page | next (finishes typing first) | the primary button (Luptă!, Mai departe) | press focused |
| X, Esc | close message (Esc with no message: menu) | back (cards) | back from a sub-list | close |
| M | menu | | | close |
| K | Kenji's advice | | | |
| 1-4 | answer a quiz inside a message | | answer | |
| 1-8 | | | | karuta cards |
| F | full screen | full screen | full screen | full screen |

Touch: a d-pad (hold to walk) and A/B buttons on the map; every button clickable. `contracts.md` §5 maps `menu` to
Tab/M; the prototype also opens the menu with Esc when no message is open, and has K (advice) and F (full screen).
Owner: David (Input Map), Mariana (TouchControls).

## 6. Art

### 6.1 Sprites (`assets/prototype/sprites/`, `sprites.json`)

Chapter 1 uses: kenji, hero (`p_<dir>_<f>`, `hero`), kappa, kodama, tanuki, tengu (+ HD_ART), kakashi, kasa, chochin,
kitsune, hitotsume, the townspeople (obaasan, taro, monk, salaryman 1-3, student 1-2, tourist 1-2, kid2, farmer, fisher,
chef, guard), animals (neko 1-3, inu, inu2, hato, hato_f, saru), objects (sign, chest, chest_open, flag, scroll, torii),
UI (heart, heart_empty, bubble). Map form = `<name>.png` (outline added), big form = `hd/<name>.png`.
On the map every 16x16 sprite without its own shadow gets a soft one: `rgba(14,16,30,.3)` rects `(x+3, y+15, 10x1)` and
`(x+4, y+16, 8x1)`. Sprites are drawn bottom-aligned on their tile, sorted by y (a beaten-station flag 1 px behind).
Station yokai bob 1 px (`round(sin(now/300 + homeX))`). The alert bubble is drawn at `(x+3, y-26)` bobbing
`round(sin(now/200) x 1.5)`. Battle hearts: `heart` / `heart_empty` HD at 2x, width `max(3.2cqh, 14px)`; a lost heart
breaks (scale 1.6, fly up, 0.6 s).

### 6.2 Maps (`assets/prototype/maps/`)

| Map | Size (tiles) | Chapter 1 role |
|---|---|---|
| `tokyo` | 60x44 | start, Kenji, terakoya, shops, quests, railway |
| `terakoya` | 12x9 room | lesson 1, the study board (4,1, 4 wide), Hana (karuta), a pupil; you wake up here (5,4) after a defeat |
| `world` | 128x96, wraps | the river 74,52, forest 77,44, field 83,52, pond 88,49, shrine 96,41 (stairs, torii 91,43, lanterns 93,39 / 98,39, shrine building 95,39), Tokyo gate 66,52, villages, the Kyoto gate 15,52 (closed in ch1: the guard at 15,53) |
| rooms | 12x9 each | temple, sushi, sushi2, book, shop_flower, shop_sweets, shop_drug, shop_veg, station, shop_obaa, house_a…f, sento, shop_fish |
| `fishing`, `onsen` (+ their rooms) | 30x20, 28x20 | optional villages on the overworld |

Layers: the game draws tiles and objects into the same cached canvas (one 16x16-tile chunk at a time); people are
drawn after, so **there is no layer above the player** (the hero is drawn over a roof that reaches one tile above its
box). For Godot use `maps/layers/<id>_ground.png` + `<id>_objects.png` (or the baked `<id>.png`), plus the JSON for
collision (`blocked`) and entities. Tile legend (`rows`):

| Char | Tile | Blocks | Char | Tile | Blocks |
|---|---|---|---|---|---|
| `.` | grass | | `A` | asphalt | |
| `,` | flowers | | `Z` | crosswalk | |
| `r` | reeds | | `k` | pavement | |
| `=` | dirt path | | `R` | rails | yes |
| `~` | water | yes | `X` | level crossing (closes) | when closed |
| `o` | lily pads | | `L` | platform | |
| `#` | wooden bridge | | `B` | concrete bridge | |
| `^` | rock / mountain peak | yes | `W` | room wall | yes |
| `s` | stone floor | | `x` | void (outside a room) | yes |
| `S` | stone stairs | | `f` | wood floor | |
| `T` `P` | tree, pine | yes | `t` | tatami | |
| `K` | cherry tree (pink) | yes | `D` | door mat (room exit) | |
| `:` | sand | | `b` | bath water | yes |
| `_` | shallow water | yes | `c` | tile floor | |
| `h` | hills | | `M` | snowy peak | yes |
| `w` | rice paddy | | `j` `y` `n` | bamboo, torii path, market (chapter 2) | `j` yes |

Tile art is deterministic (`hash(x, y, n)`), so the PNGs are exactly the prototype's. Shop and building signboards
are text drawn with Zen Maru Gothic 700 (stolen letters grey `rgba(128,128,140,.55)` dots): position and text in each
map JSON → `signboards`; the readable 4x render is `maps/x4/tokyo.png`.

### 6.3 Scenes (`assets/prototype/scenes/`)

`town` (intro), `school` (terakoya lessons, blackboard あいうえお かきくけこ), `river`, `forest`, `field`, `pond`,
`shrine` (dusk, title, Tengu, treasure), and the wild-battle ones `beach`, `hills`, `paddy` (`field`, `forest`,
`river` too). 192x112 native, `x4/` = the game's canvas.

### 6.4 Things drawn live

Goal arrow (`ui/goal_arrow_*.png`): gold `#f0d060` with a `#1a1626` 2.5 px outline; on screen it bobs 2 px
(`sin(now/160)`) 16 px above the goal (not when the goal person has a bubble); off screen it sits at the screen edge
pointing the way and avoids the HUD boxes. Its target: the station on this map, else the door / town gate / town edge
that leads there. Battle effects (CSS): the letter shot, sparks, pops, flashes, claws, hit shake (0.45 s, 10 px),
party window shake (0.55 s), `Te-ai ferit!`, the moves' pictures; exact keyframes in `source/prototype_styles.css`
(search `.shot`, `.burst`, `.pop`, `.hitflash`, `.claws`, `.mv-`).

## 7. Saving and resuming

Saved on every change (each step on the map, each answer, each purchase): language, **current step id**, Leitner state
per item (`{box 1-3, seen, wrong}`, due after 0 / 4 h / 72 h for boxes 1/2/3), flags, pre/post scores, map + position +
direction + follower tile, chests, sound/music/timer/voice/stats, EXP, mon, items, words, word boxes, omamori,
quests, last-seen times, days played, tallies, confusions, looked-up words, yokai met/won, hero look, gear owned/worn,
achievements, title, login streak, daily goal, fish caught, text size, consent, test-session flag
(`persistable()`, L1893). `Continuă` on the title resumes: a step at the `start` station plays at once, anything else
opens the map where you were. Telemetry events stay in memory only until exported. Owner: Mariana (SaveManager,
GameState), Kevin (schema).

## 8. What already exists in the Godot repo, what is missing (checked 2026-11-05 against `integration/ch1`)

| Data | Status |
|---|---|
| `data/dialogue/ch1.json` (9 dialogues) | **identical** to the prototype's (`c1_intro_kenji` … `c1_end_kenji`, all fields) |
| `data/encounters.json` (5) | same ids, pools, `is_boss`, `phase2_pool_id`; only `enemy` paths differ (prototype: `placeholder.tres`). The prototype also has the chapter 2/3 encounters |
| `data/pools.json` | all chapter 1 pools identical (10 rows, 4 enemy pools, boss + phase 2, test forms); chapter 2/3 pools only in the prototype (section 11) |
| `data/hiragana.json` | identical (id, kana, romaji, row, chapter, confusable_ids, mnemonic RO/EN); the prototype drops `alt_romaji` (it has no typing in battle) |
| `data/katakana.json` | the 46 basic ones match; the prototype adds 23 voiced + 12 combined (+ marks) for chapter 2 |
| missing: story pages | PROLOGUE (3), PORTAL (4), EPILOGUE (4) |
| missing: dialogues | `p1_intro_letters` (6 lines), `p1_school` (2), `p1_lesson1_after` (2), `p1_greet` (2), `CONVO_BYE` |
| missing: restore lines | `restore1`…`restore4` (11 lines) |
| missing: foe lines | hello/bye of the 5 story yokai, hello of the scarecrow and the 4 wild yokai |
| missing: step list, stations | `steps_ch1`, `stations` |
| missing: enemy numbers | table in 3.10 (hp, exp, mon, clock, drop, idle style, move): the `.tres` files need them (Ioana). `EnemyData` has `attack`/`defense`, the prototype has neither (a blow is always 1 heart) but has `gauge`, `exp`, `mon`, `drop`, `idle`, `special` |
| missing: world content | PLACES (NPCs, signs, chests per map), crowd lines, sky greetings, quests (4), city signs (12), room names, words (118), omikuji, shops, gear (6), achievements (13), items (3 + key items), skills (4), levels, ranks, journal (10), yokai notes, specials |
| missing: meanings | `ja_tr` (meaning of 274 Japanese lines; `ch1.json` has none), `gloss` (467 words/particles), `terms` (53) |
| missing: UI strings | 719 keys (`data/prototype_ui.csv`); `i18n/ui.csv` has 16 |
| differences with `contracts.md` | lose rule (§9: same cell; prototype: terakoya, half mon); fonts (§2: Pixelify Sans + DotGothic16; prototype: Nunito, Zen Maru Gothic, Klee One); speaker names (§11: `WORLD_SPEAKER_<ID>` in ui.csv; prototype `SPEAKERS`: kenji → "Kenji-sensei", tengu → "Tengu"); menu key (§5 Tab/M; prototype M/Esc) |

## 9. Checklist per owner

- **David (world/)**: maps from `assets/prototype/maps` (ground + objects layers, `blocked`, doors, room exits, town
  gates/exits), Player (140 ms grid, frames, follower Kenji), NPC (wander, dogs, pigeons, crowd), signs with stolen
  letters, chests, vending, omikuji, stations as EnemyMarkers (sprite, bubble, bob, flag when beaten, replay), the
  step router (same station = play at once), DialogueBox (typewriter 30 ms x2, ja + romaji + meaning, tap words, kana
  row → cards hook, `set_flag`), map HUD + message box + prompt, goal arrow, day/night/weather, train and crossings,
  wild encounters, camera zoom 2, map change fade 260 ms, waking up at the terakoya.
- **Ioana (battle/)**: the battle screen of 3.10 (layout, intro wipe, banner, choices 1-4, log pages, commands,
  notebook peek, Kenji help, skills, items, flee), damage/hearts/clock/evade/dodge/crit rules and numbers, the puppet
  foe motion and attack styles, yokai moves, Tengu phase 2, win/lose windows and rewards, the scarecrow training, the
  lesson check (practice mode: no hearts, no clock, missed letters requeued), wild battles.
- **Mariana (ui/, i18n/, fonts/)**: theme (colours of 2.2, DQ windows, buttons), fonts (decide vs. contracts §2),
  title, consent + mode, hero creation, story pages, kana cards and notebook, restore and treasure screens (with David),
  greetings lesson, menu (10 tabs), shop, daily stamp card, notices/toasts, results + certificate + SUS survey +
  research tab + teacher pages, settings (text size x0.88/1/1.18, timer, voice), the 719 UI strings, touch controls,
  karuta and fishing (or David).
- **Kevin (data/, quiz/)**: move the missing data of section 8 into `data/` (story pages, step list, proto dialogues,
  restore/foe lines, places, quests, words, ja_tr, gloss, terms, enemies), QuizEngine directions (read/write/listen by
  box), lessonQuiz, reviewQuiz with words, wordAsk with traps, pre/post test (fix the cream book), telemetry events
  (`session_start`, `chapter_enter`, `pretest`, `answer`, `battle_end`, `posttest`, `quit`), the test session rules.

## 10. Known oddities in proto-22 (decide whether to copy)

1. The test "book" window is black with dark text (3.5).
2. Taro (tokyo 24,30) stands just above a house roof: the tile under him is blocked, talk to him from the north or a side.
3. Tokyo signboard kana are drawn with a font at screen scale; at 1x (the PNG) they are tiny: use `maps/x4/` to read them,
   draw them as labels in Godot.
4. `--font-title` (Pixelify Sans) is declared but never used.
5. Story battles never ask write/listen questions (only reviews and wild battles do).

---

## 11. Chapters 2 and 3 (summary, for v0.2 on 7 Dec and v1.0-rc on 21 Dec)

Data: `data/prototype_dump_ch2_ch3.json` (steps, stations, encounters, enemies, pools, places, dialogues, restore and
foe lines, signs, words, kanji, extra katakana items). Maps and scenes are exported with the chapter 1 ones.

### Chapter 2: Kyoto, katakana (26 steps)

- **Map** `kyoto` 62x40 (+ rooms `kyoto_tea`, `kyoto_shop`), entered from the overworld gate 15,52 (opens when chapter 1
  is done; exit to world 15,53). Scenes: `kyoto_town`, `kyoto_river`, `bamboo`, `kyoto_temple`, `inari`, `kyoto_market`.
- **Guide**: Akari, the shrine maiden (`miko`, speaker "Akari"); Kenji still teaches. Arrival dialogue `c2_arrive` at
  `k_gate` (23,35, a talk station).
- **Flow**: like chapter 1: lesson (cards → notebook → check → scarecrow) → battle → restore (`script: "kata"`), six
  times, then Fushimi Inari: `c2_inari` + katakana look-alike pairs (`@kpairs`) + `c2_kyuubi_before` → boss → after →
  treasure (2 of 3: ひ カ ?) → end → `EPILOGUE2` → results.
- **Yokai**: nekomata (k_street 12,29; rows ア,カ; claw), rokurokubi (k_river 26,17; サ,タ; neck), kamaitachi (k_bamboo
  7,13, wanders; ナ,ハ,マ; whirl), oni (k_temple 35,15; ヤ,ラ,ワ,ン; club), Ōgasa-obake (k_market 52,28; the 23 voiced
  ゛゜ letters, pool `c2_voiced`; spin), Ōchōchin-obake (k_cafe 57,29; combined sounds キャ…ジョ, ー, ッ, pool `c2_combos`
  + trap words コーヒー ケーキ ゲーム ルーマニア ノート ラーメン サッカー ベッド カップ ジュース チョコ シャツ キャベツ;
  sparks), boss **Kyūbi no kitsune** (k_inari 23,4; all 46 katakana, phase 2 `c2_boss_kyuubi_phase2` 17 look-alikes;
  hp 22 → 44, clock 9.5 s / 7.5 s; foxfire; hand-drawn 32x32 HD art). HP 10-15 (x2), EXP 30-90.
- **New mechanics**: katakana items (`k_*`), extra items for voiced/combined sounds (marked `extra`), the market signs
  (`KYOTO_SIGNS`: ココア アイス トマト カメラ ホテル メロン パン テレビ ゲーム ジュース ケーキ コーヒー) come back row by
  row, `mixedQuiz` (a letter, then a trap word, alternately) for the lantern, katakana quests (`q_k_*`).
- **Data needed in `data/`**: chapter 2 pools (`c2_rows_*`, `c2_row_*`, `c2_voiced`, `c2_combos`,
  `c2_boss_kyuubi_phase2`), encounters (7), the extra katakana items, dialogues (`c2_*`), restore and foe lines, Kyoto
  places and quests, words (`KATA_WORDS`, `KATA2_WORDS`), signs, EPILOGUE2.

### Chapter 3: Nara, the first kanji (16 steps)

- **Map** `nara` 40x32, gate on the overworld 14,60 (door 15,62; closed until chapter 2 is done, message `closed`);
  scenes `nara_town`, `nara_hill`, `nara_temple`, `nara_pond`.
- **Guide**: Momiji, a talking deer (`shika`), arrival `c3_arrive` at `n_gate` 21,28.
- **Yokai**: hyakume (n_town 14,24; numbers 一 二 三 十; stare), yamabiko (n_hill 33,12; nature 日 月 山 川 木; echo),
  noppera-bō (n_daibutsu 20,11; people 人 口 目 大 小; fright), boss **Ryū, the dragon of the pond** (n_pond 11,16; all 14
  kanji, phase 2 `c3_boss_ryuu_phase2` 12 look-alikes; hp 22 → 44, clock 9.5 / 7.5 s; wave). EXP 60-120.
- **New mechanics**: kanji items `j_*` (14, with kun/on readings and a meaning); **a kanji is asked by its meaning**
  (the question shows the kanji, the choices are meanings in RO/EN; `dir: "mean"`); kanji words with trap readings
  (`KANJI_WORDS`: 大人 otona, 小人 shounin, 一月 ichigatsu, 三日 mikka, 人口 jinkou, 小川 ogawa); Nara's signs (`一番 三笠 日本茶 月見 人形 小鹿`) come back by
  group; pairs page `@jpairs`; third treasure 漢; EPILOGUE3; results end of the game.
- **Data needed in `data/`**: a `kanji.json` (or items in a new file) with meaning, kun, on, group `j1/j2/j3`,
  confusables, mnemonics; pools `c3_row_j1..j3`, `c3_kanji_all`, `c3_boss_ryuu_phase2`; 4 encounters; dialogues
  `c3_*`; restore and foe lines; Nara places; words; signs; EPILOGUE3.
- **Art needed**: all sprites already exported (miko, maiko, nekomata, rokurokubi, kamaitachi, oni, oogasa, oochochin,
  kyuubi + HD, shika, hyakume, yamabiko, nopperabo, ryuu); maps `kyoto`, `kyoto_tea`, `kyoto_shop`, `nara` with layers.

---

## 12. Screenshot index (`img/`, live prototype, 1280x720 unless said)

| File | Screen |
|---|---|
| `01_title` | title |
| `02_consent` | "Înainte să începi", mode chips |
| `03_hero` | "Cine ești?" |
| `04_prologue`, `08_portal`, `45_epilogue` | story pages |
| `05_pretest_intro`, `06_pretest_question`, `07_pretest_done`, `44_posttest_intro` | pre/post test (note the black "book" bug) |
| `09_tokyo_start`, `10_tokyo_kenji_prompt` | Tokyo start, Kenji with the bubble, the `A · vorbește` prompt |
| `11_dialogue_intro`, `15_lesson_dialogue` | dialogue screen (town scene, school scene) |
| `12_tokyo_after_intro` | the goal arrow, the Sfat button |
| `13_sign_stolen`, `54_sign_readable`, `55_sign_readable_2` | signs before and after their letters come back |
| `14_terakoya` | the terakoya room (board, pupils, Kenji) |
| `16_kana_card`, `17_notebook_page`, `18_check_question`, `19_check_wrong`, `20_check_done`, `21_training_scarecrow` | a lesson: card, notebook, check, scarecrow |
| `22_world_kappa` | the overworld by the river bridge, Kenji following, achievement notices |
| `23_battle_intro` … `30_battle_victory` | kappa battle: intro, question, hit, wrong answer, Kenji menu, Kenji hint, notebook peek, victory |
| `62_battle_windup`, `63_battle_enemy_attack` | the clock almost full ("!"), the timeout blow |
| `41_battle_lose`, `61_battle_lose_screen` | the last heart, the lose window |
| `37_wild_battle` | a wild Kasa-obake in the field |
| `38_tengu_intro`, `39_tengu_phase2`, `40_tengu_phase2_settled` | Tengu, phase 2 banner and storm tint |
| `31_restore`, `32_restore_last` | letters come back |
| `33_convo`, `60_convo_reply`, `60_convo_type`, `60_convo_order` | greetings lesson |
| `34_menu_study`, `35_menu_*` | menu tabs |
| `36_kenji_advice` | Kenji's advice in the message box |
| `42_pairs`, `43_treasure` | look-alike pairs, the first treasure |
| `46_results`, `47_survey`, `48_teacher_guide`, `49_teacher_class` | results, SUS, teacher pages |
| `50_phone_battle`, `51_phone_map` | phone held upright (390x844) |
| `52_taro_quiz`, `53_taro_quiz_result`, `56_quest_ask`, `57_quest_read` | quizzes inside the map message box |
| `58_shop`, `59_daily_stamp` | shop, daily stamp card |
| `64_tokyo_night_rain`, `65_tokyo_evening_petals` | day/night tint and weather |
| `66_karuta`, `67_fishing` | the two mini-games |
