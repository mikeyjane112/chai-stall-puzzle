# Chai Stall Puzzle

Indian street-food **hybrid-casual block/tile puzzle** — the #1 recommendation
from the mobile-game market research done on 6 Dec 2026.

**The game, in one line:** drag chai/food tiles onto a small grid, complete
the customer's order, clear the board before it fills, earn coins and
ingredients, and upgrade your stall.

## Why this game

- Puzzle is the only major genre still **growing downloads in 2026**
  (Sensor Tower Q2/Q3 2026). Block Blast! was the #1 downloaded game
  of 2025 (~368m downloads).
- A language-free block puzzle travels in India, Indonesia, Brazil,
  Vietnam and the US — the low-end-Android markets that matter.
- It fits a solo dev: 2D, small, offline-first, **<30 MB download**,
  runs on 2 GB RAM / Helio G-series phones.
- Retention to aim for before spending on ads: **D1 ≥ 30%, D7 ≥ 10%**.
  Below D1 25%, fix the first 90 seconds or kill the prototype.

## Easy start + tutorial (updated 6 Dec 2026)

New players found the game too difficult, so the first 2–3
minutes are now easy on purpose: only easy pieces (no L-shapes)
for the first 8 placements, first orders need just 1–2 cells,
generous coins (15/cleared cell, 40/order cell, start with 20),
and the first Hint is free. A 4-step tutorial runs over the
real game — drag a piece, fill a row, serve the customer, earn
coins — with a Skip button and a "How to play" replay on the
home screen. Full details in [docs/TUTORIAL.md](docs/TUTORIAL.md).

## Core loop (60–90 second sessions)

1. Three tile pieces are offered at the bottom of the screen.
2. Drag a piece onto the 8×8 grid. It locks in if every cell fits.
3. Completing a row/column — or the shape/ingredient a customer
   ordered — clears those cells and earns coins.
4. Clears earn ingredients (masala, ginger, milk, kulhad, elaichi).
5. Spend coins to upgrade the stall: new recipes, new customers,
   festival decorations (Diwali / Holi / Eid).
6. Come back tomorrow for the daily puzzle and a 7-day streak.

See [docs/GAME_DESIGN.md](docs/GAME_DESIGN.md) for the full design,
including the order system, economy, difficulty and the retention gate.

## Tech choice: Godot 4 (2D)

- **Engine:** Godot 4.4+ (this project targets the 4.4 API surface;
  it should open in 4.4–4.8). Free, tiny builds, GDScript is quick.
- **Language:** GDScript only in v1. No C#, no native plugins.
- **Renderer:** `gl_compatibility` — the low-end-Android renderer.
- **Orientation:** portrait 720×1280 design resolution.
- **Backend:** none in v1. Local save + Play Games cloud save later.
  Leaderboards / events later, only if retention passes the gate.
- **Flutter version:** there is now a complete Flutter + Flame port
  in [`flutter/`](flutter/README.md) — same rules, same design,
  responsive + performance-tuned (see `flutter/README.md` for the
  choices). Pratik chose Flutter for both games on 6 Dec 2026
  (one stack, native performance, Codemagic builds the APK/AAB).
  The Godot project below still works — pick one stack per Play
  app, do not ship both under the same package name.

## Project layout

```
chai-stall-puzzle/
├── project.godot          # Godot 4 project, portrait, gl_compatibility
├── icon.svg               # Placeholder icon (replace before shipping)
├── scenes/
│   └── main.tscn          # Main scene: background + Board node
├── scripts/
│   ├── main.gd            # Startup + wiring (grid + order + wallet)
│   ├── grid.gd            # 8x8 board: can_place / place / clear lines
│   ├── tile_piece.gd      # A draggable piece: shape + ingredient
│   ├── order.gd           # Customer order: need / progress / reward
│   ├── economy.gd         # Coins + ingredients wallet
│   └── effects.gd         # Juice placeholder (see below)
├── data/
│   ├── recipes.json       # Recipes: ingredients needed, coin reward
│   └── orders.json        # Order templates by difficulty
├── docs/
│   ├── GAME_DESIGN.md     # Full game design
│   └── THIRD_PARTY_REPOS.md  # The 5 repos from the reel, verified
├── assets/
│   ├── sprites/           # Art goes here (empty in skeleton)
│   └── audio/             # SFX / music go here (empty in skeleton)
├── CODE_VIEWING.md        # How to view/edit this code in a browser
└── README.md
```

