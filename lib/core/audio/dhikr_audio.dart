import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Playback of the owner's own recordings.
///
/// The app never synthesises speech: every sound it makes is a clip cut from
/// his one recording, shipped in `assets/audio/`.
abstract interface class DhikrAudio {
  /// Loads a clip ahead of the first tap so the first phrase is not late.
  Future<void> warm(String assetPath);

  /// Plays the clip for the dhikr being counted, restarting it if a tap lands
  /// mid-phrase. The web build does the same with a short fade.
  Future<void> speak(String assetPath);

  /// The bell at the end of a round.
  Future<void> chime(String assetPath);

  Future<void> stopVoice();

  Future<void> dispose();
}

/// Real playback, two players: one for the voice, one for the bell, so a tap
/// never cuts the chime and the chime never delays a tap.
final class RecordedDhikrAudio implements DhikrAudio {
  RecordedDhikrAudio();

  final AudioPlayer _voice = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
  final AudioPlayer _bell = AudioPlayer()..setReleaseMode(ReleaseMode.stop);

  String? _loaded;

  @override
  Future<void> warm(String assetPath) => _load(assetPath);

  @override
  Future<void> speak(String assetPath) async {
    try {
      await _load(assetPath);
      await _voice.stop();
      await _voice.resume();
    } catch (error) {
      debugPrint('sebha: could not play $assetPath ($error)');
    }
  }

  @override
  Future<void> chime(String assetPath) async {
    try {
      await _bell.stop();
      await _bell.play(_source(assetPath), volume: 0.8);
    } catch (error) {
      debugPrint('sebha: could not play the bell ($error)');
    }
  }

  @override
  Future<void> stopVoice() async {
    try {
      await _voice.stop();
    } catch (error) {
      debugPrint('sebha: could not stop playback ($error)');
    }
  }

  @override
  Future<void> dispose() async {
    await _voice.dispose();
    await _bell.dispose();
  }

  Future<void> _load(String assetPath) async {
    if (_loaded == assetPath) return;
    _loaded = assetPath;
    await _voice.setSource(_source(assetPath));
  }

  /// `AssetSource` adds the `assets/` prefix itself.
  Source _source(String assetPath) {
    const String prefix = 'assets/';
    return AssetSource(
      assetPath.startsWith(prefix) ? assetPath.substring(prefix.length) : assetPath,
    );
  }
}

/// Silence, for tests and for a device that cannot open the audio session.
final class SilentDhikrAudio implements DhikrAudio {
  const SilentDhikrAudio();

  @override
  Future<void> warm(String assetPath) async {}

  @override
  Future<void> speak(String assetPath) async {}

  @override
  Future<void> chime(String assetPath) async {}

  @override
  Future<void> stopVoice() async {}

  @override
  Future<void> dispose() async {}
}
