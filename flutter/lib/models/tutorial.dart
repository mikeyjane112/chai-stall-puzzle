import 'package:flutter/foundation.dart';

/// Step-by-step first-time tutorial — 4 short steps, plain words.
///
/// Mirrors Godot `scripts/tutorial.gd` exactly: same steps, same
/// words, same advance rules. Keep the two in sync — see
/// `docs/TUTORIAL.md` at the project root.
///
/// Each step names the part of the screen it points at
/// ("tray" / "board" / "order" / "coins"), one icon and one
/// short sentence. No jargon. The UI highlights that target
/// and shows an arrow; the player can always Skip.
/// Steps advance on real play, not on a timer:
///   step 0 -> first piece placed
///   step 1 -> first row/column cleared
///   step 2 -> first order progress (an order cell cleared)
///   step 3 -> first order completed (or Next is tapped)
/// Replay any time from the home screen "How to play" button.
class TutorialStep {
  const TutorialStep({
    required this.icon,
    required this.target,
    required this.title,
    required this.body,
  });

  final String icon;
  final String target;
  final String title;
  final String body;
}

const tutorialSteps = [
  TutorialStep(
    icon: '👆',
    target: 'tray',
    title: 'Drag a piece',
    body: 'Drag a tile from the bottom onto the board. It only sticks if it fits.',
  ),
  TutorialStep(
    icon: '🧩',
    target: 'board',
    title: 'Fill a row to clear it',
    body: 'Fill a whole row or column — it clears and you earn coins.',
  ),
  TutorialStep(
    icon: '🧑',
    target: 'order',
    title: 'Serve the customer',
    body: 'Clear the ingredient your customer wants. That fills their order.',
  ),
  TutorialStep(
    icon: '🪙',
    target: 'coins',
    title: 'Earn coins, upgrade your stall',
    body: 'Coins upgrade your stall. Stuck? Your first Hint is free — tap 💡.',
  ),
];

class TutorialState extends ChangeNotifier {
  TutorialState();

  int stepIndex = 0;
  bool active = true;
  bool seen = false;

  TutorialStep get currentStep =>
      tutorialSteps[stepIndex.clamp(0, tutorialSteps.length - 1)];

  bool get isFinished => !active || stepIndex >= tutorialSteps.length;

  void nextStep() {
    stepIndex++;
    if (stepIndex >= tutorialSteps.length) {
      active = false;
      seen = true;
    }
    notifyListeners();
  }

  void skip() {
    active = false;
    seen = true;
    notifyListeners();
  }

  void restart() {
    stepIndex = 0;
    active = true;
    notifyListeners();
  }

  /// Advance from a real game event. Returns true if it moved.
  bool onPlaced() {
    if (active && stepIndex == 0) {
      nextStep();
      return true;
    }
    return false;
  }

  bool onCleared() {
    if (active && stepIndex == 1) {
      nextStep();
      return true;
    }
    return false;
  }

  bool onOrderProgress() {
    if (active && stepIndex == 2) {
      nextStep();
      return true;
    }
    return false;
  }

  bool onOrderComplete() {
    if (active && stepIndex == 3) {
      nextStep();
      return true;
    }
    return false;
  }
}
