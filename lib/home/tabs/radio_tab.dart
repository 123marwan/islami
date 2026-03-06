import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:google_fonts/google_fonts.dart';

class RadioTab extends StatefulWidget {
  const RadioTab({super.key});

  @override
  State<RadioTab> createState() => _RadioTabState();
}

class _RadioTabState extends State<RadioTab> {

  final AudioPlayer player = AudioPlayer();

  List radios = [];
  int currentIndex = 0;

  bool isPlaying = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    loadRadios();
  }

  Future<void> loadRadios() async {
    final String data =
    await rootBundle.loadString('assets/radio/radio.json');

    final List<dynamic> jsonResult = json.decode(data);

    setState(() {
      radios = jsonResult.map((e) => {
        "name": e['name'].toString(),
        "url": e['url'].toString(),
      }).toList();
    });

    print("Number of radios: ${radios.length}");
  }

  Future<void> playRadio() async {

    if (radios.isEmpty) return;

    try {

      setState(() {
        isLoading = true;
      });

      await player.stop();

      await player.play(
        UrlSource(radios[currentIndex]["url"]),
      );

      setState(() {
        isPlaying = true;
        isLoading = false;
      });

    } catch (e) {

      setState(() {
        isLoading = false;
      });

      print(e);
    }
  }

  Future<void> stopRadio() async {

    await player.stop();

    setState(() {
      isPlaying = false;
    });
  }

  void nextRadio() {

    if (radios.isEmpty) return;

    setState(() {
      currentIndex = (currentIndex + 1) % radios.length;
    });

    if (isPlaying) {
      playRadio();
    }
  }

  void previousRadio() {

    if (radios.isEmpty) return;

    setState(() {
      currentIndex =
          (currentIndex - 1 + radios.length) % radios.length;
    });

    if (isPlaying) {
      playRadio();
    }
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    if (radios.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return Column(

      mainAxisAlignment: MainAxisAlignment.center,

      children: [

        Image.asset(
          "assets/images/radio_image.png",
          height: 200,
        ),

        const SizedBox(height: 20),

        Text(
          radios[currentIndex]["name"],
          style: GoogleFonts.elMessiri(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 30),

        if (isLoading)
          const CircularProgressIndicator(),

        Row(

          mainAxisAlignment: MainAxisAlignment.center,

          children: [

            IconButton(
              onPressed: previousRadio,
              icon: const Icon(
                Icons.skip_previous,
                size: 60,
                color: Color(0xffB7935F),
              ),
            ),

            IconButton(
              onPressed: () {
                isPlaying
                    ? stopRadio()
                    : playRadio();
              },
              icon: Icon(
                isPlaying
                    ? Icons.stop
                    : Icons.play_arrow,
                size: 60,
                color: const Color(0xffB7935F),
              ),
            ),

            IconButton(
              onPressed: nextRadio,
              icon: const Icon(
                Icons.skip_next,
                size: 60,
                color: Color(0xffB7935F),
              ),
            ),

          ],
        )
      ],
    );
  }
}