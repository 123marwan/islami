import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../features/prayer/prayer_tab.dart';
import '../features/quran/audio_quran_tab.dart';
import '../features/tasbeeh/duas_tab.dart';
import '../provider/provider.dart';
import 'more_tab.dart';
import 'tabs/quran_tab.dart';

class Homescreen extends StatefulWidget {
  static const String routename = 'Home';
  const Homescreen({super.key});

  @override
  State<Homescreen> createState() => _HomescreenState();
}

class _HomescreenState extends State<Homescreen> {
  int index = 0;

  final List<Widget> tabs = [
    QuranTab(),
    const AudioQuranTab(),
    const DuasTab(),
    const PrayerTab(),
    const MoreTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<LocaleProvider>(context);
    final isLight = provider.themeMode == ThemeMode.light;

    return Stack(
      children: [
        Image.asset(
          'assets/images/background.png',
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.fill,
          color: isLight ? null : Colors.black.withValues(alpha: 0.45),
          colorBlendMode: isLight ? null : BlendMode.darken,
        ),
        Scaffold(
          backgroundColor: Colors.transparent,
          bottomNavigationBar: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            currentIndex: index,
            selectedItemColor: const Color(0xffB7935F),
            unselectedItemColor: Colors.grey,
            onTap: (value) => setState(() => index = value),
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: 'المصحف'),
              BottomNavigationBarItem(icon: Icon(Icons.headphones), label: 'تلاوة'),
              BottomNavigationBarItem(icon: Icon(Icons.fingerprint), label: 'أذكار'),
              BottomNavigationBarItem(icon: Icon(Icons.access_time_filled), label: 'الصلاة'),
              BottomNavigationBarItem(icon: Icon(Icons.apps), label: 'المزيد'),
            ],
          ),
          body: tabs[index],
        ),
      ],
    );
  }
}
