import 'dart:math';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:my_waifu_playground/presentation/providers/storage_provider.dart';

/// Kawaii sound effects for the game.
enum SoundEffect {
  tap, // soft button click
  place, // player places a piece
  aiPlace, // AI places a piece (heart ascending ♡)
  typingTick, // per-character typewriter tick
  win, // player wins
  lose, // player loses
  draw, // draw
  navigate, // screen transition / menu
  dialoguePop, // new dialogue line appears
}

class SoundService {
  static const int _sr = 44100; // sample rate

  final Map<SoundEffect, AudioPlayer> _players = {};
  final Map<SoundEffect, Uint8List> _cache = {};
  final SharedPreferences _prefs;

  bool enabled = true;

  SoundService(this._prefs) {
    enabled = _prefs.getBool('sound_enabled') ?? true;
    _buildCache();
    for (final effect in SoundEffect.values) {
      final p = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
      // Do not request audio focus for SFX — prevents stealing focus from BGM
      p.setAudioContext(
        AudioContext(
          android: AudioContextAndroid(audioFocus: AndroidAudioFocus.none),
        ),
      );
      _players[effect] = p;
    }
  }

  /// Toggle SFX on/off and persist the preference.
  void setEnabled(bool value) {
    enabled = value;
    _prefs.setBool('sound_enabled', value);
  }

  // ── Build all sounds once at startup ──────────────────────────────────────

  void _buildCache() {
    // tap – soft 880 Hz click, 55 ms
    _cache[SoundEffect.tap] = _sine(880, 55, decay: 0.82);

    // place – descending glide 340→230 Hz, 165 ms (soft plop)
    _cache[SoundEffect.place] = _glide(340, 230, 165, decay: 0.62, amp: 0.40);

    // aiPlace – ascending cute glide 520→760 Hz, 210 ms ♡
    _cache[SoundEffect.aiPlace] = _glide(
      520,
      760,
      210,
      attack: 0.08,
      decay: 0.52,
      amp: 0.36,
    );

    // typingTick – very short 1000 Hz click, 18 ms
    _cache[SoundEffect.typingTick] = _sine(1000, 18, decay: 0.95, amp: 0.22);

    // win – ascending arpeggio C5→E5→G5→C6
    _cache[SoundEffect.win] = _chime([
      523.0,
      659.0,
      784.0,
      1047.0,
    ], noteDurationMs: 115);

    // lose – descending G4→E4→C4
    _cache[SoundEffect.lose] = _chime(
      [392.0, 330.0, 262.0],
      noteDurationMs: 130,
      amp: 0.28,
    );

    // draw – neutral 440 Hz, 200 ms, soft
    _cache[SoundEffect.draw] = _sine(
      440,
      200,
      attack: 0.12,
      decay: 0.32,
      amp: 0.30,
    );

    // navigate – quick ascending glide 620→900 Hz, 120 ms
    _cache[SoundEffect.navigate] = _glide(
      620,
      900,
      120,
      decay: 0.74,
      amp: 0.34,
    );

    // dialoguePop – quick bubble pop 780→1080 Hz, 85 ms
    _cache[SoundEffect.dialoguePop] = _glide(
      780,
      1080,
      85,
      attack: 0.02,
      decay: 0.88,
      amp: 0.36,
    );
  }

  // ── Public API ─────────────────────────────────────────────────────────────

  Future<void> play(SoundEffect effect) async {
    if (!enabled) return;
    final bytes = _cache[effect];
    if (bytes == null) return;
    final player = _players[effect];
    if (player == null) return;
    try {
      await player.stop();
      await player.play(BytesSource(bytes));
    } catch (_) {
      // Silently ignore audio errors (e.g. device muted)
    }
  }

  void dispose() {
    for (final p in _players.values) {
      p.dispose();
    }
  }

  // ── WAV synthesis helpers ──────────────────────────────────────────────────

