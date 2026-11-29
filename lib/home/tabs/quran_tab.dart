import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:islami/home/suraquran.dart';
import 'package:islami/sura_model.dart';

class QuranTab extends StatefulWidget {
  const QuranTab({super.key});

  @override
  State<QuranTab> createState() => _QuranTabState();
}

class _QuranTabState extends State<QuranTab> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  static const List<String> _surname = [
    "الفاتحه", "البقرة", "آل عمران", "النساء", "المائدة", "الأنعام", "الأعراف", "الأنفال", "التوبة",
    "يونس", "هود", "يوسف", "الرعد", "إبراهيم", "الحجر", "النحل", "الإسراء", "الكهف", "مريم", "طه",
    "الأنبياء", "الحج", "المؤمنون", "النّور", "الفرقان", "الشعراء", "النّمل", "القصص", "العنكبوت", "الروم",
    "لقمان", "السجدة", "الأحزاب", "سبأ", "فاطر", "يس", "الصافات", "ص", "الزمر", "غافر", "فصّلت", "الشورى",
    "الزخرف", "الدّخان", "الجاثية", "الأحقاف", "محمد", "الفتح", "الحجرات", "ق", "الذاريات", "الطور", "النجم",
    "القمر", "الرحمن", "الواقعة", "الحديد", "المجادلة", "الحشر", "الممتحنة", "الصف", "الجمعة", "المنافقون",
    "التغابن", "الطلاق", "التحريم", "الملك", "القلم", "الحاقة", "المعارج", "نوح", "الجن", "المزّمّل", "المدّثر",
    "القيامة", "الإنسان", "المرسلات", "النبأ", "النازعات", "عبس", "التكوير", "الإنفطار", "المطفّفين",
    "الإنشقاق", "البروج", "الطارق", "الأعلى", "الغاشية", "الفجر", "البلد", "الشمس", "الليل", "الضحى",
    "الشرح", "التين", "العلق", "القدر", "البينة", "الزلزلة", "العاديات", "القارعة", "التكاثر", "العصر",
    "الهمزة", "الفيل", "قريش", "الماعون", "الكوثر", "الكافرون", "النصر", "المسد", "الإخلاص", "الفلق", "الناس",
  ];

  // أسماء بديلة/شائعة للبحث (يس -> ياسين, إلخ)
  static const Map<int, List<String>> _aliases = {
    1: ['الفاتحة'],
    36: ['ياسين'],
    76: ['الدهر'],
    87: ['سبح'],
    94: ['الانشراح', 'الم نشرح'],
    108: ['النحر'],
    112: ['التوحيد'],
  };

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _normalizeArabic(String input) {
    var s = input.toLowerCase().trim();
    s = s.replaceAll(RegExp(r'[\u064B-\u0652\u0670\u0640]'), ''); // tashkeel/tatweel
    s = s.replaceAll(RegExp(r'[أإآٱ]'), 'ا');
    s = s.replaceAll('ة', 'ه');
    s = s.replaceAll('ى', 'ي');
    s = s.replaceAll('ؤ', 'و');
    s = s.replaceAll('ئ', 'ي');
    s = s.replaceAll('ء', '');
    s = s.replaceAll(RegExp(r'\s+'), ' ');
    return s;
  }

  List<_SurahItem> get _filtered {
    final q = _normalizeArabic(_query);
    final items = List<_SurahItem>.generate(_surname.length, (i) {
      final number = i + 1; // 1-based surah number
      final name = _surname[i];
      return _SurahItem(number: number, name: name);
    });
    if (q.isEmpty) return items;
    return items.where((item) {
      final nameN = _normalizeArabic(item.name);
      if (nameN.contains(q)) return true;
      if ('$item.number' == q) return true;
      final aliases = _aliases[item.number] ?? const <String>[];
      return aliases.any((a) => _normalizeArabic(a).contains(q));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Image.asset(
          'assets/images/qur2an_screen_logo.png',
          width: 205,
          height: 220,
          fit: BoxFit.contain,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: TextField(
            controller: _searchController,
            textDirection: ui.TextDirection.rtl,
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'ابحث عن سورة (مثال: يس، ياسين، 36)',
              hintStyle: GoogleFonts.cairo(fontSize: 13),
              prefixIcon: const Icon(Icons.search, color: Color(0xffB7935F)),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xffB7935F)),
              ),
              isDense: true,
            ),
          ),
        ),
        Divider(thickness: 3, color: const Color(0xffB7935F)),
        Text(
          'SuraName'.tr(),
          textAlign: TextAlign.center,
          style: GoogleFonts.elMessiri(fontSize: 25, fontWeight: FontWeight.w600),
        ),
        Divider(thickness: 3, color: const Color(0xffB7935F)),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Text('لا توجد سورة بهذا الاسم', style: GoogleFonts.cairo(fontSize: 16)),
                )
              : ListView.separated(
                  itemBuilder: (context, index) {
                    final item = filtered[index];
                    return InkWell(
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          Suraquran.routeName,
                          // FIX: index-off-by-one - pass 1-based surah number
                          arguments: SuraModel(name: item.name, index: item.number),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16),
                        child: Row(
                          textDirection: ui.TextDirection.rtl,
                          children: [
                            CircleAvatar(
                              radius: 16,
                              backgroundColor: const Color(0xffB7935F).withValues(alpha: 0.15),
                              child: Text(
                                '${item.number}',
                                style: GoogleFonts.cairo(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xffB7935F),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                item.name,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.elMessiri(fontSize: 20),
                              ),
                            ),
                            const SizedBox(width: 44),
                          ],
                        ),
                      ),
                    );
                  },
                  separatorBuilder: (context, index) => Divider(
                    thickness: 1,
                    color: const Color(0xffB7935F),
                    indent: 40,
                    endIndent: 40,
                  ),
                  itemCount: filtered.length,
                ),
        ),
      ],
    );
  }
}

class _SurahItem {
  final int number; // 1-based
  final String name;
  const _SurahItem({required this.number, required this.name});
}
