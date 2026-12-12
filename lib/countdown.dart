import 'dart:async';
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
