import 'dart:math' as math;
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../game/chai_game.dart';
import '../game/game_controller.dart';
import '../models/piece.dart';
import '../utils/responsive.dart';
import 'home_screen.dart';
import 'tutorial_screen.dart';

/// The play screen: HUD (Flutter, const where possible) on top,
/// Flame [GameWidget] for the board in the middle, tray at the
/// bottom. The HUD rebuilds only when [GameController] notifies
/// (score / coins / order change) — never per frame.
///
/// Dropping a tray piece: the board is a [DragTarget]. The drop
/// point (global) is converted to a board cell with the board's
/// [GlobalKey] RenderBox, then [GameController.tryPlace] decides.
/// An invalid drop returns false and the piece snaps back.
class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.controller, this.daily = false});

  final GameController controller;
  final bool daily;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final ChaiGame _game;
  final _boardKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _game = ChaiGame(widget.controller);
  }

  void _onDrop(int trayIndex, Offset globalPosition, double boardSize) {
    final box =
        _boardKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    final local = box.globalToLocal(globalPosition);
    final cell = boardSize / 8;
    final x = (local.dx / cell).floor();
    final y = (local.dy / cell).floor();
    if (x < 0 || x >= 8 || y < 0 || y >= 8) return;
    widget.controller.tryPlace(trayIndex, math.Point(x, y));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2B1A12),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          widget.daily ? 'Daily Puzzle' : widget.controller.stallName,
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline, color: Colors.white),
            tooltip: 'How to play',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => TutorialScreen(
                  controller: widget.controller,
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'New game',
            onPressed: () => widget.controller.newGame(),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final boardSize = Responsive.boardSize(constraints);
            return Column(
              children: [
                _Hud(controller: widget.controller),
                const SizedBox(height: 8),
                _CoachHint(controller: widget.controller),
                _TutorialCard(controller: widget.controller),
                const SizedBox(height: 8),
                DragTarget<int>(
                  onAcceptWithDetails: (details) => _onDrop(
                    details.data,
                    details.offset,
                    boardSize,
                  ),
                  builder: (context, _, __) => SizedBox(
                    key: _boardKey,
                    width: boardSize,
                    height: boardSize,
                    child: RepaintBoundary(
                      child: GameWidget(game: _game),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _Tray(
                  controller: widget.controller,
                  boardSize: boardSize,
                ),
                const SizedBox(height: 8),
                _BottomBar(controller: widget.controller),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Hud extends StatelessWidget {
  const _Hud({required this.controller});
  final GameController controller;

  @override
  Widget build(BuildContext context) {
    // ListenableBuilder on the ChangeNotifier: rebuilds only when
    // the controller notifies, not every Flame frame.
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _Chip(label: '🪙 ${controller.wallet.coins} coins'),
                _Chip(label: '⭐ ${controller.score}'),
                _Chip(label: '📦 ${controller.ordersServed} served'),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '🧑 ${controller.order.describe()}',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: Responsive.bodyText(context),
                ),
              ),
            ),
            if (controller.lastEvent != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  controller.lastEvent!,
                  style: const TextStyle(color: Colors.amber),
                ),
              ),
            if (controller.isGameOver)
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text(
                  'Game over — no piece fits! Tap ⟳ for a new game.',
                  style: TextStyle(color: Colors.redAccent),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label, style: const TextStyle(color: Colors.white)),
      );
}

class _Tray extends StatelessWidget {
  const _Tray({required this.controller, required this.boardSize});

  final GameController controller;
  final double boardSize;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (var i = 0; i < controller.tray.length; i++)
            _DraggablePiece(
              piece: controller.tray[i],
              index: i,
              boardSize: boardSize,
            ),
        ],
      ),
    );
  }
}

/// One tray piece: drag it onto the board. Minimum touch size
/// is 48px even on a 360px phone (see Responsive.minTouch).
class _DraggablePiece extends StatelessWidget {
  const _DraggablePiece({
    required this.piece,
    required this.index,
    required this.boardSize,
  });

  final TilePiece piece;
  final int index;
  final double boardSize;

  @override
  Widget build(BuildContext context) {
    final cell = boardSize / 8;
    return Draggable<int>(
      data: index,
      feedback: Material(
        color: Colors.transparent,
        child: _PieceView(piece: piece, cell: cell * 0.9),
      ),
      childWhenDragging: Opacity(
        opacity: 0.3,
        child: _PieceView(piece: piece, cell: cell * 0.9),
      ),
      child: SizedBox(
        width: math.max(Responsive.minTouch, cell * piece.width),
        height: math.max(Responsive.minTouch, cell * piece.height),
        child: _PieceView(piece: piece, cell: cell * 0.9),
      ),
    );
  }
}

class _PieceView extends StatelessWidget {
  const _PieceView({required this.piece, required this.cell});
  final TilePiece piece;
  final double cell;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: cell * piece.width,
      height: cell * piece.height,
      child: Stack(
        children: [
          for (final off in piece.shape)
            Positioned(
              left: off.x * cell,
              top: off.y * cell,
              child: Container(
                width: cell - 2,
                height: cell - 2,
                decoration: BoxDecoration(
                  color: piece.ingredient.color,
                  borderRadius: BorderRadius.circular(6),
                ),
                alignment: Alignment.center,
                child: Text(piece.ingredient.glyph,
                    style: TextStyle(fontSize: cell * 0.45)),
              ),
            ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.controller});
  final GameController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          ElevatedButton(
            onPressed: () {
              if (!controller.useHint()) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text(
                          'Need 20 coins for a hint — your first one was free!')),
                );
              }
            },
            child: Text(controller.hintLabel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const HomeScreen()),
            ),
            child: const Text('🏠 Stall'),
          ),
        ],
      ),
    );
  }
}

/// One-line coach hint for the first few moves. Empty afterwards,
/// so it takes no space once the player has the idea.
class _CoachHint extends StatelessWidget {
  const _CoachHint({required this.controller});
  final GameController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final hint = controller.coachHint;
        if (hint.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            hint,
            style: const TextStyle(color: Colors.amber, fontSize: 14),
            textAlign: TextAlign.center,
          ),
        );
      },
    );
  }
}

/// The in-game tutorial card: one step at a time, icon + title +
/// one short sentence, with Next and Skip. It listens to both
/// the controller and the tutorial state, so it moves when the
/// player actually does the step — not on a timer.
class _TutorialCard extends StatelessWidget {
  const _TutorialCard({required this.controller});
  final GameController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([controller, controller.tutorial]),
      builder: (context, _) {
        final tutorial = controller.tutorial;
        if (!tutorial.active || tutorial.isFinished) {
          return const SizedBox.shrink();
        }
        final step = tutorial.currentStep;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFF8F00),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${step.icon}  ${step.title}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  step.body,
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => controller.skipTutorial(),
                      child: const Text(
                        'Skip',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () => tutorial.nextStep(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF2B1A12),
                      ),
                      child: const Text('Got it →'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
