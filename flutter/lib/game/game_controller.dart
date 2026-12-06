import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import '../models/order.dart';
import '../models/piece.dart';
import '../models/wallet.dart';
import 'board.dart';

/// Owns one session: board + tray + order + wallet + stall level.
///
/// Performance: the controller is the *only* thing the Flutter
/// HUD listens to, via a single [ValueNotifier]. The Flame game
/// loop never calls setState — it reads this controller and draws
/// on canvas. HUD rebuilds happen only when score/coins/order
/// actually change (a few times per placement, not 60x/second).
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
  static const hintCost = 20;

  final math.Random _rng;
  final Board board = Board();
  final Wallet wallet = Wallet();

  List<TilePiece> tray = [];
  late CustomerOrder order;
  int score = 0;
  int totalEarned = 0;
  int ordersServed = 0;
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
    wallet.coins = 0;
    wallet.ingredients.clear();
    score = 0;
    totalEarned = 0;
    ordersServed = 0;
    isGameOver = false;
    lastEvent = null;
    order = CustomerOrder.random(_rng, tier: 1);
    _refillTray();
    notifyListeners();
  }

  void _refillTray() {
    tray = List.generate(3, (_) => TilePiece.random(_rng));
  }

  /// Try to place tray piece [trayIndex] at board cell [origin].
  /// Returns false if it does not fit (piece snaps back).
  bool tryPlace(int trayIndex, math.Point<int> origin) {
    if (isGameOver || trayIndex >= tray.length) return false;
    final piece = tray[trayIndex];
    final result = board.placePiece(piece, origin);
    if (result == null) return false;

    final orderCells = order.addProgress(result.clearedIngredients);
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
      lastEvent =
          'Order complete! ${order.customerName} +${order.rewardCoins} coins';
      final tier = (ordersServed ~/ 3 + 1).clamp(1, 4);
      order = CustomerOrder.random(_rng, tier: tier);
    }

    tray.removeAt(trayIndex);
    if (tray.isEmpty) _refillTray();
    if (!board.anyPieceFits(tray)) isGameOver = true;
    notifyListeners();
    return true;
  }

  /// Hint (20 coins): removes one random piece from the tray and
  /// replaces it — a cheap way out of a bad tray. No-op if broke.
  bool useHint() {
    if (!wallet.spendCoins(hintCost) || tray.isEmpty) return false;
    tray[0] = TilePiece.random(_rng);
    lastEvent = 'Hint: new piece (—$hintCost coins)';
    notifyListeners();
    return true;
  }
}
