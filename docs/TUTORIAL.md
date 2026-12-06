# Chai Stall Puzzle — Tutorial & Easy Start

User feedback, 6 Dec 2026: **"too difficult — make it user-friendly,
with steps / a tutorial so users understand the game."** This file is
the single source of truth for that fix. The Godot code is in
`scripts/difficulty.gd` + `scripts/tutorial.gd` + `scripts/main.gd`;
the Flutter code mirrors it in `flutter/lib/models/difficulty.dart`,
`flutter/lib/models/tutorial.dart` and
`flutter/lib/game/game_controller.dart`. Keep the two in sync:
same numbers, same 4 steps, same words.

## 1. What changed to make it easier (numbers)

| Before | After |
|---|---|
| Any piece from move 1, incl. L-shapes (20% of tray) | **First 8 placements: only 1×1, domino, 2×2 — no L-shapes.** Singles are 50% of the tray, dominoes 35%, 2×2 15% |
| First orders: 3–5 cells, 50 coins | **First 2 orders: 1–2 cells, 75 coins** — served in the first minute |
| 10 coins / cleared cell, 25 / order cell, start at 0 | **15 / cleared cell, 40 / order cell, start with 20 coins** |
| Hint: 20 coins from the first use | **First Hint in a game is FREE**, then 20 coins |
| No guidance | Coach hints for the first moves (below) + 4-step tutorial |

The later game still gets challenging — that is the point of the
ramp below. Only the **first 2–3 minutes** are made winnable.

## 2. Difficulty ramp (after the easy window)

- **Placements 0–7 (easy window):** easy pieces only, tier-1 orders.
- **Placement 8+:** L-shapes appear in the tray; orders move to
  tier 2 (3–4 cells, 75 coins).
- **Orders served:** tier = 1 for the first 2 orders, then +1 tier
  every 3 orders, capped at tier 4 (6–10 cells, two ingredients,
  180 coins). See `data/orders.json`.
- Lose condition is unchanged: no offered piece fits anywhere on
  the board. With easy pieces early, that should not happen in
  the first minutes.

## 3. Tutorial — 4 steps, over the real game

No tutorial wall before play. The tutorial runs **on top of the
real game** from the first move, and each step advances when the
player actually does the thing — not on a timer.

| Step | Icon | Target on screen | Text (one short sentence) | Advances when… |
|---|---|---|---|---|
| 1 | 👆 | Tray (bottom) | "Drag a tile from the bottom onto the board. It only sticks if it fits." | First piece placed |
| 2 | 🧩 | Board (middle) | "Fill a whole row or column — it clears and you earn coins." | First row/column cleared |
| 3 | 🧑 | Order card (top) | "Clear the ingredient your customer wants. That fills their order." | First order cell cleared |
| 4 | 🪙 | Coins / stall | "Coins upgrade your stall. Stuck? Your first Hint is free — tap 💡." | First order completed (or Next tapped) |

Rules for the tutorial UI (both Godot and Flutter):

- **One step at a time.** Show the icon + title + one sentence,
  highlight the target area, draw an arrow pointing at it.
- **Skip button, always visible.** Skipping ends the tutorial;
  the game keeps going. No penalty for skipping.
- **"How to play" button on the home screen** replays all 4 steps.
- **Simple language, no jargon.** No words like "mechanic",
  "meta" or "grid" in the tutorial text — say "board", "tile",
  "row", "customer", "coins".
- **Icons + words.** Every step has an icon, so it works even
  if the player skims the text.

## 4. Coach hints (first few moves, in-game)

Short one-line hints under the order card, for the first moves
only — they stop once the player has the idea:

- Move 0: "Try the single tile first — it fits anywhere. 👆"
- Move 1: "Fill a whole row or column to clear it. 🧩"
- Move 2: "Clear the ingredient your customer wants. 🧑"
- After that, only if the player has never used a Hint:
  "Stuck? Your first Hint is free — tap 💡."

## 5. How to test it (playtest checklist)

Play the first 3 minutes as a brand-new player and check:

1. Can you place a piece without any instructions? (Step 1 does it.)
2. Do you clear a row in the first 2 minutes without feeling stuck?
3. Do you serve the first customer in the first minute?
4. Do you have ≥ 50 coins after the first order? (Generous economy.)
5. Does the tutorial ever block you from playing? (It must not —
   Skip must always work, and steps advance on real play.)
6. Ask a non-gamer to play: can they finish the tutorial and
   describe the game in one sentence afterwards?

If any answer is "no", the fix belongs in `difficulty.gd` /
`difficulty.dart` (numbers) or `tutorial.gd` / `tutorial.dart`
(words), not in more levels.
