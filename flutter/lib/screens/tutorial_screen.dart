import 'package:flutter/material.dart';
import '../game/game_controller.dart';
import '../models/tutorial.dart';
import 'game_screen.dart';

/// "How to play" — replays the 4-step tutorial any time.
///
/// Same 4 steps, same words as the in-game tutorial
/// (`lib/models/tutorial.dart`, Godot `scripts/tutorial.gd`,
/// `docs/TUTORIAL.md`). Simple language, no jargon, one icon +
/// one short sentence per step. From the home screen it starts
/// a new game; from inside a game it restarts the tutorial
/// on that game and goes back to it.
class TutorialScreen extends StatelessWidget {
  const TutorialScreen({super.key, this.controller});

  /// If set, "Start playing" restarts the tutorial on this
  /// game and pops back to it. If null, it starts a new game.
  final GameController? controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2B1A12),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'How to play',
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'It takes 30 seconds to learn. 🍵',
                style: TextStyle(color: Colors.white70, fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              for (var i = 0; i < tutorialSteps.length; i++)
                _StepCard(step: tutorialSteps[i], number: i + 1),
              const Spacer(),
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    final c = controller;
                    if (c != null) {
                      c.replayTutorial();
                      Navigator.of(context).pop();
                    } else {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (_) =>
                              GameScreen(controller: GameController()),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF8F00),
                    foregroundColor: Colors.white,
                    textStyle: const TextStyle(fontSize: 18),
                  ),
                  child: const Text('▶  Start playing'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({required this.step, required this.number});
  final TutorialStep step;
  final int number;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(step.icon, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$number. ${step.title}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  step.body,
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
