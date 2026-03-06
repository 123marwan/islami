import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../provider/provider.dart';

class LanguageBottom extends StatelessWidget {
  const LanguageBottom({super.key});

  @override
  Widget build(BuildContext context) {
    var localeProvider = Provider.of<LocaleProvider>(context);

    bool isEnglish = localeProvider.currentLocale.languageCode == 'en';

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [

          // English
          InkWell(
            onTap: () {
              localeProvider.changeLanguage('en');
              context.setLocale(const Locale('en'));
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isEnglish ? const Color(0xffB7935F) : Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'English'.tr(),
                    style: GoogleFonts.elMessiri(
                      fontSize: 28,
                      color: isEnglish ? Colors.white : Colors.black,
                    ),
                  ),
                  if (isEnglish)
                    const Icon(Icons.done, color: Colors.white)
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Arabic
          InkWell(
            onTap: () {
              localeProvider.changeLanguage('ar');
              context.setLocale(const Locale('ar'));
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: !isEnglish ? const Color(0xffB7935F) : Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Arabic'.tr(),
                    style: GoogleFonts.elMessiri(
                      fontSize: 28,
                      color: !isEnglish ? Colors.white : Colors.black,
                    ),
                  ),
                  if (!isEnglish)
                    const Icon(Icons.done, color: Colors.white)
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}