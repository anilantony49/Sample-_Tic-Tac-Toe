import 'dart:math';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tic_tac_toe/constants/costants.dart';
import 'package:tic_tac_toe/models/scores.dart';

final scores = GameScores();

/// Reusable capsule button used in HomeScreen
Widget capsuleButton({
  required String label,
  required IconData icon,
  required VoidCallback onTap,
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
          colors: [
            kCapsuleGradientStart.withValues(alpha: 0.8),
            kCapsuleGradientEnd.withValues(alpha: 0.7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: kCapsuleGradientStart.withValues(alpha: 0.35),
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

/// modeChip extracted so it can be reused
Widget modeChip(
  BuildContext context,
  String label,
  bool selected,
  VoidCallback onTap, {
  IconData? icon,
}) {
  final theme = Theme.of(context);
  return AnimatedContainer(
    duration: const Duration(milliseconds: 220),
    curve: Curves.easeOut,
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
    decoration: BoxDecoration(
      color:
          selected
              ? theme.colorScheme.primary.withValues(alpha: 0.12)
              : Colors.white.withValues(alpha: 0.06),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color:
            selected
                ? theme.colorScheme.primary
                : Colors.white.withValues(alpha: 0.08),
        width: selected ? 1.6 : 1,
      ),
      boxShadow:
          selected
              ? [
                BoxShadow(
                  color: theme.colorScheme.primary.withValues(alpha: 0.12),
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

// /// scoreCard extracted — pass total for percentage calculation
// Widget scoreCard(
//   BuildContext context,
//   String title,
//   int value,
//   Color color, {
//   required int total,
// }) {
//   final percent = (value == 0 && total == 0) ? 0.0 : (value / max(1, total));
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

// Scoreboard with small animated rings
Widget scoreCard(String title, int value, Color color) {
  final percent =
      (value == 0 && scores.humanWins + scores.aiWins + scores.ties == 0)
          ? 0.0
          : (value / max(1, (scores.humanWins + scores.aiWins + scores.ties)));
  return Expanded(
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 6),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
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
                  backgroundColor: color.withValues(alpha: 0.12),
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

Widget buildActionsRow({
  required VoidCallback onReload,
  required VoidCallback onReset,
  required bool isLoading,
}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      capsuleButton(
        label: "Reload",
        icon: Icons.refresh,
        onTap: onReload,
        isLoading: isLoading,
      ),
      const SizedBox(width: 12),
      capsuleButton(label: "Reset", icon: Icons.delete_outline, onTap: onReset),
    ],
  );
}
