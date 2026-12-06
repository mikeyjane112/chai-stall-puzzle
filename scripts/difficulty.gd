class_name GameDifficulty
extends RefCounted
## Easy-start difficulty curve — the fix for "too difficult".
##
## The first minutes must feel winnable. The board does NOT get
## harder by filling faster; it gets harder only after the
## player has proved the basics, by orders served + pieces
## placed. Full numbers in docs/TUTORIAL.md.
##
## Easy window: the first EASY_PLACEMENTS placements.
##   - Pieces: only 1x1 / domino / 2x2, no L-shapes (50% singles).
##   - Orders: tier 1, 1-2 cells, 75 coins.
## After the window: L-shapes appear, orders grow to tier 2
## (3-4 cells), then tier 3/4 as more orders are served.
## Coins are generous throughout v1: 15 per cleared cell,
## 40 per order cell (see scripts/economy.gd), start with 20.

const EASY_PLACEMENTS: int = 8
const EASY_ORDERS: int = 2


## True while the player is still in the easy window.
static func is_easy_start(placements: int) -> bool:
	return placements < EASY_PLACEMENTS


## Order tier from orders served: 1 for the first 2 orders,
## then +1 tier every 3 orders, capped at 4.
static func tier_for_orders_served(orders_served: int) -> int:
	if orders_served < EASY_ORDERS:
		return 1
	return clampi(orders_served / 3 + 1, 1, 4)


## Friendly coach hint for the first few moves. Empty string
## means "no coaching needed any more".
static func coach_hint(placements: int, hints_used: int) -> String:
	if placements == 0:
		return "Try the single tile first — it fits anywhere. 👆"
	if placements == 1:
		return "Fill a whole row or column to clear it. 🧩"
	if placements == 2:
		return "Clear the ingredient your customer wants. 🧑"
	if hints_used == 0:
		return "Stuck? Your first Hint is free — tap 💡."
	return ""
