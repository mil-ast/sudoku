import 'difficulty.dart';
import 'engine.dart';

class CellState {
  CellState({required this.value, required this.given});

  int value;
  bool given;
  bool hinted = false;
  final Set<int> notes = <int>{};
}

class GameSession {
  GameSession({
    required this.difficulty,
    required List<int> puzzle,
    required List<int> solution,
  }) : puzzle = List<int>.from(puzzle),
       solution = List<int>.from(solution),
       cells = [
         for (var i = 0; i < cellCount; i++)
           CellState(value: puzzle[i], given: puzzle[i] != 0),
       ] {
    if (this.puzzle.length != cellCount || this.solution.length != cellCount) {
      throw ArgumentError('Sudoku boards must contain 81 cells');
    }
    selected = _firstEditable();
  }

  final Difficulty difficulty;
  final List<int> puzzle;
  final List<int> solution;
  final List<CellState> cells;
  final List<_Move> _history = [];

  int? selected;
  bool notesMode = false;
  int mistakes = 0;
  int hintsUsed = 0;
  bool won = false;

  bool get canUndo => _history.isNotEmpty;

  bool get canHint {
    if (won) return false;
    for (var i = 0; i < cells.length; i++) {
      if (!cells[i].given && cells[i].value != solution[i]) return true;
    }
    return false;
  }

  void select(int index) {
    if (index < 0 || index >= cellCount) return;
    selected = index;
  }

  void moveSelection(int dRow, int dCol) {
    if (selected == null) {
      selected = 0;
      return;
    }
    final row = (rowOf(selected!) + dRow).clamp(0, gridSize - 1);
    final col = (colOf(selected!) + dCol).clamp(0, gridSize - 1);
    selected = row * gridSize + col;
  }

  void toggleNotes() {
    notesMode = !notesMode;
  }

  int placedCount(int digit) {
    var count = 0;
    for (final cell in cells) {
      if (cell.value == digit) count++;
    }
    return count;
  }

  int remaining(int digit) {
    final left = 9 - placedCount(digit);
    return left < 0 ? 0 : left;
  }

  bool conflictAt(int index) {
    final value = cells[index].value;
    if (value == 0) return false;
    for (final peer in peersOf(index)) {
      if (cells[peer].value == value) return true;
    }
    return false;
  }

  bool get isSolved {
    for (final cell in cells) {
      if (cell.value == 0) return false;
    }
    for (var i = 0; i < cellCount; i++) {
      if (conflictAt(i)) return false;
    }
    return true;
  }

  /// Returns true when this input finishes the puzzle.
  bool enterDigit(int digit) {
    if (digit < 1 || digit > 9 || won || selected == null) return false;
    final index = selected!;
    final cell = cells[index];
    if (cell.given) return false;

    if (notesMode) {
      if (cell.value != 0) return false;
      final before = _CellSnapshot.capture(index, cell);
      if (cell.notes.contains(digit)) {
        cell.notes.remove(digit);
      } else {
        cell.notes.add(digit);
      }
      _history.add(_Move([before], mistakes));
      return false;
    }

    if (cell.value == digit) {
      erase();
      return false;
    }

    final mistakesBefore = mistakes;
    final snapshots = <_CellSnapshot>[_CellSnapshot.capture(index, cell)];
    cell.value = digit;
    cell.notes.clear();
    for (final peer in peersOf(index)) {
      final other = cells[peer];
      if (!other.notes.contains(digit)) continue;
      snapshots.add(_CellSnapshot.capture(peer, other));
      other.notes.remove(digit);
    }
    if (conflictAt(index)) mistakes++;
    _history.add(_Move(snapshots, mistakesBefore));
    return _markSolved();
  }

  bool erase() {
    if (won || selected == null) return false;
    final index = selected!;
    final cell = cells[index];
    if (cell.given || (cell.value == 0 && cell.notes.isEmpty)) return false;
    final before = _CellSnapshot.capture(index, cell);
    cell.value = 0;
    cell.notes.clear();
    _history.add(_Move([before], mistakes));
    return false;
  }

  bool undo() {
    if (_history.isEmpty) return false;
    final move = _history.removeLast();
    for (final snapshot in move.cells) {
      snapshot.restore(cells[snapshot.index]);
    }
    mistakes = move.mistakes;
    won = isSolved;
    return true;
  }

  /// Fills one empty or wrong cell with the solution and locks it.
  bool hint() {
    if (won) return false;
    final target = _hintTarget();
    if (target == null) return false;
    final digit = solution[target];
    final cell = cells[target];
    final mistakesBefore = mistakes;
    final snapshots = <_CellSnapshot>[_CellSnapshot.capture(target, cell)];
    cell.value = digit;
    cell.given = true;
    cell.hinted = true;
    cell.notes.clear();
    for (final peer in peersOf(target)) {
      final other = cells[peer];
      if (!other.notes.contains(digit)) continue;
      snapshots.add(_CellSnapshot.capture(peer, other));
      other.notes.remove(digit);
    }
    selected = target;
    hintsUsed++;
    _history.add(_Move(snapshots, mistakesBefore));
    return _markSolved();
  }

  void restart() {
    for (var i = 0; i < cellCount; i++) {
      final cell = cells[i];
      cell.value = puzzle[i];
      cell.given = puzzle[i] != 0;
      cell.hinted = false;
      cell.notes.clear();
    }
    mistakes = 0;
    hintsUsed = 0;
    won = false;
    notesMode = false;
    _history.clear();
    selected = _firstEditable();
  }

  int? _hintTarget() {
    final current = selected;
    if (current != null &&
        !cells[current].given &&
        cells[current].value != solution[current]) {
      return current;
    }
    for (var i = 0; i < cellCount; i++) {
      if (!cells[i].given && cells[i].value != solution[i]) return i;
    }
    return null;
  }

  int? _firstEditable() {
    for (var i = 0; i < cellCount; i++) {
      if (!cells[i].given) return i;
    }
    return null;
  }

  bool _markSolved() {
    if (!isSolved) return false;
    won = true;
    return true;
  }
}

class _Move(final List<_CellSnapshot> cells, final int mistakes);

class _CellSnapshot {
  _CellSnapshot({
    required this.index,
    required this.value,
    required this.given,
    required this.hinted,
    required this.notes,
  });

  factory _CellSnapshot.capture(int index, CellState cell) {
    return _CellSnapshot(
      index: index,
      value: cell.value,
      given: cell.given,
      hinted: cell.hinted,
      notes: Set<int>.of(cell.notes),
    );
  }

  final int index;
  final int value;
  final bool given;
  final bool hinted;
  final Set<int> notes;

  void restore(CellState cell) {
    cell.value = value;
    cell.given = given;
    cell.hinted = hinted;
    cell.notes
      ..clear()
      ..addAll(notes);
  }
}
