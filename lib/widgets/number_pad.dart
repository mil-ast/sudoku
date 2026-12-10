import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class NumberPad extends StatelessWidget {
  const NumberPad({
    super.key,
    required this.remaining,
    required this.selectedDigit,
    required this.onDigit,
    required this.notesMode,
    required this.canUndo,
    required this.canHint,
    required this.onToggleNotes,
    required this.onUndo,
    required this.onErase,
    required this.onHint,
  });

  final int Function(int digit) remaining;
  final int selectedDigit;
  final ValueChanged<int> onDigit;
  final bool notesMode;
  final bool canUndo;
  final bool canHint;
  final VoidCallback onToggleNotes;
  final VoidCallback onUndo;
  final VoidCallback onErase;
  final VoidCallback onHint;

  @override
  Widget build(BuildContext context) {
    final palette = BoardPalette.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 62,
          child: Row(
            children: [
              for (var digit = 1; digit <= 9; digit++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: _DigitKey(
                      digit: digit,
                      left: remaining(digit),
                      highlighted: selectedDigit == digit,
                      palette: palette,
                      onTap: () => onDigit(digit),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            _ActionButton(
              icon: notesMode ? Icons.edit : Icons.edit_outlined,
              label: 'Заметки',
              active: notesMode,
              onPressed: onToggleNotes,
              scheme: scheme,
            ),
            _ActionButton(
              icon: Icons.undo,
              label: 'Отмена',
              onPressed: canUndo ? onUndo : null,
              scheme: scheme,
            ),
            _ActionButton(
              icon: Icons.backspace_outlined,
              label: 'Стереть',
              onPressed: onErase,
              scheme: scheme,
            ),
            _ActionButton(
              icon: Icons.lightbulb_outline,
              label: 'Подсказка',
              onPressed: canHint ? onHint : null,
              scheme: scheme,
            ),
          ],
        ),
      ],
    );
  }
}

class _DigitKey extends StatelessWidget {
  const _DigitKey({
    required this.digit,
    required this.left,
    required this.highlighted,
    required this.palette,
    required this.onTap,
  });

  final int digit;
  final int left;
  final bool highlighted;
  final BoardPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted = left == 0;
    return Material(
      color: highlighted ? palette.selected : palette.key,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: ValueKey('digit-$digit'),
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$digit',
              style: TextStyle(
                color: muted ? palette.note : palette.keyText,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                height: 1,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '$left',
              style: TextStyle(color: palette.note, fontSize: 10, height: 1),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.scheme,
    required this.onPressed,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final ColorScheme scheme;
  final VoidCallback? onPressed;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final color = !enabled
        ? scheme.outline
        : active
        ? scheme.primary
        : scheme.onSurface;
    return Expanded(
      child: Tooltip(
        message: label,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: color, size: 22),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: TextStyle(fontSize: 11, color: color, height: 1.1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
