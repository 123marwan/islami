import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

import '../../core/constants/quran_data.dart';

class AudioQuranTab extends StatefulWidget {
  const AudioQuranTab({super.key});

  @override
  State<AudioQuranTab> createState() => _AudioQuranTabState();
}

class _AudioQuranTabState extends State<AudioQuranTab> {
  final AudioPlayer _player = AudioPlayer();
  List<Map<String, dynamic>> _reciters = [];
  Map<String, dynamic>? _selectedReciter;
  bool _loadingReciters = true;
  int? _playingSurah;
  bool _isPlaying = false;
  bool _playAll = false;
  int _playAllIndex = 0;

  @override
  void initState() {
    super.initState();
    _fetchReciters();
    _player.onPlayerComplete.listen((_) {
      if (!mounted) return;
      if (_playAll) {
        _playAllIndex++;
        if (_playAllIndex < 114) {
          _playSurah(_playAllIndex + 1, fromPlayAll: true);
        } else {
          setState(() { _isPlaying = false; _playAll = false; _playingSurah = null; });
        }
      } else {
        setState(() { _isPlaying = false; _playingSurah = null; });
      }
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _fetchReciters() async {
    setState(() => _loadingReciters = true);
    try {
      final uri = Uri.parse('https://www.mp3quran.net/api/v3/reciters?language=ar');
      final res = await http.get(uri).timeout(const Duration(seconds: 12));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final list = (data['reciters'] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .where((r) => (r['moshaf'] as List?)?.isNotEmpty == true)
            .take(60)
            .toList();
        setState(() {
          _reciters = list;
          _selectedReciter = list.isNotEmpty ? list.first : null;
        });
      }
    } catch (_) {
      // fallback reciters (server patterns)
      setState(() {
        _reciters = [
          {'id': 1, 'name': 'مشاري العفاسي', 'moshaf': [{'server': 'https://server8.mp3quran.net/afs/', 'surah_list': '1,2,3,4,5'}]},
          {'id': 2, 'name': 'عبد الباسط عبد الصمد', 'moshaf': [{'server': 'https://server7.mp3quran.net/basit/', 'surah_list': '1,2,3,4,5'}]},
          {'id': 3, 'name': 'محمود خليل الحصري', 'moshaf': [{'server': 'https://server13.mp3quran.net/husr/', 'surah_list': '1,2,3,4,5'}]},
        ];
        _selectedReciter = _reciters.first;
      });
    } finally {
      if (mounted) setState(() => _loadingReciters = false);
    }
  }

  String? _serverForSelected() {
    final m = _selectedReciter?['moshaf'];
    if (m is List && m.isNotEmpty && m.first is Map) {
      final server = (m.first as Map)['server']?.toString();
      return server;
    }
    return null;
  }

  Future<void> _playSurah(int surahNumber, {bool fromPlayAll = false}) async {
    final server = _serverForSelected();
    if (server == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اختر قارئاً أولاً')));
      return;
    }
    final url = '$server${surahNumber.toString().padLeft(3, '0')}.mp3';
    try {
      await _player.stop();
      await _player.play(UrlSource(url));
      setState(() {
        _playingSurah = surahNumber;
        _isPlaying = true;
        if (fromPlayAll) {
          _playAllIndex = surahNumber - 1;
        } else {
          _playAll = false;
        }
      });
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر تشغيل السورة')));
    }
  }

  Future<void> _togglePlayAll() async {
    if (_isPlaying && _playAll) {
      await _player.pause();
      setState(() => _isPlaying = false);
      return;
    }
    _playAll = true;
    _playAllIndex = 0;
    await _playSurah(1, fromPlayAll: true);
  }

  Future<void> _toggleCurrent() async {
    if (_isPlaying) {
      await _player.pause();
      setState(() => _isPlaying = false);
    } else if (_playingSurah != null) {
      await _player.resume();
      setState(() => _isPlaying = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Text('تلاوة القرآن', style: GoogleFonts.elMessiri(fontSize: 26, fontWeight: FontWeight.bold, color: const Color(0xffB7935F))),
                  const SizedBox(height: 8),
                  if (_loadingReciters)
                    const LinearProgressIndicator()
                  else
                    DropdownButtonFormField<Map<String, dynamic>>(
                      initialValue: _selectedReciter,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'اختر القارئ/الشيخ', border: OutlineInputBorder()),
                      items: _reciters.map((r) => DropdownMenuItem(
                        value: r,
                        child: Text(r['name']?.toString() ?? 'قارئ', overflow: TextOverflow.ellipsis),
                      )).toList(),
                      onChanged: (v) => setState(() => _selectedReciter = v),
                    ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _loadingReciters ? null : _togglePlayAll,
                          icon: Icon(_isPlaying && _playAll ? Icons.pause : Icons.playlist_play),
                          label: Text(_isPlaying && _playAll ? 'إيقاف مؤقت (تشغيل الكل)' : 'تشغيل جميع السور'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (_playingSurah != null)
                        IconButton(onPressed: _toggleCurrent, icon: Icon(_isPlaying ? Icons.pause_circle : Icons.play_circle, size: 36, color: const Color(0xffB7935F))),
                    ],
                  ),
                  if (_playingSurah != null)
                    Text('يتم الآن: سورة ${QuranData.surahNames[_playingSurah! - 1]}', style: GoogleFonts.cairo(fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.separated(
                itemCount: 114,
                separatorBuilder: (context, i) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  final n = i + 1;
                  final selected = _playingSurah == n;
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: selected ? const Color(0xffB7935F) : const Color(0xffB7935F).withValues(alpha: 0.15),
                      child: Text('$n', style: TextStyle(color: selected ? Colors.white : const Color(0xffB7935F), fontWeight: FontWeight.bold)),
                    ),
                    title: Text('سورة ${QuranData.surahNames[i]}', style: GoogleFonts.amiri(fontSize: 20)),
                    subtitle: Text('اضغط للتشغيل بالقارئ المختار', style: GoogleFonts.cairo(fontSize: 12)),
                    trailing: IconButton(
                      icon: Icon(selected && _isPlaying ? Icons.pause : Icons.play_arrow, color: const Color(0xffB7935F)),
                      onPressed: () => selected && _isPlaying ? _toggleCurrent() : _playSurah(n),
                    ),
                    onTap: () => _playSurah(n),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
