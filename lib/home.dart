import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'core.dart';
import 'settings.dart';
import 'prayer_guide.dart';
import 'quran.dart';
import 'media.dart';
import 'adhan_screen.dart';
import 'countdown.dart';
import 'tracker.dart';
import 'khatma.dart';
import 'reminders_page.dart';

class SkyPainter extends CustomPainter {
  final String variant;
  SkyPainter([this.variant = 'green']);

  List<Color> get _cols {
    if (variant == 'ramadan') return const [Color(0xFF0B0720), Color(0xFF1D1050), Color(0xFF3A2380)];
    if (variant == 'dark') return const [Color(0xFF030405), Color(0xFF0C0E12), Color(0xFF1A1E26)];
    if (variant == 'light') return const [Color(0xFF0E5A47), Color(0xFF1E7A5E), Color(0xFF4BA88A)];
    return const [Color(0xFF031F17), Color(0xFF0B3D2E), Color(0xFF14594A)];
  }

  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height;
    final rect = Offset.zero & s;
    c.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: _cols,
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
    if (variant == 'ramadan') {
      // زينة رمضان: حبل رايات وفوانيس معلّقة
      final gl = Path()
        ..moveTo(0, h * .02)
        ..quadraticBezierTo(w * .5, h * .07, w, h * .02);
      c.drawPath(gl, Paint()..color = gold.withOpacity(.7)..style = PaintingStyle.stroke..strokeWidth = 1.5);
      for (int k = 1; k < 14; k++) {
        final t = k / 14;
        final x = 2 * (1 - t) * t * (w * .5) + t * t * w;
        final y = (1 - t) * (1 - t) * (h * .02) + 2 * (1 - t) * t * (h * .07) + t * t * (h * .02);
        final colr = k.isEven ? gold : const Color(0xFFE8D9FF);
        final tri = Path()
          ..moveTo(x - 6, y)
          ..lineTo(x + 6, y)
          ..lineTo(x, y + 14)
          ..close();
        c.drawPath(tri, Paint()..color = colr.withOpacity(.85));
      }
      void hang(double x, double yTop, double len, double size) {
        c.drawLine(Offset(x, yTop), Offset(x, yTop + len), Paint()..color = gold..strokeWidth = 1.2);
        drawLantern(c, Offset(x, yTop + len), size);
      }

      hang(w * .12, h * .035, h * .03, w * .055);
      hang(w * .88, h * .045, h * .05, w * .065);
      hang(w * .30, h * .05, h * .012, w * .04);
    }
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
  bool shouldRepaint(covariant CustomPainter old) => old is! SkyPainter || old.variant != variant;
}

