import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'core.dart';
import 'settings.dart';
import 'prayer_guide.dart';
import 'quran.dart';
import 'media.dart';

class SkyPainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height;
    final rect = Offset.zero & s;
    c.drawRect(
        rect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF031F17), Color(0xFF0B3D2E), Color(0xFF14594A)],
          ).createShader(rect));
    final rnd = Random(7);
    final star = Paint()..color = Colors.white.withOpacity(.8);
    for (int i = 0; i < 70; i++) {
      c.drawCircle(Offset(rnd.nextDouble() * w, rnd.nextDouble() * h * .55), rnd.nextDouble() * 1.3 + .3, star);
    }
    final goldP = Paint()..color = gold;
    final moon = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: Offset(w * .82, h * .09), radius: 26)),
      Path()..addOval(Rect.fromCircle(center: Offset(w * .82 + 12, h * .09 - 6), radius: 22)),
    );
    c.drawPath(moon, goldP);
    final sil = Paint()..color = const Color(0xFF01120D);
    final top = h - h * .07;
    c.drawRect(Rect.fromLTWH(0, top, w, h * .07), sil);
    final mx = w * .34;
    c.drawRect(Rect.fromLTWH(mx - w * .20, top - h * .09, w * .40, h * .09), sil);
    c.drawArc(Rect.fromCenter(center: Offset(mx, top - h * .09), width: w * .26, height: w * .26), pi, pi, true, sil);
    c.drawRect(Rect.fromLTWH(mx - 1.5, top - h * .09 - w * .13 - h * .03, 3, h * .03), goldP);
    for (final dx in const [-.25, .25]) {
      final x = mx + w * dx;
      c.drawRect(Rect.fromLTWH(x - w * .012, top - h * .2, w * .024, h * .2), sil);
      c.drawArc(Rect.fromCenter(center: Offset(x, top - h * .2), width: w * .05, height: w * .05), pi, pi, true, sil);
      c.drawRect(Rect.fromLTWH(x - 1, top - h * .2 - w * .025 - h * .015, 2, h * .015), goldP);
    }
    final kx = w * .80, kw = w * .16, kh = h * .11;
    c.drawRect(Rect.fromLTWH(kx - kw / 2, top - kh, kw, kh), Paint()..color = Colors.black);
    c.drawRect(Rect.fromLTWH(kx - kw / 2, top - kh * .78, kw, kh * .08), goldP);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Timer? _t;
  Future<Row_?>? _ayah;
  String _evKey = '';
  Ev? _evBest;
  DateTime? _evDate;

  @override
  void initState() {
    super.initState();
    _ayah = _loadAyah();
    _t = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  Future<Row_?> _loadAyah() async {
    try {
      if (!await Quran.ready()) return null;
      final now = DateTime.now();
      final doy = now.difference(DateTime(now.year)).inDays;
      final g = (doy * 37 + now.year * 11) % 6236 + 1;
      final r = await DB.db.rawQuery(
          'SELECT a.g AS g, a.s AS s, a.n AS n, a.text AS text, s.name AS name, s.en AS en, s.cnt AS cnt, s.type AS type FROM ayah a JOIN surah s ON s.n = a.s WHERE a.g = ?',
          [g]);
      return r.isEmpty ? null : r.first;
    } catch (_) {
      return null;
    }
  }

  void _calcEv(DateTime today) {
    final k = '${today.year}-${today.month}-${today.day}-${app.hAdj}';
    if (k == _evKey) return;
    _evKey = k;
    _evBest = null;
    _evDate = null;
    for (final e in evs) {
      final d = Svc.eventDate(e, today, 400);
      if (d != null && (_evDate == null || d.isBefore(_evDate!))) {
        _evBest = e;
        _evDate = d;
      }
    }
  }

  Widget _eventCard(DateTime now, List<DateTime> td) {
    final today = DateTime(now.year, now.month, now.day);
    final h = hijriOf(today);
    _calcEv(today);
    if (h[1] == 9) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: _box,
        child: Column(children: [
          Text(tr('ram_mub'), style: const TextStyle(color: gold, fontSize: 20, fontWeight: FontWeight.bold)),
          Text(tr('ram_day').replaceAll('{n}', '${h[2]}'), style: const TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            Column(children: [
              Text(tr('imsak'), style: const TextStyle(color: Colors.white70, fontSize: 12)),
              Text(hm(td[0]), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            ]),
            Column(children: [
              Text(tr('iftar'), style: const TextStyle(color: Colors.white70, fontSize: 12)),
              Text(hm(td[4]), style: const TextStyle(color: gold, fontSize: 24, fontWeight: FontWeight.bold)),
            ]),
          ]),
        ]),
      );
    }
    if (_evBest == null || _evDate == null) return const SizedBox.shrink();
    final d = _evDate!.difference(today).inDays;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _box,
      child: Row(children: [
        const Icon(Icons.nightlight_round, color: gold, size: 30),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_evBest!.name, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
            Text(hijriStr(_evDate!), style: const TextStyle(color: Colors.white60, fontSize: 12)),
          ]),
        ),
        Text(d == 0 ? tr('today') : (d == 1 ? tr('tomorrow') : tr('in_days').replaceAll('{n}', '$d')),
            style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 15)),
      ]),
    );
  }

  Widget _ayahCard() => FutureBuilder<Row_?>(
        future: _ayah,
        builder: (context, snap) {
          final r = snap.data;
          if (r == null) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(top: 14),
            child: GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SurahPage(
                    s: <String, Object?>{'n': r['s'], 'name': r['name'], 'en': r['en'], 'cnt': r['cnt'], 'type': r['type']},
                    start: r['n'] as int,
                  ),
                ),
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: _box,
                child: Column(children: [
                  Text(tr('ayah_day'), style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 8),
                  Text(r['text'] as String,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      maxLines: 6,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontFamily: qFont, fontSize: 22, height: 2, color: Colors.white)),
                  const SizedBox(height: 6),
                  Text('${app.lang == 'fr' ? r['en'] : r['name']} • ${nn(r['n'] as int)}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ]),
              ),
            ),
          );
        },
      );

  Widget _nightCard(DateTime now, List<DateTime> td) {
    final y = Svc.day(DateTime(now.year, now.month, now.day - 1));
    final tm = Svc.day(DateTime(now.year, now.month, now.day + 1));
    final DateTime start, end;
    if (now.isBefore(td[0])) {
      start = y[4];
      end = td[0];
    } else {
      start = td[4];
      end = tm[0];
    }
    final len = end.difference(start);
    final mid = start.add(Duration(microseconds: len.inMicroseconds ~/ 2));
    final third = end.subtract(Duration(microseconds: len.inMicroseconds ~/ 3));
    Widget col(String t, DateTime v) => Column(children: [
          Text(t, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          Text(hm(v), style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600)),
        ]);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _box,
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
        col(tr('night_mid'), mid),
        Container(width: 1, height: 36, color: gold.withOpacity(.4)),
        col(tr('night_third'), third),
      ]),
    );
  }

  void _snack(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _refresh() async {
    if (!app.gps) {
      setState(() => _ayah = _loadAyah());
      _snack(tr('gps_manual'));
      return;
    }
    final e = await Svc.refreshLocation();
    if (mounted) {
      setState(() => _ayah = _loadAyah());
      _snack(e == null ? tr('loc_ok') : tr(e));
    }
  }

  BoxDecoration get _box => BoxDecoration(
        color: Colors.black.withOpacity(.38),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: gold.withOpacity(.45)),
      );

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final td = Svc.day(now);
    final nx = Svc.next(now, td);
    final rem = nx.t.difference(now);
    final cd = '${two(rem.inHours)}:${two(rem.inMinutes % 60)}:${two(rem.inSeconds % 60)}';
    const white = TextStyle(color: Colors.white);
    return Stack(children: [
      Positioned.fill(child: CustomPaint(painter: SkyPainter())),
      SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Row(children: [
                Expanded(
                  child: GestureDetector(
                    onTap: _refresh,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: _box,
                      child: Row(children: [
                        const Icon(Icons.location_on, color: gold, size: 18),
                        const SizedBox(width: 6),
                        Flexible(child: Text(app.placeLabel.replaceAll('📍 ', ''), style: white, overflow: TextOverflow.ellipsis)),
                      ]),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.settings, color: gold),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsPage())),
                ),
              ]),
              const SizedBox(height: 16),
              Center(child: Text('🕌 ${tr('app')}', style: const TextStyle(color: gold, fontSize: 20, fontWeight: FontWeight.bold))),
              const SizedBox(height: 10),
              Center(child: Text(gregStr(now), style: white.copyWith(fontSize: 15))),
              Center(child: Text(hijriStr(now), style: const TextStyle(color: gold, fontSize: 16, fontWeight: FontWeight.w600))),
              const SizedBox(height: 4),
              Center(
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text('${two(now.hour)}:${two(now.minute)}:${two(now.second)}',
                      style: const TextStyle(color: Colors.white, fontSize: 54, fontWeight: FontWeight.w300, letterSpacing: 2)),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: _box,
                child: Column(children: [
                  Text(tr('next'), style: white.copyWith(fontSize: 14, color: Colors.white70)),
                  const SizedBox(height: 4),
                  Text('${tr(pk[nx.i])}  •  ${hm(nx.t)}',
                      style: const TextStyle(color: gold, fontSize: 26, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(tr('left'), style: white.copyWith(fontSize: 12, color: Colors.white60)),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(cd, style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w600)),
                  ),
                ]),
              ),
              const SizedBox(height: 14),
              Container(
                decoration: _box,
                child: Column(children: [
                  for (int i = 0; i < 6; i++)
                    Container(
                      decoration: BoxDecoration(
                        color: i == nx.i ? gold.withOpacity(.18) : null,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                      child: Row(children: [
                        Icon(i == 1 ? Icons.wb_sunny : Icons.mosque, color: gold, size: 22),
                        const SizedBox(width: 12),
                        Expanded(child: Text(tr(pk[i]), style: white.copyWith(fontSize: 18, fontWeight: i == nx.i ? FontWeight.bold : FontWeight.normal))),
                        Text(hm(td[i]), style: white.copyWith(fontSize: 20, fontWeight: FontWeight.w600)),
                        if (i == 1)
                          const SizedBox(width: 48)
                        else
                          IconButton(
                            icon: Icon(app.adhanOn(i) ? Icons.notifications_active : Icons.notifications_off,
                                color: app.adhanOn(i) ? gold : Colors.white38),
                            onPressed: () => app.set('adhan$i', !app.adhanOn(i), resched: true),
                          ),
                      ]),
                    ),
                ]),
              ),
              const SizedBox(height: 14),
              _eventCard(now, td),
              _ayahCard(),
              const SizedBox(height: 14),
              _nightCard(now, td),
              const SizedBox(height: 14),
              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PrayerGuidePage())),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: _box,
                  child: Row(children: [
                    const Text('🕌', style: TextStyle(fontSize: 32)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(tr('learn'), style: const TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold)),
                        Text(tr('learn_sub'), style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      ]),
                    ),
                    const Icon(Icons.chevron_left, color: gold),
                  ]),
                ),
              ),
              const SizedBox(height: 14),
              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MosquesPage())),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: _box,
                  child: Row(children: [
                    const Text('📍', style: TextStyle(fontSize: 30)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(tr('mosques'), style: const TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold)),
                        Text(tr('mosques_sub'), style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      ]),
                    ),
                    const Icon(Icons.chevron_left, color: gold),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    ]);
  }
}
