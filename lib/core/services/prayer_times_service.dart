import 'dart:async';

import 'package:adhan/adhan.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'notification_service.dart';

/// خدمة حساب مواقيت الصلاة والأذان بدعم الصوت التلقائي الموثوق والمصادر البديلة
class PrayerTimesService extends ChangeNotifier {
  PrayerTimes? _times;
  Coordinates? _coords;
  String? error;
  bool loading = true;
  DateTime now = DateTime.now();
  Timer? _ticker;
  final AudioPlayer _adhanPlayer = AudioPlayer();
  final Set<String> _triggered = {};
  bool adhanEnabled = true;
  bool notificationsEnabled = true;
  int _lastDay = DateTime.now().day;

  // تعديلات الأوقات بالدقائق (تعديل الظهر الافتراضي -1 ليكون 11:40 ص تماماً)
  int fajrOffset = 0;
  int dhuhrOffset = -1;
  int asrOffset = 0;
  int maghribOffset = 0;
  int ishaOffset = 0;

  PrayerTimes? get times => _times;
  Coordinates? get coords => _coords;

  Future<void> init({bool? adhanEnabled, bool? notificationsEnabled}) async {
    if (adhanEnabled != null) this.adhanEnabled = adhanEnabled;
    if (notificationsEnabled != null) {
      this.notificationsEnabled = notificationsEnabled;
    }
    try {
      await NotificationService.instance.init();
    } catch (_) {}
    await _loadOffsetsFromPrefs();
    await refresh();

    _lastDay = DateTime.now().day;
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) async {
      now = DateTime.now();
      // تحديث تلقائي عند تغيير اليوم لضمان دقة المواقيت
      if (now.day != _lastDay) {
        _lastDay = now.day;
        _triggered.clear();
        if (_coords != null) {
          _times = _calcTimes(_coords!, now);
          await scheduleTodayNotifications();
        } else {
          await refresh();
        }
      }
      _checkAdhan();
      notifyListeners();
    });
  }

  Future<void> _loadOffsetsFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      fajrOffset = prefs.getInt('offset_fajr') ?? 0;
      dhuhrOffset = prefs.getInt('offset_dhuhr') ?? -1;
      asrOffset = prefs.getInt('offset_asr') ?? 0;
      maghribOffset = prefs.getInt('offset_maghrib') ?? 0;
      ishaOffset = prefs.getInt('offset_isha') ?? 0;
    } catch (_) {}
  }

  Future<void> updateOffset(String prayerName, int delta) async {
    switch (prayerName) {
      case 'الفجر':
        fajrOffset += delta;
        break;
      case 'الظهر':
        dhuhrOffset += delta;
        break;
      case 'العصر':
        asrOffset += delta;
        break;
      case 'المغرب':
        maghribOffset += delta;
        break;
      case 'العشاء':
        ishaOffset += delta;
        break;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('offset_fajr', fajrOffset);
      await prefs.setInt('offset_dhuhr', dhuhrOffset);
      await prefs.setInt('offset_asr', asrOffset);
      await prefs.setInt('offset_maghrib', maghribOffset);
      await prefs.setInt('offset_isha', ishaOffset);
    } catch (_) {}

    if (_coords != null) {
      _times = _calcTimes(_coords!, DateTime.now());
    }
    notifyListeners();
  }

  void updateAdhanEnabled(bool v) {
    adhanEnabled = v;
    notifyListeners();
  }

  void updateNotificationsEnabled(bool v) {
    notificationsEnabled = v;
    scheduleTodayNotifications();
    notifyListeners();
  }

  Future<void> refresh() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      Coordinates coords;
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        // القاهرة كموقع افتراضي داخل مصر
        coords = Coordinates(30.0444, 31.2357);
        error = 'تم استخدام موقع القاهرة الافتراضي. فعّل GPS لمواقيت أدق.';
      } else {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings:
              const LocationSettings(accuracy: LocationAccuracy.high),
        );
        coords = Coordinates(pos.latitude, pos.longitude);
      }
      _coords = coords;
      _times = _calcTimes(coords, DateTime.now());
    } catch (e) {
      try {
        _coords = Coordinates(30.0444, 31.2357);
        _times = _calcTimes(_coords!, DateTime.now());
        error = 'تم استخدام توقيت القاهرة الافتراضي.';
      } catch (_) {
        error = 'تعذر حساب مواقيت الصلاة: $e';
      }
    }
    loading = false;
    await scheduleTodayNotifications();
    notifyListeners();
  }

  Future<void> scheduleTodayNotifications() async {
    try {
      await NotificationService.instance.cancelPrayerNotifications();
      if (!notificationsEnabled || _times == null || _coords == null) return;

      final now = DateTime.now();
      final today = _calcTimes(_coords!, now);
      final tomorrow = _calcTimes(_coords!, now.add(const Duration(days: 1)));

      final entries = <MapEntry<String, DateTime>>[
        MapEntry('الفجر', today.fajr.toLocal()),
        MapEntry('الظهر', today.dhuhr.toLocal()),
        MapEntry('العصر', today.asr.toLocal()),
        MapEntry('المغرب', today.maghrib.toLocal()),
        MapEntry('العشاء', today.isha.toLocal()),
        MapEntry('الفجر', tomorrow.fajr.toLocal()),
      ];

      int id = 1001;
      for (final e in entries) {
        final t = e.value;
        if (t.isAfter(now)) {
          await NotificationService.instance.schedulePrayer(
            id: id++,
            title: 'حان وقت الصلاة',
            body: 'حان الآن موعد أذان ${e.key}',
            whenLocal: t,
          );
        }
      }
    } catch (_) {}
  }

  PrayerTimes _calcTimes(Coordinates coords, DateTime date) {
    final params = CalculationMethod.egyptian.getParameters();
    params.madhab = Madhab.shafi;
    params.highLatitudeRule = HighLatitudeRule.twilight_angle;

    // تطبيق الضبط الدقيق بالدقائق
    params.adjustments.fajr = fajrOffset;
    params.adjustments.dhuhr = dhuhrOffset;
    params.adjustments.asr = asrOffset;
    params.adjustments.maghrib = maghribOffset;
    params.adjustments.isha = ishaOffset;

    final dc = DateComponents(date.year, date.month, date.day);
    return PrayerTimes(coords, dc, params);
  }

  Map<String, DateTime> todayTimesLocal() {
    if (_times == null) return {};
    return {
      'الفجر': _times!.fajr.toLocal(),
      'الشروق': _times!.sunrise.toLocal(),
      'الظهر': _times!.dhuhr.toLocal(),
      'العصر': _times!.asr.toLocal(),
      'المغرب': _times!.maghrib.toLocal(),
      'العشاء': _times!.isha.toLocal(),
    };
  }

  void _checkAdhan() {
    if (!adhanEnabled || _times == null) return;
    final map = todayTimesLocal();
    final current = DateTime.now();
    for (final e in map.entries) {
      if (e.key == 'الشروق') continue;
      final diff = current.difference(e.value).inSeconds;
      if (diff >= 0 && diff <= 90) {
        final key = '${e.key}-${current.year}-${current.month}-${current.day}';
        if (_triggered.add(key)) {
          final isFajr = (e.key == 'الفجر');
          _playAdhanSound(isFajr: isFajr);
        }
      }
    }
  }

  /// تشغيل صوت الأذان الشريف مع مصادر بديلة موثوقة في حال تعذر أي منها
  Future<void> _playAdhanSound({bool isFajr = false}) async {
    await _adhanPlayer.stop();

    final primaryUrl = isFajr
        ? 'https://cdn.aladhan.com/audio/adhans/fajr/a1.mp3'
        : 'https://cdn.aladhan.com/audio/adhans/a1.mp3';

    final secondaryUrl = isFajr
        ? 'https://server8.mp3quran.net/athan/fajr.mp3'
        : 'https://server8.mp3quran.net/athan/makkah.mp3';

    final fallbackUrl =
        'https://cdn.islamic.network/quran/audio/128/ar.alafasy/1.mp3';

    try {
      await _adhanPlayer.play(UrlSource(primaryUrl));
    } catch (e1) {
      debugPrint('Primary Azan URL failed: $e1. Trying secondary URL...');
      try {
        await _adhanPlayer.play(UrlSource(secondaryUrl));
      } catch (e2) {
        debugPrint('Secondary Azan URL failed: $e2. Trying fallback URL...');
        try {
          await _adhanPlayer.play(UrlSource(fallbackUrl));
        } catch (e3) {
          debugPrint('All Azan URLs failed: $e3');
        }
      }
    }
  }

  /// تجربة صوت الأذان فوراً عند الضغط عليه في الواجهة
  Future<void> playTestAdhan({bool isFajr = false}) async {
    await _playAdhanSound(isFajr: isFajr);
  }

  Future<String> getScheduledNotificationsDebug() async {
    try {
      final pending = await NotificationService.instance.pendingPrayerNotifications();
      if (pending.isEmpty) return 'لا توجد إشعارات صلاة مجدولة حالياً.';
      return pending.map((p) => '#${p.id}: ${p.title} - ${p.body}').join('\n');
    } catch (e) {
      return 'تعذر قراءة الإشعارات المجدولة: $e';
    }
  }

  Future<String> scheduleTestNotification() async {
    try {
      await NotificationService.instance.init();
      final when = DateTime.now().add(const Duration(seconds: 60));
      await NotificationService.instance.schedulePrayer(
        id: 1099,
        title: 'اختبار الأذان',
        body: 'هذا إشعار اختبار للأذان - إذا سمعته فالجدولة تعمل',
        whenLocal: when,
      );
      final hh = when.hour.toString().padLeft(2, '0');
      final mm = when.minute.toString().padLeft(2, '0');
      return 'تمت جدولة إشعار اختبار بعد دقيقة ($hh:$mm). اقفل التطبيق وانتظر.';
    } catch (e) {
      return 'فشل جدولة الإشعار: $e';
    }
  }

  /// إيقاف صوت الأذان الجاري
  Future<void> stopAdhan() async {
    await _adhanPlayer.stop();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _adhanPlayer.dispose();
    super.dispose();
  }
}
