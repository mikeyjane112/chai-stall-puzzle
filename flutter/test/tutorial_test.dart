import 'dart:math' as math;
import 'package:chai_stall_puzzle/game/game_controller.dart';
import 'package:chai_stall_puzzle/models/difficulty.dart';
import 'package:chai_stall_puzzle/models/order.dart';
import 'package:chai_stall_puzzle/models/piece.dart';
import 'package:chai_stall_puzzle/models/tutorial.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('easy pieces never include L-shapes', () {
    final rng = math.Random(42);
    for (var i = 0; i < 200; i++) {
      final piece = TilePiece.randomEasy(rng);
      // L-shape is the only 3-cell piece; easy pieces are 1, 2 or 4 cells.
      expect(piece.cellCount, isNot(3));
    }
  });

  test('easy tray is mostly singles', () {
    final rng = math.Random(7);
    var singles = 0;
    for (var i = 0; i < 200; i++) {
      if (TilePiece.randomEasy(rng).cellCount == 1) singles++;
    }
    // Singles are 50% by design — allow sampling noise, expect 35-65%.
    expect(singles, greaterThan(70));
    expect(singles, lessThan(130));
  });

  test('first orders need only 1-2 cells and pay 75', () {
    final rng = math.Random(3);
    for (var i = 0; i < 50; i++) {
      final order = CustomerOrder.random(rng, tier: 1);
      expect(order.needed, inInclusiveRange(1, 2));
      expect(order.rewardCoins, 75);
    }
  });

  test('difficulty ramp: tier 1 for first 2 orders, then rises', () {
    expect(GameDifficulty.tierForOrdersServed(0), 1);
    expect(GameDifficulty.tierForOrdersServed(1), 1);
    expect(GameDifficulty.tierForOrdersServed(2), 1);
    expect(GameDifficulty.tierForOrdersServed(5), 2);
    expect(GameDifficulty.tierForOrdersServed(30), 4);
    expect(GameDifficulty.isEasyStart(0), isTrue);
    expect(GameDifficulty.isEasyStart(7), isTrue);
    expect(GameDifficulty.isEasyStart(8), isFalse);
  });

  test('first hint is free, second costs 20 coins', () {
    final c = GameController(rng: math.Random(1));
    expect(c.wallet.coins, 20); // generous start
    expect(c.useHint(), isTrue); // free
    expect(c.wallet.coins, 20); // nothing spent
    expect(c.useHint(), isTrue); // 20 coins, exactly affordable
    expect(c.wallet.coins, 0);
    expect(c.useHint(), isFalse); // broke now
  });

  test('tutorial advances on real play and can be skipped', () {
    final t = TutorialState();
    expect(t.currentStep.title, 'Drag a piece');
    expect(t.onPlaced(), isTrue);
    expect(t.currentStep.title, 'Fill a row to clear it');
    t.skip();
    expect(t.isFinished, isTrue);
    t.restart();
    expect(t.active, isTrue);
    expect(t.currentStep.title, 'Drag a piece');
  });

  test('new game starts easy: easy tray + 1-2 cell order', () {
    final c = GameController(rng: math.Random(9));
    expect(c.placements, 0);
    expect(c.order.needed, inInclusiveRange(1, 2));
    for (final piece in c.tray) {
      expect(piece.cellCount, isNot(3)); // no L-shapes in easy tray
    }
    expect(c.tutorial.active, isTrue);
  });
}
