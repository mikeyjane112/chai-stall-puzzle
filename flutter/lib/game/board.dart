import 'dart:math' as math;
import '../models/ingredient.dart';
import '../models/piece.dart';

/// The 8x8 board. Pure Dart — no Flutter, no Flame — so it is
/// unit-testable (`test/board_test.dart`). Port of Godot
/// `scripts/grid.gd`: same flat storage, same can_place / place /
/// clear-full-lines rules. The UI (Flame) only calls these methods.
class Board {
  static const cols = 8;
  static const rows = 8;

  final List<bool> occupied = List.filled(cols * rows, false);
  final List<Ingredient?> cellIngredient =
      List.filled(cols * rows, null);

  int _index(int x, int y) => y * cols + x;

  bool _inBounds(int x, int y) =>
      x >= 0 && x < cols && y >= 0 && y < rows;

  bool canPlace(TilePiece piece, math.Point<int> origin) {
    for (final off in piece.shape) {
      final x = origin.x + off.x;
      final y = origin.y + off.y;
      if (!_inBounds(x, y)) return false;
      if (occupied[_index(x, y)]) return false;
    }
    return true;
  }

  /// Returns null if it does not fit (changes nothing — the
  /// dragged piece snaps back in the UI). Otherwise the placed
  /// result, including which ingredients were cleared.
  PlaceResult? placePiece(TilePiece piece, math.Point<int> origin) {
    if (!canPlace(piece, origin)) return null;
    for (final off in piece.shape) {
      final i = _index(origin.x + off.x, origin.y + off.y);
      occupied[i] = true;
      cellIngredient[i] = piece.ingredient;
    }
    final cleared = _clearFullLines();
    return PlaceResult(clearedIngredients: cleared);
  }

  List<Ingredient> _clearFullLines() {
    final cleared = <Ingredient>[];
    final rowsToClear = <int>[];
    final colsToClear = <int>[];
    for (var y = 0; y < rows; y++) {
      if (List.generate(cols, (x) => occupied[_index(x, y)])
          .every((v) => v)) {
        rowsToClear.add(y);
      }
    }
    for (var x = 0; x < cols; x++) {
      if (List.generate(rows, (y) => occupied[_index(x, y)])
          .every((v) => v)) {
        colsToClear.add(x);
      }
    }
    for (final y in rowsToClear) {
      for (var x = 0; x < cols; x++) {
        final i = _index(x, y);
        final ing = cellIngredient[i];
        if (ing != null) cleared.add(ing);
        occupied[i] = false;
        cellIngredient[i] = null;
      }
    }
    for (final x in colsToClear) {
      for (var y = 0; y < rows; y++) {
        final i = _index(x, y);
        if (occupied[i]) {
          final ing = cellIngredient[i];
          if (ing != null) cleared.add(ing);
          occupied[i] = false;
          cellIngredient[i] = null;
        }
      }
    }
    return cleared;
  }

  /// Lose condition is NOT "board full" — it is "none of the
  /// offered pieces fits anywhere" (same as Godot main.gd).
  bool anyPieceFits(List<TilePiece> pieces) {
    for (final piece in pieces) {
      for (var y = 0; y < rows; y++) {
        for (var x = 0; x < cols; x++) {
          if (canPlace(piece, math.Point(x, y))) return true;
        }
      }
    }
    return false;
  }

  void reset() {
    occupied.fillRange(0, occupied.length, false);
    cellIngredient.fillRange(0, cellIngredient.length, null);
  }
}

class PlaceResult {
  const PlaceResult({required this.clearedIngredients});
  final List<Ingredient> clearedIngredients;
  int get clearedCells => clearedIngredients.length;
}
