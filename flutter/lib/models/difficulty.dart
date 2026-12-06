/// Easy-start difficulty curve — the fix for "too difficult".
///
/// Mirrors Godot `scripts/difficulty.gd` exactly: same numbers,
/// same window, same ramp. Keep the two in sync — see
/// `docs/TUTORIAL.md` at the project root.
///
/// The first minutes must feel winnable. Difficulty rises only
/// after the player has proved the basics, by orders served +
/// pieces placed — never by filling the board faster.
class GameDifficulty {
  /// Easy window: the first [easyPlacements] placements.
  /// Pieces: only 1x1 / domino / 2x2, no L-shapes (50% singles).
  /// Orders: tier 1, 1-2 cells, 75 coins.
  static const easyPlacements = 8;

  /// Tier 1 for the first 2 orders.
  static const easyOrders = 2;

  static bool isEasyStart(int placements) =>
      placements < easyPlacements;

  /// Order tier from orders served: 1 for the first 2 orders,
  /// then +1 tier every 3 orders, capped at 4.
  static int tierForOrdersServed(int ordersServed) {
    if (ordersServed < easyOrders) return 1;
    return (ordersServed ~/ 3 + 1).clamp(1, 4);
  }

  /// Friendly coach hint for the first few moves. Empty string
  /// means "no coaching needed any more".
  static String coachHint(int placements, int hintsUsed) {
    if (placements == 0) {
      return 'Try the single tile first — it fits anywhere. 👆';
    }
    if (placements == 1) {
      return 'Fill a whole row or column to clear it. 🧩';
    }
    if (placements == 2) {
      return 'Clear the ingredient your customer wants. 🧑';
    }
    if (hintsUsed == 0) {
      return "Stuck? Your first Hint is free — tap 💡.";
    }
    return '';
  }
}