## Building the app (APK / AAB)

See [app.md](app.md) — step-by-step, in plain language: what to
install (Godot 4.6/4.7, export templates, Android SDK, JDK 17,
keystore), how to run it on desktop, how to export a debug APK
for testing, how to export a signed AAB for Google Play, and
internal testing in Play Console. Optimisation notes are in
[docs/OPTIMISATION.md](docs/OPTIMISATION.md). No APK/AAB was
built here — Godot is not installed on this workspace VM.

## How to open it

1. Install **Godot 4.4 or later** (https://godotengine.org/download).
2. Open Godot → **Import** → pick this folder → **Import & Edit**.
3. Press **F5** (or the Play button) to run the main scene.
4. Godot is **not** installed on the workspace VM this was created on,
   so the project has not been opened in the editor yet. The first
   open will create `.godot/` (import cache, git-ignored).

## The 5 repos from the Instagram reel — honest summary

All five are **real, verified repos. All five are 3D tools. None of
them belongs in the 2D core of this puzzle game.** That is not a
dismissal — it is the point. Full verification, URLs, licences and
Godot compatibility are in
[docs/THIRD_PARTY_REPOS.md](docs/THIRD_PARTY_REPOS.md).

| Repo | What it really is | In this 2D puzzle? |
|---|---|---|
| [Jolt Physics](https://github.com/jrouwe/JoltPhysics) | C++ rigid-body physics, MIT. Used in Horizon Forbidden West / Death Stranding 2. Built into Godot 4.6+ as the default **3D** physics engine. | **No.** 2D physics in Godot never uses Jolt. No rigid bodies in a tile puzzle. |
| [Terrain3D](https://github.com/TokisanGames/Terrain3D) | High-performance editable 3D terrain for Godot 4 (GDExtension, MIT). v1.1.0: Godot 4.5–4.8+. | **No.** A 2D grid has no terrain, mountains or heightmaps. |
| [Effekseer](https://github.com/effekseer/Effekseer) + [EffekseerForGodot4](https://github.com/effekseer/EffekseerForGodot4) | Particle-effect editor + Godot 4 plugin (Godot 4.3+, latest 1.80.2 needs 4.6+). Works in 2D **and** 3D. | **Not in v1 — the one exception.** It *could* do steam / sparkle clears. Godot's built-in `GPUParticles2D` does that with zero native plugin, zero extra MB. Revisit only if built-in particles are not enough. See `scripts/effects.gd`. |
| [Voxel Tools](https://github.com/Zylann/godot_voxel) | C++ volumetric 3D terrain for Godot 4 (module, or GDExtension on 4.4.1+). Dig caves / tunnels, destructible worlds. | **No.** Nothing in a tile puzzle is a voxel or a cave. |
| [Recast Navigation](https://github.com/recastnavigation/recastnavigation) | C++ navmesh toolkit (Recast + Detour + DetourCrowd), zlib licence. Industry standard. Godot 4 already bakes navmeshes with Recast internally. | **No.** Nothing moves or pathfinds in a tile puzzle. No NPCs, no crowds. |

**Where they *do* fit:** the second game, **Auto Rickshaw Rush**
(`../auto-rickshaw-rush/`) — a 3D endless runner. Jolt for the
rickshaw / collisions, Terrain3D for the Mumbai street landscape,
Effekseer for near-miss / crash particles, Recast (via Godot's
built-in `NavigationServer3D`) for traffic / crowd pathfinding.
Voxel Tools only if destructible obstacles are ever added — otherwise
it stays out there too.

## Status

Skeleton only — **not a playable game yet.** Grid, pieces, orders and
coins are implemented as clean, commented GDScript (see `scripts/`);
there is no drag-and-drop UI, art, sound, save system, ads or IAP yet.
That is deliberate: the next step is to open it in Godot, wire the
touch/drag input to `grid.gd`, and test the 3-second rule on 10
non-gamers before adding any meta or monetisation.

## Next steps (after pushing to GitHub)

See [CODE_VIEWING.md](CODE_VIEWING.md) for viewing/editing in the
browser (VS Code Web / github.dev) and what Codemagic is and is not
for. To push:

```bash
git remote add origin https://github.com/<your-username>/chai-stall-puzzle.git
git push -u origin main
```

Do **not** push any password, token, keystore or `.env` file.
`.gitignore` already excludes the usual Godot / Android secrets.
