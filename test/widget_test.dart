import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku/game/difficulty.dart';
import 'package:sudoku/main.dart';
import 'package:sudoku/screens/game_screen.dart';

void main() {
  testWidgets('home offers four difficulties', (tester) async {
    await tester.pumpWidget(const SudokuApp());

    expect(find.byKey(const ValueKey('app-logo')), findsOneWidget);
    expect(find.bySemanticsLabel('Судоку'), findsOneWidget);
    expect(find.text('Лёгкий'), findsOneWidget);
    expect(find.text('Средний'), findsOneWidget);
    expect(find.text('Сложный'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Эксперт'), 200);
    expect(find.text('Эксперт'), findsOneWidget);
    expect(find.text('Об игре'), findsOneWidget);
  });

  testWidgets('about screen names the repository and the license', (
    tester,
  ) async {
    await tester.pumpWidget(const SudokuApp());
    await tester.tap(find.byKey(const ValueKey('about')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(
      find.text('Это опенсорс-проект. Игра бесплатная и без рекламы.'),
      findsOneWidget,
    );
    expect(find.text('https://github.com/mil-ast/sudoku'), findsOneWidget);
    expect(
      find.text('https://github.com/mil-ast/sudoku/blob/main/LICENSE'),
      findsOneWidget,
    );
  });

  testWidgets('tapping a level starts a game', (tester) async {
    await tester.pumpWidget(const SudokuApp());
    await tester.tap(find.byKey(const ValueKey('difficulty-easy')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Составляю поле…'), findsOneWidget);

    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(seconds: 1));
    });
    await tester.pump();

    expect(find.byKey(const ValueKey('cell-0')), findsOneWidget);
    expect(find.text('Заметки'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('digit entry, conflict, notes and keyboard', (tester) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          difficulty: Difficulty.medium,
          puzzle: _digits('''
530070000
600195000
098000060
800060003
400803001
700020006
060000280
000419005
000080079
'''),
          solution: _digits('''
534678912
672195348
198342567
859761423
426853791
713924856
961537284
287419635
345286179
'''),
        ),
      ),
    );

    expect(find.text('Ошибки: 0'), findsOneWidget);
    expect(find.text('00:00'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('digit-5')));
    await tester.pump();
    expect(find.text('Ошибки: 1'), findsOneWidget);
    expect(_cellText(2, '5'), findsOneWidget);

    await tester.tap(find.text('Отмена'));
    await tester.pump();
    expect(find.text('Ошибки: 0'), findsOneWidget);
    expect(_cellText(2, '5'), findsNothing);

    await tester.tap(find.text('Заметки'));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('digit-4')));
    await tester.pump();
    expect(_cellText(2, '4'), findsOneWidget);

    await tester.tap(find.text('Стереть'));
    await tester.pump();
    expect(_cellText(2, '4'), findsNothing);

    await tester.tap(find.text('Заметки'));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.digit4);
    await tester.pump();
    expect(_cellText(2, '4'), findsOneWidget);
    expect(find.text('Ошибки: 0'), findsOneWidget);
  });
}

Finder _cellText(int index, String text) {
  return find.descendant(
    of: find.byKey(ValueKey('cell-$index')),
    matching: find.text(text),
  );
}

List<int> _digits(String text) {
  return [
    for (final row in text.trim().split(RegExp(r'\s+')))
      for (final char in row.split('')) int.parse(char),
  ];
}
