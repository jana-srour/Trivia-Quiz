import 'package:audioplayers/audioplayers.dart';

class SoundHelper {
  static final AudioPlayer _ambiencePlayer = AudioPlayer();

  // Play a sound effect from the assets, only if sound is enabled
  static Future<void> playEffect(
    String fileName, {
    required bool soundOn,
  }) async {
    if (!soundOn) return;

    final player = AudioPlayer();
    await player.setVolume(1.0);
    await player.play(AssetSource('sounds/$fileName'));
    player.onPlayerComplete.first.then((_) => player.dispose());
  }

  // Play a background track from the assets, with options for looping and sound control
  static Future<void> playTrack(
    String fileName, {
    required bool soundOn,
    bool loop = false,
  }) async {
    if (!soundOn) {
      await stopTrack();
      return;
    }

    await _ambiencePlayer.stop();
    await _ambiencePlayer.setVolume(1.0);
    await _ambiencePlayer.setReleaseMode(
      loop ? ReleaseMode.loop : ReleaseMode.release,
    );
    await _ambiencePlayer.play(AssetSource('sounds/$fileName'));
  }

  // Stop the currently playing background track
  static Future<void> stopTrack() async {
    await _ambiencePlayer.stop();
  }
}
