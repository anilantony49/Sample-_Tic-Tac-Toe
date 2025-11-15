import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tic_tac_toe/constants/costants.dart';
import 'package:tic_tac_toe/models/mode.dart';
import 'package:tic_tac_toe/models/player.dart';
import 'package:tic_tac_toe/models/scores.dart';
import 'package:tic_tac_toe/models/settings.dart';
import 'package:tic_tac_toe/screens/play_game_screen.dart';
import 'package:tic_tac_toe/screens/widgets/helper_widgets.dart';
import 'package:tic_tac_toe/services/score_services.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final settings = GameSettings();
  final scores = GameScores();
  final scoreService = ScoreService();
  // Mode _mode = Mode.vsAI;
  // Player _human = Player.X; // if VsAI, human symbol
  // bool _humanStarts = true;

  // int _humanWins = 0;
  // int _aiWins = 0;
  // int _ties = 0;

  @override
  void initState() {
    super.initState();
    _loadScores();
  }

  bool _isReloading = false;

  Future<void> _loadScores() async {
    setState(() => _isReloading = true);

    await Future.delayed(const Duration(milliseconds: 300));

    try {
      final loadedScores = await scoreService.loadScores();

      setState(() {
        scores.humanWins = loadedScores.humanWins;
        scores.aiWins = loadedScores.aiWins;
        scores.ties = loadedScores.ties;
      });
    } finally {
      if (mounted) {
        setState(() => _isReloading = false);
      }
    }
  }

  Future<void> _saveScores() async {
    await scoreService.saveScores(scores);
  }

  void _resetScores() async {
    setState(() {
      scores.humanWins = 0;
      scores.aiWins = 0;
      scores.ties = 0;
    });
    await _saveScores();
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
                  Theme.of(context).colorScheme.surface.withValues(alpha: 0.98),
                  Theme.of(context).colorScheme.surface.withValues(alpha: 0.90),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.20),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
              border: Border.all(color: Colors.black.withValues(alpha: 0.03)),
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
                        ).colorScheme.primary.withValues(alpha: 0.20),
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
                    ).textTheme.bodySmall?.color?.withValues(alpha: 0.85),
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
                          backgroundColor: Colors.grey.withValues(alpha: 0.25),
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
                              ).colorScheme.primary.withValues(alpha: 0.18),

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
                            backgroundColor: Colors.grey.withValues(
                              alpha: 0.25,
                            ),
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
          backgroundColor: Colors.grey.withValues(alpha: 0.35),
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
            (_) => PlayGameScreen(
              mode: settings.mode,
              humanPlayer: settings.human,
              humanStarts: settings.humanStarts,
              onResult: (result) {
                // result: 'human', 'ai', 'tie', 'player1', 'player2'
                setState(() {
                  if (result == 'human') scores.humanWins++;
                  if (result == 'ai') scores.aiWins++;
                  if (result == 'tie') scores.ties++;
                  if (result == 'player1') {
                    scores.humanWins++; // treat player1 as human for scoreboard
                  }
                  if (result == 'player2') {
                    scores.aiWins++; // treat player2 as ai for scoreboard
                  }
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
    final actionsRow = buildActionsRow(
      onReload: _loadScores,
      onReset: _showConfirmResetDialog,
      isLoading: _isReloading,
    );
    // final size = MediaQuery.of(context).size;

    // Widget modeChip(
    //   String label,
    //   bool selected,
    //   VoidCallback onTap, {
    //   IconData? icon,
    // }) {
    //   return AnimatedContainer(
    //     duration: const Duration(milliseconds: 220),
    //     curve: Curves.easeOut,
    //     padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
    //     decoration: BoxDecoration(
    //       color:
    //           selected
    //               ? theme.colorScheme.primary.withValues(alpha: 0.12)
    //               : Colors.white.withValues(alpha: 0.06),
    //       borderRadius: BorderRadius.circular(12),
    //       border: Border.all(
    //         color:
    //             selected
    //                 ? theme.colorScheme.primary
    //                 : Colors.white.withValues(alpha: 0.08),
    //         width: selected ? 1.6 : 1,
    //       ),
    //       boxShadow:
    //           selected
    //               ? [
    //                 BoxShadow(
    //                   color: theme.colorScheme.primary.withValues(alpha: 0.12),
    //                   blurRadius: 10,
    //                   offset: const Offset(0, 6),
    //                 ),
    //               ]
    //               : null,
    //     ),
    //     child: InkWell(
    //       onTap: onTap,
    //       borderRadius: BorderRadius.circular(12),
    //       child: Row(
    //         mainAxisSize: MainAxisSize.min,
    //         children: [
    //           if (icon != null) ...[
    //             Icon(
    //               icon,
    //               size: 18,
    //               color:
    //                   selected
    //                       ? theme.colorScheme.primary
    //                       : theme.textTheme.bodyMedium!.color,
    //             ),
    //             const SizedBox(width: 6),
    //           ],
    //           Text(
    //             label,
    //             style: TextStyle(
    //               fontWeight: FontWeight.w600,
    //               color: selected ? theme.colorScheme.primary : null,
    //             ),
    //           ),
    //         ],
    //       ),
    //     ),
    //   );
    // }

    // Top card with mode & controls
    final topCard = Container(
      // height: 400,
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.20),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.28),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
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
                        color: theme.textTheme.bodyMedium?.color?.withValues(
                          alpha: 0.85,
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
                      color: theme.colorScheme.primary.withValues(alpha: 0.18),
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
                context,
                'Vs AI',
                settings.mode == Mode.vsAI,

                () => setState(() => settings.mode = Mode.vsAI),
                icon: Icons.smart_toy,
              ),
              const SizedBox(width: 8),
              modeChip(
                context,
                '2 Player',
                settings.mode == Mode.twoPlayer,
                () => setState(() => settings.mode = Mode.twoPlayer),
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
                        theme.colorScheme.primary.withValues(alpha: 0.95),
                        theme.colorScheme.secondary.withValues(alpha: 0.92),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: theme.colorScheme.primary.withValues(
                          alpha: 0.35,
                        ),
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
            ],
          ),
          const SizedBox(height: 12),
          if (settings.mode == Mode.vsAI)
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
                  context,
                  'X',
                  settings.human == Player.X,

                  () => setState(() => settings.human = Player.X),
                ),
                const SizedBox(width: 8),
                modeChip(
                  context,
                  'O',
                  settings.human == Player.O,

                  () => setState(() => settings.human = Player.O),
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
                  onTap:
                      () => setState(
                        () => settings.humanStarts = !settings.humanStarts,
                      ),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 70,
                    height: 32,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(
                        colors:
                            settings.humanStarts
                                ? [
                                  theme.colorScheme.primary.withValues(
                                    alpha: 0.7,
                                  ),
                                  theme.colorScheme.secondary.withValues(
                                    alpha: 0.7,
                                  ),
                                ]
                                : [
                                  Colors.white.withValues(alpha: 0.18),
                                  Colors.white.withValues(alpha: 0.08),
                                ],
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.35),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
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
                              settings.humanStarts
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color:
                                  settings.humanStarts
                                      ? Colors.white
                                      : Colors.white.withValues(alpha: 0.5),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.20),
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
    // Widget scoreCard(String title, int value, Color color) {
    //   final percent =
    //       (value == 0 && scores.humanWins + scores.aiWins + scores.ties == 0)
    //           ? 0.0
    //           : (value /
    //               max(1, (scores.humanWins + scores.aiWins + scores.ties)));
    //   return Expanded(
    //     child: Container(
    //       margin: const EdgeInsets.symmetric(horizontal: 6),
    //       padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
    //       decoration: BoxDecoration(
    //         color: Colors.white.withValues(alpha: 0.16),
    //         borderRadius: BorderRadius.circular(14),
    //         boxShadow: [
    //           BoxShadow(
    //             color: Colors.black.withValues(alpha: 0.04),
    //             blurRadius: 10,
    //             offset: const Offset(0, 6),
    //           ),
    //         ],
    //       ),
    //       child: Column(
    //         children: [
    //           Stack(
    //             alignment: Alignment.center,
    //             children: [
    //               SizedBox(
    //                 width: 56,
    //                 height: 56,
    //                 child: CircularProgressIndicator(
    //                   value: percent,
    //                   strokeWidth: 6,
    //                   backgroundColor: color.withValues(alpha: 0.12),
    //                   valueColor: AlwaysStoppedAnimation<Color>(color),
    //                 ),
    //               ),
    //               Text(
    //                 value.toString(),
    //                 style: const TextStyle(
    //                   fontWeight: FontWeight.w800,
    //                   fontSize: 16,
    //                 ),
    //               ),
    //             ],
    //           ),
    //           const SizedBox(height: 8),
    //           Text(
    //             title,
    //             style: GoogleFonts.poppins(
    //               fontSize: 12,
    //               fontWeight: FontWeight.w600,
    //             ),
    //             textAlign: TextAlign.center,
    //           ),
    //         ],
    //       ),
    //     ),
    //   );
    // }

    // Footer action buttons
    // final actionsRow = Row(
    //   mainAxisAlignment: MainAxisAlignment.center,
    //   children: [
    //     capsuleButton(
    //       label: "Reload",
    //       icon: Icons.refresh,
    //       onTap: _loadScores,
    //       isLoading: _isReloading,
    //     ),
    //     const SizedBox(width: 12),
    //     capsuleButton(
    //       label: "Reset",
    //       icon: Icons.delete_outline,
    //       onTap: _showConfirmResetDialog,
    //     ),
    //   ],
    // );

    return Scaffold(
      // Transparent appBar with subtle blur + gradient
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kAppBarHeight),
        child: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.primary.withValues(alpha: 0.95),
                  theme.colorScheme.secondary.withValues(alpha: 0.92),
                ],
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
                                  Colors.white.withValues(alpha: 0.95),
                                  Colors.white.withValues(alpha: 0.80),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.15),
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
                                  style: GoogleFonts.poppins(),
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
            colors: [kBackgroundGradientTop, kBackgroundGradientBottom],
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
                  scoreCard('You / Player 1', scores.humanWins, Colors.green),
                  scoreCard('AI / Player 2', scores.aiWins, Colors.red),
                  scoreCard('Ties', scores.ties, Colors.blueGrey),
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

