import 'dart:math';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'core.dart';

const _qf = 'AmiriQuran';

class AdhanScreen extends StatefulWidget {
  final int i;
  const AdhanScreen({super.key, required this.i});

  static bool open = false;
  static String lastKey = '';

  static Future<void> show(NavigatorState nav, int i) async {
    final n = DateTime.now();
    final k = '${n.year}-${n.month}-${n.day}-$i';
    if (open || lastKey == k) return;
    lastKey = k;
    open = true;
    await nav.push(PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 700),
      pageBuilder: (_, __, ___) => AdhanScreen(i: i),
      transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
    ));
    open = false;
  }

  @override
  State<AdhanScreen> createState() => _AdhanScreenState();
}

class _AdhanScreenState extends State<AdhanScreen> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();
  bool stopped = false;
  AudioPlayer? player;
  double vol = app.adhanVol;

  @override
  void initState() {
    super.initState();
    if (app.adhanInApp) _startAudio();
  }

  /// تشغيل الأذان داخل التطبيق بقناة المنبه: أزرار الصوت تغيّر المستوى ولا تقطع الأذان
  Future<void> _startAudio() async {
    try {
      final raw = (widget.i == 0 && app.fajrSound.isNotEmpty) ? app.fajrSound : app.muezzin;
      if (raw.isEmpty) return;
      final assets = await Notif.muezzins();
      final path = assets.firstWhere((x) => Notif.rawName(x) == raw, orElse: () => '');
      if (path.isEmpty) return;
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration(
        androidAudioAttributes: AndroidAudioAttributes(contentType: AndroidAudioContentType.music, usage: AndroidAudioUsage.alarm),
        androidAudioFocusGainType: AndroidAudioFocusGainType.gain,
      ));
      final p = AudioPlayer();
      player = p;
      await p.setAsset(path);
      await p.setVolume(vol);
      await Notif.stopAdhan(); // نوقف صوت الإشعار حتى لا يتكرر
      p.playerStateStream.listen((st) {
        if (st.processingState == ProcessingState.completed && mounted) setState(() => stopped = true);
      });
      if (mounted) setState(() {});
      await p.play();
    } catch (_) {
      player = null; // يبقى صوت الإشعار كاحتياط
    }
  }

  @override
  void dispose() {
    player?.dispose();
    c.dispose();
    super.dispose();
  }

  Future<void> _stop() async {
    await Notif.stopAdhan();
    await player?.stop();
    if (mounted) setState(() => stopped = true);
  }

  @override
  Widget build(BuildContext context) {
    final i = widget.i;
    final now = DateTime.now();
    final t = Svc.day(now)[i];
    const shadow = [Shadow(color: Colors.black54, blurRadius: 12)];
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(children: [
        Positioned.fill(child: CustomPaint(painter: ScenePainter(i, c))),
        Positioned.fill(child: CustomPaint(painter: PatternPainter())),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black.withOpacity(.15), Colors.transparent, Colors.black.withOpacity(.6)]),
            ),
          ),
        ),
        SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(children: [
                IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => Navigator.pop(context)),
                Expanded(
                  child: Text('${app.placeLabel.replaceAll('📍 ', '')} • ${hijriStr(now)}', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                ),
                const SizedBox(width: 48),
              ]),
            ),
            const Spacer(flex: 2),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 6),
              decoration: BoxDecoration(border: Border.all(color: gold, width: 1.5), borderRadius: BorderRadius.circular(30), color: Colors.black26),
              child: Text(tr('adhan_title'), style: const TextStyle(color: gold, fontSize: 22, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 14),
            Text(i == 4 && app.isRamadan ? tr('iftar_time') : (i == 0 && app.isRamadan ? tr('imsak_end') : tr('adhan_time')), style: const TextStyle(color: Colors.white, fontSize: 18, shadows: shadow)),
            Text(tr(pk[i]), style: const TextStyle(fontFamily: _qf, color: Colors.white, fontSize: 84, fontWeight: FontWeight.bold, height: 1.3, shadows: shadow)),
            Directionality(textDirection: TextDirection.ltr, child: Text(hm(t), style: const TextStyle(color: gold, fontSize: 40, fontWeight: FontWeight.w600, shadows: shadow))),
            if (app.iqama > 0)
              AnimatedBuilder(
                animation: c,
                builder: (_, __) {
                  final r = t.add(Duration(minutes: app.iqama)).difference(DateTime.now());
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(r.isNegative ? tr('iqama_now') : '${tr('iqama_after')} ${two(r.inMinutes)}:${two(r.inSeconds % 60)}',
                        style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600, shadows: shadow)),
                  );
                },
              ),
            const SizedBox(height: 14),
            if (!stopped)
              AnimatedBuilder(
                animation: c,
                builder: (_, __) => Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                  for (int k = 0; k < 9; k++)
                    Container(
                      width: 6,
                      height: 10 + 28 * (0.5 + 0.5 * sin(c.value * 2 * pi * 3 + k * 0.9)).abs(),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(color: gold, borderRadius: BorderRadius.circular(4)),
                    ),
                ]),
              ),
            if (!stopped) Padding(padding: const EdgeInsets.only(top: 6), child: Text('🔊 ${tr('playing')}', style: const TextStyle(color: Colors.white70, fontSize: 13))),
            const Spacer(flex: 3),
            if (i == 4 && app.isRamadan) Padding(padding: const EdgeInsets.only(bottom: 6, left: 20, right: 20), child: Text('ذَهَبَ الظَّمَأُ وَابْتَلَّتِ الْعُرُوقُ وَثَبَتَ الْأَجْرُ إِنْ شَاءَ اللَّهُ', textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: const TextStyle(fontFamily: _qf, color: gold, fontSize: 21, height: 1.8, shadows: shadow))),
            if (i == 0) Padding(padding: const EdgeInsets.only(bottom: 6), child: Text('الصَّلَاةُ خَيْرٌ مِنَ النَّوْمِ', style: const TextStyle(fontFamily: _qf, color: gold, fontSize: 24, shadows: shadow))),
            Text(tr('hayya'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 15, shadows: shadow)),
            const SizedBox(height: 10),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Text('إِنَّ الصَّلَاةَ كَانَتْ عَلَى الْمُؤْمِنِينَ كِتَابًا مَّوْقُوتًا',
                  textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: TextStyle(fontFamily: _qf, color: Colors.white70, fontSize: 20, height: 1.8, shadows: shadow)),
            ),
            if (player != null && !stopped)
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 12, 28, 0),
                child: Row(children: [
                  const Icon(Icons.volume_down, color: Colors.white70),
                  Expanded(
                    child: Slider(
                      value: vol,
                      activeColor: gold,
                      inactiveColor: Colors.white24,
                      onChanged: (v) {
                        setState(() => vol = v);
                        player?.setVolume(v);
                      },
                      onChangeEnd: (v) => DB.set('adhan_vol', v),
                    ),
                  ),
                  const Icon(Icons.volume_up, color: Colors.white70),
                ]),
              ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
              child: Row(children: [
                if (!stopped) ...[
                  Expanded(child: OutlinedButton.icon(style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white54), padding: const EdgeInsets.symmetric(vertical: 14)), onPressed: _stop, icon: const Icon(Icons.volume_off), label: Text(tr('adhan_stop')))),
                  const SizedBox(width: 12),
                ],
                Expanded(child: FilledButton(style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 14)), onPressed: () => Navigator.pop(context), child: Text(tr('close_btn')))),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }
}

