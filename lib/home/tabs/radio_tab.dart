import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/services/radio_service.dart';

class RadioTab extends StatefulWidget {
  const RadioTab({super.key});

  @override
  State<RadioTab> createState() => _RadioTabState();
}

class _RadioTabState extends State<RadioTab> {
  final RadioService radio = RadioService.instance;

  @override
  void initState() {
    super.initState();
    radio.ensureLoaded();
    radio.addListener(_onChange);
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    radio.removeListener(_onChange);
    // لا نوقف التشغيل عند مغادرة الشاشة حتى يستمر الراديو في الخلفية
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (radio.radios.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset('assets/images/radio_image.png', height: 200),
        const SizedBox(height: 20),
        Text(
          radio.radios[radio.currentIndex]['name'] ?? '',
          style: GoogleFonts.elMessiri(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 30),
        if (radio.isLoading) const CircularProgressIndicator(),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: radio.previous,
              icon: const Icon(Icons.skip_previous, size: 60, color: Color(0xffB7935F)),
            ),
            IconButton(
              onPressed: radio.toggle,
              icon: Icon(
                radio.isPlaying ? Icons.stop : Icons.play_arrow,
                size: 60,
                color: const Color(0xffB7935F),
              ),
            ),
            IconButton(
              onPressed: radio.next,
              icon: const Icon(Icons.skip_next, size: 60, color: Color(0xffB7935F)),
            ),
          ],
        ),
      ],
    );
  }
}
