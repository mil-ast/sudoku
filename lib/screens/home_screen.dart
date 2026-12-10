import 'package:flutter/material.dart';

import '../game/difficulty.dart';
import 'about_screen.dart';
import 'game_screen.dart';

class const HomeScreen({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                    children: [
                      Text(
                        'СУДОКУ',
                        style: Theme.of(context).textTheme.headlineLarge
                            ?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: 6,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'У каждой партии одно решение. Выберите, насколько пустым будет поле.',
                        style: Theme.of(context).textTheme.bodyLarge
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 28),
                      for (final difficulty in Difficulty.values) ...[
                        _DifficultyCard(
                          difficulty: difficulty,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    GameScreen(difficulty: difficulty),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 24, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      key: const ValueKey('about'),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const AboutScreen(),
                          ),
                        );
                      },
                      child: const Text('Об игре'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class const _DifficultyCard({
  required final Difficulty difficulty,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = _accent(difficulty);
    return Material(
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        key: ValueKey('difficulty-${difficulty.name}'),
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(_icon(difficulty), color: accent),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      difficulty.title,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      difficulty.blurb,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

Color _accent(Difficulty difficulty) => switch (difficulty) {
  Difficulty.easy => const Color(0xFF1F8A70),
  Difficulty.medium => const Color(0xFF2F6FED),
  Difficulty.hard => const Color(0xFFE07A3D),
  Difficulty.expert => const Color(0xFF7A4DD6),
};

IconData _icon(Difficulty difficulty) => switch (difficulty) {
  Difficulty.easy => Icons.spa_outlined,
  Difficulty.medium => Icons.waves,
  Difficulty.hard => Icons.local_fire_department_outlined,
  Difficulty.expert => Icons.diamond_outlined,
};
