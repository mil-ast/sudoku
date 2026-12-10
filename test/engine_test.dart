import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku/game/difficulty.dart';
import 'package:sudoku/game/engine.dart';

void main() {
  test('classic puzzle has one solution', () {
    final puzzle = _digits('''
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
    final solution = _digits('''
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
    expect(isValidCompletedGrid(solution), isTrue);
    expect(countSolutions(List<int>.from(puzzle), 2), 1);
    for (var i = 0; i < cellCount; i++) {
      if (puzzle[i] != 0) expect(puzzle[i], solution[i]);
    }
  });

  test('an extra hole can open a second solution', () {
    final puzzle = _digits('''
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
    var opened = false;
    for (var i = 0; i < cellCount; i++) {
      if (puzzle[i] == 0) continue;
      final backup = puzzle[i];
      puzzle[i] = 0;
      final solutions = countSolutions(puzzle, 2);
      puzzle[i] = backup;
      if (solutions == 2) {
        opened = true;
        break;
      }
    }
    expect(opened, isTrue);
  });

  test('each difficulty is unique and hits its clue target', () {
    for (final difficulty in Difficulty.values) {
      final data = generatePuzzleData(difficulty.index);
      final puzzle = data[0];
      final solution = data[1];
      final clues = puzzle.where((value) => value != 0).length;
      expect(isValidCompletedGrid(solution), isTrue, reason: difficulty.name);
      expect(
        countSolutions(List<int>.from(puzzle), 2),
        1,
        reason: difficulty.name,
      );
      expect(
        clues,
        inInclusiveRange(17, difficulty.targetClues),
        reason: '${difficulty.name} clues=$clues',
      );
      for (var i = 0; i < cellCount; i++) {
        if (puzzle[i] != 0) {
          expect(puzzle[i], solution[i], reason: difficulty.name);
        }
      }
    }
  });

  test('generation can run in an isolate', () async {
    final data = await compute(generatePuzzleData, Difficulty.easy.index);
    expect(data, hasLength(2));
    expect(data[0], hasLength(cellCount));
    expect(data[1], hasLength(cellCount));
    expect(countSolutions(List<int>.from(data[0]), 2), 1);
  });
}

List<int> _digits(String text) {
  return [
    for (final row in text.trim().split(RegExp(r'\s+')))
      for (final char in row.split('')) int.parse(char),
  ];
}
