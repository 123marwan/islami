import 'dart:convert';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

import '../../hadetmodel.dart';
import '../../home/hadithDetails.dart';

class HadithTabEnhanced extends StatefulWidget {
  const HadithTabEnhanced({super.key});

  @override
  State<HadithTabEnhanced> createState() => _HadithTabEnhancedState();
}

class _HadithTabEnhancedState extends State<HadithTabEnhanced> {
  List<HadithModel> hadiths = [];
  bool loading = true;
  bool fetchingMore = false;

  @override
  void initState() {
    super.initState();
    loadHadiths();
  }

  Future<void> loadHadiths() async {
    try {
      final String data = await rootBundle.loadString('assets/hadith/hadith.json');
      final List jsonResult = json.decode(data);
      setState(() {
        hadiths = jsonResult.map((e) => HadithModel.fromJson(e)).toList();
        loading = false;
      });
    } catch (_) {
      setState(() => loading = false);
    }
  }

  Future<void> fetchMoreHadiths() async {
    if (fetchingMore) return;
    setState(() => fetchingMore = true);
    final errors = <String>[];
    try {
      final rand = Random();
      final existing = hadiths.map((e) => e.content.trim()).toSet();
      final startIdBase = hadiths.isEmpty ? 1 : (hadiths.map((x) => x.id).reduce(max) + 1);
      final List<HadithModel> fetched = [];

      void addIfNew(String text, String ref, {String title = ''}) {
        final t = text.replaceAll(RegExp(r'\s+'), ' ').trim();
        if (t.length < 20) return;
        if (!existing.add(t)) return;
        fetched.add(HadithModel(
          id: startIdBase + fetched.length,
          title: title.isNotEmpty ? title : 'حديث ${startIdBase + fetched.length}',
          content: t,
          reference: ref,
          explanation: '',
        ));
      }

      Future<void> tryGading() async {
        final books = ['bukhari', 'muslim', 'abu-daud', 'tirmidzi', 'nasai', 'ibnu-majah', 'ahmad', 'malik'];
        for (int attempt = 0; attempt < 4 && fetched.length < 20; attempt++) {
          final book = books[rand.nextInt(books.length)];
          final start = 1 + rand.nextInt(400);
          final end = start + 29;
          final uri = Uri.parse('https://api.hadith.gading.dev/books/$book?range=$start-$end');
          final res = await http.get(uri, headers: {'Accept': 'application/json'}).timeout(const Duration(seconds: 12));
          if (res.statusCode != 200) {
            errors.add('gading:${res.statusCode}');
            continue;
          }
          final data = jsonDecode(res.body) as Map<String, dynamic>;
          final list = data['data']?['hadiths'] as List<dynamic>? ?? [];
          for (final h in list) {
            if (h is! Map) continue;
            final text = (h['arab'] ?? h['text'] ?? h['hadith'] ?? '').toString();
            final num = h['number']?.toString() ?? '';
            addIfNew(text, 'كتاب $book (مصدر إلكتروني)', title: num.isNotEmpty ? 'حديث $book رقم $num' : '');
            if (fetched.length >= 30) break;
          }
        }
      }

      Future<void> tryFawazahmed() async {
        final editions = ['ara-bukhari', 'ara-muslim', 'ara-abudawud', 'ara-tirmidhi', 'ara-nasai', 'ara-ibnmajah'];
        final edition = editions[rand.nextInt(editions.length)];
        final urls = [
          Uri.parse('https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@1/editions/$edition.min.json'),
          Uri.parse('https://raw.githubusercontent.com/fawazahmed0/hadith-api/1/editions/$edition.json'),
        ];
        for (final uri in urls) {
          try {
            final res = await http.get(uri).timeout(const Duration(seconds: 20));
            if (res.statusCode != 200) {
              errors.add('fawaz:${res.statusCode}');
              continue;
            }
            final data = jsonDecode(res.body);
            final list = data is Map ? (data['hadiths'] as List<dynamic>? ?? []) : <dynamic>[];
            if (list.isEmpty) continue;
            list.shuffle(rand);
            for (final h in list.take(120)) {
              if (h is! Map) continue;
              final text = (h['text'] ?? h['hadith'] ?? '').toString();
              final num = h['hadithnumber']?.toString() ?? h['hadithNumber']?.toString() ?? '';
              addIfNew(text, 'مجموعة $edition (مصدر إلكتروني)', title: num.isNotEmpty ? 'حديث رقم $num' : '');
              if (fetched.length >= 30) break;
            }
            if (fetched.isNotEmpty) break;
          } catch (e) {
            errors.add('fawaz:${e.runtimeType}');
          }
        }
      }

      try {
        await tryGading();
      } catch (e) {
        errors.add('gading:${e.runtimeType}');
      }
      if (fetched.length < 10) {
        try {
          await tryFawazahmed();
        } catch (e) {
          errors.add('fawaz2:${e.runtimeType}');
        }
      }

      if (fetched.isNotEmpty) {
        setState(() => hadiths.addAll(fetched));
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('تمت إضافة ${fetched.length} حديث جديد')),
          );
        }
      } else {
        final detail = errors.isNotEmpty ? ' (${errors.take(3).join('، ')})' : '';
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('تعذر جلب أحاديث جديدة الآن. تحقق من الإنترنت ثم أعد المحاولة$detail')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر تحديث الأحاديث: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => fetchingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    return Directionality(
      textDirection: ui.TextDirection.rtl,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                Expanded(child: Text('الأحاديث النبوية', style: GoogleFonts.elMessiri(fontSize: 24, fontWeight: FontWeight.bold, color: const Color(0xffB7935F)))),
                IconButton(
                  onPressed: fetchingMore ? null : fetchMoreHadiths,
                  icon: fetchingMore ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.cloud_download),
                  tooltip: 'تحديث وجلب أحاديث جديدة',
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: hadiths.isEmpty
                ? Center(child: Text('لا توجد أحاديث', style: GoogleFonts.cairo(fontSize: 18)))
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: hadiths.length,
                    itemBuilder: (context, index) {
                      final hadith = hadiths[index];
                      return Card(
                        elevation: 3,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(14),
                          title: Text(hadith.title, style: GoogleFonts.elMessiri(fontSize: 20, color: const Color(0xffB7935F), fontWeight: FontWeight.bold)),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              hadith.content,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                              style: GoogleFonts.elMessiri(fontSize: 16),
                            ),
                          ),
                          onTap: () => Navigator.pushNamed(context, HadithDetails.routeName, arguments: hadith),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
