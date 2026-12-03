import 'dart:math';
import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';
import 'core.dart';

class DialPainter extends CustomPainter {
  final Color color;
  DialPainter(this.color);
  @override
  void paint(Canvas c, Size s) {
    final ctr = s.center(Offset.zero);
    final r = s.width / 2 - 2;
    c.drawCircle(ctr, r, Paint()..color = color.withOpacity(.12));
    c.drawCircle(ctr, r, Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 3);
    final p = Paint()..color = color..strokeWidth = 2;
    for (int a = 0; a < 360; a += 10) {
      final long = a % 90 == 0;
      final rad = (a - 90) * pi / 180;
      c.drawLine(ctr + Offset(cos(rad), sin(rad)) * (r - (long ? 22 : 10)), ctr + Offset(cos(rad), sin(rad)) * r, p);
    }
    final tp = TextPainter(text: TextSpan(text: 'N', style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.bold)), textDirection: TextDirection.ltr)..layout();
    tp.paint(c, Offset(ctr.dx - tp.width / 2, 24));
  }

  @override
  bool shouldRepaint(covariant DialPainter o) => o.color != color;
}

class QiblaPage extends StatefulWidget {
  const QiblaPage({super.key});
  @override
  State<QiblaPage> createState() => _QiblaPageState();
}

class _QiblaPageState extends State<QiblaPage> {
  bool _was = false;

  @override
  Widget build(BuildContext context) {
    final q = Qibla(Coordinates(app.lat, app.lng)).direction;
    final km = Geolocator.distanceBetween(app.lat, app.lng, 21.4225, 39.8262) / 1000;
    final stream = FlutterCompass.events;
    return Scaffold(
      appBar: AppBar(title: Text('🕋 ${tr('qibla')}')),
      body: stream == null
          ? Center(child: Text(tr('no_compass')))
          : StreamBuilder<CompassEvent>(
              stream: stream,
              builder: (context, snap) {
                final h = snap.data?.heading;
                if (h == null) {
                  return Center(
                      child: snap.hasError
                          ? Text(tr('no_compass'))
                          : Column(mainAxisSize: MainAxisSize.min, children: [
                              const CircularProgressIndicator(),
                              const SizedBox(height: 12),
                              Text(tr('calib')),
                            ]));
                }
                final diff = ((q - h + 540) % 360) - 180;
                final aligned = diff.abs() < 3;
                if (aligned && !_was) HapticFeedback.mediumImpact();
                _was = aligned;
                final col = aligned ? Colors.green : gold;
                return ListView(padding: const EdgeInsets.all(20), children: [
                  const SizedBox(height: 24),
                  Center(
                    child: SizedBox(
                      width: 300,
                      height: 300,
                      child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
                        Transform.rotate(
                          angle: -h * pi / 180,
                          child: SizedBox(
                            width: 300,
                            height: 300,
                            child: Stack(children: [
                              CustomPaint(size: const Size(300, 300), painter: DialPainter(col)),
                              Transform.rotate(
                                angle: q * pi / 180,
                                child: const Align(
                                  alignment: Alignment.topCenter,
                                  child: Padding(padding: EdgeInsets.only(top: 40), child: Text('🕋', style: TextStyle(fontSize: 40))),
                                ),
                              ),
                            ]),
                          ),
                        ),
                        Positioned(top: -34, child: Icon(Icons.arrow_drop_down, size: 48, color: col)),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Center(
                    child: Text(aligned ? '✓ ${tr('aligned')}' : '${tr('qdir')}: ${q.toStringAsFixed(1)}°',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: col)),
                  ),
                  const SizedBox(height: 14),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(children: [
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(tr('qdir')), Text('${q.toStringAsFixed(1)}°')]),
                        const Divider(),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(tr('heading')), Text('${((h % 360 + 360) % 360).toStringAsFixed(0)}°')]),
                        const Divider(),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(tr('dist')), Text('${km.toStringAsFixed(0)} km')]),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Center(child: Text(tr('calib'), style: const TextStyle(fontSize: 12), textAlign: TextAlign.center)),
                ]);
              },
            ),
    );
  }
}
