extends Node2D
## Main scene controller — Chai Stall Puzzle (skeleton, Godot 4).
##
## Wires the board (grid.gd), the current customer order
## (order.gd), the wallet (economy.gd), the easy-start
## difficulty (difficulty.gd) and the first-time tutorial
## (tutorial.gd) together.
##
## Easy start (see docs/TUTORIAL.md): the first 8 placements
## use only easy pieces (no L-shapes), the first 2 orders need
## only 1-2 cells, coins are generous (15/cleared cell,
## 40/order cell, start with 20), and the first Hint is free.
## The tutorial runs over the real game — 4 steps, Skip anytime.
##
## NOT wired yet (next step in the editor): touch / drag input.
## Drag a piece -> grid.can_place() -> grid.place_piece() ->
## _on_piece_placed() below. Invalid drops must snap back.
## The UI reads tutorial.current_step() each frame to highlight
## its "target" (tray / board / order / coins) and show the step
## text; it calls skip_tutorial() from the Skip button and
## replay_tutorial() from "How to play" on the home screen.

var grid: ChaiGrid
var effects: StallEffects
var current_order: CustomerOrder
var wallet: Wallet
var tutorial: StallTutorial
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

var placements: int = 0
var orders_served: int = 0
var hints_used: int = 0


func _ready() -> void:
	rng.randomize()
	wallet = Wallet.new()
	tutorial = StallTutorial.new()
	grid = ChaiGrid.new()
	grid.position = Vector2(60, 320)
	add_child(grid)
	effects = StallEffects.new()
	add_child(effects)
	current_order = CustomerOrder.new_random(rng, 1)
	print("Chai Stall Puzzle ready. Order: ", current_order.describe())
	print("Coins: ", wallet.coins)
	print("Tutorial: ", tutorial.current_step()["title"])


## Call this after a successful drag-and-drop placement.
## `origin` is the board cell the piece's top-left lands on.
func try_place(piece: TilePiece, origin: Vector2i) -> bool:
	var result: Dictionary = grid.place_piece(piece, origin)
	if not bool(result["placed"]):
		return false
	placements += 1
	tutorial.on_placed()
	var cleared_ingredients: Array[int] = result["cleared_ingredients"]
	var order_cells: int = current_order.add_progress(cleared_ingredients)
	if int(result["cleared"]) > 0:
		tutorial.on_cleared()
	if order_cells > 0:
		tutorial.on_order_progress()
	var earned: int = wallet.coins_for_placement(int(result["cleared"]), order_cells)
	wallet.add_coins(earned)
	if int(result["cleared"]) > 0:
		effects.play_steam(grid.position + Vector2(origin) * ChaiGrid.CELL_SIZE)
	if current_order.is_complete():
		wallet.add_coins(current_order.reward_coins)
		wallet.add_ingredient(
			TilePiece.INGREDIENTS[current_order.reward_ingredient], 1
		)
		effects.play_sparkle(Vector2(360, 200))
		orders_served += 1
		tutorial.on_order_complete()
		print(
			"Order complete! +", current_order.reward_coins, " coins, +1 ",
			TilePiece.INGREDIENTS[current_order.reward_ingredient]
		)
		current_order = CustomerOrder.new_random(
			rng, GameDifficulty.tier_for_orders_served(orders_served)
		)
		print("New order: ", current_order.describe())
	return true


## Hint: first one in a game is free, then 20 coins.
## Swaps one tray piece for a fresh one. Returns false if
## the player cannot afford it (after the free one).
func use_hint() -> bool:
	if hints_used == 0:
		hints_used += 1
		return true
	if not wallet.spend_coins(Wallet.HINT_COST):
		return false
	hints_used += 1
	return true


func hint_label() -> String:
	if hints_used == 0:
		return "💡 Hint (FREE)"
	return "💡 Hint (%d)" % Wallet.HINT_COST


func coach_hint() -> String:
	return GameDifficulty.coach_hint(placements, hints_used)


func skip_tutorial() -> void:
	tutorial.skip()


func replay_tutorial() -> void:
	tutorial.restart()


func offer_pieces() -> Array[TilePiece]:
	# The three pieces offered at the bottom of the screen.
	# Easy start: only easy pieces (no L-shapes) for the
	# first EASY_PLACEMENTS placements.
	var easy: bool = GameDifficulty.is_easy_start(placements)
	var pieces: Array[TilePiece] = []
	for i in 3:
		pieces.append(TilePiece.random_piece(rng, easy))
	return pieces
