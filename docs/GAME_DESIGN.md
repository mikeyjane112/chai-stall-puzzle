# Chai Stall Puzzle — Game Design

## Concept

You run a chai stall. Customers order chai and snacks. You serve them
by placing tile pieces on a grid — not by tapping a menu. The puzzle
*is* the serving.

Theme: Indian street food — kulhad chai, masala, ginger, elaichi,
vada pav, samosa, jalebi. Warm colours (amber / brown / cream), steam,
a busy street-stall feel. No words needed in the core loop: icons,
numbers and colours only, so it works in Hindi, Tamil, Telugu,
Bengali and English with the same build.

## Core loop

1. The board is an **8×8 grid** (`scripts/grid.gd`).
2. Three pieces are offered at the bottom. Each piece is a small
   shape (1–5 cells) with one ingredient (`scripts/tile_piece.gd`).
3. Drag a piece onto the board. It locks in only if every cell is
   inside the board and empty. Invalid drops snap back — never
   silently fail.
4. **Clearing:**
   - A full row or column clears (classic block-puzzle rule).
   - Clearing cells of the ingredient the current customer ordered
     fills that order (`scripts/order.gd`).
5. A completed order pays coins + 1 ingredient, and a new customer
   arrives. Orders get harder: more cells, two ingredients, a
   move/time pressure in later levels — never in the first session.
6. Coins buy stall upgrades: new recipes (new ingredients appear),
   new customers, festival decorations. Upgrades are visible — the
   stall visibly gets busier / prettier.
7. **Daily puzzle + 7-day streak** is the reason to return tomorrow.
   One session is 60–90 seconds.

## The order twist (what makes it not a Block Blast! clone)

Do **not** copy Block Blast!'s exact grid/rules. The differentiator
is order-based clearing: you are not just clearing any line, you are
clearing the shape/ingredient the customer ordered. If playtesting
shows the twist hurts the 3-second readability, cut the twist and
differentiate on theme + meta only. Readability beats cleverness.

## Economy (`scripts/economy.gd`)

- **Coins:** earned 10 per cleared cell, +25 per order-progress cell,
  order completion bonus from `data/orders.json`.
- **Ingredients:** masala, ginger, milk, kulhad, elaichi. Earned by
  completing orders. Spent on recipes (`data/recipes.json`).
- **No pay-to-win, no energy wall, no loot boxes.** v1 monetisation,
  only after the retention gate: rewarded video (extra life / hints /
  2× coins), interstitials *between* sessions only, remove-ads
  ₹99–₹199 / $2.99–$4.99, hints and cosmetic skins.
- **No real-money gaming.** The Promotion and Regulation of Online
  Gaming Act, 2025 banned RMG in India. This game takes no stake.

## Difficulty

- Start: 8×8 board, 1-ingredient orders of 3–4 cells, generous pieces.
- Ramp: orders need 6–10 cells, then two ingredients; pieces get
  awkward shapes. The board filling up is the lose condition — the
  player must clear faster than pieces arrive.
- First unlock costs 1–2 runs, not 40. Play starts in <3 seconds,
  no tutorial walls. A 3-second-readable mechanic is the whole bet.

## Retention gate — do not skip this

Before spending anything on ads or user acquisition:

- **D1 < 25%** → fix onboarding / first 90 seconds, or kill the
  prototype. Do not add more levels.
- **D1 30–40% and D7 ≥ 10%** → good enough to scale (top-quartile
  for puzzle/casual).
- **D30 < 2%** → no LiveOps/meta yet. Add daily / streak /
  collection first.

Test with 50–100 people on Play internal testing. Check which
mini-game / mechanic retains best in Mugen first if possible — that
is the cheapest validation available.

## Technical constraints (India-first)

- Download **<30 MB**, install <150 MB, offline-first.
- Runs on 2–3 GB RAM, Helio G-series, 60 fps, `gl_compatibility`.
- No text in the core loop; localise only the store listing, menus
  and daily-event text (Hindi first, then Tamil / Telugu / Bengali).
- Price IAP in rupees (₹49 / ₹99 / ₹199), UPI-friendly.
- Crash / ANR rate on low-end devices is a launch metric, not an
  afterthought. Test on a sub-₹10,000 phone.

## Juice / feel (where Effekseer would go — later, maybe never)

- Satisfying clears: pop + steam puff + a short chime. A clear must
  *feel* good in a 10-second clip — Reels/TikTok is the discovery
  channel. Build a one-tap share/replay button.
- Godot's built-in `GPUParticles2D` is the v1 choice
  (`scripts/effects.gd` is a placeholder for that). Effekseer
  (`effekseer/EffekseerForGodot4`, Godot 4.3+) is the *only* one of
  the 5 reel repos that can work in 2D — and it is still not needed
  in v1. It adds a native plugin and build complexity for an effect
  the built-in particles already do.

## Scope lock for v1

One stall. One grid. 12 recipes. 3 upgrades each. Daily puzzle.
Streak. Rewarded video + remove-ads. **That is all.** No multiplayer,
no real-time features, no collection of shallow mini-games — ship
one polished loop, then decide from retention data.

## If this fails the retention gate

Pivot to the tycoon version (same art/theme/economy code, idle
cooking loop) — do **not** pivot to a plain endless runner, which
fails the same gate for structural reasons (incumbents, category
decline, 3D cost). See `../auto-rickshaw-rush/README.md` for the
runner, which is a separate, later bet with a real twist.
