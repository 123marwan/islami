import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../provider/provider.dart';
import '../color/color.dart'; // AppTheme
import 'tabs/adheth_tab.dart';
import 'tabs/quran_tab.dart';
import 'tabs/radio_tab.dart';
import 'tabs/sebah_tab.dart';
import 'tabs/setting_tab.dart';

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
    SebahTab(),
    RadioTab(),
    AdhethTab(),
    SettingTab(),
  ];

  @override
  Widget build(BuildContext context) {
    var provider = Provider.of<LocaleProvider>(context);
    bool isLight = provider.themeMode == ThemeMode.light;

    return Stack(
      children: [
        Image.asset(
          'assets/images/background.png',
          fit: BoxFit.cover,
        ),
        Scaffold(
          backgroundColor: AppTheme.background(isLight), // يعتمد على الثيم
          appBar: AppBar(
            backgroundColor: AppTheme.primary(isLight), // يعتمد على الثيم
            centerTitle: true,
            title: Text(
              'IslamicApp'.tr(),
              style: GoogleFonts.elMessiri(
                fontSize: 30,
                fontWeight: FontWeight.w700,
                color: AppTheme.text(isLight),
              ),
            ),
          ),
          bottomNavigationBar: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            backgroundColor: AppTheme.primary(isLight), // يعتمد على الثيم
            currentIndex: index,
            onTap: (value) {
              setState(() {
                index = value;
              });
            },
            iconSize: 35,
            showSelectedLabels: false,
            showUnselectedLabels: false,
            selectedItemColor: Colors.white,
            unselectedItemColor: Colors.black,
            items: const [
              BottomNavigationBarItem(
                  icon: ImageIcon(
                    AssetImage('assets/images/icon_quran.png'),
                  ),
                  label: ''),
              BottomNavigationBarItem(
                  icon: ImageIcon(
                    AssetImage('assets/images/icon_sebha.png'),
                  ),
                  label: ''),
              BottomNavigationBarItem(
                  icon: ImageIcon(
                    AssetImage('assets/images/icon_radio.png'),
                  ),
                  label: ''),
              BottomNavigationBarItem(
                  icon: ImageIcon(
                    AssetImage('assets/images/icon_hadeth.png'),
                  ),
                  label: ''),
              BottomNavigationBarItem(
                  icon: Icon(Icons.settings),
                  label: ''),
            ],
          ),
          body: tabs[index],
        ),
      ],
    );
  }
}