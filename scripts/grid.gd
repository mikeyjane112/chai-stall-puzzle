class_name ChaiGrid
extends Node2D
## The 8x8 board for Chai Stall Puzzle.
##
## Cells are stored flat: index = y * COLS + x.
## `occupied[i]` says if the cell is filled; `cell_ingredient[i]`
## says which ingredient is in it (-1 = empty).
## The grid knows nothing about UI, dragging or money — it only
## answers "can this piece go here?", places it, and clears
## full rows / columns. main.gd turns the result into score
## and order progress.

const COLS: int = 8
const ROWS: int = 8
const CELL_SIZE: int = 64
const EMPTY: int = -1

var occupied: Array[bool] = []
var cell_ingredient: Array[int] = []


func _init() -> void:
	occupied.resize(COLS * ROWS)
	occupied.fill(false)
	cell_ingredient.resize(COLS * ROWS)
	cell_ingredient.fill(EMPTY)


func _ready() -> void:
	queue_redraw()


func _draw() -> void:
	# Simple placeholder board: cream cells on a dark stall counter.
	# Real art replaces this with sprites; the logic does not care.
	for y in ROWS:
		for x in COLS:
			var rect := Rect2(x * CELL_SIZE, y * CELL_SIZE, CELL_SIZE - 2, CELL_SIZE - 2)
			var colour := Color(0.98, 0.94, 0.86) if occupied[y * COLS + x] else Color(0.98, 0.94, 0.86, 0.25)
			draw_rect(rect, colour)


func _index(cell: Vector2i) -> int:
	return cell.y * COLS + cell.x


func _in_bounds(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.x < COLS and cell.y >= 0 and cell.y < ROWS


func can_place(piece: TilePiece, origin: Vector2i) -> bool:
	for offset in piece.shape:
		var cell: Vector2i = origin + offset
		if not _in_bounds(cell):
			return false
		if occupied[_index(cell)]:
			return false
	return true


## Places the piece. Returns a Dictionary:
## { "placed": bool, "cleared": int, "cleared_ingredients": Array[int] }
## Returns placed=false (and changes nothing) if it does not fit.
## Callers must check "placed" — an invalid drop snaps back in the UI.
func place_piece(piece: TilePiece, origin: Vector2i) -> Dictionary:
	if not can_place(piece, origin):
		return {"placed": false, "cleared": 0, "cleared_ingredients": []}
	for offset in piece.shape:
		var cell: Vector2i = origin + offset
		var i: int = _index(cell)
		occupied[i] = true
		cell_ingredient[i] = piece.ingredient
	var cleared_ingredients: Array[int] = _clear_full_lines()
	queue_redraw()
	return {
		"placed": true,
		"cleared": cleared_ingredients.size(),
		"cleared_ingredients": cleared_ingredients,
	}


func _clear_full_lines() -> Array[int]:
	var cleared: Array[int] = []
	var rows_to_clear: Array[int] = []
	var cols_to_clear: Array[int] = []
	for y in ROWS:
		var full := true
		for x in COLS:
			if not occupied[y * COLS + x]:
				full = false
				break
		if full:
			rows_to_clear.append(y)
	for x in COLS:
		var full := true
		for y in ROWS:
			if not occupied[y * COLS + x]:
				full = false
				break
		if full:
			cols_to_clear.append(x)
	for y in rows_to_clear:
		for x in COLS:
			var i: int = y * COLS + x
			cleared.append(cell_ingredient[i])
			occupied[i] = false
			cell_ingredient[i] = EMPTY
	for x in cols_to_clear:
		for y in ROWS:
			var i: int = y * COLS + x
			if occupied[i]:
				cleared.append(cell_ingredient[i])
				occupied[i] = false
				cell_ingredient[i] = EMPTY
	return cleared


func is_full() -> bool:
	# True only if no empty cell at all. The real lose condition
	# is "none of the three offered pieces fits anywhere" — that
	# check lives in main.gd, which tries can_place() for each piece.
	for value in occupied:
		if not value:
			return false
	return true


func reset() -> void:
	occupied.fill(false)
	cell_ingredient.fill(EMPTY)
	queue_redraw()
