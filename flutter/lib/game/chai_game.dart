import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../models/ingredient.dart';
import '../models/piece.dart';
import 'board.dart';
import 'game_controller.dart';

/// Flame game for Chai Stall Puzzle.
///
/// The board is drawn on canvas by [BoardComponent] — 64 small
/// rounded rects + glyphs per frame is cheap on canvas, and it
/// never rebuilds Flutter widgets. The tray is Flutter widgets
/// (drag with a finger), the board is Flame. Dragging a tray
/// piece shows a ghost on the board via [BoardComponent.ghost].
///
/// Particles are capped: at most 24 sparkle dots, each with a
/// fixed lifetime, pooled in a list — no allocation per frame
/// in the hot loop.
class ChaiGame extends FlameGame {
  ChaiGame(this.controller);

  final GameController controller;
  late final BoardComponent boardComponent;

  @override
  Future<void> onLoad() async {
    boardComponent = BoardComponent(controller);
    add(boardComponent);
  }

  /// Called by the Flutter tray when a drag hovers over the board.
  void showGhost(TilePiece piece, math.Point<int>? origin) {
    boardComponent.showGhost(piece, origin);
  }

  void clearGhost() => boardComponent.showGhost(null, null);

  /// Cell (x, y) under a point in game coordinates, or null.
  math.Point<int>? cellAt(Vector2 point) =>
      boardComponent.cellAt(point);
}

class BoardComponent extends PositionComponent {
  BoardComponent(this.controller);

  final GameController controller;
  TilePiece? _ghostPiece;
  math.Point<int>? _ghostOrigin;
  final List<_Spark> _sparks = [];
  int _lastCleared = 0;

  static const _gap = 2.0;

  void showGhost(TilePiece? piece, math.Point<int>? origin) {
    _ghostPiece = piece;
    _ghostOrigin = origin;
  }

  math.Point<int>? cellAt(Vector2 point) {
    final cell = size.x / Board.cols;
    final x = (point.x / cell).floor();
    final y = (point.y / cell).floor();
    if (x < 0 || x >= Board.cols || y < 0 || y >= Board.rows) return null;
    return math.Point(x, y);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    // Square board, centred: Flame sizes the component to the
    // GameWidget box, which the Flutter side sizes responsively.
    final side = math.min(size.x, size.y);
    this.size = Vector2(side, side);
    position = Vector2((size.x - side) / 2, (size.y - side) / 2);
  }

  @override
  void update(double dt) {
    super.update(dt);
    // Spawn a few sparks when a clear just happened (controller
    // score jumped). Capped at 24 live sparks.
    if (controller.score != _lastCleared) {
      _lastCleared = controller.score;
      for (var i = 0; i < 8 && _sparks.length < 24; i++) {
        _sparks.add(_Spark.random(size));
      }
    }
    for (final s in _sparks) {
      s.life -= dt;
    }
    _sparks.removeWhere((s) => s.life <= 0);
  }

  @override
  void render(Canvas canvas) {
    final cell = size.x / Board.cols;
    final paint = Paint();
    // Board cells.
    for (var y = 0; y < Board.rows; y++) {
      for (var x = 0; x < Board.cols; x++) {
        final i = y * Board.cols + x;
        final ing = controller.board.cellIngredient[i];
        final rect = Rect.fromLTWH(
          x * cell + _gap / 2,
          y * cell + _gap / 2,
          cell - _gap,
          cell - _gap,
        );
        paint.color = ing == null
            ? const Color(0x33FFF3E0)
            : ing.color.withOpacity(0.9);
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(6)),
          paint,
        );
        if (ing != null) {
          _drawGlyph(canvas, ing.glyph, rect.center, cell * 0.42);
        }
      }
    }
    // Ghost preview for the dragged piece.
    final ghost = _ghostPiece;
    final origin = _ghostOrigin;
    if (ghost != null && origin != null) {
      final ok = controller.board.canPlace(ghost, origin);
      paint.color = (ok ? Colors.green : Colors.red).withOpacity(0.45);
      for (final off in ghost.shape) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              (origin.x + off.x) * cell + _gap / 2,
              (origin.y + off.y) * cell + _gap / 2,
              cell - _gap,
              cell - _gap,
            ),
            const Radius.circular(6),
          ),
          paint,
        );
      }
    }
    // Sparks (capped, cheap circles).
    paint.color = Colors.amber;
    for (final s in _sparks) {
      paint.color = Colors.amber.withOpacity((s.life / 0.6).clamp(0, 1));
      canvas.drawCircle(s.pos, 3, paint);
    }
  }

  void _drawGlyph(Canvas canvas, String glyph, Offset center, double size) {
    final builder = ParagraphBuilder(ParagraphStyle(
      fontSize: size,
      textAlign: TextAlign.center,
    ))
      ..addText(glyph);
    final paragraph = builder.build()
      ..layout(const ParagraphConstraints(width: 200));
    canvas.drawParagraph(
      paragraph,
      center - Offset(paragraph.width / 2, paragraph.height / 2),
    );
  }
}

class _Spark {
  _Spark(this.pos, this.life);
  final Vector2 pos;
  double life;

  factory _Spark.random(Vector2 bounds) => _Spark(
        Vector2(
          math.Random().nextDouble() * bounds.x,
          math.Random().nextDouble() * bounds.y,
        ),
        0.6,
      );
}
