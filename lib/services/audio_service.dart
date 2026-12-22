import 'package:just_audio/just_audio.dart';
import '../models/radio_models.dart';

class AudioService {
  final AudioPlayer _player = AudioPlayer();

  bool get isPlaying => _player.playing;
  Stream<PlayerState> get playerStateStream => _player.playerStateStream;

  String? activeKind; // 'radio' | 'adhan' | 'dhikr'
  String? activeId;

  Future<void> playAsset(String kind, String id, String assetPath) async {
    if (activeKind == kind && activeId == id && _player.playing) {
      await stop();
      return;
    }
    activeKind = kind;
    activeId = id;
    await _player.stop();
    await _player.setAsset(assetPath);
    await _player.play();
  }

  Future<void> playRadio(RadioStation station) async {
    if (activeKind == 'radio' && activeId == station.id && _player.playing) {
      await stop();
      return;
    }
    activeKind = 'radio';
    activeId = station.id;
    await _player.stop();
    try {
      await _player.setUrl(station.streamUrl);
      await _player.play();
    } catch (_) {
      if (station.backupUrl.isNotEmpty) {
        await _player.setUrl(station.backupUrl);
        await _player.play();
      } else {
        rethrow;
      }
    }
  }

  Future<void> pause() => _player.pause();

  Future<void> stop() async {
    await _player.stop();
    activeKind = null;
    activeId = null;
  }

  Future<void> dispose() => _player.dispose();
}
