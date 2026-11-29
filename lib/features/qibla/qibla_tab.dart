import 'dart:math' as math;

import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';

class QiblaTab extends StatefulWidget {
  const QiblaTab({super.key});

  @override
  State<QiblaTab> createState() => _QiblaTabState();
}

class _QiblaTabState extends State<QiblaTab> {
  double? _qiblaDirection;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    setState(() { _loading = true; _error = null; });
    try {
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        final coords = Coordinates(30.0444, 31.2357);
        _qiblaDirection = Qibla(coords).direction;
        _error = 'تم استخدام موقع افتراضي (القاهرة). فعّل الموقع لدقة أعلى.';
      } else {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
        );
        _qiblaDirection = Qibla(Coordinates(pos.latitude, pos.longitude)).direction;
      }
    } catch (e) {
      _error = 'تعذر تحديد الموقع/اتجاه القبلة. تأكد من تفعيل GPS والصلاحيات.';
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text('اتجاه القبلة', style: GoogleFonts.elMessiri(fontSize: 28, fontWeight: FontWeight.bold, color: const Color(0xffB7935F))),
              const SizedBox(height: 8),
              if (_error != null) Text(_error!, textAlign: TextAlign.center, style: GoogleFonts.cairo(color: Colors.orange[800])),
              const SizedBox(height: 16),
              if (_loading)
                const Expanded(child: Center(child: CircularProgressIndicator()))
              else if (_qiblaDirection == null)
                Expanded(child: Center(child: Text('غير متاح', style: GoogleFonts.cairo(fontSize: 18))))
              else
                Expanded(
                  child: StreamBuilder<CompassEvent>(
                    stream: FlutterCompass.events,
                    builder: (context, snapshot) {
                      final heading = snapshot.data?.heading;
                      if (heading == null) {
                        return Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.explore, size: 80, color: Color(0xffB7935F)),
                              const SizedBox(height: 12),
                              Text('اتجاه القبلة: ${_qiblaDirection!.toStringAsFixed(1)}° من الشمال',
                                  textAlign: TextAlign.center, style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              Text('مستشعر البوصلة غير متاح على هذا الجهاز/المتصفح.\nاستخدم القيمة أعلاه مع بوصلة خارجية.',
                                  textAlign: TextAlign.center, style: GoogleFonts.cairo()),
                            ],
                          ),
                        );
                      }
                      final angle = ((_qiblaDirection! - heading) * (math.pi / 180));
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Transform.rotate(
                              angle: angle,
                              child: const Icon(Icons.navigation, size: 140, color: Color(0xffB7935F)),
                            ),
                            const SizedBox(height: 16),
                            Text('زاوية القبلة: ${_qiblaDirection!.toStringAsFixed(1)}°', style: GoogleFonts.cairo(fontSize: 18)),
                            Text('اتجاه الجهاز: ${heading.toStringAsFixed(1)}°', style: GoogleFonts.cairo(fontSize: 16, color: Colors.grey[700])),
                            const SizedBox(height: 8),
                            Text('حرّك الهاتف على شكل 8 للمعايرة إذا لزم الأمر', style: GoogleFonts.cairo(fontSize: 13)),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ElevatedButton.icon(onPressed: _init, icon: const Icon(Icons.refresh), label: const Text('تحديث')),
            ],
          ),
        ),
      ),
    );
  }
}
