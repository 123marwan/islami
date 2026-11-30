import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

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
    player.playerStateStream.listen((state) {
      final playing = state.playing;
      final loading = state.processingState == ProcessingState.loading ||
          state.processingState == ProcessingState.buffering;
      bool changed = false;
      if (isPlaying != playing) {
        isPlaying = playing;
        changed = true;
      }
      if (isLoading != loading) {
        isLoading = loading;
        changed = true;
      }
      if (changed) notifyListeners();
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
      final item = radios[currentIndex];
      await player.setAudioSource(AudioSource.uri(
        Uri.parse(item['url']!),
        tag: MediaItem(
          id: item['url']!,
          album: 'إذاعة القرآن الكريم',
          title: item['name'] ?? 'إذاعة القرآن الكريم',
          artUri: Uri.parse('https://cdn-icons-png.flaticon.com/512/3655/3655583.png'),
        ),
      ));
      await player.play();
      isLoading = false;
      isPlaying = player.playing;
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
    isLoading = false;
    notifyListeners();
  }

  Future<void> toggle() async {
    if (player.playing) {
      await player.pause();
      isPlaying = false;
      notifyListeners();
    } else {
      if (player.audioSource == null) {
        await play();
      } else {
        await player.play();
      }
    }
  }

  Future<void> next() async {
    if (radios.isEmpty) return;
    currentIndex = (currentIndex + 1) % radios.length;
    notifyListeners();
    await play();
  }

  Future<void> previous() async {
    if (radios.isEmpty) return;
    currentIndex = (currentIndex - 1 + radios.length) % radios.length;
    notifyListeners();
    await play();
  }
}
