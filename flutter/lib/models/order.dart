import 'dart:math' as math;
import 'ingredient.dart';

/// One customer order: "I need N cells of this ingredient."
/// Port of `scripts/order.gd`. Cleared cells feed the order;
/// an order is the differentiator vs a plain block puzzle.
class CustomerOrder {
  CustomerOrder({
    required this.customerName,
    required this.ingredient,
    required this.needed,
    required this.rewardCoins,
    required this.rewardIngredient,
  });

  static const customers = [
    'Ravi',
    'Meera',
    'Arjun',
    'Priya',
    'Kiran',
    'Anaya',
    'Vikram',
    'Lakshmi',
  ];

  final String customerName;
  final Ingredient ingredient;
  final int needed;
  final int rewardCoins;
  final Ingredient rewardIngredient;
  int progress = 0;

  bool get isComplete => progress >= needed;

  /// Feeds cleared ingredients in; returns how many counted.
  int addProgress(List<Ingredient> cleared) {
    var counted = 0;
    for (final id in cleared) {
      if (id == ingredient && progress < needed) {
        progress++;
        counted++;
      }
    }
    return counted;
  }

  String describe() =>
      '$customerName wants $needed x ${ingredient.label} ($progress/$needed)';

  /// Tier from `data/orders.json`: early tiers need 3–5 cells of
  /// one ingredient; later tiers need more.
  static CustomerOrder random(math.Random rng, {int tier = 1}) {
    // Easy start (docs/TUTORIAL.md): tier 1 = first orders,
    // 1-2 cells, 75 coins — served in the first minute.
    final (min, max) = switch (tier) {
      1 => (1, 2),
      2 => (3, 4),
      3 => (5, 7),
      _ => (6, 10),
    };
    final ingredient =
        Ingredient.values[rng.nextInt(Ingredient.values.length)];
    final rewardIngredient =
        Ingredient.values[rng.nextInt(Ingredient.values.length)];
    final rewardCoins = switch (tier) {
      1 => 75,
      2 => 75,
      3 => 120,
      _ => 180,
    };
    return CustomerOrder(
      customerName: customers[rng.nextInt(customers.length)],
      ingredient: ingredient,
      needed: min + rng.nextInt(max - min + 1),
      rewardCoins: rewardCoins,
      rewardIngredient: rewardIngredient,
    );
  }
}
