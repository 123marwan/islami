import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../models/prophet_story_model.dart';

/// شاشة القارئ التفاعلي لقصص الأنبياء المصورة والمدعومة بالفيديو للأطفال (StoryReaderScreen)
class StoryReaderScreen extends StatefulWidget {
  static const String routeName = 'StoryReaderScreen';

  const StoryReaderScreen({super.key});

  @override
  State<StoryReaderScreen> createState() => _StoryReaderScreenState();
}

class _StoryReaderScreenState extends State<StoryReaderScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final story =
        ModalRoute.of(context)!.settings.arguments as ProphetStoryModel;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Stack(
        children: [
          Image.asset(
            'assets/images/background.png',
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
          ),
          Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: const Color(0xFFB7935F),
              centerTitle: true,
              elevation: 0,
              iconTheme: const IconThemeData(color: Colors.white),
              title: Text(
                story.prophetName,
                style: GoogleFonts.elMessiri(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            body: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 800),
                  child: Column(
                    children: [
                      const SizedBox(height: 12),

                      // مؤشر أرقام الصفحات للأطفال
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFB7935F).withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: const Color(0xFFB7935F), width: 1),
                        ),
                        child: Text(
                          'صفحة ${_currentPage + 1} من ${story.pages.length}',
                          style: GoogleFonts.cairo(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFB7935F),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // القارئ المصور بالـ PageView
                      Expanded(
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: story.pages.length,
                          onPageChanged: (page) {
                            setState(() => _currentPage = page);
                          },
                          itemBuilder: (context, index) {
                            final page = story.pages[index];
                            final isLastPage = index == story.pages.length - 1;

                            return Card(
                              elevation: 5,
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                                side: const BorderSide(
                                    color: Color(0xFFB7935F), width: 1.5),
                              ),
                              color: Theme.of(context)
                                  .scaffoldBackgroundColor
                                  .withValues(alpha: 0.95),
                              child: Padding(
                                padding: const EdgeInsets.all(20.0),
                                child: SingleChildScrollView(
                                  child: Column(
                                    children: [
                                      // 1) عرض مشغل الفيديو الكرتوني إن وجد في الصفحة
                                      if (page.youtubeVideoId != null) ...[
                                        _StoryYoutubeWidget(
                                            videoId: page.youtubeVideoId!),
                                        const SizedBox(height: 16),
                                      ] else ...[
                                        // 2) عرض الصورة التوضيحية المصورة
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          child: Image.network(
                                            page.imagePath,
                                            height: 180,
                                            width: double.infinity,
                                            fit: BoxFit.cover,
                                            loadingBuilder:
                                                (context, child, progress) {
                                              if (progress == null) return child;
                                              return Container(
                                                height: 180,
                                                color: const Color(0xFFB7935F)
                                                    .withValues(alpha: 0.1),
                                                child: const Center(
                                                  child:
                                                      CircularProgressIndicator(
                                                    color: Color(0xFFB7935F),
                                                  ),
                                                ),
                                              );
                                            },
                                            errorBuilder:
                                                (context, error, stack) {
                                              return Container(
                                                padding:
                                                    const EdgeInsets.all(16),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFFB7935F)
                                                      .withValues(alpha: 0.12),
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                ),
                                                child: Image.asset(
                                                  'assets/images/qur2an_screen_logo.png',
                                                  height: 140,
                                                  fit: BoxFit.contain,
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                      ],

                                      // عنوان الجزء
                                      Text(
                                        page.title,
                                        style: GoogleFonts.elMessiri(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          color: const Color(0xFFB7935F),
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                      const Divider(
                                          color: Color(0xFFB7935F), height: 24),

                                      // نص القصة الميسر للأطفال
                                      Text(
                                        page.content,
                                        style: GoogleFonts.cairo(
                                          fontSize: 18,
                                          height: 1.9,
                                          fontWeight: FontWeight.w600,
                                          color: Theme.of(context)
                                              .textTheme
                                              .bodyLarge
                                              ?.color,
                                        ),
                                        textAlign: TextAlign.justify,
                                      ),

                                      // قسم الدروس والعبر في الصفحة الأخيرة
                                      if (isLastPage) ...[
                                        const SizedBox(height: 24),
                                        Container(
                                          padding: const EdgeInsets.all(16),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFB7935F)
                                                .withValues(alpha: 0.12),
                                            borderRadius:
                                                BorderRadius.circular(16),
                                            border: Border.all(
                                                color: const Color(0xFFB7935F),
                                                width: 1),
                                          ),
                                          child: Column(
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  const Icon(
                                                      Icons.auto_awesome,
                                                      color: Color(0xFFB7935F)),
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    'ماذا نتعلم من القصة؟',
                                                    style: GoogleFonts.elMessiri(
                                                      fontSize: 18,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: const Color(
                                                          0xFFB7935F),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 10),
                                              ...story.lessons.map(
                                                (lesson) => Padding(
                                                  padding: const EdgeInsets
                                                      .symmetric(vertical: 4),
                                                  child: Row(
                                                    children: [
                                                      const Icon(
                                                          Icons.star_rounded,
                                                          color: Color(
                                                              0xFFB7935F),
                                                          size: 18),
                                                      const SizedBox(width: 8),
                                                      Expanded(
                                                        child: Text(
                                                          lesson,
                                                          style:
                                                              GoogleFonts.cairo(
                                                            fontSize: 14,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      // أزرار التنقل بين صفحات القصة
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            ElevatedButton.icon(
                              onPressed: _currentPage > 0
                                  ? () {
                                      _pageController.previousPage(
                                        duration:
                                            const Duration(milliseconds: 300),
                                        curve: Curves.easeInOut,
                                      );
                                    }
                                  : null,
                              icon: const Icon(Icons.arrow_back_rounded,
                                  color: Colors.white),
                              label: Text(
                                'السابقة',
                                style: GoogleFonts.cairo(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFB7935F),
                              ),
                            ),
                            ElevatedButton.icon(
                              onPressed: _currentPage < story.pages.length - 1
                                  ? () {
                                      _pageController.nextPage(
                                        duration:
                                            const Duration(milliseconds: 300),
                                        curve: Curves.easeInOut,
                                      );
                                    }
                                  : null,
                              icon: const Icon(Icons.arrow_forward_rounded,
                                  color: Colors.white),
                              label: Text(
                                'التالية',
                                style: GoogleFonts.cairo(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFB7935F),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// ويدجت مشغّل فيديو يوتيوب المدمج داخل القصة المصورة
class _StoryYoutubeWidget extends StatefulWidget {
  final String videoId;
  const _StoryYoutubeWidget({required this.videoId});

  @override
  State<_StoryYoutubeWidget> createState() => _StoryYoutubeWidgetState();
}

class _StoryYoutubeWidgetState extends State<_StoryYoutubeWidget> {
  late YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      initialVideoId: widget.videoId,
      flags: const YoutubePlayerFlags(
        autoPlay: false,
        mute: false,
        isLive: false,
        enableCaption: false,
      ),
    );
  }

  void _openYoutubeApp() async {
    final url = Uri.parse('https://www.youtube.com/watch?v=${widget.videoId}');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFB7935F), width: 1.5),
            ),
            child: YoutubePlayer(
              controller: _controller,
              showVideoProgressIndicator: true,
              progressIndicatorColor: const Color(0xFFB7935F),
              progressColors: const ProgressBarColors(
                playedColor: Color(0xFFB7935F),
                handleColor: Color(0xFFB7935F),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: _openYoutubeApp,
          icon: const Icon(Icons.open_in_new_rounded,
              color: Color(0xFFB7935F), size: 18),
          label: Text(
            'فتح الفيديو الكرتوني على تطبيق يوتيوب 🎬',
            style: GoogleFonts.cairo(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: const Color(0xFFB7935F),
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }
}