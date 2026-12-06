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

  static TilePiece random(math.Random rng) {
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
