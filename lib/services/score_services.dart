import 'package:shared_preferences/shared_preferences.dart';
import 'package:tic_tac_toe/models/scores.dart';

class ScoreService {
  static const String _humanWinsKey = 'humanWins';
  static const String _aiWinsKey = 'aiWins';
  static const String _tiesKey = 'ties';

   /// Load saved scores
  Future<GameScores> loadScores() async {
    final prefs = await SharedPreferences.getInstance();

    final humanWins = prefs.getInt(_humanWinsKey) ?? 0;
    final aiWins = prefs.getInt(_aiWinsKey) ?? 0;
    final ties = prefs.getInt(_tiesKey) ?? 0;

    return GameScores(humanWins: humanWins, aiWins: aiWins, ties: ties);
  }

  /// Save scores
  Future<void> saveScores(GameScores scores) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt(_humanWinsKey, scores.humanWins);
    await prefs.setInt(_aiWinsKey, scores.aiWins);
    await prefs.setInt(_tiesKey, scores.ties);
  }

  /// Reset scores
  Future<void> resetScores() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_humanWinsKey);
    await prefs.remove(_aiWinsKey);
    await prefs.remove(_tiesKey);
  }
}
