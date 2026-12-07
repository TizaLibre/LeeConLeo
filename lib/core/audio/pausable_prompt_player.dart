import 'prompt_player.dart';
import 'utterance.dart';

class PausablePromptPlayer implements PromptPlayer {
  PausablePromptPlayer(this._player, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  static const resumeWindow = Duration(minutes: 1);

  final PromptPlayer _player;
  final DateTime Function() _clock;
  DateTime? _pausedAt;

  bool get isPaused => _pausedAt != null;

  @override
  Future<void> pause() async {
    if (isPaused) return;
    _pausedAt = _clock();
    await _player.pause();
  }

  @override
  Future<void> resume() async {
    final pausedAt = _pausedAt;
    if (pausedAt == null) return;
    _pausedAt = null;
    await (_clock().difference(pausedAt) > resumeWindow ? _player.stop() : _player.resume());
  }

  @override
  Future<void> say(Utterance utterance, {bool queued = false}) async {
    if (!isPaused) await _player.say(utterance, queued: queued);
  }

  @override
  Future<void> stop() => _player.stop();

  @override
  void resumeAfterUserGesture() {
    if (!isPaused) _player.resumeAfterUserGesture();
  }
}
