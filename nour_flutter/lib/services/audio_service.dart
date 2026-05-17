import 'package:audioplayers/audioplayers.dart';

class AudioService {
  static final AudioPlayer _player = AudioPlayer();

  static Future play(String path) async {
    await _player.stop();
    await _player.play(AssetSource(path));
  }

  static Future pause() async {
    await _player.pause();
  }

  static Future stop() async {
    await _player.stop();
  }
}