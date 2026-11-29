import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../provider/provider.dart';
import '../../sheet/language bottom.dart';
import '../../sheet/them bottom.dart';

class SettingTab extends StatelessWidget {
  const SettingTab({super.key});

  String _themeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'System';
      case ThemeMode.light:
      default:
        return 'Light';
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<LocaleProvider>(context);
    final isArabic = context.locale.languageCode == 'ar';

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Language'.tr(), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          InkWell(
            onTap: () => showModalBottomSheet(
              context: context,
              builder: (_) => const LanguageBottom(),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xffB7935F)),
              ),
              child: Text(
                isArabic ? 'Arabic'.tr() : 'English'.tr(),
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ),
          const SizedBox(height: 28),
          Text('Theme'.tr(), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          InkWell(
            onTap: () => showModalBottomSheet(
              context: context,
              builder: (_) => const ThemBottom(),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xffB7935F)),
              ),
              child: Text(
                _themeLabel(provider.themeMode).tr(),
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
