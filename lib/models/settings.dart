import 'mode.dart';
import 'player.dart';

class GameSettings {
  Mode mode;
  Player human;
  bool humanStarts;

  GameSettings({
    this.mode = Mode.vsAI,
    this.human = Player.X,
    this.humanStarts = true,
  });
}
