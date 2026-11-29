import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

class DuasTab extends StatefulWidget {
  const DuasTab({super.key});

  @override
  State<DuasTab> createState() => _DuasTabState();
}

class _DuasTabState extends State<DuasTab> {
  int counter = 0;
  int index = 0;
  double angle = 0;

  final List<String> baseAdhkar = const [
    'سبحان الله',
    'الحمد لله',
    'لا إله إلا الله',
    'الله أكبر',
    'أستغفر الله العظيم',
    'لا حول ولا قوة إلا بالله',
    'اللهم اغفر لي وتب عليّ إنك أنت التواب الرحيم',
    'اللهم إني أسألك رزقاً طيباً وعلماً نافعاً وعملاً متقبلاً',
    'ربنا آتنا في الدنيا حسنة وفي الآخرة حسنة وقنا عذاب النار',
    'اللهم أعني على ذكرك وشكرك وحسن عبادتك',
    'اللهم إنك عفو تحب العفو فاعفُ عني',
    'حسبي الله لا إله إلا هو عليه توكلت وهو رب العرش العظيم',
  ];

  late List<String> adhkar;
  bool _loadingMore = false;

  @override
  void initState() {
    super.initState();
    adhkar = List<String>.from(baseAdhkar);
  }

  void _increment() {
    setState(() {
      counter++;
      angle += (2 * pi / 33);
      if (counter >= 33) {
        counter = 0;
        index++;
        if (index >= adhkar.length) {
          index = 0;
          _fetchMoreDuas();
        }
      }
    });
  }

  void _reset() => setState(() { counter = 0; angle = 0; });
  void _nextDhikr() => setState(() { index = (index + 1) % adhkar.length; counter = 0; });
  void _prevDhikr() => setState(() { index = (index - 1 + adhkar.length) % adhkar.length; counter = 0; });

  Future<void> _fetchMoreDuas() async {
    if (_loadingMore) return;
    setState(() => _loadingMore = true);
    final errors = <String>[];
    try {
      final List<String> fetched = [];

      String? pickText(dynamic item) {
        if (item is String) return item.trim();
        if (item is Map) {
          for (final k in ['content', 'zekr', 'text', 'dhikr', 'dua', 'description', 'title', 'repeat']) {
            final v = item[k];
            if (v is String && v.trim().isNotEmpty) return v.trim();
          }
        }
        return null;
      }

      void collect(dynamic node) {
        if (node == null) return;
        if (node is String) {
          final c = node.trim();
          if (c.isNotEmpty) fetched.add(c);
          return;
        }
        if (node is List) {
          for (final item in node) {
            collect(item);
          }
          return;
        }
        if (node is Map) {
          final t = pickText(node);
          if (t != null) fetched.add(t);
          for (final v in node.values) {
            if (v is List || v is Map) collect(v);
          }
        }
      }

      final sources = <Uri>[
        Uri.parse('https://raw.githubusercontent.com/nawafalqari/azkar-api/56df51279ab6eb86dc2f6202c7de26c8948331aa/azkar.json'),
        Uri.parse('https://cdn.jsdelivr.net/gh/nawafalqari/azkar-api@56df51279ab6eb86dc2f6202c7de26c8948331aa/azkar.json'),
        Uri.parse('https://raw.githubusercontent.com/osamayy/azkar-db/master/azkar.json'),
        Uri.parse('https://cdn.jsdelivr.net/gh/osamayy/azkar-db@master/azkar.json'),
      ];

      bool ok = false;
      for (final uri in sources) {
        try {
          final res = await http.get(uri, headers: {'Accept': 'application/json'}).timeout(const Duration(seconds: 15));
          if (res.statusCode != 200) {
            errors.add('${uri.host}:${res.statusCode}');
            continue;
          }
          final data = jsonDecode(res.body);
          collect(data);
          ok = true;
          if (fetched.length >= 50) break;
        } catch (e) {
          errors.add('${uri.host}:${e.runtimeType}');
        }
      }

      final unique = <String>[];
      final seen = <String>{...adhkar};
      for (final c in fetched) {
        final norm = c.replaceAll(RegExp(r'\s+'), ' ').trim();
        if (norm.isEmpty || norm.length < 4 || norm.length > 300) continue;
        if (seen.add(norm)) unique.add(norm);
      }

      if (unique.isNotEmpty) {
        unique.shuffle();
        final add = unique.take(40).toList();
        setState(() {
          adhkar.addAll(add);
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('تمت إضافة ${add.length} دعاء/ذكر جديد')),
          );
        }
      } else {
        final detail = errors.isNotEmpty ? ' (${errors.take(3).join('، ')})' : '';
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                ok
                    ? 'لا توجد أدعية جديدة مختلفة حالياً، جرّب مرة أخرى لاحقاً'
                    : 'تعذر جلب أدعية جديدة الآن. تحقق من الإنترنت ثم أعد المحاولة$detail',
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر جلب أدعية جديدة: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = adhkar[index];
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text('السبحة والأدعية', style: GoogleFonts.elMessiri(fontSize: 28, fontWeight: FontWeight.bold, color: const Color(0xffB7935F))),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xffB7935F).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xffB7935F)),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Text(
                    current,
                    key: ValueKey(current),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cairo(fontSize: 22, fontWeight: FontWeight.bold, height: 1.7),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: _increment,
                child: Transform.rotate(
                  angle: angle,
                  child: Container(
                    width: 160,
                    height: 160,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xffB7935F).withValues(alpha: 0.15),
                      border: Border.all(color: const Color(0xffB7935F), width: 4),
                    ),
                    child: Center(
                      child: Text('$counter', style: GoogleFonts.cairo(fontSize: 40, fontWeight: FontWeight.bold, color: const Color(0xffB7935F))),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text('اضغط على الدائرة للتسبيح (33 ثم ينتقل تلقائياً)', style: GoogleFonts.cairo(fontSize: 13)),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  ElevatedButton.icon(onPressed: _prevDhikr, icon: const Icon(Icons.arrow_back), label: const Text('السابق')),
                  ElevatedButton.icon(onPressed: _reset, icon: const Icon(Icons.refresh), label: const Text('تصفير')),
                  ElevatedButton.icon(onPressed: _nextDhikr, icon: const Icon(Icons.arrow_forward), label: const Text('التالي')),
                ],
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _loadingMore ? null : _fetchMoreDuas,
                icon: _loadingMore ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.cloud_download),
                label: Text(_loadingMore ? 'جاري التحديث...' : 'تحديث وجلب أدعية جديدة'),
              ),
              const SizedBox(height: 8),
              Text('ذكر ${index + 1} من ${adhkar.length}', style: GoogleFonts.cairo(color: Colors.grey[700])),
            ],
          ),
        ),
      ),
    );
  }
}