  /// Pure sine tone with ADSR-style envelope.
  Uint8List _sine(
    double freq,
    int durationMs, {
    double attack = 0.02,
    double decay = 0.70,
    double amp = 0.42,
  }) {
    final n = (_sr * durationMs / 1000).round();
    final buf = Int16List(n);
    for (int i = 0; i < n; i++) {
      final t = i / _sr;
      final e = _env(i, n, attack, decay);
      buf[i] = (sin(2 * pi * freq * t) * amp * e * 32767).round().clamp(
        -32768,
        32767,
      );
    }
    return _wav(buf);
  }

  /// Frequency-glide sine (portamento) for cute ascending/descending tones.
  Uint8List _glide(
    double f0,
    double f1,
    int durationMs, {
    double attack = 0.05,
    double decay = 0.60,
    double amp = 0.42,
  }) {
    final n = (_sr * durationMs / 1000).round();
    final buf = Int16List(n);
    double phase = 0;
    for (int i = 0; i < n; i++) {
      final prog = i / n;
      final freq = f0 + (f1 - f0) * prog;
      phase += 2 * pi * freq / _sr;
      final e = _env(i, n, attack, decay);
      buf[i] = (sin(phase) * amp * e * 32767).round().clamp(-32768, 32767);
    }
    return _wav(buf);
  }

  /// Multi-note arpeggio chime (each note decays naturally).
  Uint8List _chime(
    List<double> freqs, {
    int noteDurationMs = 110,
    double amp = 0.34,
  }) {
    final noteN = (_sr * noteDurationMs / 1000).round();
    final totalN = noteN * freqs.length + (_sr * 80 ~/ 1000);
    final buf = Int16List(totalN);
    for (int ni = 0; ni < freqs.length; ni++) {
      final start = ni * noteN;
      final freq = freqs[ni];
      for (int i = 0; i < noteN && start + i < totalN; i++) {
        final t = i / _sr;
        final e = exp(-i / noteN * 5.5);
        final s = (sin(2 * pi * freq * t) * amp * e * 32767).round();
        buf[start + i] = (buf[start + i] + s).clamp(-32768, 32767);
      }
    }
    return _wav(buf);
  }

  /// Attack-decay envelope: linear ramp up then power-decay.
  double _env(int i, int n, double attackFrac, double decayPow) {
    final p = i / n;
    if (p < attackFrac) return p / attackFrac;
    final d = (p - attackFrac) / (1 - attackFrac);
    final v = 1.0 - pow(d, decayPow).toDouble();
    return v < 0 ? 0 : v;
  }

  /// Build a minimal 16-bit mono PCM WAV byte array.
  Uint8List _wav(Int16List samples) {
    final dataSize = samples.length * 2;
    final bd = ByteData(44 + dataSize);

    void str(int off, String s) {
      for (int i = 0; i < s.length; i++) {
        bd.setUint8(off + i, s.codeUnitAt(i));
      }
    }

    str(0, 'RIFF');
    bd.setUint32(4, 36 + dataSize, Endian.little);
    str(8, 'WAVE');
    str(12, 'fmt ');
    bd.setUint32(16, 16, Endian.little);
    bd.setUint16(20, 1, Endian.little); // PCM
    bd.setUint16(22, 1, Endian.little); // mono
    bd.setUint32(24, _sr, Endian.little);
    bd.setUint32(28, _sr * 2, Endian.little); // byteRate
    bd.setUint16(32, 2, Endian.little); // blockAlign
    bd.setUint16(34, 16, Endian.little); // bitsPerSample
    str(36, 'data');
    bd.setUint32(40, dataSize, Endian.little);
    for (int i = 0; i < samples.length; i++) {
      bd.setInt16(44 + i * 2, samples[i], Endian.little);
    }
    return bd.buffer.asUint8List();
  }
}

