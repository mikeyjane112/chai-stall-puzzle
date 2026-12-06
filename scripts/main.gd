extends Node2D
## Main scene controller — Chai Stall Puzzle (skeleton, Godot 4).
##
## Wires the board (grid.gd), the current customer order
## (order.gd) and the wallet (economy.gd) together.
## The real game loop lives in those three scripts; this file
## only owns startup, placement scoring and order turnover.
##
## NOT wired yet (next step in the editor): touch / drag input.
## Drag a piece -> grid.can_place() -> grid.place_piece() ->
## _on_piece_placed() below. Invalid drops must snap back.
##
## 3-second rule: the game must be playable with no tutorial
## wall. First tile is pre-placed as a hint in grid.gd.

var grid: ChaiGrid
var effects: StallEffects
var current_order: CustomerOrder
var wallet: Wallet
var rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	rng.randomize()
	wallet = Wallet.new()
	grid = ChaiGrid.new()
	grid.position = Vector2(60, 320)
	add_child(grid)
	effects = StallEffects.new()
	add_child(effects)
	current_order = CustomerOrder.new_random(rng)
	print("Chai Stall Puzzle ready. Order: ", current_order.describe())
	print("Coins: ", wallet.coins)


## Call this after a successful drag-and-drop placement.
## `origin` is the board cell the piece's top-left lands on.
func try_place(piece: TilePiece, origin: Vector2i) -> bool:
	var result: Dictionary = grid.place_piece(piece, origin)
	if not bool(result["placed"]):
		return false
	var cleared_ingredients: Array[int] = result["cleared_ingredients"]
	var order_cells: int = current_order.add_progress(cleared_ingredients)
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
		print(
			"Order complete! +", current_order.reward_coins, " coins, +1 ",
			TilePiece.INGREDIENTS[current_order.reward_ingredient]
		)
		current_order = CustomerOrder.new_random(rng)
		print("New order: ", current_order.describe())
	return true


func offer_pieces() -> Array[TilePiece]:
	# The three pieces offered at the bottom of the screen.
	var pieces: Array[TilePiece] = []
	for i in 3:
		pieces.append(TilePiece.random_piece(rng))
	return pieces
