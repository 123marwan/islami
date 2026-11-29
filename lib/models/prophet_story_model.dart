/// نموذج صفحة القصة المصورة والفيديو للأطفال (StoryPage)
class StoryPage {
  final int pageNumber;
  final String title;
  final String content;
  final String imagePath;
  final String? youtubeVideoId; // معرف فيديو يوتيوب للقصة الكرتونية

  const StoryPage({
    required this.pageNumber,
    required this.title,
    required this.content,
    required this.imagePath,
    this.youtubeVideoId,
  });
}

/// نموذج قصة النبي المصورة والمجهزة بملخص فيديو للأطفال (ProphetStoryModel)
class ProphetStoryModel {
  final int id;
  final String prophetName;
  final String title;
  final String summary;
  final String coverImage;
  final String? mainVideoId; // فيديو كرتوني كامل للقصة
  final List<StoryPage> pages;
  final List<String> lessons;

  const ProphetStoryModel({
    required this.id,
    required this.prophetName,
    required this.title,
    required this.summary,
    required this.coverImage,
    this.mainVideoId,
    required this.pages,
    required this.lessons,
  });

  /// قصص الأنبياء المصورة والشيقة مع فيديوهات تفاعلية للأطفال
  static const List<ProphetStoryModel> stories = [
    ProphetStoryModel(
      id: 1,
      prophetName: "قصة سيدنا آدم عليه السلام",
      title: "أبو البشرية وبداية الخلق",
      summary: "قصة خلق سيدنا آدم، وعيشه في الجنة، والتوبة وطاعة الله عز وجل.",
      coverImage:
          "https://images.unsplash.com/photo-1519817650390-64a93db51149?w=800&auto=format&fit=crop",
      mainVideoId: "gL790R7h5c0",
      lessons: [
        "طاعة الله عز وجل في كل وقت",
        "المبادرة بالتوبة والاستغفار فوراً عند الخطأ",
        "التواضع وعدم الكبر والحسد"
      ],
      pages: [
        StoryPage(
          pageNumber: 1,
          title: "خلق أصل البشرية",
          content:
              "خلق الله سبحانه وتعالى سيدنا آدم من تراب الأرض، وعلمه أسماء كل شيء في الكون من طيور وأشجار ومخلوقات، وجعله أبو البشر وأول الأنبياء.",
          imagePath:
              "https://images.unsplash.com/photo-1518709268805-4e9042af9f23?w=800&auto=format&fit=crop",
        ),
        StoryPage(
          pageNumber: 2,
          title: "نعيم الجنة والفيديو الكرتوني",
          content:
              "سكن سيدنا آدم وزوجته حواء في الجنة الجميلة يأكلان من ثمارها النضرة والطيبة بالهناء والسرور. شاهد الفيديو الكرتوني التعليمي للقصة أدناه:",
          imagePath:
              "https://images.unsplash.com/photo-1519817650390-64a93db51149?w=800&auto=format&fit=crop",
          youtubeVideoId: "gL790R7h5c0",
        ),
        StoryPage(
          pageNumber: 3,
          title: "التوبة والنزول إلى الأرض",
          content:
              "عندما أخطأ سيدنا آدم بادر بالاستغفار قائلاً: (رَبَّنَا ظَلَمْنَا أَنفُسَنَا...) فتقبل الله توبته ورحِمه وجعله خليفة في الأرض ليعمرها بالخير.",
          imagePath:
              "https://images.unsplash.com/photo-1509316975850-ff9c5deb0cd9?w=800&auto=format&fit=crop",
        ),
      ],
    ),
    ProphetStoryModel(
      id: 2,
      prophetName: "قصة سيدنا نوح عليه السلام",
      title: "السفينة الكبيرة وطوفان النجاة",
      summary: "قصة بناء السفينة العجيبة والصبر على الدعوة والإيمان بالله.",
      coverImage:
          "https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800&auto=format&fit=crop",
      mainVideoId: "3eI2S2_K_aM",
      lessons: [
        "الصبر المستمر على عمل الخير",
        "طاعة الله تحمينا وتنجينا من المَخاطر",
        "الرفق بالحيوانات والطيور"
      ],
      pages: [
        StoryPage(
          pageNumber: 1,
          title: "الدعوة بالصبر واللين",
          content:
              "ظل سيدنا نوح عليه السلام يدعو قومه إلى عبادة الله الواحد الأحد مئات السنين بصبر ومحبة دون أن يضعف أو ييأس.",
          imagePath:
              "https://images.unsplash.com/photo-1509316975850-ff9c5deb0cd9?w=800&auto=format&fit=crop",
        ),
        StoryPage(
          pageNumber: 2,
          title: "بناء السفينة والملخص الكرتوني",
          content:
              "أمر الله سيدنا نوحاً ببناء سفينة ضخمة وقوية، فجمع الأخشاب وبدأ بالبناء بتوفيق الله. شاهد القصة الكرتونية كالتالي:",
          imagePath:
              "https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800&auto=format&fit=crop",
          youtubeVideoId: "3eI2S2_K_aM",
        ),
        StoryPage(
          pageNumber: 3,
          title: "طوفان النجاة والسلام",
          content:
              "جمع سيدنا نوح في السفينة المؤمنين ومن كل زوجين اثنين من الحيوانات والطيور، واستقرت السفينة بسلام ورحمة من الله.",
          imagePath:
              "https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800&auto=format&fit=crop",
        ),
      ],
    ),
    ProphetStoryModel(
      id: 3,
      prophetName: "قصة سيدنا إبراهيم عليه السلام",
      title: "خليل الرحمن وبناء الكعبة المشرفة",
      summary: "قصة الشجاعة وحب الله وبناء بيت الله الحرام مع ابنه إسماعيل.",
      coverImage:
          "https://images.unsplash.com/photo-1591604466107-ec97de577aff?w=800&auto=format&fit=crop",
      mainVideoId: "Dk_h1-fP2U0",
      lessons: [
        "التوكل على الله وحبه فوق كل شيء",
        "بر الوالدين وطاعتهما في الحق",
        "تعمير المساجد والمحافظة على الصلاة"
      ],
      pages: [
        StoryPage(
          pageNumber: 1,
          title: "البحث عن الخالق العظيم",
          content:
              "تفكر سيدنا إبراهيم في ملكوت السماوات والأرض وعلم بحكمته وعقله أن الله وحده هو الخالق الرازق المعبود.",
          imagePath:
              "https://images.unsplash.com/photo-1518709268805-4e9042af9f23?w=800&auto=format&fit=crop",
        ),
        StoryPage(
          pageNumber: 2,
          title: "بناء الكعبة الشريفة وفيديو القصة",
          content:
              "تعاون سيدنا إبراهيم مع ابنه البار سيدنا إسماعيل في رفع جدران الكعبة المشرفة بمكة المكرمة ودعوا الله أن يتقبل منهما.",
          imagePath:
              "https://images.unsplash.com/photo-1591604466107-ec97de577aff?w=800&auto=format&fit=crop",
          youtubeVideoId: "Dk_h1-fP2U0",
        ),
      ],
    ),
    ProphetStoryModel(
      id: 4,
      prophetName: "قصة سيدنا يوسف عليه السلام",
      title: "أحسن القصص والأمانة والعفو",
      summary:
          "قصة الرؤيا الجذابة والصبر على الابتلاء والعفو والتسامح مع الإخوة.",
      coverImage:
          "https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?w=800&auto=format&fit=crop",
      mainVideoId: "s3G9IeL40Y0",
      lessons: [
        "الصبر الجميل عند الشدائد يتبعه الفرج",
        "الأمانة وحفظ السر والأخلاق",
        "التسامح والعفو عند المقدرة"
      ],
      pages: [
        StoryPage(
          pageNumber: 1,
          title: "الرؤيا المنامية المبشرة",
          content:
              "رأى سيدنا يوسف في منامه أحد عشر كوكباً والشمس والقمر له ساجدين، فنصحه والده يعقوب بحفظ السر واستبشر بفضله.",
          imagePath:
              "https://images.unsplash.com/photo-1518709268805-4e9042af9f23?w=800&auto=format&fit=crop",
        ),
        StoryPage(
          pageNumber: 2,
          title: "عزيز مصر وفيديو القصة المصورة",
          content:
              "صبر سيدنا يوسف بتوكل وأمانة حتى أصبح مسؤولاً عن خزائن مصر، وأدار خيراتها بذكاء وعدل. شاهد الفيديو الكرتوني القصير:",
          imagePath:
              "https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?w=800&auto=format&fit=crop",
          youtubeVideoId: "s3G9IeL40Y0",
        ),
        StoryPage(
          pageNumber: 3,
          title: "العفو والتسامح المدهش",
          content:
              "عندما جاءه إخوته عفا عنهم بكل حب وقال: (لا تَثْرِيبَ عَلَيْكُمُ الْيَوْمَ يَغْفِرُ اللَّهُ لَكُمْ) واجتمعت الأسرة بنعيم وسلام.",
          imagePath:
              "https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?w=800&auto=format&fit=crop",
        ),
      ],
    ),
    ProphetStoryModel(
      id: 5,
      prophetName: "قصة سيدنا يونس عليه السلام",
      title: "صاحب الحوت والتسبيح في الظلمات",
      summary: "قصة الدعاء الخاشع في بطن الحوت واستجابة الله وتفريج الكرب.",
      coverImage:
          "https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800&auto=format&fit=crop",
      mainVideoId: "xR_r0_gqXgI",
      lessons: [
        "كثرة الذكر والتسبيح تنجي من الشدائد",
        "الرجوع والاعتراف بالخطأ لله",
        "عدم اليأس والأمل دائماً برحمة الله"
      ],
      pages: [
        StoryPage(
          pageNumber: 1,
          title: "في ظلمات أعماق البحر",
          content:
              "التقم الحوت سيدنا يونس عليه السلام في البحر، ونادى في الظلمات: (لَّا إِلَٰهَ إِلَّا أَنتَ سُبْحَانَكَ إِنِّي كُنتُ مِنَ الظَّالِمِينَ).",
          imagePath:
              "https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800&auto=format&fit=crop",
        ),
        StoryPage(
          pageNumber: 2,
          title: "الفرَج والملخص الكرتوني",
          content:
              "استجاب الله لدعاء سيدنا يونس وأمر الحوت بإلقائه بسلام، وأنبت عليه شجرة يقطين وعاد لدعوة قومه فآمنوا أجمعون. شاهد الفيديو:",
          imagePath:
              "https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800&auto=format&fit=crop",
          youtubeVideoId: "xR_r0_gqXgI",
        ),
      ],
    ),
    ProphetStoryModel(
      id: 6,
      prophetName: "قصة خاتم الأنبياء محمد ﷺ",
      title: "سيد الأولين والآخرين والرحمة المهداة",
      summary: "قصة مولد ونبوة وخلق النبي المصطفى محمد صلى الله عليه وسلم.",
      coverImage:
          "https://images.unsplash.com/photo-1564507592333-c60657eea523?w=800&auto=format&fit=crop",
      mainVideoId: "A3O82R2gX2A",
      lessons: [
        "محبة واقتداء بسيدنا محمد ﷺ",
        "الصادق الأمين في كل الأقوال والأفعال",
        "الرحمة والمحبة والأخلاق الفاضلة مع الجميع"
      ],
      pages: [
        StoryPage(
          pageNumber: 1,
          title: "الصادق الأمين بمكة",
          content:
              "نشأ سيدنا محمد ﷺ بمكة المكرمة معروفاً بين الناس بالصادق الأمين لحسن خلقه وصدقه وأمانته العظيمة.",
          imagePath:
              "https://images.unsplash.com/photo-1591604466107-ec97de577aff?w=800&auto=format&fit=crop",
        ),
        StoryPage(
          pageNumber: 2,
          title: "الرحمة المهداة والفيديو الكرتوني",
          content:
              "نزل جبريل بالقرآن الكريم، ونشر النبي ﷺ الإسلام بالرحمة والمحبة والأخلاق العالية للعالمين أجمعين. شاهد ملخص الفيديو الكرتوني:",
          imagePath:
              "https://images.unsplash.com/photo-1564507592333-c60657eea523?w=800&auto=format&fit=crop",
          youtubeVideoId: "A3O82R2gX2A",
        ),
      ],
    ),
  ];
}