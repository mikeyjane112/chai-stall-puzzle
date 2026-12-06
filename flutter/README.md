# Chai Stall Puzzle — Flutter + Flame

**Decision (6 Dec 2026, Pratik said "decide yourself"):** Flutter + Flame
for BOTH games, not React TSX. One stack for both, native mobile
performance, Flutter is Pratik's core skill, Codemagic builds APK/AAB
directly from the repo. React TSX would be web-only and need a
wrapper for an APK, and game-loop performance in the React DOM is
worse. The Godot 2D project in the parent folder stays — this is
the Flutter port of the same design, same rules.

## What it is

- 8×8 grid, drag/tap pieces (Masala, Ginger, Milk, Kulhad,
  Elaichi — the Godot ingredient list), clear full rows/columns,
  customer orders,
  coins, stall upgrades (Roadside Tapri → Busy Tapri → Popular
  Stall → Famous Chai Adda), Daily Puzzle (seeded, same board
  for everyone on the same day), Hint (20 coins), New Game,
  game-over when no offered piece fits.
- Rules ported 1:1 from the Godot scripts (`../scripts/grid.gd`,
  `tile_piece.gd`, `order.gd`, `economy.gd`) and `data/recipes.json`
  (12 recipes) / `data/orders.json` (4 difficulty tiers).

## Layout

```
flutter/
├── pubspec.yaml            # flame ^1.17, shared_preferences
├── lib/
│   ├── main.dart           # portrait-only, home route
│   ├── models/
│   │   ├── ingredient.dart # 5 ingredients + colours/glyphs
│   │   ├── piece.dart      # shapes (single/domino/L/2x2) — Godot port
│   │   ├── order.dart      # customer order + tiers — Godot port
│   │   ├── wallet.dart     # coins + ingredients — Godot port
│   │   └── recipes.dart    # 12 recipes — data/recipes.json port
│   ├── game/
│   │   ├── board.dart      # pure-Dart 8x8 logic, unit-tested
│   │   ├── game_controller.dart  # session: board+tray+order+wallet
│   │   └── chai_game.dart  # FlameGame: canvas board + capped sparks
│   ├── screens/
│   │   ├── home_screen.dart    # play / daily / 12 recipes
│   │   └── game_screen.dart    # HUD + Flame board + drag tray
│   └── utils/
│       └── responsive.dart # breakpoints, board sizing, 48px targets
└── test/
    └── board_test.dart     # board logic tests (run: flutter test)
```

## Responsive — how it works

- Portrait-first. `Responsive.boardSize()` sizes the board from
  `LayoutBuilder` constraints: full width minus padding, capped at
  58% of height and 560px, so it never crowds the tray on tall
  phones or overflows on a 360px phone.
- Breakpoints on the short side: <400px = small phone, >=600px =
  tablet (recipe grid goes 2 → 3 columns, text stops growing).
- `SafeArea` everywhere; touch targets never below 48px
  (Material minimum), even for a 1×1 piece on a 360px phone.
- Text scales a little with width, then stops (14–18px).

## Performance — how it stays fast

- **The board is Flame canvas, not Flutter widgets.** 64 cells are
  drawn as rounded rects on one canvas per frame. The HUD is
  Flutter widgets that rebuild only when `GameController`
  notifies (a few times per placement) — never 60×/second.
  `setState` is never called from the game loop.
- **Particles capped:** at most 24 sparkle dots, pooled, fixed
  lifetime. No allocation in the hot loop.
- **RepaintBoundary** around the `GameWidget`, so board repaints
  do not repaint the HUD and vice versa.
- **`const` widgets** for the HUD chips, buttons and recipe cards.
- **No image assets in v1** — tiles are coloured rects + emoji
  glyphs, so the APK stays small and there is nothing to preload
  or decode on a low-end phone. Art can be added later as a
  single sprite atlas (see below).
- **Game loop only runs while playing:** the `FlameGame` is
  created per `GameScreen`, not at app start.
- **Save:** best score / coins are the next step with
  `shared_preferences` (dependency already in pubspec) — not
  wired yet, deliberately, until the retention test passes.

## Run / build

```bash
cd flutter
flutter pub get
flutter run            # debug on a plugged-in phone / emulator
flutter test           # board logic tests
flutter build apk --release        # test APK (see ../app.md, Flutter section)
flutter build appbundle --release  # AAB for Google Play
```

Full APK/AAB + Codemagic steps are in `../app.md` (Flutter section).
Codemagic: connect this repo, pick the Flutter workflow, point it
at `chai-stall-puzzle/flutter/` — it builds the APK/AAB, no local
Android SDK needed.

## Easy start + tutorial (updated 6 Dec 2026)

New players found the game too difficult, so the first 2–3
minutes are deliberately winnable — same numbers as the Godot
project (`../docs/TUTORIAL.md`, `../scripts/difficulty.gd`):

- **First 8 placements:** only 1×1, domino and 2×2 pieces —
  **no L-shapes**. Singles are 50% of the tray.
- **First 2 orders:** 1–2 cells, **75 coins**.
- **Generous coins:** 15 / cleared cell, 40 / order cell,
  start with 20 coins. **First Hint is FREE**, then 20.
- **Ramp after:** L-shapes appear, orders grow to tier 2
  (3–4 cells), then tier 3/4 as more orders are served.
- **Tutorial:** 4 steps over the real game
  (`lib/models/tutorial.dart`, `lib/screens/tutorial_screen.dart`) —
  1) drag a piece, 2) fill a row to clear it, 3) serve the
  customer, 4) earn coins and upgrade. One icon + one short
  sentence per step, Skip button always visible, "How to play"
  on the home screen replays it. Coach hints cover the first
  few moves. Tests in `test/tutorial_test.dart`.

## Status

Written, not compiled here — Flutter is not installed on the
workspace VM. First run on a machine with Flutter 3.22+ is
`flutter pub get && flutter run`. If Flame's API has moved on,
`flutter pub outdated` + the Flame migration guide is the fix;
the game logic in `lib/game/board.dart` has no Flame dependency
and its tests run with plain `flutter test`.
