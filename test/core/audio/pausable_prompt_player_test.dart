import 'package:flutter_test/flutter_test.dart';
import 'package:lee_con_leo/core/audio/pausable_prompt_player.dart';
import 'package:lee_con_leo/core/audio/utterance.dart';

import '../../fakes/recording_prompt_player.dart';

void main() {
  late RecordingPromptPlayer inner;
  late PausablePromptPlayer player;
  late DateTime now;

  setUp(() {
    inner = RecordingPromptPlayer();
    now = DateTime(2026, 12, 6, 10);
    player = PausablePromptPlayer(inner, clock: () => now);
  });

  test('pausing holds the current phrase and keeps new ones quiet', () async {
    await player.pause();
    await player.say(Utterance.text('Toca la flecha de arriba.'));

    expect(inner.calls, [RecordingPromptPlayer.pauseCall]);
  });

  test('coming back within a minute continues the phrase where it was', () async {
    await player.pause();
    now = now.add(const Duration(seconds: 50));
    await player.resume();
    await player.say(Utterance.text('¡Muy bien!'));

    expect(inner.calls, [
      RecordingPromptPlayer.pauseCall,
      RecordingPromptPlayer.resumeCall,
      '¡Muy bien!',
    ]);
  });

  test('after more than a minute away the held phrase is dropped', () async {
    await player.pause();
    now = now.add(const Duration(minutes: 2));
    await player.resume();

    expect(inner.calls, [RecordingPromptPlayer.pauseCall, RecordingPromptPlayer.stopCall]);
    expect(player.isPaused, isFalse);
  });
}
