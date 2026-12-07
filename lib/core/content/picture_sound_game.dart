import 'activity_ids.dart';
import 'models/word.dart';
import 'sound_position.dart';

enum PictureSoundGame {
  startsWith(ActivityIds.startsWith, SoundPosition.start),
  endsWith(ActivityIds.endsWith, SoundPosition.end),
  contains(ActivityIds.contains, SoundPosition.inside);

  const PictureSoundGame(this.activityId, this.position);

  final String activityId;
  final SoundPosition position;

  bool matches(Word word, String sound) =>
      position.matches(word, sound) && position.isSpelled(word, sound);

  bool resembles(Word word, String sound) =>
      position.matches(word, sound) ||
      position.isSpelled(word, sound) ||
      position.isWritten(word, sound);

  String promptId(String sound) => position.promptId(sound);
}
