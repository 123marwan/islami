import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/prophet_story_model.dart';
import 'story_reader_screen.dart';

/// شاشة وعرض قصص الأنبياء المصورة والمدعومة بالفيديو للأطفال (ProphetStoriesScreen)
class ProphetStoriesScreen extends StatefulWidget {
  const ProphetStoriesScreen({super.key});

  @override
  State<ProphetStoriesScreen> createState() => _ProphetStoriesScreenState();
}

class _ProphetStoriesScreenState extends State<ProphetStoriesScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final stories = ProphetStoryModel.stories.where((s) {
      return s.prophetName.contains(_searchQuery) ||
          s.title.contains(_searchQuery);
    }).toList();

    return SafeArea(
      child: Column(
        children: [
          const SizedBox(height: 8),

          // حقل البحث
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: TextField(
              onChanged: (val) {
                setState(() => _searchQuery = val.trim());
              },
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              decoration: InputDecoration(
                hintText: 'ابحث عن قصة نبي من الأنبياء...',
                hintStyle: GoogleFonts.cairo(fontSize: 14),
                prefixIcon: const Icon(Icons.search, color: Color(0xFFB7935F)),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                filled: true,
                fillColor: const Color(0xFFB7935F).withValues(alpha: 0.1),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: const BorderSide(color: Color(0xFFB7935F)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide:
                      const BorderSide(color: Color(0xFFB7935F), width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide:
                      const BorderSide(color: Color(0xFFB7935F), width: 2),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          const Divider(thickness: 2, color: Color(0xFFB7935F)),

          // شبكة بطاقات قصص الأنبياء للأطفال
          Expanded(
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: stories.isEmpty
                  ? Center(
                      child: Text(
                        'لا توجد قصة بهذا الاسم',
                        style: GoogleFonts.cairo(
                          fontSize: 16,
                          color: const Color(0xFFB7935F),
                        ),
                      ),
                    )
                  : Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 850),
                        child: ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: stories.length,
                          itemBuilder: (context, index) {
                            final story = stories[index];

                            return Card(
                              elevation: 4,
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                                side: const BorderSide(
                                    color: Color(0xFFB7935F), width: 1.2),
                              ),
                              child: InkWell(
                                onTap: () {
                                  Navigator.pushNamed(
                                    context,
                                    StoryReaderScreen.routeName,
                                    arguments: story,
                                  );
                                },
                                borderRadius: BorderRadius.circular(20),
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Row(
                                    children: [
                                      // صورة الغلاف المصورة
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(16),
                                        child: Image.network(
                                          story.coverImage,
                                          height: 80,
                                          width: 80,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stack) {
                                            return Container(
                                              height: 80,
                                              width: 80,
                                              padding: const EdgeInsets.all(8),
                                              color: const Color(0xFFB7935F)
                                                  .withValues(alpha: 0.12),
                                              child: Image.asset(
                                                'assets/images/qur2an_screen_logo.png',
                                                fit: BoxFit.contain,
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                      const SizedBox(width: 16),

                                      // تفاصيل القصة
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              story.prophetName,
                                              style: GoogleFonts.elMessiri(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                color: const Color(0xFFB7935F),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              story.summary,
                                              style: GoogleFonts.cairo(
                                                fontSize: 12,
                                                color: Colors.grey[800],
                                                height: 1.5,
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 8),
                                            Row(
                                              children: [
                                                const Icon(
                                                    Icons.play_circle_fill,
                                                    size: 18,
                                                    color: Color(0xFFB7935F)),
                                                const SizedBox(width: 6),
                                                Text(
                                                  'اقرأ وفيديو كرتوني 🎬📖',
                                                  style: GoogleFonts.cairo(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                    color:
                                                        const Color(0xFFB7935F),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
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