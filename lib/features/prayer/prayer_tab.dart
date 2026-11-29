import 'dart:ui' as ui;

import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/services/prayer_times_service.dart';
import '../../provider/provider.dart';

class PrayerTab extends StatelessWidget {
  const PrayerTab({super.key});

  String _fmt(DateTime dt) => DateFormat('hh:mm a', 'en').format(dt);

  String _prayerName(Prayer p) {
    switch (p) {
      case Prayer.fajr:
        return 'الفجر';
      case Prayer.sunrise:
        return 'الشروق';
      case Prayer.dhuhr:
        return 'الظهر';
      case Prayer.asr:
        return 'العصر';
      case Prayer.maghrib:
        return 'المغرب';
      case Prayer.isha:
        return 'العشاء';
      case Prayer.none:
        return '—';
    }
  }

  void _showAdjustDialog(BuildContext context, PrayerTimesService service) {
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: ui.TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            'الضبط الدقيق للمواقيت بالدقائق',
            style: GoogleFonts.elMessiri(
              fontWeight: FontWeight.bold,
              color: const Color(0xffB7935F),
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'يمكنك ضبط أوقات الصلوات بالدقيقة لمطابقة توقيت مسجدك المحلي بدقة 100%:',
                  style: GoogleFonts.cairo(fontSize: 13),
                ),
                const SizedBox(height: 12),
                _offsetRow(context, service, 'الفجر', service.fajrOffset),
                _offsetRow(context, service, 'الظهر', service.dhuhrOffset),
                _offsetRow(context, service, 'العصر', service.asrOffset),
                _offsetRow(context, service, 'المغرب', service.maghribOffset),
                _offsetRow(context, service, 'العشاء', service.ishaOffset),
              ],
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xffB7935F),
              ),
              child: Text(
                'تم الحفظ',
                style: GoogleFonts.cairo(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _offsetRow(
    BuildContext context,
    PrayerTimesService service,
    String name,
    int offset,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.remove_circle_outline,
                    color: Color(0xffB7935F)),
                onPressed: () => service.updateOffset(name, -1),
              ),
              Text(
                '${offset >= 0 ? '+' : ''}$offset دقيقة',
                style: GoogleFonts.cairo(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xffB7935F),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle_outline,
                    color: Color(0xffB7935F)),
                onPressed: () => service.updateOffset(name, 1),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<LocaleProvider>(context);
    final prayer = Provider.of<PrayerTimesService>(context);
    final times = prayer.times;

    Prayer? next;
    DateTime? nextTime;
    if (times != null) {
      next = times.nextPrayer();
      if (next == Prayer.none) {
        next = Prayer.fajr;
        nextTime =
            prayer.todayTimesLocal()['الفجر']?.add(const Duration(days: 1));
      } else {
        nextTime = times.timeForPrayer(next)?.toLocal();
      }
    }

    String countdown = '--:--:--';
    if (nextTime != null) {
      final diff = nextTime.difference(prayer.now);
      if (!diff.isNegative) {
        final h = diff.inHours;
        final m = diff.inMinutes % 60;
        final s = diff.inSeconds % 60;
        countdown =
            '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
      }
    }

    final map = prayer.todayTimesLocal();

    return Directionality(
      textDirection: ui.TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: prayer.loading
              ? const Center(
                  child: CircularProgressIndicator(color: Color(0xffB7935F)))
              : RefreshIndicator(
                  onRefresh: prayer.refresh,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'مواقيت الصلاة',
                            style: GoogleFonts.elMessiri(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xffB7935F),
                            ),
                          ),
                          IconButton(
                            tooltip: 'الضبط الدقيق بالدقائق',
                            icon: const Icon(Icons.tune_rounded,
                                color: Color(0xffB7935F), size: 26),
                            onPressed: () => _showAdjustDialog(context, prayer),
                          ),
                        ],
                      ),
                      if (prayer.error != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            prayer.error!,
                            style: GoogleFonts.cairo(color: Colors.orange[800]),
                          ),
                        ),
                      const SizedBox(height: 12),
                      if (times != null)
                        Card(
                          color: const Color(0xffB7935F),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Text(
                                  'الصلاة القادمة: ${_prayerName(next ?? Prayer.none)}',
                                  style: GoogleFonts.cairo(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  countdown,
                                  style: GoogleFonts.cairo(
                                    color: Colors.white,
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (nextTime != null)
                                  Text(
                                    'الوقت: ${_fmt(nextTime)}',
                                    style:
                                        GoogleFonts.cairo(color: Colors.white),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 12),
                      SwitchListTile(
                        title: Text(
                          'تشغيل الأذان تلقائياً',
                          style:
                              GoogleFonts.cairo(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          'صوت الأذان المباشر داخل التطبيق أثناء التصفح',
                          style: GoogleFonts.cairo(),
                        ),
                        value: settings.adhanEnabled,
                        onChanged: (v) async {
                          await settings.setAdhanEnabled(v);
                          prayer.updateAdhanEnabled(v);
                        },
                      ),
                      SwitchListTile(
                        title: Text(
                          'الإشعارات والمنبه',
                          style:
                              GoogleFonts.cairo(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          'جدولة تنبيهات وصوت الأذان الشريف كاملاً (تعمل حتى لو كان التطبيق مغلقاً تماماً)',
                          style: GoogleFonts.cairo(),
                        ),
                        value: settings.notificationsEnabled,
                        onChanged: (v) async {
                          await settings.setNotificationsEnabled(v);
                          prayer.updateNotificationsEnabled(v);
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.volume_up,
                            color: Color(0xffB7935F)),
                        title: Text('تجربة صوت الأذان (داخل التطبيق)',
                            style: GoogleFonts.cairo(
                                fontWeight: FontWeight.w600)),
                        onTap: prayer.playTestAdhan,
                      ),
                      ListTile(
                        leading: const Icon(Icons.alarm,
                            color: Color(0xffB7935F)),
                        title: Text('اختبار إشعار بعد دقيقة (حتى لو أقفلت التطبيق)',
                            style: GoogleFonts.cairo(
                                fontWeight: FontWeight.w600)),
                        subtitle: Text('اضغط ثم اقفل التطبيق وانتظر دقيقة', style: GoogleFonts.cairo(fontSize: 12)),
                        onTap: () async {
                          final msg = await prayer.scheduleTestNotification();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
                          }
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.notifications_active, color: Color(0xffB7935F)),
                        title: Text('عرض الإشعارات المجدولة', style: GoogleFonts.cairo(fontWeight: FontWeight.w600)),
                        onTap: () async {
                          final msg = await prayer.getScheduledNotificationsDebug();
                          if (context.mounted) {
                            showDialog(context: context, builder: (_) => AlertDialog(title: const Text('الإشعارات المجدولة'), content: SingleChildScrollView(child: Text(msg)), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('حسناً'))]));
                          }
                        },
                      ),
                      const SizedBox(height: 8),
                      if (map.isNotEmpty) ...[
                        _row('الفجر', map['الفجر']!),
                        _row('الشروق', map['الشروق']!),
                        _row('الظهر', map['الظهر']!),
                        _row('العصر', map['العصر']!),
                        _row('المغرب', map['المغرب']!),
                        _row('العشاء', map['العشاء']!),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton.icon(
                            onPressed: prayer.refresh,
                            icon: const Icon(Icons.my_location),
                            label: const Text('تحديث المواقيت بالـ GPS'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _showAdjustDialog(context, prayer),
                            icon: const Icon(Icons.tune_rounded),
                            label: const Text('الضبط بالدقائق (±)'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _row(String name, DateTime time) {
    return Card(
      child: ListTile(
        title: Text(
          name,
          style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        trailing: Text(
          _fmt(time),
          style: GoogleFonts.cairo(
            fontSize: 18,
            color: const Color(0xffB7935F),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
