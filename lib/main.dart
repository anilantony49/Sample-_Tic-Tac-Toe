import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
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
      title: 'Tic-Tac-Toe',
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

  bool _isReloading = false;

  // Future<void> _loadScores() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   setState(() {
  //     _humanWins = prefs.getInt('humanWins') ?? 0;
  //     _aiWins = prefs.getInt('aiWins') ?? 0;
  //     _ties = prefs.getInt('ties') ?? 0;
  //   });
  // }

  Future<void> _loadScores() async {
    setState(() => _isReloading = true);

    await Future.delayed(const Duration(milliseconds: 300)); // <-- important!

    try {
      final prefs = await SharedPreferences.getInstance();

      setState(() {
        _humanWins = prefs.getInt('humanWins') ?? 0;
        _aiWins = prefs.getInt('aiWins') ?? 0;
        _ties = prefs.getInt('ties') ?? 0;
      });
    } finally {
      if (mounted) {
        setState(() => _isReloading = false);
      }
    }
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

  Future<void> _showConfirmResetDialog() async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 24,
          ),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.surface.withOpacity(0.98),
                  Theme.of(context).colorScheme.surface.withOpacity(0.90),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.20),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
              border: Border.all(color: Colors.black.withOpacity(0.03)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon header
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        Theme.of(context).colorScheme.primary,
                        Theme.of(context).colorScheme.secondary,
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Theme.of(
                          context,
                        ).colorScheme.primary.withOpacity(0.20),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.delete_forever,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // Title
                Text(
                  'Reset scores?',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
                ),

                const SizedBox(height: 8),

                // Description
                Text(
                  'This will clear all saved scores (wins & ties). This action cannot be undone.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: Theme.of(
                      context,
                    ).textTheme.bodySmall?.color?.withOpacity(0.85),
                  ),
                ),

                const SizedBox(height: 18),

                // Buttons row
                Row(
                  children: [
                    // Cancel
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey.withOpacity(0.25),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Text(
                          'Cancel',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Confirm
                    Expanded(
                      child: Ink(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Theme.of(context).colorScheme.primary,
                              Theme.of(context).colorScheme.secondary,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Theme.of(
                                context,
                              ).colorScheme.primary.withOpacity(0.18),
                              blurRadius: 10,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: () {
                            _resetScores();
                            Navigator.of(context).pop(false);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey.withOpacity(0.25),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: Text(
                            'Confirm',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    // If the user confirmed, call the reset method
    if (confirmed == false) {
      // _showConfirmResetDialog();
      // optional: show a small snackbar to confirm action
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          elevation: 0,
          backgroundColor: Colors.grey.withOpacity(0.35),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.only(bottom: 34, left: 24, right: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          content: Text(
            'Scores reset',
            style: GoogleFonts.poppins(
              color: Colors.black87,
              fontWeight: FontWeight.w600,
            ),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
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
                    Text(
                      'Classic game • play vs AI or local 2-player',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: theme.textTheme.bodyMedium?.color?.withOpacity(
                          0.85,
                        ),
                      ),
                    ),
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
              Text(
                'Mode:',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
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
              InkWell(
                onTap: _openGame,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    shape: BoxShape.rectangle,
                    gradient: LinearGradient(
                      colors: [
                        theme.colorScheme.primary.withOpacity(0.95),
                        theme.colorScheme.secondary.withOpacity(0.92),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: theme.colorScheme.primary.withOpacity(0.35),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.play_arrow, size: 16, color: Colors.white),
                      const SizedBox(width: 8),
                      Text(
                        'Play',
                        style: GoogleFonts.padauk(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Ink(
              //   decoration: BoxDecoration(
              //     gradient: LinearGradient(
              //       colors: [
              //         theme.colorScheme.primary,
              //         theme.colorScheme.secondary,
              //       ],
              //     ),
              //     borderRadius: BorderRadius.circular(14),
              //   ),
              //   child: ElevatedButton.icon(
              //     onPressed: _openGame,
              //     icon: const Icon(Icons.play_arrow, size: 16),
              //     label: Text(
              //       'Play',
              //       style: GoogleFonts.padauk(
              //         fontSize: 16,
              //         fontWeight: FontWeight.w800,
              //       ),
              //     ),
              //     style: ElevatedButton.styleFrom(
              //       backgroundColor: Colors.grey.shade900.withOpacity(
              //         0.2,
              //       ), // to show gradient
              //       elevation: 0,
              //       shadowColor: Colors.transparent,
              //       shape: RoundedRectangleBorder(
              //         borderRadius: BorderRadius.circular(14),
              //       ),

              //       padding: const EdgeInsets.symmetric(
              //         vertical: 12,
              //         horizontal: 16,
              //       ),
              //     ),
              //   ),
              // ),
            ],
          ),
          const SizedBox(height: 12),
          if (_mode == Mode.vsAI)
            Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text(
                  'Symbol:',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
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
                Text(
                  'You start:',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => setState(() => _humanStarts = !_humanStarts),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 70,
                    height: 32,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(
                        colors:
                            _humanStarts
                                ? [
                                  theme.colorScheme.primary.withOpacity(0.7),
                                  theme.colorScheme.secondary.withOpacity(0.7),
                                ]
                                : [
                                  Colors.white.withOpacity(0.18),
                                  Colors.white.withOpacity(0.08),
                                ],
                      ),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.35),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Sliding circle
                        AnimatedAlign(
                          duration: const Duration(milliseconds: 250),
                          alignment:
                              _humanStarts
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color:
                                  _humanStarts
                                      ? Colors.white
                                      : Colors.white.withOpacity(0.5),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.20),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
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
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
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
        _capsuleButton(
          label: "Reload",
          icon: Icons.refresh,
          onTap: _loadScores,
          isLoading: _isReloading,
          gradient: [
            const Color.fromARGB(255, 6, 23, 116).withOpacity(0.8),
            const Color.fromARGB(255, 133, 93, 235).withOpacity(0.7),
          ],
        ),
        const SizedBox(width: 12),
        _capsuleButton(
          label: "Reset",
          icon: Icons.delete_outline,
          onTap: _showConfirmResetDialog,
          gradient: [
            const Color.fromARGB(255, 6, 23, 116).withOpacity(0.8),
            const Color.fromARGB(255, 133, 93, 235).withOpacity(0.7),
          ],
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
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                    // style: theme.textTheme.titleLarge?.copyWith(
                    //   color: Colors.white,
                    //   fontWeight: FontWeight.w800,
                    // ),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      barrierDismissible: true,
                      builder: (context) {
                        return Dialog(
                          backgroundColor: Colors.transparent,
                          insetPadding: const EdgeInsets.all(20),
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              gradient: LinearGradient(
                                colors: [
                                  Colors.white.withOpacity(0.95),
                                  Colors.white.withOpacity(0.80),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.15),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Top Icon
                                Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      colors: [
                                        Theme.of(context).colorScheme.primary,
                                        Theme.of(context).colorScheme.secondary,
                                      ],
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.info,
                                    color: Colors.white,
                                    size: 32,
                                  ),
                                ),

                                const SizedBox(height: 16),

                                // Title
                                Text(
                                  'About This Game',
                                  style: GoogleFonts.podkova(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),

                                const SizedBox(height: 8),

                                // Description
                                Text(
                                  'A clean, modern Tic-Tac-Toe experience with smart AI and beautiful UI. Enjoy strategic gameplay anytime!',
                                  style: GoogleFonts.poppins(
                                    // fontSize: 20,
                                    // fontWeight: FontWeight.w800,
                                  ),
                                  textAlign: TextAlign.center,
                                ),

                                const SizedBox(height: 20),

                                // Close Button
                                ElevatedButton(
                                  onPressed: () => Navigator.pop(context),
                                  style: ElevatedButton.styleFrom(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                      horizontal: 20,
                                    ),
                                  ),
                                  child: Text(
                                    'Close',
                                    style: GoogleFonts.podkova(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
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
                  'Play your move—make it count.',
                  style: GoogleFonts.padauk(
                    fontSize: 15,
                    // fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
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

  Widget _buildCell(int index) {
    final player = _board[index];

    return GestureDetector(
      onTap: () => _handleTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),

          // 🎨 Background
          gradient:
              player == Player.none
                  ? LinearGradient(
                    colors: [
                      Colors.white.withOpacity(0.25),
                      Colors.white.withOpacity(0.10),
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

          // 🟦 Border
          border: Border.all(
            color:
                player == Player.none
                    ? Colors.white.withOpacity(0.30)
                    : Colors.white.withOpacity(0.65),
            width: 2,
          ),

          // 🔥 Shadow
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),

        // 🔤 Content
        child: Center(
          child: AnimatedScale(
            scale: player == Player.none ? 0.8 : 1.0,
            duration: const Duration(milliseconds: 250),
            child: Text(
              player == Player.none
                  ? '' // empty cell (background only)
                  : (player == Player.X ? 'X' : 'O'),
              style: TextStyle(
                fontSize: 46,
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
        padding: const EdgeInsets.all(16),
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
                  theme.colorScheme.primary.withOpacity(0.95),
                  theme.colorScheme.secondary.withOpacity(0.92),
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
                  color: Colors.black.withOpacity(0.12),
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
              Color.fromARGB(255, 87, 95, 115), // soft light grey-blue
              Color(0xFFE8ECF7), // slightly deeper tone
            ],
          ),
        ),
        child: SafeArea(
          minimum: const EdgeInsets.all(12),
          child: Column(
            children: [
              SizedBox(height: kToolbarHeight + 12),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.09),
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
                            color: theme.colorScheme.primary.withOpacity(0.35),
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
                          // backgroundColor: const Color.fromARGB(0, 46, 157, 24),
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
                      color: Colors.white.withOpacity(0.18),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.35),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.10),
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
                          // style: GoogleFonts.poppins(
                          //   color: Colors.white,
                          //   fontWeight: FontWeight.w600,
                          // ),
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
          colors: [color.withOpacity(0.16), color.withOpacity(0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: color.withOpacity(0.4), width: 1.4),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.20),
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
                colors: [color.withOpacity(0.35), color.withOpacity(0.15)],
              ),
              border: Border.all(color: color.withOpacity(0.5), width: 1.3),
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
                  // decoration: BoxDecoration(
                  //   color:
                  //       isUser
                  //           ? Colors.red.withOpacity(0.75)
                  //           : Colors.indigo.withOpacity(0.75),
                  //   borderRadius: BorderRadius.circular(12),
                  // ),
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

Widget _capsuleButton({
  required String label,
  required IconData icon,
  required VoidCallback onTap,
  required List<Color> gradient,
  bool isLoading = false,
}) {
  return InkWell(
    onTap: isLoading ? null : onTap,
    borderRadius: BorderRadius.circular(10),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        shape: BoxShape.rectangle,
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: gradient.first.withOpacity(0.35),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          if (isLoading) ...[
            const SizedBox(
              width: 18,
              height: 18,
              child: CupertinoActivityIndicator(radius: 9, color: Colors.white),
            ),
          ] else ...[
            Icon(icon, size: 18, color: Colors.white),
          ],
          const SizedBox(width: 8),
          Text(
            label,
            style: GoogleFonts.padauk(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    ),
  );
}
