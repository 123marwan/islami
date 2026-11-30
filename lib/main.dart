import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:provider/provider.dart';

import 'color/color.dart';
import 'core/services/prayer_times_service.dart';
import 'core/services/settings_service.dart';
import 'home/hadithDetails.dart';
import 'home/home.dart';
import 'home/suraquran.dart';
import 'provider/provider.dart';
import 'screens/story_reader_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.islami.radio.channel.audio',
    androidNotificationChannelName: 'إذاعة القرآن الكريم',
    androidNotificationOngoing: true,
    androidStopForegroundOnPause: true,
  );
  final settings = await SettingsService.create();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/language',
      fallbackLocale: const Locale('ar'),
      startLocale: Locale(settings.getLanguageCode()),
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (context) => LocaleProvider(settings)),
          ChangeNotifierProvider(
            create: (context) => PrayerTimesService()
              ..init(
                adhanEnabled: settings.getAdhanEnabled(),
                notificationsEnabled: settings.getNotificationsEnabled(),
              )),
        ],
        child: const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final localeProvider = Provider.of<LocaleProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: Homescreen.routename,
      routes: {
        Homescreen.routename: (context) => const Homescreen(),
        Suraquran.routeName: (context) => const Suraquran(),
        HadithDetails.routeName: (context) => const HadithDetails(),
        StoryReaderScreen.routeName: (context) => const StoryReaderScreen(),
      },
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      localizationsDelegates: context.localizationDelegates,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: localeProvider.themeMode,
    );
  }
}