class ScenePainter extends CustomPainter {
  final int i;
  final Animation<double> t;
  ScenePainter(this.i, this.t) : super(repaint: t);

  @override
  void paint(Canvas cv, Size s) {
    final w = s.width, h = s.height;
    final rect = Offset.zero & s;
    final col = sky[i];
    cv.drawRect(rect, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: col).createShader(rect));

    // نجوم (الفجر خافتة، العشاء كثيرة)
    if (i == 0 || i == 5 || i == 4) {
      final rnd = Random(11);
      final n = i == 5 ? 90 : (i == 0 ? 40 : 18);
      for (int k = 0; k < n; k++) {
        final tw = 0.35 + 0.65 * (0.5 + 0.5 * sin(t.value * 2 * pi * 2 + k));
        cv.drawCircle(Offset(rnd.nextDouble() * w, rnd.nextDouble() * h * (i == 4 ? .35 : .55)), rnd.nextDouble() * 1.4 + .3,
            Paint()..color = Colors.white.withOpacity((i == 5 ? .9 : .5) * tw));
      }
    }

    void glow(Offset c, double r, Color color) {
      cv.drawCircle(c, r * 3.2, Paint()..shader = RadialGradient(colors: [color.withOpacity(.55), color.withOpacity(0)]).createShader(Rect.fromCircle(center: c, radius: r * 3.2)));
      cv.drawCircle(c, r, Paint()..color = color);
    }

