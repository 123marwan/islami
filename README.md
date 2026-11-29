# Islami App

An Islamic companion app for Android built with Flutter: read the Holy Quran, listen to recitations, follow prayer times with adhan alerts, count tasbeeh, read hadith, listen to Quran radio, and find the Qibla direction.

## Features

- **Quran (المصحف):** browse all 114 surahs with instant Arabic search that handles spelling variants (e.g. يس / ياسين); read a surah with verse numbers and swipe horizontally to move between surahs; tap a verse number to see its tafsir and word meanings (needs internet).
- **Recitation (تلاوة):** stream surah recitations from a reciter you choose (mp3quran.net API), playing one surah or running through them in order.
- **Azkar & Tasbeeh (أذكار):** dhikr and dua list with a tap counter, reset and navigation between items, and the option to fetch more duas online.
- **Prayer times (الصلاة):** prayer times calculated from your GPS location (Egyptian calculation method, Shafi madhab) with a default Cairo fallback when location is unavailable, per-prayer minute adjustments to match your local mosque, adhan and notification toggles, a test-adhan button, and scheduled prayer alerts through local notifications.
- **More (المزيد):** hadith collection (bundled offline with online refresh), Qibla compass, live Quran radio, and settings for Arabic/English and light/dark/system theme, saved locally.

## Tech stack

Flutter / Dart, Provider (state management), easy_localization, shared_preferences, geolocator + adhan + flutter_compass (location, prayer times, Qibla), flutter_local_notifications + timezone + flutter_timezone (prayer alerts), audioplayers + just_audio (recitation and radio), http (online content).

## Run it

```bash
flutter pub get
flutter run
```

Requires the Flutter SDK (Dart ^3.11) and an Android device or emulator. The app uses location, notification and exact-alarm permissions for prayer times and alerts.

## Screenshots

| Mushaf | Surah reading | Recitation | Tasbeeh | Prayer times |
| --- | --- | --- | --- | --- |
| ![Mushaf surah list](screenshots/mushaf-list.jpg) | ![Reading Surah Al-Baqarah](screenshots/surah-reading.jpg) | ![Recitation player](screenshots/recitation.jpg) | ![Tasbeeh counter](screenshots/tasbeeh.jpg) | ![Prayer times](screenshots/prayer-times.jpg) |

---

# Islami App

تطبيق إسلامي مبني بـ **Flutter** يهدف إلى تقديم تجربة بسيطة وشاملة للقرآن والأذكار والأحاديث ومواقيت الصلاة.

## أهم المميزات

### القرآن الكريم
- عرض قائمة السور مع **بحث فوري** باسم السورة (يدعم تطبيع الكتابة العربية مثل: يس/ياسين).
- إصلاح فتح السورة الصحيحة من القائمة (حل مشكلة index off-by-one) سواء في العرض العادي أو أثناء البحث.
- قراءة السورة مع **تنقّل أفقي بين السور** (PageView).
- عرض الآيات بترقيم واضح، والضغط على رقم الآية لعرض **تفسير الآية** و**معاني الكلمات** (عند توفر الاتصال بالمصادر).

### التلاوة الصوتية
- تبويب لتشغيل تلاوة السور.
- اختيار القارئ/الشيخ وتشغيل سورة محددة أو تشغيل متسلسل.

### الأذكار والسبحة
- أذكار/أدعية متنوعة مع عداد وتصفير وتنقّل.
- إمكانية تحديث/جلب أدعية إضافية من الإنترنت عند توفره.

### مواقيت الصلاة والأذان
- حساب مواقيت الصلاة حسب الموقع (GPS) مع بديل افتراضي عند تعذر الموقع.
- استخدام طريقة الحساب المصرية مع عرض التوقيت المحلي.
- **ضبط دقيق بالدقائق** لكل صلاة وحفظ الإعداد.
- إعادة حساب المواقيت تلقائياً عند تغيّر اليوم.
- جدولة تنبيهات/إشعارات مواقيت الصلاة باستخدام الإشعارات المحلية، مع دعم الصلاحيات المطلوبة للتنبيهات الدقيقة (Exact Alarms) وتحسينات للموثوقية.
- زر تجربة صوت الأذان داخل التطبيق.

> ملاحظة: موثوقية التنبيه عند إغلاق التطبيق تعتمد على إعدادات Android (الإشعارات، المنبّهات الدقيقة، واستثناء تحسين البطارية). تشغيل أذان صوتي كامل مخصص في الخلفية قد يحتاج إعدادات/موارد إضافية حسب الجهاز.

### القبلة
- شاشة اتجاه القبلة باستخدام الموقع والحساسات مع بديل/رسائل واضحة عند عدم توفر البوصلة.

### الأحاديث
- عرض الأحاديث مع دعم حقل الشرح/التفسير في نموذج العرض.
- إمكانية تحديث/جلب أحاديث إضافية من الإنترنت (best effort).

### الراديو
- تشغيل إذاعة القرآن الكريم.
- تحسين الاستمرارية عبر خدمة راديو Singleton لتقليل التوقف عند التنقل بين الشاشات، مع إعداد AudioContext مناسب.

### الإعدادات
- اختيار اللغة (العربية/الإنجليزية).
- اختيار المظهر (فاتح/داكن/حسب النظام).
- حفظ الإعدادات محلياً واسترجاعها بعد إعادة فتح التطبيق.

## التقنيات والحزم المستخدمة
- Flutter / Dart
- Provider (إدارة الحالة)
- easy_localization (الترجمة)
- shared_preferences (حفظ الإعدادات)
- geolocator / adhan / flutter_compass (الموقع، المواقيت، القبلة)
- flutter_local_notifications / timezone / flutter_timezone (إشعارات المواقيت)
- audioplayers / just_audio (الصوت والراديو/التلاوة)
- http (جلب البيانات من الإنترنت عند الحاجة)

## التشغيل

```bash
flutter pub get
flutter run
```

للتشغيل على Android:
```bash
flutter run -d <device-id>
```

## أذونات Android المهمة
- الموقع: لحساب مواقيت الصلاة واتجاه القبلة بدقة.
- الإشعارات: لتنبيهات الصلاة.
- المنبّهات الدقيقة/الاستيقاظ (حسب إصدار Android): لتحسين موثوقية التنبيهات في وقتها.

## ملاحظات
- بعض الميزات تعتمد على الاتصال بالإنترنت (التفسير/معاني الكلمات، جلب الأدعية/الأحاديث، بعض مصادر الصوت).
- تم الحفاظ قدر الإمكان على الميزات العاملة الموجودة مسبقاً أثناء التطوير (مثل التلاوة والأذكار والتفسير عند الضغط على الآية).
