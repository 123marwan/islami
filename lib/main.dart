import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:islami/provider/provider.dart';
import 'package:provider/provider.dart';
import 'color/color.dart';
import 'home/home.dart';
import 'home/suraquran.dart';
import 'home/hadithDetails.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/language',
      fallbackLocale: const Locale('en'),

      child: ChangeNotifierProvider(
        create: (context) => LocaleProvider(),
        child: const MyApp(),   // المشكلة كانت هنا
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {

    var localeProvider = Provider.of<LocaleProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,

      initialRoute: Homescreen.routename,

      routes: {
        Homescreen.routename: (context) => Homescreen(),
        Suraquran.routeName: (context) => const Suraquran(),
        HadithDetails.routeName: (context) => const HadithDetails(),
      },

      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,

      locale: localeProvider.currentLocale,

      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: localeProvider.themeMode,
    );
  }
}