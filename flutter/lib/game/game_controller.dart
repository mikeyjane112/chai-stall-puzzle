import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import '../models/difficulty.dart';
import '../models/ingredient.dart';
import '../models/order.dart';
import '../models/piece.dart';
import '../models/tutorial.dart';
import '../models/wallet.dart';
import 'board.dart';

/// Owns one session: board + tray + order + wallet + stall level
/// + easy-start difficulty + first-time tutorial.
///
/// Performance: the controller is the *only* thing the Flutter
/// HUD listens to, via a single [ValueNotifier]. The Flame game
/// loop never calls setState — it reads this controller and draws
/// on canvas. HUD rebuilds happen only when score/coins/order
/// actually change (a few times per placement, not 60x/second).
///
/// Easy start (docs/TUTORIAL.md): the first 8 placements use
/// only easy pieces (no L-shapes), the first 2 orders need
/// 1-2 cells, coins are generous (15/cleared cell, 40/order
/// cell, start with 20), and the first Hint is free. The
/// tutorial runs over the real game — 4 steps, Skip anytime.
///
/// Stall levels (from the web prototype): Roadside Tapri (0),
/// Busy Tapri (150 coins earned), Popular Stall (400),
/// Famous Chai Adda (900). Upgrading is automatic on earnings.
class GameController extends ChangeNotifier {
  GameController({math.Random? rng, int? dailySeed})
      : _rng = rng ??
            (dailySeed != null ? math.Random(dailySeed) : math.Random()) {
    newGame();
  }

  static const stallLevels = [
    'Roadside Tapri',
    'Busy Tapri',
    'Popular Stall',
    'Famous Chai Adda',
  ];
  static const stallThresholds = [0, 150, 400, 900];

  final math.Random _rng;
  final Board board = Board();
  final Wallet wallet = Wallet();
  final TutorialState tutorial = TutorialState();

  List<TilePiece> tray = [];
  late CustomerOrder order;
  int score = 0;
  int totalEarned = 0;
  int ordersServed = 0;
  int placements = 0;
  int hintsUsed = 0;
  bool isGameOver = false;
  String? lastEvent;

  int get stallLevel {
    var level = 0;
    for (var i = 0; i < stallThresholds.length; i++) {
      if (totalEarned >= stallThresholds[i]) level = i;
    }
    return level;
  }

  String get stallName => stallLevels[stallLevel];

  /// Short coach hint for the first few moves; empty afterwards.
  String get coachHint =>
      GameDifficulty.coachHint(placements, hintsUsed);

  /// Hint button label — FREE until the first Hint is used.
  String get hintLabel =>
      hintsUsed == 0 ? '💡 Hint (FREE)' : '💡 Hint (${Wallet.hintCost})';

  /// Seeded daily puzzle: same seed for everyone on the same day,
  /// so the Daily Puzzle is the same board for all players.
  /// Pass `DateTime.now()` day-of-year as the seed.
  static int dailySeed(DateTime day) {
    // DateTime has no dayOfYear in Dart — compute it from Jan 1.
    final dayOfYear =
        day.difference(DateTime(day.year, 1, 1)).inDays + 1;
    return day.year * 1000 + dayOfYear;
  }

  void newGame() {
    board.reset();
    wallet.coins = Wallet.startingCoins;
    for (final i in Ingredient.values) {
      wallet.ingredients[i] = 0;
    }
    score = 0;
    totalEarned = 0;
    ordersServed = 0;
    placements = 0;
    hintsUsed = 0;
    isGameOver = false;
    lastEvent = null;
    order = CustomerOrder.random(_rng, tier: 1);
    _refillTray();
    notifyListeners();
  }

  void _refillTray() {
    // Easy start: only easy pieces (no L-shapes) for the first
    // GameDifficulty.easyPlacements placements.
    final easy = GameDifficulty.isEasyStart(placements);
    tray = List.generate(3, (_) => TilePiece.random(_rng, easy: easy));
  }

  /// Try to place tray piece [trayIndex] at board cell [origin].
  /// Returns false if it does not fit (piece snaps back).
  bool tryPlace(int trayIndex, math.Point<int> origin) {
    if (isGameOver || trayIndex >= tray.length) return false;
    final piece = tray[trayIndex];
    final result = board.placePiece(piece, origin);
    if (result == null) return false;

    placements++;
    tutorial.onPlaced();
    final orderCells = order.addProgress(result.clearedIngredients);
    if (result.clearedCells > 0) tutorial.onCleared();
    if (orderCells > 0) tutorial.onOrderProgress();
    final earned = wallet.coinsForPlacement(result.clearedCells, orderCells);
    wallet.addCoins(earned);
    totalEarned += earned;
    score += result.clearedCells * 10 + orderCells * 25;
    lastEvent = result.clearedCells > 0
        ? 'Cleared ${result.clearedCells} cells! +$earned coins'
        : 'Placed +$earned coins';

    if (order.isComplete) {
      wallet.addCoins(order.rewardCoins);
      totalEarned += order.rewardCoins;
      wallet.addIngredient(order.rewardIngredient, 1);
      ordersServed++;
      tutorial.onOrderComplete();
      lastEvent =
          'Order complete! ${order.customerName} +${order.rewardCoins} coins';
      final tier = GameDifficulty.tierForOrdersServed(ordersServed);
      order = CustomerOrder.random(_rng, tier: tier);
    }

    tray.removeAt(trayIndex);
    if (tray.isEmpty) _refillTray();
    if (!board.anyPieceFits(tray)) isGameOver = true;
    notifyListeners();
    return true;
  }

  /// Hint: the first one in a game is FREE, then 20 coins.
  /// Replaces one tray piece with a fresh one. No-op if broke
  /// (after the free one) or the tray is empty.
  bool useHint() {
    if (tray.isEmpty) return false;
    if (hintsUsed == 0) {
      hintsUsed++;
      tray[0] = TilePiece.random(
        _rng,
        easy: GameDifficulty.isEasyStart(placements),
      );
      lastEvent = 'Hint: new piece (FREE!)';
      notifyListeners();
      return true;
    }
    if (!wallet.spendCoins(Wallet.hintCost)) return false;
    hintsUsed++;
    tray[0] = TilePiece.random(
      _rng,
      easy: GameDifficulty.isEasyStart(placements),
    );
    lastEvent = 'Hint: new piece (—${Wallet.hintCost} coins)';
    notifyListeners();
    return true;
  }

  void skipTutorial() => tutorial.skip();

  void replayTutorial() => tutorial.restart();
}
