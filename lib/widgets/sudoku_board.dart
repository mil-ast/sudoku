import 'package:flutter/material.dart';

import '../game/engine.dart';
import '../game/session.dart';
import '../theme/app_theme.dart';

class SudokuBoard extends StatelessWidget {
  const SudokuBoard({
    super.key,
    required this.cells,
    required this.selected,
    required this.onSelect,
    this.obscured = false,
  });

  final List<CellState> cells;
  final int? selected;
  final ValueChanged<int> onSelect;
  final bool obscured;

  @override
  Widget build(BuildContext context) {
    final palette = BoardPalette.of(context);
    final selectedValue = selected == null ? 0 : cells[selected!].value;

    return Container(
      decoration: BoxDecoration(
        color: palette.cell,
        border: Border.all(color: palette.thick, width: 2),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cellSize = constraints.maxWidth / gridSize;
          return Stack(
            children: [
              Column(
                children: [
                  for (var row = 0; row < gridSize; row++)
                    Expanded(
                      child: Row(
                        children: [
                          for (var col = 0; col < gridSize; col++)
                            Expanded(
                              child: _CellView(
                                index: row * gridSize + col,
                                cell: cells[row * gridSize + col],
                                cellSize: cellSize,
                                palette: palette,
                                selected: selected == row * gridSize + col,
                                sameValue:
                                    selectedValue != 0 &&
                                    cells[row * gridSize + col].value ==
                                        selectedValue,
                                peer:
                                    selected != null &&
                                    _isPeer(selected!, row * gridSize + col),
                                conflict: _conflicts(
                                  cells,
                                  row * gridSize + col,
                                ),
                                obscured: obscured,
                                onSelect: onSelect,
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: _GridPainter(palette)),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

bool _isPeer(int a, int b) {
  if (a == b) return false;
  if (rowOf(a) == rowOf(b) || colOf(a) == colOf(b)) return true;
  return boxOf(a) == boxOf(b);
}

bool _conflicts(List<CellState> cells, int index) {
  final value = cells[index].value;
  if (value == 0) return false;
  for (final peer in peersOf(index)) {
    if (cells[peer].value == value) return true;
  }
  return false;
}

class _CellView extends StatelessWidget {
  const _CellView({
    required this.index,
    required this.cell,
    required this.cellSize,
    required this.palette,
    required this.selected,
    required this.sameValue,
    required this.peer,
    required this.conflict,
    required this.obscured,
    required this.onSelect,
  });

  final int index;
  final CellState cell;
  final double cellSize;
  final BoardPalette palette;
  final bool selected;
  final bool sameValue;
  final bool peer;
  final bool conflict;
  final bool obscured;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final row = rowOf(index) + 1;
    final col = colOf(index) + 1;
    final valueLabel = cell.value == 0
        ? 'пусто'
        : cell.given
        ? '${cell.value}, задано'
        : '${cell.value}';
    return Semantics(
      label: obscured
          ? 'Клетка скрыта'
          : 'Строка $row, столбец $col, $valueLabel',
      button: true,
      selected: selected,
      child: GestureDetector(
        key: ValueKey('cell-$index'),
        behavior: HitTestBehavior.opaque,
        onTap: () => onSelect(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          color: _background,
          alignment: Alignment.center,
          child: obscured ? const SizedBox.expand() : _content,
        ),
      ),
    );
  }

  Color get _background {
    if (obscured) return palette.cell;
    if (conflict) return palette.errorBg;
    if (selected) return palette.selected;
    if (sameValue) return palette.same;
    if (peer) return palette.peer;
    return palette.cell;
  }

  Widget get _content {
    if (cell.value != 0) {
      final color = conflict
          ? palette.error
          : cell.hinted
          ? palette.hint
          : cell.given
          ? palette.ink
          : palette.entry;
      return Text(
        '${cell.value}',
        style: TextStyle(
          color: color,
          fontSize: cellSize * 0.5,
          fontWeight: cell.given || cell.hinted
              ? FontWeight.w700
              : FontWeight.w600,
          height: 1,
        ),
      );
    }
    if (cell.notes.isEmpty) return const SizedBox.expand();
    final noteSize = cellSize * 0.2;
    return Column(
      children: [
        for (var row = 0; row < 3; row++)
          Expanded(
            child: Row(
              children: [
                for (var col = 0; col < 3; col++)
                  Expanded(
                    child: Center(
                      child: Text(
                        cell.notes.contains(row * 3 + col + 1)
                            ? '${row * 3 + col + 1}'
                            : '',
                        style: TextStyle(
                          color: palette.note,
                          fontSize: noteSize,
                          fontWeight: FontWeight.w600,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class const _GridPainter(final BoardPalette palette) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final thin = Paint()
      ..color = palette.line
      ..strokeWidth = 1;
    final thick = Paint()
      ..color = palette.thick
      ..strokeWidth = 2.2;
    final step = size.width / gridSize;
    for (var i = 1; i < gridSize; i++) {
      final paint = i % 3 == 0 ? thick : thin;
      final offset = step * i;
      canvas.drawLine(Offset(offset, 0), Offset(offset, size.height), paint);
      canvas.drawLine(Offset(0, offset), Offset(size.width, offset), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) {
    return oldDelegate.palette != palette;
  }
}
