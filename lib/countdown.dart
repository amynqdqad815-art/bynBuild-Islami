import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'core.dart';

/// شعار (أيقونة) لكل مناسبة
IconData evIcon(Ev e) {
  if (e.m == 9 && e.d == 1) return Icons.mosque; // رمضان
  if (e.m == 7 && e.d == 27) return Icons.auto_awesome; // الإسراء والمعراج
  if (e.m == 9 && e.d == 27) return Icons.star;
  if (e.m == 10 || (e.m == 12 && e.d == 10)) return Icons.celebration;
  if (e.m == 12 && e.d == 9) return Icons.landscape;
  if (e.m == 3) return Icons.volunteer_activism;
  if (e.m == 1 && e.d == 10) return Icons.water_drop;
  return Icons.nightlight_round;
}

List<Color> evColors(Ev e) {
  if (e.m == 9 && e.d == 1) return const [Color(0xFF2B1B5A), Color(0xFF4A2F8A)];
  if (e.m == 7 && e.d == 27) return const [Color(0xFF0B1B3F), Color(0xFF1C3A7A)];
  return const [Color(0xFF0B3D2E), Color(0xFF14594A)];
}

/// أربع مربعات: أيام / ساعات / دقائق / ثواني (تتحدث كل ثانية)
class CountdownTiles extends StatefulWidget {
  final DateTime target;
  const CountdownTiles({super.key, required this.target});
  @override
  State<CountdownTiles> createState() => _CountdownTilesState();
}

class _CountdownTilesState extends State<CountdownTiles> {
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  Widget _tile(int v, String label) => Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: AspectRatio(
            aspectRatio: 1,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(.35),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: gold.withOpacity(.8), width: 1.4),
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Directionality(textDirection: TextDirection.ltr, child: Text(two(v), style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold))),
                const SizedBox(height: 2),
                Text(label, style: const TextStyle(color: gold, fontSize: 11, fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    var r = widget.target.difference(DateTime.now());
    if (r.isNegative) r = Duration.zero;
    return Row(children: [
      _tile(r.inDays, tr('cd_d')),
      _tile(r.inHours % 24, tr('cd_h')),
      _tile(r.inMinutes % 60, tr('cd_m')),
      _tile(r.inSeconds % 60, tr('cd_s')),
    ]);
  }
}

/// بطاقة مناسبة: شعار مربع + الاسم + التاريخ + العدّاد
class CountdownCard extends StatelessWidget {
  final Ev ev;
  final DateTime date;
  const CountdownCard({super.key, required this.ev, required this.date});

  @override
  Widget build(BuildContext context) {
    final cols = evColors(ev);
    final start = DateTime(date.year, date.month, date.day);
    final today = start.difference(DateTime.now()).isNegative;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: cols),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: gold.withOpacity(.7)),
      ),
      child: Column(children: [
        Row(children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(color: Colors.black.withOpacity(.3), borderRadius: BorderRadius.circular(14), border: Border.all(color: gold, width: 1.8)),
            child: Icon(evIcon(ev), color: gold, size: 32),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(ev.name, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold)),
              Text(hijriStr(start), style: const TextStyle(color: gold, fontSize: 12)),
              Text(gregStr(start), style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ]),
          ),
        ]),
        const SizedBox(height: 12),
        if (today)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(color: gold.withOpacity(.2), borderRadius: BorderRadius.circular(14)),
            child: Text(tr('today'), textAlign: TextAlign.center, style: const TextStyle(color: gold, fontSize: 20, fontWeight: FontWeight.bold)),
          )
        else
          CountdownTiles(target: start),
      ]),
    );
  }
}

