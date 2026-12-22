# CLAUDE.md

## Project

**Mythological Caffeinator of SPLORR!!** is TheGrumpyGameDev's Coffee Jam 2026 entry (September 2026), Odin from the start, on a plain page of text and buttons. The jam code is the author's own; the December 22, 2026 "level it off" pass is Claude Code's:

- Start Over after death; nothing else can be pressed while dead (upgrades could be).
- Using the loo lowers toxicity by 10; levelling up restores health to full (the author picked "fixes plus recovery").
- Progress is saved in `localStorage` (`mythological-caffeinator:save`) after every press (the author's choice).
- Keys 1 to 9 press the buttons, and a button keeps the keyboard focus when the page redraws.

## Layout

- `src/Game_State.odin` (rules), `src/Command.odin` (the buttons, in the order they show), `src/save.odin` (the save line): build natively. `src/metaphor_test.odin` is `#+build !js`.
- `src/metaphor.odin`, `src/update.odin` (what is written on the page), `src/my_env.odin` (page imports): `#+build js`.
- `web/`: the page, its style, and the shared LootLocker form (hidden while `LL_KEY` is empty: no LootLocker game yet, the author's call). `__BUILD__` is stamped by `tools/build.sh`.
- `assets/cover.png` is the author's own cover from the itch.io page.

## Commands

```bash
tools/test.sh               # native tests, wasm type check
tools/build.sh [--size]     # build/web
tools/make_shots.sh         # assets/screenshots (headless Chrome + tools/shot.html)
tools/pages.sh              # shipping build to docs/ for GitHub Pages; never commits or pushes
tools/ship.sh [--push]      # test, size build, zip; pushes to itch ONLY with --push. shippit.sh wraps it
```

## Rules (from the vault, `/home/yermom/git/bok-of-splorr/splorr`, `Home.md` first; note `Games/Mythological Caffeinator of SPLORR!!.md`)

- Never `git push` or ship unless the user says so ("push" is `git push`; "ship" is itch.io). One ship a day through Coxswain (`ship_today` first).
- The button order is deliberate: the next useful press lands in the same place. Keep it.
- Do not describe the design (doubling XP goals, no ending, the plain look) as a problem.
- Changing a rule or a saved field: raise `SAVE_VERSION`.
