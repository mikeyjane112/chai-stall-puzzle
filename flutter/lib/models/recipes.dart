import 'ingredient.dart';

/// Recipes — port of `data/recipes.json` (v1 scope lock: 12).
/// A recipe unlocks when the stall upgrades; serving it (own the
/// listed ingredients) pays the coin bonus.
class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.ingredients,
    required this.coinBonus,
  });

  final String id;
  final String name;
  final Map<Ingredient, int> ingredients;
  final int coinBonus;

  bool canServe(WalletCounts counts) => ingredients.entries
      .every((e) => counts(e.key) >= e.value);
}

typedef WalletCounts = int Function(Ingredient);

const recipes = <Recipe>[
  Recipe(id: 'masala_chai', name: 'Masala Chai', coinBonus: 50, ingredients: {
    Ingredient.kulhad: 1,
    Ingredient.masala: 1,
    Ingredient.milk: 1,
  }),
  Recipe(id: 'ginger_chai', name: 'Ginger Chai', coinBonus: 50, ingredients: {
    Ingredient.ginger: 1,
    Ingredient.kulhad: 1,
    Ingredient.milk: 1,
  }),
  Recipe(id: 'elaichi_chai', name: 'Elaichi Chai', coinBonus: 60, ingredients: {
    Ingredient.elaichi: 1,
    Ingredient.kulhad: 1,
    Ingredient.milk: 1,
  }),
  Recipe(id: 'cutting_chai', name: 'Cutting Chai', coinBonus: 30, ingredients: {
    Ingredient.kulhad: 1,
    Ingredient.masala: 1,
  }),
  Recipe(id: 'vada_pav', name: 'Vada Pav', coinBonus: 70, ingredients: {
    Ingredient.masala: 2,
  }),
  Recipe(id: 'samosa', name: 'Samosa', coinBonus: 70, ingredients: {
    Ingredient.ginger: 1,
    Ingredient.masala: 1,
  }),
  Recipe(id: 'jalebi', name: 'Jalebi', coinBonus: 80, ingredients: {
    Ingredient.elaichi: 1,
    Ingredient.milk: 1,
  }),
  Recipe(id: 'bun_maska', name: 'Bun Maska', coinBonus: 40, ingredients: {
    Ingredient.milk: 1,
  }),
  Recipe(id: 'filter_coffee', name: 'Filter Coffee', coinBonus: 60, ingredients: {
    Ingredient.kulhad: 1,
    Ingredient.milk: 2,
  }),
  Recipe(id: 'kadak_chai', name: 'Kadak Chai', coinBonus: 90, ingredients: {
    Ingredient.ginger: 1,
    Ingredient.kulhad: 1,
    Ingredient.masala: 2,
  }),
  Recipe(id: 'adrak_elaichi', name: 'Adrak Elaichi Chai', coinBonus: 100, ingredients: {
    Ingredient.elaichi: 1,
    Ingredient.ginger: 1,
    Ingredient.kulhad: 1,
    Ingredient.milk: 1,
  }),
  Recipe(id: 'festival_thali', name: 'Festival Thali', coinBonus: 150, ingredients: {
    Ingredient.elaichi: 1,
    Ingredient.ginger: 1,
    Ingredient.kulhad: 1,
    Ingredient.masala: 2,
    Ingredient.milk: 1,
  }),
];
