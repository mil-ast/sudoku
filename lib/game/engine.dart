import 'dart:math';

import 'difficulty.dart';

const int gridSize = 9;
const int cellCount = 81;

int rowOf(int index) => index ~/ gridSize;

int colOf(int index) => index % gridSize;

int boxOf(int index) => (rowOf(index) ~/ 3) * 3 + colOf(index) ~/ 3;

/// Every other cell in the same row, column, or box. Each index once.
Iterable<int> peersOf(int index) sync* {
  final row = rowOf(index);
  final col = colOf(index);
  for (var i = 0; i < gridSize; i++) {
    final rowIndex = row * gridSize + i;
    if (rowIndex != index) yield rowIndex;
    final colIndex = i * gridSize + col;
    if (i != row) yield colIndex;
  }
  final boxRow = (row ~/ 3) * 3;
  final boxCol = (col ~/ 3) * 3;
  for (var r = boxRow; r < boxRow + 3; r++) {
    if (r == row) continue;
    for (var c = boxCol; c < boxCol + 3; c++) {
      if (c == col) continue;
      yield r * gridSize + c;
    }
  }
}

bool isValidCompletedGrid(List<int> grid) {
  if (grid.length != cellCount) return false;
  bool unique(Iterable<int> indexes) {
    final seen = <int>{};
    for (final index in indexes) {
      final value = grid[index];
      if (value < 1 || value > 9 || !seen.add(value)) return false;
    }
    return seen.length == 9;
  }

  for (var i = 0; i < gridSize; i++) {
    if (!unique(List.generate(gridSize, (c) => i * gridSize + c))) return false;
    if (!unique(List.generate(gridSize, (r) => r * gridSize + i))) return false;
    final boxRow = (i ~/ 3) * 3;
    final boxCol = (i % 3) * 3;
    if (!unique([
      for (var r = 0; r < 3; r++)
        for (var c = 0; c < 3; c++) (boxRow + r) * gridSize + boxCol + c,
    ])) {
      return false;
    }
  }
  return true;
}

/// Counts solutions of [board], restoring it before returning.
/// Stops once [stopAt] solutions have been found.
int countSolutions(List<int> board, int stopAt) {
  if (board.length != cellCount || stopAt < 1) return 0;
  final rows = List<int>.filled(gridSize, 0);
  final cols = List<int>.filled(gridSize, 0);
  final boxes = List<int>.filled(gridSize, 0);

  for (var i = 0; i < cellCount; i++) {
    final value = board[i];
    if (value == 0) continue;
    if (value < 1 || value > 9) return 0;
    final bit = 1 << (value - 1);
    final row = rowOf(i);
    final col = colOf(i);
    final box = boxOf(i);
    if ((rows[row] & bit) != 0 ||
        (cols[col] & bit) != 0 ||
        (boxes[box] & bit) != 0) {
      return 0;
    }
    rows[row] |= bit;
    cols[col] |= bit;
    boxes[box] |= bit;
  }

  var found = 0;

  bool search() {
    var best = -1;
    var bestMask = 0;
    var bestCount = 10;
    for (var i = 0; i < cellCount; i++) {
      if (board[i] != 0) continue;
      final mask = _candidates(rows, cols, boxes, i);
      if (mask == 0) return false;
      final count = _bitCount(mask);
      if (count < bestCount) {
        best = i;
        bestMask = mask;
        bestCount = count;
        if (count == 1) break;
      }
    }
    if (best < 0) {
      found++;
      return found >= stopAt;
    }

    final row = rowOf(best);
    final col = colOf(best);
    final box = boxOf(best);
    var mask = bestMask;
    while (mask != 0) {
      final bit = mask & -mask;
      mask ^= bit;
      board[best] = bit.bitLength;
      rows[row] |= bit;
      cols[col] |= bit;
      boxes[box] |= bit;
      final stop = search();
      board[best] = 0;
      rows[row] ^= bit;
      cols[col] ^= bit;
      boxes[box] ^= bit;
      if (stop) return true;
    }
    return false;
  }

  search();
  return found;
}

/// Entry point for `compute`. Returns `[puzzle, solution]`, each length 81.
List<List<int>> generatePuzzleData(int difficultyIndex) {
  final difficulty = Difficulty.values[difficultyIndex];
  final random = Random();
  final solution = _randomSolvedGrid(random);
  var puzzle = List<int>.from(solution);
  var clues = cellCount;

  for (
    var attempt = 0;
    attempt < 4 && clues > difficulty.targetClues;
    attempt++
  ) {
    final dug = _digHoles(solution, difficulty.targetClues, random);
    final dugClues = dug.where((value) => value != 0).length;
    if (dugClues < clues) {
      puzzle = dug;
      clues = dugClues;
    }
  }

  if (countSolutions(puzzle, 2) != 1) {
    throw StateError('Generator failed to build a unique puzzle');
  }
  return [puzzle, solution];
}

List<int> _randomSolvedGrid(Random random) {
  final digitMap = List.generate(9, (index) => index + 1)..shuffle(random);
  final rowPerm = _bandPermutation(random);
  final colPerm = _bandPermutation(random);
  final cells = List.generate(gridSize, (row) {
    final sourceRow = rowPerm[row];
    return List.generate(gridSize, (col) {
      final sourceCol = colPerm[col];
      final base = (sourceCol + sourceRow * 3 + sourceRow ~/ 3) % 9;
      return digitMap[base];
    });
  });

  if (random.nextBool()) {
    return [
      for (var row = 0; row < gridSize; row++)
        for (var col = 0; col < gridSize; col++) cells[col][row],
    ];
  }
  return [for (final row in cells) ...row];
}

List<int> _bandPermutation(Random random) {
  final bands = [0, 1, 2]..shuffle(random);
  return [
    for (final band in bands)
      for (final offset in ([0, 1, 2]..shuffle(random))) band * 3 + offset,
  ];
}

List<int> _digHoles(List<int> solution, int targetClues, Random random) {
  final puzzle = List<int>.from(solution);
  var clues = cellCount;

  void tryRemove(int index) {
    if (clues <= targetClues || puzzle[index] == 0) return;
    final backup = puzzle[index];
    puzzle[index] = 0;
    if (countSolutions(puzzle, 2) == 1) {
      clues--;
    } else {
      puzzle[index] = backup;
    }
  }

  final pairs = [for (var i = 0; i < 40; i++) i]..shuffle(random);
  for (final index in pairs) {
    if (clues <= targetClues) break;
    final mirror = cellCount - 1 - index;
    final left = puzzle[index];
    final right = puzzle[mirror];
    puzzle[index] = 0;
    puzzle[mirror] = 0;
    if (countSolutions(puzzle, 2) == 1) {
      clues -= 2;
    } else {
      puzzle[index] = left;
      puzzle[mirror] = right;
      tryRemove(index);
      tryRemove(mirror);
    }
  }
  tryRemove(40);
  return puzzle;
}

int _candidates(List<int> rows, List<int> cols, List<int> boxes, int index) {
  final used = rows[rowOf(index)] | cols[colOf(index)] | boxes[boxOf(index)];
  return (~used) & 0x1ff;
}

int _bitCount(int value) {
  var count = 0;
  var bits = value;
  while (bits != 0) {
    bits &= bits - 1;
    count++;
  }
  return count;
}
