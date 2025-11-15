import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tic_tac_toe/constants/costants.dart';
import 'package:tic_tac_toe/models/mode.dart';
import 'package:tic_tac_toe/models/player.dart';

class PlayGameScreen extends StatefulWidget {
  final Mode mode;
  final Player humanPlayer;
  final bool humanStarts;
  final void Function(String result) onResult;

  const PlayGameScreen({
    super.key,
    required this.mode,
    required this.humanPlayer,
    required this.humanStarts,
    required this.onResult,
  });

  @override
  State<PlayGameScreen> createState() => _PlayGameScreenState();
}

class _PlayGameScreenState extends State<PlayGameScreen> {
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
        Future.delayed(kAIPauseDuration, _makeAIMove);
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
      Future.delayed(kAIDelayAfterMove, _makeAIMove);
    }
  }

  void _finishGame(String result) {
    setState(() {
      _gameOver = true;
      if (result == 'human') {
        _message = 'You win!';
      } else if (result == 'ai') {
        _message = 'AI wins!';
      } else if (result == 'tie') {
        _message = 'It\'s a tie!';
      } else if (result == 'player1') {
        _message = 'Player 1 wins!';
      } else if (result == 'player2') {
        _message = 'Player 2 wins!';
      }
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
    await Future.delayed(kAIPauseDuration); // small pause to feel natural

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
          Future.delayed(kRestartAIDelay, _makeAIMove);
        }
      } else {
        _current = Player.X;
      }
    });
  }

  void _back() {
    Navigator.of(context).pop();
  }

  Widget _buildCell(int index) {
    final player = _board[index];

    return GestureDetector(
      onTap: () => _handleTap(index),
      child: AnimatedContainer(
        duration: kCellAnimationDuration,
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(kCellBorderRadius),

          gradient:
              player == Player.none
                  ? LinearGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.25),
                      Colors.white.withValues(alpha: 0.10),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                  : LinearGradient(
                    colors:
                        player == Player.X
                            ? [Colors.indigo.shade300, Colors.indigo.shade600]
                            : [
                              Colors.deepOrange.shade300,
                              Colors.deepOrange.shade600,
                            ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),

          //  Border
          border: Border.all(
            color:
                player == Player.none
                    ? Colors.white.withValues(alpha: 0.30)
                    : Colors.white.withValues(alpha: 0.65),
            width: 2,
          ),

          //  Shadow
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),

        //  Content
        child: Center(
          child: AnimatedScale(
            scale: player == Player.none ? 0.8 : 1.0,
            duration: kCellAnimationDuration,
            child: Text(
              player == Player.none
                  ? '' // empty cell (background only)
                  : (player == Player.X ? 'X' : 'O'),
              style: TextStyle(
                fontSize: kCellFontSize,
                fontWeight: FontWeight.w800,
                color: player == Player.X ? Colors.white : Colors.white,
              ),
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
        padding: const EdgeInsets.all(kBoardPadding),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
        ),
        itemCount: 9,
        itemBuilder: (context, index) => _buildCell(index),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final turnText =
        _gameOver
            ? 'Game over'
            : widget.mode == Mode.twoPlayer
            ? 'Turn: ${_current == Player.X ? 'X' : 'O'}'
            : _isHumanTurn()
            ? 'Your turn (${widget.humanPlayer == Player.X ? 'X' : 'O'})'
            : 'AI thinking...';

    return Scaffold(
      extendBodyBehindAppBar:
          true, // so the flexibleSpace gradient shows behind status bar
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          // Use flexibleSpace to apply decoration (gradient + borderRadius + shadow)
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.primary.withValues(alpha: 0.95),
                  theme.colorScheme.secondary.withValues(alpha: 0.92),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(22),
                bottomRight: Radius.circular(22),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            padding: const EdgeInsets.only(
              top: 34,
            ), // leave space for status bar
            child: Align(
              alignment: Alignment.center,
              child: Text(
                'Play Game',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new_sharp,
              color: Colors.white,
            ),
            onPressed: _back,
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white),
              onPressed: _restart,
            ),
          ],
        ),
      ),

      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              kPlayBackgroundTop, // soft light grey-blue
              kPlayBackgroundBottom, // slightly deeper tone
            ],
          ),
        ),
        child: SafeArea(
          minimum: const EdgeInsets.all(kSafeAreaPadding),
          child: Column(
            children: [
              SizedBox(height: kToolbarHeight + 12),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.09),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 16,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      turnText,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (_thinking)
                      Row(
                        children: const [
                          _Dot(),
                          SizedBox(width: 4),
                          _Dot(delay: 150),
                          SizedBox(width: 4),
                          _Dot(delay: 300),
                        ],
                      ),
                  ],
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
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Ink(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            theme.colorScheme.primary,
                            theme.colorScheme.secondary,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: theme.colorScheme.primary.withValues(
                              alpha: 0.35,
                            ),
                            blurRadius: 14,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: ElevatedButton.icon(
                        onPressed: _restart,
                        icon: const Icon(
                          Icons.replay,
                          color: Colors.black,
                          size: 15,
                        ),
                        label: Text(
                          'Play Again',
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(
                            vertical: 14,
                            horizontal: 22,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              if (!_gameOver)
                InkWell(
                  onTap: _restart,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 20,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: Colors.white.withValues(alpha: 0.18),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.35),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.10),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.refresh,
                          size: 20,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Restart',
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              _legendRow(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _legendRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _legendTile('X', Colors.indigo, widget.humanPlayer == Player.X),
        _legendTile('O', Colors.deepOrange, widget.humanPlayer == Player.O),
      ],
    );
  }

  Widget _legendTile(String label, Color color, bool isUser) {
    // final bool isAI = widget.mode == Mode.vsAI && !isUser;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.16),
            color.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 1.4),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.20),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          // Symbol box
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              gradient: LinearGradient(
                colors: [
                  color.withValues(alpha: 0.35),
                  color.withValues(alpha: 0.15),
                ],
              ),
              border: Border.all(
                color: color.withValues(alpha: 0.5),
                width: 1.3,
              ),
            ),
            child: Center(
              child: Text(
                label,
                style: GoogleFonts.padauk(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          const SizedBox(width: 10),

          // Player Text + optional badge
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label == 'X' ? 'Player X' : 'Player O',
                style: GoogleFonts.padauk(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 4),

              // 'You' or 'AI' tag — only for VsAI mode
              if (widget.mode == Mode.vsAI)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),

                  child: Text(
                    isUser ? 'You' : 'AI',
                    style: GoogleFonts.padauk(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatefulWidget {
  final int delay;
  const _Dot({this.delay = 0});

  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;
  Timer? _startTimer;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _animation = Tween<double>(
      begin: 0.3,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    // Use a Timer so we can cancel it in dispose() if needed.
    _startTimer = Timer(Duration(milliseconds: widget.delay), () {
      if (!mounted) return;
      _controller.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _startTimer?.cancel();
    _controller.stop();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      child: Container(
        width: 6,
        height: 6,
        decoration: const BoxDecoration(
          color: Colors.black,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