class RingPainter extends CustomPainter {
  final double v;
  RingPainter(this.v);
  @override
  void paint(Canvas c, Size s) {
    final ctr = s.center(Offset.zero);
    final r = s.width / 2 - 7;
    c.drawCircle(ctr, r, Paint()..color = Colors.white.withOpacity(.15)..style = PaintingStyle.stroke..strokeWidth = 9);
    c.drawArc(Rect.fromCircle(center: ctr, radius: r), -pi / 2, 2 * pi * v.clamp(0.0, 1.0), false,
        Paint()..color = gold..style = PaintingStyle.stroke..strokeWidth = 9..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(covariant RingPainter o) => o.v != v;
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
  DateTime? _evDate, _ramDate, _israDate;

  @override
  void initState() {
    super.initState();
    _ayah = _loadAyah();
    _t = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  void _tick() {
    if (!mounted) return;
    final now = DateTime.now();
    final td = Svc.day(now);
    for (final i in const [0, 2, 3, 4, 5]) {
      final s = now.difference(td[i]).inSeconds;
      if (s >= 0 && s < 90 && app.adhanOn(i)) {
        AdhanScreen.show(Navigator.of(context), i);
        break;
      }
    }
    setState(() {});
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
    _ramDate = Svc.eventDate(evs[5], today, 400); // رمضان
    _israDate = Svc.eventDate(evs[3], today, 400); // الإسراء والمعراج
    for (int i = 0; i < evs.length; i++) {
      if (i == 3 || i == 5) continue; // لهما بطاقتا عدّ تنازلي خاصتان
      final d = Svc.eventDate(evs[i], today, 400);
      if (d != null && (_evDate == null || d.isBefore(_evDate!))) {
        _evBest = evs[i];
        _evDate = d;
      }
    }
  }

  void _snack(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  // تحديث صامت: الموقع يُحدَّد تلقائياً دون أي عنصر في الواجهة
  Future<void> _refresh() async {
    setState(() => _ayah = _loadAyah());
    if (app.gps) await Svc.refreshLocation(ask: false);
  }

  BoxDecoration get _box => BoxDecoration(
        color: Colors.black.withOpacity(.38),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: gold.withOpacity(.45)),
      );

  Widget _prayerCard(int i, List<DateTime> td, Nx nx, double w) {
    final isNext = i == nx.i;
    final cl = sky[i];
    return Container(
      width: w,
      padding: const EdgeInsets.fromLTRB(14, 10, 6, 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [cl[0], cl[1]]),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: isNext ? gold : Colors.white24, width: isNext ? 2 : 1),
        boxShadow: isNext ? [BoxShadow(color: gold.withOpacity(.4), blurRadius: 16)] : null,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(picons[i], color: Colors.white, size: 28),
          const Spacer(),
          if (i == 1)
            const SizedBox(height: 40)
          else
            IconButton(
              padding: const EdgeInsets.all(8),
              constraints: const BoxConstraints(),
              icon: Icon(app.adhanOn(i) ? Icons.notifications_active : Icons.notifications_off, color: app.adhanOn(i) ? gold : Colors.white54, size: 24),
              onPressed: () => app.set('adhan$i', !app.adhanOn(i), resched: true),
            ),
        ]),
        const SizedBox(height: 4),
        Text(tr(pk[i]), style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold)),
        Directionality(textDirection: TextDirection.ltr, child: Text(hm(td[i]), style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w600))),
        const SizedBox(height: 4),
        if (isNext)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            decoration: BoxDecoration(color: gold, borderRadius: BorderRadius.circular(12)),
            child: Text(tr('next_tag'), style: const TextStyle(color: Colors.black, fontSize: 11, fontWeight: FontWeight.bold)),
          )
        else
          const SizedBox(height: 20),
      ]),
    );
  }

  Widget _ringCard(DateTime now, List<DateTime> td, Nx nx, String cd) {
    const order = [0, 2, 3, 4, 5];
    final k = order.indexOf(nx.i);
    final DateTime prev;
    if (nx.i == 0 && nx.t.isAfter(td[5])) {
      prev = td[5];
    } else if (k == 0) {
      prev = Svc.day(DateTime(now.year, now.month, now.day - 1))[5];
    } else {
      prev = td[order[k - 1]];
    }
    final total = nx.t.difference(prev).inSeconds;
    final v = total <= 0 ? 0.0 : now.difference(prev).inSeconds / total;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [sky[nx.i][0].withOpacity(.92), sky[nx.i][1].withOpacity(.85)]),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: gold.withOpacity(.6)),
      ),
      child: Row(children: [
        SizedBox(
          width: 128,
          height: 128,
          child: Stack(alignment: Alignment.center, children: [
            CustomPaint(size: const Size(128, 128), painter: RingPainter(v)),
            Column(mainAxisSize: MainAxisSize.min, children: [
              Text(tr(pk[nx.i]), style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              Directionality(textDirection: TextDirection.ltr, child: Text(cd, style: const TextStyle(color: gold, fontSize: 15, fontWeight: FontWeight.w600))),
            ]),
          ]),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr('next'), style: const TextStyle(color: Colors.white70, fontSize: 13)),
            Directionality(textDirection: TextDirection.ltr, child: Text(hm(nx.t), style: const TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.w700))),
            const SizedBox(height: 4),
            Text(tr('left'), style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ]),
        ),
      ]),
    );
  }

  Widget _tile(double w, IconData icon, String title, Widget page) => GestureDetector(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
        child: Container(
          width: w,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
          decoration: _box,
          child: Column(children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(shape: BoxShape.circle, color: gold.withOpacity(.16), border: Border.all(color: gold.withOpacity(.7), width: 1.2)),
              child: Icon(icon, color: gold, size: 26),
            ),
            const SizedBox(height: 8),
            Text(title, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
          ]),
        ),
      );

  Widget _eventCard(DateTime now, List<DateTime> td) {
    final today = DateTime(now.year, now.month, now.day);
    final h = hijriOf(today);
    _calcEv(today);
    if (h[1] == 9) return RamadanCard(day: h[2], td: td);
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
        Text(d == 0 ? tr('today') : (d == 1 ? tr('tomorrow') : tr('in_days').replaceAll('{n}', '$d')), style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 15)),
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
                      textAlign: TextAlign.center, textDirection: TextDirection.rtl, maxLines: 6, overflow: TextOverflow.ellipsis,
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

  Widget _link(String emoji, String title, String sub, Widget page) => GestureDetector(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: _box,
          child: Row(children: [
            Text(emoji, style: const TextStyle(fontSize: 30)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold)),
                Text(sub, style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ]),
            ),
            const Icon(Icons.chevron_left, color: gold),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final td = Svc.day(now);
    final nx = Svc.next(now, td);
    final rem = nx.t.difference(now);
    final cd = '${two(rem.inHours)}:${two(rem.inMinutes % 60)}:${two(rem.inSeconds % 60)}';
    final todayD = DateTime(now.year, now.month, now.day);
    _calcEv(todayD);
    final inRamadan = hijriOf(todayD)[1] == 9;
    const white = TextStyle(color: Colors.white);
    return Stack(children: [
      Positioned.fill(child: CustomPaint(painter: SkyPainter(app.skin))),
      SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                IconButton(icon: const Icon(Icons.settings, color: gold), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsPage()))),
              ]),
              const SizedBox(height: 14),
              Center(child: Text('🕌 ${tr('app')}', style: const TextStyle(fontFamily: qFont, color: gold, fontSize: 30, fontWeight: FontWeight.bold))),
              const SizedBox(height: 8),
              Center(child: Text(gregStr(now), style: white.copyWith(fontSize: 15))),
              Center(child: Text(hijriStr(now), style: const TextStyle(color: gold, fontSize: 16, fontWeight: FontWeight.w600))),
              const SizedBox(height: 4),
              Center(
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text('${two(now.hour)}:${two(now.minute)}:${two(now.second)}', style: const TextStyle(color: Colors.white, fontSize: 54, fontWeight: FontWeight.w300, letterSpacing: 2)),
                ),
              ),
              const SizedBox(height: 8),
              _ringCard(now, td, nx, cd),
              const SizedBox(height: 14),
              LayoutBuilder(builder: (context, cons) {
                final w = (cons.maxWidth - 12) / 2;
                return Wrap(spacing: 12, runSpacing: 12, children: [for (int i = 0; i < 6; i++) _prayerCard(i, td, nx, w)]);
              }),
              const SizedBox(height: 14),
              if (!inRamadan && _ramDate != null) ...[CountdownCard(ev: evs[5], date: _ramDate!), const SizedBox(height: 14)],
              if (_israDate != null) ...[CountdownCard(ev: evs[3], date: _israDate!), const SizedBox(height: 14)],
              _eventCard(now, td),
              _ayahCard(),
              const SizedBox(height: 14),
              _nightCard(now, td),
              const SizedBox(height: 14),
              LayoutBuilder(builder: (context, cons) {
                final w = (cons.maxWidth - 24) / 3;
                return Wrap(spacing: 12, runSpacing: 12, children: [
                  _tile(w, Icons.task_alt, tr('tracker'), const TrackerPage()),
                  _tile(w, Icons.auto_stories, tr('khatma'), const KhatmaPage()),
                  _tile(w, Icons.notifications_active, tr('reminders'), const RemindersPage()),
                  _tile(w, Icons.school, tr('learn'), const PrayerGuidePage()),
                  _tile(w, Icons.ondemand_video, tr('videos'), const VideosPage()),
                ]);
              }),
            ],
          ),
        ),
      ),
    ]);
  }
}