/// فانوس رمضان (يُستعمل في الخلفية وفي بطاقة رمضان)
void drawLantern(Canvas c, Offset top, double s) {
  final cx = top.dx;
  final glowC = Offset(cx, top.dy + s * 1.2);
  c.drawCircle(
      glowC,
      s * 1.8,
      Paint()
        ..shader = const RadialGradient(colors: [Color(0x88FFC857), Color(0x00FFC857)]).createShader(Rect.fromCircle(center: glowC, radius: s * 1.8)));
  final gp = Paint()..color = gold;
  c.drawLine(top, Offset(cx, top.dy + s * .4), Paint()..color = gold..strokeWidth = 1.6);
  final cap = Path()
    ..moveTo(cx - s * .25, top.dy + s * .4)
    ..lineTo(cx + s * .25, top.dy + s * .4)
    ..lineTo(cx + s * .5, top.dy + s * .75)
    ..lineTo(cx - s * .5, top.dy + s * .75)
    ..close();
  c.drawPath(cap, gp);
  final body = RRect.fromRectAndRadius(Rect.fromLTWH(cx - s * .5, top.dy + s * .75, s, s), Radius.circular(s * .22));
  c.drawRRect(body, Paint()..color = const Color(0xFFFFC857));
  c.drawRRect(body, Paint()..color = gold..style = PaintingStyle.stroke..strokeWidth = 1.8);
  final bar = Paint()..color = gold..strokeWidth = 1.2;
  c.drawLine(Offset(cx - s * .17, top.dy + s * .75), Offset(cx - s * .17, top.dy + s * 1.75), bar);
  c.drawLine(Offset(cx + s * .17, top.dy + s * .75), Offset(cx + s * .17, top.dy + s * 1.75), bar);
  final bot = Path()
    ..moveTo(cx - s * .5, top.dy + s * 1.75)
    ..lineTo(cx + s * .5, top.dy + s * 1.75)
    ..lineTo(cx + s * .25, top.dy + s * 2.05)
    ..lineTo(cx - s * .25, top.dy + s * 2.05)
    ..close();
  c.drawPath(bot, gp);
  c.drawCircle(Offset(cx, top.dy + s * 2.15), s * .08, gp);
}

class LanternPainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) => drawLantern(c, Offset(s.width / 2, 0), s.width * .62);
  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// بطاقة رمضان: فانوس متحرك + اليوم + عدّاد الإفطار/الإمساك بمربعات
class RamadanCard extends StatefulWidget {
  final int day;
  final List<DateTime> td;
  const RamadanCard({super.key, required this.day, required this.td});
  @override
  State<RamadanCard> createState() => _RamadanCardState();
}

class _RamadanCardState extends State<RamadanCard> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final td = widget.td;
    final DateTime target;
    final String label;
    if (now.isBefore(td[0])) {
      target = td[0];
      label = tr('to_imsak');
    } else if (now.isBefore(td[4])) {
      target = td[4];
      label = tr('to_iftar');
    } else {
      target = Svc.day(DateTime(now.year, now.month, now.day + 1))[0];
      label = tr('to_imsak');
    }
    Widget chip(String t, DateTime v, bool hi) => Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(color: Colors.black.withOpacity(.3), borderRadius: BorderRadius.circular(14), border: Border.all(color: hi ? gold : Colors.white24)),
            child: Column(children: [
              Text(t, style: const TextStyle(color: Colors.white70, fontSize: 12)),
              Directionality(textDirection: TextDirection.ltr, child: Text(hm(v), style: TextStyle(color: hi ? gold : Colors.white, fontSize: 22, fontWeight: FontWeight.bold))),
            ]),
          ),
        );
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF2B1B5A), Color(0xFF4A2F8A)]),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: gold.withOpacity(.8), width: 1.5),
        boxShadow: [BoxShadow(color: const Color(0xFF6B4DD1).withOpacity(.5), blurRadius: 18)],
      ),
      child: Column(children: [
        Row(children: [
          AnimatedBuilder(
            animation: c,
            builder: (_, __) => Transform.rotate(
              angle: sin(c.value * 2 * pi) * 0.14,
              alignment: Alignment.topCenter,
              child: SizedBox(width: 58, height: 96, child: CustomPaint(painter: LanternPainter())),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr('ram_kareem'), style: const TextStyle(fontFamily: 'AmiriQuran', color: gold, fontSize: 36, fontWeight: FontWeight.bold)),
              Text(tr('ram_day').replaceAll('{n}', '${widget.day}'), style: const TextStyle(color: Colors.white70, fontSize: 13)),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(value: (widget.day / 30).clamp(0.0, 1.0), minHeight: 8, color: gold, backgroundColor: Colors.white24),
              ),
            ]),
          ),
        ]),
        const SizedBox(height: 14),
        Text(label, style: const TextStyle(color: gold, fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        CountdownTiles(target: target),
        const SizedBox(height: 12),
        Row(children: [chip(tr('imsak'), td[0], false), chip(tr('iftar'), td[4], true)]),
        const SizedBox(height: 12),
        const Text('ذَهَبَ الظَّمَأُ وَابْتَلَّتِ الْعُرُوقُ وَثَبَتَ الْأَجْرُ إِنْ شَاءَ اللَّهُ',
            textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: TextStyle(fontFamily: 'AmiriQuran', color: Colors.white, fontSize: 18, height: 1.8)),
      ]),
    );
  }
}
