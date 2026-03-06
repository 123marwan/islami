import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import '../provider/provider.dart';

class ThemBottom extends StatelessWidget {
  const ThemBottom({super.key});

  @override
  Widget build(BuildContext context) {

    var provider = Provider.of<LocaleProvider>(context);

    bool isLight = provider.themeMode == ThemeMode.light;

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [

          // Light
          InkWell(
            onTap: () {
              provider.changeTheme(ThemeMode.light);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isLight ? const Color(0xffB7935F) : Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Light".tr(),
                    style: GoogleFonts.elMessiri(
                      fontSize: 28,
                      color: isLight ? Colors.white : Colors.black,
                    ),
                  ),
                  if (isLight)
                    const Icon(Icons.done, color: Colors.white)
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Dark
          InkWell(
            onTap: () {
              provider.changeTheme(ThemeMode.dark);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: !isLight ? const Color(0xffB7935F) : Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Dark".tr(),
                    style: GoogleFonts.elMessiri(
                      fontSize: 28,
                      color: !isLight ? Colors.white : Colors.black,
                    ),
                  ),
                  if (!isLight)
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