    final pulse = 1 + 0.04 * sin(t.value * 2 * pi);
    switch (i) {
      case 0: // شروق الفجر
        glow(Offset(w * .5, h * .60), 52 * pulse, const Color(0xFFFFC27A));
        break;
      case 2: // ظهر
        final c = Offset(w * .5, h * .17);
        for (int k = 0; k < 16; k++) {
          final a = k * pi / 8 + t.value * 2 * pi * .15;
          cv.drawLine(c + Offset(cos(a), sin(a)) * 58, c + Offset(cos(a), sin(a)) * (k.isEven ? 110 : 85), Paint()..color = Colors.white.withOpacity(.35)..strokeWidth = 2.5..strokeCap = StrokeCap.round);
        }
        glow(c, 42 * pulse, const Color(0xFFFFF3B0));
        break;
      case 3: // عصر
        glow(Offset(w * .78, h * .30), 40 * pulse, const Color(0xFFFFD27A));
        break;
      case 4: // مغرب
        glow(Offset(w * .30, h * .62), 56 * pulse, const Color(0xFFFF9A4A));
        break;
      default: // عشاء: هلال
        final c = Offset(w * .74, h * .17);
        cv.drawCircle(c, 90, Paint()..shader = RadialGradient(colors: [Colors.white.withOpacity(.25), Colors.white.withOpacity(0)]).createShader(Rect.fromCircle(center: c, radius: 90)));
        final moon = Path.combine(PathOperation.difference, Path()..addOval(Rect.fromCircle(center: c, radius: 34)), Path()..addOval(Rect.fromCircle(center: c + const Offset(15, -8), radius: 29)));
        cv.drawPath(moon, Paint()..color = const Color(0xFFF6E7B4));
    }

    // مسجد
    final sil = Paint()..color = Colors.black.withOpacity(.88);
    final gp = Paint()..color = gold;
    final base = h - h * .06;
    cv.drawRect(Rect.fromLTWH(0, base, w, h * .06), sil);
    final mx = w * .5;
    cv.drawRect(Rect.fromLTWH(mx - w * .22, base - h * .08, w * .44, h * .08), sil);
    cv.drawArc(Rect.fromCenter(center: Offset(mx, base - h * .08), width: w * .30, height: w * .30), pi, pi, true, sil);
    cv.drawRect(Rect.fromLTWH(mx - 1.5, base - h * .08 - w * .15 - h * .03, 3, h * .03), gp);
    for (final dx in const [-.30, .30, -.42, .42]) {
      final x = mx + w * dx;
      final hh = (dx.abs() < .35 ? .21 : .15) * h;
      cv.drawRect(Rect.fromLTWH(x - w * .012, base - hh, w * .024, hh), sil);
      cv.drawArc(Rect.fromCenter(center: Offset(x, base - hh), width: w * .05, height: w * .05), pi, pi, true, sil);
      cv.drawRect(Rect.fromLTWH(x - 1, base - hh - w * .025 - h * .014, 2, h * .014), gp);
    }
  }

  @override
  bool shouldRepaint(covariant ScenePainter o) => o.i != i;
}

/// زخرفة هندسية إسلامية (نجمة ثمانية) بشفافية خفيفة
class PatternPainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()
      ..color = gold.withOpacity(.13)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    const g = 86.0;
    for (double y = 0; y < s.height + g; y += g) {
      for (double x = 0; x < s.width + g; x += g) {
        c.save();
        c.translate(x, y);
        c.drawRect(Rect.fromCenter(center: Offset.zero, width: 44, height: 44), p);
        c.rotate(pi / 4);
        c.drawRect(Rect.fromCenter(center: Offset.zero, width: 44, height: 44), p);
        c.restore();
        c.drawCircle(Offset(x + g / 2, y + g / 2), 6, p);
      }
    }
    final frame = Paint()
      ..color = gold.withOpacity(.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(10, 10, s.width - 20, s.height - 20), const Radius.circular(26)), frame);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
