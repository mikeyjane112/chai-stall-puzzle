class_name Wallet
extends RefCounted
## Coins + ingredients. No ads, no IAP, no save in v1 —
## this is the pure economy. Monetisation (rewarded video,
## remove-ads) is added only after the retention gate passes.
## See docs/GAME_DESIGN.md.

const COINS_PER_CLEARED_CELL: int = 15
const COINS_PER_ORDER_CELL: int = 40
const HINT_COST: int = 20
const STARTING_COINS: int = 20
## The first Hint in a game is free — see main.gd use_hint().

var coins: int = STARTING_COINS
var ingredients: Dictionary = {}


func _init() -> void:
	for name in TilePiece.INGREDIENTS:
		ingredients[name] = 0


func add_coins(amount: int) -> void:
	coins = maxi(0, coins + amount)


func spend_coins(amount: int) -> bool:
	if amount < 0 or coins < amount:
		return false
	coins -= amount
	return true


func add_ingredient(name: String, amount: int) -> void:
	if not ingredients.has(name):
		return
	ingredients[name] = maxi(0, int(ingredients[name]) + amount)


func get_ingredient_count(name: String) -> int:
	return int(ingredients.get(name, 0))


## Coins earned for one placement. Order cells pay more —
## the order is the goal, clearing is the means.
func coins_for_placement(cleared_cells: int, order_cells: int) -> int:
	return cleared_cells * COINS_PER_CLEARED_CELL + order_cells * COINS_PER_ORDER_CELL
