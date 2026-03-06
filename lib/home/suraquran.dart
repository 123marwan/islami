import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:islami/sura_model.dart';

class Suraquran extends StatelessWidget {
  static const String routeName = "sura";

  const Suraquran({super.key});

  // دالة تحميل ملف السورة
  Future<List<String>> loadFile(int suraNumber) async {
    String content =
    await rootBundle.loadString('assets/files/$suraNumber.txt');

    // تقسيم السورة إلى آيات (كل سطر آية)
    List<String> verses = content.split('\n');

    return verses;
  }

  @override
  Widget build(BuildContext context) {
    SuraModel model =
    ModalRoute.of(context)!.settings.arguments as SuraModel;

    return Stack(
      children: [
        // صورة الخلفية
        Image.asset(
          'assets/images/background.png',
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.fill,
        ),

        // الصفحة الأساسية
        Scaffold(
          backgroundColor: Colors.transparent,

          appBar: AppBar(
            centerTitle: true,
            iconTheme: const IconThemeData(
              color: Colors.black,
              size: 30,
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Text(
              model.name,
              style: GoogleFonts.elMessiri(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),

          body: FutureBuilder<List<String>>(
            future: loadFile(model.index + 1),
            builder: (context, snapshot) {
              // أثناء التحميل
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              // لو حصل خطأ
              if (snapshot.hasError) {
                return const Center(
                  child: Text("Error loading file"),
                );
              }

              List<String> verses = snapshot.data ?? [];

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: verses.length,
                itemBuilder: (context, index) {
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Text(
                        "${verses[index]} (${index + 1})",
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: GoogleFonts.amiri(
                          fontSize: 20,
                          height: 1.8,
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}