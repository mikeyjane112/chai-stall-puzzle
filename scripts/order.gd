class_name CustomerOrder
extends RefCounted
## One customer order: "I need N cells of this ingredient."
##
## Cleared cells feed the order through add_progress().
## An order is the differentiator vs a plain block puzzle —
## see docs/GAME_DESIGN.md. If playtesting shows the twist
## hurts the 3-second readability, orders can be dropped and
## the game still works as row/column clearing.

const CUSTOMERS: Array[String] = [
	"Ravi", "Meera", "Arjun", "Priya", "Kiran", "Anaya", "Vikram", "Lakshmi",
]

var customer_name: String = "Ravi"
var ingredient: int = 0
var needed: int = 4
var progress: int = 0
var reward_coins: int = 50
var reward_ingredient: int = 0


func _init(
	p_customer: String, p_ingredient: int, p_needed: int,
	p_reward_coins: int, p_reward_ingredient: int
) -> void:
	customer_name = p_customer
	ingredient = p_ingredient
	needed = maxi(1, p_needed)
	reward_coins = p_reward_coins
	reward_ingredient = p_reward_ingredient


static func new_random(rng: RandomNumberGenerator = null, tier: int = 1) -> CustomerOrder:
	var r: RandomNumberGenerator = rng if rng != null else RandomNumberGenerator.new()
	if rng == null:
		r.randomize()
	var customer: String = CUSTOMERS[r.randi_range(0, CUSTOMERS.size() - 1)]
	var ingredient: int = r.randi_range(0, TilePiece.INGREDIENTS.size() - 1)
	# Easy start (see scripts/difficulty.gd + docs/TUTORIAL.md):
	# tier 1 = first orders, 1-2 cells, 75 coins — a new player
	# serves a customer in the first minute. Tiers rise with
	# orders served (main.gd): 2 = 3-4 cells, 3 = 5-7, 4 = 6-10.
	var needed: int = 2
	var reward_coins: int = 75
	match clampi(tier, 1, 4):
		1:
			needed = r.randi_range(1, 2)
			reward_coins = 75
		2:
			needed = r.randi_range(3, 4)
			reward_coins = 75
		3:
			needed = r.randi_range(5, 7)
			reward_coins = 120
		_:
			needed = r.randi_range(6, 10)
			reward_coins = 180
	var reward_ingredient: int = r.randi_range(0, TilePiece.INGREDIENTS.size() - 1)
	return CustomerOrder.new(customer, ingredient, needed, reward_coins, reward_ingredient)


## First-order helper: same as tier 1, explicit for the tutorial.
static func new_easy(rng: RandomNumberGenerator) -> CustomerOrder:
	return CustomerOrder.new_random(rng, 1)


## Feeds cleared ingredient ids into the order.
## Returns how many of them counted towards this order.
func add_progress(cleared_ingredients: Array[int]) -> int:
	var counted := 0
	for id in cleared_ingredients:
		if id == ingredient and progress < needed:
			progress += 1
			counted += 1
	return counted


func is_complete() -> bool:
	return progress >= needed


func describe() -> String:
	return "%s wants %d x %s (%d/%d)" % [
		customer_name, needed, TilePiece.INGREDIENTS[ingredient], progress, needed,
	]
