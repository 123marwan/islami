import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../provider/provider.dart';

class LanguageBottom extends StatelessWidget {
  const LanguageBottom({super.key});

  @override
  Widget build(BuildContext context) {
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isEnglish = context.locale.languageCode == 'en';

    Widget item(String label, String code, bool selected) {
      return InkWell(
        onTap: () async {
          await localeProvider.changeLanguage(code);
          if (context.mounted) {
            await context.setLocale(Locale(code));
            Navigator.pop(context);
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? const Color(0xffB7935F) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: GoogleFonts.elMessiri(
                  fontSize: 24,
                  color: selected ? Colors.white : null,
                ),
              ),
              if (selected) const Icon(Icons.done, color: Colors.white)
            ],
          ),
        ),
      );
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            item('English', 'en', isEnglish),
            const SizedBox(height: 8),
            item('العربية', 'ar', !isEnglish),
          ],
        ),
      ),
    );
  }
}
