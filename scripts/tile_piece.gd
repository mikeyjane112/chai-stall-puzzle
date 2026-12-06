class_name TilePiece
extends RefCounted
## One draggable piece: a small shape + one ingredient.
##
## `shape` is a list of cell offsets from the piece origin
## (top-left cell of the piece). `ingredient` is an index into
## INGREDIENTS. A piece is always one ingredient — mixed-ingredient
## pieces are a later difficulty twist, not v1.

const INGREDIENTS: Array[String] = ["masala", "ginger", "milk", "kulhad", "elaichi"]

var shape: Array[Vector2i] = []
var ingredient: int = 0


func _init(p_shape: Array[Vector2i], p_ingredient: int) -> void:
	shape = p_shape
	ingredient = clampi(p_ingredient, 0, INGREDIENTS.size() - 1)


func ingredient_name() -> String:
	return INGREDIENTS[ingredient]


func cell_count() -> int:
	return shape.size()


static func single(ingredient: int) -> TilePiece:
	return TilePiece.new([Vector2i(0, 0)], ingredient)


static func domino_h(ingredient: int) -> TilePiece:
	return TilePiece.new([Vector2i(0, 0), Vector2i(1, 0)], ingredient)


static func domino_v(ingredient: int) -> TilePiece:
	return TilePiece.new([Vector2i(0, 0), Vector2i(0, 1)], ingredient)


static func l_shape(ingredient: int) -> TilePiece:
	return TilePiece.new([Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1)], ingredient)


static func square_2x2(ingredient: int) -> TilePiece:
	return TilePiece.new(
		[Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)], ingredient
	)


## Easy-start pieces: only 1x1, dominoes and 2x2 — NO L-shapes.
## Singles are the most common (half the tray) so the first
## minutes always have a piece that fits anywhere. L-shapes
## only appear once the player has placed EASY_PLACEMENTS
## pieces (see scripts/difficulty.gd).
static func random_easy_piece(rng: RandomNumberGenerator) -> TilePiece:
	var roll: int = rng.randi_range(1, 100)
	var make: Callable = TilePiece.single
	if roll <= 50:
		make = TilePiece.single
	elif roll <= 70:
		make = TilePiece.domino_h
	elif roll <= 85:
		make = TilePiece.domino_v
	else:
		make = TilePiece.square_2x2
	var ingredient: int = rng.randi_range(0, INGREDIENTS.size() - 1)
	return make.call(ingredient)


static func random_piece(
	rng: RandomNumberGenerator, easy: bool = false
) -> TilePiece:
	if easy:
		return random_easy_piece(rng)
	var makers: Array[Callable] = [
		TilePiece.single, TilePiece.domino_h, TilePiece.domino_v,
		TilePiece.l_shape, TilePiece.square_2x2,
	]
	var make: Callable = makers[rng.randi_range(0, makers.size() - 1)]
	var ingredient: int = rng.randi_range(0, INGREDIENTS.size() - 1)
	return make.call(ingredient)
