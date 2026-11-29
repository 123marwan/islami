import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../features/hadith/hadith_tab_enhanced.dart';
import '../features/qibla/qibla_tab.dart';
import '../home/tabs/radio_tab.dart';
import '../home/tabs/setting_tab.dart';

class MoreTab extends StatelessWidget {
  const MoreTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('المزيد', style: GoogleFonts.elMessiri(fontSize: 28, fontWeight: FontWeight.bold, color: const Color(0xffB7935F))),
            const SizedBox(height: 12),
            _tile(context, Icons.menu_book, 'الأحاديث النبوية', 'عرض الأحاديث مع التحديث', const HadithPage()),
            _tile(context, Icons.explore, 'اتجاه القبلة', 'بوصلة تحديد القبلة بدقة', const QiblaPage()),
            _tile(context, Icons.radio, 'إذاعة القرآن الكريم', 'بث مباشر مستقر', const RadioPage()),
            _tile(context, Icons.settings, 'الإعدادات', 'اللغة والمظهر والثوابت', const SettingsPage()),
          ],
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, IconData icon, String title, String sub, Widget page) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: const Color(0xffB7935F)),
        title: Text(title, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        subtitle: Text(sub, style: GoogleFonts.cairo(fontSize: 12)),
        trailing: const Icon(Icons.chevron_left),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      ),
    );
  }
}

class HadithPage extends StatelessWidget {
  const HadithPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(backgroundColor: const Color(0xffB7935F), title: const Text('الأحاديث')), body: const HadithTabEnhanced());
}
class QiblaPage extends StatelessWidget {
  const QiblaPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(backgroundColor: const Color(0xffB7935F), title: const Text('القبلة')), body: const QiblaTab());
}
class RadioPage extends StatelessWidget {
  const RadioPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(backgroundColor: const Color(0xffB7935F), title: const Text('الراديو')), body: const RadioTab());
}
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(backgroundColor: const Color(0xffB7935F), title: const Text('الإعدادات')), body: const SettingTab());
}
