import 'package:flutter/material.dart';

/// Ingredients — same list and order as the Godot project
/// (`scripts/tile_piece.gd`: INGREDIENTS) and `data/recipes.json`.
/// A piece is always one ingredient (v1 scope lock).
enum Ingredient {
  masala,
  ginger,
  milk,
  kulhad,
  elaichi;

  String get label => switch (this) {
        Ingredient.masala => 'Masala',
        Ingredient.ginger => 'Ginger',
        Ingredient.milk => 'Milk',
        Ingredient.kulhad => 'Kulhad',
        Ingredient.elaichi => 'Elaichi',
      };

  /// Short glyph used on tiles (no asset needed, keeps the APK small).
  String get glyph => switch (this) {
        Ingredient.masala => '🌶',
        Ingredient.ginger => '🫚',
        Ingredient.milk => '🥛',
        Ingredient.kulhad => '🍵',
        Ingredient.elaichi => '🌿',
      };

  Color get color => switch (this) {
        Ingredient.masala => const Color(0xFFD84315),
        Ingredient.ginger => const Color(0xFFF9A825),
        Ingredient.milk => const Color(0xFFFAFAFA),
        Ingredient.kulhad => const Color(0xFF8D6E63),
        Ingredient.elaichi => const Color(0xFF43A047),
      };
}
