import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Loops the bundled ringtone while a call is ringing.
///
/// Incoming calls use `assets/audio/ring.mp3`; outgoing calls use
/// `assets/audio/call_ringing_while_calling.mp3`.
class CallRingtoneService {
  AudioPlayer? _player;
  bool _playing = false;
  String? _asset;
  Timer? _guardTimer;
  StreamSubscription<void>? _completeSub;

  bool get isPlaying => _playing;

  Future<void> start({required bool outgoing}) async {
    if (_playing) return;
    _playing = true;
    final asset = outgoing
        ? 'audio/call_ringing_while_calling.mp3'
        : 'audio/ring.mp3';
    _asset = asset;
    try {
      final player = _player ??= AudioPlayer();
      await player.setReleaseMode(ReleaseMode.loop);
      await player.setVolume(1.0);
      await player.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            // Keep the call audio route untouched: WebRTC owns the voice
            // call route and speaker state while a call is in progress.
            isSpeakerphoneOn: false,
            stayAwake: true,
            contentType: AndroidContentType.sonification,
            usageType: AndroidUsageType.notificationRingtone,
            audioMode: AndroidAudioMode.normal,
            // Do not take audio focus: WebRTC owns it during call setup and
            // would otherwise pause the ringtone.
            audioFocus: AndroidAudioFocus.none,
          ),
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.playback,
            options: const {AVAudioSessionOptions.duckOthers},
          ),
        ),
      );
      await _completeSub?.cancel();
      _completeSub = player.onPlayerComplete.listen((_) async {
        if (!_playing || _asset == null) return;
        final p = _player;
        if (p == null) return;
        // With ReleaseMode.loop the native player restarts by itself. Only
        // replay if it actually stopped, otherwise restarting here would cut
        // every loop short.
        await Future<void>.delayed(const Duration(milliseconds: 300));
        if (!_playing || _asset == null || p.state == PlayerState.playing) {
          return;
        }
        try {
          await p.play(AssetSource(_asset!), volume: 1.0);
        } catch (_) {}
      });
      await player.play(AssetSource(asset), volume: 1.0);
      debugPrint('Ringtone started: $asset state=${player.state}');
      _guardTimer?.cancel();
      _guardTimer = Timer(const Duration(milliseconds: 1500), () async {
        if (!_playing || _asset != asset) return;
        final state = player.state;
        debugPrint('Ringtone guard: asset=$asset state=$state');
        if (state != PlayerState.playing) {
          try {
            await player.play(AssetSource(asset), volume: 1.0);
          } catch (_) {}
        }
      });
    } catch (e) {
      _playing = false;
      _asset = null;
      debugPrint('Ringtone start failed: $e');
    }
  }

  Future<void> stop() async {
    if (!_playing) return;
    _playing = false;
    _asset = null;
    _guardTimer?.cancel();
    _guardTimer = null;
    try {
      await _player?.stop();
    } catch (e) {
      debugPrint('Ringtone stop failed: $e');
    }
  }

  Future<void> dispose() async {
    await stop();
    await _completeSub?.cancel();
    _completeSub = null;
    _guardTimer?.cancel();
    _guardTimer = null;
    try {
      await _player?.dispose();
    } catch (_) {}
    _player = null;
  }
}
