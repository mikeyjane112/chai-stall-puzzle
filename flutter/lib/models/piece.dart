import 'dart:math' as math;
import 'ingredient.dart';

/// One draggable piece: a small shape + one ingredient.
/// Port of `scripts/tile_piece.gd` — same shapes, same rules:
/// shape = cell offsets from the piece origin (top-left cell).
class TilePiece {
  const TilePiece({required this.shape, required this.ingredient});

  /// Offsets as (x, y) cell pairs.
  final List<math.Point<int>> shape;
  final Ingredient ingredient;

  int get cellCount => shape.length;

  int get width =>
      shape.map((p) => p.x).reduce(math.max) + 1;
  int get height =>
      shape.map((p) => p.y).reduce(math.max) + 1;

  static TilePiece single(Ingredient i) =>
      TilePiece(shape: [const math.Point(0, 0)], ingredient: i);

  static TilePiece dominoH(Ingredient i) => TilePiece(shape: [
        const math.Point(0, 0),
        const math.Point(1, 0),
      ], ingredient: i);

  static TilePiece dominoV(Ingredient i) => TilePiece(shape: [
        const math.Point(0, 0),
        const math.Point(0, 1),
      ], ingredient: i);

  static TilePiece lShape(Ingredient i) => TilePiece(shape: [
        const math.Point(0, 0),
        const math.Point(0, 1),
        const math.Point(1, 1),
      ], ingredient: i);

  static TilePiece square2x2(Ingredient i) => TilePiece(shape: [
        const math.Point(0, 0),
        const math.Point(1, 0),
        const math.Point(0, 1),
        const math.Point(1, 1),
      ], ingredient: i);

  /// Easy-start pieces: only 1x1, dominoes and 2x2 — NO L-shapes.
  /// Singles are 50% of the tray so the first minutes always have
  /// a piece that fits anywhere. Mirrors Godot tile_piece.gd.
  static TilePiece randomEasy(math.Random rng) {
    final roll = rng.nextInt(100) + 1;
    final TilePiece Function(Ingredient) make;
    if (roll <= 50) {
      make = single;
    } else if (roll <= 70) {
      make = dominoH;
    } else if (roll <= 85) {
      make = dominoV;
    } else {
      make = square2x2;
    }
    final ingredient =
        Ingredient.values[rng.nextInt(Ingredient.values.length)];
    return make(ingredient);
  }

  static TilePiece random(math.Random rng, {bool easy = false}) {
    if (easy) return randomEasy(rng);
    final makers = <TilePiece Function(Ingredient)>[
      single,
      dominoH,
      dominoV,
      lShape,
      square2x2,
    ];
    final ingredient =
        Ingredient.values[rng.nextInt(Ingredient.values.length)];
    return makers[rng.nextInt(makers.length)](ingredient);
  }
}
