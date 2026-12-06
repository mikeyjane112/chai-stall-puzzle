import 'dart:math' as math;
import 'package:chai_stall_puzzle/game/board.dart';
import 'package:chai_stall_puzzle/models/ingredient.dart';
import 'package:chai_stall_puzzle/models/piece.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('single piece places, full row clears', () {
    final board = Board();
    for (var x = 0; x < Board.cols; x++) {
      final result = board.placePiece(
        TilePiece.single(Ingredient.masala),
        math.Point(x, 0),
      );
      expect(result, isNotNull);
    }
    // Last placement completed the row, so the row is empty again.
    expect(board.occupied.every((v) => !v), isTrue);
  });

  test('overlapping placement is rejected and changes nothing', () {
    final board = Board();
    expect(
      board.placePiece(
        TilePiece.single(Ingredient.milk),
        const math.Point(0, 0),
      ),
      isNotNull,
    );
    expect(
      board.placePiece(
        TilePiece.single(Ingredient.ginger),
        const math.Point(0, 0),
      ),
      isNull,
    );
    expect(board.occupied[0], isTrue);
  });

  test('no piece fits means game over', () {
    final board = Board();
    final pieces = [TilePiece.square2x2(Ingredient.masala)];
    expect(board.anyPieceFits(pieces), isTrue);
    // Fill every cell directly (placing singles one by one would
    // clear full rows as they complete, so set the board state).
    for (var i = 0; i < board.occupied.length; i++) {
      board.occupied[i] = true;
      board.cellIngredient[i] = Ingredient.milk;
    }
    // Free a single cell: a 2x2 still cannot fit anywhere.
    board.occupied[0] = false;
    board.cellIngredient[0] = null;
    expect(board.anyPieceFits(pieces), isFalse);
    // A single-cell piece does fit in that one free cell.
    expect(
      board.anyPieceFits([TilePiece.single(Ingredient.ginger)]),
      isTrue,
    );
  });
}
