import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../hadetmodel.dart';
import '../hadithDetails.dart';

class AdhethTab extends StatefulWidget {
  const AdhethTab({super.key});

  @override
  State<AdhethTab> createState() => _AdhethTabState();
}

class _AdhethTabState extends State<AdhethTab> {
  List<HadithModel> hadiths = [];

  @override
  void initState() {
    super.initState();
    loadHadiths();
  }

  Future<void> loadHadiths() async {
    final String data = await rootBundle.loadString('assets/hadith/hadith.json');
    final List jsonResult = json.decode(data);

    setState(() {
      hadiths = jsonResult.map((e) => HadithModel.fromJson(e)).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (hadiths.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        const SizedBox(height: 10),

        /// الصورة
        Image.asset(
          "assets/images/hadeth_logo.png",
        ),

        const SizedBox(height: 10),

        Divider(
          thickness: 3,
          color: const Color(0xffB7935F),
        ),
        Text(
          'Hadiths'.tr(),
          textAlign: TextAlign.center,
          style: GoogleFonts.elMessiri(fontSize: 25, fontWeight: FontWeight.w600),
        ),
        Divider(
          thickness: 3,
          color: const Color(0xffB7935F),
        ),

        const SizedBox(height: 10),

        /// القائمة
        Expanded(
          child: ListView.builder(
            itemCount: hadiths.length,
            itemBuilder: (context, index) {
              final hadith = hadiths[index];

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    title: Text(
                      hadith.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        HadithDetails.routeName,
                        arguments: hadith,
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}