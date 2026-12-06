import 'ingredient.dart';

/// Coins + ingredients. Port of `scripts/economy.gd`.
/// No ads, no IAP, no save in v1 — pure economy. Monetisation
/// is added only after the retention gate passes (D1 >= 30%).
class Wallet {
  Wallet() {
    for (final i in Ingredient.values) {
      ingredients[i] = 0;
    }
  }

  static const coinsPerClearedCell = 15;
  static const coinsPerOrderCell = 40;
  static const hintCost = 20;
  static const startingCoins = 20;

  int coins = startingCoins;
  final Map<Ingredient, int> ingredients = {};

  void addCoins(int amount) {
    coins = (coins + amount).clamp(0, 1 << 30);
  }

  bool spendCoins(int amount) {
    if (amount < 0 || coins < amount) return false;
    coins -= amount;
    return true;
  }

  void addIngredient(Ingredient name, int amount) {
    ingredients[name] = ((ingredients[name] ?? 0) + amount).clamp(0, 1 << 30);
  }

  int ingredientCount(Ingredient name) => ingredients[name] ?? 0;

  /// Order cells pay more — the order is the goal, clearing is
  /// the means.
  int coinsForPlacement(int clearedCells, int orderCells) =>
      clearedCells * coinsPerClearedCell + orderCells * coinsPerOrderCell;
}
