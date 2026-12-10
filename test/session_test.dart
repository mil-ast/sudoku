import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku/game/difficulty.dart';
import 'package:sudoku/game/engine.dart';
import 'package:sudoku/game/session.dart';

void main() {
  late List<int> puzzle;
  late List<int> solution;

  setUp(() {
    puzzle = _digits('''
530070000
600195000
098000060
800060003
400803001
700020006
060000280
000419005
000080079
''');
    solution = _digits('''
534678912
672195348
198342567
859761423
426853791
713924856
961537284
287419635
345286179
''');
  });

  test('places a fitting digit and undoes it', () {
    final session = _session(puzzle, solution);
    expect(session.selected, 2);
    expect(session.enterDigit(4), isFalse);
    expect(session.cells[2].value, 4);
    expect(session.mistakes, 0);
    expect(session.conflictAt(2), isFalse);

    session.undo();
    expect(session.cells[2].value, 0);
    expect(session.canUndo, isFalse);
  });

  test('counts a digit that repeats in the row', () {
    final session = _session(puzzle, solution);
    session.enterDigit(5);
    expect(session.cells[2].value, 5);
    expect(session.conflictAt(2), isTrue);
    expect(session.conflictAt(0), isTrue);
    expect(session.mistakes, 1);
  });

  test('notes toggle, then a placed digit clears them from peers', () {
    final session = _session(puzzle, solution);
    session.toggleNotes();
    session.select(3);
    session.enterDigit(4);
    expect(session.cells[3].notes, {4});

    session.toggleNotes();
    session.select(2);
    session.enterDigit(4);
    expect(session.cells[2].value, 4);
    expect(session.cells[3].notes, isEmpty);

    session.undo();
    expect(session.cells[2].value, 0);
    expect(session.cells[3].notes, {4});
  });

  test('hint locks the solution digit', () {
    final session = _session(puzzle, solution);
    expect(session.hint(), isFalse);
    expect(session.cells[2].value, solution[2]);
    expect(session.cells[2].given, isTrue);
    expect(session.cells[2].hinted, isTrue);
    expect(session.hintsUsed, 1);
    session.enterDigit(9);
    expect(session.cells[2].value, solution[2]);
  });

  test('filling every empty cell wins without mistakes', () {
    final session = _session(puzzle, solution);
    var won = false;
    for (var i = 0; i < cellCount; i++) {
      if (session.cells[i].given) continue;
      session.select(i);
      won = session.enterDigit(solution[i]);
    }
    expect(won, isTrue);
    expect(session.won, isTrue);
    expect(session.mistakes, 0);
    expect(session.enterDigit(1), isFalse);
  });

  test('restart restores the original clues', () {
    final session = _session(puzzle, solution);
    session.enterDigit(4);
    session.hint();
    session.restart();
    expect(session.mistakes, 0);
    expect(session.hintsUsed, 0);
    expect(session.won, isFalse);
    for (var i = 0; i < cellCount; i++) {
      expect(session.cells[i].value, puzzle[i]);
      expect(session.cells[i].given, puzzle[i] != 0);
      expect(session.cells[i].notes, isEmpty);
    }
  });
}

GameSession _session(List<int> puzzle, List<int> solution) {
  return GameSession(
    difficulty: Difficulty.medium,
    puzzle: puzzle,
    solution: solution,
  );
}

List<int> _digits(String text) {
  return [
    for (final row in text.trim().split(RegExp(r'\s+')))
      for (final char in row.split('')) int.parse(char),
  ];
}
