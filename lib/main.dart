import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'dart:math';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: TicTacToeApp(),
    );
  }
}

class TicTacToeApp extends StatelessWidget {
  const TicTacToeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tic-Tac-Toe AI',
      theme: ThemeData(primarySwatch: Colors.brown, useMaterial3: true),
      home: const HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

enum Player { X, O, none }

enum Mode { twoPlayer, vsAI }

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Mode _mode = Mode.vsAI;
  Player _human = Player.X; // if VsAI, human symbol
  bool _humanStarts = true;
  // int _boardSize = 3;

  // Scores persisted
  int _humanWins = 0;
  int _aiWins = 0;
  int _ties = 0;

  @override
  void initState() {
    super.initState();
    _loadScores();
  }

  Future<void> _loadScores() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _humanWins = prefs.getInt('humanWins') ?? 0;
      _aiWins = prefs.getInt('aiWins') ?? 0;
      _ties = prefs.getInt('ties') ?? 0;
    });
  }

  Future<void> _saveScores() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('humanWins', _humanWins);
    await prefs.setInt('aiWins', _aiWins);
    await prefs.setInt('ties', _ties);
  }

  void _resetScores() {
    setState(() {
      _humanWins = 0;
      _aiWins = 0;
      _ties = 0;
    });
    _saveScores();
  }

  void _openGame() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (_) => GamePage(
              mode: _mode,
              humanPlayer: _human,
              humanStarts: _humanStarts,
              onResult: (result) {
                // result: 'human', 'ai', 'tie', 'player1', 'player2'
                setState(() {
                  if (result == 'human') _humanWins++;
                  if (result == 'ai') _aiWins++;
                  if (result == 'tie') _ties++;
                  if (result == 'player1')
                    _humanWins++; // treat player1 as human for scoreboard
                  if (result == 'player2')
                    _aiWins++; // treat player2 as ai for scoreboard
                });
                _saveScores();
              },
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // final size = MediaQuery.of(context).size;

    Widget modeChip(
      String label,
      bool selected,
      VoidCallback onTap, {
      IconData? icon,
    }) {
      return AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color:
              selected
                  ? theme.colorScheme.primary.withOpacity(0.12)
                  : Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
                selected
                    ? theme.colorScheme.primary
                    : Colors.white.withOpacity(0.08),
            width: selected ? 1.6 : 1,
          ),
          boxShadow:
              selected
                  ? [
                    BoxShadow(
                      color: theme.colorScheme.primary.withOpacity(0.12),
                      blurRadius: 10,
                      offset: const Offset(0, 6),
                    ),
                  ]
                  : null,
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 18,
                  color:
                      selected
                          ? theme.colorScheme.primary
                          : theme.textTheme.bodyMedium!.color,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: selected ? theme.colorScheme.primary : null,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Top card with mode & controls
    final topCard = Container(
      // height: 400,
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.20),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.28), width: 1.4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Title and subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tic-Tac-Toe',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text('Classic game • play vs AI or local 2-player'),
                  ],
                ),
              ),
              // App icon circle
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      theme.colorScheme.primary,
                      theme.colorScheme.secondary,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: theme.colorScheme.primary.withOpacity(0.18),
                      blurRadius: 14,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(Icons.gamepad, color: Colors.white, size: 28),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Mode chooser
          Row(
            children: [
              const Text(
                'Mode:',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: 12),
              modeChip(
                'Vs AI',
                _mode == Mode.vsAI,
                () => setState(() => _mode = Mode.vsAI),
                icon: Icons.smart_toy,
              ),
              const SizedBox(width: 8),
              modeChip(
                '2 Player',
                _mode == Mode.twoPlayer,
                () => setState(() => _mode = Mode.twoPlayer),
                icon: Icons.people,
              ),
              const Spacer(),
              // Start button with gradient
              Ink(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      theme.colorScheme.primary,
                      theme.colorScheme.secondary,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14),

                  // border: Border.all(color: Colors.green, width: 1.5),
                  // boxShadow: [
                  //   BoxShadow(
                  //     color: theme.colorScheme.primary.withOpacity(0.18),
                  //     blurRadius: 12,
                  //     offset: const Offset(0, 6),
                  //   ),
                  // ],
                ),
                child: ElevatedButton.icon(
                  onPressed: _openGame,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Play'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey.shade900.withOpacity(
                      0.2,
                    ), // to show gradient
                    elevation: 0,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),

                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_mode == Mode.vsAI)
            Row(
              children: [
                const Text(
                  'Symbol:',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 10),
                modeChip(
                  'X',
                  _human == Player.X,
                  () => setState(() => _human = Player.X),
                ),
                const SizedBox(width: 8),
                modeChip(
                  'O',
                  _human == Player.O,
                  () => setState(() => _human = Player.O),
                ),
                const SizedBox(width: 18),
                const Text(
                  'You start:',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 8),
                Transform.scale(
                  scale: 0.95,
                  child: Switch(
                    value: _humanStarts,
                    onChanged: (v) => setState(() => _humanStarts = v),
                    splashRadius: 18,
                  ),
                ),
              ],
            ),
        ],
      ),
    );

    // Scoreboard with small animated rings
    Widget scoreCard(String title, int value, Color color) {
      final percent =
          (value == 0 && _humanWins + _aiWins + _ties == 0)
              ? 0.0
              : (value / max(1, (_humanWins + _aiWins + _ties)));
      return Expanded(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 6),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.16),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 56,
                    height: 56,
                    child: CircularProgressIndicator(
                      value: percent,
                      strokeWidth: 6,
                      backgroundColor: color.withOpacity(0.12),
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    ),
                  ),
                  Text(
                    value.toString(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    // Footer action buttons
    final actionsRow = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        OutlinedButton.icon(
          onPressed: _loadScores,
          icon: const Icon(Icons.refresh),
          label: const Text('Reload'),
          style: OutlinedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
        ),
        const SizedBox(width: 12),
        OutlinedButton.icon(
          onPressed: _resetScores,
          icon: const Icon(Icons.delete_outline),
          label: const Text('Reset'),
          style: OutlinedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
        ),
      ],
    );

    return Scaffold(
      // Transparent appBar with subtle blur + gradient
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(88),
        child: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.primary.withOpacity(0.95),
                  theme.colorScheme.secondary.withOpacity(0.92),
                ],
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(22),
                bottomRight: Radius.circular(22),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            padding: const EdgeInsets.only(
              top: 34,
              left: 20,
              right: 20,
              bottom: 14,
            ),
            child: Row(
              children: [
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Tic-Tac-Toe',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    // optional: show about dialog
                    showAboutDialog(
                      context: context,
                      applicationName: 'Tic-Tac-Toe',
                      children: [
                        const Text('Simple Flutter Tic-Tac-Toe with AI'),
                      ],
                    );
                  },
                  icon: const Icon(Icons.info_outline, color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color.fromARGB(255, 130, 161, 239), Color(0xFFE8ECF7)],
          ),
        ),
        child: SafeArea(
          minimum: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            children: [
              // top card
              topCard,
              const SizedBox(height: 20),

              // scoreboard row
              Row(
                children: [
                  scoreCard('You / Player 1', _humanWins, Colors.green),
                  scoreCard('AI / Player 2', _aiWins, Colors.red),
                  scoreCard('Ties', _ties, Colors.blueGrey),
                ],
              ),

              const SizedBox(height: 30),
              // actions
              actionsRow,
              const Spacer(),

              // subtle footer
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text(
                  'Made with Flutter ❤️ Play & Enjoy!',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // @override
  // Widget build(BuildContext context) {
  //   return Scaffold(
  //     appBar: AppBar(
  //       title: const Text('Tic-Tac-Toe with AI'),
  //       centerTitle: true,
  //     ),
  //     body: SafeArea(
  //       minimum: const EdgeInsets.all(12),
  //       child: Column(
  //         children: [
  //           Card(
  //             elevation: 4,
  //             child: Padding(
  //               padding: const EdgeInsets.all(12),
  //               child: Column(
  //                 children: [
  //                   Row(
  //                     children: [
  //                       const Text(
  //                         'Mode:',
  //                         style: TextStyle(fontWeight: FontWeight.w600),
  //                       ),
  //                       const SizedBox(width: 12),
  //                       ChoiceChip(
  //                         label: const Text('Vs AI'),
  //                         selected: _mode == Mode.VsAI,
  //                         onSelected: (v) => setState(() => _mode = Mode.VsAI),
  //                       ),
  //                       const SizedBox(width: 8),
  //                       ChoiceChip(
  //                         label: const Text('2 Player'),
  //                         selected: _mode == Mode.TwoPlayer,
  //                         onSelected:
  //                             (v) => setState(() => _mode = Mode.TwoPlayer),
  //                       ),
  //                     ],
  //                   ),
  //                   const SizedBox(height: 10),
  //                   if (_mode == Mode.VsAI)
  //                     Row(
  //                       children: [
  //                         const Text('Your symbol:'),
  //                         const SizedBox(width: 12),
  //                         ChoiceChip(
  //                           label: const Text('X'),
  //                           selected: _human == Player.X,
  //                           onSelected:
  //                               (v) => setState(() => _human = Player.X),
  //                         ),
  //                         const SizedBox(width: 8),
  //                         ChoiceChip(
  //                           label: const Text('O'),
  //                           selected: _human == Player.O,
  //                           onSelected:
  //                               (v) => setState(() => _human = Player.O),
  //                         ),
  //                         const SizedBox(width: 16),
  //                         const Text('You start:'),
  //                         Switch(
  //                           value: _humanStarts,
  //                           onChanged: (v) => setState(() => _humanStarts = v),
  //                         ),
  //                       ],
  //                     ),
  //                   const SizedBox(height: 8),
  //                   ElevatedButton.icon(
  //                     onPressed: _openGame,
  //                     icon: const Icon(Icons.play_arrow),
  //                     label: const Text('Start Game'),
  //                     style: ElevatedButton.styleFrom(
  //                       minimumSize: const Size.fromHeight(42),
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ),
  //           const SizedBox(height: 12),
  //           Card(
  //             elevation: 3,
  //             child: Padding(
  //               padding: const EdgeInsets.all(12),
  //               child: Row(
  //                 mainAxisAlignment: MainAxisAlignment.spaceAround,
  //                 children: [
  //                   _scoreColumn('You/Player1', _humanWins, Colors.green),
  //                   _scoreColumn('AI/Player2', _aiWins, Colors.red),
  //                   _scoreColumn('Ties', _ties, Colors.blueGrey),
  //                 ],
  //               ),
  //             ),
  //           ),
  //           const SizedBox(height: 12),
  //           Wrap(
  //             alignment: WrapAlignment.center,
  //             spacing: 8,
  //             children: [
  //               OutlinedButton.icon(
  //                 onPressed: _loadScores,
  //                 icon: const Icon(Icons.refresh),
  //                 label: const Text('Reload Scores'),
  //               ),
  //               OutlinedButton.icon(
  //                 onPressed: _resetScores,
  //                 icon: const Icon(Icons.delete_forever),
  //                 label: const Text('Reset Scores'),
  //               ),
  //             ],
  //           ),
  //           const Expanded(child: SizedBox()),
  //           Text(
  //             'Built with Flutter — simple Tic-Tac-Toe AI',
  //             style: Theme.of(context).textTheme.bodySmall,
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  // Widget _scoreColumn(String label, int value, Color color) {
  //   return Column(
  //     mainAxisSize: MainAxisSize.min,
  //     children: [
  //       Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
  //       const SizedBox(height: 6),
  //       CircleAvatar(
  //         backgroundColor: color,
  //         child: Text(
  //           value.toString(),
  //           style: const TextStyle(color: Colors.white),
  //         ),
  //       ),
  //     ],
  //   );
  // }
}

class GamePage extends StatefulWidget {
  final Mode mode;
  final Player humanPlayer;
  final bool humanStarts;
  final void Function(String result) onResult;

  const GamePage({
    super.key,
    required this.mode,
    required this.humanPlayer,
    required this.humanStarts,
    required this.onResult,
  });

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  late List<Player> _board;
  Player _current = Player.X;
  bool _gameOver = false;
  String _message = '';
  bool _thinking = false;

  @override
  void initState() {
    super.initState();
    _initBoard();
    // decide who starts
    if (widget.mode == Mode.vsAI) {
      _current =
          widget.humanStarts
              ? widget.humanPlayer
              : _opponentOf(widget.humanPlayer);
      // If AI starts, let AI move
      if (!_isHumanTurn() && !_gameOver) {
        Future.delayed(const Duration(milliseconds: 350), _makeAIMove);
      }
    } else {
      _current = Player.X;
    }
  }

  void _initBoard() {
    _board = List<Player>.filled(9, Player.none);
    _gameOver = false;
    _message = '';
    _thinking = false;
  }

  bool _isHumanTurn() {
    if (widget.mode == Mode.twoPlayer) return true; // both are humans
    return _current == widget.humanPlayer;
  }

  Player _opponentOf(Player p) => p == Player.X ? Player.O : Player.X;

  void _handleTap(int index) {
    if (_gameOver || _board[index] != Player.none || _thinking) return;

    if (widget.mode == Mode.vsAI) {
      if (!_isHumanTurn()) return; // ignore taps when not human's turn
      setState(() {
        _board[index] = _current;
      });
      _afterMove();
    } else {
      // Two player: alternate
      setState(() {
        _board[index] = _current;
      });
      _afterMove();
    }
  }

  void _afterMove() {
    final winner = _checkWinner(_board);
    if (winner != Player.none) {
      _finishGame(
        winner == widget.humanPlayer
            ? 'human'
            : (widget.mode == Mode.twoPlayer
                ? (winner == Player.X ? 'player1' : 'player2')
                : 'ai'),
      );
      return;
    }
    if (!_board.contains(Player.none)) {
      // tie
      _finishGame('tie');
      return;
    }

    // switch turn
    setState(() {
      _current = _opponentOf(_current);
    });

    if (widget.mode == Mode.vsAI && !_isHumanTurn()) {
      // AI move
      Future.delayed(const Duration(milliseconds: 250), _makeAIMove);
    }
  }

  void _finishGame(String result) {
    setState(() {
      _gameOver = true;
      if (result == 'human')
        _message = 'You win!';
      else if (result == 'ai')
        _message = 'AI wins!';
      else if (result == 'tie')
        _message = 'It\'s a tie!';
      else if (result == 'player1')
        _message = 'Player 1 wins!';
      else if (result == 'player2')
        _message = 'Player 2 wins!';
    });

    // report back
    widget.onResult(result);
  }

  Player _checkWinner(List<Player> b) {
    // winning indices
    const lines = [
      [0, 1, 2],
      [3, 4, 5],
      [6, 7, 8],
      [0, 3, 6],
      [1, 4, 7],
      [2, 5, 8],
      [0, 4, 8],
      [2, 4, 6],
    ];

    for (var line in lines) {
      final a = line[0], c = line[1], d = line[2];
      if (b[a] != Player.none && b[a] == b[c] && b[a] == b[d]) return b[a];
    }
    return Player.none;
  }

  // Minimax AI (unbeatable for 3x3)
  Future<void> _makeAIMove() async {
    setState(() => _thinking = true);
    await Future.delayed(
      const Duration(milliseconds: 350),
    ); // small pause to feel natural

    final ai = _current;
    final human = widget.humanPlayer;
    // choose best move
    final move = _bestMove(_board, ai, human);
    if (move >= 0) {
      setState(() {
        _board[move] = ai;
      });
      _thinking = false;
      _afterMove();
    } else {
      _thinking = false;
    }
  }

  int _bestMove(List<Player> board, Player ai, Player human) {
    int bestScore = -9999;
    int move = -1;
    for (int i = 0; i < 9; i++) {
      if (board[i] == Player.none) {
        board[i] = ai;
        int score = _minimax(board, 0, false, ai, human);
        board[i] = Player.none;
        if (score > bestScore) {
          bestScore = score;
          move = i;
        }
      }
    }
    return move;
  }

  int _minimax(
    List<Player> board,
    int depth,
    bool isMaximizing,
    Player ai,
    Player human,
  ) {
    final winner = _checkWinner(board);
    if (winner == ai) return 10 - depth;
    if (winner == human) return depth - 10;
    if (!board.contains(Player.none)) return 0;

    if (isMaximizing) {
      int best = -9999;
      for (int i = 0; i < 9; i++) {
        if (board[i] == Player.none) {
          board[i] = ai;
          int val = _minimax(board, depth + 1, false, ai, human);
          board[i] = Player.none;
          best = max(best, val);
        }
      }
      return best;
    } else {
      int best = 9999;
      for (int i = 0; i < 9; i++) {
        if (board[i] == Player.none) {
          board[i] = human;
          int val = _minimax(board, depth + 1, true, ai, human);
          board[i] = Player.none;
          best = min(best, val);
        }
      }
      return best;
    }
  }

  void _restart() {
    setState(() {
      _initBoard();
      // decide who starts again
      if (widget.mode == Mode.vsAI) {
        _current =
            widget.humanStarts
                ? widget.humanPlayer
                : _opponentOf(widget.humanPlayer);
        if (!_isHumanTurn()) {
          Future.delayed(const Duration(milliseconds: 300), _makeAIMove);
        }
      } else {
        _current = Player.X;
      }
    });
  }

  void _back() {
    Navigator.of(context).pop();
  }

  Widget _buildCell(int i) {
    final symbol =
        _board[i] == Player.X ? 'X' : (_board[i] == Player.O ? 'O' : '');
    return GestureDetector(
      onTap: () => _handleTap(i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color:
              _board[i] == Player.none
                  ? Colors.transparent
                  : (_board[i] == Player.X
                      ? Colors.indigo.shade100
                      : Colors.orange.shade100),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            symbol,
            style: TextStyle(
              fontSize: 46,
              fontWeight: FontWeight.bold,
              color:
                  _board[i] == Player.X
                      ? Colors.indigo.shade900
                      : Colors.deepOrange.shade900,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBoard() {
    return AspectRatio(
      aspectRatio: 1,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
        ),
        itemCount: 9,
        itemBuilder: (context, index) => _buildCell(index),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final turnText =
        _gameOver
            ? 'Game over'
            : widget.mode == Mode.twoPlayer
            ? 'Turn: ${_current == Player.X ? 'X' : 'O'}'
            : _isHumanTurn()
            ? 'Your turn (${widget.humanPlayer == Player.X ? 'X' : 'O'})'
            : 'AI thinking...';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Game'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _back,
        ),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _restart),
        ],
      ),
      body: SafeArea(
        minimum: const EdgeInsets.all(12),
        child: Column(
          children: [
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      turnText,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    if (_thinking)
                      Row(
                        children: const [
                          SizedBox(width: 6),
                          CircularProgressIndicator(strokeWidth: 2),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            _buildBoard(),
            const SizedBox(height: 12),
            if (_gameOver)
              Column(
                children: [
                  Text(
                    _message,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: _restart,
                    icon: const Icon(Icons.replay),
                    label: const Text('Play Again'),
                  ),
                ],
              ),
            if (!_gameOver)
              ElevatedButton.icon(
                onPressed: _restart,
                icon: const Icon(Icons.refresh),
                label: const Text('Restart'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey.shade200,
                  foregroundColor: Colors.black,
                ),
              ),
            const SizedBox(height: 12),
            _legendRow(),
          ],
        ),
      ),
    );
  }

  Widget _legendRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _legend('X', Colors.indigo.shade100, Colors.indigo.shade900),
        _legend('O', Colors.orange.shade100, Colors.deepOrange.shade900),
      ],
    );
  }

  Widget _legend(String label, Color bg, Color fg) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(color: fg, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label == (widget.humanPlayer == Player.X ? 'X' : 'O') &&
                  widget.mode == Mode.vsAI
              ? 'You'
              : (label == 'X' ? 'Player X' : 'Player O'),
        ),
      ],
    );
  }
}
