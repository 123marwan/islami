import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../provider/provider.dart';

class ThemBottom extends StatelessWidget {
  const ThemBottom({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<LocaleProvider>(context);

    Widget item(String label, ThemeMode mode) {
      final selected = provider.themeMode == mode;
      return InkWell(
        onTap: () async {
          await provider.changeTheme(mode);
          if (context.mounted) Navigator.pop(context);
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
              if (selected) const Icon(Icons.done, color: Colors.white),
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
            item('فاتح / Light', ThemeMode.light),
            const SizedBox(height: 8),
            item('داكن / Dark', ThemeMode.dark),
            const SizedBox(height: 8),
            item('حسب النظام / System', ThemeMode.system),
          ],
        ),
      ),
    );
  }
}