/// Global Riverpod provider. Disposed automatically when the app closes.
final soundProvider = Provider<SoundService>((ref) {
  final prefs = ref.read(sharedPrefsProvider);
  final service = SoundService(prefs);
  ref.onDispose(service.dispose);
  return service;
});

// ─────────────────────────────────────────────────────────────────────────────
// Background Music
// ─────────────────────────────────────────────────────────────────────────────

/// Plays background music continuously at low volume (~30%).
/// Shuffles all tracks, auto-advances when each ends, and pauses/resumes
/// automatically with the app lifecycle.
class MusicService with WidgetsBindingObserver {
  static const double _volume = 0.30;

  static const List<String> _allTracks = [
    'music/main_theme.mp3',
    'music/theme_1.mp3',
    'music/theme_2.mp3',
    'music/theme_3.mp3',
    'music/theme_4.mp3',
    'music/Pink Satin.mp3',
    'music/Soft Plush.mp3',
    'music/Velvet Petals.mp3',
    'music/Aroma de Caramelo Sensual.mp3',
    'music/Dulce Intimidad Kawaii (Instrumental).mp3',
    'music/Dulce Seducción Kawaii (Versión 1).mp3',
    'music/Dulce Seducción Kawaii (Versión 2).mp3',
    'music/Suspiros de Seda (Instrumental).mp3',
  ];

  final AudioPlayer _player = AudioPlayer();
  final List<String> _queue = List.from(_allTracks);
  final SharedPreferences _prefs;
  int _index = 0;
  bool _enabled = true;
  int _consecutiveFails = 0;

  MusicService(this._prefs) {
    _enabled = _prefs.getBool('music_enabled') ?? true;
    _queue.shuffle(Random());
    _player.setReleaseMode(ReleaseMode.stop);
    // Request music-appropriate audio focus so BGM holds its focus
    _player.setAudioContext(
      AudioContext(
        android: AudioContextAndroid(
          audioFocus: AndroidAudioFocus.gain,
          contentType: AndroidContentType.music,
          usageType: AndroidUsageType.media,
        ),
      ),
    );
    _player.onPlayerComplete.listen((_) => _playNext());
    WidgetsBinding.instance.addObserver(this);
    // Defer until after the first frame so audioplayers plugin is fully ready
    WidgetsBinding.instance.addPostFrameCallback((_) => _playCurrentTrack());
  }

  bool get enabled => _enabled;

  /// Toggle background music on/off at runtime and persist the preference.
  void setEnabled(bool value) {
    _enabled = value;
    _prefs.setBool('music_enabled', value);
    if (!value) {
      _player.pause();
    } else {
      if (_player.state == PlayerState.paused) {
        _player.resume();
      } else {
        _playCurrentTrack();
      }
    }
  }

  void _playCurrentTrack() async {
    if (!_enabled) return;
    if (_consecutiveFails >= _queue.length) return; // all tracks failed, stop
    try {
      await _player.setVolume(_volume);
      await _player.play(AssetSource(_queue[_index]));
      _consecutiveFails = 0;
    } catch (_) {
      _consecutiveFails++;
      _playNext();
    }
  }

  void _playNext() {
    _index = (_index + 1) % _queue.length;
    // Re-shuffle after completing a full cycle
    if (_index == 0) _queue.shuffle(Random());
    _playCurrentTrack();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
        _player.pause();
        break;
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        // Do NOT pause on inactive/hidden — these fire during in-app navigation
        // transitions on Android and would silence BGM between screens.
        break;
      case AppLifecycleState.resumed:
        if (_enabled) _player.resume();
        break;
      case AppLifecycleState.detached:
        break;
    }
  }

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _player.dispose();
  }
}

/// Global Riverpod provider for background music.
final musicProvider = Provider<MusicService>((ref) {
  final prefs = ref.read(sharedPrefsProvider);
  final service = MusicService(prefs);
  ref.onDispose(service.dispose);
  return service;
});
