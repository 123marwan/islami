import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

import '../core/constants/quran_data.dart';
import '../sura_model.dart';

class Suraquran extends StatefulWidget {
  static const String routeName = 'sura';
  const Suraquran({super.key});

  @override
  State<Suraquran> createState() => _SuraquranState();
}

class _SuraquranState extends State<Suraquran> {
  late final PageController _pageController;
  int _currentSurah = 1;
  bool _init = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_init) return;
    final model = ModalRoute.of(context)!.settings.arguments as SuraModel;
    _currentSurah = model.index.clamp(1, 114);
    _pageController = PageController(initialPage: _currentSurah - 1);
    _init = true;
  }

  @override
  void dispose() {
    if (_init) _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final title = 'سورة ${QuranData.surahNames[_currentSurah - 1]}';

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xffB7935F),
          centerTitle: true,
          title: Text(title, style: GoogleFonts.amiri(fontSize: 24, fontWeight: FontWeight.bold)),
        ),
        body: Container(
          color: isDark ? const Color(0xff141A2E) : const Color(0xffFFF8E7),
          child: PageView.builder(
            controller: _pageController,
            itemCount: 114,
            onPageChanged: (i) => setState(() => _currentSurah = i + 1),
            itemBuilder: (context, index) => SurahView(surahNumber: index + 1),
          ),
        ),
      ),
    );
  }
}

class SurahView extends StatefulWidget {
  final int surahNumber;
  const SurahView({super.key, required this.surahNumber});

  @override
  State<SurahView> createState() => _SurahViewState();
}

class _SurahViewState extends State<SurahView> with AutomaticKeepAliveClientMixin {
  late Future<List<String>> _future;

  @override
  void initState() {
    super.initState();
    _future = _loadAyahs(widget.surahNumber);
  }

  Future<List<String>> _loadAyahs(int surahNumber) async {
    final content = await rootBundle.loadString('assets/files/$surahNumber.txt');
    final lines = content
        .split(RegExp(r'\r?\n'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    return lines;
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final name = QuranData.surahNames[widget.surahNumber - 1];

    return FutureBuilder<List<String>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xffB7935F)));
        }
        if (snapshot.hasError) {
          return Center(child: Text('تعذر تحميل السورة', style: GoogleFonts.cairo()));
        }
        final ayahs = snapshot.data ?? [];
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text(
                'سورة $name',
                style: GoogleFonts.amiri(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xffB7935F),
                ),
              ),
            ),
            if (widget.surahNumber != 1 && widget.surahNumber != 9)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ',
                  style: GoogleFonts.amiri(fontSize: 24, color: isDark ? Colors.white : Colors.black87),
                ),
              ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xff1E2746) : const Color(0xffFFFBF0),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xffB7935F).withValues(alpha: 0.6)),
                  ),
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: SelectableText.rich(
                      TextSpan(
                        children: [
                          for (int i = 0; i < ayahs.length; i++) ...[
                            TextSpan(
                              text: ayahs[i],
                              style: GoogleFonts.amiri(
                                fontSize: 26,
                                height: 2.1,
                                color: isDark ? Colors.white : const Color(0xff1F1F1F),
                              ),
                              recognizer: null,
                            ),
                            WidgetSpan(
                              alignment: PlaceholderAlignment.middle,
                              child: GestureDetector(
                                onTap: () => _openAyahSheet(context, widget.surahNumber, i + 1, ayahs[i]),
                                child: Container(
                                  margin: const EdgeInsets.symmetric(horizontal: 6),
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xffB7935F).withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: const Color(0xffB7935F)),
                                  ),
                                  child: Text(
                                    '${i + 1}',
                                    style: GoogleFonts.cairo(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xffB7935F),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const TextSpan(text: ' '),
                          ]
                        ],
                      ),
                      textAlign: TextAlign.justify,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                'اسحب يميناً/يساراً للتنقل بين السور • اضغط على رقم الآية للتفسير',
                style: GoogleFonts.cairo(fontSize: 12, color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        );
      },
    );
  }

  void _openAyahSheet(BuildContext context, int surah, int ayah, String text) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => TafseerSheet(surah: surah, ayah: ayah, ayahText: text),
    );
  }
}