// Widget _capsuleButton({
//   required String label,
//   required IconData icon,
//   required VoidCallback onTap,
//   // required List<Color> gradient,
//   bool isLoading = false,
// }) {
//   return InkWell(
//     onTap: isLoading ? null : onTap,
//     borderRadius: BorderRadius.circular(10),
//     child: Container(
//       padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
//       decoration: BoxDecoration(
//         shape: BoxShape.rectangle,
//         gradient: LinearGradient(
//           colors: [
//             kCapsuleGradientStart.withValues(alpha: 0.8), // <-- replaced
//             kCapsuleGradientEnd.withValues(alpha: 0.7),
//           ],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.circular(10),
//         boxShadow: [
//           BoxShadow(
//             color: kCapsuleGradientStart.withValues(alpha: 0.35),
//             blurRadius: 14,
//             offset: const Offset(0, 6),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           if (isLoading) ...[
//             const SizedBox(
//               width: 18,
//               height: 18,
//               child: CupertinoActivityIndicator(radius: 9, color: Colors.white),
//             ),
//           ] else ...[
//             Icon(icon, size: 18, color: Colors.white),
//           ],
//           const SizedBox(width: 8),
//           Text(
//             label,
//             style: GoogleFonts.padauk(
//               fontSize: 15,
//               fontWeight: FontWeight.w600,
//               color: Colors.white,
//             ),
//           ),
//         ],
//       ),
//     ),
//   );
// }
