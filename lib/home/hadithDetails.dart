import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../hadetmodel.dart';


class HadithDetails extends StatelessWidget {
  static const String routeName = "/hadithDetails";

  const HadithDetails({super.key});

  @override
  Widget build(BuildContext context) {
    final HadithModel hadith =
    ModalRoute.of(context)!.settings.arguments as HadithModel;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xffB7935F),
        title: Text(hadith.title, style: GoogleFonts.elMessiri()),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    hadith.content,
                    textAlign: TextAlign.right,
                    style: GoogleFonts.elMessiri(fontSize: 22, height: 1.8),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    hadith.reference,
                    textAlign: TextAlign.right,
                    style: GoogleFonts.elMessiri(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}