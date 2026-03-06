import 'dart:math';
import 'dart:math' as math;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SebahTab extends StatefulWidget {
  const SebahTab({super.key});

  @override
  State<SebahTab> createState() => _SebahTabState();
}

class _SebahTabState extends State<SebahTab> {
  int counter = 0;
  int stage = 0;
  double angle = 0; // زاوية الدوران
  final List<String> phrases = ['سبحان الله', 'الحمد لله', 'الله أكبر'];

  void incrementCounter() {
    setState(() {
      counter++;
      angle += 360 / 33; // تدوير السبحة بمقدار درجة معينة كل ضغطة

      if (counter >= 34) {
        counter = 1;
        stage = (stage + 1) % phrases.length;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          const SizedBox(height: 20),
          // السبحة (الرأس والجسم)
          Stack(
            alignment: Alignment.topCenter,
            children: [
              // رأس السبحة
              Container(
                margin: const EdgeInsets.only(left: 40),
                child: Image.asset(
                  'assets/images/head_sebha_logo.png',
                  height: 100,
                ),
              ),
              // جسم السبحة يدور عند الضغط
              Padding(
                padding: const EdgeInsets.only(top: 75),
                child: GestureDetector(
                  onTap: incrementCounter,
                  child: Transform.rotate(
                    angle: angle * (math.pi / 180),
                    child: Image.asset(
                      'assets/images/bodysebh.png',
                      height: 230,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),

          // عنوان عداد التسبيحات
          Text(
            'Counter'.tr(),
            style: GoogleFonts.elMessiri(
              fontSize: 25,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),

          // عداد التسبيحات
          Container(
            alignment: Alignment.center,
            width: 80,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(0xffb7935f).withOpacity(0.5),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              '$counter',
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 25),

          // الزرار اللي فيه الذكر
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xffb7935f),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              phrases[stage],
              style: GoogleFonts.elMessiri(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}