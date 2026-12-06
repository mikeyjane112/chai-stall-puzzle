class_name StallTutorial
extends RefCounted
## Step-by-step first-time tutorial — 4 short steps, plain words.
##
## Each step names the part of the screen it points at
## ("tray" / "board" / "order" / "coins"), one icon and one
## short sentence. No jargon. The UI highlights that target
## and shows an arrow; the player can always Skip.
## The tutorial advances on real play, not on a timer:
##   step 0 -> first piece placed
##   step 1 -> first row/column cleared
##   step 2 -> first order progress (an order cell cleared)
##   step 3 -> first order completed (or Next is tapped)
## Replay any time from the home screen "How to play" button.

const STEPS: Array[Dictionary] = [
	{
		"icon": "👆", "target": "tray",
		"title": "Drag a piece",
		"body": "Drag a tile from the bottom onto the board. It only sticks if it fits.",
	},
	{
		"icon": "🧩", "target": "board",
		"title": "Fill a row to clear it",
		"body": "Fill a whole row or column — it clears and you earn coins.",
	},
	{
		"icon": "🧑", "target": "order",
		"title": "Serve the customer",
		"body": "Clear the ingredient your customer wants. That fills their order.",
	},
	{
		"icon": "🪙", "target": "coins",
		"title": "Earn coins, upgrade your stall",
		"body": "Coins upgrade your stall. Stuck? Your first Hint is free — tap 💡.",
	},
]

var step_index: int = 0
var active: bool = true
var seen: bool = false


func current_step() -> Dictionary:
	if step_index < STEPS.size():
		return STEPS[step_index]
	return STEPS[STEPS.size() - 1]


func is_finished() -> bool:
	return not active or step_index >= STEPS.size()


func next_step() -> void:
	step_index += 1
	if step_index >= STEPS.size():
		active = false
		seen = true


func skip() -> void:
	active = false
	seen = true


func restart() -> void:
	step_index = 0
	active = true


## Advance from a real game event. Returns true if it moved.
func on_placed() -> bool:
	if active and step_index == 0:
		next_step()
		return true
	return false


func on_cleared() -> bool:
	if active and step_index == 1:
		next_step()
		return true
	return false


func on_order_progress() -> bool:
	if active and step_index == 2:
		next_step()
		return true
	return false


func on_order_complete() -> bool:
	if active and step_index == 3:
		next_step()
		return true
	return false
