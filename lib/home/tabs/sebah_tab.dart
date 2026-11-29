import 'dart:math' as math;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// شاشة السبحة الإلكترونية التفاعلية (SebahTab)
class SebahTab extends StatefulWidget {
  const SebahTab({super.key});

  @override
  State<SebahTab> createState() => _SebahTabState();
}

class _SebahTabState extends State<SebahTab> {
  int counter = 0;
  int stage = 0;
  double angle = 0; // زاوية دوران صورة السبحة

  /// قائمة الأذكار الستة الشاملة
  final List<String> phrases = [
    'سبحان الله',
    'الحمد لله',
    'لا إله إلا الله',
    'الله أكبر',
    'أستغفر الله العظيم',
    'لا حول ولا قوة إلا بالله',
  ];

  /// زيادة العداد وتدوير جسم السبحة
  void incrementCounter() {
    setState(() {
      counter++;
      angle += 360 / 33; // زاوية الدوران لكل تسبيحة

      // الانتقال للذكر التالي بعد كل 33 تسبيحة
      if (counter > 33) {
        counter = 1;
        stage = (stage + 1) % phrases.length;
      }
    });
  }

  /// إعادة التصفير إلى الصفر
  void resetCounter() {
    setState(() {
      counter = 0;
      angle = 0;
      stage = 0;
    });
  }

  /// التبديل اليدوي بين الأذكار
  void cyclePhrase() {
    setState(() {
      stage = (stage + 1) % phrases.length;
      counter = 0;
      angle = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // صورة رأس وجسم السبحة التفاعلية
                GestureDetector(
                  onTap: incrementCounter,
                  child: SizedBox(
                    height: 260,
                    width: 220,
                    child: Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        // رأس السبحة
                        Positioned(
                          top: 0,
                          child: Image.asset(
                            'assets/images/head_sebha_logo.png',
                            height: 80,
                            fit: BoxFit.contain,
                          ),
                        ),

                        // جسم السبحة يدور مع كل نقرة
                        Positioned(
                          top: 65,
                          child: Transform.rotate(
                            angle: angle * (math.pi / 180),
                            child: Image.asset(
                              'assets/images/bodysebh.png',
                              height: 195,
                              width: 195,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // عنوان عداد التسبيحات
                Text(
                  'Counter'.tr(),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.elMessiri(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                // زر العداد
                InkWell(
                  onTap: incrementCounter,
                  borderRadius: BorderRadius.circular(25),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFB7935F).withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                          color: const Color(0xFFB7935F), width: 1.5),
                    ),
                    child: Text(
                      '$counter',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF4A3518),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // زر الذكر التفاعلي (النقر عليه يبدل الذكر)
                InkWell(
                  onTap: cyclePhrase,
                  borderRadius: BorderRadius.circular(30),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFB7935F),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        phrases[stage],
                        style: GoogleFonts.elMessiri(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // زر إعادة التصفير إلى الصفر
                OutlinedButton.icon(
                  onPressed: resetCounter,
                  icon: const Icon(Icons.refresh_rounded,
                      size: 20, color: Color(0xFFB7935F)),
                  label: Text(
                    'إعادة تصفير',
                    style: GoogleFonts.cairo(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFB7935F),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    side: const BorderSide(
                        color: Color(0xFFB7935F), width: 1.2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