class TafseerSheet extends StatefulWidget {
  final int surah;
  final int ayah;
  final String ayahText;
  const TafseerSheet({super.key, required this.surah, required this.ayah, required this.ayahText});

  @override
  State<TafseerSheet> createState() => _TafseerSheetState();
}

class _TafseerSheetState extends State<TafseerSheet> {
  late Future<String> _tafseerFuture;
  bool _wordMode = false;
  late Future<List<dynamic>> _wordsFuture;

  @override
  void initState() {
    super.initState();
    _tafseerFuture = fetchAyahTafseer(widget.surah, widget.ayah);
    _wordsFuture = fetchWordByWord(widget.surah, widget.ayah);
  }

  static Future<String> fetchAyahTafseer(int surah, int ayah) async {
    try {
      final uri = Uri.parse('https://api.alquran.cloud/v1/ayah/$surah:$ayah/ar.muyassar');
      final res = await http.get(uri).timeout(const Duration(seconds: 12));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final text = (data['data']?['text'] ?? '').toString().trim();
        if (text.isNotEmpty) return text;
      }
    } catch (_) {}
    return 'تعذر تحميل التفسير حالياً. تأكد من الاتصال بالإنترنت وحاول مرة أخرى.';
  }

  static Future<List<dynamic>> fetchWordByWord(int surah, int ayah) async {
    try {
      // Quran.com API v4 word-by-word (translation) - قد يتغير حسب التوفر
      final uri = Uri.parse('https://api.quran.com/api/v4/verses/by_key/$surah:$ayah?language=ar&words=true&word_fields=text_uthmani,translation&translations=131');
      final res = await http.get(uri).timeout(const Duration(seconds: 12));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final words = data['verse']?['words'] as List<dynamic>?;
        return words ?? [];
      }
    } catch (_) {}
    return [];
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, controller) => Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          controller: controller,
          children: [
            Center(
              child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[400], borderRadius: BorderRadius.circular(4))),
            ),
            const SizedBox(height: 12),
            Text('سورة ${QuranData.surahNames[widget.surah - 1]} - آية ${widget.ayah}',
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xffB7935F))),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xffB7935F).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(widget.ayahText, textAlign: TextAlign.center, style: GoogleFonts.amiri(fontSize: 24, height: 2)),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ChoiceChip(
                  label: const Text('تفسير الآية'),
                  selected: !_wordMode,
                  onSelected: (_) => setState(() => _wordMode = false),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('معاني الكلمات'),
                  selected: _wordMode,
                  onSelected: (_) => setState(() => _wordMode = true),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (!_wordMode)
              FutureBuilder<String>(
                future: _tafseerFuture,
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()));
                  }
                  return Text(
                    snap.data ?? '',
                    textAlign: TextAlign.right,
                    style: GoogleFonts.cairo(fontSize: 18, height: 1.8),
                  );
                },
              )
            else
              FutureBuilder<List<dynamic>>(
                future: _wordsFuture,
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()));
                  }
                  final words = snap.data ?? [];
                  if (words.isEmpty) {
                    return Text(
                      'تعذر تحميل معاني الكلمات حالياً. تأكد من الاتصال بالإنترنت وحاول مرة أخرى.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.cairo(fontSize: 16),
                    );
                  }
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: words.map((w) {
                      final text = (w['text_uthmani'] ?? '').toString();
                      final tr = (w['translation']?['text'] ?? '').toString();
                      if (text.isEmpty) return const SizedBox.shrink();
                      return InkWell(
                        onTap: () => showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: Text(text, textAlign: TextAlign.center, style: GoogleFonts.amiri(fontSize: 28)),
                            content: Text(tr.isEmpty ? 'لا يوجد معنى متاح' : tr, textAlign: TextAlign.center, style: GoogleFonts.cairo(fontSize: 18)),
                          ),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xffB7935F)),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(text, style: GoogleFonts.amiri(fontSize: 22)),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
