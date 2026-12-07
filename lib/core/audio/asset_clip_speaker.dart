import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import 'clip_speaker.dart';

class AssetClipSpeaker implements ClipSpeaker {
  AssetClipSpeaker({AudioPlayer? player, this.maxClipDuration = const Duration(seconds: 15)})
    : _player = player ?? AudioPlayer();

  static const assetFolder = 'audio';
  static const browserBlock = 'NotAllowedError';

  final AudioPlayer _player;
  final Duration maxClipDuration;
  Completer<void>? _ended;
  Timer? _watchdog;

  @override
  Future<ClipResult> play(String clip) async {
    final ended = Completer<void>();
    _ended = ended;
    final states = _player.onPlayerStateChanged.listen((state) {
      if (state == PlayerState.completed || state == PlayerState.stopped) _end(ended);
    });
    try {
      await _player.play(AssetSource('$assetFolder/$clip'));
      _arm();
      await ended.future;
      return ClipResult.played;
    } catch (error) {
      debugPrint('Clip failed: $clip ($error)');
      return error.toString().contains(browserBlock) ? ClipResult.blocked : ClipResult.failed;
    } finally {
      _watchdog?.cancel();
      await states.cancel();
    }
  }

  @override
  Future<void> pause() {
    _watchdog?.cancel();
    return _player.pause();
  }

  @override
  Future<void> resume() async {
    await _player.resume();
    _arm();
  }

  @override
  Future<void> stop() => _player.stop();

  void _arm() {
    _watchdog?.cancel();
    final ended = _ended;
    if (ended != null) _watchdog = Timer(maxClipDuration, () => _end(ended));
  }

  void _end(Completer<void> ended) {
    if (!ended.isCompleted) ended.complete();
  }
}
