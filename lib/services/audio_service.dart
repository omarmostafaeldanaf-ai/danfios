import 'package:just_audio/just_audio.dart';
import '../models/radio_models.dart';

class AudioService {
  final AudioPlayer _player = AudioPlayer();

  bool get isPlaying => _player.playing;
  Stream<PlayerState> get playerStateStream => _player.playerStateStream;
  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;

  String? activeKind; // 'radio' | 'adhan' | 'dhikr' | 'ayah' | 'surah'
  String? activeId;
  String? activeLabel;

  Future<void> playAsset(String kind, String id, String assetPath,
      {String? label}) async {
    if (activeKind == kind && activeId == id && _player.playing) {
      await stop();
      return;
    }
    activeKind = kind;
    activeId = id;
    activeLabel = label;
    await _player.stop();
    await _player.setAsset(assetPath);
    await _player.play();
  }

  Future<void> playFile(String kind, String id, String filePath,
      {String? label}) async {
    if (activeKind == kind && activeId == id && _player.playing) {
      await stop();
      return;
    }
    activeKind = kind;
    activeId = id;
    activeLabel = label;
    await _player.stop();
    await _player.setFilePath(filePath);
    await _player.play();
  }

  Future<void> playUrls(String kind, String id, List<String> urls,
      {String? label}) async {
    if (activeKind == kind && activeId == id && _player.playing) {
      await stop();
      return;
    }
    activeKind = kind;
    activeId = id;
    activeLabel = label;
    await _player.stop();
    Object? lastErr;
    for (final url in urls) {
      if (url.isEmpty) continue;
      try {
        await _player.setUrl(url).timeout(const Duration(seconds: 8));
        await _player.play();
        return;
      } catch (e) {
        lastErr = e;
      }
    }
    if (lastErr != null) throw lastErr;
  }

  Future<void> playRadio(RadioStation station) async {
    final urls = [
      station.streamUrl,
      if (station.backupUrl.isNotEmpty) station.backupUrl,
    ];
    await playUrls('radio', station.id, urls, label: station.nameAr);
  }

  Future<void> togglePlayPause() async {
    if (_player.playing) {
      await _player.pause();
    } else {
      await _player.play();
    }
  }

  Future<void> seek(Duration pos) => _player.seek(pos);

  Future<void> stop() async {
    await _player.stop();
    activeKind = null;
    activeId = null;
    activeLabel = null;
  }

  Future<void> dispose() => _player.dispose();
}
