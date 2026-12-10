enum Difficulty {
  easy,
  medium,
  hard,
  expert;

  String get title => switch (this) {
    Difficulty.easy => 'Лёгкий',
    Difficulty.medium => 'Средний',
    Difficulty.hard => 'Сложный',
    Difficulty.expert => 'Эксперт',
  };

  String get blurb => switch (this) {
    Difficulty.easy => 'Много открытых клеток — чтобы освоиться',
    Difficulty.medium => 'Классический баланс логики и поиска',
    Difficulty.hard => 'Мало опор, приходится смотреть шире',
    Difficulty.expert => 'Почти пустое поле для терпеливых',
  };

  /// How many clues to leave. Fewer clues make a harder puzzle.
  int get targetClues => switch (this) {
    Difficulty.easy => 46,
    Difficulty.medium => 36,
    Difficulty.hard => 30,
    Difficulty.expert => 26,
  };
}
