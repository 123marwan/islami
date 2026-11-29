import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class RadioService extends ChangeNotifier {
  RadioService._();
  static final RadioService instance = RadioService._();

  final AudioPlayer player = AudioPlayer();
  List<Map<String, String>> radios = [];
  int currentIndex = 0;
  bool isPlaying = false;
  bool isLoading = false;
  bool _loaded = false;

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    await player.setAudioContext(
      AudioContext(
        android: const AudioContextAndroid(
          isSpeakerphoneOn: false,
          stayAwake: true,
          contentType: AndroidContentType.music,
          usageType: AndroidUsageType.media,
          audioFocus: AndroidAudioFocus.gain,
        ),
        iOS: AudioContextIOS(
          category: AVAudioSessionCategory.playback,
        ),
      ),
    );
    player.onPlayerStateChanged.listen((s) {
      final playing = s == PlayerState.playing;
      if (isPlaying != playing) {
        isPlaying = playing;
        notifyListeners();
      }
    });
    await loadRadios();
    _loaded = true;
  }

  Future<void> loadRadios() async {
    try {
      final String data = await rootBundle.loadString('assets/radio/radio.json');
      final List<dynamic> jsonResult = json.decode(data);
      radios = jsonResult
          .map((e) => {
                'name': e['name'].toString(),
                'url': e['url'].toString(),
              })
          .toList();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> play() async {
    if (radios.isEmpty) await loadRadios();
    if (radios.isEmpty) return;
    try {
      isLoading = true;
      notifyListeners();
      await player.stop();
      await player.play(UrlSource(radios[currentIndex]['url']!));
      isLoading = false;
      isPlaying = true;
      notifyListeners();
    } catch (_) {
      isLoading = false;
      isPlaying = false;
      notifyListeners();
    }
  }

  Future<void> stop() async {
    await player.stop();
    isPlaying = false;
    notifyListeners();
  }

  Future<void> toggle() async {
    if (isPlaying) {
      await stop();
    } else {
      await play();
    }
  }

  Future<void> next() async {
    if (radios.isEmpty) return;
    currentIndex = (currentIndex + 1) % radios.length;
    notifyListeners();
    if (isPlaying || isLoading) await play();
  }

  Future<void> previous() async {
    if (radios.isEmpty) return;
    currentIndex = (currentIndex - 1 + radios.length) % radios.length;
    notifyListeners();
    if (isPlaying || isLoading) await play();
  }
}
