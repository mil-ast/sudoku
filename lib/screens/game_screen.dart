import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../game/difficulty.dart';
import '../game/engine.dart';
import '../game/session.dart';
import '../widgets/number_pad.dart';
import '../widgets/sudoku_board.dart';

class const GameScreen({
  super.key,
  required final Difficulty difficulty,
  final List<int>? puzzle,
  final List<int>? solution,
}) extends StatefulWidget {
  this
    : assert(
        (puzzle == null) == (solution == null),
        'Pass both a puzzle and its solution, or neither',
      );

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  GameSession? _session;
  Timer? _ticker;
  Duration _banked = Duration.zero;
  DateTime _anchor = DateTime.now();
  bool _paused = false;
  bool _loading = true;
  bool _celebrated = false;
  String? _error;

  Duration get _elapsed {
    if (_paused || (_session?.won ?? false)) return _banked;
    return _banked + DateTime.now().difference(_anchor);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted ||
          _paused ||
          _loading ||
          _session == null ||
          _session!.won) {
        return;
      }
      setState(() {});
    });
    final puzzle = widget.puzzle;
    final solution = widget.solution;
    if (puzzle != null && solution != null) {
      _session = GameSession(
        difficulty: widget.difficulty,
        puzzle: puzzle,
        solution: solution,
      );
      _loading = false;
    } else {
      _load();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _pause();
    }
  }

  Future<void> _load() async {
    try {
      final data = await compute(generatePuzzleData, widget.difficulty.index);
      if (!mounted) return;
      setState(() {
        _session = GameSession(
          difficulty: widget.difficulty,
          puzzle: data[0],
          solution: data[1],
        );
        _loading = false;
        _error = null;
        _resetTimer();
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Не удалось составить поле';
      });
    }
  }

  void _newGame() {
    setState(() {
      _loading = true;
      _error = null;
      _session = null;
      _paused = false;
      _celebrated = false;
    });
    _load();
  }

  void _restart() {
    final session = _session;
    if (session == null || _loading) return;
    setState(() {
      session.restart();
      _resetTimer();
    });
  }

  void _resetTimer() {
    _banked = Duration.zero;
    _anchor = DateTime.now();
    _paused = false;
    _celebrated = false;
  }

  void _pause() {
    if (!mounted || _paused || _loading || _session == null || _session!.won) {
      return;
    }
    setState(() {
      _banked += DateTime.now().difference(_anchor);
      _paused = true;
    });
  }

  void _resume() {
    if (!_paused) return;
    setState(() {
      _paused = false;
      _anchor = DateTime.now();
    });
  }

  void _togglePause() {
    if (_paused) {
      _resume();
    } else {
      _pause();
    }
  }

  void _select(int index) {
    if (_paused || _session == null) return;
    setState(() => _session!.select(index));
  }

  void _move(int dRow, int dCol) {
    if (_paused || _session == null || _session!.won) return;
    setState(() => _session!.moveSelection(dRow, dCol));
  }

  void _enter(int digit) {
    final session = _session;
    if (_paused || session == null || _loading) return;
    final wonNow = session.enterDigit(digit);
    if (wonNow) _freezeClock();
    setState(() {});
    if (wonNow) _showWin();
  }

  void _erase() {
    final session = _session;
    if (_paused || session == null) return;
    session.erase();
    setState(() {});
  }

  void _undo() {
    final session = _session;
    if (_paused || session == null) return;
    final wasWon = session.won;
    session.undo();
    if (wasWon && !session.won) {
      _anchor = DateTime.now();
      _celebrated = false;
    }
    setState(() {});
  }

  void _hint() {
    final session = _session;
    if (_paused || session == null) return;
    final wonNow = session.hint();
    if (wonNow) _freezeClock();
    setState(() {});
    if (wonNow) _showWin();
  }

  void _toggleNotes() {
    if (_paused || _session == null || _session!.won) return;
    setState(() => _session!.toggleNotes());
  }

  void _freezeClock() {
    _banked += DateTime.now().difference(_anchor);
  }

  Future<void> _showWin() async {
    final session = _session;
    if (session == null || !session.won || _celebrated || !mounted) return;
    _celebrated = true;
    final navigator = Navigator.of(context);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Готово'),
          content: Text(
            'Время ${_formatElapsed(_banked)}\n'
            'Ошибки: ${session.mistakes}\n'
            'Подсказки: ${session.hintsUsed}',
          ),
          actions: [
            TextButton(
              onPressed: () {
                navigator.pop();
                navigator.pop();
              },
              child: const Text('В меню'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _newGame();
              },
              child: const Text('Ещё партию'),
            ),
          ],
        );
      },
    );
  }

  Map<ShortcutActivator, VoidCallback> get _shortcuts => {
    for (var digit = 1; digit <= 9; digit++) ...{
      SingleActivator(_digitKeys[digit - 1]): () => _enter(digit),
      SingleActivator(_numpadKeys[digit - 1]): () => _enter(digit),
    },
    const SingleActivator(LogicalKeyboardKey.arrowUp): () => _move(-1, 0),
    const SingleActivator(LogicalKeyboardKey.arrowDown): () => _move(1, 0),
    const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _move(0, -1),
    const SingleActivator(LogicalKeyboardKey.arrowRight): () => _move(0, 1),
    const SingleActivator(LogicalKeyboardKey.backspace): _erase,
    const SingleActivator(LogicalKeyboardKey.delete): _erase,
    const SingleActivator(LogicalKeyboardKey.keyZ): _undo,
    const SingleActivator(LogicalKeyboardKey.keyU): _undo,
    const SingleActivator(LogicalKeyboardKey.keyN): _toggleNotes,
    const SingleActivator(LogicalKeyboardKey.keyH): _hint,
    const SingleActivator(LogicalKeyboardKey.space): _togglePause,
  };

  @override
  Widget build(BuildContext context) {
    final session = _session;
    return CallbackShortcuts(
      bindings: _shortcuts,
      child: Focus(
        autofocus: true,
        child: Scaffold(
          appBar: AppBar(
            title: Text(widget.difficulty.title),
            actions: [
              if (session != null && !_loading)
                IconButton(
                  tooltip: _paused ? 'Продолжить' : 'Пауза',
                  onPressed: session.won ? null : _togglePause,
                  icon: Icon(_paused ? Icons.play_arrow : Icons.pause),
                ),
              if (session != null && !_loading)
                PopupMenuButton<String>(
                  tooltip: 'Меню',
                  onSelected: (value) {
                    switch (value) {
                      case 'new':
                        _newGame();
                      case 'restart':
                        _restart();
                      case 'home':
                        Navigator.of(context).pop();
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'new', child: Text('Новая игра')),
                    PopupMenuItem(value: 'restart', child: Text('Заново')),
                    PopupMenuItem(value: 'home', child: Text('К уровням')),
                  ],
                ),
            ],
          ),
          body: SafeArea(child: _body(context, session)),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, GameSession? session) {
    if (_loading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Составляю поле…'),
          ],
        ),
      );
    }
    if (_error != null || session == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error ?? 'Не удалось составить поле'),
            const SizedBox(height: 12),
            FilledButton(onPressed: _newGame, child: const Text('Повторить')),
          ],
        ),
      );
    }

    final scheme = Theme.of(context).colorScheme;
    final mistakeColor = session.mistakes == 0
        ? scheme.onSurface
        : scheme.error;
    final selectedDigit = session.selected == null
        ? 0
        : session.cells[session.selected!].value;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Text(
                      'Ошибки: ${session.mistakes}',
                      key: const ValueKey('mistakes'),
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: mistakeColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      _formatElapsed(_elapsed),
                      key: const ValueKey('timer'),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final side = constraints.maxWidth < constraints.maxHeight
                        ? constraints.maxWidth
                        : constraints.maxHeight;
                    return Center(
                      child: SizedBox(
                        width: side,
                        height: side,
                        child: Stack(
                          children: [
                            SudokuBoard(
                              cells: session.cells,
                              selected: session.selected,
                              obscured: _paused,
                              onSelect: _select,
                            ),
                            if (_paused)
                              Positioned.fill(
                                child: ColoredBox(
                                  color: Theme.of(context)
                                      .scaffoldBackgroundColor
                                      .withValues(alpha: 0.94),
                                  child: Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'Пауза',
                                          style: Theme.of(context)
                                              .textTheme
                                              .headlineSmall,
                                        ),
                                        const SizedBox(height: 12),
                                        FilledButton(
                                          onPressed: _resume,
                                          child: const Text('Продолжить'),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Opacity(
                opacity: _paused || session.won ? 0.45 : 1,
                child: AbsorbPointer(
                  absorbing: _paused || session.won,
                  child: NumberPad(
                    remaining: session.remaining,
                    selectedDigit: selectedDigit,
                    notesMode: session.notesMode,
                    canUndo: session.canUndo,
                    canHint: session.canHint,
                    onDigit: _enter,
                    onToggleNotes: _toggleNotes,
                    onUndo: _undo,
                    onErase: _erase,
                    onHint: _hint,
                  ),
                ),
              ),
              if (session.won) ...[
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: _newGame,
                  child: const Text('Новая игра'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

const _digitKeys = [
  LogicalKeyboardKey.digit1,
  LogicalKeyboardKey.digit2,
  LogicalKeyboardKey.digit3,
  LogicalKeyboardKey.digit4,
  LogicalKeyboardKey.digit5,
  LogicalKeyboardKey.digit6,
  LogicalKeyboardKey.digit7,
  LogicalKeyboardKey.digit8,
  LogicalKeyboardKey.digit9,
];

const _numpadKeys = [
  LogicalKeyboardKey.numpad1,
  LogicalKeyboardKey.numpad2,
  LogicalKeyboardKey.numpad3,
  LogicalKeyboardKey.numpad4,
  LogicalKeyboardKey.numpad5,
  LogicalKeyboardKey.numpad6,
  LogicalKeyboardKey.numpad7,
  LogicalKeyboardKey.numpad8,
  LogicalKeyboardKey.numpad9,
];

String _formatElapsed(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  if (hours > 0) return '$hours:$minutes:$seconds';
  return '$minutes:$seconds';
}
